-- P10 Alpha03: contiguous urban extension; original imported mesh IDs never changed.
local City={}
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local colors={asphalt=rgb(45,52,72),walk=rgb(164,171,193),grass=rgb(76,145,119),cream=rgb(239,222,199),navy=rgb(36,55,93),pink=rgb(222,119,177),cyan=rgb(35,222,245),gold=rgb(249,175,72),violet=rgb(157,91,230),glass=rgb(67,121,164)}
local function part(parent,name,x,y,z,w,h,d,color,solid,material,detail)
    local p=Instance.new('Part');p.Name=name;p.Size=Vector3.new(w,h,d);p.Position=Vector3.new(x,y,z);p.Anchored=true
    p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.CanCollide=solid;p.CanTouch=false;p.CanQuery=solid;p.CastShadow=solid and not detail
    if not solid then p:SetAttribute('BR_Decoration',true);p:SetAttribute('BR_GraphicDetail',detail==true) end
    p.Parent=parent;return p
end
local function chunk(parent,name)
    local m=Instance.new('Model');m.Name=name;m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    pcall(function() m.LevelOfDetail=Enum.ModelLevelOfDetail.StreamingMesh end)
    m.Parent=parent;return m
end
local function tile(m,name,x,z,w,d,color,y)
    return part(m,name,x,(y or 12)-.5,z,w,1,d,color,true,Enum.Material.Concrete)
end
local function stripe(m,x,z,w,d,c)
    return part(m,'StreetMark',x,12.38,z,w,.10,d,c,false,Enum.Material.SmoothPlastic,true)
end
local function tree(m,x,z)
    part(m,'TreeTrunk',x,15,z,2.2,6,2.2,rgb(102,72,52),true,Enum.Material.Wood)
    local p=part(m,'TreeCrown',x,21,z,10,9,10,colors.grass,false,Enum.Material.Grass);p.Shape=Enum.PartType.Ball
    local q=part(m,'TreeCrownLight',x-2,24,z+1,6,6,6,rgb(125,182,109),false,Enum.Material.Grass,true);q.Shape=Enum.PartType.Ball
end
local function bench(m,x,z)
    part(m,'BenchSeat',x,14,z,8,.7,2.5,colors.gold,false,Enum.Material.Wood,true)
    part(m,'BenchBack',x,15.5,z+1,8,2,.5,colors.navy,false,Enum.Material.Metal,true)
    for _,dx in ipairs({-3,3}) do part(m,'BenchLeg',x+dx,13,z,.8,2,2,colors.navy,false,Enum.Material.Metal,true) end
end
local function lamp(m,x,z)
    part(m,'LampPost',x,18,z,1,12,1,colors.navy,false,Enum.Material.Metal,true)
    part(m,'LampHead',x,24,z,3,1,3,colors.cyan,false,Enum.Material.Neon,true)
end
local function building(m,x,z,w,d,h,accent,shop)
    local base=12; local roof=base+h
    if shop then
        -- Walkable interior: no full-box collision; entrance has 14-stud clear opening.
        part(m,'ShopFloor',x,12.12,z,w,.24,d,colors.cream,true,Enum.Material.Concrete)
        part(m,'ShopBack',x,base+h/2,z-d/2,w,h,1.4,colors.cream,true)
        for _,side in ipairs({-1,1}) do
            part(m,'ShopSide',x+side*w/2,base+h/2,z,1.4,h,d,accent,true)
            local width=(w-14)/2
            part(m,'FrontWing',x+side*(14/2+width/2),base+h/2,z+d/2,width,h,1.4,colors.glass,true,Enum.Material.Glass)
        end
        part(m,'DoorLintel',x,roof-2,z+d/2,14,4,1.4,accent,true)
        part(m,'Counter',x-w/2+6,14,z-d/2+7,4,4,10,colors.navy,true)
        part(m,'ShopRoof',x,roof,z,w+2,1.6,d+2,colors.navy,true)
    else
        part(m,'Tower',x,base+h/2,z,w,h,d,accent,true,Enum.Material.Concrete)
        for y=base+9,roof-5,12 do
            part(m,'WindowBandFront',x,y,z+d/2+.08,w-4,3,.18,colors.glass,false,Enum.Material.Glass,true)
            part(m,'WindowBandBack',x,y,z-d/2-.08,w-4,3,.18,colors.glass,false,Enum.Material.Glass,true)
        end
        part(m,'RoofCrown',x,roof+1,z,w+2,2,d+2,colors.navy,true)
    end
    part(m,'NeonFacade',x,roof+1.4,z+d/2+1,w-3,.55,.55,colors.cyan,false,Enum.Material.Neon)
