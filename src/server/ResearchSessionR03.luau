-- In-memory session overlay. No new persistence writes; old v1 storage intact.
local D=require(script.Parent:WaitForChild("ResearchDomainR03"))
local Events=require(script.Parent:WaitForChild("MissionEventsR03"))
local Crystal=require(script.Parent:WaitForChild("CrystalGateR03"))
local Legacy=require(script.Parent:WaitForChild("PersistenceRules"))
local S={};local sessions={};local MAX_USERS=512
local crystalGate,world
local function owner(player) return tostring(player.UserId) end
local function state(player) return sessions[player.UserId] end
local function view(s,id)
    return D.view(s,{collection=crystalGate~=nil,world=world and world.enabled or nil,partial=world and world.partial or nil},id)
end
local function commit(player,n)
    if not D.validate(n,Legacy.validProfile) or not n.sessionOnly then return false end
    sessions[player.UserId]=n;return true
end
function S.sync(player,legacy)
    if not Legacy.validProfile(legacy) then return nil,"Invalid legacy" end
    local s=state(player)
    if not s then
        local n=0;for _ in pairs(sessions) do n=n+1 end
        if n>=MAX_USERS then return nil,"Session capacity reached" end
        s=D.new(legacy,Legacy.validProfile)
    else
        if not D.validate(s,Legacy.validProfile) then return nil,"Invalid research profile" end
        s=Legacy.copy(s)
        if not D.syncLegacy(s,legacy,Legacy.monotone) then return nil,"Research profile unavailable" end
    end
    if not commit(player,s) then return nil,"Research profile unavailable" end
    return view(s,owner(player))
end
function S.experiment(player,key)
    local s=state(player);if not s then return false end
    local n=Legacy.copy(s);return D.experiment(n,key) and commit(player,n)
end
-- Only the real collectible adapter may call this after verifying the entire approved catalog.
-- No invocation in bootstrap until the world approval/QA gate passes.
function S.configureCollection(points)
    assert(crystalGate==nil,"Collection already configured")
    crystalGate=Crystal.new(points)
end
function S.collect(player,point,id,roll,now,delay)
    if not crystalGate or not state(player) then return false end
    return crystalGate.collect(owner(player),point,now,id,roll,delay,function(p,t,r,species)
        local n=Legacy.copy(state(player));local rarity=D.rarity(r)
        return rarity~=nil and D.collect(n,p,t,rarity,species) and commit(player,n),rarity
    end)
end
function S.collectionView(player)
    return crystalGate and crystalGate.view(owner(player)) or {}
end
-- Future trusted adapter ONLY; no world setup call, parts, input remotes or fake anchors in Stage03.
function S.configureWorld(config)
    assert(world==nil and config.approval=="VERIFIED_WORLD_STAGE03","World validation required")
    world=Events.new(config)
end
local function bound(player,e) return type(e)=="table" and e.owner==owner(player) and state(player)~=nil and world~=nil end
function S.observe(player,event)
    if not bound(player,event) then return false end
    local n=Legacy.copy(state(player));if not world.observe(n.world,event) then return false end
    D.worldChanged(n);return commit(player,n)
end
function S.beginAttempt(player,event)
    if not bound(player,event) then return false,"blocked" end
    local s=state(player)
    if not s.legacy.discovered[event.recipe] and not s.legacy.recipes[event.recipe] then return false,"recipe" end
    return world.begin(s.world,event)
end
function S.hitAttempt(player,event)
    if not bound(player,event) then return false,"blocked" end
    local n=Legacy.copy(state(player));local ok,result=world.hit(n.world,event)
    if ok and result=="complete" then D.worldChanged(n);if not commit(player,n) then return false,"invalid facts" end end
    return ok,result
end
function S.cancelAttempt(player,id) return world~=nil and world.cancel(owner(player),id) end
function S.expireAttempts(now) if world then world.expire(now) end end
function S.display(player,specimens)
    if not world or not state(player) then return false end
    local n=Legacy.copy(state(player));if not world.display(n.world,specimens,function(species,id) return D.ownsSpecimen(n,species,id) end) then return false end
    D.worldChanged(n);return commit(player,n)
end
-- No purchase, trade or equip-cosmetic runtime entry point.
return table.freeze(S)
