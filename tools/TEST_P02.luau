-- Command Bar (Edit mode, after installing P02): tests pure recipe rules.
-- This does NOT test physics, networking, prompts or UI.
local shared = game:GetService("ReplicatedStorage"):WaitForChild("BreakReality")
local C = require(shared:WaitForChild("Combinations"))
local ids = {"Elasticity", "Antigravity", "Propulsion"}
local checks = 0
local function check(condition, message)
    assert(condition, message)
    checks += 1
end

check(C.MAX_PROPERTIES == 2, "slot limit")
for _, id in ipairs(ids) do
    local empty = {}
    local one = C.add(empty, id)
    check(one ~= nil and #one == 1 and one[1] == id and #empty == 0, "single " .. id)
    check(C.resolve(one) ~= nil, "single recipe " .. id)
    local duplicate, reason = C.add(one, id)
    check(duplicate == nil and reason == "duplicate" and #one == 1, "duplicate " .. id)
end
local pairsToTest = {
    {"Elasticity", "Antigravity", "Salto flutuante", true, true},
    {"Elasticity", "Propulsion", "Ricochete", true, false},
    {"Antigravity", "Propulsion", "Voo curto", false, true},
}
for _, pair in ipairs(pairsToTest) do
    local first = C.add({}, pair[1])
    local two = C.add(first, pair[2])
    local reversed = C.add(C.add({}, pair[2]), pair[1])
    local a, b = C.resolve(two), C.resolve(reversed)
    check(#first == 1 and #two == 2, "immutable append")
    check(a ~= nil and a == b and a.label == pair[3], "order and name")
    check(a.elastic == pair[4] and (a.gravityDuration > 0) == pair[5], "effect flags")
    check(a.up >= 0 and a.forward >= 0 and a.up^2 + a.forward^2 <= 90^2, "velocity budget")
    check(a.gravityDuration <= 2.5, "duration budget")
    for _, id in ipairs(ids) do
        if id ~= pair[1] and id ~= pair[2] then
            local third, reason = C.add(two, id)
            check(third == nil and reason == "full" and #two == 2, "third rejected")
        end
    end
    local repeated, reason = C.add(two, pair[1])
    check(repeated == nil and reason == "duplicate", "pair duplicate rejected")
end
check(C.resolve({}) == nil, "empty recipe")
check(C.resolve({"Elasticity", "Elasticity"}) == nil, "invalid duplicate recipe")
check(C.resolve(ids) == nil, "invalid triple recipe")
check(C.resolve({"unknown"}) == nil, "unknown recipe")
local invalid, reason = C.add({}, "unknown")
check(invalid == nil and reason == "invalid", "unknown add")
check(C.add({}, 1) == nil, "wrong type")
print("P02 recipe checks passed: " .. checks .. " (no physics or multiplayer tested)")
