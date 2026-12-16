-- Isolated, self-only environmental tests. Future PvP must use a separate authorized entry point.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("BreakReality")
local C = require(shared:WaitForChild("WorldConfig"))
local Rules = require(script.Parent:WaitForChild("ImpactRules"))
local Ragdoll = require(script.Parent:WaitForChild("RagdollService"))
local Knockback = require(script.Parent:WaitForChild("KnockbackService"))
local Impact = {}
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Registry=require(script.Parent:WaitForChild("InteractionRegistry"))
local records, active = {}, {}
local activeCount = 0
local started = false
local floor, resolveRecipe, blockedByArena, observedImpact
local pads = {}
local function tell(player, text)
    player:SetAttribute("BR_ImpactStatus", text)
end
local function sync(player, record)
    player:SetAttribute("BR_Ragdoll", active[player] ~= nil)
    player:SetAttribute("BR_ImpactReadyAt", workspace:GetServerTimeNow() + math.max(0, record.nextHit - os.clock()))
end
local function inZone(root)
    local p = root.Position
    return Rules.inZone(C.impactLocal(p.X,p.Y,p.Z))
end
local function recovery(state)
    local x = ((state.player.UserId % 8) - 3.5) * 8
    local h = state.humanoid.HipHeight + state.root.Size.Y * 0.5 + 0.5
    if not Rules.finite(h) then h = 4 end
    return CFrame.new(C.impactWorld(x,math.clamp(h,3,12),88))
end
local function finish(player, move, reason)
    local state = active[player]
    if not state then return end
    active[player] = nil
    activeCount -= 1
    local rec = records[player]
    if rec then rec.nextHit = math.max(rec.nextHit, os.clock() + Rules.IMMUNITY) end
    local ok, err = pcall(function()
        Ragdoll.restore(state, move and recovery(state) or nil)
        Guard.rebase(player)
    end)
    if not ok then
        warn("[BR P03] Recovery error:", err)
        -- Fail safe: clear stuck character by requesting an ordinary respawn.
        if move and player.Parent == Players and player.Character == state.character and state.humanoid.Health > 0 then
            task.spawn(function()
                if player.Parent == Players and player.Character == state.character then
                    pcall(function() player:LoadCharacterAsync() end)
                end
            end)
        end
    end
    if rec and player.Parent == Players then
        sync(player, rec)
        tell(player, reason or "Recuperado. Aguarde a proteção.")
    end
end
function Impact.isActive(player) return active[player] ~= nil end
local function disconnect(rec)
    if rec.death then rec.death:Disconnect(); rec.death = nil end
    if rec.parts then rec.parts:Disconnect(); rec.parts = nil end
end
local function watch(player)
    if records[player] then return end
    local rec = {nextHit=os.clock()+Rules.SPAWN_GRACE, lastRequest=-math.huge}
    records[player] = rec
    local function characterAdded(character)
        if records[player] ~= rec or player.Character ~= character then return end
        finish(player, false, "Novo personagem.")
        disconnect(rec)
        rec.nextHit = os.clock()+Rules.SPAWN_GRACE
        rec.lastRequest = -math.huge
        local function classify(part)
            if part:IsA("BasePart") then part.CollisionGroup = "BR_Avatars" end
        end
        rec.parts = character.DescendantAdded:Connect(classify)
        for _, part in ipairs(character:GetDescendants()) do classify(part) end
        local hum = character:FindFirstChildOfClass("Humanoid")
        if hum then rec.death = hum.Died:Connect(function() finish(player, false, "Personagem reiniciado.") end) end
        sync(player, rec)
        tell(player, "Zona de impactos: siga a ponte oeste para treinamento.")
    end
    rec.added = player.CharacterAdded:Connect(characterAdded)
    rec.removing = player.CharacterRemoving:Connect(function(character)
        if active[player] and active[player].character == character then finish(player, false) end
        disconnect(rec)
    end)
    if player.Character then characterAdded(player.Character) else sync(player, rec) end
end
local function tryImpact(player, pad, contact)
    local rec = records[player]
    if (blockedByArena and blockedByArena(player)) or not rec or player.Parent ~= Players or not pads[pad] or not pad:IsDescendantOf(workspace) or not pad.Anchored then return end
    local now = os.clock()
    if now - rec.lastRequest < Rules.REQUEST_INTERVAL then return end
    rec.lastRequest = now
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or root.Anchored or not hum or hum.Health <= 0 then return end
    local allowed, reason = Rules.canImpact(now, rec.nextHit, active[player] ~= nil, activeCount, not inZone(root))
    if not allowed then
        if reason == "safe" then tell(player, "Área protegida.")
        elseif reason == "immune" then tell(player, "Proteção de impacto ativa.")
        elseif reason == "capacity" then tell(player, "Área ocupada. Tente novamente.") end
        return
    end
    local distance = (root.Position - pad.Position).Magnitude
    if not Rules.finite(distance) or distance > (contact and Rules.RANGE or math.min(Rules.RANGE,9)) then return end
    -- Contact is a hint only: check actual root position in the bumper's volume.
    if contact then
        local offset = pad.CFrame:PointToObjectSpace(root.Position)
        if math.abs(offset.X) > pad.Size.X/2+2 or math.abs(offset.Z) > pad.Size.Z/2+2 or math.abs(offset.Y) > pad.Size.Y/2+3 then return end
    end
    local recipe = resolveRecipe(player, pads[pad])
    local profile = Rules.profile(recipe)
    if not profile then tell(player, "Aplique uma receita na bancada primeiro."); return end
    local state, failure = Ragdoll.begin(char, hum, root)
    if not state then
        rec.nextHit = now + Rules.IMMUNITY
        sync(player, rec)
        tell(player, "Ragdoll indisponível para este personagem R15.")
        return
    end
    state.player, state.profile, state.started = player, profile, now
    state.ends = now + profile.duration
    state.bounced = false
    active[player], activeCount = state, activeCount + 1
    rec.nextHit = state.ends + Rules.IMMUNITY
    local ok, applied = pcall(Knockback.apply, state, profile)
    if not ok or not applied then finish(player, true, "Impacto cancelado com segurança."); return end
    sync(player, rec)
    tell(player, "Impacto: " .. recipe.label)
    if observedImpact then local accepted,why=pcall(observedImpact,player,pad);if not accepted then warn("[BR031] Training observation failed",why) end end
