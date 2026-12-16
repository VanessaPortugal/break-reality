-- STAGE03: pure, SERVER-ONLY contracts. Nothing binds world geometry here.
-- Adapters must establish ownership, guard, actual registered part/volume and LOS.
-- No client message or attribute is evidence. Config is supplied by trusted server code.
local M={}
local attemptGoal={science_elastic=1,science_antigravity=1,science_propulsion=1,brq_047=3,brq_048=1,brq_049=1,brq_050=3,brq_051=1,brq_052=3,brq_077=3,brq_078=1}
local requiredProperty={science_elastic="Elasticity",science_antigravity="Antigravity",science_propulsion="Propulsion",brq_048="Antigravity",brq_049="Propulsion"}
local recipes={Elasticity=true,Antigravity=true,Propulsion=true,["Antigravity+Elasticity"]=true,["Antigravity+Propulsion"]=true,["Elasticity+Propulsion"]=true}
local mapGoals={signal={"story_signal",2},poi={"explore_sector",3},shop={"explore_market",2},landmark={"explore_plaza",1},training={"trial_training",3}}
local function token(x) return type(x)=="string" and #x>0 and #x<=96 and x:match("^[%w_:%-]+$")~=nil end
local function number(x) return type(x)=="number" and x==x and x>=0 and x<9007199254740991 end
local function integer(x) return number(x) and x%1==0 end
local function count(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
local function copy(t) local n={};for k,v in pairs(t) do n[k]=type(v)=="table" and copy(v) or v end;return n end
local function keys(t,allowed) if type(t)~="table" then return false end;for k in pairs(t) do if not allowed[k] then return false end end;return true end
local function hasProperty(recipe,prop)
    return recipes[recipe]==true and (not prop or recipe==prop or recipe:match("^"..prop.."%+")~=nil or recipe:match("%+"..prop.."$")~=nil)
end
local function distinctList(list,n)
    if type(list)~="table" or #list~=n or count(list)~=n then return false end
    local seen={}
    for i=1,n do local v=list[i];if not token(v) or seen[v] then return false end;seen[v]=true end
    return true
end
function M.newFacts()
    return {visits={},signal={},poi={},shop={},landmark={},training={},attempts={},display={}}
end
-- Exactly bounded, structurally reconcilable facts; no free-form reward IDs.
function M.validFacts(f)
    if not keys(f,{visits=true,signal=true,poi=true,shop=true,landmark=true,training=true,attempts=true,display=true}) then return false end
    if not keys(f.visits,{plaza=true,lab=true}) then return false end
    for _,v in pairs(f.visits) do if not token(v) then return false end end
    if f.visits.plaza and f.visits.plaza==f.visits.lab then return false end
    for kind,g in pairs(mapGoals) do
        if type(f[kind])~="table" or count(f[kind])>g[2] then return false end
        for id,v in pairs(f[kind]) do if not token(id) or v~=true then return false end end
    end
    if type(f.attempts)~="table" then return false end
    local used={}
    for id,r in pairs(f.attempts) do
        local n=attemptGoal[id]
        if not n or not keys(r,{id=true,recipe=true,sensors=true,activations=true}) or not token(r.id) or used[r.id] or not recipes[r.recipe] or not hasProperty(r.recipe,requiredProperty[id]) or not distinctList(r.sensors,n) or not integer(r.activations) or r.activations<1 or r.activations>32 then return false end
        used[r.id]=true
    end
    if type(f.display)~="table" or (count(f.display)~=0 and count(f.display)~=3) then return false end
    local specimens={}
    for species,t in pairs(f.display) do if not token(species) or not token(t) or specimens[t] then return false end;specimens[t]=true end
    return true
end
function M.progress(f,id)
    if id=="story_welcome" then return count(f.visits) end
    for kind,g in pairs(mapGoals) do if id==g[1] then return count(f[kind]) end end
    if id=="brq_066" then return count(f.display) end
    if attemptGoal[id] then return f.attempts[id] and attemptGoal[id] or 0 end
    return 0
end
-- The configuration is an explicit server-reviewed allowlist, empty in Stage03 runtime.
-- No default anchor names, coordinates, thresholds or scene placeholders.
function M.new(config)
    assert(type(config)=="table" and type(config.anchors)=="table" and type(config.plans)=="table","Missing server config")
    local cfg=copy(config);local enabled={}
    for kind,ids in pairs(cfg.anchors) do
        assert(kind=="plaza" or kind=="lab" or mapGoals[kind],"Unknown anchor kind")
        assert(type(ids)=="table","Bad anchor registry")
        for id,v in pairs(ids) do assert(token(id) and v==true,"Bad anchor ID") end
    end
    local function n(kind) return count(cfg.anchors[kind] or {}) end
    if n("plaza")==1 and n("lab")==1 and next(cfg.anchors.plaza)~=next(cfg.anchors.lab) then enabled.story_welcome=true end
    for kind,g in pairs(mapGoals) do if n(kind)>=g[2] then enabled[g[1]]=true end end
    for id,p in pairs(cfg.plans) do
        assert(attemptGoal[id] and type(p)=="table" and distinctList(p.sensors,attemptGoal[id]),"Invalid attempt plan "..tostring(id))
        assert(number(p.seconds) and p.seconds>0 and p.seconds<=120 and integer(p.maxActivations) and p.maxActivations>=1 and p.maxActivations<=32,"Uncalibrated time/activation limit")
        assert(type(p.recipes)=="table" and next(p.recipes)~=nil,"Missing recipe allowlist")
        for k,v in pairs(p.recipes) do assert(recipes[k] and v==true and hasProperty(k,requiredProperty[id]),"Invalid plan recipe") end
        if id=="brq_051" then assert(number(p.maxSpeed) and p.maxSpeed>0,"Uncalibrated landing speed") end
        if id=="brq_049" then assert(integer(p.maxAttempts) and p.maxAttempts>=1 and p.maxAttempts<=10 and token(p.round),"Uncalibrated round limit") end
        enabled[id]=true
    end
    -- A3 species catalogue is a distinct approved list, NOT the three random rarities.
    if cfg.species then
        assert(type(cfg.species)=="table","Bad species catalog")
        for id,v in pairs(cfg.species) do assert(token(id) and v==true,"Bad species") end
        if count(cfg.species)>=3 then enabled.brq_066=true end
    end
    local active,roundCounts,lastSequence={}, {}, {}
    -- No reward function in controller: it mutates bounded facts only on a valid observed event.
    local C={}
    function C.enabled(id) return enabled[id]==true end
    function C.observe(f,event)
        if type(event)~="table" or event.trusted~=true or event.guard~=true or event.inside~=true or not token(event.id) or not token(event.owner) then return false end
        local kind=event.kind
        if type(kind)~="string" or not (cfg.anchors[kind] and cfg.anchors[kind][event.id]) then return false end
        if kind=="plaza" or kind=="lab" then
            if not enabled.story_welcome or f.visits[kind] then return false end
            f.visits[kind]=event.id;return true
        end
        local g=mapGoals[kind];if not g or not enabled[g[1]] or f[kind][event.id] or count(f[kind])>=g[2] then return false end
        if kind=="signal" and event.lineOfSight~=true then return false end
        if kind=="training" and event.environmentalImpact~=true then return false end
        f[kind][event.id]=true;return true
    end
    local function intact(a,e)
        return e.trusted==true and e.guard==true and e.serverOwned==true and e.inside==true and e.owner==a.owner and e.station==a.station and e.cube==a.cube and e.attempt==a.id and number(e.now) and e.now>=a.last and e.now<=a.deadline and e.recipe==a.recipe
    end
    local function finish(a)
        active[a.owner]=nil
    end
    function C.begin(f,e)
        if type(e)~="table" or not token(e.owner) or not token(e.station) or not token(e.cube) or not token(e.attempt) or not number(e.now) or not integer(e.sequence) or e.sequence<1 or e.attempt~=e.owner..":"..tostring(e.sequence) or not cfg.plans[e.quest] then return false,"invalid" end
        local p=cfg.plans[e.quest]
        if e.trusted~=true or e.guard~=true or e.inside~=true or e.serverOwned~=true or e.activated~=true or not p.recipes[e.recipe] or f.attempts[e.quest] or active[e.owner] or e.sequence<=(lastSequence[e.owner] or 0) then return false,"blocked" end
        for _,a in pairs(active) do if a.station==e.station or a.cube==e.cube or a.id==e.attempt then return false,"occupied" end end
        -- Effect expiry comes from authoritative effect state, not from client or desired duration.
        if requiredProperty[e.quest] and (not number(e.effectUntil) or e.effectUntil<=e.now) then return false,"effect" end
        if e.quest=="brq_049" then
            if e.round~=p.round then return false,"round" end
            local n=roundCounts[e.owner] or 0;if n>=p.maxAttempts then return false,"attempt_limit" end;roundCounts[e.owner]=n+1
        end
        lastSequence[e.owner]=e.sequence
        active[e.owner]={owner=e.owner,station=e.station,cube=e.cube,id=e.attempt,quest=e.quest,recipe=e.recipe,last=e.now,deadline=e.now+p.seconds,effectUntil=e.effectUntil,step=0,activations=1,tokens={},sensors={}}
        return true
    end
    function C.cancel(owner,attempt)
        local a=active[owner];if not a or a.id~=attempt then return false end;finish(a);return true
    end
    function C.expire(now)
        if not number(now) then return end
        for _,a in pairs(active) do if now>a.deadline then finish(a) end end
    end
    function C.hit(f,e)
        if type(e)~="table" or not token(e.owner) or not token(e.event) then return false,"invalid" end
        local a=active[e.owner];if not a then return false,"no_attempt" end
        if not intact(a,e) then
            -- Foreign/stale/forged events never cancel someone else's valid attempt.
            if e.attempt==a.id and e.station==a.station and e.cube==a.cube and e.trusted==true and number(e.now) and e.now>a.deadline then finish(a);return false,"expired" end
            return false,"foreign_or_invalid"
        end
        if a.tokens[e.event] then return false,"duplicate" end
        if count(a.tokens)>=64 then finish(a);return false,"event_cap" end
        a.tokens[e.event]=true;a.last=e.now
        local p=cfg.plans[a.quest]
        if e.kind=="activation" then
            if e.activated~=true then return false,"not_activated" end
            a.activations=a.activations+1
            if a.activations>p.maxActivations then finish(a);return false,"activation_limit" end
            return true,"progress"
        end
        if e.kind=="sensor" then for _,id in ipairs(a.sensors) do if e.sensor==id then return false,"duplicate_sensor" end end end
        local expected=e.sensor==p.sensors[a.step+1]
        if (a.quest=="brq_047" or a.quest=="brq_052") and a.step<2 then
            expected=(e.sensor==p.sensors[1] or e.sensor==p.sensors[2]) and e.sensor~=a.sensors[1]
        end
        if e.kind~="sensor" or not expected then finish(a);return false,"sequence" end
        if a.quest=="brq_078" and e.routeComplete~=true then finish(a);return false,"route" end
        if requiredProperty[a.quest] and (e.now>a.effectUntil or e.effectActive~=true) then finish(a);return false,"effect_expired" end
        if a.quest=="brq_049" and e.moving~=true then finish(a);return false,"target_not_moving" end
        if a.quest=="brq_051" and (not number(e.speed) or e.speed>p.maxSpeed) then finish(a);return false,"speed" end
        a.step=a.step+1;table.insert(a.sensors,e.sensor)
        if a.step==#p.sensors then
            if f.attempts[a.quest] then finish(a);return false,"completed" end
            -- A server-issued attempt ID may conclude only one mission.
            for _,receipt in pairs(f.attempts) do if receipt.id==a.id then finish(a);return false,"reused_attempt" end end
            f.attempts[a.quest]={id=a.id,recipe=a.recipe,sensors=copy(a.sensors),activations=a.activations}
            finish(a);return true,"complete"
        end
        return true,"progress"
    end
    function C.partial(owner,id) local a=active[owner];return a and a.quest==id and a.step or 0 end
    function C.display(f,specimens,owns)
        if not enabled.brq_066 or count(f.display)>0 or type(specimens)~="table" or count(specimens)~=3 or type(owns)~="function" then return false end
        local selected={};for species,id in pairs(specimens) do if not cfg.species[species] or not token(id) or selected[id] or not owns(species,id) then return false end;selected[id]=true end
        f.display=copy(specimens);return true
    end
    return C
end
M.attemptGoal=attemptGoal
M.recipes=recipes
M.token=token
M.count=count
return M
