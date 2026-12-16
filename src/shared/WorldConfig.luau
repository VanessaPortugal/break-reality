-- ART002 coordinates in studs. X east, Y up, Z north. Floor is top surface.
-- Engine-independent configuration, shared by server, UI and tests.
local C={}
-- Stage 04A outer envelope only; physical floor coverage remains independent.
C.MIN=-768
C.MAX=768
C.STATIC_BUDGET=800
C.GAMEPLAY_RESERVE=70
C.FALL_Y=8
C.RECOVERY_INTERVAL=0.2
local function zone(x,z,width,depth,floor,phase)
    return table.freeze({x=x,z=z,width=width,depth=depth,floor=floor,phase=phase})
end
C.ZONES=table.freeze({
    LAB=zone(0,0,96,96,16,"P06"),
    SPAWN=zone(0,-176,320,192,12,"P10"),
    TRAIN=zone(-160,-112,96,96,16,"P06"),
    PVP=zone(-160,32,112,112,16,"P07"),
    ELASTIC=zone(160,-16,112,112,12,"P07"),
    GRAVITY=zone(160,160,112,112,16,"P07"),
    FRACTURE=zone(0,176,96,80,18,"future"),
    DEPOT=zone(-160,-208,64,64,12,"future"),
    HANGAR=zone(160,-208,64,64,12,"future"),
})
local function bridge(ax,ay,az,bx,by,bz,width,enabled)
    return table.freeze({ax=ax,ay=ay,az=az,bx=bx,by=by,bz=bz,width=width,enabled=enabled})
end
C.BRIDGES=table.freeze({
    SOUTH=bridge(0,12,-80,0,16,-48,24,true),
    WEST=bridge(-48,16,0,-104,16,0,14,false),
    EAST=bridge(48,16,0,104,12,0,14,false),
    NORTH=bridge(0,16,48,0,18,136,16,false),
    NE=bridge(160,12,40,160,16,104,12,false),
    TRAIN=bridge(-160,16,-64,-160,16,-24,12,false),
    -- P06 connection, because the original TRAIN bridge terminates in reserved PvP.
    TRAIN_ACCESS=bridge(-48,16,-32,-112,16,-112,12,true),
})
C.SPAWN=table.freeze({x=0,y=12.5,z=-245})
C.GATE=table.freeze({x=8,y=12.5,z=-240,returnY=12,returnZ=-248})
C.ARENA=table.freeze({x=-160,z=32,floor=16,half=20})
C.TERMINAL=table.freeze({x=0,y=18.5,z=40})
C.TARGET=table.freeze({x=0,y=29,z=28})
C.CORE=table.freeze({x=0,y=38,z=0})
C.CROWN_Y=58
-- Technical placements. Adjusted capsules and training display samples avoid gameplay lanes.
C.ART=table.freeze({
    {id="BR-MCH-001",x=-24,y=16,z=20,yaw=90},
    {id="BR-MCH-001",x=-24,y=16,z=-20,yaw=90},
    {id="BR-MCH-002",x=24,y=16,z=20,yaw=-90},
    {id="BR-MCH-002",x=24,y=16,z=-20,yaw=-90},
    {id="BR-MCH-003",x=0,y=16,z=28,yaw=0},
    {id="BR-MCH-004",x=-44,y=16,z=0,yaw=0},
    {id="BR-MCH-004",x=44,y=16,z=0,yaw=0},
    {id="BR-MCH-005",x=0,y=16,z=-44,yaw=0},
    {id="BR-INT-004",x=-16,y=12,z=-176,yaw=90},
    {id="BR-INT-004",x=16,y=12,z=-176,yaw=-90},
    {id="BR-INT-007",x=-200,y=16,z=-154,yaw=0},
    {id="BR-INT-008",x=-195,y=16,z=-154,yaw=0},
    {id="BR-INT-009",x=-190,y=16,z=-154,yaw=0},
})
C.SOURCE_X=table.freeze({-22,0,22})
C.SOURCE_Y=19
C.SOURCE_Z=0
C.STATION_COUNT=8
C.CUBE_LANE_X=9.5
-- Preserve the original 48-stud outbound budget, including flight beyond the edge.
C.CUBE_FORWARD=48
C.CUBE_BACK=5
C.CUBE_MIN_Y=8
C.CUBE_MAX_Y=81
function C.station(index)
    assert(index>=1 and index<=C.STATION_COUNT and index%1==0,"invalid station")
    local direction=index<=4 and 1 or -1
    local column=(index-1)%4
    return {x=(column-1.5)*22,y=C.ZONES.LAB.floor+3,z=direction*10,direction=direction,
        consoleZ=direction*4}
end
function C.finite(n)
    return type(n)=="number" and n==n and n>-math.huge and n<math.huge
end
function C.cubeInside(x,y,z,station)
    if not C.finite(x) or not C.finite(y) or not C.finite(z) then return false end
    local forward=(z-station.z)*station.direction
    return y>=C.CUBE_MIN_Y and y<=C.CUBE_MAX_Y and math.abs(x-station.x)<=C.CUBE_LANE_X
        and forward>=-C.CUBE_BACK and forward<=C.CUBE_FORWARD
end
-- P03 rules use a stable reference frame centered at (0,0,120).
-- Only this adapter maps reference coordinates to the technical training zone.
function C.impactWorld(x,y,z)
    local t=C.ZONES.TRAIN
    return x+t.x,y+t.floor,z+t.z-120
end
function C.impactLocal(x,y,z)
    local t=C.ZONES.TRAIN
    return x-t.x,y-t.floor,z-t.z+120
end
-- P04 numeric rules retain the original reference frame and all limits.
function C.arenaLocal(x,y,z,refX,refY,refZ)
    return x-C.ARENA.x+refX,y-C.ARENA.floor+refY,z-C.ARENA.z+refZ
end
function C.outsideWorld(x,y,z)
    return not C.finite(x) or not C.finite(y) or not C.finite(z)
        or y<C.FALL_Y or x<C.MIN or x>C.MAX or z<C.MIN or z>C.MAX
end
return table.freeze(C)
