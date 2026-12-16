-- Stage03 server-only extension schema 3. V1 profile and P08 envelope remain unchanged.
-- All awards derive from the pinned A catalog and bounded facts; no grant remote.
local Catalog=require(script.Parent:WaitForChild("MissionCatalogR03"))
local Events=require(script.Parent:WaitForChild("MissionEventsR03"))
local D={}
local rarity={Common={rc=1,exchange=1},Rare={rc=3,exchange=2},Epic={rc=8,exchange=5}}
local prices={neon_pulse=45,amethyst_core=80,holographic_display=90,cherry_blossom=120,golden_resonance=150,void_emperor=250}
local recipes={["Antigravity+Elasticity"]=true,["Antigravity+Propulsion"]=true,["Elasticity+Propulsion"]=true}
local properties={Antigravity=true,Elasticity=true,Propulsion=true}
local historical={a03_extract=true,a03_explorer=true,a03_gravity=true,a03_propulsion=true,a03_duel=true,a03_secret=true}
local count,token=Events.count,Events.token
local function copy(t) local n={};for k,v in pairs(t) do n[k]=type(v)=="table" and copy(v) or v end;return n end
local function integer(v) return type(v)=="number" and v>=0 and v<9007199254740991 and v%1==0 end
local function keys(t,allowed) if type(t)~="table" then return false end;for k in pairs(t) do if not allowed[k] then return false end end;return true end
local function sameSet(a,b) for k,v in pairs(a) do if b[k]~=v then return false end end;for k,v in pairs(b) do if a[k]~=v then return false end end;return true end
local function zero() return {Common=0,Rare=0,Epic=0} end
local fields={version=true,sessionOnly=true,legacy=true,claims=true,experiments=true,points=true,drops=true,collection=true,exchanged=true,exchangedTokens=true,purchases=true,equippedCosmetics=true,world=true,revision=true}
local function rarityCount(s) local n=0;for _,v in pairs(s.collection) do if v>0 then n=n+1 end end;return n end
local function countRecipes(s) local n=0;for k in pairs(recipes) do if s.legacy.recipes[k] then n=n+1 end end;return n end
local function progress(s,id)
    local q=Catalog.byId[id]
    if q.legacy then return s.legacy.completed[id] and 1 or 0 end
    if id=="story_research" then return count(s.experiments) end
    if id=="science_recipes" then return countRecipes(s) end
    if id=="crystal_hunter" or id=="brq_065" then return count(s.points) end
    if id=="crystal_spectrum" then return rarityCount(s) end
    if id=="crystal_rare" then return s.collection.Rare>0 and 1 or 0 end
    if id=="crystal_epic" then return s.collection.Epic>0 and 1 or 0 end
    return Events.progress(s.world,id)
end
local function derived(s)
    local result={}
    for _,q in ipairs(Catalog.order) do if not q.legacy and progress(s,q.id)>=q.target then result[q.id]=true end end
    return result
end
local function awardAlreadyPaid(s,q)
    return q.historical~=nil and s.legacy.completed[q.historical]==true
end
local function reconcile(s) s.claims=derived(s) end
local function bump(s) s.revision=s.revision+1 end
function D.new(legacy,validate)
    assert(validate(legacy),"Invalid legacy profile")
    local st={version=3,sessionOnly=true,legacy=copy(legacy),claims={},experiments={},points={},drops={},collection=zero(),exchanged=zero(),exchangedTokens={},purchases={},equippedCosmetics={},world=Events.newFacts(),revision=0}
    reconcile(st);return st
end
function D.totals(s)
    local xp,earned,spent=s.legacy.xp,s.legacy.credits,0
    for id in pairs(s.claims) do local q=Catalog.byId[id];if not awardAlreadyPaid(s,q) then xp=xp+q.xp;earned=earned+q.rc end end
    for _,drop in pairs(s.drops) do earned=earned+rarity[drop.rarity].rc end
    for r,n in pairs(s.exchanged) do earned=earned+rarity[r].exchange*n end
    for id in pairs(s.purchases) do spent=spent+prices[id] end
    return xp,earned,spent,earned-spent
