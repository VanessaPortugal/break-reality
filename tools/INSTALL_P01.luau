-- Execute ONLY in Roblox Studio Command Bar, in Edit mode, in a NEW local Baseplate.
-- Generated from the three P01 source files. No network or publishing.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing")
local rs = game:GetService("ReplicatedStorage")
local ss = game:GetService("ServerScriptService")
local sp = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
for _, parent in {rs, ss, sp} do
    assert(not parent:FindFirstChild("BreakReality"), "Existing BreakReality folder; use a fresh Baseplate")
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
    {parent = ss, class = "Script", name = "Prototype", source = [====[
-- P01: server-authoritative extraction, transfer, activation and reset.
-- No paid assets, remotes, persistence, PvP or external services.
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Properties = require(ReplicatedStorage:WaitForChild("BreakReality"):WaitForChild("Properties"))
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
local function clearEffects(state)
    state.token += 1
    for _, child in state.cube:GetChildren() do
        if child.Name == "BR_Force" or child.Name == "BR_Attachment" then child:Destroy() end
    end
    state.cube.CustomPhysicalProperties = nil
end
local function reset(state, player)
    clearEffects(state)
    local cube = state.cube
    cube.Anchored = true
    cube.CFrame = CFrame.new(state.home)
    cube.AssemblyLinearVelocity = Vector3.zero
    cube.AssemblyAngularVelocity = Vector3.zero
    cube.Color = Color3.fromRGB(220, 225, 235)
    state.selected, state.applied = nil, nil
    player:SetAttribute("BR_ReadyAt", state.nextAction)
    player:SetAttribute("BR_Selected", "—")
    player:SetAttribute("BR_Applied", "—")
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
    local state = {cube = cube, console = console, home = home, index = index, nextAction = 0, token = 0}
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
        clearEffects(state)
        cube.Anchored = true
        cube.CFrame = CFrame.new(home)
        cube.AssemblyLinearVelocity = Vector3.zero
        cube.AssemblyAngularVelocity = Vector3.zero
        state.applied = state.selected
        cube.Color = Properties[state.applied].color
        actor:SetAttribute("BR_Applied", Properties[state.applied].label)
        msg(actor, "Aplicado! Ative com F.")
    end)
    prompt(activate, "Ativar", label, Enum.KeyCode.F).Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor, state, activate) then return end
        if not state.applied then msg(actor, "Aplique uma propriedade primeiro."); return end
        if not ready(actor, state) then return end
        clearEffects(state)
        cube.Anchored = true
        cube.CFrame = CFrame.new(home)
        cube.AssemblyLinearVelocity = Vector3.zero
        cube.AssemblyAngularVelocity = Vector3.zero
        cube.Anchored = false
        local canSet = cube:CanSetNetworkOwnership()
        if not canSet then reset(state, actor); msg(actor, "Objeto indisponível; tente novamente."); return end
        cube:SetNetworkOwner(nil)
        local mass = cube.AssemblyMass
        local id = state.applied
        local def = Properties[id]
        if id == "Elasticity" then
            cube.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, def.bounce, 1, 100)
            cube:ApplyImpulse(Vector3.new(0, 60, 0) * cube.AssemblyMass)
        elseif id == "Antigravity" then
            local a = Instance.new("Attachment")
            a.Name, a.Parent = "BR_Attachment", cube
            local force = Instance.new("VectorForce")
            force.Name = "BR_Force"
            force.Attachment0 = a
            force.RelativeTo = Enum.ActuatorRelativeTo.World
            force.ApplyAtCenterOfMass = true
            force.Force = Vector3.new(0, mass * workspace.Gravity, 0)
            force.Parent = cube
            cube:ApplyImpulse(Vector3.new(0, 10, 0) * mass)
            local token = state.token
            task.delay(def.duration, function()
                if states[player] == state and state.token == token then clearEffects(state) end
            end)
        elseif id == "Propulsion" then
            cube:ApplyImpulse(Vector3.new(0, 12, def.speed) * mass)
        end
        msg(actor, "Efeito ativado: " .. def.label)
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
    clearEffects(state)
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
label.Size = UDim2.new(0.92, 0, 0, 104)
label.Position = UDim2.new(0.04, 0, 0, 12)
label.BackgroundColor3 = Color3.fromRGB(18, 27, 43)
label.BackgroundTransparency = 0.13
label.TextColor3 = Color3.fromRGB(235, 245, 255)
label.TextWrapped = true
label.TextScaled = true
local constraint = Instance.new("UITextSizeConstraint")
constraint.MinTextSize, constraint.MaxTextSize = 12, 18
constraint.Parent = label
label.Font = Enum.Font.GothamMedium
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = label
local function refresh()
    label.Text = string.format("BREAK REALITY | P01 • Bancada %s\nExtraído: %s | Aplicado: %s\n%s",
        tostring(player:GetAttribute("BR_Station") or "—"),
        tostring(player:GetAttribute("BR_Selected") or "—"),
        tostring(player:GetAttribute("BR_Applied") or "—"),
        tostring(player:GetAttribute("BR_Status") or "Carregando…") .. string.format("\nRecarga: %.1fs", math.max(0, (player:GetAttribute("BR_ReadyAt") or 0) - workspace:GetServerTimeNow())))
end
for _, name in {"BR_Station", "BR_Selected", "BR_Applied", "BR_Status"} do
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
local staged = {}
local ok, err = pcall(function()
    for _, spec in specs do
        local folder = Instance.new("Folder")
        folder.Name = "BreakReality"
        table.insert(staged, folder)
        local scriptObject = Instance.new(spec.class)
        scriptObject.Name = spec.name
        scriptObject.Source = spec.source
        scriptObject.Parent = folder
    end
    for i, spec in specs do staged[i].Parent = spec.parent end
end)
if not ok then for _, folder in staged do folder:Destroy() end; error(err) end
-- Remove only the default Baseplate spawn in this disposable test place, if present.
local defaultSpawn = workspace:FindFirstChild("SpawnLocation")
if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn.Enabled = false end
print("BREAK REALITY P01 installed. Save locally, then Play. No publication.")
