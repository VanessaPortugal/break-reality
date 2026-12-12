-- P01: server-authoritative extraction, transfer, activation and reset.
-- No paid assets, remotes, persistence, PvP or external services.
local Players = game:GetService("Players")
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
    state.last = -math.huge
    player:SetAttribute("BR_Selected", "—")
    player:SetAttribute("BR_Applied", "—")
    msg(player, "Extraia uma propriedade de um núcleo colorido.")
end

part("Floor", Vector3.new(180, 1, 120), Vector3.new(0, -0.5, 0), Color3.fromRGB(35, 44, 61), true)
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
        if not state or not near(player, p) then return end
        local now = os.clock()
        if now - state.last < COOLDOWN then msg(player, "Aguarde a recarga."); return end
        state.last = now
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
    if not index then msg(player, "Laboratório cheio. Teste em outro servidor."); return end
    stations[index] = player
    local x = ((index - 1) % 4 - 1.5) * 28
    local z = math.floor((index - 1) / 4) * 26 + 3
    local home = Vector3.new(x, 3, z)
    local cube = part("Cube_" .. player.UserId, Vector3.new(3, 3, 3), home, Color3.fromRGB(220, 225, 235), true)
    local console = part("Console_" .. player.UserId, Vector3.new(4, 2, 3), home + Vector3.new(0, -1, -6), Color3.fromRGB(41, 102, 103), true)
    local state = {cube = cube, console = console, home = home, index = index, last = -math.huge, token = 0}
    states[player] = state
    player.RespawnLocation = spawn
    player:SetAttribute("BR_Station", index)
    reset(state, player)
    local label = "Bancada " .. index
    prompt(console, "Aplicar", label, Enum.KeyCode.E).Triggered:Connect(function(actor)
        if actor ~= player or not near(actor, console) then return end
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
    prompt(console, "Ativar", label, Enum.KeyCode.F).Triggered:Connect(function(actor)
        if actor ~= player or not near(actor, console) then return end
        if not state.applied then msg(actor, "Aplique uma propriedade primeiro."); return end
        local now = os.clock()
        if now - state.last < COOLDOWN then msg(actor, "Aguarde a recarga."); return end
        state.last = now
        clearEffects(state)
        cube.Anchored = true
        cube.CFrame = CFrame.new(home)
        cube.AssemblyLinearVelocity = Vector3.zero
        cube.AssemblyAngularVelocity = Vector3.zero
        cube.Anchored = false
        cube:SetNetworkOwner(nil)
        local mass = cube.AssemblyMass
        local id = state.applied
        local def = Properties[id]
        if id == "Elasticity" then
            cube.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, def.bounce, 1, 100)
            cube:ApplyImpulse(Vector3.new(0, 60, 0) * mass)
        elseif id == "Antigravity" then
            local a = Instance.new("Attachment")
            a.Name, a.Parent = "BR_Attachment", cube
            local force = Instance.new("VectorForce")
            force.Name = "BR_Force"
            force.Attachment0 = a
            force.RelativeTo = Enum.ActuatorRelativeTo.World
            force.ApplyAtCenterOfMass = true
            force.Force = Vector3.new(0, mass * workspace.Gravity * 0.95, 0)
            force.Parent = cube
            cube:ApplyImpulse(Vector3.new(0, 15, 0) * mass)
            local token = state.token
            task.delay(def.duration, function()
                if states[player] == state and state.token == token then clearEffects(state) end
            end)
        elseif id == "Propulsion" then
            cube:ApplyImpulse(Vector3.new(0, 12, def.speed) * mass)
        end
        msg(actor, "Efeito ativado: " .. def.label)
    end)
    prompt(console, "Reiniciar", label, Enum.KeyCode.R).Triggered:Connect(function(actor)
        if actor == player and near(actor, console) then reset(state, actor) end
    end)
    player.CharacterAdded:Connect(function()
        if states[player] == state then reset(state, player) end
    end)
end
Players.PlayerAdded:Connect(setup)
for _, player in Players:GetPlayers() do setup(player) end
Players.PlayerRemoving:Connect(function(player)
    local state = states[player]
    if not state then return end
    states[player], stations[state.index] = nil, nil
    clearEffects(state)
    state.cube:Destroy()
    state.console:Destroy()
end)
