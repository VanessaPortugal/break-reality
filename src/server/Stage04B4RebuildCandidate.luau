-- Studio-only urban recovery. Exact approved models; native water is transactional.
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local P=Http:JSONDecode(require(script.Parent:WaitForChild("Stage04B4RebuildPlan")))
local Native=Http:JSONDecode(require(script.Parent:WaitForChild("Stage04B4NativeModules"))).assets
local Loader=require(script.Parent:WaitForChild("ArtLoaderR03"))
local Art=require(script.Parent:WaitForChild("ArtDataR03"))
local B={}
local navy=Color3.fromRGB(25,34,52)
local stone=Color3.fromRGB(82,94,107)
local cyan=Color3.fromRGB(37,224,255)
local violet=Color3.fromRGB(153,76,255)
local gold=Color3.fromRGB(235,190,91)
local function model(parent,name)
    local m=Instance.new("Model");m.Name=name;m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;pcall(function() m.LevelOfDetail=Enum.ModelLevelOfDetail.StreamingMesh end);m.Parent=parent;return m
end
local function box(parent,name,x,y,z,w,h,d,color,mat,solid,floor)
    local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(w,h,d);p.CFrame=CFrame.new(x,y,z)
    p.Anchored=true;p.CanCollide=solid;p.CanTouch=false;p.CanQuery=solid;p.CastShadow=solid
    p.Color=color;p.Material=mat
    if not solid then p:SetAttribute("BR_Decoration",true) end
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
            o:SetAttribute("BR_Decoration",true);o.CastShadow=false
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
                lamp.Name="BR_DetailLight";lamp.Shadows=false;lamp.Parent=attachment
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

-- All native structures are NEW authored architecture (never a stand-in for
-- a verified model). NativeModules is a measured low-poly representation of
-- selected original BR010 subassemblies; source GLBs stay intact.
local ivory=Color3.fromRGB(232,220,197)
local blueGlass=Color3.fromRGB(52,87,131)
local coral=Color3.fromRGB(231,122,84)
local asphalt=Color3.fromRGB(39,48,64)
local pavement=Color3.fromRGB(131,139,150)
local green=Color3.fromRGB(82,140,67)
local sand=Color3.fromRGB(200,177,131)
local goldMetal=Color3.fromRGB(222,164,69)
local function localPart(parent,origin,name,x,y,z,w,h,d,color,mat,solid,floor)
    local o=box(parent,name,0,0,0,w,h,d,color,mat,solid,floor)
    o.CFrame=origin*CFrame.new(x,y,z);return o
end
local function rect(parent,n,r,top,height,c,mat,solid,walk)
    return box(parent,n,(r[1]+r[2])/2,top-height/2,(r[3]+r[4])/2,r[2]-r[1],height,r[4]-r[3],c,mat,solid,walk)
end
local function module(parent,origin,key,x,y,z)
    local s=assert(Native[key],"Source-derived native module missing")
    for i,p in ipairs(s.parts) do
        local o=localPart(parent,origin,"LOD_"..key.."_"..i,x+p.p[1],y+p.p[2],z+p.p[3],
            p.s[1],p.s[2],p.s[3],Color3.fromRGB(p.rgb[1],p.rgb[2],p.rgb[3]),Enum.Material[p.mat],false,false)
        o.Transparency=p.alpha
        o:SetAttribute("BR_SourceAsset",key)
        o:SetAttribute("BR_SourceSHA256",s.sha256)
    end
end
local function label(parent,origin,name,w,y,z,accent)
    local s=localPart(parent,origin,"Wayfinding",0,y,z,w,2.5,.35,navy,Enum.Material.Metal,false,false)
    local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Front;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=20;g.LightInfluence=.4;g.Parent=s
    local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Size=UDim2.fromScale(1,1);t.Text=name;t.Font=Enum.Font.GothamBold;t.TextColor3=accent;t.TextScaled=true;t.Parent=g
