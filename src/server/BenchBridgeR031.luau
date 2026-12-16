-- Server-only bridge to prepare validated physics events for the Stage03 domain.
-- No active binding or scene creation: caller must register calibrated real sensors and
-- supply an engine probe confirming cube ownership, bounds, contact and effect state.
local B={}
function B.new(session,plans,probe,refresh,clock)
    assert(type(plans)=="table" and type(probe)=="function" and type(refresh)=="function" and type(clock)=="function")
    local seq,active={},{}
    local C={}
    local function inspect(player,ctx,sensor)
        local e=probe(player,ctx,sensor)
        if type(e)~="table" or e.verified~=true or e.guard~=true or e.inside~=true or e.serverOwned~=true or e.owner~=tostring(player.UserId) or e.station~=ctx.station or e.cube~=ctx.cube or e.activationToken~=ctx.activationToken or e.recipe~=ctx.recipe then return nil end
        return e
    end
    function C.cancel(player)
        local id=tostring(player.UserId);local a=active[id]
        if not a then return false end
        active[id]=nil;session.cancelAttempt(player,a.attempt);refresh(player);return true
    end
    function C.begin(player,quest,ctx)
        local id=tostring(player.UserId);local plan=plans[quest]
        if not plan or type(ctx)~="table" or not plan.recipes[ctx.recipe] or active[id] then return false end
        local e=inspect(player,ctx,nil);if not e or e.activated~=true then return false end
        seq[id]=(seq[id] or 0)+1;local attempt=id..":"..seq[id]
        local now=clock()
        local ok=session.beginAttempt(player,{owner=id,quest=quest,station=ctx.stationId,cube=ctx.cubeId,recipe=ctx.recipe,attempt=attempt,sequence=seq[id],now=now,effectUntil=e.effectUntil,round=plan.round,trusted=true,guard=true,inside=true,serverOwned=true,activated=true})
        if not ok then return false end
        active[id]={ctx=ctx,quest=quest,attempt=attempt,deadline=now+plan.seconds,events=0};refresh(player);return true
    end
    function C.contact(player,ctx,sensor)
        local id=tostring(player.UserId);local a=active[id]
        if not a or a.ctx~=ctx then return false end
        if clock()>a.deadline then C.cancel(player);return false end
        local plan=plans[a.quest]
        local sid=plan.parts[sensor] -- exact registered Instance; never caller-supplied ID
        if not sid then return false end
        local e=inspect(player,ctx,sensor)
        if not e or e.contact~=true then return false end
        a.events=a.events+1
        local ok,result=session.hitAttempt(player,{owner=id,station=ctx.stationId,cube=ctx.cubeId,attempt=a.attempt,recipe=ctx.recipe,event=a.attempt..":"..a.events,now=clock(),kind="sensor",sensor=sid,trusted=true,guard=true,inside=true,serverOwned=true,effectActive=e.effectActive,moving=e.moving,speed=e.speed,routeComplete=e.routeComplete})
        if result=="complete" or result=="expired" or result=="sequence" or result=="effect_expired" or result=="target_not_moving" or result=="speed" or result=="route" or result=="event_cap" or result=="no_attempt" then active[id]=nil end
        refresh(player);return ok,result
    end
    function C.expire(player)
        local a=active[tostring(player.UserId)];if a and clock()>a.deadline then return C.cancel(player) end;return false
    end
    return C
end
return table.freeze(B)
