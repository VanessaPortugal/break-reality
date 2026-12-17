-- Studio-only urban recovery. Exact approved models; native water is transactional.
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local P=require(script.Parent:WaitForChild("Stage04B4Plan"))
local Loader=require(script.Parent:WaitForChild("ArtLoaderR03"))
local Art=require(script.Parent:WaitForChild("ArtDataR03"))
local B={}
local navy=Color3.fromRGB(25,34,52)
local stone=Color3.fromRGB(82,94,107)
local cyan=Color3.fromRGB(37,224,255)
local violet=Color3.fromRGB(153,76,255)
local gold=Color3.fromRGB(235,190,91)
local function model(parent,name)
    local m=Instance.new("Model");m.Name=name;m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;m.Parent=parent;return m
end
local function box(parent,name,x,y,z,w,h,d,color,mat,solid,floor)
    local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(w,h,d);p.CFrame=CFrame.new(x,y,z)
    p.Anchored=true;p.CanCollide=solid;p.CanTouch=false;p.CanQuery=solid;p.CastShadow=solid
    p.Color=color;p.Material=mat
    if floor then p:SetAttribute("BR_WalkFloor",true) end
    p.Parent=parent;return p
end
local function deck(parent,name,x,z,w,d)
    return box(parent,name,x,11.4,z,w,1,d,stone,Enum.Material.Concrete,true,true)
end
local function glow(parent,name,x,y,z,w,h,d,c)
    return box(parent,name,x,y,z,w,h,d,c,Enum.Material.Neon,false,false)
end
local function V(v)return Vector3.new(v[1],v[2],v[3])end
local function approved(parent,templates,s,name,x,z,yaw,height,makeLights)
    local chunk=model(parent,name);local m=assert(templates[s.asset_id]):Clone();m.Name="Visual";m.Parent=chunk
    local origin=CFrame.new(x,height or 11.9,z)*CFrame.Angles(0,math.rad(yaw),0)
    local b=m:GetBoundingBox();local pivotOffset=m:GetPivot():ToObjectSpace(b)
    m:PivotTo(origin*CFrame.new((V(s.bounds[1])+V(s.bounds[2]))*.5)*pivotOffset:Inverse())
    local names={}
    for _,o in ipairs(m:GetDescendants()) do
        if o:IsA("MeshPart") then
            names[o.Name]=o;o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
            o:SetAttribute("BR_Decoration",true)
        end
    end
    for n,h in pairs(s.glow or {}) do
        local o=assert(names[n]);o.Material=Enum.Material.Neon
        o.Color=Color3.fromRGB(tonumber(h:sub(2,3),16),tonumber(h:sub(4,5),16),tonumber(h:sub(6,7),16))
    end
    -- Actual approved local lights; shadowless and capped per candidate.
    if makeLights then
        local carrier=m:FindFirstChildWhichIsA("MeshPart",true)
        for _,light in ipairs(s.lights or {}) do
            if carrier and light.hex then
                local attachment=Instance.new("Attachment")
                attachment.Position=carrier.CFrame:PointToObjectSpace(origin:PointToWorldSpace(V(light.position)))
                attachment.Parent=carrier
                local lamp=Instance.new("PointLight");lamp.Color=Color3.fromRGB(tonumber(light.hex:sub(2,3),16),tonumber(light.hex:sub(4,5),16),tonumber(light.hex:sub(6,7),16))
                lamp.Brightness=math.min(light.brightness,1.3);lamp.Range=math.min(light.range,18)
                lamp.Shadows=false;lamp.Parent=attachment
            end
        end
    end
    for i,c in ipairs(s.colliders) do
        local cf,size
        if c.type=="ramp" then
            local dx,dz,dy=c.x[2]-c.x[1],c.z[2]-c.z[1],c.height[2]-c.height[1]
            cf=CFrame.new((c.x[1]+c.x[2])/2,(c.height[1]+c.height[2])/2,(c.z[1]+c.z[2])/2)
            if c.axis=="x" then cf=cf*CFrame.Angles(0,0,math.atan2(dy,dx));size=Vector3.new(math.sqrt(dx*dx+dy*dy),.14,dz)
            else assert(c.axis=="z");cf=cf*CFrame.Angles(-math.atan2(dy,dz),0,0);size=Vector3.new(dx,.14,math.sqrt(dz*dz+dy*dy)) end
            cf=cf*CFrame.new(0,-.07,0)
        else
            size=V(c.size);cf=CFrame.new(V(c.center))*CFrame.Angles(0,math.rad(c.yaw or 0),0)
        end
        local p=box(chunk,"Collider_"..i,0,0,0,size.X,size.Y,size.Z,stone,Enum.Material.SmoothPlastic,true,false)
        p.CFrame=origin*cf;p.Transparency=1;p.CastShadow=false
        if c.type=="ramp" or (size.Y<=1 and size.X>=2 and size.Z>=2) then p:SetAttribute("BR_WalkFloor",true) end
    end