end
local function ramp(m,a,b,width)
    local cf=CFrame.lookAt((a+b)/2,b);local p=part(m,'AccessibleRamp',0,0,0,width,1,(b-a).Magnitude,colors.walk,true,Enum.Material.Concrete)
    p.CFrame=cf-cf.UpVector*.5
end
local function key(p,model)
    local n=p;while n and n~=model do local k=n.Name:match('^(PLAZA_%d%d%d%d_[%w]+)');if k then return k end;n=n.Parent end
end
local function extent(p)
    local s=p.Size/2;local c=p.CFrame;local r,u,b=c.RightVector,c.UpVector,c.LookVector
    return Vector3.new(math.abs(r.X)*s.X+math.abs(u.X)*s.Y+math.abs(b.X)*s.Z,math.abs(r.Y)*s.X+math.abs(u.Y)*s.Y+math.abs(b.Y)*s.Z,math.abs(r.Z)*s.X+math.abs(u.Z)*s.Y+math.abs(b.Z)*s.Z)
end
local function vegetation(stage,layout)
    local plaza=stage:FindFirstChild('PLAZA');local trunks,foliage={},{};if not plaza then return end
    for _,p in ipairs(plaza:GetDescendants()) do if p:IsA('MeshPart') then
        local k=key(p,plaza);local mat=k and k:match('_([%w]+)$')
        if mat=='bark' then table.insert(trunks,p) elseif mat and mat:match('^leaf') then table.insert(foliage,p) end
    end end
    table.sort(trunks,function(a,b) return key(a,plaza)<key(b,plaza) end)
    local groups={};for _,t in ipairs(trunks) do groups[t]={t} end
    for _,p in ipairs(foliage) do
        local best,dist=nil,18
        for _,t in ipairs(trunks) do local d=(Vector2.new(p.Position.X,p.Position.Z)-Vector2.new(t.Position.X,t.Position.Z)).Magnitude;if d<dist then best,dist=t,d end end
        if best then table.insert(groups[best],p) end
    end
    local moved,review=0,0
    for _,t in ipairs(trunks) do
        local g=groups[t];local intersects=false;local safe=#g>1
        for _,p in ipairs(g) do
            local e=extent(p);local v=p.Position
            if math.max(e.X,e.Z)>15 then safe=false end
            for _,o in ipairs(layout.obstacles) do
                if o[1]:match('^PLAZA_006[3-8]$') and math.abs(v.X-o[2])<e.X+o[5]/2+2 and math.abs(v.Z-o[4])<e.Z+o[7]/2+2 then intersects=true end
            end
        end
        if intersects and safe and moved<4 then
            -- Original mesh group relocated intact to eastern park; never change asset IDs or remove geometry.
            local target=Vector3.new(330+(moved%2)*32,12+extent(t).Y,88+math.floor(moved/2)*32)
            local delta=target-t.Position;for _,p in ipairs(g) do p.CFrame=p.CFrame+delta end;moved=moved+1
        elseif intersects then review=review+1 end
    end
    print('[BR A03] Tree clusters relocated',moved,'ambiguous clusters requiring QA',review)
