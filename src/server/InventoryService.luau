-- Session-only authoritative profile store. No DataStore, HTTP requests, client grants or paid items.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local HttpService=game:GetService("HttpService")
local Rules=require(script.Parent:WaitForChild("ProgressionRules"))
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("WorldConfig"))
local Inventory={}
local profiles, requests={},{}
local started=false
local function sync(player,s)
    if player.Parent==Players then player:SetAttribute("BR_Inventory",HttpService:JSONEncode(Rules.snapshot(s))) end
end
local function status(player,message)
    if player.Parent==Players then player:SetAttribute("BR_InventoryStatus",message) end
end
local function setup(player)
    if profiles[player] or player.Parent~=Players then return end
    profiles[player]=Rules.new()
    sync(player,profiles[player])
    status(player,"Explore os núcleos e complete desafios.")
end
function Inventory.has(player,id)
    local s=profiles[player]
    return s~=nil and Rules.isProperty(id) and s.discovered[id]==true
end
function Inventory.discover(player,id)
    local s=profiles[player]
    if not s then return false end
    if Rules.discover(s,id) then sync(player,s); status(player,"Nova propriedade descoberta!") end
    return Inventory.has(player,id)
end
function Inventory.equip(player,id)
    local s=profiles[player]
    if not s or not Rules.equip(s,id) then return false end
    sync(player,s)
    return true
end
function Inventory.clear(player)
    local s=profiles[player]
    if s and Rules.clear(s) then sync(player,s) end
end
function Inventory.recordRecipe(player,key)
    local s=profiles[player]
    if s and Rules.recordRecipe(s,key) then sync(player,s); status(player,"Nova receita registrada!") end
end
function Inventory.activated(player,key)
    local s=profiles[player]
    if s and Rules.activated(s,key) then sync(player,s); status(player,"Desafio concluído! Recompensas recebidas.") end
end
-- Future P08 adapter may read a detached record; no save/load is implemented here.
function Inventory.export(player)
    local s=profiles[player]
    return s and Rules.export(s) or nil
end
local function liveRoot(player)
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health<=0 or not root or not root:IsA("BasePart") or root.Anchored then return nil end
    return root
end
local function request(player)
    if player.Parent~=Players or not profiles[player] then return false end
    local now=os.clock()
    if now-(requests[player] or -math.huge)<0.25 then return false end
    requests[player]=now
    return true
end
function Inventory.start(world,blocked,onEquip)
    assert(not started,"Inventory already started")
    started=true
    Players.PlayerAdded:Connect(setup)
    Players.PlayerRemoving:Connect(function(player) profiles[player]=nil; requests[player]=nil end)
    for _,player in ipairs(Players:GetPlayers()) do setup(player) end
    local remote=Instance.new("RemoteEvent")
    remote.Name="BR_InventoryAction"
    remote.Parent=shared
    remote.OnServerEvent:Connect(function(player,action,id,...)
        if not request(player) or select("#",...)~=0 or action~="equip" or not Rules.isProperty(id) then return end
        if blocked(player) or not liveRoot(player) or not Inventory.has(player,id) then
            status(player,"Seleção indisponível ou propriedade não descoberta.")
            return
        end
        -- The bootstrap owns the laboratory selection and calls Inventory.equip.
        if onEquip(player,id) then status(player,"Propriedade equipada.") else status(player,"Bancada indisponível.") end
    end)
    local terminal=Instance.new("Part")
    terminal.Name="ExplorationBeacon"
    terminal.Size=Vector3.new(5,5,5)
    terminal.Position=Vector3.new(C.TERMINAL.x,C.TERMINAL.y,C.TERMINAL.z)
    terminal.Anchored=true
    terminal.Color=Color3.fromRGB(70,190,125)
    terminal.Material=Enum.Material.Neon
    terminal:SetAttribute("BR_VisualKey","challenge.explore_beacon")
    terminal.Parent=world
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText="Investigar"
    prompt.ObjectText="Terminal de exploração"
    prompt.MaxActivationDistance=12
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.RequiresLineOfSight=false
    prompt.Parent=terminal
    prompt.Triggered:Connect(function(player)
        if not request(player) or blocked(player) or not terminal:IsDescendantOf(workspace) then return end
        local root=liveRoot(player)
        if not root or not ((root.Position-terminal.Position).Magnitude<=12) then return end
        local s=profiles[player]
        if not s then return end
        if Rules.explore(s) then sync(player,s); status(player,"Terminal descoberto! Desafio e recompensa registrados.")
        else status(player,"Terminal já registrado.") end
    end)
end
return table.freeze(Inventory)
