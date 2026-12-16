-- Real bridge policy + original domain/legacy, with injected observation; no Roblox physics.
table.freeze=function(t) return t end
local loaded={}
local function module(name)
    if loaded[name] then return loaded[name] end
    local env=setmetatable({script={Parent={WaitForChild=function(_,key) return key end}},require=module},{__index=_G})
    local m=assert(loadfile("src/server/"..name..".luau","t",env))();loaded[name]=m;return m
end
local B,S,R=module("MissionWorldBridgeR031"),module("ResearchSessionR03"),module("ProgressionRules")
local p,q={UserId=1},{UserId=2}
local legacy=R.new();local second=R.new()
S.sync(p,legacy);S.sync(q,second)
local function observe(player,e) return S.observe(player,e) end
local a,b,c,d={},{},{},{}
local view=B.new({plaza={},lab={}},{Impact_Elasticity=a,Impact_Antigravity=b,Impact_Propulsion=c},observe)
S.configureWorld(view.config)
local function state(player,profile,id) local _,e=S.sync(player,profile);return e.journal[id].state,e.journal[id].progress,e.balance,e end
assert(state(p,legacy,"story_welcome")=="AVAILABLE")
local char={}
for i=0,6 do view.sample(p,"1",char,"plaza",i/4,true) end
assert(select(2,state(p,legacy,"story_welcome"))==1)
assert(select(2,state(q,second,"story_welcome"))==0)
-- Break continuous stay: teleport/gap, invalid movement and respawn cannot complete.
view.sample(p,"1",char,"lab",2,true);view.sample(p,"1",char,"lab",4,true)
view.sample(p,"1",char,"lab",4.25,false)
for i=0,5 do view.sample(p,"1",char,"lab",5+i/4,true) end
assert(select(2,state(p,legacy,"story_welcome"))==1)
char={}
for i=0,6 do view.sample(p,"1",char,"lab",7+i/4,true) end
assert(state(p,legacy,"story_welcome")=="COMPLETED")
assert(select(3,state(p,legacy,"story_welcome"))==5)
assert(not view.impact(p,"1",a,false) and not view.impact(p,"1",d,true))
assert(view.impact(p,"1",a,true));assert(not view.impact(p,"1",a,true))
assert(view.impact(p,"1",b,true));assert(view.impact(p,"1",c,true))
assert(state(p,legacy,"trial_training")=="COMPLETED" and select(3,state(p,legacy,"trial_training"))==13)
assert(select(2,state(q,second,"trial_training"))==0)
local off=B.new({plaza={}},{Impact_Elasticity=a,Impact_Antigravity=b},observe)
assert(next(off.config.anchors)==nil)
local _,_,_,ext=state(p,legacy,"story_welcome");assert(ext.shopPreview.neon_pulse.price==45 and not ext.shopPreview.neon_pulse.owned and not ext.shopEnabled)
assert(not pcall(B.new,{plaza={},lab={}},{Impact_Elasticity=a,Impact_Antigravity=a,Impact_Propulsion=c},observe))
print("PASS Stage031 bridge: dwell, discontinuity, respawn, isolation, real registered pads, once-only grant and locked shop")