end
local function part(parent, name, size, position, color)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position, p.Color = name, size, position, color
    p.Anchored = true
    p.Parent = parent
    return p
end
function Impact.trainingAnchors()
    local result={};for pad in pairs(pads) do if pad.Name:match("^Impact_") then result[pad.Name]=pad end end;return result
end
function Impact.start(world, resolver, blocked, trainingFloor, onSuccessfulImpact)
    assert(not started, "Impact already started")
    started = true
    resolveRecipe = resolver
    blockedByArena = blocked
    observedImpact=onSuccessfulImpact
    Ragdoll.init()
    local zone = Instance.new("Folder")
    zone.Name = "P03_ImpactZone"
    zone.Parent = world
    assert(trainingFloor and trainingFloor:IsA("BasePart"),"training floor missing")
    floor = trainingFloor
    local sign = part(zone, "SafeEntry", Vector3.new(70,0.15,8), Vector3.new(C.impactWorld(0,0.08,88)), Color3.fromRGB(57,142,114))
    sign.CanCollide = false; sign.CanTouch=false; sign.CanQuery=false
    local stripe = part(zone, "ImpactBoundary", Vector3.new(76,0.15,1), Vector3.new(C.impactWorld(0,0.08,96)), Color3.fromRGB(240,179,61))
    stripe.CanCollide = false; stripe.CanTouch=false; stripe.CanQuery=false
    local specs = {
        {"Elasticity","Elasticidade",Color3.fromRGB(49,219,134)},
        {"Antigravity","Antigravidade",Color3.fromRGB(146,84,255)},
        {"Propulsion","Propulsão",Color3.fromRGB(255,139,53)},
        {"Applied","Receita da bancada",Color3.fromRGB(130,220,160)},
    }
    for i, spec in ipairs(specs) do
        local pad = part(zone, "Impact_"..spec[1], Vector3.new(6,0.5,6), Vector3.new(C.impactWorld((i-2.5)*16,0.25,112)), spec[3])
        pads[pad] = spec[1]
        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText, prompt.ObjectText = "Testar impacto", spec[2]
        prompt.MaxActivationDistance = math.min(Rules.RANGE,9)
        prompt:SetAttribute("BR_PromptKind","impact"); prompt:SetAttribute("BR_OwnerUserId",0)
        prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton; prompt.ClickablePrompt=true
        prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
        prompt.RequiresLineOfSight = false
        prompt.Parent = pad
        Registry.register(pad.Name,prompt,pad,0,prompt.MaxActivationDistance)
        prompt.Triggered:Connect(function(player) if Registry.allowed(pad.Name,player,pad,prompt) then tryImpact(player, pad, false) end end)
    end
    local bumper = part(zone, "ContactBumper", Vector3.new(10,1,4), Vector3.new(C.impactWorld(0,0.5,134)), Color3.fromRGB(235,170,70))
    bumper.CanCollide = false
    pads[bumper] = "Propulsion"
    bumper.Touched:Connect(function(hit)
        local char = hit.Parent
        local player = char and Players:GetPlayerFromCharacter(char)
        if player then tryImpact(player, bumper, true) end
    end)
    Players.PlayerAdded:Connect(watch)
    for _, player in ipairs(Players:GetPlayers()) do watch(player) end
    Players.PlayerRemoving:Connect(function(player)
        finish(player, false)
        local rec = records[player]
        if rec then
            disconnect(rec)
            rec.added:Disconnect()
            rec.removing:Disconnect()
            records[player] = nil
        end
    end)
    local elapsed = 0
    RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.1 then return end
        elapsed = 0
        local now = os.clock()
        for player, state in pairs(active) do
            if player.Character ~= state.character or not state.root.Parent or state.humanoid.Health <= 0 then
                finish(player, false)
            elseif not inZone(state.root) or now >= state.ends then
                finish(player, true)
            else
                local ok, valid = pcall(Knockback.limit, state)
                if not ok or not valid then
                    finish(player, true, "Impacto interrompido.")
                elseif state.profile.elastic and not state.bounced and now-state.started > 0.35
                    and state.root.AssemblyLinearVelocity.Y < -5 then
                    local params = RaycastParams.new()
                    params.FilterType = Enum.RaycastFilterType.Include
                    params.FilterDescendantsInstances = {floor}
                    if workspace:Raycast(state.root.Position, Vector3.new(0,-4,0), params) then
                        state.bounced = true
                        local success, applied = pcall(Knockback.apply, state, {up=12,forward=0})
                        if not success or not applied then finish(player, true) end
                    end
                end
            end
        end
    end)
end
return table.freeze(Impact)