end
local function building(root,b)
    local m=model(root,b.n);m:SetAttribute("BR_DesignStatus","NEW_ARCHITECTURE_AWAITING_ART_APPROVAL");m:SetAttribute("BR_District",b.k)
    local origin=CFrame.new(b.x,12,b.z)*CFrame.Angles(0,math.rad(b.face),0)
    local w,d,h=b.w,b.d,b.h
    local isApex=b.k=="apex" or b.k=="citadel"
    local resident=b.k=="row" or b.k=="court" or b.k=="terrace"
    local accent=isApex and violet or ((b.k=="industry" or b.k=="row") and coral or cyan)
    local primary=isApex and navy or ivory
    local function p(n,x,y,z,sx,sy,sz,c,mat,solid,floor)
        return localPart(m,origin,n,x,y,z,sx,sy,sz,c,mat,solid,floor)
    end
    local function slab(n,x,y,z,sx,sy,sz,c,solid,floor)
        return p(n,x,y,z,sx,sy,sz,c,Enum.Material.Concrete,solid,floor)
    end
    local function metal(n,x,y,z,sx,sy,sz,c,solid)
        return p(n,x,y,z,sx,sy,sz,c,Enum.Material.Metal,solid,false)
    end
    local function neon(n,x,y,z,sx,sy,sz,c)
        return p(n,x,y,z,sx,sy,sz,c,Enum.Material.Neon,false,false)
    end
    local function glass(n,x,y,z,sx,sy,sz)
        return p(n,x,y,z,sx,sy,sz,blueGlass,Enum.Material.Glass,false,false)
    end
    local lh=(b.k=="citadel" and 18 or b.k=="industry" and 11 or 9)
    local door=(b.k=="citadel" and 16 or b.k=="industry" and 12 or 7.5)
    local W,D=w-3,d-3
    slab("PublicLobbyFloor",0,.1,0,W,.2,D,ivory,true,true)
    slab("RearWall",0,lh/2,D/2-.6,W,lh,1.2,primary,true,false)
    for _,s in ipairs({-1,1}) do
        slab("SideWall",s*(W/2-.6),lh/2,0,1.2,lh,D,primary,true,false)
        local wing=(W-door)/2
        -- The front has an open public entrance. Approved GLB-derived
        -- window bay provides the visual frame. Separate simple barrier.
        local cx=s*(door/2+wing/2)
        local front=-D/2+.6
        p("FrontGlassBarrier",cx,lh/2,front,wing,lh,1.0,blueGlass,Enum.Material.Glass,true,false).Transparency=.38
        metal("FrontSill",cx,1,front-.35,wing,2,.6,primary,true)
        metal("FrontHeader",cx,lh-1,front-.35,wing,2,.6,primary,true)
        for _,xx in ipairs({s*(door/2+2.5),s*(W/2-2.5)}) do
            if math.abs(xx)<W/2 then metal("PortalPier",xx,lh/2,front-.44,.7,lh,.8,accent,false) end
        end
        if (b.k=="market" or b.k=="terrace") and s==-1 then
            -- Source-derived 4.92 stud storefront bay; bevels omitted, original
            -- dimensions/materials and connected-component boundaries retained.
            module(m,origin,"BR_ARC_003",cx,1,front-.55)
        end
        metal("VerticalFin",s*(W/2-.8),h*.48,-D/2+.2,1.2,h*.78,1.1,isApex and goldMetal or navy,false)
    end
    slab("LobbyHeader",0,lh-.75,-D/2+.6,door,1.5,1.2,primary,true,false)
    if b.k=="market" or b.k=="court" then module(m,origin,"BR_ARC_004",0,0,-D/2+.2) end
    if b.k=="market" or b.k=="court" then
        module(m,origin,"BR_ARC_005",0,7.9,-D/2+1.0)
        module(m,origin,isApex and "BR_INT_107" or "BR_INT_106",(-W/2+5),.2,D/2-4)
        -- A small physical seat barrier matches the visual footprint.
        slab("LoungeCollider",-W/2+5,1.1,D/2-4,5.5,2,2.3,navy,true,false).Transparency=1
        slab("ReceptionCounter",W/2-6,2.0,D/2-5,6,3.5,2.4,navy,true,false)
        neon("CounterTrim",W/2-6,3.25,D/2-6.26,5.5,.14,.12,accent)
    elseif resident then
        slab("BuiltInLobbySeat",-W/2+4,1.15,D/2-4,5.5,2,2.2,navy,true,false)
        metal("SeatBack",-W/2+4,2.2,D/2-3,5.5,.8,.25,primary,false)
    end
    -- Upper levels are architectural shells; public lobby only. Stepped
    -- volumes, setbacks, ribbon glazing and roof gardens distinguish types.
    local tiers
    if b.k=="citadel" then
        tiers={{0,lh,h*.47,W-4,D-4},{0,h*.47,h*.72,W*.72,D*.70},{0,h*.72,h*.93,W*.40,D*.42}}
    elseif b.k=="terrace" then tiers={{0,lh,h*.65,W,D},{-W*.08,h*.65,h,W*.76,D*.78}}
    elseif b.k=="court" then tiers={{0,lh,h*.72,W,D},{W*.12,h*.72,h,W*.68,D*.68}}
    elseif b.k=="row" then tiers={{0,lh,h*.84,W,D},{0,h*.84,h,W*.82,D*.78}}
    elseif b.k=="research" or b.k=="apex" then tiers={{0,lh,h*.43,W,D},{0,h*.43,h*.8,W*.76,D*.76},{0,h*.8,h,W*.52,D*.56}}
    else tiers={{0,lh,h,W,D}} end
    for _,t in ipairs(tiers) do
        local x,y0,y1,tw,td=t[1],t[2],t[3],t[4],t[5]
        slab("StructuralVolume",x,(y0+y1)/2,0,tw,y1-y0,td,primary,true,false)
        local bands=math.max(1,math.min(4,math.floor((y1-y0)/6)))
        for j=1,bands do
            local y=y0+(y1-y0)*j/(bands+1)
            for _,s in ipairs({-1,1}) do
                glass("WindowRibbon",x,y,s*(td/2+.06),tw-4,math.min(3.5,(y1-y0)/(bands+1)*.66),.18)
                glass("SideWindowRibbon",x+s*(tw/2+.06),y,0,.18,math.min(3.5,(y1-y0)/(bands+1)*.66),td-4)
            end
            if j==bands then neon("AccentRibbon",x,y+2,-td/2-.14,tw-4,.17,.2,accent) end
        end
        metal("TerraceCornice",x,y1-.25,0,tw+.8,.5,td+.8,isApex and goldMetal or navy,true)
        if resident and b.k=="terrace" and y1<h then
            -- Source-derived balcony module within the building envelope.
            module(m,origin,"BR_ARC_006",x,y1-2.9,-td/2+2.3)
        end
    end
    -- Roof forms and facade silhouette, deliberately not generic cubes.
    if b.k=="citadel" then
        for _,s in ipairs({-1,1}) do
            for _,z in ipairs({-D*.32,D*.32}) do
                metal("CitadelButtress",s*W*.38,h*.31,z,5,h*.62,5,goldMetal,true)
                neon("CitadelSpine",s*W*.38,h*.44,z-2.65,.6,h*.28,.4,violet)
            end
            metal("CrownPylon",s*W*.13,h*.91,0,5,h*.18,7,navy,true)
            neon("CrownPylonLight",s*W*.13,h*.97,-3.6,.6,h*.06,.3,gold)
        end
        metal("CrownBridge",0,h-1,0,W*.32,2,7,goldMetal,true)
        label(m,origin,"APEX • CITADEL",W*.6,lh+2,-D/2-.2,gold)
    elseif b.k=="row" then
        for _,s in ipairs({-1,1}) do
            local roof=metal("SlopingRoof",0,h+.3,s*D*.17,W*.85,1,D*.38,navy,true)
            roof.CFrame=roof.CFrame*CFrame.Angles(math.rad(-s*11),0,0)
        end
    elseif b.k=="industry" then
        for _,s in ipairs({-1,1}) do metal("VentStack",s*W*.28,h+1.4,D*.21,4,3.2,5,navy,true) end
        neon("IndustrialGuide",0,lh+1,-D/2-.12,W-6,.28,.3,gold)
        label(m,origin,b.n,W*.62,lh+3,-D/2-.25,ivory)
    elseif b.k=="research" or b.k=="apex" then
        metal("EnergyCrown",0,h+.6,0,W*.38,1.2,D*.42,isApex and goldMetal or navy,true)
        neon("CrownEnergy",0,h+1.4,0,W*.30,.45,D*.31,accent)
    else
        metal("RoofPergola",0,h+.5,D*.08,W*.48,1,D*.32,navy,true)
        neon("PortalGuide",0,lh+1,-D/2-.1,door,.22,.24,accent)
        if b.k=="market" then label(m,origin,b.n,W*.52,lh+2.7,-D/2-.25,ivory) end
    end
    return m
