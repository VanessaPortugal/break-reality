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
local urban=nil
local districtLoaded=false
local extension=nil -- QA-only BR04B2, never enabled in live bootstrap
local Recovery=require(script.Parent:WaitForChild("WorldRecoveryR03"))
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
        floors[f[1]]:SetAttribute("BR_WalkFloor",true)
    end
    for _,b in ipairs(Layout.routes) do
        local a=Vector3.new(b[2],b[3],b[4]);local z=Vector3.new(b[5],b[6],b[7]);local delta=z-a
        local cf=CFrame.lookAt((a+z)/2,z);local up=cf.UpVector
        collider(structural,b[1].."Path",Vector3.new(b[8],1,delta.Magnitude),cf-up*.5,false):SetAttribute("BR_WalkFloor",true)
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
    if RunService:IsStudio() and workspace:GetAttribute("BR_Stage04B4Rebuild")==true then
        local districtOK,why=pcall(District.mount,world)
        districtLoaded=districtOK
        world:SetAttribute("BR_DistrictArtStatus",districtOK and "READY" or "BLOCKED")
        if not districtOK then warn("[BR REBUILD] BR008 art unavailable; gameplay continues:",why) end
    else
        District.mount(world);districtLoaded=true
    end
    -- Explicit editor-side QA opt-in. Optional preview is atomic: a failed
    -- candidate must not prevent the original approved world from playing.
    if RunService:IsStudio() and workspace:GetAttribute("BR_Stage04B4Rebuild")~=true and (workspace:GetAttribute("BR_Stage04B2QA")==true or workspace:GetAttribute("BR_Stage04B3QA")==true or workspace:GetAttribute("BR_Stage04B4QA")==true) then
        local candidate,city,rollbackWater
        local revision="B2_READY"
        local hidden={}
        local oldBrightness,oldExposure=Lighting.Brightness,Lighting.ExposureCompensation
        local ok,why=pcall(function()
            local E=require(script.Parent:WaitForChild("Stage04B2Candidate"))
            candidate=E.prepare()
            if workspace:GetAttribute("BR_Stage04B4QA")==true then
                local B=require(script.Parent:WaitForChild("Stage04B4Candidate"))
                local alpha=assert(world:FindFirstChild("BR_Alpha02Prepared"),"QA needs prepared Alpha02 in BR_Prototype")
                local terrain=assert(alpha:FindFirstChild("TERRAIN"),"QA needs original terrain")
                city=B.prepare()
                local applyWater;applyWater,rollbackWater=B.prepareWater(workspace.Terrain)
                B.hideAlpha(terrain,hidden)
                applyWater()
                Lighting.Brightness=1.4;Lighting.ExposureCompensation=-.3
                city.Parent=world;urban=B;revision="B4_READY"
            elseif workspace:GetAttribute("BR_Stage04B3QA")==true then
                local B=require(script.Parent:WaitForChild("Stage04B3Candidate"))
                -- AlphaWorld.build(world) already moved this folder into BR_Prototype.
                local alpha=assert(world:FindFirstChild("BR_Alpha02Prepared"),"QA needs prepared Alpha02 in BR_Prototype")
                local terrain=assert(alpha:FindFirstChild("TERRAIN"),"QA needs original terrain")
                city=B.prepare()
                for _,p in ipairs(terrain:GetDescendants()) do
                    if p:IsA("MeshPart") then
                        table.insert(hidden,{p,p.Transparency,p.CastShadow})
                        p.Transparency=1;p.CastShadow=false
                    end
                end
                Lighting.Brightness=1.35;Lighting.ExposureCompensation=-.35
                city.Parent=world
                urban=B;revision="B3_READY"
            end
            candidate.Parent=world
            extension=E
        end)
        if ok then
            world:SetAttribute("BR_QAStatus",revision)
            print("[BR QA] Expansion mounted",candidate:GetAttribute("BR_Placements"),city and city:GetAttribute("BR_Parts") or 0)
        else
            if rollbackWater then
                local restored,restoreError=pcall(rollbackWater)
                if not restored then warn("[BR QA] Native water rollback failed: "..tostring(restoreError)) end
            end
            if candidate then candidate:Destroy() end
            if city then city:Destroy() end
            extension=nil;urban=nil
            for _,v in ipairs(hidden) do v[1].Transparency=v[2];v[1].CastShadow=v[3] end
            Lighting.Brightness=oldBrightness;Lighting.ExposureCompensation=oldExposure
            world:SetAttribute("BR_QAStatus","BLOCKED_BASE_WORLD_RUNNING")
            warn("[BR QA] Expansion blocked; original gameplay retained: "..tostring(why))
        end
    end
    return floors
