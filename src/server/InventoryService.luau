-- Authoritative profile access; persistence is injected by the server bootstrap.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local HttpService=game:GetService("HttpService")
local Rules=require(script.Parent:WaitForChild("ProgressionRules"))
local Research=require(script.Parent:WaitForChild("ResearchSessionR03"))
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("WorldConfig"))
local Inventory={}
local profiles, requests={},{}
local started=false
local persistence
local preferenceRequests={}
local function active(player)
    return persistence and persistence.ready(player) and profiles[player] or nil
end
local function sync(player,s)
    if player.Parent~=Players then return false end
    local view,extension=Research.sync(player,Rules.export(s))
    if not view then
        profiles[player]=nil;player:SetAttribute("BR_Inventory",nil);player:SetAttribute("BR_ResearchR03",nil)
        player:Kick("Research profile failed validation. No data was replaced.");return false
    end
    player:SetAttribute("BR_Inventory",HttpService:JSONEncode(view))
    player:SetAttribute("BR_ResearchR03",HttpService:JSONEncode(extension))
    player:SetAttribute("BR_CrystalAvailabilityR03",HttpService:JSONEncode(Research.collectionView(player)))
    return true
end
local function status(player,message)
    if player.Parent==Players then player:SetAttribute("BR_InventoryStatus",message) end
end
local function setup(player,profile,preferences)
    if profiles[player] or player.Parent~=Players then return end
    profiles[player]=profile
    -- Keep original reset-on-spawn selection semantics.
    Rules.clear(profile)
    player:SetAttribute("BR_LocalQuality",preferences.quality)
    player:SetAttribute("BR_LocalReducedMotion",preferences.reducedMotion)
    sync(player,profile)
    status(player,"Explore the cores and complete challenges.")
end
function Inventory.ready(player)
    return active(player)~=nil
end
function Inventory.has(player,id)
    local s=active(player)
    return s~=nil and Rules.isProperty(id) and s.discovered[id]==true
end
function Inventory.discover(player,id)
    local s=active(player)
    if not s then return false end
    if Rules.discover(s,id) then sync(player,s); status(player,"New property discovered!") end
    return Inventory.has(player,id)
end
function Inventory.equip(player,id)
    local s=active(player)
    if not s or not Rules.equip(s,id) then return false end
    sync(player,s)
    return true
end
function Inventory.clear(player)
    local s=active(player)
    if s and Rules.clear(s) then sync(player,s) end
end
function Inventory.recordRecipe(player,key)
    local s=active(player)
    if s and Rules.recordRecipe(s,key) then sync(player,s); status(player,"New recipe registered!") end
end
function Inventory.activated(player,key)
    local s=active(player)
    if not s then return end
    local legacyChanged=Rules.activated(s,key)
    if not sync(player,s) then return end
    local recorded=Research.experiment(player,key)
    if recorded then sync(player,s);status(player,"Experiment recorded.")
    elseif legacyChanged then status(player,"Challenge completed! Rewards received.") end
end
-- Retain the historical API for compatibility, but never issue a03_* again.
-- ProgressionRules/PersistenceRules still decode the original earned awards.
function Inventory.mission(_player,_id)
    return false
end
-- Server-only bridge for validated collectible callbacks. No grant RemoteEvent.
function Inventory.refreshResearch(player)
    local s=active(player);return s~=nil and sync(player,s)
end
-- Detached copy for trusted diagnostics; never exposed as a client grant.
function Inventory.export(player)
    local s=active(player)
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
    if player.Parent~=Players or not active(player) then return false end
    local now=os.clock()
    if now-(requests[player] or -math.huge)<0.25 then return false end
    requests[player]=now
    return true
end
function Inventory.start(world,blocked,onEquip,adapter,registry,alphaAccess)
    assert(not started,"Inventory already started")
    started=true
    persistence=assert(adapter,"Missing persistence adapter")
    Players.PlayerRemoving:Connect(function(player) profiles[player]=nil; requests[player]=nil; preferenceRequests[player]=nil end)
    persistence.start(setup,alphaAccess)
    local remote=Instance.new("RemoteEvent")
    remote.Name="BR_InventoryAction"
    remote.Parent=shared
    remote.OnServerEvent:Connect(function(player,action,id,...)
        if not request(player) then return end
        if action=="preference" then
            if player.Parent~=Players or select("#",...)~=1 or not active(player) or blocked(player) then return end
            local now=os.clock()
            if now-(preferenceRequests[player] or -math.huge)<0.25 then return end
            preferenceRequests[player]=now
            persistence.preference(player,id,(...))
            return
        end
        if select("#",...)~=0 or action~="equip" or not Rules.isProperty(id) then return end
        if blocked(player) or not liveRoot(player) or not Inventory.has(player,id) then
            status(player,"Selection unavailable or property not discovered.")
            return
        end
        -- The bootstrap owns the laboratory selection and calls Inventory.equip.
        if onEquip(player,id) then status(player,"Property equipped.") else status(player,"Station unavailable.") end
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
    prompt.ActionText="Investigate"
    prompt.ObjectText="Exploration Terminal"
    prompt.MaxActivationDistance=9
    prompt:SetAttribute("BR_PromptKind","terminal"); prompt:SetAttribute("BR_OwnerUserId",0)
    prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton; prompt.ClickablePrompt=true
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.RequiresLineOfSight=false
    prompt.Parent=terminal
    if registry then registry.register("ExplorationBeacon",prompt,terminal,0,9) end
    prompt.Triggered:Connect(function(player)
        if not request(player) or blocked(player) or (registry and not registry.allowed("ExplorationBeacon",player,terminal,prompt)) or not terminal:IsDescendantOf(workspace) or not terminal.Anchored or not prompt.Enabled or prompt.Parent~=terminal then return end
        local root=liveRoot(player)
        if not root or not ((root.Position-terminal.Position).Magnitude<=9) then return end
        local s=active(player)
        if not s then return end
        if Rules.explore(s) then sync(player,s); status(player,"Terminal discovered! Challenge reward recorded.")
        else status(player,"Terminal already registered.") end
    end)
end
return table.freeze(Inventory)
