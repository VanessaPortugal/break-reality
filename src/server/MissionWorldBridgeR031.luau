-- Pure policy for the existing plaza/lab/training adapters. No engine or client assertions.
local B={}
B.trainingIds=table.freeze({"Impact_Elasticity","Impact_Antigravity","Impact_Propulsion","Impact_Applied"})
function B.new(regions,pads,observe)
    assert(type(observe)=="function" and type(regions)=="table" and type(pads)=="table","Invalid bridge")
    local allowed={}
    local n=0
    for _,id in ipairs(B.trainingIds) do
        if pads[id] then assert(not allowed[pads[id]],"Duplicate pad");allowed[pads[id]]=id;n=n+1 end
    end
    local anchors={}
    if regions.plaza and regions.lab and regions.plaza~=regions.lab then
        anchors.plaza={arrival_plaza=true};anchors.lab={lab_entrance=true}
    end
    if n>=3 then anchors.training={};for _,id in pairs(allowed) do anchors.training[id]=true end end
    local pending,completed={},{}
    local C={config={anchors=anchors,plans={},approval="VERIFIED_WORLD_STAGE03"}}
    function C.clear(owner) pending[owner]=nil end
    function C.sample(player,owner,character,kind,now,eligible)
        if not anchors[kind] or (kind~="plaza" and kind~="lab") or eligible~=true or not character or type(now)~="number" or now~=now or now<0 or now==math.huge then pending[owner]=nil;return false end
        if completed[owner] and completed[owner][kind] then pending[owner]=nil;return false end
        local prev=pending[owner]
        if not prev or prev.character~=character or prev.kind~=kind or now<prev.last or now-prev.last>.65 then
            pending[owner]={character=character,kind=kind,first=now,last=now};return false
        end
        prev.last=now
        if now-prev.first<1.5 then return false end
        pending[owner]=nil
        local ok=observe(player,{owner=owner,kind=kind,id=kind=="plaza" and "arrival_plaza" or "lab_entrance",trusted=true,guard=true,inside=true})
        if ok then completed[owner]=completed[owner] or {};completed[owner][kind]=true end
        return ok
    end
    -- Called exclusively AFTER ImpactService confirms its server-side physics application.
    function C.impact(player,owner,pad,verified)
        local id=allowed[pad]
        if not anchors.training or not id or verified~=true then return false end
        return observe(player,{owner=owner,kind="training",id=id,trusted=true,guard=true,inside=true,environmentalImpact=true})
    end
    return C
end
return table.freeze(B)