end

function B.contains(x,z,margin)return P.contains(x,z,margin)end
function B.hideAlpha(terrain,hidden)
    for _,number in ipairs(P.hideTerrain) do
        local name=string.format("TERRAIN_%04d_vertexcolor",number)
        local tile=assert(terrain:FindFirstChild(name,true),"Missing Alpha02 tile "..name)
        assert(tile:IsA("MeshPart") and not tile.CanCollide,"Unexpected terrain collision "..name)
        table.insert(hidden,{tile,tile.Transparency,tile.CastShadow})
        tile.Transparency=1;tile.CastShadow=false
    end
end
-- Validate all edited voxel regions before writing. Snapshot each region so any
-- failed initialization can restore original materials/occupancy without Clear().
function B.prepareWater(terrain)
    local snapshots={}
    for _,r in ipairs(P.water) do
        local region=Region3.new(Vector3.new(r[1],-4,r[3]),Vector3.new(r[2],8,r[4]))
        local materials,occupancy=terrain:ReadVoxels(region,4)
        for _,plane in ipairs(occupancy) do
            for _,line in ipairs(plane) do
                for _,v in ipairs(line) do assert(v==0,"QA native terrain already occupied") end
            end
        end
        table.insert(snapshots,{region,materials,occupancy,r})
    end
    local old={terrain.WaterColor,terrain.WaterTransparency,terrain.WaterReflectance,terrain.WaterWaveSize,terrain.WaterWaveSpeed}
    local written=0
    local function rollback()
        for i=written,1,-1 do
            local s=snapshots[i];terrain:WriteVoxels(s[1],4,s[2],s[3])
        end
        terrain.WaterColor=old[1];terrain.WaterTransparency=old[2];terrain.WaterReflectance=old[3]
        terrain.WaterWaveSize=old[4];terrain.WaterWaveSpeed=old[5]
        written=0
    end
    local function apply()
        for i,s in ipairs(snapshots) do
            local r=s[4];written=i -- include a possibly partially written rectangle
            terrain:FillBlock(CFrame.new((r[1]+r[2])/2,2,(r[3]+r[4])/2),
                Vector3.new(r[2]-r[1],12,r[4]-r[3]),Enum.Material.Water)
        end
        terrain.WaterColor=Color3.fromRGB(25,95,122);terrain.WaterTransparency=.3
        terrain.WaterReflectance=.18;terrain.WaterWaveSize=.12;terrain.WaterWaveSpeed=8
    end
    return apply,rollback
