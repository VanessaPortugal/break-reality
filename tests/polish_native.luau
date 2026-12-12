--!nonstrict
local C:any=require("../src/shared/ControlConfig")
local S:any=require("../src/server/SecurityRules")
local n=0
local function check(ok:boolean,msg:string)
    assert(ok,msg); n=n+1
end
check(C.KEYS.inventory=="B" and C.KEYS.menu=="M" and C.KEYS.quality=="K","native I/O untouched")
for _,key in pairs(C.KEYS) do check(key~="I" and key~="O","no reserved zoom override") end
check(C.promptVisible("source",0,123,false,0,false),"public source")
check(not C.promptVisible("source",0,123,true,0,true),"modal suppression")
for _,kind in ipairs({"apply","activate","reset"}) do
    check(not C.promptVisible(kind,123,456,true,1,false),"other station hidden")
end
check(not C.promptVisible("apply",123,123,false,0,false),"no selection")
check(C.promptVisible("apply",123,123,true,0,false),"owner apply")
check(not C.promptVisible("apply",123,123,true,2,false),"full")
check(not C.promptVisible("activate",123,123,true,0,false),"not applied")
check(C.promptVisible("activate",123,123,false,1,false),"activate")
check(C.tutorial(0,"activate")==0 and C.tutorial(0,"apply")==0,"cannot skip")
check(C.tutorial(0,"extract")==1 and C.tutorial(1,"apply")==2 and C.tutorial(2,"activate")==3,"confirmed sequence")
check(C.tutorial(3,"extract")==3,"completed tutorial stable")
check(S.distance(7,7) and not S.distance(7.01,7) and not S.distance(0/0,7),"distance validation")
check(not S.vector(math.huge,0,0) and not S.vector(0,0/0,0),"nonfinite physics")
local credit=12
for _=1,100 do
    local ok,nextCredit=S.travel(4,0,.25,16,credit)
    check(ok,"normal movement"); credit=nextCredit
end
check(not S.travel(90,0,.25,16,12),"teleport")
credit=12
local detected=false
for _=1,20 do
    local ok,nextCredit=S.travel(9,0,.25,16,credit)
    if not ok then detected=true; break end
    credit=nextCredit
end
check(detected,"sustained speed exhausts credit")
check(S.travel(80,0,2,16,0),"long scheduling gap tolerated")
check(S.motion(100,100,.1,16,true),"trusted impulse exemption")
check(S.vertical(12,.25) and S.vertical(-300,.25),"jump and free fall tolerated")
check(not S.vertical(100,.25) and not S.vertical(0/0,.25),"upward teleport rejected")
print("P09 control/security checks passed: "..n)