end
-- Invoked only after inventory, PvP, guard, recovery and mission startup.
-- Deferred work and fail-closed art transaction never hold gameplay readiness.
function W.startUrbanRebuild(world)
    if not RunService:IsStudio() or workspace:GetAttribute("BR_Stage04B4Rebuild")~=true then return end
    world:SetAttribute("BR_QAStatus","REBUILD_PREPARING_GAMEPLAY_READY")
    task.defer(function()
        local city,rollbackWater
        local hidden={}
        local previous={Lighting.Brightness,Lighting.ExposureCompensation,Lighting.ClockTime}
        local ok,why=pcall(function()
            assert(districtLoaded,"BR008 approved base art unavailable")
            local B=require(script.Parent:WaitForChild("Stage04B4RebuildCandidate"))
            local alpha=assert(world:FindFirstChild("BR_Alpha02Prepared"),"Missing prepared Alpha02")
            local terrain=assert(alpha:FindFirstChild("TERRAIN"),"Missing Alpha02 terrain")
            city=B.prepare()
            local applyWater;applyWater,rollbackWater=B.prepareWater(workspace.Terrain)
            B.hideAlpha(terrain,hidden)
            applyWater()
            Lighting.Brightness=1.45;Lighting.ExposureCompensation=-.25;Lighting.ClockTime=15.2
            city.Parent=world;urban=B
            world:SetAttribute("BR_QAStatus","REBUILD_MOUNTED_ART_PENDING")
            print("[BR REBUILD] mounted",city:GetAttribute("BR_AuthoredBuildings"),city:GetAttribute("BR_ApprovedPlacements"),city:GetAttribute("BR_Parts"))
        end)
        if not ok then
            if rollbackWater then
                local restored,reason=pcall(rollbackWater)
                if not restored then warn("[BR REBUILD] terrain rollback failed:",reason) end
            end
            if city then city:Destroy() end;urban=nil
            for _,v in ipairs(hidden) do v[1].Transparency=v[2];v[1].CastShadow=v[3] end
            Lighting.Brightness=previous[1];Lighting.ExposureCompensation=previous[2];Lighting.ClockTime=previous[3]
            world:SetAttribute("BR_QAStatus","REBUILD_BLOCKED_GAMEPLAY_RUNNING")
            warn("[BR REBUILD] art transaction blocked:",why)
        end
    end)
end
-- Called after Ragdoll/Arena register their collision groups.
function W.finalizeCollisionGroups()
    for _,group in ipairs({"BR_Cubes","BR_Ragdoll","BR_Duel"}) do
        if PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:CollisionGroupSetCollidable(GUARD,group,false) end
    end
end
local function contains(x,z,margin)
    return Layout.contains(x,z,margin) or (districtLoaded and District.contains(x,z,margin))
        or (extension~=nil and extension.contains(x,z,margin))
        or (urban~=nil and urban.contains(x,z,margin))
end
function W.startRecovery(spawn,blocked)
    Recovery.start(spawn,blocked,C,contains)
end
function W.safePortalFloor(position,player)
    return Recovery.safeFloor(player,position,contains)
end
return table.freeze(W)
