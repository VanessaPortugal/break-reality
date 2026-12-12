-- Session-scoped duel intents, no client target or score.
local D={}
function D.intent(action,ticket,expected,extra)
    return extra==0 and type(ticket)=="number" and ticket==expected and ticket>0
        and (action=="leave" or action=="cycle" or action=="attack")
end
function D.ready(a,b,now,deadline)
    if now>=deadline then return "cancel" end
    if not a or not b then return "wait" end
    return "start"
end
function D.outcome(a,b,expired)
    if not a and not b then return "draw" end
    if not a then return "b" end
    if not b then return "a" end
    if expired then return "draw" end
    return nil
end
return table.freeze(D)