end
local function road(root,r)
    local m=model(root,r.n);local a=r.rect;local zaxis=r.axis=="z"
    local cx,cz=(a[1]+a[2])/2,(a[3]+a[4])/2
    local length=zaxis and a[4]-a[3] or a[2]-a[1]
    local cf=CFrame.new(cx,12,cz)*CFrame.Angles(0,zaxis and 0 or math.pi/2,0)
    local function lane(n,x,w,y,h,c,mat,solid,walk)
        return localPart(m,cf,n,x,y,0,w,h,length,c,mat,solid,walk)
    end
    lane("ContinuousRoad",0,r.w,-.25,.5,asphalt,Enum.Material.Asphalt,true,true)
    local walk=r.w==80 and 10 or 8
    for _,s in ipairs({-1,1}) do
        lane("RaisedSidewalk",s*(r.w/2-walk/2),walk,.13,.26,pavement,Enum.Material.Concrete,true,true)
        lane("Kerb",s*(r.w/2-walk),.35,.18,.36,ivory,Enum.Material.Concrete,true,false)
        lane("EdgeLine",s*(r.w/2-walk-1),.18,.035,.06,ivory,Enum.Material.SmoothPlastic,false,false)
    end
    if r.w==80 then
        lane("Median",0,8,.16,.32,stone,Enum.Material.Concrete,true,true)
        lane("MedianGlow",0,.35,.34,.08,cyan,Enum.Material.Neon,false,false)
    else
        lane("CenterLine",0,.16,.039,.06,gold,Enum.Material.SmoothPlastic,false,false)
    end
    -- Four bridge pairs cross navigable-looking canals within contiguous road.
    if r.axis=="x" then
        for _,x in ipairs({-260,260}) do
            if x-16>=a[1] and x+16<=a[2] then
                for _,s in ipairs({-1,1}) do
                    box(m,"BridgeGuard",x,13.7,cz+s*(r.w/2-.3),32,3.0,.6,navy,Enum.Material.Metal,true,false)
                    glow(m,"BridgeGuide",x,15.26,cz+s*(r.w/2-.3),32,.16,.3,r.palette=="apex" and violet or cyan)
                    box(m,"BridgePier",x,6,cz+s*12,5,11,5,stone,Enum.Material.Concrete,true,false)
                end
                -- Deck underside joins the engineered abutments; no floating road.
                box(m,"BridgeDeckStructure",x,10.65,cz,32,2.2,r.w,stone,Enum.Material.Concrete,true,false)
            end
        end
    end
