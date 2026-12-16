-- Official Stage 04B3 QA: dimensions in studs, south extension only.
-- 8 VOLT CITY urban blocks + 2 APEX precincts (allocation, not measured art ratio).
local P={}
P.blocks={
    {"VoltMarket",-104,-520,128,112,"commercial"},
    {"VoltExchange",104,-520,128,112,"commercial"},
    {"VoltHomesWest",-104,-690,128,124,"residential"},
    {"VoltHomesEast",104,-690,128,124,"residential"},
    {"HarborWest",-292,-520,184,112,"commercial"},
    {"HarborEast",292,-520,184,112,"commercial"},
    {"MarinaWest",-292,-690,184,124,"residential"},
    {"MarinaEast",292,-690,184,124,"residential"},
    {"ApexWest",-444,-616,120,168,"apex"},
    {"ApexEast",444,-616,120,168,"apex"},
}
-- Surface tops below approved road/paver tops. Channel and sea remain non-walkable.
P.land={}
local function land(x1,x2,z1,z2)
    table.insert(P.land,{x1,x2,z1,z2})
end
for _,s in ipairs({-1,1}) do
    local function strip(a,b,z1,z2)
        land(math.min(s*a,s*b),math.max(s*a,s*b),z1,z2)
    end
    strip(40,168,-752,-464)
    strip(200,384,-752,-464)
    strip(384,464,-720,-512)
    strip(464,504,-700,-532)
    strip(504,536,-672,-560)
    strip(536,552,-648,-584)
end
P.bridges={{-184,-616},{184,-616}}
P.shops={{"VoltMarketShop","BR_ARC_002_INTERIOR_R04_LAYOUT",-104,-520,0},
    {"VoltExchangeShop","BR_ARC_001_R05_INTERIOR",104,-520,0}}
P.trees={{-150,-480},{150,-480},{-220,-480},{220,-480},{-350,-700},{350,-700},{-148,-728},{148,-728}}
function P.contains(x,z,margin)
    margin=margin or 0
    for _,r in ipairs(P.land) do
        if x>=r[1]-margin and x<=r[2]+margin and z>=r[3]-margin and z<=r[4]+margin then return true end
    end
    return false
end
return table.freeze(P)
