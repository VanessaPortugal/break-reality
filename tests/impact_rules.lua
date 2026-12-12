-- Standalone Lua 5.4 numerical policy test. Run from repository root.
-- The same policy module is used by Roblox. Only helpers are mocked.
table.freeze = table.freeze or function(t) return t end
math.clamp = math.clamp or function(n,a,b) return math.max(a,math.min(b,n)) end
local R = assert(loadfile("src/server/ImpactRules.luau"))()
local checks = 0
local function check(condition, label)
    assert(condition, label)
    checks = checks + 1
end
check(R.inZone(0,3,112),"test area")
check(R.inZone(-38,-2,96),"inclusive low boundary")
check(R.inZone(38,35,155),"inclusive high boundary")
for _, p in ipairs({{39,3,112},{0,3,95},{0,3,156},{0,36,112},{0,-3,112},{0,3,-30},{0,3,3},{0/0,3,112},{0,math.huge,112}}) do
    check(not R.inZone(table.unpack(p)),"outside or invalid")
end
local function reject(reason, ...)
    local ok, why = R.canImpact(...)
    check(not ok and why==reason,reason)
end
check(R.canImpact(10,10,false,0,false),"ready boundary")
reject("safe",10,0,false,0,true)
reject("active",10,0,true,0,false)
reject("immune",9,10,false,0,false)
reject("capacity",10,0,false,8,false)
reject("invalid",0/0,0,false,0,false)
reject("invalid",10,math.huge,false,0,false)
reject("invalid",10,0,false,-1,false)
local recipes = {
    {up=60,forward=0,gravityDuration=0,elastic=true},
    {up=10,forward=0,gravityDuration=2.5,elastic=false},
    {up=12,forward=55,gravityDuration=0,elastic=false},
    {up=12,forward=0,gravityDuration=1.6,elastic=true},
    {up=48,forward=32,gravityDuration=0,elastic=true},
    {up=11,forward=18,gravityDuration=1.8,elastic=false},
}
local profiles = {}
for i, recipe in ipairs(recipes) do
    local p = R.profile(recipe)
    profiles[i]=p
    check(p and p.elastic==recipe.elastic,"recipe identity")
    check(p.up>=8 and p.up<=30 and p.forward>=10 and p.forward<=38,"component limits")
    check(p.up^2+p.forward^2<=R.MAX_LINEAR^2,"speed limit")
    check(p.duration>=1.6 and p.duration<=2,"duration limit")
end
check(profiles[1].up>profiles[3].up,"elastic lift")
check(profiles[2].up>profiles[3].up,"anti-gravity lift")
check(profiles[3].forward>profiles[1].forward,"propulsive direction")
check(profiles[4].elastic and profiles[4].duration==2,"floating rebound")
check(profiles[5].elastic and profiles[5].forward>profiles[1].forward,"ricochet")
check(profiles[6].duration==2 and not profiles[6].elastic,"short flight")
check(R.profile(nil)==nil,"missing recipe")
check(R.profile({up=0/0,forward=0,gravityDuration=0,elastic=false})==nil,"NaN recipe")
check(R.profile({up=1,forward=math.huge,gravityDuration=0,elastic=false})==nil,"infinite recipe")
check(R.profile({up=-1,forward=0,gravityDuration=0,elastic=false})==nil,"negative recipe")
check(R.profile({up=1,forward=0,gravityDuration=0,elastic="true"})==nil,"invalid flag")
check(R.impulseScale(1,10)==1,"ordinary impulse")
check(R.impulseScale(500,55)*500*55<=R.MAX_IMPULSE+1e-9,"total impulse cap")
check(R.impulseScale(1,100)*100<=R.MAX_LINEAR+1e-9,"linear cap")
check(R.impulseScale(0,10)==nil,"zero mass")
check(R.impulseScale(501,10)==nil,"excess mass")
check(R.impulseScale(1,-1)==nil,"negative speed")
check(R.impulseScale(1,0)==0,"zero speed")
check(R.impulseScale(math.huge,10)==nil,"infinite mass")
print("P03 numerical policy assertions passed: "..checks)
