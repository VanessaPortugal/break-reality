-- Server runtime adapter for the pure Sector Zero plan.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local PhysicsService=game:GetService("PhysicsService")
local Lighting=game:GetService("Lighting")
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("WorldConfig"))
local Kit=require(script.Parent:WaitForChild("ArchitectureKit"))
local Plan=require(script.Parent:WaitForChild("WorldPlan"))
local W={}
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local GUARD="BR_WalkBarrier"
local function color(key)
    local hex=assert(Kit.PALETTE[key],"unknown palette key")
    return Color3.fromRGB(tonumber(hex:sub(2,3),16),tonumber(hex:sub(4,5),16),tonumber(hex:sub(6,7),16))
end
local function rotation(rx,ry,rz)
    return CFrame.Angles(0,math.rad(ry),0)*CFrame.Angles(math.rad(rx),0,math.rad(rz))
end
local function createPart(parent,s,base,physical,detail)
    local p=Instance.new(s.shape=="Wedge" and "WedgePart" or "Part")
    p.Name=s.name or s.material
    p.Size=Vector3.new(s.sx,s.sy,s.sz)
    p.CFrame=base*CFrame.new(s.x,s.y,s.z)*rotation(s.rx,s.ry,s.rz)
    if p:IsA("Part") then
        if s.shape=="Ball" then p.Shape=Enum.PartType.Ball
        elseif s.shape=="Cylinder" then p.Shape=Enum.PartType.Cylinder end
    end
    p.Anchored=true
    p.Material=Enum.Material[s.material]
    p.Color=color(s.color)
    p.CanCollide=physical
    p.CanTouch=false
    p.CanQuery=physical
    p.CastShadow=false
    if s.kind=="guard" then p.CollisionGroup=GUARD end
    if s.material=="Glass" then p.Transparency=0.55 end
    p:SetAttribute("BR_Decoration",not physical)
    p:SetAttribute("BR_GraphicDetail",detail==true)
    p.Parent=parent
    return p
end
local function sign(part,label)
    for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
        local gui=Instance.new("SurfaceGui")
        gui.Face=face
        gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
        gui.CanvasSize=Vector2.new(600,300)
        gui.LightInfluence=0
        gui.Parent=part
        local t=Instance.new("TextLabel")
        t.Size=UDim2.fromScale(1,1)
        t.BackgroundColor3=color("Graphite")
        t.BackgroundTransparency=0.08
        t.TextColor3=color("Cyan")
        t.TextScaled=true
        t.TextWrapped=true
        t.Font=Enum.Font.GothamBold
        t.Text=label
        t.Parent=gui
    end
end
local function lighting(world)
    Lighting.Ambient=Color3.fromRGB(106,111,133)
    Lighting.OutdoorAmbient=Color3.fromRGB(128,124,150)
    Lighting.ClockTime=17
    Lighting.Brightness=2
    local atmosphere=Lighting:FindFirstChild("BR_SectorAtmosphere")
    if not atmosphere then atmosphere=Instance.new("Atmosphere"); atmosphere.Name="BR_SectorAtmosphere"; atmosphere.Parent=Lighting end
    if atmosphere:IsA("Atmosphere") then
        atmosphere.Color=Color3.fromRGB(185,165,219)
        atmosphere.Decay=Color3.fromRGB(95,75,140)
        atmosphere.Density=0.22
        atmosphere.Haze=1
        atmosphere.Glare=0
    end
    local function lamp(name,x,y,z,hue)
        local anchor=Instance.new("Part")
        anchor.Name=name
        anchor.Size=Vector3.new(0.2,0.2,0.2)
        anchor.Position=Vector3.new(x,y,z)
        anchor.Transparency=1; anchor.Anchored=true
        anchor.CanCollide=false; anchor.CanTouch=false; anchor.CanQuery=false; anchor.CastShadow=false
        anchor:SetAttribute("BR_Decoration",true)
        anchor.Parent=world
        local l=Instance.new("PointLight")
        l.Name="BR_DetailLight"; l.Color=color(hue); l.Range=26; l.Brightness=1.2
        l.Shadows=false; l.Enabled=true; l.Parent=anchor
    end
    lamp("CoreLamp",C.CORE.x,C.CORE.y+10,C.CORE.z,"Violet")
    lamp("SpawnLamp",C.SPAWN.x,C.ZONES.SPAWN.floor+10,C.SPAWN.z,"Cyan")
    lamp("TrainingLamp",C.ZONES.TRAIN.x,C.ZONES.TRAIN.floor+12,C.ZONES.TRAIN.z,"Cyan")
end
function W.build(world)
    assert(not world:FindFirstChild("SectorZero"),"Sector Zero already exists")
    if not PhysicsService:IsCollisionGroupRegistered(GUARD) then PhysicsService:RegisterCollisionGroup(GUARD) end
    for _,group in ipairs({"BR_Cubes","BR_Ragdoll","BR_Duel"}) do
        if PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:CollisionGroupSetCollidable(GUARD,group,false) end
    end
    local plan=Plan.build(C,Kit)
    local root=Instance.new("Folder")
    root.Name="SectorZero"
    local floors={}
    local ok,err=pcall(function()
        local structural=Instance.new("Model"); structural.Name="Structure"; structural.ModelStreamingMode=Enum.ModelStreamingMode.Persistent; structural.Parent=root
        local visual=Instance.new("Folder"); visual.Name="Visual"; visual.Parent=root
        for _,s in ipairs(plan.parts) do
            local physical=s.kind=="floor" or s.kind=="guard"
            local p=createPart(physical and structural or visual,s,CFrame.new(),physical,s.kind=="detail")
            for id,name in pairs(plan.floorNames) do if s.name==name then floors[id]=p end end
        end
        for i,m in ipairs(plan.models) do
            local model=Instance.new("Model")
            model.Name=m.id.."_"..i
            model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
            model:SetAttribute("BR_ArtID",m.id)
            local dims=Kit.DIMENSIONS[m.id]
            model:SetAttribute("BR_NominalSize",Vector3.new(dims[1],dims[2],dims[3]))
            model.Parent=visual
            local base=CFrame.new(m.x,m.y,m.z)*CFrame.Angles(0,math.rad(m.yaw),0)
            for _,s in ipairs(m.parts) do
                local p=createPart(model,s,base,false,s.detail)
                if m.label~="" then sign(p,m.label) end
            end
            model.WorldPivot=base
        end
        lighting(visual)
        local count=0
        for _,item in ipairs(root:GetDescendants()) do if item:IsA("BasePart") then count+=1 end end
        assert(count==plan.count+3,"world plan count mismatch")
        assert(count+C.GAMEPLAY_RESERVE<=C.STATIC_BUDGET,"static budget exceeded")
        root:SetAttribute("BR_StaticParts",count)
        root:SetAttribute("BR_StaticBudget",C.STATIC_BUDGET)
        root:SetAttribute("BR_GameplayReserve",C.GAMEPLAY_RESERVE)
        assert(floors.LAB and floors.SPAWN and floors.TRAIN,"missing gameplay floors")
    end)
    if not ok then root:Destroy(); error(err) end
    root.Parent=world
    -- The stock Baseplate would catch falls below the floating islands.
    local baseplate=workspace:FindFirstChild("Baseplate")
    if baseplate and baseplate:IsA("BasePart") then
        baseplate.CanCollide=false; baseplate.CanTouch=false; baseplate.CanQuery=false; baseplate.Transparency=1
    end
    local defaultSpawn=workspace:FindFirstChild("SpawnLocation")
    if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn.Enabled=false end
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
                    if C.outsideWorld(p.X,p.Y,p.Z) then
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
