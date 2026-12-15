-- Pure progression domain. All grants are finite, catalogued and idempotent.
local R = {}
R.VERSION = 1
R.PROPERTIES = table.freeze({"Elasticity","Antigravity","Propulsion"})
R.RECIPES = table.freeze({"Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"})
R.CHALLENGES = table.freeze({"first_discovery","first_activation","explore_beacon","first_recipe","combined_activation","a03_extract","a03_explorer","a03_gravity","a03_propulsion","a03_duel","a03_secret"})
local propertySet = {Elasticity=true,Antigravity=true,Propulsion=true}
local recipeParts = {
    ["Antigravity+Elasticity"]={"Antigravity","Elasticity"},
    ["Elasticity+Propulsion"]={"Elasticity","Propulsion"},
    ["Antigravity+Propulsion"]={"Antigravity","Propulsion"},
}
local rewards = {
    first_discovery={xp=20,credits=5},
    first_activation={xp=40,credits=10,unlock="Antigravity"},
    explore_beacon={xp=35,credits=10,unlock="Propulsion"},
    first_recipe={xp=50,credits=15},
    a03_extract={xp=15,credits=4},
    a03_explorer={xp=80,credits=25},
    a03_gravity={xp=65,credits=20},
    a03_propulsion={xp=65,credits=20},
    a03_duel={xp=60,credits=15},
    a03_secret={xp=90,credits=30},
    combined_activation={xp=60,credits=20},
}
function R.new()
    return {schemaVersion=R.VERSION, revision=0, xp=0, credits=0, discovered={}, recipes={}, completed={}, equipped=""}
end
function R.level(xp)
    return math.floor(xp/100)+1
end
function R.isProperty(id)
    return type(id)=="string" and propertySet[id]==true
end
local function grantProperty(s,id)
    if not R.isProperty(id) or s.discovered[id] then return false end
    s.discovered[id]=true
    s.xp=s.xp+15
    return true
end
-- Private reward ledger; only trusted domain events below can complete challenges.
local function complete(s,id)
    local reward=rewards[id]
    if not reward or s.completed[id] then return false end
    s.completed[id]=true
    s.xp=s.xp+reward.xp
    s.credits=s.credits+reward.credits
    if reward.unlock then grantProperty(s,reward.unlock) end
    return true
end
local function changed(s)
    s.revision=s.revision+1
    return true
end
function R.discover(s,id)
    if not grantProperty(s,id) then return false end
    complete(s,"first_discovery")
    return changed(s)
end
function R.equip(s,id)
    if not R.isProperty(id) or not s.discovered[id] then return false end
    if s.equipped==id then return true end
    s.equipped=id
    return changed(s)
end
function R.clear(s)
    if s.equipped=="" then return false end
    s.equipped=""
    return changed(s)
end
function R.explore(s)
    if not complete(s,"explore_beacon") then return false end
    complete(s,"first_discovery")
    return changed(s)
end
function R.recordRecipe(s,key)
    if type(key)~="string" then return false end
    local parts=recipeParts[key]
    if not parts or s.recipes[key] or not s.discovered[parts[1]] or not s.discovered[parts[2]] then return false end
    s.recipes[key]=true
    s.xp=s.xp+25
    complete(s,"first_recipe")
    return changed(s)
end
function R.activated(s,key)
    if type(key)~="string" then return false end
    if not s.discovered[key] and not (recipeParts[key] and s.recipes[key]) then return false end
    local first=complete(s,"first_activation")
    local combined=recipeParts[key] and complete(s,"combined_activation")
    if first or combined then return changed(s) end
    return false
end
local missionIds={a03_extract=true,a03_explorer=true,a03_gravity=true,a03_propulsion=true,a03_duel=true,a03_secret=true}
function R.mission(s,id)
    if type(id)~="string" or not missionIds[id] or not complete(s,id) then return false end
    return changed(s)
end
local function copyMap(source)
    local result={}
    for id,value in pairs(source) do result[id]=value end
    return result
end
-- Detached, JSON/DataStore-safe v1 record. Derived level is not persisted.
function R.export(s)
    return {schemaVersion=s.schemaVersion,revision=s.revision,xp=s.xp,credits=s.credits,
        discovered=copyMap(s.discovered),recipes=copyMap(s.recipes),completed=copyMap(s.completed),equipped=s.equipped}
end
function R.snapshot(s)
    local view=R.export(s)
    view.level=R.level(s.xp)
    view.nextLevelXP=view.level*100
    return view
end
return table.freeze(R)
