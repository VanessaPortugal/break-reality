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
local orbitCount=0
local orbits={}
local sounds={}
local soundCount=0
local marker=nil
local markerToken=0
local function release(entry)
    if not entry.busy then return end
    entry.busy=false; active-=1; entry.token+=1
    if entry.tween then entry.tween:Cancel(); entry.tween=nil end
    entry.part.Parent=nil; entry.target=nil
end
local function stopSound(sound)
    if not sounds[sound] then return end
    sounds[sound]=nil; soundCount-=1
    sound:Destroy()
end
local function clearSounds()
    for sound in pairs(sounds) do stopSound(sound) end
end
local function playCue(cue,target)
    local asset=Audio.resolve(cue)
    local def=Audio.cues[cue]
    if type(asset)~="string" or not string.match(asset,"^rbxassetid://%d+$") or not def or soundCount>=Audio.MAX_SIMULTANEOUS then return end
    local sound=Instance.new("Sound")
    sound.Name="BR_ArtCue"; sound.SoundId=asset; sound.Volume=def.volume
    sound.RollOffMaxDistance=60
    sound.Parent=target or game:GetService("SoundService")
    sounds[sound]=true; soundCount+=1
    sound.Ended:Connect(function() stopSound(sound) end)
    task.delay(def.duration+2,function() stopSound(sound) end)
    sound:Play()
end
local function stopOrbit(target)
    local orbit=orbits[target]
    if not orbit then return end
    orbits[target]=nil; orbitCount-=orbit.count
    orbit.tween:Cancel(); orbit.gui:Destroy()
end
local function clear()
    for _,entry in ipairs(pool) do release(entry) end
    for target in pairs(orbits) do stopOrbit(target) end
    if marker then marker:Destroy(); marker=nil end
    markerToken+=1
    clearSounds()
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
local function orbit(target)
    if orbits[target] or not target:IsDescendantOf(world) or not nearby(target.Position) then return end
    local force=target:FindFirstChild("BR_Force")
    if not force or not force:IsA("VectorForce") or target.Anchored then return end
    local key=target:GetAttribute("BR_RecipeKey")
    local components=P.components(key)
    if not components or not table.find(components,"Antigravity") then return end
    local count,period=P.activationBudget(key,player:GetAttribute("BR_LocalQuality"),player:GetAttribute("BR_LocalReducedMotion")==true,active+orbitCount,true)
    if count==0 then return end
    local gui=Instance.new("BillboardGui"); gui.Name="BR_GravityOrbit"; gui.Adornee=target
    gui.Size=UDim2.fromOffset(72,72); gui.AlwaysOnTop=false; gui.LightInfluence=0; gui.MaxDistance=100; gui.Parent=folder
    local ring=Instance.new("Frame"); ring.Size=UDim2.fromScale(1,1); ring.BackgroundTransparency=1; ring.Parent=gui
    for i=1,count do
        local a=i*math.pi*2/count
        local dot=Instance.new("Frame"); dot.AnchorPoint=Vector2.new(.5,.5); dot.Size=UDim2.fromOffset(4,4)
        dot.BackgroundColor3=U.color("Antigravity"); dot.BorderSizePixel=0
        dot.Position=UDim2.fromScale(.5+.43*math.cos(a),.5+.43*math.sin(a)); dot.Parent=ring; U.corner(dot)
    end
    local tween=TweenService:Create(ring,TweenInfo.new(period,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=360})
    orbits[target]={gui=gui,tween=tween,count=count}; orbitCount+=count; tween:Play()
end
local function accent(target,color,duration)
    if marker then marker:Destroy() end
    markerToken+=1; local token=markerToken
    local h=Instance.new("Highlight"); h.Name="BR_ActionOutline"; h.Adornee=target
    h.DepthMode=Enum.HighlightDepthMode.Occluded; h.FillTransparency=1; h.OutlineTransparency=.35; h.OutlineColor=color; h.Parent=folder
    marker=h
    task.delay(duration,function() if markerToken==token and marker==h then h:Destroy(); marker=nil end end)
end
local function effect(kind,key,target,origin)
    if not target or not target:IsA("BasePart") or not target:IsDescendantOf(world) or not nearby(target.Position) then return end
    local components=P.components(key)
    if not components then return end
    local quality=player:GetAttribute("BR_LocalQuality")
    local count,duration
    if kind=="activation" then
        count,duration=P.activationBudget(key,quality,player:GetAttribute("BR_LocalReducedMotion")==true,active+orbitCount,false)
    else
        count,duration=P.budget(kind,quality,player:GetAttribute("BR_LocalReducedMotion")==true,active+orbitCount)
    end
    local reduced=player:GetAttribute("BR_LocalReducedMotion")==true
    if target.Name=="Cube_"..player.UserId or kind~="activation" then
        playCue(kind=="activation" and Audio.activationCue(key) or kind,target)
    end
    if not reduced and duration>0 then accent(target,(kind=="extraction" or kind=="transfer") and U.cyan or U.color(components[1]),duration) end
    local center=target.Position
    for i=1,count do
        local e=acquire(target); if not e then break end
        local p=e.part; local token=e.token
        local a=i*math.pi*2/math.max(count,1)
        local id=components[(i-1)%#components+1]
        if kind=="activation" and #components==2 and id=="Antigravity" then id=components[1]=="Antigravity" and components[2] or components[1] end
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
    local pulseConnection=item:GetAttributeChangedSignal("BR_EffectPulse"):Connect(function()
        local pulse=item:GetAttribute("BR_EffectPulse")
        if P.finite(pulse) and P.finite(last) and pulse>last then
            local recipe=item:GetAttribute("BR_RecipeKey")
            local visual=item:GetAttribute("BR_VisualKey")
            if type(recipe)=="string" and visual=="cube."..recipe then effect("activation",recipe,item,nil) end
        end
        last=pulse
        orbit(item)
    end)
    tracked[item]={pulseConnection,item.ChildAdded:Connect(function(child) if child.Name=="BR_Force" then orbit(item) end end),item.ChildRemoved:Connect(function(child) if child.Name=="BR_Force" then stopOrbit(item) end end),item:GetPropertyChangedSignal("Anchored"):Connect(function() if item.Anchored then stopOrbit(item) else orbit(item) end end)}
    orbit(item)
end
world.ChildAdded:Connect(watch)
world.ChildRemoved:Connect(function(item)
    if tracked[item] then for _,connection in ipairs(tracked[item]) do connection:Disconnect() end; tracked[item]=nil end
    stopOrbit(item)
    if marker and marker.Adornee==item then marker:Destroy(); marker=nil; markerToken+=1 end
    for _,e in ipairs(pool) do if e.target==item then release(e) end end
end)
for _,item in ipairs(world:GetChildren()) do watch(item) end
player.CharacterRemoving:Connect(clear)
local function preferences()
    clear()
    for target in pairs(tracked) do orbit(target) end
end
player:GetAttributeChangedSignal("BR_LocalQuality"):Connect(preferences)
player:GetAttributeChangedSignal("BR_LocalReducedMotion"):Connect(preferences)
for _,name in ipairs({"BR_Status","BR_InventoryStatus"}) do
    player:GetAttributeChangedSignal(name):Connect(function()
        if P.feedback(player:GetAttribute(name))=="error" then playCue("failure",nil) end
    end)
end
script.Destroying:Connect(function()
    clear()
    for _,connections in pairs(tracked) do for _,c in ipairs(connections) do c:Disconnect() end end
    for _,e in ipairs(pool) do e.part:Destroy() end
    folder:Destroy()
end)
