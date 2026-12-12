-- Pure server policy; no Roblox engine or client state.
local Rules = {}
Rules.CENTER_X = 200
Rules.CENTER_Z = 0
Rules.TOP_Y = 10
Rules.HALF = 20
Rules.ROUND_SECONDS = 90
Rules.MAX_ROUNDS = 3
Rules.WIN_POINTS = 2
Rules.SPAWN_GRACE = 3
Rules.INTERMISSION = 2
Rules.ATTACK_COOLDOWN = 1.6
Rules.HIT_IMMUNITY = 2
Rules.REQUEST_INTERVAL = 0.2
Rules.ATTACK_RANGE = 15
Rules.QUEUE_RANGE = 10
Rules.KIT = table.freeze({"Elasticity","Antigravity","Propulsion","Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"})
function Rules.finite(n)
    return type(n) == "number" and n == n and n > -math.huge and n < math.huge
end
function Rules.onRing(x,y,z)
    return Rules.finite(x) and Rules.finite(y) and Rules.finite(z)
        and math.abs(x-Rules.CENTER_X) <= Rules.HALF and math.abs(z-Rules.CENTER_Z) <= Rules.HALF
        and y >= Rules.TOP_Y-3 and y <= Rules.TOP_Y+45
end
function Rules.nearRing(x,y,z)
    return Rules.finite(x) and Rules.finite(y) and Rules.finite(z)
        and math.abs(x-Rules.CENTER_X) <= Rules.HALF+12 and math.abs(z-Rules.CENTER_Z) <= Rules.HALF+12
        and y >= -10 and y <= Rules.TOP_Y+60
end
function Rules.action(action)
    return type(action) == "string" and (action == "attack" or action == "cycle" or action == "leave")
end
function Rules.canAttack(now, phase, attackReady, victimReady, attackerDown, victimDown, distance, attackerInside, victimInside)
    if phase ~= "round" or not attackerInside or not victimInside then return false, "outside" end
    if not Rules.finite(now) or not Rules.finite(attackReady) or not Rules.finite(victimReady)
        or not Rules.finite(distance) or distance < 0 then return false, "invalid" end
    if attackerDown or victimDown or now < victimReady then return false, "protected" end
    if now < attackReady then return false, "cooldown" end
    if distance > Rules.ATTACK_RANGE then return false, "range" end
    return true
end
-- Evaluate both contestants in the same tick; simultaneous exits are a draw.
function Rules.roundResult(aInside,bInside,expired)
    if not aInside and not bInside then return "draw" end
    if not aInside then return "b" end
    if not bInside then return "a" end
    if expired then return "draw" end
    return nil
end
function Rules.advance(round,a,b,result)
    if result=="a" then a=a+1 elseif result=="b" then b=b+1 elseif result~="draw" then return nil end
    local done = a>=Rules.WIN_POINTS or b>=Rules.WIN_POINTS or round>=Rules.MAX_ROUNDS
    local winner = nil
    if done then winner = a>b and "a" or (b>a and "b" or "draw") end
    return {a=a,b=b,done=done,winner=winner,nextRound=round+1}
end
function Rules.nextKit(index)
    return index % #Rules.KIT + 1
end
return table.freeze(Rules)
