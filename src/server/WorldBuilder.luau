-- Server runtime adapter for the pure Sector Zero plan.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local PhysicsService=game:GetService("PhysicsService")
local Lighting=game:GetService("Lighting")
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("WorldConfig"))
local W={}
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local GUARD="BR_WalkBarrier"
local Layout=require(script.Parent:WaitForChild("Alpha02Layout"))
local District=require(script.Parent:WaitForChild("ArtLoaderR03"))
local function collider(parent,name,size,cf,guard)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf
    p.Anchored=true;p.Transparency=1;p.CanCollide=true;p.CanTouch=false;p.CanQuery=true;p.CastShadow=false
    if guard then p.CollisionGroup=GUARD end
    p.Parent=parent;return p
end
function W.build(world)
    if not PhysicsService:IsCollisionGroupRegistered(GUARD) then PhysicsService:RegisterCollisionGroup(GUARD) end
    local root=Instance.new("Folder");root.Name="SectorZero";root.Parent=world
    local structural=Instance.new("Model");structural.Name="Structure";structural.ModelStreamingMode=Enum.ModelStreamingMode.Persistent;structural.Parent=root
    local floors={}
    for _,f in ipairs(Layout.floors) do
        local depth=1
        floors[f[1]]=collider(structural,f[1].."Floor",Vector3.new(f[5],depth,f[6]),CFrame.new(f[2],f[3]-depth/2,f[4]),false)
    end
    for _,b in ipairs(Layout.routes) do
        local a=Vector3.new(b[2],b[3],b[4]);local z=Vector3.new(b[5],b[6],b[7]);local delta=z-a
        local cf=CFrame.lookAt((a+z)/2,z);local up=cf.UpVector
        collider(structural,b[1].."Path",Vector3.new(b[8],1,delta.Magnitude),cf-up*.5,false)
    end
    for _,o in ipairs(Layout.obstacles) do
        collider(structural,"ArtCollider_"..o[1],Vector3.new(o[5],o[6],o[7]),CFrame.new(o[2],o[3],o[4]),true)
    end
    Lighting.ClockTime=15.2;Lighting.Brightness=1.75;Lighting.ExposureCompensation=-.12
    Lighting.Ambient=Color3.fromRGB(91,98,117);Lighting.OutdoorAmbient=Color3.fromRGB(135,143,159)
    Lighting.EnvironmentDiffuseScale=.55;Lighting.EnvironmentSpecularScale=.75;Lighting.GlobalShadows=true
    local a=Instance.new("Atmosphere");a.Name="BR_R5Atmosphere";a.Density=.12;a.Offset=.05;a.Color=Color3.fromRGB(198,222,255);a.Decay=Color3.fromRGB(111,141,189);a.Haze=.65;a.Glare=.1;a.Parent=Lighting
    local baseplate=workspace:FindFirstChild("Baseplate")
    if baseplate and baseplate:IsA("BasePart") then baseplate.CanCollide=false;baseplate.CanTouch=false;baseplate.CanQuery=false;baseplate.Transparency=1 end
    local defaultSpawn=workspace:FindFirstChild("SpawnLocation")
    if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn.Enabled=false end
    assert(floors.SPAWN and floors.LAB and floors.TRAIN,"missing gameplay floors")
    District.mount(world)
    return floors
end
-- Called after Ragdoll/Arena register their collision groups.
function W.finalizeCollisionGroups()
    for _,group in ipairs({"BR_Cubes","BR_Ragdoll","BR_Duel"}) do
        if PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:CollisionGroupSetCollidable(GUARD,group,false) end
    end
end
function W.startRecovery(spawn,blocked)
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<C.RECOVERY_INTERVAL then return end
        elapsed=0
        for _,player in ipairs(Players:GetPlayers()) do
            if not blocked(player) then
                local char=player.Character
                local hum=char and char:FindFirstChildOfClass("Humanoid")
                local root=char and char:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") and hum and hum.Health>0 and not root.Anchored then
                    local p=root.Position
                    if C.outsideWorld(p.X,p.Y,p.Z) or (not Layout.contains(p.X,p.Z,8) and not District.contains(p.X,p.Z,0)) then
                        local ok,err=pcall(function()
                            local h=hum.HipHeight+root.Size.Y/2+1
                            if not C.finite(h) then h=5 end
                            hum.Sit=false
                            char:PivotTo(CFrame.new(C.SPAWN.x,C.ZONES.SPAWN.floor+math.clamp(h,4,14),C.SPAWN.z))
                            Guard.rebase(player)
                            root.AssemblyLinearVelocity=Vector3.zero
                            root.AssemblyAngularVelocity=Vector3.zero
                            player.RespawnLocation=spawn
                            player:SetAttribute("BR_Status","Você retornou ao spawn com segurança.")
                        end)
                        if not ok then warn("[BR P06] Fall recovery:",err) end
                    end
                end
            end
        end
    end)
end
return table.freeze(W)