end
function B.contains(x,z,margin)
    margin=margin or 0
    for _,a in ipairs(P.walk) do if x>=a[1]-margin and x<=a[2]+margin and z>=a[3]-margin and z<=a[4]+margin then return true end end
    for _,r in ipairs(P.roads) do local a=r.rect;if x>=a[1]-margin and x<=a[2]+margin and z>=a[3]-margin and z<=a[4]+margin then return true end end
    return x>=60-margin and x<=116+margin and z>=96-margin and z<=136+margin
end
function B.prepareWater(terrain)
    local regions={}
    for _,r in ipairs(P.water) do
        local a=Region3.new(Vector3.new(r[1],-4,r[3]),Vector3.new(r[2],8,r[4]))
        local _,occupancy=terrain:ReadVoxels(a,4)
        for _,plane in ipairs(occupancy) do for _,line in ipairs(plane) do for _,v in ipairs(line) do assert(v==0,"Rebuild: occupied original terrain; no overwrite") end end end
        table.insert(regions,{CFrame.new((r[1]+r[2])/2,2,(r[3]+r[4])/2),Vector3.new(r[2]-r[1],12,r[4]-r[3])})
    end
    local old={terrain.WaterColor,terrain.WaterTransparency,terrain.WaterReflectance,terrain.WaterWaveSize,terrain.WaterWaveSpeed}
    local written=0
    local function apply()
        for i,r in ipairs(regions) do written=i;terrain:FillBlock(r[1],r[2],Enum.Material.Water) end
        terrain.WaterColor=Color3.fromRGB(28,105,130);terrain.WaterTransparency=.35;terrain.WaterReflectance=.12;terrain.WaterWaveSize=.16;terrain.WaterWaveSpeed=8
    end
    local function rollback()
        -- Regions were proven empty, so AIR restores their exact initial occupancy.
        for i=written,1,-1 do terrain:FillBlock(regions[i][1],regions[i][2],Enum.Material.Air) end
        terrain.WaterColor=old[1];terrain.WaterTransparency=old[2];terrain.WaterReflectance=old[3];terrain.WaterWaveSize=old[4];terrain.WaterWaveSpeed=old[5]
        written=0
    end
    return apply,rollback
