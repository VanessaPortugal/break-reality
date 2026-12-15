-- Runs in Lua 5.3+ (LuaTeX) or Luau-compatible loader; no Roblox engine emulation.
local D=dofile('src/server/ResearchDomainR03.luau')
local function legacy(credits,revision) return {schemaVersion=1,xp=credits*4,credits=credits,revision=revision or 0,recipes={},discovered={},completed={},equipped=''} end
local function valid(p) return p.schemaVersion==1 and p.credits>=0 and p.xp>=0 end
local function mono(a,b) return valid(b) and b.credits>=a.credits and b.revision>=a.revision and b.xp>=a.xp end
local n=0
local function test(name,fn) fn();n=n+1;print('PASS '..name) end
local function new(credits) return D.new(legacy(credits or 0),valid) end
local function totals(s,x,e,p,b) local a,c,d,f=D.totals(s);assert(a==x and c==e and d==p and f==b);assert(D.validate(s,valid)) end
test('legacy balance retained, no duplicate legacy grants',function() local s=new(60);totals(s,240,60,0,60);assert(D.syncLegacy(s,legacy(60),mono));totals(s,240,60,0,60) end)
test('invalid legacy rejected',function() assert(not pcall(D.new,legacy(-1),valid)) end)
test('legacy rollback rejected',function() local s=new(60);assert(not D.syncLegacy(s,legacy(50),mono));totals(s,240,60,0,60) end)
test('disabled purchase and insufficient credit',function() local s=new(44);assert(not D.buy(s,'neon_pulse',{}));assert(not D.buy(s,'neon_pulse',{neon_pulse=true}));assert(not D.buy(s,'fake',{fake=true}));totals(s,176,44,0,44) end)
test('server price, atomic purchase, replay denied',function() local s=new(60);assert(D.buy(s,'neon_pulse',{neon_pulse=true}));assert(not D.buy(s,'neon_pulse',{neon_pulse=true}));totals(s,240,60,45,15) end)
test('rarity boundaries',function() assert(D.rarity(0)=='Common' and D.rarity(.699)=='Common' and D.rarity(.7)=='Rare' and D.rarity(.95)=='Epic' and D.rarity(1)==nil and D.rarity(0/0)==nil) end)
test('deduplicate token, drop cap across points',function() local s=new();assert(D.collect(s,'p1','t1','Common'));assert(not D.collect(s,'p2','t1','Epic'));for i=2,20 do assert(D.collect(s,'p1','t'..i,'Common')) end;assert(not D.collect(s,'p2','t21','Epic'));totals(s,0,20,0,20) end)
test('collection distinct-point and rarity quest grants',function() local s=new();assert(D.collect(s,'p1','t1','Common'));assert(D.collect(s,'p2','t2','Rare'));assert(D.collect(s,'p3','t3','Epic'));assert(D.collect(s,'p4','t4','Common'));totals(s,170,60,0,60);assert(s.claims.crystal_hunter and s.claims.brq_065 and s.claims.crystal_spectrum) end)
test('exchange retains last specimen and bounded ledger',function() local s=new();assert(D.collect(s,'p1','t1','Rare'));assert(not D.exchange(s,'Rare',true));assert(D.collect(s,'p1','t2','Rare'));assert(not D.exchange(s,'Rare',false));assert(D.exchange(s,'Rare',true));assert(not D.exchange(s,'Rare',true));totals(s,30,16,0,16) end)
test('forged point rejected',function() local s=new();assert(D.collect(s,'p1','t1','Common'));s.points.p2=true;assert(not D.validate(s,valid)) end)
test('unknown experiment rejected and 3 unique required',function() local s=new();local l=legacy(0,1);l.discovered={Elasticity=true,Propulsion=true,Antigravity=true};assert(D.syncLegacy(s,l,mono));assert(not D.experiment(s,'fake'));assert(D.experiment(s,'Elasticity'));assert(not D.experiment(s,'Elasticity'));assert(D.experiment(s,'Propulsion'));assert(not s.claims.story_research);assert(D.experiment(s,'Antigravity'));totals(s,40,10,0,10) end)
test('canonical recipe completion only once',function() local s=new();local l=legacy(0,1);l.recipes={['Antigravity+Elasticity']=true,['Antigravity+Propulsion']=true,['Elasticity+Propulsion']=true};assert(D.syncLegacy(s,l,mono));assert(D.syncLegacy(s,l,mono));totals(s,45,12,0,12) end)
test('detached view preserves private state',function() local s=new(60);local v,e=D.view(s);v.credits=100000;e.claims.fake=true;totals(s,240,60,0,60) end)
print('TOTAL '..n..' passed')
