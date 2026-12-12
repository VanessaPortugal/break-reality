-- Server-owned registry. No arbitrary client lookup or asset loading.
local R={}
local records={}
function R.register(id,prompt,part,owner,range)
    local old=records[id]
    if old and (not old.part.Parent or not old.prompt.Parent) then records[id]=nil end
    assert(type(id)=="string" and not records[id] and part:IsA("BasePart") and part.Anchored and prompt:IsA("ProximityPrompt") and prompt.Parent==part,"invalid interaction")
    assert(type(range)=="number" and range>0 and range<=20,"invalid interaction range")
    local entry={part=part,prompt=prompt,owner=owner,range=range}
    records[id]=entry
    part:SetAttribute("BR_InteractionId",id)
    local function remove()
        if records[id]==entry then records[id]=nil end
    end
    part.Destroying:Once(remove)
    prompt.Destroying:Once(remove)
end
function R.allowed(id,player,part,prompt)
    local e=records[id]
    if not e or e.part~=part or e.prompt~=prompt or (e.owner~=0 and e.owner~=player.UserId)
        or not part.Anchored or not part:IsDescendantOf(workspace) or prompt.Parent~=part or not prompt.Enabled then return false end
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health<=0 or not root or not root:IsA("BasePart") or root.Anchored then return false end
    local distance=(root.Position-part.Position).Magnitude
    return distance==distance and distance<=e.range
end
function R.count()
    local n=0
    for _ in pairs(records) do n+=1 end
    return n
end
return table.freeze(R)
