-- LuaTeX 5.3 compatibility harness; no Roblox engine and no simulated claim of Luau compilation.
if not table.freeze then table.freeze=function(t) return t end end
local loaded={}
local function module(name)
    if loaded[name] then return loaded[name] end
    local env=setmetatable({script={Parent={WaitForChild=function(_,key) return key end}},require=module},{__index=_G})
    local f,why=loadfile("src/server/"..name..".luau","t",env);assert(f,why)
    local m=f();loaded[name]=m;return m
end
local R,P,D,C,M,G,E,Store=module("ProgressionRules"),module("PersistenceRules"),module("ResearchDomainR03"),module("MissionCatalogR03"),module("MissionEventsR03"),module("CrystalGateR03"),module("ResearchPersistenceR03"),module("MemoryProfileStore")
local count=M.count
local passed=0
local function test(name,fn)
    local ok,why=pcall(fn)
    if not ok then error("FAIL "..name..": "..tostring(why),0) end
    passed=passed+1;print("PASS "..name)
end
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function valid(s) assert(D.validate(s,P.validProfile),"Invalid extension state") end
local function fresh() return D.new(R.new(),P.validProfile) end
local function legacyAll(historical)
    local r=R.new();assert(R.discover(r,"Elasticity"));assert(R.activated(r,"Elasticity"));assert(R.explore(r))
    for _,recipe in ipairs(R.RECIPES) do assert(R.recordRecipe(r,recipe)) end
    assert(R.activated(r,R.RECIPES[1]))
    if historical then for id in pairs(C.historical) do assert(R.mission(r,id)) end end
    assert(P.validProfile(r));return r
end
local function full(historical)
    local s=D.new(legacyAll(historical),P.validProfile)
    for _,k in ipairs(R.PROPERTIES) do assert(D.experiment(s,k)) end
    valid(s);return s
end
local function config()
    local c={anchors={plaza={plaza1=true},lab={lab1=true},signal={sig1=true,sig2=true},poi={poi1=true,poi2=true,poi3=true},shop={shop1=true,shop2=true},landmark={monument1=true},training={pad1=true,pad2=true,pad3=true}},plans={},species={amber=true,azure=true,rose=true}}
    for id,n in pairs(M.attemptGoal) do
        local sensors={};for j=1,n do sensors[j]=id.."_"..j end
        local recipe=({science_elastic="Elasticity",science_antigravity="Antigravity",science_propulsion="Propulsion",brq_048="Antigravity",brq_049="Propulsion",brq_052="Antigravity+Elasticity"})[id] or "Elasticity"
        c.plans[id]={sensors=sensors,seconds=20,maxActivations=3,recipes={[recipe]=true},maxSpeed=3,maxAttempts=2,round="round1"}
    end
    return c
end
local function start(c,s,id,q,owner,seq)
    owner=owner or "p1";seq=seq or 1
    local plan=q.plans[id]
    local e={owner=owner,station="station_"..owner,cube="cube_"..owner,attempt=owner..":"..seq,sequence=seq,quest=id,recipe=next(plan.recipes),now=100,round=plan.round,effectUntil=115,trusted=true,guard=true,inside=true,serverOwned=true,activated=true}
    return c.begin(s.world,e),e
end
local function hit(c,s,e,idx,sensor,change)
    local x={owner=e.owner,station=e.station,cube=e.cube,attempt=e.attempt,recipe=e.recipe,event="evt_"..e.sequence.."_"..idx,kind="sensor",sensor=sensor,now=e.now+idx,trusted=true,guard=true,inside=true,serverOwned=true,effectActive=true,moving=true,speed=2,routeComplete=true}
    for k,v in pairs(change or {}) do x[k]=v end
    return c.hit(s.world,x)
