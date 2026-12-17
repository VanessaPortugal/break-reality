-- Stage 04B3 QA3: compact urban layout; visual candidate, not artistic approval.
local P={}
-- Inner banks and compact outer banks. Broad street and two 32-stud canal slots stay clear.
P.land={{-168,-40,-752,-464},{40,168,-752,-464},
    {-288,-200,-736,-464},{200,288,-736,-464}}
-- Bridge at z=-616 is the existing B2 deck; no water floor traversability.
P.bridges={{-184,-616},{184,-616}}
-- Facade-to-facade 80 stud avenue is B2; buildings flank instead of blocking it.
P.buildings={
    {"MarketWest","BR_ARC_002_INTERIOR_R04_LAYOUT",-68,-524,90},
    {"MarketEast","BR_ARC_002_INTERIOR_R04_LAYOUT",68,-524,-90},
    {"ExchangeWest","BR_ARC_002_INTERIOR_R04_LAYOUT",-126,-524,0},
    {"ExchangeEast","BR_ARC_002_INTERIOR_R04_LAYOUT",126,-524,0},
    {"HarborCentre","BR_ARC_001_R05_INTERIOR",80,-708,-90},
    {"CivicGarden","BR_MON_001",-80,-708,0},
    {"ResearchKiosk","BR_SCI_009",-122,-706,0},
}
P.trees={{-145,-546},{145,-546},{-122,-681},{122,-681},
    {-248,-500},{248,-500},{-248,-700},{248,-700}}
P.lamps={{-54,-490},{54,-490},{-54,-690},{54,-690}}
-- QA-only ground for the original core is visual, not a new traversable floor.
P.coreGround={{0,-88,448,368},{16,-368,144,192}}
function P.contains(x,z,margin)
    margin=margin or 0
    for _,r in ipairs(P.land) do
        if x>=r[1]-margin and x<=r[2]+margin and z>=r[3]-margin and z<=r[4]+margin then return true end
    end
    return false
end
return table.freeze(P)
