-- Same-place exploration only; unbound until actual approved anchors and safe destinations exist.
local Players=game:GetService('Players')
local Guard=require(script.Parent:WaitForChild('ActionGuard'))
local P={}
local function anchor(p,root)
    return p and p:IsA('BasePart') and p.Anchored and p:IsDescendantOf(root) and p:GetAttribute('BR_ApprovedPortal')==true
end
local function visible(c,from)
    local head=c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
    if not head or not head:IsA("BasePart") then return false end
    local delta=from.Position-head.Position
    if delta.Magnitude<.05 then return true end
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c}
    local hit=workspace:Raycast(head.Position,delta,params)
    return not hit or hit.Instance==from
end
function P.bind(pairsList,ready,blocked,safeFloor,approvedRoot)
    assert(type(pairsList)=='table' and #pairsList>0 and #pairsList<=16 and type(ready)=='function' and type(blocked)=='function' and type(safeFloor)=='function','Invalid portal configuration')
    assert(approvedRoot and approvedRoot.Name=='BR008_Integrated' and approvedRoot:IsDescendantOf(workspace) and approvedRoot:GetAttribute('BR_Placements')==121 and approvedRoot:GetAttribute('BR_Colliders')==581,'Approved district required')
    local used={};local connections={};local prompts={};local last={}
    -- Validate the entire pair list before creating anything.
    for _,pair in ipairs(pairsList) do
        local a,b=pair[1],pair[2]
        assert(a~=b and anchor(a,approvedRoot) and anchor(b,approvedRoot) and not used[a] and not used[b],'Invalid or duplicate portal anchors')
        used[a]=true;used[b]=true
    end
    local function add(from,to)
        local prompt=Instance.new('ProximityPrompt');table.insert(prompts,prompt)
        prompt.ActionText='Travel';prompt.ObjectText='Transit Portal';prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=true;prompt.Enabled=false;prompt.Parent=from
        table.insert(connections,prompt.Triggered:Connect(function(player)
            if player.Parent~=Players or not ready(player) or blocked(player) or not anchor(from,approvedRoot) or not anchor(to,approvedRoot) or not Guard.near(player,from,8) or not prompt.Enabled or prompt.Parent~=from then return end
            local now=os.clock();if now-(last[player] or -math.huge)<3 then return end
            local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local r=c and c:FindFirstChild('HumanoidRootPart')
            if not h or h.Health<=0 or h.Sit or not r or r.Anchored or not visible(c,from) then return end
            local target=safeFloor(to.Position,player);if not target then return end
            local previous=c:GetPivot()
            local ok=pcall(function() c:PivotTo(target);r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero;Guard.rebase(player) end)
            if ok then last[player]=now else pcall(function() c:PivotTo(previous);Guard.rebase(player) end) end
        end))
    end
    local ok,why=pcall(function()
        for _,pair in ipairs(pairsList) do add(pair[1],pair[2]);add(pair[2],pair[1]) end
        table.insert(connections,Players.PlayerRemoving:Connect(function(p) last[p]=nil end))
        for _,prompt in ipairs(prompts) do prompt.Enabled=true end
    end)
    if not ok then for _,c in ipairs(connections) do c:Disconnect() end;for _,p in ipairs(prompts) do p:Destroy() end;error(why,0) end
    return connections
end
return table.freeze(P)
