-- Server recovery from actual physical floors; never checkpoints a decorative mesh.
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local Guard=require(script.Parent:WaitForChild('ActionGuard'))
local W={}
local function live(p)
    local c=p.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local r=c and c:FindFirstChild('HumanoidRootPart')
    if not h or h.Health<=0 or not r or not r:IsA('BasePart') or r.Anchored then return nil end
    return c,h,r
end
local function finite(n) return type(n)=='number' and n==n and math.abs(n)<1e7 end
local function ray(p,position,depth)
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={p.Character};params.RespectCanCollide=true
    local hit=workspace:Raycast(position,Vector3.new(0,-depth,0),params)
    if not hit or hit.Normal.Y<.65 or hit.Instance:GetAttribute('BR_WalkFloor')~=true then return nil end
    return hit
end
function W.safeFloor(p,position,contains)
    local c,h,r=live(p);if not c or not contains(position.X,position.Z,0) then return nil end
    local hit=ray(p,position+Vector3.new(0,3,0),10);if not hit then return nil end
    local height=math.clamp(h.HipHeight+r.Size.Y/2+.15,2.5,8)
    local target=hit.Position+Vector3.new(0,height,0)
    local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c,hit.Instance};params.RespectCanCollide=true;params.MaxParts=16
    if #workspace:GetPartBoundsInBox(CFrame.new(target+Vector3.new(0,.5,0)),Vector3.new(2,math.max(2,height*1.4),2),params)>0 then return nil end
    local rootToPivot=r.CFrame:ToObjectSpace(c:GetPivot())
    return CFrame.new(target)*rootToPivot
end
function W.start(spawn,blocked,C,contains)
    local last={};local lastProbe={};local warned={};local elapsed=0
    Players.PlayerRemoving:Connect(function(p) last[p]=nil;lastProbe[p]=nil;warned[p]=nil end)
    RunService.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt;if elapsed<C.RECOVERY_INTERVAL then return end;elapsed=0
        for _,p in ipairs(Players:GetPlayers()) do
            if not blocked(p) then
                local c,h,r=live(p)
                if c then
                    local pos=r.Position
                    local outside=not (finite(pos.X) and finite(pos.Y) and finite(pos.Z)) or C.outsideWorld(pos.X,pos.Y,pos.Z) or not contains(pos.X,pos.Z,8)
                    if not outside then
                        if h.FloorMaterial~=Enum.Material.Air and not h.Sit and Guard.allowed(p) then
                            local now=os.clock();local probe=lastProbe[p]
                            -- Keep 5 Hz recovery checks, but avoid repeated overlap queries
                            -- while standing still. Failed probes are throttled too.
                            if not probe or probe.character~=c or now-probe.at>=1 or (pos-probe.position).Magnitude>=2 then
                                lastProbe[p]={character=c,at=now,position=pos}
                                local cf=W.safeFloor(p,pos,contains)
                                if cf then last[p]={character=c,position=pos} end
                            end
                        end
                    else
                        local saved=last[p];local cf=saved and saved.character==c and W.safeFloor(p,saved.position,contains)
                        if not cf then cf=W.safeFloor(p,Vector3.new(C.SPAWN.x,C.ZONES.SPAWN.floor+4,C.SPAWN.z),contains) end
                        if cf then
                            local ok=pcall(function() h.Sit=false;c:PivotTo(cf);r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero;Guard.rebase(p);p.RespawnLocation=spawn;p:SetAttribute('BR_Status','Returned to a safe checkpoint.') end)
                            if ok then lastProbe[p]=nil;warned[p]=nil
                            elseif os.clock()-(warned[p] or -math.huge)>=5 then warned[p]=os.clock();warn('[BR R03] Recovery failed') end
                        elseif os.clock()-(warned[p] or -math.huge)>=5 then warned[p]=os.clock();warn('[BR R03] No verified recovery floor; no unsafe teleport') end
                    end
                end
            end
        end
    end)
end
return table.freeze(W)
