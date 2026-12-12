--!nonstrict
local C:any=require("../src/shared/ControlConfig")
local n=0
local function check(ok:boolean,msg:string)
    assert(ok,msg); n=n+1
end
for _,key in pairs(C.KEYS) do check(key~="I" and key~="O","native zoom untouched") end
check(C.KEYS.inventory=="B","inventory shortcut")
check(C.RANGE.source==7 and C.RANGE.station==7,"laboratory ranges")
for _,kind in ipairs({"apply","activate","reset"}) do
    check(not C.visible(kind,1,2,true,1,false),"other owner")
    check(not C.visible(kind,1,1,true,1,true),"modal suppression")
end
check(C.visible("source",0,2,false,0,false),"public source")
check(C.visible("apply",1,1,true,0,false),"own apply")
check(not C.visible("apply",1,1,false,0,false),"no selection")
check(not C.visible("apply",1,1,true,2,false),"full")
check(not C.visible("activate",1,1,false,0,false),"no applied")
check(C.visible("activate",1,1,false,1,false),"activate")
local step=0
for _,event in ipairs({"apply","activate","reset"}) do check(C.advance(step,event,0)==0,"no skipping") end
step=C.advance(step,"extract",0); check(step==1,"extraction")
step=C.advance(step,"apply",1); check(step==2,"application")
step=C.advance(step,"activate",1); check(step==3,"activation")
check(C.advance(step,"apply",1)==3,"not a combination")
step=C.advance(step,"apply",2); check(step==4,"combine")
check(C.advance(step,"activate",1)==4,"must activate pair")
step=C.advance(step,"activate",2); check(step==5,"complete")
check(C.advance(5,"reset",0)==5,"completed")
check(C.advance(2,"activate",2)==5,"early valid combination")
local goal,id=C.goal(0,0,"",false,""); check(goal=="source" and id=="Elasticity","start")
check(C.goal(1,0,"Elasticity",true,"")=="apply","owned target")
check(C.goal(1,1,"Elasticity",false,"Elasticity")=="reset","repair early apply")
check(C.goal(2,1,"Elasticity",false,"Elasticity")=="activate","activation goal")
goal,id=C.goal(3,1,"Elasticity",false,"Elasticity"); check(goal=="source" and id=="Antigravity","distinct property")
goal,id=C.goal(3,1,"Propulsion",false,"Propulsion"); check(goal=="source" and id=="Elasticity","distinct other")
check(C.goal(3,1,"Antigravity",true,"Elasticity")=="apply","combine goal")
check(C.goal(4,2,"Antigravity",false,"Antigravity+Elasticity")=="activate","pair activation")
check(C.goal(4,0,"",false,"")=="source","reset recovery")
check(C.goal(5,0,"",false,"")=="done","done")
print("P09A gameplay checks passed: "..n)