end
function B.hideAlpha(terrain,hidden)
    local count=0
    for _,tile in ipairs(terrain:GetDescendants()) do
        if tile:IsA("MeshPart") then
            assert(not tile.CanCollide,"Alpha terrain unexpectedly collidable")
            table.insert(hidden,{tile,tile.Transparency,tile.CastShadow});tile.Transparency=1;tile.CastShadow=false;count=count+1
        end
    end
    assert(count==16,"Original Alpha02 terrain tile count changed")
end
function B.prepare()
    assert(RunService:IsStudio(),"Stage04B4 rebuild is Studio-only")
    local source=Http:JSONDecode(Art.manifest).models
    local inventory=Http:JSONDecode(Art.inventory)
    local templates=Loader.validate()
    local root=Instance.new("Folder");root.Name="BR04B4_RebuiltCity"
    local ok,err=pcall(function()
        for i,r in ipairs(P.land) do
            local m=model(root,"CoastalFoundation_"..i)
            rect(m,"LandMass",r,11.55,11.55,stone,Enum.Material.Rock,false,false)
        end
        for i,r in ipairs(P.walk) do
            local m=model(root,"WalkableBlock_"..i)
            rect(m,"CityGround",r,11.75,.35,Color3.fromRGB(105,110,120),Enum.Material.Concrete,true,true)
        end
        for i,r in ipairs(P.coast) do
            local m=model(root,"NaturalShore_"..i)
            rect(m,"SandPromenade",r,11.86,.18,sand,Enum.Material.Sand,false,false)
            local side=r[1]<0 and -1 or 1
            local inner=side==-1 and {r[2],r[2]+8,r[3],r[4]} or {r[1]-8,r[1],r[3],r[4]}
            rect(m,"CoastalGreenbelt",inner,11.87,.18,green,Enum.Material.Grass,false,false)
        end
        for _,r in ipairs(P.roads) do road(root,r) end
        for i,r in ipairs(P.parks) do
            local m=model(root,"GardenCourt_"..i);rect(m,"GardenLawn",r,11.86,.16,green,Enum.Material.Grass,false,false)
        end
        for _,b in ipairs(P.buildings) do building(root,b) end
        for _,a in ipairs(P.assets) do
            local s=assert(source[a.key],"No approved model "..a.key)
            assert(inventory[s.asset_id] and inventory[s.asset_id].sha256==s.sha256,"Unapproved original asset")
            local lit=(a.key=="BR_MON_002" or a.key=="BR_ARC_002_INTERIOR_R04_LAYOUT")
            approved(root,templates,s,a.n,a.x,a.z,a.yaw,a.y,lit)
        end
        -- Ground-level connection to LabEast, avoiding the competitive arena.
        local ramp=model(root,"ResearchAccessibleRamp")
        local a,b=Vector3.new(88,16,96),Vector3.new(88,11.75,136)
        local cf=CFrame.lookAt((a+b)/2,b)
        local p=box(ramp,"Ramp",0,0,0,24,.5,(b-a).Magnitude,pavement,Enum.Material.Concrete,true,true)
        p.CFrame=cf-cf.UpVector*.25
        -- Water-edge quay rails intentionally do not close bridge entrances.
        for _,x in ipairs({-276,-244,244,276}) do
            local cursor=-768
            for _,z in ipairs({-616,-360,224,480,768+22}) do
                local last=math.min(768,z-22)
                if last>cursor then
                    local m=model(root,"CanalPromenade")
                    box(m,"QuayRail",x,13.0,(cursor+last)/2,.45,2.5,last-cursor,navy,Enum.Material.Metal,true,false)
                    glow(m,"QuayRibbon",x,14.3,(cursor+last)/2,.22,.1,last-cursor,cyan)
                end
                cursor=z+22
            end
        end
        local count,lights=0,0
        for _,o in ipairs(root:GetDescendants()) do
            if o:IsA("BasePart") then count=count+1 elseif o:IsA("Light") then lights=lights+1 end
        end
        assert(count<=5600 and lights<=24,"Rebuild budget exceeded: "..count.."/"..lights)
        root:SetAttribute("BR_Parts",count);root:SetAttribute("BR_Lights",lights)
        root:SetAttribute("BR_AuthoredBuildings",#P.buildings);root:SetAttribute("BR_ApprovedPlacements",#P.assets)
        root:SetAttribute("BR_ArtStatus","PENDING_VISUAL_APPROVAL");root:SetAttribute("BR_NativeWater",true)
    end)
    if not ok then root:Destroy();error(err,2) end
    return root
end
return table.freeze(B)
