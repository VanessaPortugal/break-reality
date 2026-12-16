table.freeze=function(t) return t end
local loaded={}
local function module(name)
    if loaded[name] then return loaded[name] end
    local env=setmetatable({script={Parent={WaitForChild=function(_,key) return key end}},require=module},{__index=_G})
    local m=assert(loadfile("src/server/"..name..".luau","t",env))();loaded[name]=m;return m
end
local B,S,R=module("BenchBridgeR031"),module("ResearchSessionR03"),module("ProgressionRules")
local a,b={UserId=1},{UserId=2};local legacy=R.new();R.discover(legacy,"Elasticity")
S.sync(a,legacy);S.sync(b,legacy)
local target,other={},{};local spec={sensors={"target"},seconds=10,maxActivations=1,recipes={Elasticity=true}}
S.configureWorld({approval="VERIFIED_WORLD_STAGE03",anchors={},plans={science_elastic=spec}})
local p={station={},cube={},stationId="station1",cubeId="cube1",activationToken=1,recipe="Elasticity"}
local now=10;local verified=true;local refreshes=0
local bridge=B.new(S,{science_elastic={parts={[target]="target"},seconds=10,recipes=spec.recipes}},function(player,ctx,sensor)
    return {verified=verified,guard=true,inside=true,serverOwned=true,owner=tostring(player.UserId),station=p.station,cube=p.cube,activationToken=p.activationToken,recipe=p.recipe,activated=true,effectUntil=18,contact=sensor==target,effectActive=true}
end,function() refreshes=refreshes+1 end,function() return now end)
assert(bridge.begin(a,"science_elastic",p))
assert(not bridge.contact(b,p,target) and not bridge.contact(a,p,other))
verified=false;assert(not bridge.contact(a,p,target));verified=true
now=11;local ok,why=bridge.contact(a,p,target);assert(ok and why=="complete")
assert(not bridge.contact(a,p,target))
local _,ext=S.sync(a,legacy);assert(ext.journal.science_elastic.state=="COMPLETED")
local _,second=S.sync(b,legacy);assert(second.journal.science_elastic.state~="COMPLETED")
assert(not bridge.begin(a,"science_elastic",p))
assert(refreshes>=2)
print("PASS prepared bench bridge: real registered sensor identity, ownership, verification and reward once")
