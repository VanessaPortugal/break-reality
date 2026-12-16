--!nonstrict
local L:any=require("../src/server/Alpha02Layout")
local C:any=require("../src/shared/WorldConfig")
local A:any=require("../src/server/AlphaAccess")
local n=0
local function check(ok:boolean,why:string) assert(ok,why);n=n+1 end
local count=0
for _,s in pairs(L.regions) do check(s.count>0 and #s.size==3 and #s.center==3,"real mesh descriptor");count+=s.count end
check(count==557,"prepared mesh count")
check(L.contains(C.SPAWN.x,C.SPAWN.z,0),"spawn on plaza")
check(L.contains(C.GATE.x,C.GATE.z,0) and L.contains(C.GATE.x,C.GATE.returnZ,0),"gate and return on plaza")
check(L.contains(0,-64,0),"plaza ramp")
check(L.contains(-80,-72,0),"training path")
check(L.contains(-160,-112,0),"training floor")
check(L.contains(100,30,0),"laboratory wing")
check(not L.contains(-160,32,0),"no general floor on duel ring")
check(not L.contains(400,-320,8),"future forest closed")
check(not L.contains(700,700,8),"expanded envelope remains closed without floors")
check(not C.outsideWorld(-768,16,768) and not C.outsideWorld(768,16,-768),"inclusive outer corners")
check(C.outsideWorld(-769,16,0) and C.outsideWorld(0,16,769),"remaining outer edges")
check(not C.outsideWorld(513,16,-513),"expanded envelope is not physical floor coverage")
check(not C.outsideWorld(C.SPAWN.x,15,C.SPAWN.z),"new arrival inside limits")
check(C.MIN==-768 and C.MAX==768 and C.FALL_Y==8,"Stage 04A outer limits")
check(C.outsideWorld(0,7,0) and C.outsideWorld(769,16,0) and C.outsideWorld(-769,16,0),"recovery")
check(not C.outsideWorld(301,16,0) and not L.contains(301,0,0),"bounds are not proof of walkable floor")
check(C.ARENA.half*2==40 and C.ARENA.floor==16 and C.ARENA.x==-160 and C.ARENA.z==32,"original ring")
for i=1,8 do local s=C.station(i);check(L.contains(s.x,s.z,0) and L.contains(s.x,s.consoleZ,0),"eight stations on original lab floor") end
check(not A.allowed(false,nil,1,2,3),"hosted access closed by default")
print("Alpha02 layout checks passed: "..n)
