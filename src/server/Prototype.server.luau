-- P06: Sector Zero cumulative gameplay; layout is data-driven.
-- No paid assets, persistence or external services.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("BreakReality")
local Properties = require(shared:WaitForChild("Properties"))
local Combinations = require(shared:WaitForChild("Combinations"))
local Effects = require(script.Parent:WaitForChild("PhysicsEffects"))
local Impact = require(script.Parent:WaitForChild("ImpactService"))
local Arena = require(script.Parent:WaitForChild("ArenaService"))
local Inventory = require(script.Parent:WaitForChild("InventoryService"))
local Persistence = require(script.Parent:WaitForChild("PersistenceService"))
local Alpha=require(script.Parent:WaitForChild("AlphaSession"))
local Art=require(script.Parent:WaitForChild("AlphaWorld"))
local C = require(shared:WaitForChild("WorldConfig"))
local World = require(script.Parent:WaitForChild("WorldBuilder"))
local Controls=require(shared:WaitForChild("ControlConfig"))
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Registry=require(script.Parent:WaitForChild("InteractionRegistry"))
local Regions=require(script.Parent:WaitForChild("RegionService"))
local MissionRuntime=require(script.Parent:WaitForChild("MissionRuntimeR031"))
local RANGE=Controls.RANGE.station
local COOLDOWN = 2
local MAX_STATIONS = C.STATION_COUNT
require(script.Parent:WaitForChild("ArtLoaderR03")).validate()
local old = workspace:FindFirstChild("BR_Prototype")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "BR_Prototype"
world.Parent = workspace
local Allocation=require(script.Parent:WaitForChild("StationAllocation"))
local slots=Allocation.new(MAX_STATIONS)
local states = {}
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
local function prompt(parent, action, object, key, kind, owner, range)
    local p = Instance.new("ProximityPrompt")
    p.ActionText, p.ObjectText = action, object
    p.KeyboardKeyCode = key
    p.MaxActivationDistance=range
    p:SetAttribute("BR_PromptKind",kind)
    p:SetAttribute("BR_OwnerUserId",owner or 0)
    p.ClickablePrompt=true
    p.RequiresLineOfSight = false
    p.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
    p.GamepadKeyCode=kind=="activate" and Enum.KeyCode.ButtonY or Enum.KeyCode.ButtonX
    p.Parent = parent
    Registry.register(parent.Name,p,parent,owner or 0,range)
    return p
end
local function near(player, target, trigger, range)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return player.Parent==Players and root and root:IsA("BasePart") and not root.Anchored and hum and hum.Health>0
        and target.Anchored and target:IsDescendantOf(world) and trigger.Enabled and trigger.Parent==target
        and (root.Position-target.Position).Magnitude<=range
end
local function msg(player, value)
    player:SetAttribute("BR_Status", value)
end
-- Read-only confirmed presentation signal. No client-supplied targets, no new RemoteEvent.
local function visualEvent(player,kind,key,target,origin)
    player:SetAttribute("BR_PresentationEvent",HttpService:JSONEncode({
        kind=kind,key=key,target=target.Name,origin=origin and origin.Name or "",
        at=workspace:GetServerTimeNow(),
    }))