end
function City.build(world,stage,layout)
    assert(stage and stage:GetAttribute('BR_Alpha02')==true,'Original art required')
    vegetation(stage,layout)
    local terrain=stage:FindFirstChild('TERRAIN');if terrain then terrain:PivotTo(terrain:GetPivot()+Vector3.new(0,-26,0)) end
    for _,m in ipairs(stage:GetChildren()) do if m:IsA('Model') then pcall(function() m.LevelOfDetail=Enum.ModelLevelOfDetail.StreamingMesh end) end end
    local city=Instance.new('Folder');city.Name='BR_City03';city.Parent=world
    -- 1,024 x 1,024 walkable city, tiled for streaming. Existing raised gameplay floors remain above it.
    for ix=-2,1 do for iz=-2,1 do
        local m=chunk(city,('Ground_%d_%d'):format(ix,iz));tile(m,'Foundation',ix*256+128,iz*256+128,256,256,colors.walk,11.85)
    end end
    -- Two 48-stud avenues run outside original core; cross streets have 28-stud carriageways.
    for _,x in ipairs({-260,260}) do for iz=-2,1 do
        local z=iz*256+128;local m=chunk(city,('Avenue_%d_%d'):format(x,iz));tile(m,'Avenue',x,z,48,256,colors.asphalt)
        for _,s in ipairs({-1,1}) do
            local lo,hi=z-128,z+128;local cursor=lo
            for _,cross in ipairs({-330,160,360}) do
                local a,b=math.max(lo,cross-14),math.min(hi,cross+14)
                if b>a then if a>cursor then tile(m,'Sidewalk',x+s*29,(cursor+a)/2,10,a-cursor,colors.cream,12.25) end;cursor=math.max(cursor,b) end
            end
            if hi>cursor then tile(m,'Sidewalk',x+s*29,(cursor+hi)/2,10,hi-cursor,colors.cream,12.25) end
        end
        for j=-96,96,48 do stripe(m,x,z+j,1,12,colors.gold) end
        lamp(m,x+35,z-64);lamp(m,x-35,z+64)
    end end
    for _,z in ipairs({-330,160,360}) do for ix=-2,1 do
        local x=ix*256+128;local m=chunk(city,('Cross_%d_%d'):format(z,ix));tile(m,'CrossStreet',x,z,256,28,colors.asphalt,12.02)
        for _,s in ipairs({-1,1}) do
            local lo,hi=x-128,x+128;local cursor=lo
            for _,avenue in ipairs({-260,260}) do
                local a,b=math.max(lo,avenue-24),math.min(hi,avenue+24)
                if b>a then if a>cursor then tile(m,'Sidewalk',(cursor+a)/2,z+s*19,a-cursor,10,colors.cream,12.26) end;cursor=math.max(cursor,b) end
            end
            if hi>cursor then tile(m,'Sidewalk',(cursor+hi)/2,z+s*19,hi-cursor,10,colors.cream,12.26) end
        end
        for j=-96,96,48 do stripe(m,x+j,z,12,1,colors.gold) end
    end end
    -- Widen existing access paths without moving laboratory, arena, spawn or stations.
    local links=chunk(city,'CoreConnections')
    ramp(links,Vector3.new(0,12,-80),Vector3.new(0,16,-48),48)
    ramp(links,Vector3.new(-48,16,-32),Vector3.new(-112,16,-112),28)
    ramp(links,Vector3.new(128,16,0),Vector3.new(205,12,0),40)
    ramp(links,Vector3.new(-208,16,-112),Vector3.new(-226,12,-112),28)
    ramp(links,Vector3.new(0,16,96),Vector3.new(0,12,144),48)
    ramp(links,Vector3.new(-160,16,-160),Vector3.new(-160,12,-206),28)
    -- Peripheral blocks, no overlap with original core (-208..160, -272..96).
    for _,side in ipairs({-1,1}) do
        for i,z in ipairs({-435,-235,-70,245,435}) do
            local m=chunk(city,('District_%d_%d'):format(side,i));local x=side*390
            local accent=({colors.pink,colors.navy,colors.cyan,colors.gold,colors.glass})[i]
            if side==1 and i>=4 then accent=colors.violet;m.Name="APEX_"..i end
            building(m,x-38,z,54,48,26+i*3,accent,true)
            building(m,x+38,z,54,48,48+i*10,colors.navy,false)
            tree(m,x-65,z+35);bench(m,x,z+35)
        end
    end
    -- Park and main northern plaza: 120 studs, open space for powers.
    local parking=chunk(city,'ReservaVeiculos');tile(parking,'Parking',-390,105,112,76,colors.asphalt,12)
    for x=-435,-345,15 do stripe(parking,x,105,0.7,22,colors.cream) end
    local park=chunk(city,'JardimVolt');tile(park,'Park',350,105,112,76,colors.grass,12.25)
    for _,z in ipairs({76,136}) do for _,x in ipairs({310,390}) do tree(park,x,z) end end
    bench(park,350,132);stripe(park,350,105,6,70,colors.cream)
    local plaza=chunk(city,'PracaNorte');tile(plaza,'Plaza',0,250,140,140,colors.cream,12.2)
    for _,x in ipairs({-60,60}) do for _,z in ipairs({192,308}) do tree(plaza,x,z);lamp(plaza,x,z-8) end end
    for _,x in ipairs({-52,52}) do bench(plaza,x,250) end
    stripe(plaza,0,250,2,128,colors.cyan)
    -- Distant skyline uses a small number of silhouettes, not a fake playable map.
    local horizon=chunk(city,'Skyline');horizon.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
    for i=-5,5 do for _,side in ipairs({-1,1}) do
        local h=55+((i*17+75)%85)
        part(horizon,'DistantTower',i*115,5+h/2,side*650,70,h,64,side==1 and colors.violet or colors.glass,false)
        part(horizon,'DistantTower',side*650,5+h/2,i*115,64,h,70,colors.navy,false)
    end end
    world:SetAttribute('BR_City03Ready',true)
    print('[BR A03] Urban expansion ready; no external assets')
end
return table.freeze(City)
