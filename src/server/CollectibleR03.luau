-- Server adapter. No call from bootstrap until real approved anchors clear Studio QA.
-- No placeholder, client-provided rarity, reward, token or position.
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local Http=game:GetService("HttpService")
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Session=require(script.Parent:WaitForChild("ResearchSessionR03"))
local C={}
local bound=false
local function visible(player,part)
    local ch=player.Character;local head=ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
    if not head or not head:IsA("BasePart") then return false end
    local delta=part.Position-head.Position
    if delta.Magnitude>10 then return false end
    if delta.Magnitude<.05 then return true end
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={ch}
    local hit=workspace:Raycast(head.Position,delta,params)
    return hit==nil or hit.Instance==part
end
function C.bind(points,ready,blocked,sync,approvedRoot)
    assert(not bound and type(points)=="table" and #points>=4 and #points<=128,"Need four verified distinct points; bind once")
    assert(type(ready)=="function" and type(blocked)=="function" and type(sync)=="function","Missing trusted callbacks")
    assert(approvedRoot and approvedRoot.Name=="BR008_Integrated" and approvedRoot:IsDescendantOf(workspace) and approvedRoot:GetAttribute("BR_Placements")==121 and approvedRoot:GetAttribute("BR_Meshes")==1052,"BR008 assembly not verified")
    local ids,anchors,prepared={},{},{}
    -- Validate ALL before creating prompts. Attributes must come from the future approval adapter,
    -- never from the client or an unverified scene; the present Stage03 sets none.
    for _,point in ipairs(points) do
        assert(type(point.id)=="string" and #point.id<=96 and point.id:match("^[%w_%-]+$") and not ids[point.id],"Invalid crystal ID")
        local part=point.anchor;assert(part and part:IsA("BasePart") and part.Anchored and part:IsDescendantOf(approvedRoot) and not anchors[part],"Distinct approved anchor required")
        assert(part:GetAttribute("BR_ApprovedCollectible")==true and part:GetAttribute("BR_CollectiblePointId")==point.id,"Collectible art not approved")
        local species=point.species
        if species~=nil then assert(type(species)=="string" and #species<=96 and species:match("^[%w_%-]+$"),"Invalid approved species") end
        ids[point.id]=species or true;anchors[part]=true
        table.insert(prepared,{id=point.id,anchor=part})
    end
    local rng=Random.new();local connections={};local prompts={}
    local ok,why=pcall(function()
    for _,point in ipairs(prepared) do
        local part=point.anchor
        local prompt=Instance.new("ProximityPrompt");prompt.Name="BR_CrystalPromptR03";prompt.ActionText="Collect";prompt.ObjectText="Anomaly Crystal";prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=true;prompt.Enabled=false
        table.insert(prompts,prompt);prompt:SetAttribute("BR_CrystalPointR03",point.id);prompt:SetAttribute("BR_CrystalActiveR03",false);prompt.Parent=part;CollectionService:AddTag(prompt,"BR_CrystalPromptR03")
        table.insert(connections,prompt.Triggered:Connect(function(player)
            if player.Parent~=Players or not ready(player) or blocked(player) or not prompt.Enabled or prompt:GetAttribute("BR_CrystalActiveR03")~=true or prompt.Parent~=part or not part:IsDescendantOf(approvedRoot) or part:GetAttribute("BR_CollectiblePointId")~=point.id or not Guard.near(player,part,8) or not visible(player,part) then return end
            local ok,r=Session.collect(player,point.id,Http:GenerateGUID(false),rng:NextNumber(),workspace:GetServerTimeNow(),rng:NextInteger(60,120))
            if not ok then return end
            sync(player)
            player:SetAttribute("BR_InventoryStatus","Crystal collected: "..r)
            -- Never destroy/disable the shared prompt on a successful individual pickup.
        end))
    end
    for _,prompt in ipairs(prompts) do prompt:SetAttribute("BR_CrystalActiveR03",true);prompt.Enabled=true end
    Session.configureCollection(ids)
    end)
    if not ok then
        for _,connection in ipairs(connections) do connection:Disconnect() end
        for _,prompt in ipairs(prompts) do prompt:Destroy() end
        error(why,0)
    end
    bound=true;return connections
end
return table.freeze(C)
