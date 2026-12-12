--!nonstrict
-- Pure production plan/config tests; no Roblox engine. Keep test collections homogeneous.
local C: any=require("../src/shared/WorldConfig")
local K: any=require("../src/server/ArchitectureKit")
local P: any=require("../src/server/WorldPlan")
local Arena: any=require("../src/server/ArenaRules")
local Impact: any=require("../src/server/ImpactRules")
local n=0
local function check(value: boolean,message: string)
    assert(value,message)
    n=n+1
end
local function approx(a: number,b: number): boolean
    return math.abs(a-b)<1e-7
end
local function inZone(x: number,z: number,zone: any): boolean
    return math.abs(x-zone.x)<=zone.width/2 and math.abs(z-zone.z)<=zone.depth/2
end
check(C.MIN==-256 and C.MAX==256 and C.STATIC_BUDGET==800,"ART002 bounds/budget")
check(C.ZONES.LAB.width==96 and C.ZONES.LAB.depth==96 and C.ZONES.LAB.floor==16,"lab dimensions")
check(C.ZONES.SPAWN.width==64 and C.ZONES.SPAWN.depth==48 and C.ZONES.SPAWN.floor==12,"spawn dimensions")
check(C.ZONES.TRAIN.width==96 and C.ZONES.TRAIN.depth==96 and C.ZONES.TRAIN.floor==16,"training dimensions")
check(C.CORE.y==38 and C.CORE.y+10==48,"core pivot and center")
check(C.ARENA.x==C.ZONES.PVP.x and C.ARENA.z==C.ZONES.PVP.z and C.ARENA.floor==16 and C.ARENA.half*2==40,"arena exact footprint")
check(C.ARENA.half==Arena.HALF,"P04 competitive dimensions")
check(Arena.ROUND_SECONDS==90 and Arena.MAX_ROUNDS==3 and Arena.WIN_POINTS==2 and #Arena.KIT==6,"P04 unchanged limits")
check(inZone(C.GATE.x,C.GATE.z,C.ZONES.SPAWN) and inZone(C.GATE.x+4,C.GATE.returnZ,C.ZONES.SPAWN),"portal and return safe")
check(inZone(C.TERMINAL.x,C.TERMINAL.z,C.ZONES.LAB),"terminal in lab")
check(inZone(C.TARGET.x,C.TARGET.z,C.ZONES.LAB),"target in lab")
for _,z in pairs(C.ZONES) do
    check(z.x-z.width/2>=C.MIN and z.x+z.width/2<=C.MAX and z.z-z.depth/2>=C.MIN and z.z+z.depth/2<=C.MAX,"zone inside bounds")
end
check(C.STATION_COUNT==8 and C.CUBE_FORWARD==48,"eight stations and original outbound range")
for i=1,8 do
    local s=C.station(i)
    check(inZone(s.x,s.z,C.ZONES.LAB),"station on lab")
    check(C.cubeInside(s.x,s.y,s.z,s),"home accepted")
    check(C.cubeInside(s.x,s.y,s.z+s.direction*C.CUBE_FORWARD,s),"forward bound")
    check(not C.cubeInside(s.x,s.y,s.z+s.direction*(C.CUBE_FORWARD+1),s),"forward rejection")
    check(not C.cubeInside(s.x,s.y,s.z-s.direction*(C.CUBE_BACK+1),s),"backward rejection")
    check(not C.cubeInside(s.x+C.CUBE_LANE_X+1,s.y,s.z,s),"lane X rejection")
    check(not C.cubeInside(s.x,C.CUBE_MIN_Y-1,s.z,s),"cube fall rejection")
    check(not C.cubeInside(0/0,s.y,s.z,s),"cube NaN rejection")
    check(s.direction==(i<=4 and 1 or -1),"mirrored direction")
    check(math.abs(s.z+s.direction*C.CUBE_FORWARD)<=C.MAX and math.abs(s.z+s.direction*C.CUBE_FORWARD)>C.ZONES.LAB.depth/2,"outbound travel retains flight beyond deck before recovery")
end
check(not C.outsideWorld(0,16,0),"lab safe")
check(C.outsideWorld(0,C.FALL_Y-1,0),"fall recovery")
check(C.outsideWorld(257,16,0) and C.outsideWorld(0,16,-257),"out of bounds")
check(C.outsideWorld(0/0,16,0) and C.outsideWorld(0,math.huge,0),"nonfinite recovery")
local tr=C.ZONES.TRAIN
for i=1,4 do
    local x,y,z=C.impactWorld((i-2.5)*16,0.25,112)
    check(inZone(x,z,tr) and y==tr.floor+0.25,"impact pad on floor")
    check(Impact.inZone(C.impactLocal(x,y+3,z)),"pad accepted by original P03 bounds")
end
local rx,ry,rz=C.impactWorld(0,4,88)
check(inZone(rx,rz,tr) and ry==tr.floor+4 and not Impact.inZone(C.impactLocal(rx,ry,rz)),"protected impact recovery")
check(not Impact.inZone(C.impactLocal(C.SPAWN.x,C.SPAWN.y+4,C.SPAWN.z)),"spawn outside impact")
check(not Impact.inZone(C.impactLocal(0,20,0)),"lab outside impact")
local a=C.ARENA
local function onRing(x: number,y: number,z: number): boolean
    return Arena.onRing(C.arenaLocal(x,y,z,Arena.CENTER_X,Arena.TOP_Y,Arena.CENTER_Z))
end
check(onRing(a.x,a.floor+3,a.z),"arena center accepted")
check(onRing(a.x+20,a.floor+3,a.z+20),"arena boundary accepted")
check(not onRing(a.x+20.01,a.floor+3,a.z),"ring out at edge")
check(not onRing(a.x,a.floor-4,a.z),"ring out by fall")
check(not onRing(0,20,0),"lab outside ring")
check(not onRing(C.SPAWN.x,C.SPAWN.y+4,C.SPAWN.z),"spawn outside ring")
local plan=P.build(C,K)
local count=#plan.parts
local ids=0
for id,limit in pairs(K.LIMITS) do
    local parts=K.build(id)
    ids=ids+1
    check(#parts>0 and #parts<=limit,"catalog budget "..id)
    for _,p in ipairs(parts) do
        check(p.sx>0 and p.sy>0 and p.sz>0 and K.PALETTE[p.color]~=nil,"valid descriptor "..id)
    end
end
check(ids==26,"all P06 catalog IDs")
local coreCount=0
for _,model in ipairs(plan.models) do
    count=count+#model.parts
    check(#model.parts<=K.LIMITS[model.id],"placed model budget")
    if model.id=="BR-MCH-006" then
        coreCount=coreCount+1
        check(model.x==0 and model.y==38 and model.z==0,"placed core exact pivot")
    end
end
check(coreCount==1,"single core")
check(count==plan.count,"deterministic part count")
check(count+3+C.GAMEPLAY_RESERVE<=C.STATIC_BUDGET,"world plus lights and gameplay reserve")
local physical=0
local floors=0
local decks={}
for _,p in ipairs(plan.parts) do
    check(p.sx>0 and p.sy>0 and p.sz>0,"valid structural size")
    if p.kind=="floor" then
        physical=physical+1
        floors=floors+1
        decks[p.name]=p
    elseif p.kind=="guard" then
        physical=physical+1
    else
        check(p.kind=="detail" or p.kind=="decor","only explicit structural collision")
    end
end
check(floors==5 and physical>floors,"three islands and two continuous decks")
for _,id in ipairs({"LAB","SPAWN","TRAIN"}) do
    local p=decks[plan.floorNames[id]]
    local z=C.ZONES[id]
    check(p~=nil and p.x==z.x and p.z==z.z and p.y+p.sy/2==z.floor and p.sx==z.width and p.sz==z.depth,"floor geometry "..id)
end
check(decks.PVPFloor==nil and decks.ELASTICFloor==nil and decks.GRAVITYFloor==nil and decks.FRACTUREFloor==nil,"no accessible future platforms")
local function deckMatches(id: string): boolean
    local b=C.BRIDGES[id]
    local p=decks[id.."Deck"]
    local yaw,pitch=math.rad(p.ry),math.rad(p.rx)
    local tx,ty,tz=math.sin(yaw)*math.cos(pitch),-math.sin(pitch),math.cos(yaw)*math.cos(pitch)
    local nx,ny,nz=math.sin(yaw)*math.sin(pitch),math.cos(pitch),math.cos(yaw)*math.sin(pitch)
    local mx,my,mz=p.x+nx*p.sy/2,p.y+ny*p.sy/2,p.z+nz*p.sy/2
    local half=p.sz/2
    return approx(mx-tx*half,b.ax) and approx(my-ty*half,b.ay) and approx(mz-tz*half,b.az)
        and approx(mx+tx*half,b.bx) and approx(my+ty*half,b.by) and approx(mz+tz*half,b.bz)
        and p.sx==b.width and b.width-1.2>=8
end
check(deckMatches("SOUTH"),"south slope exact endpoints and clearance")
check(deckMatches("TRAIN_ACCESS"),"training deck exact endpoints and clearance")
for _,id in ipairs({"WEST","EAST","NORTH","NE","TRAIN"}) do
    check(not C.BRIDGES[id].enabled and decks[id.."Deck"]==nil,"reserved bridge closed "..id)
end
local essential={"LabFloorPanel","GalleryWindow","GalleryAmberBand","ReactorRingSignal","BenchScreen","SourceCrystal","ArrivalArrow","LabGuardCap"}
for _,name in ipairs(essential) do
    local found=0
    for _,part in ipairs(plan.parts) do
        if part.name==name then
            check(part.kind=="decor","essential cue persists in low graphics: "..name)
            found=found+1
        end
    end
    check(found>0,"essential cue exists: "..name)
end
check(physical==25,"original structural part count preserved")
check(P.build(C,K).count==count,"repeatable generation")
print("P06 world assertions passed: "..n.."; plan BaseParts="..count.."; physical structures="..physical)
