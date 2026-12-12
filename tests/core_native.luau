--!nonstrict
local D:any=require("../src/server/DuelProtocol")
local S:any=require("../src/server/SecurityRules")
local R:any=require("../src/shared/RegionConfig")
local A:any=require("../src/server/StationAllocation")
local n=0
local function check(ok:boolean,msg:string)
    assert(ok,msg); n=n+1
end
for _,action in ipairs({"attack","cycle","leave"}) do
    check(D.intent(action,1,1,0),"current ticket")
    check(not D.intent(action,1,2,0),"stale ticket")
    check(not D.intent(action,1,1,1),"extra target")
end
check(not D.intent("grant",1,1,0),"unknown intent")
check(not D.intent("attack",0,0,0),"no session")
check(not D.intent("attack","1",1,0),"wrong type")
check(not D.intent("attack",0/0,1,0),"nonfinite ticket")
check(D.ready(false,true,1,8)=="wait","wait both")
check(D.ready(true,true,7,8)=="start","ready both")
check(D.ready(true,true,8,8)=="cancel","late readiness")
check(D.ready(false,false,9,8)=="cancel","timeout")
check(D.outcome(true,false,false)=="a" and D.outcome(false,true,false)=="b","one ring out")
check(D.outcome(false,false,false)=="draw" and D.outcome(true,true,true)=="draw","draws")
check(D.outcome(true,true,false)==nil,"continue")
local credit=12
for _=1,100 do
    local ok,left=S.travel(4,0,.25,16,credit)
    check(ok,"walking"); credit=left
end
check(not S.travel(100,0,.25,16,12),"teleport")
check(S.travel(100,0,2,16,0),"scheduler gap")
check(not S.travel(0/0,0,.25,16,12),"nonfinite displacement")
credit=12
local stopped=false
for _=1,12 do
    local ok,left=S.travel(9,0,.25,16,credit)
    if not ok then stopped=true; break end
    credit=left
end
check(stopped,"sustained speed")
check(S.vertical(12,.25) and S.vertical(-300,.25),"jump/fall")
check(not S.vertical(100,.25),"upward anomaly")
check(S.motion(100,100,.25,16,true),"trusted physical motion")
check(not S.distance(math.huge,7) and not S.distance(0/0,7),"bad range")
check(S.distance(7,7) and not S.distance(7.01,7),"exact range")
local region={x=0,z=0,width=96,depth=96,floor=16}
local regions=R.regions({ZONES={LAB=region}})
check(regions.LAB~=region and regions.LAB.width==96,"detached region")
check(R.distance(0,0,region)==0 and R.distance(48,48,region)==0,"inside")
check(R.distance(58,0,region)==10,"distance to edge")
check(R.distance(0/0,0,region)==math.huge,"invalid position")
local p:any={id="test-visual",template="local_model",region="LAB",x=0,y=16,z=0,yaw=0,maxParts=32}
check(R.valid(p,regions),"approved descriptor")
p.template="../unsafe"; check(not R.valid(p,regions),"path rejected"); p.template="local_model"
p.x=49; check(not R.valid(p,regions),"outside region"); p.x=0
p.region="missing"; check(not R.valid(p,regions),"unknown region"); p.region="LAB"
p.maxParts=401; check(not R.valid(p,regions),"budget"); p.maxParts=32
p.y=math.huge; check(not R.valid(p,regions),"nonfinite"); p.y=16
check(not R.shouldUnload(240,100) and not R.shouldUnload(241,29),"hysteresis")
check(R.shouldUnload(241,30),"idle unload")
check(R.TARGET_HALF*2==1536 and #R.PACKAGES==0,"no unauthorized art")
local a=A.new(8)
local other=A.new(8)
for i=1,8 do check(a.claim(i)==i,"eight independent stations") end
check(a.claim(3)==3,"idempotent claim")
check(a.claim(9)==nil and a.claim(10)==nil and a.claim(9)==nil,"queue")
check(other.claim(9)==1,"server isolated")
local function valid(player:number) return player~=10 end
check(a.release(2,valid)==9 and a.claim(9)==2,"FIFO first waiting")
check(a.release(7,valid)==nil,"disconnected waiting removed")
check(a.claim(11)==7,"freed slot")
check(a.release(999,valid)==nil,"unknown departure")
print("Core policy checks passed: "..n)