end
local function complete(c,s,q,id,owner,seq)
    local ok,e=start(c,s,id,q,owner,seq);assert(ok,id)
    for j,sensor in ipairs(q.plans[id].sensors) do
        local good,why=hit(c,s,e,j,sensor);assert(good,why)
        eq(why,j==#q.plans[id].sensors and "complete" or "progress")
    end
    D.worldChanged(s);valid(s);return e
end
local function observe(c,s,kind,id,extra)
    local e={kind=kind,id=id,owner="p1",trusted=true,guard=true,inside=true,lineOfSight=true,environmentalImpact=true}
    for k,v in pairs(extra or {}) do e[k]=v end
    local ok=c.observe(s.world,e);if ok then D.worldChanged(s);valid(s) end;return ok
end
test("catalog unique, exact A totals and waves",function()
    local xp,rc=0,0;local waves={A1={0,0},A2={0,0},A3={0,0}}
    for _,q in ipairs(C.order) do xp=xp+q.xp;rc=rc+q.rc;waves[q.wave][1]=waves[q.wave][1]+1;waves[q.wave][2]=waves[q.wave][2]+q.rc end
    eq(#C.order,30);eq(count(C.byId),30);eq(xp,1080);eq(rc,289);eq(waves.A1[1],7);eq(waves.A1[2],82);eq(waves.A2[1],5);eq(waves.A2[2],47);eq(waves.A3[1],18);eq(waves.A3[2],160)
end)
test("A1 actual progression + recipe/activation proof; every reward once",function()
    local s=fresh();local r=R.new();eq(D.journal(s).first_activation.state,"LOCKED");assert(R.discover(r,"Elasticity"));assert(D.syncLegacy(s,r,P.monotone));eq(D.journal(s).first_activation.state,"AVAILABLE")
    assert(R.activated(r,"Elasticity"));assert(D.syncLegacy(s,r,P.monotone));assert(D.experiment(s,"Elasticity"));assert(not D.experiment(s,"Elasticity"))
    assert(R.explore(r));assert(D.syncLegacy(s,r,P.monotone));assert(D.experiment(s,"Propulsion"));assert(not s.claims.story_research)
    assert(D.experiment(s,"Antigravity"));assert(s.claims.story_research)
    for _,key in ipairs(R.RECIPES) do assert(R.recordRecipe(r,key));assert(D.syncLegacy(s,r,P.monotone)) end
    assert(R.activated(r,R.RECIPES[1]));assert(D.syncLegacy(s,r,P.monotone));assert(D.syncLegacy(s,r,P.monotone));valid(s)
    local xp,earned,spent,balance=D.totals(s);eq(earned,82);eq(balance,82);eq(spent,0);eq(xp,r.xp+85)
    for _,q in ipairs(C.order) do if q.wave=="A1" then eq(D.journal(s)[q.id].state,"COMPLETED") end end
end)
test("rollback, invalid canonical keys and forged claims fail closed",function()
    local s=full();assert(not D.experiment(s,"fake"));assert(not D.syncLegacy(s,R.new(),P.monotone));local n=P.copy(s);n.claims.crystal_epic=true;assert(not D.validate(n,P.validProfile));n=P.copy(s);n.drops.foo={point="p",rarity="xyz"};assert(not D.validate(n,P.validProfile))
end)
test("A2 and A3 locked by default; snapshot isolated and shop disabled",function()
    local s=full();local v,e=D.view(s);for _,q in ipairs(C.order) do if q.wave~="A1" then eq(e.journal[q.id].state,"LOCKED") end end
    assert(e.sessionOnly and not e.shopEnabled and not e.collectionEnabled);v.credits=999999;e.journal.story_research.state="LOCKED";e.claims.fake=true;valid(s);eq(select(4,D.totals(s)),82)
end)
test("rarity boundaries and four-point A2 grants",function()
    local s=fresh();eq(D.rarity(0),"Common");eq(D.rarity(.699999),"Common");eq(D.rarity(.70),"Rare");eq(D.rarity(.949999),"Rare");eq(D.rarity(.95),"Epic");assert(not D.rarity(1) and not D.rarity(0/0) and not D.rarity(-1))
    assert(D.collect(s,"p1","t1","Common"));assert(D.collect(s,"p2","t2","Rare"));assert(D.collect(s,"p3","t3","Epic"));assert(D.collect(s,"p4","t4","Common"))
    for _,q in ipairs(C.order) do if q.wave=="A2" then assert(s.claims[q.id]) end end
    eq(select(2,D.totals(s)),60);eq(select(1,D.totals(s)),170);valid(s)
end)
test("collection repeat point, replay token and 20 cap",function()
    local s=fresh();for j=1,20 do assert(D.collect(s,"p1","t"..j,"Common")) end
    assert(not D.collect(s,"p2","t1","Epic"));assert(not D.collect(s,"p2","t21","Epic"));eq(count(s.points),1);assert(not s.claims.crystal_hunter);valid(s)
end)
test("per-user per-point gate, cooldown/reentry and independent collection",function()
    local g=G.new({p1=true,p2=true,p3=true,p4=true});local a,b=fresh(),fresh()
    local function grant(s) return function(p,t,r,species) local rarity=D.rarity(r);return D.collect(s,p,t,rarity,species),rarity end end
    assert(g.collect("a","p1",100,"x",.1,60,grant(a)))
    assert(g.collect("b","p1",100,"y",.95,120,grant(b)))
    assert(not g.collect("a","p1",159,"xx",.95,60,grant(a)));assert(g.collect("a","p2",101,"xx",.1,60,grant(a)))
    eq(g.view("a").p1,160);eq(g.view("b").p1,220);assert(g.collect("a","p1",160,"z",.7,60,grant(a)))
    assert(not g.collect("a","unknown",200,"z2",.7,60,grant(a)));assert(not g.collect("b","p2",200,"invalid",.5,59,grant(b)));valid(a);valid(b)
end)
test("no A3 configuration means no events or attempts",function()
    local c=M.new({anchors={},plans={}});local s=full();assert(not observe(c,s,"plaza","plaza1"));assert(not c.enabled("story_welcome"));assert(not c.enabled("brq_047"))
    assert(not pcall(M.new,{anchors={},plans={brq_047={sensors={"a","a","b"},seconds=20,maxActivations=2,recipes={Elasticity=true}}}}))
end)
test("A3 real-event contracts: plaza/lab, signal, POI, shop, monument, impacts",function()
    local q=config();local c=M.new(q);local s=full()
    assert(observe(c,s,"plaza","plaza1"));assert(not s.claims.story_welcome);assert(not observe(c,s,"lab","plaza1"));assert(observe(c,s,"lab","lab1"));assert(s.claims.story_welcome)
    assert(not observe(c,s,"signal","sig1",{lineOfSight=false}));assert(observe(c,s,"signal","sig1"));assert(not observe(c,s,"signal","sig1"));assert(observe(c,s,"signal","sig2"));assert(s.claims.story_signal)
    for i=1,3 do assert(observe(c,s,"poi","poi"..i)) end
    for i=1,2 do assert(observe(c,s,"shop","shop"..i)) end
    assert(observe(c,s,"landmark","monument1"))
    assert(not observe(c,s,"training","pad1",{environmentalImpact=false}));assert(not observe(c,s,"training","pad1",{trusted=false}));assert(not observe(c,s,"training","pad1",{guard=false}))
    for i=1,3 do assert(observe(c,s,"training","pad"..i)) end
    for _,id in ipairs({"explore_sector","explore_market","explore_plaza","trial_training"}) do assert(s.claims[id]) end
end)
test("collection display requires three owned species; no rarity inference or consumption",function()
    local q=config();local c=M.new(q);local s=full()
    assert(D.collect(s,"p1","t1","Common","amber"));assert(D.collect(s,"p2","t2","Common","azure"));assert(D.collect(s,"p3","t3","Common","rose"))
    local function owns(species,id) return D.ownsSpecimen(s,species,id) end
    assert(not c.display(s.world,{amber="t1",azure="t1",rose="t3"},owns))
    assert(not c.display(s.world,{amber="t1",azure="t2",rose="not-owned"},owns))
    assert(c.display(s.world,{amber="t1",azure="t2",rose="t3"},owns));D.worldChanged(s);assert(s.claims.brq_066);eq(s.collection.Common,3);assert(not c.display(s.world,{amber="t1",azure="t2",rose="t3"},owns));valid(s)
end)
test("all eleven A3 science and bench contracts complete from canonical attempts",function()
    local q=config();local c=M.new(q);local s=full();local seq=0
    for id in pairs(M.attemptGoal) do seq=seq+1;complete(c,s,q,id,"p1",seq);assert(s.claims[id]) end
    eq(count(s.world.attempts),11)
end)
test("attempt isolation, owner/station/cube/recipe spoof and duplicate tokens",function()
    local q=config();local c=M.new(q);local s,b=full(),full();local ok,a=start(c,s,"brq_050",q,"a",1);assert(ok);local ok2,e=start(c,b,"brq_050",q,"b",1);assert(ok2)
    local sensor=q.plans.brq_050.sensors[1]
    assert(not hit(c,s,a,1,sensor,{owner="b"}));assert(not hit(c,s,a,1,sensor,{station="foreign"}));assert(not hit(c,s,a,1,sensor,{cube="foreign"}));assert(not hit(c,s,a,1,sensor,{recipe="Propulsion"}));assert(not hit(c,s,a,1,sensor,{inside=false}));assert(not hit(c,s,a,1,sensor,{serverOwned=false}));assert(not hit(c,s,a,1,sensor,{trusted=false}))
    assert(hit(c,s,a,1,sensor));assert(not hit(c,s,a,1,sensor));assert(not hit(c,s,a,2,sensor));eq(c.partial("a","brq_050"),1);eq(c.partial("b","brq_050"),0)
    for j=2,3 do assert(hit(c,s,a,j+1,q.plans.brq_050.sensors[j])) end
    D.worldChanged(s);assert(s.claims.brq_050 and not b.claims.brq_050);for j,id in ipairs(q.plans.brq_050.sensors) do assert(hit(c,b,e,j,id)) end;D.worldChanged(b);valid(s);valid(b)
end)
test("wrong sequence, expired, cancellation, restart and old attempt replay",function()
    local q=config();local c=M.new(q);local s=full();local ok,e=start(c,s,"brq_050",q,"a",1);assert(ok)
    assert(not hit(c,s,e,1,q.plans.brq_050.sensors[2]));assert(not s.claims.brq_050);assert(not start(c,s,"brq_050",q,"a",1))
    local yes,x=start(c,s,"brq_050",q,"a",2);assert(yes);assert(not hit(c,s,x,1,q.plans.brq_050.sensors[1],{now=121}));assert(not s.claims.brq_050)
    local y,z=start(c,s,"brq_050",q,"a",3);assert(y);assert(c.cancel("a",z.attempt));assert(not hit(c,s,z,1,q.plans.brq_050.sensors[1]));complete(c,s,q,"brq_050","a",4)
end)
test("lab targets demand activation effect and deadline; speed/route need real proof",function()
    local q=config();local c=M.new(q);local s=full()
    local ok,e=start(c,s,"science_antigravity",q,"a",1);assert(ok);assert(not hit(c,s,e,1,q.plans.science_antigravity.sensors[1],{effectActive=false}))
    local yes,x=start(c,s,"brq_048",q,"a",2);assert(yes);assert(not hit(c,s,x,1,q.plans.brq_048.sensors[1],{now=116}))
    local z,y=start(c,s,"brq_051",q,"a",3);assert(z);assert(not hit(c,s,y,1,q.plans.brq_051.sensors[1],{speed=3.1}))
    local t,v=start(c,s,"brq_078",q,"a",4);assert(t);assert(not hit(c,s,v,1,q.plans.brq_078.sensors[1],{routeComplete=false}))
    assert(not next(s.world.attempts));valid(s)
end)
test("moving target round attempt limit, no award from stationary hit",function()
    local q=config();local c=M.new(q);local s=full()
    for i=1,2 do local yes,e=start(c,s,"brq_049",q,"a",i);assert(yes);assert(not hit(c,s,e,1,q.plans.brq_049.sensors[1],{moving=false})) end
    assert(not start(c,s,"brq_049",q,"a",3));assert(not s.claims.brq_049)
end)
test("deflectors may be distinct in either order, activation cap enforced",function()
    local q=config();local c=M.new(q);local s=full()
    local yes,e=start(c,s,"brq_047",q,"a",1);assert(yes);local a=q.plans.brq_047.sensors
    assert(hit(c,s,e,1,a[2]));assert(hit(c,s,e,2,a[1]));assert(hit(c,s,e,3,a[3]));D.worldChanged(s);assert(s.claims.brq_047)
    local ok,x=start(c,s,"brq_078",q,"a",2);assert(ok)
    for j=1,2 do assert(hit(c,s,x,j,"unused",{kind="activation",activated=true})) end
    assert(not hit(c,s,x,3,"unused",{kind="activation",activated=true}));assert(not s.claims.brq_078);valid(s)
end)
test("all 30 A objectives fixture complete; 1080 XP / 289 RC nominal excludes other credits",function()
    local q=config();local c=M.new(q);local s=full()
    for i,kind in ipairs({"plaza","lab","landmark"}) do assert(observe(c,s,kind,(next(q.anchors[kind])))) end
    for _,kind in ipairs({"signal","poi","shop","training"}) do for id in pairs(q.anchors[kind]) do assert(observe(c,s,kind,id)) end end
    local seq=0;for id in pairs(M.attemptGoal) do seq=seq+1;complete(c,s,q,id,"a",seq) end
    for i,v in ipairs({{"Common","amber"},{"Rare","azure"},{"Epic","rose"},{"Common","amber"}}) do assert(D.collect(s,"p"..i,"t"..i,v[1],v[2])) end
    assert(c.display(s.world,{amber="t1",azure="t2",rose="t3"},function(a,b) return D.ownsSpecimen(s,a,b) end));D.worldChanged(s)
    local v,e=D.view(s,{collection=true,world=c.enabled});eq(count(v.completed),30);eq(e.balance,302);eq(e.history.legacyRC+e.history.missionRC,289);eq(v.xp,1200);valid(s)
end)
test("six historical awards retained; overlapping new objectives reconcile without double XP/RC",function()
    local q=config();local c=M.new(q);local s=full(true);local _,oldEarned=D.totals(s)
    for id in pairs(q.anchors.poi) do assert(observe(c,s,"poi",id)) end
    complete(c,s,q,"science_antigravity","a",1);complete(c,s,q,"science_propulsion","a",2);eq(select(2,D.totals(s)),oldEarned)
    local j=D.journal(s,{world=c.enabled});assert(j.explore_sector.historicalPaid and j.science_antigravity.historicalPaid and j.science_propulsion.historicalPaid)
    for id in pairs(C.historical) do assert(s.legacy.completed[id]) end
    local r=legacyAll(false);local n=D.new(r,P.validProfile);assert(R.mission(r,"a03_duel"));assert(not D.syncLegacy(n,r,P.monotone));valid(s);valid(n)
end)
test("runtime session cannot buy, exchange or equip even with allowlist",function()
    local s=full();assert(D.collect(s,"p1","t1","Rare"));assert(D.collect(s,"p2","t2","Rare"))
    assert(not D.buy(s,"neon_pulse",{neon_pulse=true}));assert(not D.exchange(s,"Rare",true));assert(not D.equip(s,"neon_pulse",{neon_pulse=true}));valid(s)
end)
local policy={fixtureOnly=true,allowlist={neon_pulse=true,amethyst_core=true},exchange=true}
local function req(r,kind,item,snapshot)
    return {id=r.owner..":"..r.generation..":"..(r.sequence+1),kind=kind,item=item,snapshot=snapshot,sequence=r.sequence+1,expectedRevision=r.state.revision}
end
test("fixture schema migration v1, invalid P08 envelope rejected",function()
    local old=legacyAll(true);local e=assert(E.decode(old));assert(E.validate(e));eq(e.state.legacy.credits,old.credits);eq(e.state.legacy.xp,old.xp);for id in pairs(C.historical) do assert(e.state.legacy.completed[id]) end
    local p08=assert(P.decode(old,nil));assert(not E.decode(p08));assert(not E.decode({version=999}));assert(not E.decode({schema=E.SCHEMA,version=1}))
end)
test("v2 fixture migration preserves spent balance, crystal and ownership; idempotent decode",function()
    local s=D.fixture(full(),P.validProfile);assert(D.buy(s,"neon_pulse",{neon_pulse=true}));assert(D.equip(s,"neon_pulse",{neon_pulse=true}));assert(D.collect(s,"p1","d1","Rare"));assert(D.collect(s,"p2","d2","Rare"));assert(D.exchange(s,"Rare",true));valid(s)
    local old=P.copy(s);old.version=2;old.sessionOnly=nil;old.world=nil;old.exchangedTokens=nil
    local e=assert(E.decode(old));assert(E.validate(e));eq(select(4,D.totals(e.state)),select(4,D.totals(s)));eq(e.state.collection.Rare,1);assert(e.state.purchases.neon_pulse and e.state.equippedCosmetics.neon_pulse)
    local again=assert(E.decode(e));eq(again.state.revision,e.state.revision);old.claims.fake=true;assert(not E.decode(old))
end)
test("lease, server price, insufficiency, repeated purchase, equip ownership and replay",function()
    local e=assert(E.acquire(nil,legacyAll(false),"one",10));assert(not E.acquire(e,nil,"two",11));local q=req(e,"purchase","neon_pulse")
    local n=assert(E.apply(e,"one",e.generation,11,q,policy));eq(select(3,D.totals(n.state)),45)
    local again,why=E.apply(n,"one",n.generation,12,q,policy);eq(why,"replayed");eq(select(3,D.totals(again.state)),45)
    assert(not E.apply(n,"one",n.generation,12,req(n,"purchase","neon_pulse"),policy));assert(not E.apply(n,"one",n.generation,12,req(n,"purchase","amethyst_core"),policy));assert(not E.apply(n,"one",n.generation,12,req(n,"purchase","void_emperor"),policy));assert(not E.apply(n,"one",n.generation,12,req(n,"equip","amethyst_core"),policy))
    local equipped=assert(E.apply(n,"one",n.generation,12,req(n,"equip","neon_pulse"),policy));assert(equipped.state.equippedCosmetics.neon_pulse)
    local r=assert(E.acquire(equipped,nil,"two",200));assert(not E.apply(r,"one",equipped.generation,201,req(equipped,"exchange","Rare"),policy));assert(r.state.purchases.neon_pulse)
end)
test("progress transactions preserve facts, reject rollback, forged property and reordered requests",function()
    local e=assert(E.acquire(nil,legacyAll(false),"one",10))
    local n=P.copy(e.state);assert(D.collect(n,"p1","t1","Common"));local q=req(e,"progress",nil,n);local r=assert(E.apply(e,"one",e.generation,11,q,policy))
    local replay,why=E.apply(r,"one",r.generation,12,q,policy);eq(why,"replayed");eq(count(replay.state.drops),1)
    local old=P.copy(e.state);old.revision=r.state.revision+1;assert(not E.apply(r,"one",r.generation,12,req(r,"progress",nil,old),policy))
    local forged=P.copy(r.state);forged.purchases.neon_pulse=true;forged.revision=forged.revision+1;assert(not E.apply(r,"one",r.generation,12,req(r,"progress",nil,forged),policy))
    local wrong=req(r,"purchase","neon_pulse");wrong.sequence=wrong.sequence+1;assert(not E.apply(r,"one",r.generation,12,wrong,policy))
end)
test("atomic exchange keeps last crystal and replay cannot double consume",function()
    local e=assert(E.acquire(nil,legacyAll(false),"one",10));local s=P.copy(e.state);assert(D.collect(s,"p1","a","Rare"));assert(D.collect(s,"p2","b","Rare"));e=assert(E.apply(e,"one",e.generation,11,req(e,"progress",nil,s),policy))
    local q=req(e,"exchange","Rare");local r=assert(E.apply(e,"one",e.generation,12,q,policy));eq(r.state.collection.Rare,1);eq(count(r.state.exchangedTokens),1)
    local again,why=E.apply(r,"one",r.generation,13,q,policy);eq(why,"replayed");eq(count(again.state.exchangedTokens),1);assert(not E.apply(r,"one",r.generation,13,req(r,"exchange","Rare"),policy))
end)
test("storage fail before/after, retry same op, callback replay, restart/reconnect",function()
    local store=Store.new(P.copy)
    local e=assert(E.run(store,"player",function(raw) return E.acquire(raw,legacyAll(false),"one",10) end))
    local q=req(e,"purchase","neon_pulse");local function trans(raw) return E.apply(raw,"one",e.generation,11,q,policy) end
    store.failBefore=1;local n,why=E.run(store,"player",trans);assert(not n);eq(why,"unknown_retry_or_reload");eq(select(3,D.totals(store.records.player.state)),0)
    store.failAfter=1;store.replay=true;n,why=E.run(store,"player",trans);assert(not n);eq(why,"unknown_retry_or_reload");eq(select(3,D.totals(store.records.player.state)),45)
    n,why=E.run(store,"player",trans);assert(n);eq(why,"replayed");eq(select(3,D.totals(n.state)),45)
    assert(not E.run(store,"player",function(raw) return E.acquire(raw,nil,"other",12) end))
    local released=assert(E.run(store,"player",function(raw) return E.release(raw,"one",n.generation,12) end));eq(released.owner,"")
    local restarted=Store.new(P.copy);restarted.records.player=P.copy(store.records.player)
    local again=assert(E.run(restarted,"player",function(raw) return E.acquire(raw,nil,"other",200) end));assert(again.state.purchases.neon_pulse);eq(select(3,D.totals(again.state)),45)
    assert(not E.run(restarted,"player",function(raw) return E.apply(raw,"other",again.generation,201,req(again,"purchase","neon_pulse"),policy) end))
end)
test("fixture rejects corrupted ledger, invalid migration, wrong session and no policy",function()
    local e=assert(E.acquire(nil,legacyAll(false),"one",10))
    local bad=P.copy(e);bad.state.claims.crystal_rare=true;assert(not E.validate(bad) and not E.decode(bad))
    bad=P.copy(e);bad.state.collection.Rare=999;assert(not E.validate(bad))
    local q=req(e,"purchase","neon_pulse");assert(not E.apply(e,"one",e.generation,11,q,{}));assert(not E.apply(e,"not-owner",e.generation,11,q,policy));assert(not E.apply(e,"one",e.generation,190,q,policy))
end)
test("actual session adapter reentry, invalid legacy and isolation",function()
    local S=module("ResearchSessionR03");local a={UserId=712};local b={UserId=713}
    local l=legacyAll(false);local v,ext=S.sync(a,l);assert(v and ext and ext.sessionOnly)
    eq(ext.journal.first_discovery.state,"COMPLETED");assert(S.experiment(a,"Elasticity"))
    local respawn={UserId=712};local _,reentered=S.sync(respawn,l);eq(reentered.experiments,1)
    local _,other=S.sync(b,R.new());eq(other.experiments,0);eq(other.journal.first_discovery.state,"AVAILABLE")
    assert(not S.sync(a,R.new()));local _,again=S.sync(a,l);eq(again.experiments,1)
    assert(not S.collect(a,"p1","fake",.4,100,60));assert(not S.observe(a,{owner="712"}))
    assert(not pcall(S.configureWorld,{}))
    assert(S.purchase==nil and S.exchange==nil and S.equip==nil)
end)
test("actual session adapter collection and world grants, owner gate",function()
    local S=module("ResearchSessionR03");local a={UserId=714};local b={UserId=715};local l=legacyAll(false)
    assert(S.sync(a,l));assert(S.sync(b,l))
    assert(not pcall(S.configureCollection,{p1=true,p2=true,p3=true}))
    S.configureCollection({p1=true,p2=true,p3=true,p4=true})
    assert(not pcall(S.configureCollection,{p1=true,p2=true,p3=true,p4=true}))
    assert(S.collect(a,"p1","token1",.1,100,60));assert(not S.collect(a,"p1","token2",.1,101,60))
    assert(S.collect(b,"p1","token3",.1,101,60))
    local _,av=S.sync(a,l);local _,bv=S.sync(b,l);eq(av.drops,1);eq(bv.drops,1)
    local c=config();c.approval="VERIFIED_WORLD_STAGE03";S.configureWorld(c)
    assert(not S.observe(a,{owner="715"}))
    assert(not S.beginAttempt(a,{owner="715"}))
end)
print("TOTAL "..passed.." passed (LuaTeX compatibility; no engine)")
