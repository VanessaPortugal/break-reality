-- ART003 pure presentation policy. No grants, physics or networking.
local P={}
P.QUALITIES=table.freeze({"low","medium","high"})
P.LIMIT=64
P.PROPERTIES=table.freeze({"Elasticity","Antigravity","Propulsion"})
P.RECIPES=table.freeze({"Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"})
P.CHALLENGES=table.freeze({"first_discovery","first_activation","explore_beacon","first_recipe","combined_activation"})
P.COLORS=table.freeze({Elasticity={49,219,134},Antigravity={146,84,255},Propulsion={255,139,53}})
local keys=table.freeze({
    Elasticity={"Elasticity"},Antigravity={"Antigravity"},Propulsion={"Propulsion"},
    ["Antigravity+Elasticity"]={"Elasticity","Antigravity"},
    ["Elasticity+Propulsion"]={"Elasticity","Propulsion"},
    ["Antigravity+Propulsion"]={"Antigravity","Propulsion"},
})
P.ART_LABELS=table.freeze({Elasticity="elasticidade",Antigravity="antigravidade",Propulsion="propulsao",["Antigravity+Elasticity"]="elasticidade_antigravidade",["Elasticity+Propulsion"]="elasticidade_propulsao",["Antigravity+Propulsion"]="antigravidade_propulsao"})
local events=table.freeze({
    extraction={duration=0.5,counts={4,8,12}},transfer={duration=0.35,counts={0,4,8}},
    combination={duration=0.8,counts={4,8,12}},activation={duration=0.25,counts={2,4,8}},
    antigravity={duration=1.8,counts={0,4,8}},propulsion={duration=.2,counts={2,4,8}},
    failure={duration=0.2,counts={0,0,0}},
})
function P.components(key)
    return keys[key]
end
function P.activationKind(key)
    if key=="Propulsion" then return "propulsion" end
    return "activation"
end
function P.finite(n)
    return type(n)=="number" and n==n and n>-math.huge and n<math.huge
end
function P.budget(event,quality,reduced,active)
    local e=events[event]
    if not e or not P.finite(active) or active<0 then return 0,0 end
    local i=quality=="high" and 3 or (quality=="medium" and 2 or 1)
    local count=reduced and 0 or math.min(e.counts[i],math.max(0,P.LIMIT-math.ceil(active)))
    return count,e.duration
end
-- Split one activation budget across burst and confirmed gravity orbit.
function P.activationBudget(key,quality,reduced,active,orbit)
    local components=P.components(key)
    if not components then return 0,0 end
    local gravity=key=="Antigravity" or key=="Antigravity+Elasticity" or key=="Antigravity+Propulsion"
    if orbit then
        if not gravity then return 0,0 end
        local n,t=P.budget("antigravity",quality,reduced,active)
        return #components==2 and math.floor(n/2) or n,t
    end
    local n,t=P.budget(P.activationKind(key),quality,reduced,active)
    if key=="Antigravity" then return 0,t end
    if gravity then
        local cap=quality=="high" and 4 or 2
        return math.min(n,cap),t
    end
    return n,t
end
function P.nextQuality(q)
    if q=="low" then return "medium" elseif q=="medium" then return "high" end
    return "low"
end
function P.remaining(deadline,now)
    if not P.finite(deadline) or not P.finite(now) then return 0 end
    return math.max(0,deadline-now)
end
function P.inventory(s)
    if type(s)~="table" or s.schemaVersion~=1 or not P.finite(s.revision) or s.revision<0
        or type(s.discovered)~="table" or type(s.recipes)~="table" or type(s.completed)~="table"
        or not P.finite(s.xp) or s.xp<0 or not P.finite(s.level) or s.level<1
        or not P.finite(s.nextLevelXP) or s.nextLevelXP<=0 or not P.finite(s.credits) or s.credits<0
        or type(s.equipped)~="string" then return nil end
    return s
end
function P.progress(s)
    if not P.inventory(s) then return nil end
    local base=(s.level-1)*100
    local span=s.nextLevelXP-base
    if span<=0 or s.xp<base or s.xp>s.nextLevelXP then return nil end
    return (s.xp-base)/span
end
function P.feedback(status)
    if type(status)~="string" then return "neutral" end
    if string.find(status,"Propriedade extraída",1,true) or string.find(status,"Aplicado!",1,true)
        or string.find(status,"Efeito ativado:",1,true) or string.find(status,"Bancada reiniciada.",1,true) then return "success" end
    if string.find(status,"Combinação criada:",1,true) or string.find(status,"descoberta!",1,true)
        or string.find(status,"Desafio concluído!",1,true) or string.find(status,"Terminal descoberto!",1,true)
        or string.find(status,"Nova receita registrada!",1,true) then return "unlock" end
    for _,prefix in ipairs({"Aproxime-se","Aguarde","Limite de","Combinação incompatível","Propriedade já aplicada","Objeto indisponível","Aplique uma","Seleção indisponível","Bancada indisponível","Extraia ou equipe"}) do
        if string.sub(status,1,#prefix)==prefix then return "error" end
    end
    return "neutral"
end
function P.canOpen(mode,ragdoll)
    return mode~="match" and mode~="queue" and ragdoll~=true
end
return table.freeze(P)
