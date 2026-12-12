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
    for i,x in ipairs(C.SOURCE_X) do
        model("BR-INT-006",x,lab.floor+5.6,C.SOURCE_Z,0,colors[i])
    end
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
