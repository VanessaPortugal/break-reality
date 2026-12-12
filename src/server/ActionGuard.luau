-- Server observations; never trust local attributes or client-reported positions/targets.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local R=require(script.Parent:WaitForChild("SecurityRules"))
local G={}
local records={}
local exempt,competitive
local function live(p)
    if p.Parent~=Players then return nil end
    local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
    local r=c and c:FindFirstChild("HumanoidRootPart")
    if not h or h.Health<=0 or not r or not r:IsA("BasePart") or r.Anchored then return nil end
    return r,h
end
function G.rebase(p)
    records[p]=nil -- trusted server teleport or recovery only
end
local function sample(p)
    local root,hum=live(p)
    if not root then records[p]=nil; return false end
    local pos=root.Position; local now=os.clock()
    if not R.vector(pos.X,pos.Y,pos.Z) then return false end
    local v=root.AssemblyLinearVelocity
    if not R.vector(v.X,v.Y,v.Z) then return false end
    local s=records[p]
    if not s or s.root~=root then
        records[p]={root=root,pos=pos,at=now,observedAt=now,credit=12,blockedUntil=0,groundAt=now,ground=hum.FloorMaterial~=Enum.Material.Air and root.CFrame or nil}
        return true
    end
    local dt=now-s.at
    local observationGap=now-s.observedAt
    s.observedAt=now
    local bypass=exempt and exempt(p) or false
    if bypass then
        s.pos=pos; s.at=now; s.credit=12; s.blockedUntil=0; s.suspect=nil; s.ground=nil
        return true
    end
    if dt<=0 then return now>=s.blockedUntil and not s.suspect end
    local dx,dz=pos.X-s.pos.X,pos.Z-s.pos.Z
    -- A stale trusted baseline is not a genuine scheduler gap.
    local effectiveDt=observationGap>1.5 and dt or math.min(dt,1.5)
    local ok,credit=R.travel(dx,dz,effectiveDt,hum.WalkSpeed,s.credit)
    if not ok or not R.vertical(pos.Y-s.pos.Y,effectiveDt) then
        s.suspect=s.suspect or now
        s.blockedUntil=now+1.5
        -- Do not accept an implausible destination as the new baseline.
        -- Only correct outside competition, after sustained evidence and from a recent grounded sample.
        if now-s.suspect>=.75 and s.ground and now-s.groundAt<=3 and v.Y>=-25 and not (competitive and competitive(p)) then
            local char=p.Character
            if char and root.Parent==char then
                local corrected=pcall(function()
                    local relative=root.CFrame:ToObjectSpace(char:GetPivot())
                    char:PivotTo(s.ground*relative)
                    root.AssemblyLinearVelocity=Vector3.zero; root.AssemblyAngularVelocity=Vector3.zero
                end)
                if corrected then s.pos=root.Position; s.at=now; s.credit=12; s.suspect=nil end
            end
        end
        return false
    end
    if s.suspect then
        if observationGap>1.5 then
            -- Long server scheduling gaps without an established trusted ground
            -- cannot prove cheating. Keep the temporary action quarantine.
            s.suspect=nil
        elseif math.abs(dx)+math.abs(dz)+math.max(0,pos.Y-s.pos.Y)>4 then return false
        else s.suspect=nil end
    end
    s.pos=pos; s.at=now; s.credit=credit
    if hum.FloorMaterial~=Enum.Material.Air then s.ground=root.CFrame; s.groundAt=now end
    return now>=s.blockedUntil
end
function G.allowed(p)
    return sample(p)
end
function G.near(p,target,range)
    local root=live(p)
    if not root or not target or not target:IsA("BasePart") or not target.Anchored or not target:IsDescendantOf(workspace) then return false end
    return R.distance((root.Position-target.Position).Magnitude,range) and G.allowed(p)
end
function G.start(legitimate,inCompetition)
    exempt=legitimate; competitive=inCompetition
    Players.PlayerRemoving:Connect(function(p) records[p]=nil end)
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt
        if elapsed<.25 then return end
        elapsed=0
        for _,p in ipairs(Players:GetPlayers()) do sample(p) end
    end)
end
return table.freeze(G)