end
function D.validate(s,validateLegacy)
    if not keys(s,fields) or s.version~=3 or type(s.sessionOnly)~="boolean" or not validateLegacy(s.legacy) or not integer(s.revision) then return false end
    for _,k in ipairs({"claims","experiments","points","drops","collection","exchanged","exchangedTokens","purchases","equippedCosmetics","world"}) do if type(s[k])~="table" then return false end end
    if count(s.drops)>20 or count(s.points)>count(s.drops) or not keys(s.collection,rarity) or not keys(s.exchanged,rarity) or not Events.validFacts(s.world) then return false end
    local collected,exchanged,visited=zero(),zero(),{}
    for id,drop in pairs(s.drops) do
        if not token(id) or not keys(drop,{point=true,rarity=true,species=true}) or not token(drop.point) or not rarity[drop.rarity] or (drop.species~=nil and not token(drop.species)) then return false end
        collected[drop.rarity]=collected[drop.rarity]+1;visited[drop.point]=true
    end
    for id,v in pairs(s.exchangedTokens) do if v~=true or not s.drops[id] then return false end;local r=s.drops[id].rarity;exchanged[r]=exchanged[r]+1 end
    for r,n in pairs(collected) do
        if not integer(s.collection[r]) or not integer(s.exchanged[r]) or s.exchanged[r]~=exchanged[r] or s.collection[r]+exchanged[r]~=n or (n>0 and s.collection[r]<1) then return false end
    end
    if not sameSet(visited,s.points) then return false end
    for id,v in pairs(s.experiments) do if (not recipes[id] and not properties[id]) or v~=true or (not s.legacy.recipes[id] and not s.legacy.discovered[id]) then return false end end
    for _,receipt in pairs(s.world.attempts) do if not s.legacy.discovered[receipt.recipe] and not s.legacy.recipes[receipt.recipe] then return false end end
    for species,id in pairs(s.world.display) do if not s.drops[id] or s.drops[id].species~=species then return false end end
    for id,v in pairs(s.purchases) do if not prices[id] or v~=true then return false end end
    for id,v in pairs(s.equippedCosmetics) do if not s.purchases[id] or v~=true then return false end end
    if s.sessionOnly and (next(s.purchases) or next(s.exchangedTokens) or next(s.equippedCosmetics)) then return false end
    local minRevision=count(s.experiments)+count(s.drops)+count(s.exchangedTokens)+count(s.purchases)+count(s.equippedCosmetics)+count(s.world.visits)+count(s.world.signal)+count(s.world.poi)+count(s.world.shop)+count(s.world.landmark)+count(s.world.training)+count(s.world.attempts)+(next(s.world.display) and 1 or 0)
    if s.revision<minRevision or not sameSet(s.claims,derived(s)) then return false end
    local xp,earned,spent,balance=D.totals(s);return integer(xp) and integer(earned) and integer(spent) and integer(balance)
end
function D.syncLegacy(s,legacy,monotone)
    if not monotone(s.legacy,legacy) then return false end
    -- Historical keys stay accepted in the old profile, but cannot appear as new grants
    -- after an extension session began (the old Mission03 adapter is not active).
    for id in pairs(historical) do if legacy.completed[id] and not s.legacy.completed[id] then return false end end
    if legacy.revision~=s.legacy.revision then
        s.legacy=copy(legacy);reconcile(s);bump(s)
    else
        -- Equal v1 revisions must represent the identical valid profile.
        if not sameSet(legacy.discovered,s.legacy.discovered) or not sameSet(legacy.recipes,s.legacy.recipes) or not sameSet(legacy.completed,s.legacy.completed) or legacy.equipped~=s.legacy.equipped then return false end
    end
    return true
