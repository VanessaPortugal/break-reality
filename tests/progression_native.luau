-- Actual production rules, without Roblox engine. Also executable through Lua mock adapter.
local R=require("../src/server/ProgressionRules")
local n=0
local function check(value,message)
    assert(value,message)
    n=n+1
end
local s=R.new()
local other=R.new()
check(s.schemaVersion==1 and s.revision==0,"versioned record")
check(s.xp==0 and s.credits==0 and s.equipped=="","fresh profile")
check(R.level(0)==1 and R.level(99)==1 and R.level(100)==2 and R.level(325)==4,"level boundaries")
for _,id in ipairs({"unknown","","Elasticity+Propulsion"}) do
    check(not R.discover(s,id),"invalid discovery")
    check(not R.equip(s,id),"invalid equip")
end
check(not R.discover(s,42),"numeric discovery rejected")
check(not R.equip(s,42),"numeric equip rejected")
check(not R.discover(s,{}),"table discovery rejected")
check(not R.equip(s,{}),"table equip rejected")
check(not R.discover(s,nil) and not R.equip(s,nil),"nil id")
check(not R.equip(s,"Elasticity"),"locked equipment")
check(not R.activated(s,"Elasticity"),"activation without discovery")
check(not R.recordRecipe(s,"Antigravity+Elasticity"),"missing ingredients")
check(not R.recordRecipe(s,{}) and not R.activated(s,{}),"nonstring events")
check(s.revision==0 and s.xp==0,"invalid actions do not mutate")
check(R.discover(s,"Elasticity"),"first discovery")
check(s.xp==35 and s.credits==5 and s.completed.first_discovery,"discovery reward")
local rev=s.revision
check(not R.discover(s,"Elasticity") and s.revision==rev,"duplicate discovery")
check(R.equip(s,"Elasticity") and s.equipped=="Elasticity","equip discovered")
rev=s.revision
check(R.equip(s,"Elasticity") and s.revision==rev,"equip idempotent")
check(R.clear(s) and not R.clear(s) and s.discovered.Elasticity,"reset retains discovery")
check(R.activated(s,"Elasticity"),"first activation")
check(s.discovered.Antigravity and s.xp==90 and s.credits==15,"challenge unlock")
check(not R.activated(s,"Elasticity") and not R.discover(s,"Antigravity"),"activation and unlock replay")
check(R.explore(s) and s.discovered.Propulsion,"exploration unlock")
check(s.xp==140 and s.credits==25 and not R.explore(s),"exploration reward once")
check(not R.recordRecipe(s,"Elasticity+Antigravity"),"noncanonical key rejected")
check(not R.activated(s,"Antigravity+Elasticity"),"unregistered recipe activation")
check(R.recordRecipe(s,"Antigravity+Elasticity"),"first recipe")
check(s.xp==215 and s.credits==40 and s.completed.first_recipe,"first recipe reward")
check(not R.recordRecipe(s,"Antigravity+Elasticity"),"recipe replay")
check(R.activated(s,"Antigravity+Elasticity"),"combination activation")
check(s.xp==275 and s.credits==60 and s.completed.combined_activation,"combined reward")
check(not R.activated(s,"Antigravity+Elasticity"),"combined replay")
check(R.recordRecipe(s,"Elasticity+Propulsion") and R.recordRecipe(s,"Antigravity+Propulsion"),"remaining recipes")
check(s.xp==325 and s.credits==60 and R.level(s.xp)==4,"finite maximum progression")
check(not next(other.discovered) and other.xp==0 and other.revision==0,"player isolation")
local snapshot=R.snapshot(s)
check(snapshot.level==4 and snapshot.nextLevelXP==400,"derived UI values")
local export=R.export(s)
check(export.schemaVersion==1 and export.level==nil and export.nextLevelXP==nil,"persistence shape")
export.discovered.Elasticity=false; export.recipes["Elasticity+Propulsion"]=false; export.completed.first_recipe=false
check(s.discovered.Elasticity and s.recipes["Elasticity+Propulsion"] and s.completed.first_recipe,"detached export")
snapshot.xp=0; snapshot.discovered.Elasticity=false
check(s.xp==325 and s.discovered.Elasticity,"detached snapshot")
rev=s.revision
for _=1,100 do
    for _,id in ipairs(R.PROPERTIES) do R.discover(s,id); R.activated(s,id) end
    for _,key in ipairs(R.RECIPES) do R.recordRecipe(s,key); R.activated(s,key) end
    R.explore(s)
end
check(s.xp==325 and s.credits==60 and s.revision==rev,"100 replay cycles")
local first=R.new()
check(R.explore(first) and first.xp==70 and first.credits==15 and first.completed.first_discovery,"exploration first path")
check(R.equip(first,"Propulsion") and R.activated(first,"Propulsion"),"challenge path without source extraction")
check(first.discovered.Antigravity and first.xp==125,"alternative unlock path")
for _,order in ipairs({{"Elasticity","Antigravity","Propulsion"},{"Elasticity","Propulsion","Antigravity"},{"Antigravity","Elasticity","Propulsion"},{"Antigravity","Propulsion","Elasticity"},{"Propulsion","Elasticity","Antigravity"},{"Propulsion","Antigravity","Elasticity"}}) do
    local p=R.new()
    for _,id in ipairs(order) do check(R.discover(p,id),"ordered discovery") end
    check(R.explore(p),"terminal after discovery")
    check(R.activated(p,order[1]),"activation after unlock")
    for _,key in ipairs(R.RECIPES) do check(R.recordRecipe(p,key),"ordered recipe") end
    check(R.activated(p,R.RECIPES[1]),"combined challenge")
    check(p.xp==325 and p.credits==60,"order independent rewards")
end
print("P05 progression assertions passed: "..n)
