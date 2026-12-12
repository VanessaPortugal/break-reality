-- Native Luau CLI test of the production arena policy (no Roblox engine).
local R = require("../src/server/ArenaRules")
local n = 0
local function check(condition, message)
    assert(condition, message)
    n += 1
end
check(R.ROUND_SECONDS==90 and R.MAX_ROUNDS==3 and R.WIN_POINTS==2,"GDD round rules")
check(R.onRing(200,13,0),"center")
check(R.onRing(180,7,-20),"lower inclusive edge")
check(R.onRing(220,55,20),"upper inclusive edge")
for _,p in ipairs({{179,13,0},{221,13,0},{200,6.9,0},{200,56,0},{200,13,21},{0,3,-30},{0,3,112},{0/0,13,0},{200,math.huge,0}}) do
    check(not R.onRing(p[1],p[2],p[3]),"outside or invalid ring")
end
check(R.nearRing(232,0,32),"near ring boundary")
check(not R.nearRing(233,0,32),"near ring outside")
for _,action in ipairs({"attack","cycle","leave"}) do check(R.action(action),"known action") end
for _,action in ipairs({"join","hit","target",""}) do check(not R.action(action),"unknown action") end
-- Invalid non-string inputs are tested separately to avoid heterogeneous array inference.
check(not R.action(1),"numeric action rejected")
check(not R.action({}),"table action rejected")
check(not R.action(nil),"missing action")
local function attack(phase,ready,protected,downA,downB,distance,inA,inB,expected)
    local ok,why=R.canAttack(10,phase,ready,protected,downA,downB,distance,inA,inB)
    check(ok==(expected=="ok") and (ok or why==expected), "attack: "..expected)
end
attack("round",10,10,false,false,15,true,true,"ok")
attack("round",0,0,false,false,0,true,true,"ok")
attack("intermission",0,0,false,false,1,true,true,"outside")
attack("starting",0,0,false,false,1,true,true,"outside")
attack("round",0,0,false,false,1,false,true,"outside")
attack("round",0,0,false,false,1,true,false,"outside")
attack("round",11,0,false,false,1,true,true,"cooldown")
attack("round",0,11,false,false,1,true,true,"protected")
attack("round",0,0,true,false,1,true,true,"protected")
attack("round",0,0,false,true,1,true,true,"protected")
attack("round",0,0,false,false,15.01,true,true,"range")
attack("round",0,0,false,false,0/0,true,true,"invalid")
attack("round",0,0,false,false,-1,true,true,"invalid")
attack("round",math.huge,0,false,false,1,true,true,"invalid")
attack("round",0,0/0,false,false,1,true,true,"invalid")
check(R.roundResult(true,true,false)==nil,"round continues")
check(R.roundResult(true,false,false)=="a","B exits")
check(R.roundResult(false,true,false)=="b","A exits")
check(R.roundResult(false,false,false)=="draw","simultaneous exit")
check(R.roundResult(true,true,true)=="draw","timeout")
check(R.roundResult(true,false,true)=="a","exit at timeout")
local a=assert(R.advance(1,0,0,"a"))
check(a.a==1 and a.b==0 and not a.done and a.nextRound==2,"first point")
local b=assert(R.advance(2,1,0,"a"))
check(b.done and b.winner=="a" and b.a==2,"early A win")
b=assert(R.advance(2,0,1,"b"))
check(b.done and b.winner=="b" and b.b==2,"early B win")
b=assert(R.advance(2,1,0,"b"))
check(not b.done and b.a==1 and b.b==1 and b.nextRound==3,"third round")
b=assert(R.advance(3,1,1,"draw"))
check(b.done and b.winner=="draw","match draw")
b=assert(R.advance(3,1,0,"draw"))
check(b.done and b.winner=="a","points after three rounds")
b=assert(R.advance(3,0,1,"draw"))
check(b.done and b.winner=="b","B points after three rounds")
b=assert(R.advance(1,0,0,"draw"))
check(not b.done and b.a==0 and b.b==0,"draw no score")
check(R.advance(1,0,0,"invalid")==nil,"unknown result")
check(#R.KIT==6,"six free recipes")
local seen={}
local k=1
for _=1,6 do
    check(not seen[R.KIT[k]],"unique recipe")
    seen[R.KIT[k]]=true
    k=R.nextKit(k)
end
check(k==1,"cycle wraps")
print("P04 ArenaRules assertions passed: "..n)
