--!nonstrict
-- Pure ART003 policy and presentation contracts; no Roblox engine.
local P: any=require("../src/shared/PresentationRules")
local A: any=require("../src/shared/AudioPresentation")
local n=0
local function check(ok: boolean,why: string)
    assert(ok,why); n+=1
end
check(#P.PROPERTIES==3 and #P.RECIPES==3 and #P.CHALLENGES==5,"catalog counts")
for _,id in ipairs(P.PROPERTIES) do
    check(#P.components(id)==1 and P.components(id)[1]==id,"single "..id)
    check(P.ART_LABELS[id]~=nil and #P.COLORS[id]==3,"art mapping "..id)
end
for _,id in ipairs(P.RECIPES) do
    local parts=P.components(id)
    check(#parts==2 and parts[1]~=parts[2],"distinct pair "..id)
    check(P.ART_LABELS[id]~=nil and P.COLORS[parts[1]]~=nil and P.COLORS[parts[2]]~=nil,"pair colors "..id)
end
check(P.components("fake")==nil and P.components(nil)==nil,"unknown IDs rejected")
check(P.nextQuality("low")=="medium" and P.nextQuality("medium")=="high" and P.nextQuality("high")=="low","quality cycle")
check(P.nextQuality("bad")=="low","safe fallback")
local limits: {[string]: {number}}={extraction={4,8,12},transfer={0,4,8},combination={4,8,12},activation={2,4,8},antigravity={0,4,8},propulsion={2,4,8},failure={0,0,0}}
for event,counts in pairs(limits) do
    for i,quality in ipairs(P.QUALITIES) do
        local count,duration=P.budget(event,quality,false,0)
        check(count==counts[i] and duration>0,"ART003 count "..event)
        check(P.budget(event,quality,true,0)==0,"reduced motion")
        for active=0,64 do
            local used=P.budget(event,quality,false,active)
            check(used>=0 and used<=counts[i] and used+active<=64,"global cap")
        end
    end
end
for _,key in ipairs({"Elasticity","Antigravity","Propulsion","Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"}) do
    for i,q in ipairs(P.QUALITIES) do
        local burst=P.activationBudget(key,q,false,0,false)
        local orbit=P.activationBudget(key,q,false,burst,true)
        check(burst+orbit<=({2,4,8})[i],"shared activation cap "..key)
        check(P.activationBudget(key,q,true,0,false)==0 and P.activationBudget(key,q,true,0,true)==0,"no reduced motion particles")
        check(P.activationBudget(key,q,false,64,false)==0 and P.activationBudget(key,q,false,64,true)==0,"cap full")
    end
end
check(P.budget("bad","high",false,0)==0 and P.budget("extraction","high",false,0/0)==0,"invalid budget")
check(P.remaining(110,100)==10 and P.remaining(90,100)==0 and P.remaining(nil,100)==0 and P.remaining(math.huge,100)==0,"server clock")
local profile: any={schemaVersion=1,revision=1,xp=140,level=2,nextLevelXP=200,credits=10,discovered={},recipes={},completed={},equipped=""}
check(P.inventory(profile)==profile and P.progress(profile)==.4,"valid authoritative snapshot")
profile.nextLevelXP=100
check(P.progress(profile)==nil,"invalid progression span")
profile.nextLevelXP=200; profile.xp=-1
check(P.inventory(profile)==nil and P.progress(profile)==nil,"invalid XP")
check(P.inventory({})==nil and P.inventory(nil)==nil,"missing snapshot")
profile.xp=140; profile.completed=false
check(P.inventory(profile)==nil,"invalid challenge map")
check(P.feedback("Propriedade extraída. Vá à sua bancada.")=="success","extraction feedback")
check(P.feedback("Combinação criada: Salto flutuante.")=="unlock","combo feedback")
check(P.feedback("Nova propriedade descoberta!")=="unlock","discovery")
check(P.feedback("Aproxime-se da estação.")=="error" and P.feedback("Aguarde a recarga.")=="error","error feedback")
check(P.feedback("Extraia uma propriedade de um núcleo colorido.")=="neutral" and P.feedback(nil)=="neutral","neutral instruction")
check(P.canOpen("idle",false) and not P.canOpen("match",false) and not P.canOpen("queue",false) and not P.canOpen("idle",true),"modal safety")
local cues=0
for key,def in pairs(A.cues) do
    cues+=1
    check(A.resolve(key)==nil and def.duration>0 and def.volume>0 and def.volume<=1,"silent unapproved audio "..key)
end
check(cues==7 and A.MAX_SIMULTANEOUS==4 and A.resolve("bad")==nil,"sound boundary")
check(A.activationCue("Propulsion")=="propulsion" and A.activationCue("Antigravity+Elasticity")=="combination","sound mapping")
print("P07 pure presentation checks passed: "..n)
