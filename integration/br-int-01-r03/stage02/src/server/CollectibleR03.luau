-- Server adapter; register only real approved crystal anchors after verified art mount.
-- No placeholder crystals, no client-provided reward, position, rarity or token.
local Players=game:GetService('Players')
local Http=game:GetService('HttpService')
local Guard=require(script.Parent:WaitForChild('ActionGuard'))
local Session=require(script.Parent:WaitForChild('ResearchSessionR03'))
local C={}
function C.bind(points,ready,blocked,sync)
    local rng=Random.new();local ledger={};local seen={};local connections={}
    for _,point in ipairs(points) do
        assert(type(point.id)=='string' and point.id:match('^[%w_%-]+$') and not seen[point.id],'Invalid crystal point')
        seen[point.id]=true
        local part=point.anchor;assert(part:IsA('BasePart') and part.Anchored and part:IsDescendantOf(workspace),'Unverified crystal anchor')
        assert(part:GetAttribute('BR_ApprovedCollectible')==true,'Collectible art not approved')
        local prompt=Instance.new('ProximityPrompt');prompt.ActionText='Collect';prompt.ObjectText='Anomaly Crystal';prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=true;prompt.Parent=part
        table.insert(connections,prompt.Triggered:Connect(function(player)
            if player.Parent~=Players or not ready(player) or blocked(player) or not Guard.near(player,part,8) or not prompt.Enabled then return end
            local key=tostring(player.UserId)..':'..point.id;local now=os.clock();if now<(ledger[key] or 0) then return end
            local token=Http:GenerateGUID(false)
            local ok,r=Session.collect(player,point.id,token,rng:NextNumber())
            if not ok then return end
            ledger[key]=now+rng:NextInteger(60,120);sync(player)
            player:SetAttribute('BR_InventoryStatus','Crystal collected: '..r)
        end))
    end
    return connections
end
return table.freeze(C)
