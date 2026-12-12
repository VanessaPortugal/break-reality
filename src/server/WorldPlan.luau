-- Pure deterministic plan; no engine objects, randomness or network.
local P={}
function P.build(C,K)
    local plan={parts={},models={},floorNames={},count=0}
    local function solid(name,x,y,z,sx,sy,sz,material,color,kind,rx,ry,rz)
        table.insert(plan.parts,{name=name,x=x,y=y,z=z,sx=sx,sy=sy,sz=sz,material=material,color=color,
            kind=kind,rx=rx or 0,ry=ry or 0,rz=rz or 0})
        plan.count=plan.count+1
    end
    local function model(id,x,y,z,yaw,color,label)
        local parts=K.build(id,color)
        table.insert(plan.models,{id=id,x=x,y=y,z=z,yaw=yaw or 0,parts=parts,label=label or ""})
        plan.count=plan.count+#parts
    end
    local function platform(id)
        local z=C.ZONES[id]
        local name=id.."Floor"
        solid(name,z.x,z.floor-0.5,z.z,z.width,1,z.depth,"Concrete","Titanium","floor")
        plan.floorNames[id]=name
        solid(id.."Undercarriage",z.x,z.floor-4,z.z,z.width-6,6,z.depth-6,"Metal","Graphite","decor")
        solid(id.."FloatingBase",z.x,z.floor-10,z.z,z.width-18,6,z.depth-18,"Slate","Graphite","decor")
        for _,side in ipairs({-1,1}) do
            solid(id.."EdgeBand",z.x+side*(z.width/2-1),z.floor-2,z.z,1,0.3,z.depth-3,"Neon","Cyan","detail")
        end
    end
    local function guard(name,x,y,z,sx,sz)
        solid(name,x,y+1.5,z,sx,3,sz,"Metal","Titanium","guard")
    end
    -- Guard edges, with openings at the actual bridge endpoints.
    local function side(id,axis,edge,low,high,openLow,openHigh)
        local z=C.ZONES[id]
        local function segment(a,b)
            if b-a<=0.01 then return end
            if axis=="x" then guard(id.."Guard",edge,z.floor,(a+b)/2,0.65,b-a)
            else guard(id.."Guard",(a+b)/2,z.floor,edge,b-a,0.65) end
        end
        if openLow then segment(low,openLow); segment(openHigh,high) else segment(low,high) end
    end
    for _,id in ipairs({"LAB","SPAWN","TRAIN"}) do platform(id) end
    -- Derive perimeter coordinates from the shared technical zone dimensions.
    local function perimeter(id,west,east,south,north)
        local z=C.ZONES[id]
        local minX,maxX=z.x-z.width/2,z.x+z.width/2
        local minZ,maxZ=z.z-z.depth/2,z.z+z.depth/2
        local function edge(axis,fixed,lo,hi,opening)
            if opening then side(id,axis,fixed,lo,hi,opening.center-opening.half,opening.center+opening.half)
            else side(id,axis,fixed,lo,hi) end
        end
        edge("x",minX,minZ,maxZ,west)
        edge("x",maxX,minZ,maxZ,east)
        edge("z",minZ,minX,maxX,south)
        edge("z",maxZ,minX,maxX,north)
    end
    local south=C.BRIDGES.SOUTH
    local training=C.BRIDGES.TRAIN_ACCESS
    perimeter("LAB",{center=training.az,half=training.width/2+5},nil,{center=south.bx,half=south.width/2+1},nil)
    perimeter("SPAWN",nil,nil,nil,{center=south.ax,half=south.width/2+1})
    perimeter("TRAIN",nil,{center=training.bz,half=training.width/2+5},nil,nil)
    local atan2=math.atan2 or math.atan
    local function bridge(id)
        local b=C.BRIDGES[id]
        if not b.enabled then return end
        local dx,dy,dz=b.bx-b.ax,b.by-b.ay,b.bz-b.az
        local horizontal=math.sqrt(dx*dx+dz*dz)
        local length=math.sqrt(horizontal*horizontal+dy*dy)
        local slope=math.atan(dy/horizontal)
        local yaw=math.deg(atan2(dx,dz))
        local nx,ny,nz=-dx/horizontal*math.sin(slope),math.cos(slope),-dz/horizontal*math.sin(slope)
        local cx,cy,cz=(b.ax+b.bx)/2,(b.ay+b.by)/2,(b.az+b.bz)/2
        local pitch=-math.deg(slope)
        -- One continuous sloped collision surface; top face joins exact endpoints.
        solid(id.."Deck",cx-nx/2,cy-ny/2,cz-nz/2,b.width,1,length,"Metal","Titanium","floor",pitch,yaw)
        local rightX,rightZ=dz/horizontal,-dx/horizontal
        for _,s in ipairs({-1,1}) do
            local offset=s*(b.width/2-0.3)
            solid(id.."Guard",cx+rightX*offset+nx*1.5,cy+ny*1.5,cz+rightZ*offset+nz*1.5,
                0.6,3,length,"Metal","Titanium","guard",pitch,yaw)
            solid(id.."Guide",cx+rightX*(offset-s*0.4)+nx*0.04,cy+ny*0.04,cz+rightZ*(offset-s*0.4)+nz*0.04,
                0.18,0.05,length,"Neon","Cyan","decor",pitch,yaw)
        end
    end
    bridge("SOUTH"); bridge("TRAIN_ACCESS")
    -- Lab interior: retain central circulation and 8 outward-facing physics lanes.
    local lab=C.ZONES.LAB
    for _,x in ipairs({-40,40}) do
        for _,z in ipairs({-40,0,40}) do
            model("BR-ARC-005",lab.x+x,lab.floor,lab.z+z,0)
            solid("Tower",lab.x+x,lab.floor+24,lab.z+z,3,24,3,"Concrete","Titanium","decor")
        end
    end
    for _,x in ipairs({-24,-8,8,24}) do
        model("BR-ARC-003",lab.x+x,lab.floor,lab.z+lab.depth/2-1,0)
        if math.abs(x)>8 then model("BR-ARC-003",lab.x+x,lab.floor,lab.z-lab.depth/2+1,180) end
    end
    -- Open central canopy, ring at Y58 (no player-accessible mezzanine).
    for i=0,7 do
        local a=i*math.pi/4
        solid("CrownSegment",lab.x+32*math.cos(a),C.CROWN_Y,lab.z+32*math.sin(a),25,4,6,"Metal","Graphite","decor",0,90-math.deg(a))
        solid("CrownLight",lab.x+32*math.cos(a),C.CROWN_Y-2.1,lab.z+32*math.sin(a),24,0.2,2,"Neon","Violet","detail",0,90-math.deg(a))
    end
    model("BR-MCH-006",C.CORE.x,C.CORE.y,C.CORE.z,0)
    for _,placement in ipairs(C.ART) do model(placement.id,placement.x,placement.y,placement.z,placement.yaw) end
    for i=1,C.STATION_COUNT do
        local s=C.station(i)
        local color=s.direction==1 and "Cyan" or "Amber"
        solid("StationMark_"..i,s.x,lab.floor+0.035,s.z,6,0.06,6,"SmoothPlastic",color,"decor")
        solid("LaneLine_"..i,s.x-4,lab.floor+0.025,s.z+s.direction*17,0.15,0.04,30,"Neon",color,"decor")
        solid("LaneLine_"..i,s.x+4,lab.floor+0.025,s.z+s.direction*17,0.15,0.04,30,"Neon",color,"decor")
        -- Machine panels are behind the console, not on prompt or cube hitboxes.
        solid("StationNumber_"..i,s.x,lab.floor+0.03,s.consoleZ,4,0.04,3,"Metal","Graphite","detail")
    end
    local colors={"Green","Violet","Orange"}
    -- Crystal geometry is integrated into the individual source pedestals below.
    model("BR-ARC-013",lab.x,lab.floor+8,lab.z-lab.depth/2+6,0,nil,"SECTOR ZERO  /  LAB")
    model("BR-ARC-013",training.ax+3,lab.floor+3,training.az,90,nil,"TRAINING")
    model("BR-ARC-013",C.TERMINAL.x,lab.floor+4,C.TERMINAL.z+4,180,nil,"RESEARCH  /  TERMINAL")
    -- Spawn: arrival pad is the real SpawnLocation; this is its visual trim.
    local sp=C.ZONES.SPAWN
    model("BR-INT-001",C.SPAWN.x,sp.floor,C.SPAWN.z,0)
    model("BR-MCH-005",sp.x,sp.floor,south.az-4,0)
    model("BR-ARC-013",sp.x,sp.floor+8,south.az-3,0,nil,"SECTOR ZERO  /  LAB →")
    model("BR-ARC-013",C.GATE.x,sp.floor+3,C.GATE.z-6,180,nil,"PVP  /  OPTIONAL")
    for _,x in ipairs({-24,24}) do
        for _,z in ipairs({-18,18}) do model("BR-ARC-005",sp.x+x,sp.floor,sp.z+z,0) end
    end
    for _,z in ipairs({-14,14}) do
        model("BR-ARC-014",sp.x,sp.floor+0.015,sp.z+z,90)
    end
    -- Training gallery: visual prototypes outside pad trajectories/recovery.
    local tr=C.ZONES.TRAIN
    for _,x in ipairs({-40,40}) do
        for _,z in ipairs({-40,40}) do model("BR-ARC-005",tr.x+x,tr.floor,tr.z+z,0) end
    end
    model("BR-ARC-013",training.bx-3,tr.floor+3,training.bz,90,nil,"TRAINING  /  LAB")
    model("BR-ARC-013",tr.x,tr.floor+5,tr.z-tr.depth/2+6,0,nil,"IMPACTS  /  SAFE ENTRY")
    -- P09 ART002: coherent industrial lab, layered modular architecture.
    -- All added descriptors are decorative; original structural geometry is untouched.
    local y=lab.floor
    for _,x in ipairs({-36,-12,12,36}) do
        for _,z in ipairs({-36,-12,12,36}) do
            solid("LabFloorPanel",x,y+.012,z,23.7,.024,23.7,"Concrete","Concrete","decor")
            solid("PanelSeam",x,y+.028,z-11.8,23.4,.025,.11,"Metal","Graphite","decor")
        end
    end
    -- Continuous contrasting circulation spine, no physical floor changes.
    solid("LabSpine",0,y+.048,-26,9,.025,38,"SmoothPlastic","Graphite","decor")
    for _,x in ipairs({-4.6,4.6}) do
        solid("SpineGuide",x,y+.07,-26,.16,.04,38,"Neon","Cyan","decor")
    end
    -- Perimeter ribs and overhead gantry; do not build a roof over test lanes.
    for _,x in ipairs({-46,46}) do
        for _,z in ipairs({-42,-20,0,20,42}) do
            solid("LabRib",x,y+12,z,2,24,3,"Metal","Graphite","decor")
            solid("RibFoot",x,y+1.5,z,3,3,4,"Metal","Titanium","decor")
            solid("RibCap",x,y+23,z,3,2,4,"Metal","Titanium","decor")
            solid("RibSignal",x*.97,y+8,z,.18,8,.5,"Neon","Cyan","decor")
        end
        solid("GantryLong",x,y+24,0,3,3,88,"Metal","Graphite","decor")
        solid("GantryLight",x*.96,y+22.4,0,.3,.1,87,"Neon","Cyan","decor")
    end
    for _,z in ipairs({-43,43}) do
        solid("GantryCross",0,y+26,z,90,3,3,"Metal","Graphite","decor")
        solid("GantryCrossLight",0,y+24.4,z,88,.15,.3,"Neon","Cyan","decor")
        for _,x in ipairs({-32,32}) do
            solid("Brace",x,y+20,z,2,14,2,"Metal","Titanium","decor",0,0,x<0 and -28 or 28)
        end
    end
    -- Raised visual galleries, upper glazing and amber structural bands.
    -- They are exterior cladding, not an accessible second floor.
    for _,x in ipairs({-46,46}) do
        for _,z in ipairs({-31,-10,10,31}) do
            solid("GalleryWindowFrame",x,y+17,z,1.2,7,18,"Metal","Graphite","decor")
            solid("GalleryWindow",x*.985,y+17,z,.18,5.4,15.8,"Glass","Glass","decor")
            solid("GallerySill",x*.97,y+13.4,z,1.4,.4,18,"Metal","Titanium","decor")
            solid("GalleryAmberBand",x*.965,y+12.8,z,.18,.18,17.6,"Neon","Amber","decor")
        end
    end
    -- Lower solid rail caps follow the existing guarded segments, including their openings.
    local guardCount=#plan.parts
    for i=1,guardCount do
        local p=plan.parts[i]
        if p.name=="LABGuard" then
            solid("LabGuardCap",p.x,p.y+1.42,p.z,p.sx+.12,.18,p.sz+.12,"Metal","Amber","decor")
        end
    end
    -- Suspended reactor: layered containment housing around existing core.
    for i=0,7 do
        local a=i*math.pi/4
        local x,z=10*math.cos(a),10*math.sin(a)
        solid("ReactorRingLower",x,C.CORE.y+3,z,8,1.5,2,"Metal","Graphite","decor",0,90-math.deg(a))
        solid("ReactorRingUpper",x,C.CORE.y+15,z,8,1.5,2,"Metal","Graphite","decor",0,90-math.deg(a))
        solid("ReactorRingSignal",x,C.CORE.y+4,z,7.6,.18,1.3,"Neon","Violet","decor",0,90-math.deg(a))
        if i%2==0 then solid("ReactorFeed",x,C.CORE.y+19,z,1.1,7,1.1,"Metal","Titanium","decor") end
    end
    -- Projected containment circle and directional marks on the lab deck.
    for i=0,7 do
        local a=i*math.pi/4
        solid("CoreFloorRing",7*math.cos(a),y+.075,7*math.sin(a),5.4,.04,.22,"Neon","Violet","decor",0,90-math.deg(a))
    end
    for _,z in ipairs({-138,-116,-94,-72}) do
        local deckY=12+(z+152)*4/104
        for _,side in ipairs({-1,1}) do
            solid("ArrivalArrow",side*.85,deckY+.075,z,2.4,.06,.22,"Neon","Cyan","decor",0,side*35)
        end
    end
    -- Actual experiment terminals are aligned to these shells, not replaced by them.
    for i=1,C.STATION_COUNT do
        local s=C.station(i); local hue=s.direction==1 and "Cyan" or "Amber"
        solid("BenchBase",s.x,y+.22,s.consoleZ,8,.42,4,"Metal","Graphite","decor")
        solid("BenchShoulderL",s.x-2.8,y+1.15,s.consoleZ,1.25,1.8,3.6,"Metal","Titanium","decor")
        solid("BenchShoulderR",s.x+2.8,y+1.15,s.consoleZ,1.25,1.8,3.6,"Metal","Titanium","decor")
        solid("BenchMonitor",s.x,y+2.9,s.consoleZ,3.8,.22,2.2,"Metal","Graphite","decor",-12*s.direction)
        solid("BenchScreen",s.x,y+3.04,s.consoleZ,3.2,.08,1.6,"Neon",hue,"decor",-12*s.direction)
        solid("CubeDock",s.x,y+.09,s.z,5.6,.12,5.6,"Metal","Graphite","decor")
        for _,dx in ipairs({-2.65,2.65}) do
            solid("DockLight",s.x+dx,y+.18,s.z,.2,.1,5.1,"Neon",hue,"decor")
        end
    end
    for i,x in ipairs(C.SOURCE_X) do
        local hue=colors[i]
        solid("SourcePedestal",x,y+.55,C.SOURCE_Z,5.8,1,5.8,"Metal","Graphite","decor")
        solid("SourceHousing",x,y+1.4,C.SOURCE_Z,3.8,.7,3.8,"Metal","Titanium","decor")
        solid("SourceRing",x,y+1.82,C.SOURCE_Z,3.2,.12,3.2,"Neon",hue,"decor")
        solid("SourceCrystal",x,y+3.2,C.SOURCE_Z,1.65,2.7,1.65,"Neon",hue,"decor",12,45,20)
        for _,dx in ipairs({-2.4,2.4}) do
            solid("SourceProng",x+dx,y+2.1,C.SOURCE_Z,.65,3,.65,"Metal","Titanium","decor")
        end
    end
    -- P07 finish: visual-only skirt, edge strips and sector markings; ArenaService
    -- owns the sole competitive floor. Nothing extends its walkable footprint.
    local a=C.ARENA
    local h=a.half
    solid("ArenaSkirt",a.x,a.floor-2.5,a.z,2*h-1,3,2*h-1,"Metal","Graphite","decor")
    solid("ArenaLowerCore",a.x,a.floor-6,a.z,2*h-9,4,2*h-9,"Metal","Titanium","decor")
    for _,side in ipairs({-1,1}) do
        local hue=side<0 and "Cyan" or "Amber"
        solid("ArenaEdge",a.x+side*(h-.35),a.floor+.025,a.z,.3,.04,2*h-.4,"Neon",hue,"decor")
        solid("ArenaEdge",a.x,a.floor+.025,a.z+side*(h-.35),2*h-.4,.04,.3,"Neon","Violet","decor")
        for _,z in ipairs({-h+2,h-2}) do
            solid("ArenaCornerMark",a.x+side*(h-2),a.floor+.035,a.z+z,3,.05,3,"SmoothPlastic",hue,"decor")
            solid("ArenaUnderLight",a.x+side*(h-2),a.floor-2,a.z+z,1,.25,1,"Neon","Violet","detail")
        end
        solid("ArenaLane",a.x+side*12,a.floor+.025,a.z,0.15,.04,2*h-5,"SmoothPlastic",hue,"decor")
    end
    -- Reserved zones are not walkable; only functional 40x40 arena is generated by ArenaService.
    assert(plan.count+C.GAMEPLAY_RESERVE<=C.STATIC_BUDGET,"Sector Zero exceeds static part budget")
    return plan
end
return table.freeze(P)