end
local function allowed(player, state, target, trigger, range)
    if states[player] ~= state or Impact.isActive(player) or Arena.isEngaged(player) then return false end
    if not Inventory.ready(player) then msg(player,"Aguarde o carregamento seguro do perfil."); return false end
    local now = os.clock()
    if now - (state.lastRequest or -math.huge) < 0.25 then return false end
    state.lastRequest = now
    if not Registry.allowed(target.Name,player,target,trigger) or not near(player,target,trigger,range) or not Guard.allowed(player) then msg(player, "Aproxime-se da estação."); return false end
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
    player:SetAttribute("BR_SelectedApplicable",state.selected~=nil and not table.find(state.applied,state.selected) and #state.applied<2)
    player:SetAttribute("BR_SelectedKey",state.selected or "")
    state.cube.Color = recipe and recipe.color or Color3.fromRGB(220, 225, 235)
    local visualKey=Combinations.key(state.applied)
    player:SetAttribute("BR_AppliedKey",visualKey or "")
    state.cube:SetAttribute("BR_VisualKey", visualKey and ("cube."..visualKey) or "cube.default")
    state.cube:SetAttribute("BR_RecipeKey", visualKey or "")
end
local function reset(state, player)
    Effects.park(state)
    state.selected, state.applied = nil, {}
    Inventory.clear(player)
    player:SetAttribute("BR_ReadyAt", state.nextAction)
    player:SetAttribute("BR_Selected", "—")
    syncApplied(state, player)
    msg(player, "Extraia uma propriedade de um núcleo colorido.")
end

if RunService:IsStudio() and workspace:GetAttribute("BR_Stage04B4Rebuild")==true then
    local artOK,why=pcall(Art.build,world)
    world:SetAttribute("BR_AlphaArtStatus",artOK and "READY" or "BLOCKED")
    if not artOK then warn("[BR REBUILD] Alpha02 visual unavailable; gameplay continues:",why) end
else
    Art.build(world) -- preserve hosted/live fail-closed art contract
end
local floors = World.build(world)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "BR_Spawn"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(C.SPAWN.x,C.SPAWN.y,C.SPAWN.z)
spawn.Color = Color3.fromRGB(0,229,255)
spawn.Material = Enum.Material.SmoothPlastic
spawn.Transparency = 1
spawn:SetAttribute("BR_VisualKey","spawn.pad")
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration=0
spawn.Parent = world
-- Session selection is synchronized with inventory; applications still require the owned station.
local function selectProperty(player,id)
    local state=states[player]
    if not state or not Inventory.ready(player) or not Inventory.equip(player,id) then return false end
    state.selected=id
    player:SetAttribute("BR_Selected",Properties[id].label)
    player:SetAttribute("BR_SelectedKey",id)
    player:SetAttribute("BR_SelectedApplicable",not table.find(state.applied,id) and #state.applied<2)
    return true
end
Inventory.start(world,function(player)
    return Impact.isActive(player) or Arena.isEngaged(player) or not Guard.allowed(player)
end,selectProperty,Persistence,Registry,Alpha)
local function sign(part,content,color,offset)
    local gui=Instance.new("BillboardGui"); gui.Name="BR_ObjectSign"; gui.Size=UDim2.fromOffset(150,42); gui.StudsOffset=Vector3.new(0,offset,0); gui.MaxDistance=42; gui.Parent=part
    local t=Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundColor3=Color3.fromRGB(21,25,34); t.BackgroundTransparency=.12; t.TextColor3=color; t.TextScaled=true; t.TextWrapped=true; t.Font=Enum.Font.GothamBold; t.Text=content; t.Parent=gui
end
local function tutorial(player,state,event)
    state.tutorial=Controls.advance(state.tutorial,event,#state.applied)
    player:SetAttribute("BR_TutorialStep",state.tutorial)
end
local sourceIds = {"Elasticity", "Antigravity", "Propulsion"}
for i, id in ipairs(sourceIds) do
    local def = Properties[id]
    local p = part("Source_" .. id, Vector3.new(6, 5, 6), Vector3.new(C.SOURCE_X[i], C.SOURCE_Y, C.SOURCE_Z), def.color, true)
    p.Material = Enum.Material.Neon
    p.Transparency=1 -- exact imported source shell at the same anchor
    p:SetAttribute("BR_VisualKey", "property."..id)
    sign(p,def.label.."\nNÚCLEO",def.color,4.5)
    local extraction=prompt(p,"Extrair",def.label,Enum.KeyCode[Controls.KEYS.extract],"source",0,Controls.RANGE.source)
    extraction.Triggered:Connect(function(player)
        local state = states[player]
        if not state or not allowed(player,state,p,extraction,Controls.RANGE.source) or not ready(player, state) then return end
        if not Inventory.discover(player,id) or not selectProperty(player,id) then return end
        msg(player, "Propriedade extraída. Vá à sua bancada.")
        visualEvent(player,"extraction",id,p,nil)
        tutorial(player,state,"extract")
    end)
end
part("ElevatedTarget", Vector3.new(12, 1, 12), Vector3.new(C.TARGET.x,C.TARGET.y,C.TARGET.z), Color3.fromRGB(77, 128, 140), true)

local function setup(player)
    if states[player] or player.Parent~=Players or not Alpha.allowed(player) then return end
    player.RespawnLocation = spawn
    local index=slots.claim(player)
    if not index then msg(player,"Laboratório cheio. Aguardando bancada."); return end
    local layout = C.station(index)
    local home = Vector3.new(layout.x, layout.y, layout.z)
    local cube = part("Cube_" .. player.UserId, Vector3.new(3, 3, 3), home, Color3.fromRGB(220, 225, 235), true)
    local console = part("Console_" .. player.UserId, Vector3.new(4, 2, 3), Vector3.new(layout.x,layout.y-1,layout.consoleZ), Color3.fromRGB(41, 102, 103), true)
    cube.CollisionGroup = CUBES
    cube:SetAttribute("BR_EffectPulse",0)
    console.Material=Enum.Material.Metal
    console.Transparency=1 -- exact R5 console shell already mounted
    console:SetAttribute("BR_VisualKey","station.console")
    console:SetAttribute("BR_StationIndex",index)
    local state = {cube = cube, console = console, home = home, index = index, tutorial=0, nextAction = 0, token = 0, applied = {}, layout=layout, forwardSign=layout.direction}
    states[player] = state
    player.RespawnLocation = spawn
    player:SetAttribute("BR_Station", index)
    reset(state, player)
    player:SetAttribute("BR_TutorialStep",0)
    local label=string.format("Bancada %02d • %s",index,player.DisplayName)
    sign(console,label,Color3.fromRGB(0,229,255),4)
    for _,object in ipairs({cube,console}) do object:SetAttribute("BR_OwnerUserId",player.UserId); object:SetAttribute("BR_StationIndex",index) end
    local function control(name, offset, color)
        return part(name .. "_" .. player.UserId, Vector3.new(3, 2, 3), console.Position + Vector3.new(offset, 0, 0), color, true)
    end
    local activate = control("Activate", 5, Color3.fromRGB(45, 140, 85))
    local restart = control("Reset", -5, Color3.fromRGB(145, 65, 65))
    state.activate, state.restart = activate, restart
    for _,object in ipairs({activate,restart}) do object:SetAttribute("BR_OwnerUserId",player.UserId); object:SetAttribute("BR_StationIndex",index) end
    sign(activate,"ATIVAR",Color3.fromRGB(49,219,134),2.2)
    sign(restart,"REINICIAR",Color3.fromRGB(255,176,32),2.2)
    local applyPrompt=prompt(console,"Aplicar",label,Enum.KeyCode[Controls.KEYS.apply],"apply",player.UserId,RANGE)
    applyPrompt.Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor,state,console,applyPrompt,RANGE) then return end
        if not state.selected or not Inventory.has(actor,state.selected) then msg(actor, "Extraia ou equipe uma propriedade primeiro."); return end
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
        tutorial(actor,state,"apply")
        local recipe = Combinations.resolve(nextIds)
        if #nextIds == 2 then
            Inventory.recordRecipe(actor,Combinations.key(nextIds))
            msg(actor, "Combinação criada: " .. recipe.label .. ". Ative com F.")
            visualEvent(actor,"combination",Combinations.key(nextIds),cube,console)
        else
            msg(actor, "Aplicado! Ative com F ou extraia outra propriedade.")
            visualEvent(actor,"transfer",state.selected,cube,console)
        end
    end)
    local activation=prompt(activate,"Ativar",label,Enum.KeyCode[Controls.KEYS.activate],"activate",player.UserId,RANGE)
    activation.Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor,state,activate,activation,RANGE) then return end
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
        cube:SetAttribute("BR_EffectPulse",(cube:GetAttribute("BR_EffectPulse") or 0)+1)
        Inventory.activated(actor,Combinations.key(state.applied))
        tutorial(actor,state,"activate")
        msg(actor, "Efeito ativado: " .. recipe.label)
    end)
    local resetPrompt=prompt(restart,"Reiniciar",label,Enum.KeyCode[Controls.KEYS.reset],"reset",player.UserId,RANGE)
    resetPrompt.Triggered:Connect(function(actor)
        if actor == player and allowed(actor,state,restart,resetPrompt,RANGE) then
            reset(state,actor)
            msg(actor,"Bancada reiniciada. Extraia ou equipe uma propriedade.")
        end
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
    local nextPlayer=slots.release(player,function(p) return p.Parent==Players end)
    local state = states[player]
    if not state then return end
    states[player]=nil
    if state.charConnection then state.charConnection:Disconnect() end
    if state.spawnConnection then state.spawnConnection:Disconnect() end
    if state.deathConnection then state.deathConnection:Disconnect() end
    Effects.clear(state)
    state.cube:Destroy()
    state.console:Destroy()
    state.activate:Destroy()
    state.restart:Destroy()
    if nextPlayer then setup(nextPlayer) end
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
            if not C.cubeInside(pos.X,pos.Y,pos.Z,state.layout) then
                reset(state, player)
                msg(player, "Cubo recuperado. Extraia novamente.")
            else
                local velocity = cube.AssemblyLinearVelocity
                local angular=cube.AssemblyAngularVelocity
                if not C.finite(velocity.Magnitude) or not C.finite(angular.Magnitude) then reset(state,player)
                elseif not cube:CanSetNetworkOwnership() then reset(state,player)
                else
                    if cube:GetNetworkOwner()~=nil then cube:SetNetworkOwner(nil) end
                    if velocity.Magnitude > 90 then cube.AssemblyLinearVelocity = velocity.Unit * 90 end
                    if angular.Magnitude>25 then cube.AssemblyAngularVelocity=angular.Unit*25 end
                end
            end
        end
    end
end)

-- Environmental and duel impact services are mutually exclusive.
Impact.start(world, function(player, id)
    if id == "Applied" then
        local state = states[player]
        return state and Combinations.resolve(state.applied) or nil
    end
    return Combinations.recipes[id]
end, function(player) return Arena.isEngaged(player) or not Inventory.ready(player) or not Guard.allowed(player) end, floors.TRAIN,MissionRuntime.training)
Arena.start(world, function(player) return Impact.isActive(player) or not Inventory.ready(player) end,Impact.isActive)
Guard.start(function(p) return Impact.isActive(p) or Arena.isDown(p) end,Arena.isActive)
Regions.start(world)
World.finalizeCollisionGroups()
World.startRecovery(spawn,function(player) return Impact.isActive(player) or Arena.isActive(player) end)
-- Optional mission binding must not interrupt the established world/PvP/recovery startup.
local missionOK,missionWhy=pcall(function() return MissionRuntime.start(world,floors,Impact.trainingAnchors(),Inventory,Impact.isActive,Arena.isEngaged,C) end)
if not missionOK then warn("[BR031] Mission binding blocked",missionWhy) end

world:SetAttribute("BR_GameplayReady",true)
World.startUrbanRebuild(world)
