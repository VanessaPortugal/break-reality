-- Connect only the pre-existing, actually mounted gameplay floors and P03 pads.
-- Other A3 scenes, crystals and portals stay unbound until approved real anchors exist.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Session=require(script.Parent:WaitForChild("ResearchSessionR03"))
local Policy=require(script.Parent:WaitForChild("MissionWorldBridgeR031"))
local T={}
local bridge,worldRoot,padMap,refresh,ready
local function livePart(p,root)
    return p and p:IsA("BasePart") and p.Anchored and p:IsDescendantOf(root)
end
local function hitFloor(position,ignore,depth)
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances=ignore;params.RespectCanCollide=true
    return workspace:Raycast(position,Vector3.new(0,-depth,0),params)
end
local function walk(f,root,point)
    if not livePart(f,root) or not f.CanCollide or not f.CanQuery or f:GetAttribute("BR_WalkFloor")~=true then return false end
    local hit=hitFloor(point,{},8)
    return hit and hit.Instance==f and hit.Normal.Y>=.65
end
function T.start(world,floors,pads,inventory,blocked,competitive,C)
    assert(not bridge,"Already configured")
    worldRoot=world;ready=inventory.ready;refresh=inventory.refreshResearch
    local district=world:FindFirstChild("BR008_Integrated")
    if world:GetAttribute("BR_ArtReady")~=true or not district or district:GetAttribute("BR_Placements")~=121 or district:GetAttribute("BR_Meshes")~=1052 or district:GetAttribute("BR_Colliders")~=581 then
        warn("[BR031] Mission world unavailable: art counts failed");return false
    end
    -- Existing arrival plaza and actual south entrance of the lab. No geometry creation.
    local plazaPoint=Vector3.new(C.SPAWN.x+10,C.ZONES.SPAWN.floor+4,C.SPAWN.z+10)
    local labPoint=Vector3.new(0,C.ZONES.LAB.floor+4,-40)
    local regions={}
    if walk(floors.SPAWN,world,plazaPoint) and walk(floors.LAB,world,labPoint) then regions={plaza=floors.SPAWN,lab=floors.LAB} end
    local verifiedPads={}
    if livePart(floors.TRAIN,world) and floors.TRAIN:GetAttribute("BR_WalkFloor")==true then
        for _,id in ipairs(Policy.trainingIds) do
            local pad=pads[id]
            if livePart(pad,world) and pad.Name==id and pad.Parent.Name=="P03_ImpactZone" and pad.CanCollide then
                local hit=hitFloor(pad.Position+Vector3.new(0,3,0),{pad},8)
                if hit and hit.Instance==floors.TRAIN and hit.Normal.Y>=.65 then verifiedPads[id]=pad end
            end
        end
    end
    padMap=verifiedPads
    bridge=Policy.new(regions,verifiedPads,function(p,event)
        if p.Parent~=Players or not ready(p) then return false end
        if Session.observe(p,event) then refresh(p);return true end
        return false
    end)
    Session.configureWorld(bridge.config)
    for _,p in ipairs(Players:GetPlayers()) do if ready(p) then refresh(p) end end
    Players.PlayerRemoving:Connect(function(p) bridge.clear(tostring(p.UserId)) end)
    local elapsed=0
    Run.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt;if elapsed<.25 then return end;elapsed=0
        for _,p in ipairs(Players:GetPlayers()) do
            local owner=tostring(p.UserId)
            local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
            local kind
            local ok=ready(p) and not blocked(p) and not competitive(p) and c and h and h.Health>0 and not h.Sit and r and r:IsA("BasePart") and r.Parent==c and not r.Anchored and h.FloorMaterial~=Enum.Material.Air and Guard.allowed(p)
            if ok and regions.plaza then
                local v=r.Position
                local hit=hitFloor(v+Vector3.new(0,1,0),{c},8)
                if hit and hit.Normal.Y>=.65 then
                    if hit.Instance==regions.plaza and math.abs(v.X-C.SPAWN.x)<=24 and math.abs(v.Z-C.SPAWN.z)<=24 then kind="plaza"
                    elseif hit.Instance==regions.lab and math.abs(v.X)<=12 and v.Z>=-46 and v.Z<=-28 then kind="lab" end
                end
            end
            bridge.sample(p,owner,c,kind,os.clock(),kind~=nil and ok==true)
        end
    end)
    return true
end
function T.training(player,pad)
    if not bridge or not ready(player) or player.Parent~=Players or not livePart(pad,worldRoot) or not padMap or padMap[pad.Name]~=pad then return false end
    -- P03 checked eligibility, actual contact/range, zone, Guard, recipe and applied knockback.
    return bridge.impact(player,tostring(player.UserId),pad,true)
end
return table.freeze(T)
