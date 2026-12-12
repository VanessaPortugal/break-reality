--!nonstrict
-- Deterministic storage tests with fake time, no Roblox accounts or DataStore.
local D: any=require("../src/server/PersistenceRules")
local S: any=require("../src/server/ProfileSession")
local M: any=require("../src/server/MemoryProfileStore")
local R: any=require("../src/server/ProgressionRules")
local n=0
local function check(ok: boolean,why: string)
    assert(ok,why); n=n+1
end
local now=1000
local available=true
local store=M.new(D.copy)
local function clock() return now end
local function budget() return available end
local a=S.new(D,store,clock,budget,R.new)
local b=S.new(D,store,clock,budget,R.new)
local key="synthetic:1"
local p=assert(a.open(key,"server-A"))
check(a.ready(p) and p.profile.xp==0,"new profile")
check(b.open(key,"server-B")==nil,"concurrent lock")
check(R.discover(p.profile,"Elasticity"),"discover")
check(R.activated(p.profile,"Elasticity"),"activation")
check(R.explore(p.profile),"explore")
for _,id in ipairs(R.RECIPES) do check(R.recordRecipe(p.profile,id),"recipe "..id) end
check(R.activated(p.profile,R.RECIPES[1]),"combined reward")
check(D.validProfile(p.profile) and p.profile.xp==325 and p.profile.credits==60 and R.level(p.profile.xp)==4,"original ledger totals")
p.preferences=assert(D.preference(p.preferences,"quality","high"))
p.preferences=assert(D.preference(p.preferences,"reducedMotion",true))
check(D.preference(p.preferences,"xp",999)==nil and D.preference(p.preferences,"quality",{})==nil and D.preference(p.preferences,"reducedMotion",1)==nil,"preference allowlist")
local count=store.calls
available=false
check(not a.flush(p,false) and store.calls==count,"budget prevents request")
available=true
store.failBefore=1
check(not a.flush(p,false) and store.records[key].profile.xp==0,"failure before commit preserves record")
store.failAfter=1
check(not a.flush(p,false) and store.records[key].profile.xp==325,"ambiguous commit saved once")
store.replay=true
check(a.flush(p,false) and store.records[key].profile.xp==325,"retry idempotent with transform replay")
local stale=D.copy(p.profile)
stale.xp=0
check(not D.validProfile(stale),"tampered XP")
stale=D.copy(p.profile); stale.credits=999
check(not D.validProfile(stale),"tampered credits")
stale=D.copy(p.profile); stale.discovered.fake=true
check(not D.validProfile(stale),"unknown grant")
stale=D.copy(p.profile); stale.extra=true
check(not D.validProfile(stale),"unknown field retained by refusing overwrite")
check(D.save(store.records[key],p.token,p.generation,p.sequence,p.profile,p.preferences,now,false)==nil,"stale sequence")
p.closing=true
check(not a.ready(p) and not a.flush(p,false),"disconnect freezes grants")
check(a.flush(p,true) and store.records[key].owner=="","atomic final save/release")
local q=assert(b.open(key,"server-B"))
check(q.generation>p.generation and q.profile.xp==325 and q.profile.credits==60 and q.preferences.quality=="high" and q.preferences.reducedMotion,"rejoin data and preferences")
for _,id in ipairs(R.PROPERTIES) do check(not R.discover(q.profile,id),"no repeated property award") end
for _,id in ipairs(R.RECIPES) do check(not R.recordRecipe(q.profile,id) and not R.activated(q.profile,id),"no repeated recipe or activation award") end
check(not R.explore(q.profile) and q.profile.xp==325,"no repeated challenge award")
check(D.save(store.records[key],p.token,p.generation,p.sequence+1,p.profile,p.preferences,now,false)==nil,"fenced old writer")
now=q.expires-D.SAFETY
check(not b.ready(q),"lease guard before expiry")
now=q.expires+1
local r=assert(a.open(key,"server-C"))
check(r.generation>q.generation and not b.flush(q,false),"expired owner cannot overwrite")
check(r.profile.xp==325,"takeover retains committed data")
local bad="synthetic:bad"
store.records[bad]={version=99}
check(a.open(bad,"bad")==nil and store.records[bad].version==99,"future version untouched")
store.records[bad]={version=2}
check(a.open(bad,"bad")==nil and store.records[bad].version==2,"corrupt envelope untouched")
local legacy=R.new(); R.discover(legacy,"Elasticity")
store.records[bad]=R.export(legacy)
local migrated=assert(a.open(bad,"legacy"))
check(migrated.profile.xp==35 and store.records[bad].version==2 and migrated.preferences.quality=="low","v1 export migration")
local missing="synthetic:missing"
check(a.open(missing,"unknown",true)==nil and store.records[missing]==nil,"recovery cannot create")
store.failAfter=1
check(a.open(missing,"uncertain")==nil and store.records[missing].owner=="uncertain","lost load response")
local recovered=assert(a.open(missing,"uncertain",true))
check(recovered.generation==store.records[missing].generation and a.flush(recovered,true),"release uncertain load")
store.failBefore=1
check(a.open("synthetic:offline","never")==nil and store.records["synthetic:offline"]==nil,"no default on failed storage")
local releaseKey="synthetic:release"
local z=assert(a.open(releaseKey,"close"))
R.discover(z.profile,"Elasticity")
store.failAfter=1
check(not a.flush(z,true) and store.records[releaseKey].owner=="" and store.records[releaseKey].profile.xp==35,"ambiguous final write")
local other=assert(b.open(releaseKey,"new"))
check(not a.flush(z,true) and other.profile.xp==35,"final retry cannot overwrite new owner")
local pending=assert(a.open("synthetic:pending","pending"))
pending.busy=true
check(not a.flush(pending,true),"in-flight save serializes close")
pending.busy=false
check(a.flush(pending,true),"close after in-flight save")
check(D.decode({schemaVersion=1},R.new())==nil,"invalid legacy refused")
check(D.decode(nil,R.new()).profile.xp==0,"only nil creates")
print("P08 persistence assertions passed: "..n)
