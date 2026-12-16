-- Presentation only. A local prompt change is not authorization; server rechecks cooldown and LOS.
-- No tagged points exist until the approved server binder is called.
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local Http=game:GetService("HttpService")
local player=Players.LocalPlayer
local tracked={}
local tag="BR_CrystalPromptR03"
local connections={}
local function decode(name)
    local ok,value=pcall(function() return Http:JSONDecode(player:GetAttribute(name) or "{}") end)
    return ok and type(value)=="table" and value or {}
end
local function refresh()
    if next(tracked)==nil then return end
    local cooldown=decode("BR_CrystalAvailabilityR03")
    local view=decode("BR_ResearchR03")
    local ready=view.collectionEnabled==true and type(view.drops)=="number" and view.drops<20
    local blocked=player:GetAttribute("BR_LocalMenuOpen")==true or player:GetAttribute("BR_LocalInventoryOpen")==true or player:GetAttribute("BR_LocalMissionsOpen")==true or player:GetAttribute("BR_Ragdoll")==true or player:GetAttribute("BR_DuelMode")=="match" or player:GetAttribute("BR_DuelMode")=="queue"
    local now=workspace:GetServerTimeNow()
    for prompt in pairs(tracked) do
        if not prompt.Parent then tracked[prompt]=nil
        else
            local id=prompt:GetAttribute("BR_CrystalPointR03");local deadline=type(id)=="string" and cooldown[id] or nil
            prompt.Enabled=prompt:GetAttribute("BR_CrystalActiveR03")==true and ready and not blocked and type(id)=="string" and (type(deadline)~="number" or now>=deadline)
        end
    end
end
local function add(obj) if obj:IsA("ProximityPrompt") then tracked[obj]=true;refresh() end end
for _,obj in ipairs(CollectionService:GetTagged(tag)) do add(obj) end
table.insert(connections,CollectionService:GetInstanceAddedSignal(tag):Connect(add))
table.insert(connections,CollectionService:GetInstanceRemovedSignal(tag):Connect(function(obj) tracked[obj]=nil end))
for _,name in ipairs({"BR_CrystalAvailabilityR03","BR_ResearchR03","BR_LocalMenuOpen","BR_LocalInventoryOpen","BR_LocalMissionsOpen","BR_Ragdoll","BR_DuelMode"}) do table.insert(connections,player:GetAttributeChangedSignal(name):Connect(refresh)) end
local running=true
task.spawn(function() while running do task.wait(1);if running then refresh() end end end)
script.Destroying:Connect(function() running=false;for _,c in ipairs(connections) do c:Disconnect() end end)
