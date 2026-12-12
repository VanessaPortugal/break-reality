-- P02 offline installer. Paste into Roblox Studio Command Bar in Edit mode.
-- NEW local Baseplate only. No downloads, network or publishing from this script.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing")
local rs = game:GetService("ReplicatedStorage")
local ss = game:GetService("ServerScriptService")
local sp = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
for _, parent in {rs, ss, sp} do
    assert(not parent:FindFirstChild("BreakReality"), "Existing BreakReality; use a fresh Baseplate")
end
assert(not ss:FindFirstChild("Prototype") and not sp:FindFirstChild("HUD"), "Existing prototype; use a fresh Baseplate")
local specs = {
    {parent = rs, class = "ModuleScript", name = "Properties", source = [====[
-- Initial P01 values; tune only after Studio playtests.
return table.freeze({
    Elasticity = table.freeze({label = "Elasticidade", color = Color3.fromRGB(174, 95, 255), bounce = 0.95}),
    Antigravity = table.freeze({label = "Antigravidade", color = Color3.fromRGB(64, 200, 255), duration = 2.5}),
    Propulsion = table.freeze({label = "Propulsão", color = Color3.fromRGB(255, 157, 62), speed = 55}),
})
]====]},
    {parent = rs, class = "ModuleScript", name = "Combinations", source = [====[
-- P02: canonical, order-independent recipes; no mutable player state here.
local Properties = require(script.Parent:WaitForChild("Properties"))
local Combinations = {}
Combinations.MAX_PROPERTIES = 2

local function recipe(label, up, forward, gravityDuration, elastic, color)
    return table.freeze({
        label = label, up = up, forward = forward,
        gravityDuration = gravityDuration, elastic = elastic, color = color,
    })
end
local recipes = table.freeze({
    Elasticity = recipe(Properties.Elasticity.label, 60, 0, 0, true, Properties.Elasticity.color),
    Antigravity = recipe(Properties.Antigravity.label, 10, 0, Properties.Antigravity.duration, false, Properties.Antigravity.color),
    Propulsion = recipe(Properties.Propulsion.label, 12, Properties.Propulsion.speed, 0, false, Properties.Propulsion.color),
    ["Antigravity+Elasticity"] = recipe("Salto flutuante", 12, 0, 1.6, true, Color3.fromRGB(119, 145, 255)),
    ["Elasticity+Propulsion"] = recipe("Ricochete", 48, 32, 0, true, Color3.fromRGB(255, 112, 155)),
    ["Antigravity+Propulsion"] = recipe("Voo curto", 11, 18, 1.8, false, Color3.fromRGB(111, 222, 173)),
})
Combinations.recipes = recipes

function Combinations.key(ids)
    if type(ids) ~= "table" or #ids < 1 or #ids > Combinations.MAX_PROPERTIES then
        return nil
    end
    local first = ids[1]
    if type(first) ~= "string" or not Properties[first] then return nil end
    if #ids == 1 then return first end
    local second = ids[2]
    if type(second) ~= "string" or not Properties[second] or first == second then return nil end
    if first > second then first, second = second, first end
    return first .. "+" .. second
end

function Combinations.resolve(ids)
    local key = Combinations.key(ids)
    if not key then return nil end
    return recipes[key]
end

-- Returns a fresh list on success; original list never changes on failure.
function Combinations.add(ids, id)
    if type(ids) ~= "table" or type(id) ~= "string" or not Properties[id] then
        return nil, "invalid"
    end
    if #ids > 0 and not Combinations.resolve(ids) then return nil, "invalid" end
    if table.find(ids, id) then return nil, "duplicate" end
    if #ids >= Combinations.MAX_PROPERTIES then return nil, "full" end
    local nextIds = table.clone(ids)
    table.insert(nextIds, id)
    if not Combinations.resolve(nextIds) then return nil, "incompatible" end
    return nextIds
end

function Combinations.labels(ids)
    local labels = {}
    for _, id in ipairs(ids) do
        local def = Properties[id]
        if def then table.insert(labels, def.label) end
    end
    return table.concat(labels, " + ")
end

return table.freeze(Combinations)
]====]},
    {parent = ss, class = "ModuleScript", name = "PhysicsEffects", source = [====[
-- P02: one bounded activation per cube; authoritative server only.
local Effects = {}
local FORCE = "BR_Force"
local ATTACHMENT = "BR_Attachment"

function Effects.clear(state)
    state.token += 1
    local cube = state.cube
    for _, child in cube:GetChildren() do
        if child.Name == FORCE or child.Name == ATTACHMENT then child:Destroy() end
    end
    cube.CustomPhysicalProperties = nil
end

function Effects.park(state)
    Effects.clear(state)
    local cube = state.cube
    cube.Anchored = true
    cube.CFrame = CFrame.new(state.home)
    cube.AssemblyLinearVelocity = Vector3.zero
    cube.AssemblyAngularVelocity = Vector3.zero
end

function Effects.activate(state, recipe, bounce)
    Effects.park(state)
    local cube = state.cube
    if recipe.elastic then
        cube.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, bounce, 1, 100)
    end
    cube.Anchored = false
    local canSet = cube:CanSetNetworkOwnership()
    if not canSet then Effects.park(state); return false end
    cube:SetNetworkOwner(nil)
    local mass = cube.AssemblyMass
    if recipe.gravityDuration > 0 then
        local attachment = Instance.new("Attachment")
        attachment.Name = ATTACHMENT
        attachment.Parent = cube
        local force = Instance.new("VectorForce")
        force.Name = FORCE
        force.Attachment0 = attachment
        force.RelativeTo = Enum.ActuatorRelativeTo.World
        force.ApplyAtCenterOfMass = true
        force.Force = Vector3.new(0, mass * workspace.Gravity, 0)
        force.Parent = cube
        local token = state.token
        task.delay(recipe.gravityDuration, function()
            if state.token ~= token or not cube.Parent then return end
            -- Only expire gravity; elasticity must survive the floating phase.
            force:Destroy()
            attachment:Destroy()
        end)
    end
    cube:ApplyImpulse(Vector3.new(0, recipe.up, recipe.forward) * mass)
    return true
end

return table.freeze(Effects)
]====]},
    {parent = ss, class = "Script", name = "Prototype", source = [====[
-- P02: server-authoritative extraction, transfer, combinations, activation and reset.
-- No paid assets, remotes, persistence, PvP or external services.
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("BreakReality")
local Properties = require(shared:WaitForChild("Properties"))
local Combinations = require(shared:WaitForChild("Combinations"))
local Effects = require(script.Parent:WaitForChild("PhysicsEffects"))
local RANGE = 12
local COOLDOWN = 2
local MAX_STATIONS = 8
local old = workspace:FindFirstChild("BR_Prototype")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "BR_Prototype"
world.Parent = workspace
local stations = {}
local states = {}
local pending = {}
-- Cubes never push avatars or one another; anchored scenery remains solid.
local CUBES, AVATARS = "BR_Cubes", "BR_Avatars"
for _, group in {CUBES, AVATARS} do
    if not PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:RegisterCollisionGroup(group) end
end
PhysicsService:CollisionGroupSetCollidable(CUBES, CUBES, false)
PhysicsService:CollisionGroupSetCollidable(CUBES, AVATARS, false)

local function part(name, size, position, color, anchored)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position, p.Color, p.Anchored = name, size, position, color, anchored
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = world
    return p
end
local function prompt(parent, action, object, key)
    local p = Instance.new("ProximityPrompt")
    p.ActionText, p.ObjectText = action, object
    p.KeyboardKeyCode = key
    p.MaxActivationDistance = RANGE
    p.RequiresLineOfSight = false
    p.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
    p.GamepadKeyCode = key == Enum.KeyCode.E and Enum.KeyCode.ButtonX or (key == Enum.KeyCode.F and Enum.KeyCode.ButtonY or Enum.KeyCode.ButtonB)
    p.Parent = parent
    return p
end
local function near(player, target)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return root and hum and hum.Health > 0 and (root.Position - target.Position).Magnitude <= RANGE
end
local function msg(player, value)
    player:SetAttribute("BR_Status", value)
end
local function allowed(player, state, target)
    if states[player] ~= state then return false end
    local now = os.clock()
    if now - (state.lastRequest or -math.huge) < 0.25 then return false end
    state.lastRequest = now
    if not near(player, target) then msg(player, "Aproxime-se da estação."); return false end
    return true
end
local function ready(player, state)
    local now = workspace:GetServerTimeNow()
    if now < state.nextAction then msg(player, "Aguarde a recarga."); return false end
    state.nextAction = now + COOLDOWN
    player:SetAttribute("BR_ReadyAt", state.nextAction)
    return true
end
local function syncApplied(state, player)
    local recipe = Combinations.resolve(state.applied)
    player:SetAttribute("BR_Applied", #state.applied > 0 and Combinations.labels(state.applied) or "—")
    player:SetAttribute("BR_AppliedCount", #state.applied)
    player:SetAttribute("BR_Combo", #state.applied == 2 and recipe and recipe.label or "—")
    state.cube.Color = recipe and recipe.color or Color3.fromRGB(220, 225, 235)
end
local function reset(state, player)
    Effects.park(state)
    state.selected, state.applied = nil, {}
    player:SetAttribute("BR_ReadyAt", state.nextAction)
    player:SetAttribute("BR_Selected", "—")
    syncApplied(state, player)
    msg(player, "Extraia uma propriedade de um núcleo colorido.")
end

part("Floor", Vector3.new(250, 1, 160), Vector3.new(0, -0.5, 0), Color3.fromRGB(35, 44, 61), true)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "BR_Spawn"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(0, 1, -30)
spawn.Anchored = true
spawn.Neutral = true
spawn.Parent = world
local sourceIds = {"Elasticity", "Antigravity", "Propulsion"}
for i, id in ipairs(sourceIds) do
    local def = Properties[id]
    local p = part("Source_" .. id, Vector3.new(6, 5, 6), Vector3.new((i - 2) * 12, 3, -15), def.color, true)
    p.Material = Enum.Material.Neon
    prompt(p, "Extrair", def.label, Enum.KeyCode.E).Triggered:Connect(function(player)
        local state = states[player]
        if not state or not allowed(player, state, p) or not ready(player, state) then return end
        state.selected = id
        player:SetAttribute("BR_Selected", def.label)
        msg(player, "Propriedade extraída. Vá à sua bancada.")
    end)
end
part("ElevatedTarget", Vector3.new(12, 1, 12), Vector3.new(0, 13, 27), Color3.fromRGB(77, 128, 140), true)

local function setup(player)
    if states[player] then return end
    local index
    for i = 1, MAX_STATIONS do if not stations[i] then index = i; break end end
    if not index then pending[player] = true; msg(player, "Laboratório cheio. Aguardando bancada."); return end
    pending[player] = nil
    stations[index] = player
    local x = (index - 4.5) * 28
    local z = 3
    local home = Vector3.new(x, 3, z)
    local cube = part("Cube_" .. player.UserId, Vector3.new(3, 3, 3), home, Color3.fromRGB(220, 225, 235), true)
    local console = part("Console_" .. player.UserId, Vector3.new(4, 2, 3), home + Vector3.new(0, -1, -6), Color3.fromRGB(41, 102, 103), true)
    cube.CollisionGroup = CUBES
    local state = {cube = cube, console = console, home = home, index = index, nextAction = 0, token = 0, applied = {}}
    states[player] = state
    player.RespawnLocation = spawn
    player:SetAttribute("BR_Station", index)
    reset(state, player)
    local label = "Bancada " .. index
    local function control(name, offset, color)
        return part(name .. "_" .. player.UserId, Vector3.new(3, 2, 3), console.Position + Vector3.new(offset, 0, 0), color, true)
    end
    local activate = control("Activate", 5, Color3.fromRGB(45, 140, 85))
    local restart = control("Reset", -5, Color3.fromRGB(145, 65, 65))
    state.activate, state.restart = activate, restart
    prompt(console, "Aplicar", label, Enum.KeyCode.E).Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor, state, console) then return end
        if not state.selected then msg(actor, "Extraia uma propriedade primeiro."); return end
        local nextIds, reason = Combinations.add(state.applied, state.selected)
        if not nextIds then
            if reason == "duplicate" then msg(actor, "Propriedade já aplicada.")
            elseif reason == "full" then msg(actor, "Limite de 2. Reinicie com R para trocar.")
            else msg(actor, "Combinação incompatível.") end
            return
        end
        Effects.park(state)
        state.applied = nextIds
        syncApplied(state, actor)
        local recipe = Combinations.resolve(nextIds)
        if #nextIds == 2 then
            msg(actor, "Combinação criada: " .. recipe.label .. ". Ative com F.")
        else
            msg(actor, "Aplicado! Ative com F ou extraia outra propriedade.")
        end
    end)
    prompt(activate, "Ativar", label, Enum.KeyCode.F).Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor, state, activate) then return end
        local recipe = Combinations.resolve(state.applied)
        if not recipe then msg(actor, "Aplique uma propriedade primeiro."); return end
        if not ready(actor, state) then return end
        local ok, activated = pcall(Effects.activate, state, recipe, Properties.Elasticity.bounce)
        if not ok or not activated then
            if not ok then warn("[BREAK REALITY] Falha ao ativar efeito:", activated) end
            Effects.park(state)
            msg(actor, "Objeto indisponível; tente novamente.")
            return
        end
        msg(actor, "Efeito ativado: " .. recipe.label)
    end)
    prompt(restart, "Reiniciar", label, Enum.KeyCode.R).Triggered:Connect(function(actor)
        if actor == player and allowed(actor, state, restart) then reset(state, actor) end
    end)
    local function characterAdded(char)
        if state.charConnection then state.charConnection:Disconnect() end
        if state.deathConnection then state.deathConnection:Disconnect() end
        local function classify(item)
            if item:IsA("BasePart") then item.CollisionGroup = AVATARS end
        end
        state.charConnection = char.DescendantAdded:Connect(classify)
        for _, item in char:GetDescendants() do classify(item) end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then state.deathConnection = hum.Died:Connect(function()
            if states[player] == state then reset(state, player) end
        end) end
        if states[player] == state then reset(state, player) end
    end
    state.spawnConnection = player.CharacterAdded:Connect(characterAdded)
    if player.Character then characterAdded(player.Character) end
end
Players.PlayerAdded:Connect(setup)
for _, player in Players:GetPlayers() do setup(player) end
Players.PlayerRemoving:Connect(function(player)
    pending[player] = nil
    local state = states[player]
    if not state then return end
    states[player], stations[state.index] = nil, nil
    if state.charConnection then state.charConnection:Disconnect() end
    if state.spawnConnection then state.spawnConnection:Disconnect() end
    if state.deathConnection then state.deathConnection:Disconnect() end
    Effects.clear(state)
    state.cube:Destroy()
    state.console:Destroy()
    state.activate:Destroy()
    state.restart:Destroy()
    for waiting in pending do
        if waiting.Parent == Players then setup(waiting); break end
    end
end)

-- Bound simulation and recover escaped cubes. One shared 10 Hz monitor.
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed < 0.1 then return end
    elapsed = 0
    for player, state in states do
        local cube = state.cube
        if not cube.Anchored then
            local pos = cube.Position
            local delta = pos - state.home
            if pos.Y < -8 or pos.Y > 65 or math.abs(delta.X) > 12 or delta.Z < -12 or delta.Z > 48 then
                reset(state, player)
                msg(player, "Cubo recuperado. Extraia novamente.")
            else
                local velocity = cube.AssemblyLinearVelocity
                if velocity.Magnitude > 90 then cube.AssemblyLinearVelocity = velocity.Unit * 90 end
            end
        end
    end
end)
]====]},
    {parent = sp, class = "LocalScript", name = "HUD", source = [====[
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BR_HUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0.92, 0, 0.30, 0)
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(720, 136)
sizeLimit.Parent = label
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 8)
label.BackgroundColor3 = Color3.fromRGB(18, 27, 43)
label.BackgroundTransparency = 0.13
label.TextColor3 = Color3.fromRGB(235, 245, 255)
label.TextWrapped = true
label.TextScaled = true
local constraint = Instance.new("UITextSizeConstraint")
constraint.MinTextSize, constraint.MaxTextSize = 10, 18
constraint.Parent = label
label.Font = Enum.Font.GothamMedium
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = label
local function refresh()
    local remaining = math.max(0, (player:GetAttribute("BR_ReadyAt") or 0) - workspace:GetServerTimeNow())
    local text = string.format("BREAK REALITY | P02 • Bancada %s\nExtraído: %s | Aplicado (%d/2): %s\nCombinação: %s | Recarga: %.1fs\n%s",
        tostring(player:GetAttribute("BR_Station") or "—"),
        tostring(player:GetAttribute("BR_Selected") or "—"),
        player:GetAttribute("BR_AppliedCount") or 0,
        tostring(player:GetAttribute("BR_Applied") or "—"),
        tostring(player:GetAttribute("BR_Combo") or "—"),
        remaining,
        tostring(player:GetAttribute("BR_Status") or "Carregando…"))
    if label.Text ~= text then label.Text = text end
end
for _, name in {"BR_Station", "BR_Selected", "BR_Applied", "BR_AppliedCount", "BR_Combo", "BR_Status", "BR_ReadyAt"} do
    player:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed >= 0.1 then elapsed = 0; refresh() end
end)
]====]},
}
local folders = {}
local ok, err = pcall(function()
    -- Stage one folder per service; both modules share the same folder.
    for _, parent in {rs, ss, sp} do
        local folder = Instance.new("Folder")
        folder.Name = "BreakReality"
        folders[parent] = folder
    end
    for _, spec in ipairs(specs) do
        local scriptObject = Instance.new(spec.class)
        scriptObject.Name = spec.name
        scriptObject.Parent = folders[spec.parent]
        scriptObject.Source = spec.source
    end
    for parent, folder in pairs(folders) do folder.Parent = parent end
end)
if not ok then
    for _, folder in pairs(folders) do folder:Destroy() end
    error(err)
end
local defaultSpawn = workspace:FindFirstChild("SpawnLocation")
if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn.Enabled = false end
print("BREAK REALITY P02 installed. Save locally, then Play. No publication.")