end
function D.experiment(s,key)
    if type(key)~="string" or (not recipes[key] and not properties[key]) or (not s.legacy.discovered[key] and not s.legacy.recipes[key]) or s.experiments[key] then return false end
    s.experiments[key]=true;reconcile(s);bump(s);return true
end
function D.rarity(roll)
    if type(roll)~="number" or roll~=roll or roll<0 or roll>=1 then return nil end
    return roll<.70 and "Common" or (roll<.95 and "Rare" or "Epic")
end
-- Called ONLY by trusted collectible gate after verified server geometry checks.
function D.collect(s,point,id,r,species)
    if not token(point) or not token(id) or not rarity[r] or s.drops[id] or count(s.drops)>=20 or (species~=nil and not token(species)) then return false end
    s.drops[id]={point=point,rarity=r,species=species};s.points[point]=true;s.collection[r]=s.collection[r]+1;reconcile(s);bump(s);return true
end
function D.worldChanged(s)
    assert(Events.validFacts(s.world),"Invalid world facts")
    reconcile(s);bump(s)
end
function D.ownsSpecimen(s,species,id)
    local d=s.drops[id];return d~=nil and d.species==species and not s.exchangedTokens[id]
end
function D.speciesCount(s)
    local found={};for id,d in pairs(s.drops) do if d.species and not s.exchangedTokens[id] then found[d.species]=true end end;return count(found)
end
-- Only the OFFLINE fixture store can ever turn this flag off here. No runtime call.
function D.fixture(s,validateLegacy)
    assert(D.validate(s,validateLegacy),"Invalid extension")
    local n=copy(s);n.sessionOnly=false;return n
end
function D.price(id) return prices[id] end
function D.buy(s,id,enabled)
    if s.sessionOnly or type(id)~="string" or not prices[id] or type(enabled)~="table" or enabled[id]~=true or s.purchases[id] then return false end
    local _,_,_,balance=D.totals(s);if balance<prices[id] then return false end
    s.purchases[id]=true;bump(s);return true
end
function D.exchange(s,r,enabled)
    if s.sessionOnly or enabled~=true or not rarity[r] or s.collection[r]<2 then return false end
    local ids={};for id,d in pairs(s.drops) do if d.rarity==r and not s.exchangedTokens[id] then table.insert(ids,id) end end
    table.sort(ids);local id=ids[1];if not id then return false end
    s.exchangedTokens[id]=true;s.collection[r]=s.collection[r]-1;s.exchanged[r]=s.exchanged[r]+1;reconcile(s);bump(s);return true
end
function D.equip(s,id,enabled)
    if s.sessionOnly or type(enabled)~="table" or enabled[id]~=true or not s.purchases[id] or s.equippedCosmetics[id] then return false end
    s.equippedCosmetics[id]=true;bump(s);return true
end
-- Strict migration of the former session v2 shape in fixture only.
function D.migrateV2(old,validateLegacy)
    local oldFields={version=true,legacy=true,claims=true,experiments=true,points=true,drops=true,collection=true,exchanged=true,purchases=true,equippedCosmetics=true,revision=true}
    if not keys(old,oldFields) or old.version~=2 or not validateLegacy(old.legacy) or not integer(old.revision) then return nil end
    for _,k in ipairs({"claims","experiments","points","drops","collection","exchanged","purchases","equippedCosmetics"}) do if type(old[k])~="table" then return nil end end
    if count(old.drops)>20 or not keys(old.exchanged,rarity) or not keys(old.collection,rarity) then return nil end
    local selected={};local byR={Common={},Rare={},Epic={}}
    for id,d in pairs(old.drops) do if not token(id) or not keys(d,{point=true,rarity=true}) or not rarity[d.rarity] or not token(d.point) then return nil end;table.insert(byR[d.rarity],id) end
    for r,ids in pairs(byR) do
        local n=old.exchanged[r];if not integer(n) or n>#ids or (#ids>0 and n==#ids) then return nil end
        table.sort(ids);for j=1,n do selected[ids[j]]=true end
    end
    local n={version=3,sessionOnly=false,legacy=old.legacy,claims=old.claims,experiments=old.experiments,points=old.points,drops=old.drops,collection=old.collection,exchanged=old.exchanged,exchangedTokens=selected,purchases=old.purchases,equippedCosmetics=old.equippedCosmetics,world=Events.newFacts(),revision=old.revision}
    if not D.validate(n,validateLegacy) then return nil end
    return copy(n)
