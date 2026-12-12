-- Server observations; never trust local attributes or client-reported positions/targets.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local R=require(script.Parent:WaitForChild("SecurityRules"))
local G={}
local records={}
local exempt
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
    local s=records[p]
    if not s or s.root~=root then
        records[p]={root=root,pos=pos,at=now,blockedUntil=0}
        return true
    end
    local dt=now-s.at
    local bypass=exempt and exempt(p) or false
    if dt>0 and not R.motion(pos.X-s.pos.X,pos.Z-s.pos.Z,dt,hum.WalkSpeed,bypass) then
        s.blockedUntil=now+2
    end
    if dt>=.2 or bypass then s.pos=pos; s.at=now end
    return bypass or now>=s.blockedUntil
end
function G.allowed(p)
    return sample(p)
end
function G.near(p,target,range)
    local root=live(p)
    if not root or not target or not target:IsA("BasePart") or not target.Anchored or not target:IsDescendantOf(workspace) then return false end
    return R.distance((root.Position-target.Position).Magnitude,range) and G.allowed(p)
end
function G.start(legitimate)
    exempt=legitimate
    Players.PlayerRemoving:Connect(function(p) records[p]=nil end)
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<.25 then return end
        elapsed=0
        for _,p in ipairs(Players:GetPlayers()) do sample(p) end
    end)
end
return table.freeze(G)