end
function B.prepare()
    assert(RunService:IsStudio(),"BR04B4 Studio QA only")
    local templates=Loader.validate()
    local source=Http:JSONDecode(Art.manifest).models
    local inventory=Http:JSONDecode(Art.inventory)
    local root=Instance.new("Folder");root.Name="BR04B4_UrbanQA"
    local ok,err=pcall(function()
        local function place(key,name,x,z,yaw,height)
            local s=assert(source[key],"Missing approved template "..key)
            assert(inventory[s.asset_id] and inventory[s.asset_id].sha256==s.sha256,"Unapproved template "..key)
            approved(root,templates,s,name,x,z,yaw,height,key=="lamp_0" or key=="BR_ARC_002_INTERIOR_R04_LAYOUT" or key=="BR_MON_002")
        end
        local green=Color3.fromRGB(51,76,76)
        local sand=Color3.fromRGB(146,144,119)
        local base=model(root,"CoreGround")
        for i,r in ipairs(P.coreGround) do
            box(base,"CoreBase_"..i,r[1],10.8,r[2],r[3],1,r[4],green,Enum.Material.Grass,false,false)
        end
        for i,r in ipairs(P.land) do
            local m=model(root,"CoastalBank_"..i)
            local edge=math.abs(r[1])>=384 and math.abs(r[2])>=384
            local land=deck(m,"Land",(r[1]+r[2])/2,(r[3]+r[4])/2,r[2]-r[1],r[4]-r[3])
            land.Material=edge and Enum.Material.Grass or Enum.Material.Concrete
            land.Color=edge and green or Color3.fromRGB(56,65,79)
            -- Visible retaining edges below the walk surface, not exposed floating slabs.
            box(m,"BankFace",(r[1]+r[2])/2,8.8,(r[3]+r[4])/2,r[2]-r[1],4.2,r[4]-r[3],
                edge and sand or stone,edge and Enum.Material.Sand or Enum.Material.Rock,false,false)
        end
        for _,s in ipairs({-1,1}) do
            local m=model(root,"Canal_"..s)
            for _,x in ipairs({168,200}) do
                for _,span in ipairs({{-752,-638},{-594,-464}}) do
                    box(m,"Quay",s*x,10.6,(span[1]+span[2])/2,1.2,5.2,span[2]-span[1],stone,Enum.Material.Concrete,true,false)
                    glow(m,"QuayLight",s*x,13.3,(span[1]+span[2])/2,.2,.15,span[2]-span[1],cyan)
                end
            end
            -- Approved B2 road mesh/collider is the actual bridge deck. New
            -- architectural rails and piers are structural, never replacement roads.
            local bridge=model(root,"Bridge_"..s)
            for _,z in ipairs({-637,-595}) do
                box(bridge,"Guardrail",s*184,14.1,z,32,3,.5,navy,Enum.Material.Metal,true,false)
                glow(bridge,"RailLight",s*184,15.7,z,32,.18,.3,cyan)
                for _,x in ipairs({172,184,196}) do
                    box(bridge,"RailPost",s*x,13.4,z,1,3,1,stone,Enum.Material.Metal,false,false)
                end
            end
            for _,z in ipairs({-628,-604}) do
                box(bridge,"Pier",s*184,5,z,4,12,4,stone,Enum.Material.Concrete,true,false)
            end
        end
        for i,r in ipairs(P.roads) do place("east_link","CoastalRoad_"..i,r[1],r[2],90,12) end
        for i,r in ipairs(P.paths) do
            local m=model(root,"PedestrianLink_"..i)
            box(m,"Paving",r[1],11.96,r[2],r[3],.12,r[4],stone,Enum.Material.Concrete,true,true)
        end
        for _,r in ipairs(P.buildings) do place(r[2],r[1],r[3],r[4],r[5]) end
        for i,r in ipairs(P.trees) do place(i%2==0 and "tree_1" or "tree_0","Tree_"..i,r[1],r[2],0) end
        for i,r in ipairs(P.lamps) do place("lamp_0","Lamp_"..i,r[1],r[2],0) end
        for i,r in ipairs(P.benches) do place("bench_0","Bench_"..i,r[1],r[2],0) end
        for i,r in ipairs(P.flowers) do place("flowers_0","Flowers_"..i,r[1],r[2],0) end
        root:SetAttribute("BR_QAOnly",true)
        root:SetAttribute("BR_VisualStatus","RECOVERY_APPROVED_TEMPLATES_NOT_ART_HOMOLOGATED")
        root:SetAttribute("BR_WaterStatus","NATIVE_TERRAIN_RECOVERY_LIMITED")
        root:SetAttribute("BR_BuildingPlacements",#P.buildings)
        root:SetAttribute("BR_ResidentialPending",#P.residentialLots)
        root:SetAttribute("BR_ApexCitadelPending",true)
        local parts,lights=0,0
        for _,v in ipairs(root:GetDescendants()) do if v:IsA("BasePart") then parts=parts+1 elseif v:IsA("Light") then lights=lights+1 end end
        assert(parts<=850 and lights<=16,"B4 added part/light budget exceeded")
        root:SetAttribute("BR_Lights",lights)
        root:SetAttribute("BR_Parts",parts)
    end)
    if not ok then root:Destroy();error("[BR04B4 BLOCKED] "..tostring(err),2) end
    return root
end
return table.freeze(B)
