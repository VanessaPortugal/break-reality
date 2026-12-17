-- Recovery after QA3/QA4. Coordinates in studs, all new structures kept south
-- of the approved district. No architectural stand-ins or replacement meshes.
local P={}
P.land={
    {-168,-40,-752,-464},{40,168,-752,-464},
    {-384,-200,-744,-464},{200,384,-744,-464},
    {-464,-384,-716,-496},{384,464,-716,-496},
    {-504,-464,-688,-520},{464,504,-688,-520},
    {-536,-504,-656,-548},{504,536,-656,-548},
}
-- Adjacent, disjoint 4-stud voxel rectangles; water surface at 8, floor at 11.9.
P.water={
    {-200,-168,-768,-464},{168,200,-768,-464},
    {-168,168,-768,-752},
    {-384,-200,-768,-744},{200,384,-768,-744},
    {-464,-384,-768,-716},{384,464,-768,-716},
    {-464,-384,-496,-464},{384,464,-496,-464},
    {-504,-464,-768,-688},{464,504,-768,-688},
    {-504,-464,-520,-464},{464,504,-520,-464},
    {-536,-504,-768,-656},{504,536,-768,-656},
    {-536,-504,-548,-464},{504,536,-548,-464},
    {-768,-536,-768,-464},{536,768,-768,-464},
}
P.hideTerrain={1,5,6,9,10,13}
P.coreGround={{0,-232,768,464},{0,-608,80,288}}
P.buildings={
    {"VoltMarketWest","BR_ARC_002_INTERIOR_R04_LAYOUT",-98,-538,180},
    {"VoltMarketEast","BR_ARC_002_INTERIOR_R04_LAYOUT",98,-538,180},
    {"VoltHarborWest","BR_ARC_002_INTERIOR_R04_LAYOUT",-304,-650,0},
    {"VoltHarborEast","BR_ARC_002_INTERIOR_R04_LAYOUT",304,-550,180},
    {"VoltCivicWest","BR_MON_001",-104,-710,0},
    {"VoltResearchEast","BR_SCI_009",105,-712,0},
    {"ApexMonument","BR_MON_002",432,-616,0},
    {"ApexWestGarden","BR_MON_001",-432,-616,0},
    {"ApexEnergy","BR_ENR_005",432,-672,0},
}
-- Northern and southern residential-compatible LAND only; no unapproved houses.
P.residentialLots={{-304,-550},{304,-690},{-135,-511},{135,-511}}
P.trees={{-125,-540},{125,-540},{-275,-520},{275,-520},
    {-275,-696},{275,-696},
    {-480,-648},{480,-648}}
P.lamps={{-54,-516},{54,-516},{-54,-706},{54,-706}}
P.benches={{-410,-570}}
P.flowers={{410,-652}}
P.roads={{-280,-616},{-312,-616},{-344,-616},{-376,-616},
    {280,-616},{312,-616},{344,-616},{376,-616}}
-- Pedestrian approaches provide a continuous route from the approved B2 plazas
-- to commercial interiors and landmarks. No overlaps with authored sidewalks.
P.paths={{-98,-555,20,14},{98,-555,20,14},
    {-304,-639.5,20,3},{304,-577,20,34},
    {-104,-684,16,28},{105,-686,16,32},
    {-408,-616,32,24},{408,-616,32,24}}
function P.contains(x,z,margin)
    margin=margin or 0
    for _,r in ipairs(P.land) do
        if x>=r[1]-margin and x<=r[2]+margin and z>=r[3]-margin and z<=r[4]+margin then return true end
    end
    return false
end
return table.freeze(P)
