-- In-memory session overlay. No new persistence writes; existing v1 storage remains intact.
local D=require(script.Parent:WaitForChild('ResearchDomainR03'))
local Legacy=require(script.Parent:WaitForChild('PersistenceRules'))
local S={};local sessions={};local MAX_USERS=512
function S.sync(player,legacy)
    local id=player.UserId;local state=sessions[id]
    if not state then
        local n=0 for _ in pairs(sessions) do n=n+1 end
        if n>=MAX_USERS then return nil,'Session capacity reached' end
        state=D.new(legacy,Legacy.validProfile);sessions[id]=state
    end
    if not D.syncLegacy(state,legacy,Legacy.monotone) or not D.validate(state,Legacy.validProfile) then return nil,'Research profile unavailable' end
    return D.view(state)
end
function S.experiment(player,key)
    local s=sessions[player.UserId]
    return s~=nil and D.experiment(s,key)
end
function S.collect(player,point,token,roll)
    local s=sessions[player.UserId];local r=D.rarity(roll)
    return s~=nil and r~=nil and D.collect(s,point,token,r),r
end
-- Shops remain disabled; no purchase or exchange remote is installed in STAGE02.
return table.freeze(S)