end
local function prerequisite(s,id)
    local n=count(s.legacy.discovered)
    if id=="first_activation" or id=="story_research" then return n>0 end
    if id=="first_recipe" or id=="science_recipes" then return n>=2 end
    if id=="combined_activation" then return countRecipes(s)>0 end
    if id=="science_elastic" then return s.legacy.discovered.Elasticity==true end
    if id=="science_antigravity" or id=="brq_048" then return s.legacy.discovered.Antigravity==true end
    if id=="science_propulsion" or id=="brq_049" then return s.legacy.discovered.Propulsion==true end
    if id=="brq_066" then return D.speciesCount(s)>=3 end
    if Events.attemptGoal[id] then return n>0 end
    return true
end
function D.journal(s,gates,owner)
    local rows={};gates=gates or {}
    for _,q in ipairs(Catalog.order) do
        local done=q.legacy and s.legacy.completed[q.id] or s.claims[q.id]
        local value=progress(s,q.id)
        if not done and gates.partial then value=math.max(value,gates.partial(owner,q.id) or 0) end
        local open=q.wave=="A1" or (q.wave=="A2" and gates.collection==true) or (q.wave=="A3" and gates.world and gates.world(q.id))
        local ready=prerequisite(s,q.id)
        local reason=not open and "World validation pending" or (not ready and "Prerequisite not met" or nil)
        rows[q.id]={state=done and "COMPLETED" or (open and ready and "AVAILABLE" or "LOCKED"),progress=math.min(q.target,value),target=q.target,objective=q.objective,reason=not done and reason or nil,historicalPaid=done and awardAlreadyPaid(s,q) or false}
    end
    return rows
end
function D.view(s,gates,owner)
    local xp,earned,spent,balance=D.totals(s)
    local v=copy(s.legacy);v.xp=xp;v.credits=balance;v.level=math.floor(xp/100)+1;v.nextLevelXP=v.level*100;v.revision=v.revision+s.revision
    local missionRC,dropRC,exchangeRC=0,0,0
    local preview={};for id,price in pairs(prices) do preview[id]={price=price,owned=s.purchases[id]==true,equipped=s.equippedCosmetics[id]==true} end
    for id in pairs(s.claims) do v.completed[id]=true;local q=Catalog.byId[id];if not awardAlreadyPaid(s,q) then missionRC=missionRC+q.rc end end
    for _,d in pairs(s.drops) do dropRC=dropRC+rarity[d.rarity].rc end
    for r,n in pairs(s.exchanged) do exchangeRC=exchangeRC+n*rarity[r].exchange end
    return v,{version=3,lifetimeEarnedRC=earned,lifetimeSpentRC=spent,balance=balance,collection=copy(s.collection),claims=copy(s.claims),experiments=count(s.experiments),points=count(s.points),drops=count(s.drops),purchases=copy(s.purchases),equipped=copy(s.equippedCosmetics),sessionOnly=s.sessionOnly,shopEnabled=false,shopPreview=preview,collectionEnabled=gates and gates.collection==true or false,journal=D.journal(s,gates,owner),history={legacyRC=s.legacy.credits,missionRC=missionRC,collectionRC=dropRC,exchangeRC=exchangeRC,spentRC=spent}}
end
D.catalog=Catalog
return D
