-- Generated from the approved R03 CSV; do not edit rewards here manually.
-- CSV SHA256 68157003a556087969159ab4250615ebac12d02fd0414ec04642c24d2d518c72
local C={}
local order={
    {id="first_discovery",name="First Extraction",wave="A1",xp=20,rc=5,target=1,objective="Discover a property at a core.",legacy=true},
    {id="first_activation",name="First Experiment",wave="A1",xp=40,rc=10,target=1,objective="Activate your cube with a discovered property.",legacy=true},
    {id="explore_beacon",name="Lab Discovery",wave="A1",xp=35,rc=10,target=1,objective="Investigate the laboratory terminal.",legacy=true},
    {id="first_recipe",name="Breaking the Rules",wave="A1",xp=50,rc=15,target=1,objective="Register a combination of two properties.",legacy=true},
    {id="combined_activation",name="Reality Breaker",wave="A1",xp=60,rc=20,target=1,objective="Activate a valid combination.",legacy=true},
    {id="story_welcome",name="Welcome to Volt City",wave="A3",xp=25,rc=5,target=2,objective="Visit the plaza and laboratory entrance.",legacy=false},
    {id="story_signal",name="Strange Signal",wave="A3",xp=30,rc=8,target=2,objective="Investigate two distinct beacons.",legacy=false},
    {id="story_research",name="Research Assistant",wave="A1",xp=40,rc=10,target=3,objective="Activate three distinct canonical experiments.",legacy=false},
    {id="explore_sector",name="Beyond Sector Zero",wave="A3",xp=25,rc=6,target=3,objective="Visit three points of interest.",legacy=false,historical="a03_explorer"},
    {id="explore_market",name="City Lights",wave="A3",xp=20,rc=5,target=2,objective="Enter two accessible shops.",legacy=false},
    {id="explore_plaza",name="Crystal Landmark",wave="A3",xp=15,rc=4,target=1,objective="Visit the plaza monument.",legacy=false},
    {id="science_elastic",name="Elasticity Lab",wave="A3",xp=30,rc=8,target=1,objective="Activate Elasticity and hit its target.",legacy=false},
    {id="science_antigravity",name="Gravity Lab",wave="A3",xp=30,rc=8,target=1,objective="Activate Antigravity and hit its target.",legacy=false,historical="a03_gravity"},
    {id="science_propulsion",name="Momentum Lab",wave="A3",xp=30,rc=8,target=1,objective="Activate Propulsion and hit its target.",legacy=false,historical="a03_propulsion"},
    {id="science_recipes",name="Formula Collector",wave="A1",xp=45,rc=12,target=3,objective="Register all three canonical recipes.",legacy=false},
    {id="crystal_hunter",name="Anomaly Hunter",wave="A2",xp=25,rc=6,target=3,objective="Collect from three different crystal points.",legacy=false},
    {id="crystal_spectrum",name="Crystal Spectrum",wave="A2",xp=35,rc=10,target=2,objective="Collect two distinct rarities.",legacy=false},
    {id="crystal_rare",name="Rare Discovery",wave="A2",xp=30,rc=8,target=1,objective="Find a Rare crystal (optional).",legacy=false},
    {id="crystal_epic",name="Epic Resonance",wave="A2",xp=50,rc=15,target=1,objective="Find an Epic crystal (optional).",legacy=false},
    {id="trial_training",name="Impact Training",wave="A3",xp=30,rc=8,target=3,objective="Complete three distinct environmental training impacts.",legacy=false},
    {id="brq_047",name="Bounce Bank",wave="A3",xp=35,rc=9,target=3,objective="Hit two distinct deflectors, then the receiver.",legacy=false},
    {id="brq_048",name="Zero Gravity Delivery",wave="A3",xp=40,rc=10,target=1,objective="Deliver an Antigravity cube before its effect expires.",legacy=false},
    {id="brq_049",name="Newton's Revenge",wave="A3",xp=45,rc=12,target=1,objective="Hit the moving target with Propulsion within the round limit.",legacy=false},
    {id="brq_050",name="Chain Reaction",wave="A3",xp=45,rc=12,target=3,objective="Hit three sensors in order in one experiment.",legacy=false},
    {id="brq_051",name="The Gentle Landing",wave="A3",xp=40,rc=10,target=1,objective="Reach the landing platform below the calibrated speed.",legacy=false},
    {id="brq_052",name="Perfect Ricochet",wave="A3",xp=55,rc=14,target=3,objective="Ricochet off two panels, then hit the receiver.",legacy=false},
    {id="brq_065",name="Prism Census",wave="A2",xp=30,rc=8,target=4,objective="Collect from four distinct crystal points.",legacy=false},
    {id="brq_066",name="Crystal Curator",wave="A3",xp=35,rc=9,target=3,objective="Display three owned crystal species; no consumption.",legacy=false},
    {id="brq_077",name="Three in a Row",wave="A3",xp=45,rc=12,target=3,objective="Hit three consecutive targets in the same attempt.",legacy=false},
    {id="brq_078",name="No Wasted Motion",wave="A3",xp=45,rc=12,target=1,objective="Finish the course within the activation limit.",legacy=false},
}
local byId={}
for _,q in ipairs(order) do
    assert(not byId[q.id],"Duplicate mission")
    byId[q.id]=q
    if table.freeze then table.freeze(q) end
end
if table.freeze then table.freeze(order);table.freeze(byId) end
C.order=order
C.byId=byId
C.historical={a03_extract="Legacy extraction; original first_discovery remains independent and unchanged.",a03_explorer="Overlaps explore_sector; no second RC/XP grant after new proof.",a03_gravity="Overlaps science_antigravity; no second grant after target proof.",a03_propulsion="Overlaps science_propulsion; no second grant after target proof.",a03_duel="Historical PvP award only; no A mission or reactivation.",a03_secret="Historical single anomaly; not equivalent to two distinct beacons."}
if table.freeze then table.freeze(C.historical);table.freeze(C) end
return C
