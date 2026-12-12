-- Pure numeric policy, usable with Roblox or a standalone Lua test.
local Rules = {}
Rules.MAX_ACTIVE = 8
Rules.MAX_LINEAR = 55
Rules.MAX_ANGULAR = 14
Rules.MAX_IMPULSE = 12000
Rules.MAX_MASS = 500
Rules.DURATION = 1.6
Rules.IMMUNITY = 2
Rules.SPAWN_GRACE = 3
Rules.REQUEST_INTERVAL = 0.25
Rules.RANGE = 9
function Rules.finite(n)
    return type(n) == "number" and n == n and n > -math.huge and n < math.huge
end
function Rules.inZone(x, y, z)
    return Rules.finite(x) and Rules.finite(y) and Rules.finite(z)
        and math.abs(x) <= 38 and y >= -2 and y <= 35 and z >= 96 and z <= 155
end
function Rules.canImpact(now, nextHit, active, count, safe)
    if not Rules.finite(now) or not Rules.finite(nextHit) or not Rules.finite(count) or count < 0 then return false, "invalid" end
    if safe then return false, "safe" end
    if active then return false, "active" end
    if now < nextHit then return false, "immune" end
    if count >= Rules.MAX_ACTIVE then return false, "capacity" end
    return true
end
-- Convert existing cube recipes into conservative one-shot avatar impacts.
-- No sustained anti-gravity force on avatars; lift is a bounded upward impulse.
function Rules.profile(recipe)
    if type(recipe) ~= "table" or not Rules.finite(recipe.up) or not Rules.finite(recipe.forward)
        or not Rules.finite(recipe.gravityDuration) or recipe.up < 0 or recipe.forward < 0
        or recipe.gravityDuration < 0 or type(recipe.elastic) ~= "boolean" then return nil end
    local up = math.clamp(recipe.up * 0.48 + (recipe.gravityDuration > 0 and 14 or 0), 8, 30)
    local forward = math.clamp(10 + recipe.forward * 0.58, 10, 38)
    local magnitude = math.sqrt(up * up + forward * forward)
    if magnitude > Rules.MAX_LINEAR then
        local factor = Rules.MAX_LINEAR / magnitude
        up, forward = up * factor, forward * factor
    end
    return {up = up, forward = forward, elastic = recipe.elastic,
        duration = math.min(Rules.DURATION + (recipe.gravityDuration > 0 and 0.4 or 0), 2)}
end
function Rules.impulseScale(mass, speed)
    if not Rules.finite(mass) or not Rules.finite(speed) or mass <= 0 or mass > Rules.MAX_MASS or speed < 0 then return nil end
    if speed == 0 then return 0 end
    return math.min(1, Rules.MAX_IMPULSE / (mass * speed), Rules.MAX_LINEAR / speed)
end
return table.freeze(Rules)
