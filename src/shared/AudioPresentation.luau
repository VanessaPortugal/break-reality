-- ART004 integration boundary. No SoundId is invented or loaded.
-- Only after authorization replace the empty map with approved runtime asset IDs.
local A={}
A.cues=table.freeze({
    extraction={art="extracao",volume=.35,duration=.5},
    transfer={art="transferencia",volume=.3,duration=.35},
    combination={art="combinacao",volume=.35,duration=.8},
    elasticity={art="elasticidade",volume=.3,duration=.25},
    antigravity={art="antigravidade",volume=.15,duration=1.8},
    propulsion={art="propulsao",volume=.3,duration=.2},
    failure={art="falha",volume=.2,duration=.2},
})
A.authorized=table.freeze({})
A.MAX_SIMULTANEOUS=4
function A.activationCue(key)
    if key=="Elasticity" then return "elasticity" end
    if key=="Antigravity" then return "antigravity" end
    if key=="Propulsion" then return "propulsion" end
    return "combination"
end
function A.resolve(cue)
    if not A.cues[cue] then return nil end
    return A.authorized[cue]
end
return table.freeze(A)
