-- Local, bounded procedural ART003 VFX. Never write physics or send requests.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local HttpService=game:GetService("HttpService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local P=require(shared:WaitForChild("PresentationRules"))
local U=require(shared:WaitForChild("PresentationUI"))
local Audio=require(shared:WaitForChild("AudioPresentation"))
local world=workspace:WaitForChild("BR_Prototype")
local folder=Instance.new("Folder"); folder.Name="BR_LocalVFX"; folder.Parent=workspace
local pool={}
local active=0
local function release(entry)
    if not entry.busy then return end
    entry.busy=false; active-=1; entry.token+=1
    if entry.tween then entry.tween:Cancel(); entry.tween=nil end
    entry.part.Parent=nil; entry.target=nil
end
local function clear()
    for _,entry in ipairs(pool) do release(entry) end
end
local function acquire(target)
    local entry
    for _,e in ipairs(pool) do if not e.busy then entry=e; break end end
    if not entry then
        if #pool>=P.LIMIT then return nil end
        local p=Instance.new("Part"); p.Name="BR_EffectDot"; p.Anchored=true
        p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
        p.Material=Enum.Material.Neon; p.Shape=Enum.PartType.Ball
        p:SetAttribute("BR_Decoration",true)
        entry={part=p,busy=false,token=0}; table.insert(pool,entry)
    end
    entry.busy=true; entry.target=target; entry.token+=1; active+=1
    return entry
end
local function nearby(pos)
    local char=player.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
    return root and root:IsA("BasePart") and (root.Position-pos).Magnitude<=100
end
local function effect(kind,key,target,origin)
    if not target or not target:IsA("BasePart") or not target:IsDescendantOf(world) or not nearby(target.Position) then return end
    local components=P.components(key)
    if not components then return end
    local count,duration=P.budget(kind,player:GetAttribute("BR_LocalQuality"),player:GetAttribute("BR_LocalReducedMotion")==true,active)
    -- Audio.resolve is intentionally nil until ART004 authorized assets are provided.
    Audio.resolve(kind)
    local center=target.Position
    for i=1,count do
        local e=acquire(target); if not e then break end
        local p=e.part; local token=e.token
        local a=i*math.pi*2/math.max(count,1)
        local id=components[(i-1)%#components+1]
        local radial=Vector3.new(math.cos(a),.25*math.sin(a*2),math.sin(a))
        local start=center+radial*(kind=="extraction" and 4 or 1.8)
        local finish=center+radial*(kind=="extraction" and .4 or 5)
        if kind=="transfer" and origin and origin:IsA("BasePart") and origin:IsDescendantOf(world) then
            start=origin.Position+radial*.35; finish=center+radial*.35
        elseif kind=="activation" and id=="Propulsion" then
            local v=target.AssemblyLinearVelocity
            local flat=Vector3.new(v.X,0,v.Z)
            if flat.Magnitude>.1 then finish=center-flat.Unit*4+radial*.7 end
        elseif kind=="activation" and id=="Antigravity" then
            finish=center+radial*3+Vector3.new(0,2,0)
        end
        p.Color=(kind=="extraction" or kind=="transfer") and U.cyan or U.color(id)
        p.Size=Vector3.new(.22,.22,.22); p.Transparency=.12; p.Position=start; p.Parent=folder
        e.tween=TweenService:Create(p,TweenInfo.new(duration,Enum.EasingStyle.Quad),{Position=finish,Transparency=1,Size=Vector3.new(.08,.08,.08)})
        e.tween:Play()
        task.delay(duration,function() if e.busy and e.token==token then release(e) end end)
    end
end
local seen=nil
local function confirmed()
    local raw=player:GetAttribute("BR_PresentationEvent")
    if type(raw)~="string" or raw==seen then return end
    seen=raw
    local ok,d=pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok or type(d)~="table" or type(d.target)~="string" or not P.finite(d.at) or math.abs(workspace:GetServerTimeNow()-d.at)>3 then return end
    if d.kind~="extraction" and d.kind~="transfer" and d.kind~="combination" then return end
    local target=world:FindFirstChild(d.target)
    local origin=type(d.origin)=="string" and world:FindFirstChild(d.origin) or nil
    effect(d.kind,d.key,target,origin)
end
seen=player:GetAttribute("BR_PresentationEvent")
player:GetAttributeChangedSignal("BR_PresentationEvent"):Connect(confirmed)
local tracked={}
local function watch(item)
    if not item:IsA("BasePart") or string.sub(item.Name,1,5)~="Cube_" or tracked[item] then return end
    local last=item:GetAttribute("BR_EffectPulse")
    tracked[item]=item:GetAttributeChangedSignal("BR_EffectPulse"):Connect(function()
        local pulse=item:GetAttribute("BR_EffectPulse")
        if P.finite(pulse) and P.finite(last) and pulse>last then
            local recipe=item:GetAttribute("BR_RecipeKey")
            local visual=item:GetAttribute("BR_VisualKey")
            if type(recipe)=="string" and visual=="cube."..recipe then effect("activation",recipe,item,nil) end
        end
        last=pulse
    end)
end
world.ChildAdded:Connect(watch)
world.ChildRemoved:Connect(function(item)
    if tracked[item] then tracked[item]:Disconnect(); tracked[item]=nil end
    for _,e in ipairs(pool) do if e.target==item then release(e) end end
end)
for _,item in ipairs(world:GetChildren()) do watch(item) end
player.CharacterRemoving:Connect(clear)
player:GetAttributeChangedSignal("BR_LocalQuality"):Connect(clear)
player:GetAttributeChangedSignal("BR_LocalReducedMotion"):Connect(clear)
script.Destroying:Connect(function()
    clear()
    for _,c in pairs(tracked) do c:Disconnect() end
    for _,e in ipairs(pool) do e.part:Destroy() end
    folder:Destroy()
end)
