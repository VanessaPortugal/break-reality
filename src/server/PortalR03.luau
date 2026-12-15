-- Same-place exploration only. PvP continues through the existing ArenaService.
local Players=game:GetService('Players')
local Guard=require(script.Parent:WaitForChild('ActionGuard'))
local P={}
function P.bind(pairsList,ready,blocked,safeFloor)
    local last={};local used={};local connections={}
    local function add(from,to)
        assert(from:IsA('BasePart') and to:IsA('BasePart') and from.Anchored and to.Anchored and from:IsDescendantOf(workspace) and to:IsDescendantOf(workspace),'Invalid portal anchors')
        assert(from:GetAttribute('BR_ApprovedPortal')==true and to:GetAttribute('BR_ApprovedPortal')==true and not used[from],'Portal approval or uniqueness missing')
        used[from]=true
        local prompt=Instance.new('ProximityPrompt');prompt.ActionText='Travel';prompt.ObjectText='Transit Portal';prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=true;prompt.Parent=from
        table.insert(connections,prompt.Triggered:Connect(function(player)
            if player.Parent~=Players or not ready(player) or blocked(player) or not Guard.near(player,from,8) or not prompt.Enabled or not to:IsDescendantOf(workspace) then return end
            local now=os.clock();if now-(last[player] or -math.huge)<3 then return end
            local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local r=c and c:FindFirstChild('HumanoidRootPart')
            if not h or h.Health<=0 or h.Sit or not r or r.Anchored then return end
            -- Safe-floor callback checks the real target, headroom and destination zone.
            local target=safeFloor(to.Position,player);if not target then return end
            local previous=c:GetPivot();last[player]=now
            local ok=pcall(function() c:PivotTo(target);r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero;Guard.rebase(player) end)
            if not ok then pcall(function() c:PivotTo(previous);Guard.rebase(player) end) end
        end))
    end
    for _,pair in ipairs(pairsList) do add(pair[1],pair[2]);add(pair[2],pair[1]) end
    table.insert(connections,Players.PlayerRemoving:Connect(function(p) last[p]=nil end))
    return connections
end
return table.freeze(P)
