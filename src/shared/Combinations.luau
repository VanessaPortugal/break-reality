-- P02: canonical, order-independent recipes; no mutable player state here.
local Properties = require(script.Parent:WaitForChild("Properties"))
local Combinations = {}
Combinations.MAX_PROPERTIES = 2

local function recipe(label, up, forward, gravityDuration, elastic, color)
    return table.freeze({
        label = label, up = up, forward = forward,
        gravityDuration = gravityDuration, elastic = elastic, color = color,
    })
end
local recipes = table.freeze({
    Elasticity = recipe(Properties.Elasticity.label, 60, 0, 0, true, Properties.Elasticity.color),
    Antigravity = recipe(Properties.Antigravity.label, 10, 0, Properties.Antigravity.duration, false, Properties.Antigravity.color),
    Propulsion = recipe(Properties.Propulsion.label, 12, Properties.Propulsion.speed, 0, false, Properties.Propulsion.color),
    ["Antigravity+Elasticity"] = recipe("Salto flutuante", 12, 0, 1.6, true, Color3.fromRGB(119, 145, 255)),
    ["Elasticity+Propulsion"] = recipe("Ricochete", 48, 32, 0, true, Color3.fromRGB(255, 112, 155)),
    ["Antigravity+Propulsion"] = recipe("Voo curto", 11, 18, 1.8, false, Color3.fromRGB(111, 222, 173)),
})
Combinations.recipes = recipes

function Combinations.key(ids)
    if type(ids) ~= "table" or #ids < 1 or #ids > Combinations.MAX_PROPERTIES then
        return nil
    end
    local first = ids[1]
    if type(first) ~= "string" or not Properties[first] then return nil end
    if #ids == 1 then return first end
    local second = ids[2]
    if type(second) ~= "string" or not Properties[second] or first == second then return nil end
    if first > second then first, second = second, first end
    return first .. "+" .. second
end

function Combinations.resolve(ids)
    local key = Combinations.key(ids)
    if not key then return nil end
    return recipes[key]
end

-- Returns a fresh list on success; original list never changes on failure.
function Combinations.add(ids, id)
    if type(ids) ~= "table" or type(id) ~= "string" or not Properties[id] then
        return nil, "invalid"
    end
    if #ids > 0 and not Combinations.resolve(ids) then return nil, "invalid" end
    if table.find(ids, id) then return nil, "duplicate" end
    if #ids >= Combinations.MAX_PROPERTIES then return nil, "full" end
    local nextIds = table.clone(ids)
    table.insert(nextIds, id)
    if not Combinations.resolve(nextIds) then return nil, "incompatible" end
    return nextIds
end

function Combinations.labels(ids)
    local labels = {}
    for _, id in ipairs(ids) do
        local def = Properties[id]
        if def then table.insert(labels, def.label) end
    end
    return table.concat(labels, " + ")
end

return table.freeze(Combinations)
