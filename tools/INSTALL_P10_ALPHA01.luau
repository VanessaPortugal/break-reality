-- P10_ALPHA01 cumulative offline installer. Paste in Studio Command Bar, Edit mode.
-- Fresh local Baseplate only. No publishing, network, external assets or Rojo required.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing")
local rs = game:GetService("ReplicatedStorage")
local ss = game:GetService("ServerScriptService")
local sp = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
for _, parent in {rs, ss, sp} do
    assert(not parent:FindFirstChild("BreakReality"), "Existing BreakReality; use a fresh Baseplate")
end
assert(not ss:FindFirstChild("Prototype") and not sp:FindFirstChild("HUD"), "Existing prototype; use a fresh Baseplate")
-- Configure streaming in Edit mode, never during a running server.
local streamOK,streamError=pcall(function()
    workspace.StreamingTargetRadius=256
    workspace.StreamingMinRadius=64
    workspace.StreamingEnabled=true
end)
if not streamOK then warn("BR: configure Workspace streaming in Studio Properties",streamError) end
local specs = {
    {parent = sp, class = "LocalScript", name = "Arena", source = [====[
-- Client intent only; no target, vectors, score, cooldown or recipe ID sent.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local remote=shared:WaitForChild("BR_DuelAction")
local U=require(shared:WaitForChild("PresentationUI"))
local P=require(shared:WaitForChild("PresentationRules"))
local gui=Instance.new("ScreenGui")
gui.Name="BR_DuelHUD"
gui.ResetOnSpawn=false
gui.DisplayOrder=6
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; gui.ClipToDeviceSafeArea=true
gui.Parent=player:WaitForChild("PlayerGui")

local panel=Instance.new("Frame")
panel.Name="Panel"
panel.AnchorPoint=Vector2.new(0.5,0)
panel.Position=UDim2.new(0.5,0,0,8)
panel.Size=UDim2.new(0.94,0,0.27,0)
panel.BackgroundColor3=U.bg
panel.BackgroundTransparency=0.1
panel.Parent=gui
local limit=Instance.new("UISizeConstraint")
limit.MaxSize=Vector2.new(680,148)
limit.Parent=panel
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,6)
corner.Parent=panel
local stroke=Instance.new("UIStroke"); stroke.Color=U.cyan; stroke.Thickness=1; stroke.Parent=panel
local score=U.label(panel,"Score","",27)
score.Font=Enum.Font.GothamBold; score.TextXAlignment=Enum.TextXAlignment.Center
score.Position=UDim2.fromOffset(8,24); score.Size=UDim2.new(1,-16,0,32)
local clock=U.label(panel,"Clock","",13); clock.TextColor3=U.cyan; clock.TextXAlignment=Enum.TextXAlignment.Center
clock.Position=UDim2.fromOffset(8,3); clock.Size=UDim2.new(1,-16,0,22)
local label=Instance.new("TextLabel")
label.BackgroundTransparency=1
label.Size=UDim2.new(1,-16,1,-60)
label.Position=UDim2.fromOffset(8,58)
label.TextColor3=U.text
label.Font=Enum.Font.GothamMedium
label.TextSize=13
label.TextScaled=false
label.TextWrapped=true
label.Parent=panel
local textLimit=Instance.new("UITextSizeConstraint")
textLimit.MinTextSize=10; textLimit.MaxTextSize=16
textLimit.Parent=label

local buttons=Instance.new("Frame")
buttons.AnchorPoint=Vector2.new(0.5,1)
buttons.Position=UDim2.new(0.5,0,1,-14)
buttons.Size=UDim2.new(0.54,0,0,50)
buttons.BackgroundTransparency=1
buttons.Parent=gui
local buttonLimit=Instance.new("UISizeConstraint")
buttonLimit.MinSize=Vector2.new(150,50)
buttonLimit.MaxSize=Vector2.new(330,50)
buttonLimit.Parent=buttons
local row=Instance.new("UIListLayout")
row.FillDirection=Enum.FillDirection.Horizontal
row.HorizontalAlignment=Enum.HorizontalAlignment.Center
row.VerticalAlignment=Enum.VerticalAlignment.Center
row.Padding=UDim.new(0,5)
row.Parent=buttons

local function send(action)
    if action=="cycle" and (player:GetAttribute("BR_DuelPhase")~="round" or player:GetAttribute("BR_DuelDown")==true) then return end
    if action=="attack" and (player:GetAttribute("BR_DuelPhase")~="round" or player:GetAttribute("BR_DuelDown")==true or P.remaining(player:GetAttribute("BR_DuelAttackAt"),workspace:GetServerTimeNow())>0) then return end
    local mode=player:GetAttribute("BR_DuelMode")
    if mode=="match" or (mode=="queue" and action=="leave") then
        local ticket=player:GetAttribute("BR_DuelTicket")
        if type(ticket)=="number" and ticket>0 then remote:FireServer(action,ticket) end
    end
end
local function button(text,action,color,order)
    local b=Instance.new("TextButton")
    b.Name=action; b.Selectable=true
    b.Text=text; b.TextColor3=Color3.fromRGB(255,255,255)
    b.Font=Enum.Font.GothamBold
    b.TextScaled=true; b.TextWrapped=true
    b.Size=UDim2.new(1/3,-4,1,0)
    b.BackgroundColor3=color
    b.LayoutOrder=order
    b.Parent=buttons
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=b
    local l=Instance.new("UITextSizeConstraint"); l.MinTextSize=10; l.MaxTextSize=16; l.Parent=b
    b.Activated:Connect(function() send(action) end)
    return b
end
local cycle=button("Poder (Q)","cycle",U.edge,1)
local hit=button("Impacto (G)","attack",Color3.fromRGB(172,85,31),2)
local leave=button("Sair (L)","leave",U.edge,3)
local function timeLeft(name)
    return P.remaining(player:GetAttribute(name),workspace:GetServerTimeNow())
end
local function refresh()
    local mode=player:GetAttribute("BR_DuelMode")
    local inMatch=mode=="match"
    local queued=mode=="queue"
    local result=mode=="result" and timeLeft("BR_DuelResultUntil")>0
    gui.Enabled=inMatch or queued or result
    if not gui.Enabled then return end
    -- Keep queue/result panel below the laboratory HUD; match uses the top.
    panel.Position=inMatch and UDim2.new(0.5,0,0,8) or UDim2.new(0.5,0,0.36,0)
    panel.Size=inMatch and UDim2.new(0.94,0,0,132) or UDim2.new(0.88,0,0,98)
    score.Visible=inMatch; clock.Visible=inMatch
    label.Position=inMatch and UDim2.fromOffset(8,58) or UDim2.fromOffset(8,8)
    label.Size=inMatch and UDim2.new(1,-16,1,-62) or UDim2.new(1,-16,1,-16)
    buttons.Visible=inMatch or queued
    cycle.Visible=inMatch; hit.Visible=inMatch; leave.Visible=inMatch or queued
    local input=UserInputService.PreferredInput
    cycle.Text=input==Enum.PreferredInput.Gamepad and "Poder (Y)" or (input==Enum.PreferredInput.Touch and "Poder" or "Poder (Q)")
    leave.Text=input==Enum.PreferredInput.KeyboardAndMouse and "Sair (L)" or "Sair"
    local status=tostring(player:GetAttribute("BR_DuelStatus") or "")
    local text
    if inMatch then
        local phase=player:GetAttribute("BR_DuelPhase")
        local ready=phase=="round" and not player:GetAttribute("BR_DuelDown") and timeLeft("BR_DuelAttackAt")<=0
        local canCycle=phase=="round" and not player:GetAttribute("BR_DuelDown")
        cycle.Active=canCycle; cycle.AutoButtonColor=canCycle
        hit.AutoButtonColor=ready
        hit.Active=ready
        hit.Text=ready and (input==Enum.PreferredInput.Gamepad and "Impacto (X)" or (input==Enum.PreferredInput.Touch and "Impacto" or "Impacto (G)")) or "Aguarde"
        local seconds=math.ceil(timeLeft("BR_DuelEndsAt"))
        clock.Text=phase=="preparing" and "PREPARANDO ARENA" or string.format("ARENA 1x1  /  ROUND %s/3  •  %02d:%02d",tostring(player:GetAttribute("BR_DuelRound") or 0),math.floor(seconds/60),seconds%60)
        score.Text=string.format("%s   :   %s",tostring(player:GetAttribute("BR_DuelScore") or 0),tostring(player:GetAttribute("BR_DuelOtherScore") or 0))
        text=string.format("Você × %s   |   %s\nProteção %.1fs • Recarga %.1fs\n%s",
            tostring(player:GetAttribute("BR_DuelOther") or "Adversário"),
            tostring(player:GetAttribute("BR_DuelRecipe") or "—"), timeLeft("BR_DuelProtectedAt"),timeLeft("BR_DuelAttackAt"),status)

    else
        text=(result and "RESULTADO / ARENA 1x1" or "FILA / ARENA 1x1").."\n"..status
    end
    if label.Text~=text then label.Text=text end
    stroke.Color=result and U.amber or U.cyan
end
UserInputService.InputBegan:Connect(function(input,processed)
    if processed or UserInputService:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if key==Enum.KeyCode.Q or key==Enum.KeyCode.ButtonY then send("cycle")
    elseif key==Enum.KeyCode.G or (key==Enum.KeyCode.ButtonX and player:GetAttribute("BR_DuelMode")=="match") then send("attack")
    elseif key==Enum.KeyCode.L then send("leave") end
end)
for _,n in ipairs({"Mode","Phase","Round","Score","OtherScore","Other","Recipe","EndsAt","AttackAt","ProtectedAt","Down","Status","ResultUntil"}) do
    player:GetAttributeChangedSignal("BR_Duel"..n):Connect(refresh)
end
local elapsed=0
local heartbeat=RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt
    if elapsed>=0.1 then elapsed=0; refresh() end
end)
script.Destroying:Connect(function() heartbeat:Disconnect(); gui:Destroy() end)
refresh()
]====]},
    {parent = sp, class = "LocalScript", name = "Effects", source = [====[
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
]====]},
    {parent = sp, class = "LocalScript", name = "Graphics", source = [====[
-- Local graphics controller. Preferences are session-only attributes on this client.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local P=require(shared:WaitForChild("PresentationRules"))
local Controls=require(shared:WaitForChild("ControlConfig"))
local remote=shared:WaitForChild("BR_InventoryAction")
local world=workspace:WaitForChild("BR_Prototype")
local function apply(item)
    local low=player:GetAttribute("BR_LocalQuality")~="medium" and player:GetAttribute("BR_LocalQuality")~="high"
    if item:IsA("BasePart") and item:GetAttribute("BR_GraphicDetail")==true
        and item:GetAttribute("BR_Decoration")==true and not item.CanCollide then
        item.LocalTransparencyModifier=low and 1 or 0
    elseif item:IsA("Light") and item.Name=="BR_DetailLight" then item.Enabled=not low end
end
local function refresh()
    for _,item in ipairs(world:GetDescendants()) do apply(item) end
end
local added=world.DescendantAdded:Connect(apply)
local preference=player:GetAttributeChangedSignal("BR_LocalQuality"):Connect(refresh)
local inputConnection=UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode[Controls.KEYS.quality] and not UserInputService:GetFocusedTextBox() and P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll")) then
        remote:FireServer("preference","quality",P.nextQuality(player:GetAttribute("BR_LocalQuality") or "low"))
    end
end)
script.Destroying:Connect(function() added:Disconnect(); preference:Disconnect(); inputConnection:Disconnect() end)
refresh()
]====]},
    {parent = sp, class = "LocalScript", name = "HUD", source = [====[
-- ART003 shell. Menu and loading are client presentation only; gameplay continues on server.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local P=require(shared:WaitForChild("PresentationRules"))
local preferenceRemote=shared:WaitForChild("BR_InventoryAction")
local U=require(shared:WaitForChild("PresentationUI"))
local C=require(shared:WaitForChild("WorldConfig"))
local Controls=require(shared:WaitForChild("ControlConfig"))
local gui=Instance.new("ScreenGui"); gui.Name="BR_HUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=3
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; gui.ClipToDeviceSafeArea=true
gui.Parent=player:WaitForChild("PlayerGui")
local overlay=Instance.new("Frame"); overlay.Name="MenuOverlay"; overlay.Size=UDim2.fromScale(1,1)
overlay.BackgroundColor3=U.bg; overlay.BackgroundTransparency=.08; overlay.BorderSizePixel=0; overlay.Active=true; overlay.Parent=gui
local card=U.panelFrame(overlay,"Menu")
card.AnchorPoint=Vector2.new(.5,.5); card.Position=UDim2.fromScale(.5,.5); card.Size=UDim2.new(.94,0,.94,0)
local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(520,500); cap.Parent=card
local scroll=Instance.new("ScrollingFrame"); scroll.Name="MenuContent"; scroll.Size=UDim2.new(1,-24,1,-24)
scroll.Position=UDim2.fromOffset(12,12); scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0
scroll.CanvasSize=UDim2.new(); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.ScrollBarThickness=4; scroll.Parent=card
local list=Instance.new("UIListLayout"); list.Padding=UDim.new(0,8); list.SortOrder=Enum.SortOrder.LayoutOrder; list.Parent=scroll
local order=0
local function add(o,h)
    order+=1; o.LayoutOrder=order; o.Size=UDim2.new(1,-6,0,h); return o
end
local studio=add(U.label(scroll,"Studio","PLAY VOLTAGE!   /   ALPHA 01",13),24); studio.TextColor3=U.cyan
local title=add(U.label(scroll,"Title","BREAK REALITY",32),64); title.Font=Enum.Font.GothamBold
local subtitle=add(U.label(scroll,"Subtitle","Preparando Alpha 01…",16),50)
local enter=add(U.button(scroll,"Continue","Continuar",true),48)
local settings=add(U.button(scroll,"Settings","Configurações",false),48)
local help=add(U.button(scroll,"Help","Como jogar",false),48)
local quality=add(U.button(scroll,"Quality","Qualidade: baixa (K)",false),48)
local motion=add(U.button(scroll,"Motion","Movimento reduzido: desligado",false),48)
local helpText=add(U.label(scroll,"HelpText","Explore os núcleos coloridos. E: extrair/aplicar; F: ativar; R: reiniciar. B: inventário; M: menu; K: gráficos. I/O: zoom nativo. No controle: X interage, Y ativa; Select navega na interface. No toque, use os prompts e botões. Arena voluntária no spawn: Q/G/L ou botões para poder, impacto e saída.",14),150)
local back=add(U.button(scroll,"Back","Voltar",false),48)
local loaded=false; local page="loading"
local function reduced() return player:GetAttribute("BR_LocalReducedMotion")==true end
local function show(which)
    page=which
    overlay.Visible=which~="closed"
    player:SetAttribute("BR_LocalMenuOpen",overlay.Visible)
    subtitle.Text=which=="loading" and "Aguardando mundo e dados de pesquisa…" or (which=="settings" and "Preferências temporárias • sem impacto nas regras" or "Alpha fechada • progresso temporário por servidor.")
    enter.Visible=which=="home"; settings.Visible=which=="home"; help.Visible=which=="home"
    quality.Visible=which=="settings"; motion.Visible=which=="settings"; helpText.Visible=which=="help"; back.Visible=which=="settings" or which=="help"
    if overlay.Visible then scroll.CanvasPosition=Vector2.zero; U.animate(card,reduced()) end
end
local function preferences()
    local q=player:GetAttribute("BR_LocalQuality")
    quality.Text="Qualidade: "..(q=="high" and "alta" or (q=="medium" and "média" or "baixa")).." (K)"
    motion.Text="Movimento reduzido: "..(reduced() and "ligado" or "desligado")
end
quality.Activated:Connect(function() preferenceRemote:FireServer("preference","quality",P.nextQuality(player:GetAttribute("BR_LocalQuality") or "low")) end)
motion.Activated:Connect(function() preferenceRemote:FireServer("preference","reducedMotion",not reduced()) end)
player:GetAttributeChangedSignal("BR_LocalQuality"):Connect(preferences)
player:GetAttributeChangedSignal("BR_LocalReducedMotion"):Connect(preferences)
enter.Activated:Connect(function() if loaded then show("closed") end end)
settings.Activated:Connect(function() show("settings") end)
help.Activated:Connect(function() show("help") end)
back.Activated:Connect(function() show("home") end)
local top=U.panelFrame(gui,"Telemetry"); top.Position=UDim2.fromOffset(8,64); top.Size=UDim2.new(.94,0,0,116)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(440,116); limit.Parent=top
local zone=U.label(top,"Zone","SECTOR ZERO",14); zone.TextColor3=U.cyan
zone.Position=UDim2.fromOffset(10,3); zone.Size=UDim2.new(1,-20,0,24)
local selected=U.label(top,"Selection","",13); selected.Position=UDim2.fromOffset(10,27); selected.Size=UDim2.new(1,-20,0,50)
local feedback=U.label(top,"Feedback","",13); feedback.Position=UDim2.fromOffset(10,78); feedback.Size=UDim2.new(1,-20,0,34)
local navGui=Instance.new("ScreenGui"); navGui.Name="BR_Navigation"; navGui.ResetOnSpawn=false; navGui.DisplayOrder=7
navGui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; navGui.ClipToDeviceSafeArea=true; navGui.Parent=gui.Parent
local nav=U.panelFrame(navGui,"Navigation"); nav.AnchorPoint=Vector2.new(.5,0); nav.Position=UDim2.new(.5,0,0,6); nav.Size=UDim2.new(.94,0,0,52)
local navCap=Instance.new("UISizeConstraint"); navCap.MaxSize=Vector2.new(340,52); navCap.Parent=nav
local menu=U.button(nav,"OpenMenu","Menu",false); menu.Position=UDim2.new(0,4,0,4); menu.Size=UDim2.new(1/3,-7,0,44)
local research=U.button(nav,"Research","Pesquisa ("..Controls.KEYS.inventory..")",true); research.Position=UDim2.new(1/3,3,0,4); research.Size=UDim2.new(1/3,-6,0,44)
local guide=U.button(nav,"Guide","Guia",false); guide.Position=UDim2.new(2/3,3,0,4); guide.Size=UDim2.new(1/3,-7,0,44)
research.Activated:Connect(function() player:SetAttribute("BR_LocalInventoryToggle",not player:GetAttribute("BR_LocalInventoryToggle")) end)
guide.Activated:Connect(function() player:SetAttribute("BR_LocalGuideToggle",not player:GetAttribute("BR_LocalGuideToggle")) end)
-- ART008-R5: lower hotbar, actual P09 property-selection contract (one selection, not 3 equipped).
local slots=Instance.new("Frame"); slots.Name="Properties"; slots.BackgroundTransparency=1; slots.AnchorPoint=Vector2.new(.5,1); slots.Parent=gui
local slotViews={}
local inv=nil
local function gradient(o,a,b)
    local g=Instance.new("UIGradient");g.Color=ColorSequence.new(a,b);g.Rotation=90;g.Parent=o;return g
end
local function stroke(o,c,t)
    local u=Instance.new("UIStroke");u.Color=c;u.Thickness=t;u.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;u.Parent=o;return u
end
local function titleText(parent,name,txt,sz)
    local t=U.label(parent,name,txt,sz);t.TextXAlignment=Enum.TextXAlignment.Center;t.Font=Enum.Font.GothamBold;return t
end
local keys={"","",""}
local function equip(id)
    if not loaded or page~="closed" or player:GetAttribute("BR_LocalInventoryOpen")==true or not P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll")) then return end
    if inv and inv.discovered[id]==true and player:GetAttribute("BR_SelectedKey")~=id then preferenceRemote:FireServer("equip",id) end
end
for i,id in ipairs(P.PROPERTIES) do
    local f=Instance.new("TextButton");f.Name=id;f.Text="";f.AutoButtonColor=false;f.Selectable=true;f.BackgroundColor3=Color3.fromRGB(19,35,65);f.BorderSizePixel=0;f.Parent=slots;U.corner(f)
    gradient(f,Color3.fromRGB(255,255,255),Color3.fromRGB(93,126,175))
    local edge=stroke(f,Color3.fromRGB(128,164,203),1.4)
    local halo=Instance.new("Frame");halo.Name="Halo";halo.BackgroundTransparency=1;halo.Size=UDim2.new(1,8,1,8);halo.Position=UDim2.fromOffset(-4,-4);halo.ZIndex=1;halo.Parent=f;U.corner(halo);local glow=stroke(halo,Color3.fromRGB(44,232,255),3);glow.Transparency=.68;halo.Visible=false
    local gem=U.icon(f,id);gem.Position=UDim2.fromScale(.14,.10);gem.Size=UDim2.fromScale(.72,.65)
    local k=titleText(f,"Key",keys[i],13);k.BackgroundTransparency=0;k.BackgroundColor3=Color3.fromRGB(11,23,45);k.Size=UDim2.fromOffset(22,22);k.Position=UDim2.fromOffset(-4,-5);U.corner(k);stroke(k,Color3.fromRGB(134,179,225),1)
    local name=titleText(f,"Name",({"ELAS","ANTI","PROP"})[i],11);name.Position=UDim2.fromScale(.02,.76);name.Size=UDim2.fromScale(.96,.18)
    local state=titleText(f,"State","",10);state.Size=UDim2.new(1,0,0,15);state.Position=UDim2.new(0,0,1,3)
    local mark=Instance.new("Frame");mark.Name="SelectedMark";mark.AnchorPoint=Vector2.new(.5,.5);mark.Position=UDim2.new(.5,0,1,0);mark.Size=UDim2.fromOffset(9,9);mark.Rotation=45;mark.BackgroundColor3=Color3.fromRGB(50,236,255);mark.BorderSizePixel=0;mark.Visible=false;mark.Parent=f
    local shade=Instance.new("Frame");shade.BackgroundColor3=Color3.fromRGB(5,11,27);shade.BackgroundTransparency=.22;shade.Size=UDim2.fromScale(1,1);shade.Visible=false;shade.ZIndex=5;shade.Parent=f;U.corner(shade)
    local timer=titleText(shade,"Timer","",18);timer.Size=UDim2.fromScale(1,1);timer.ZIndex=6
    f.Activated:Connect(function() equip(id) end)
    slotViews[id]={f=f,edge=edge,halo=halo,gem=gem,k=k,name=name,state=state,mark=mark,shade=shade,timer=timer}
end
-- Click/touch/gamepad selection only; native number keys remain untouched.
-- Level/XP and research credits: only authoritative P09 inventory values.
local profile=U.panelFrame(gui,"ResearchProfile");profile.AnchorPoint=Vector2.new(0,1)
local avatar=Instance.new("ImageLabel");avatar.Name="Avatar";avatar.BackgroundColor3=Color3.fromRGB(15,31,58);avatar.Size=UDim2.fromOffset(44,44);avatar.Position=UDim2.fromOffset(4,4);avatar.Parent=profile;U.corner(avatar);stroke(avatar,U.cyan,1.5)
local lv=U.label(profile,"Level","Nível —",14);lv.Position=UDim2.fromOffset(54,5);lv.Size=UDim2.new(1,-60,0,22);lv.Font=Enum.Font.GothamBold
local xpTrack=Instance.new("Frame");xpTrack.BackgroundColor3=Color3.fromRGB(7,20,43);xpTrack.Position=UDim2.fromOffset(54,31);xpTrack.Size=UDim2.new(1,-63,0,10);xpTrack.Parent=profile;U.corner(xpTrack)
local xpFill=Instance.new("Frame");xpFill.BackgroundColor3=Color3.fromRGB(255,255,255);xpFill.BorderSizePixel=0;xpFill.Size=UDim2.fromScale(0,1);xpFill.Parent=xpTrack;U.corner(xpFill);gradient(xpFill,Color3.fromRGB(42,176,255),Color3.fromRGB(235,101,238)).Rotation=0
local xpLabel=U.label(profile,"XP","",10);xpLabel.Position=UDim2.fromOffset(54,42);xpLabel.Size=UDim2.new(1,-58,0,14)
local credits=U.panelFrame(gui,"ResearchCredits");credits.AnchorPoint=Vector2.new(1,0);credits.Size=UDim2.fromOffset(176,38)
local cr=U.label(credits,"Credits","Pesquisa: —",14);cr.Position=UDim2.fromOffset(12,0);cr.Size=UDim2.new(1,-20,1,0);cr.TextColor3=U.amber;cr.Font=Enum.Font.GothamBold
-- No hard-coded asset id. Roblox resolves player thumbnail itself.
task.spawn(function() local ok,content=pcall(function() return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100) end);if ok and avatar.Parent then avatar.Image=content end end)
local function resizeHUD()
    local w,h=math.max(320,gui.AbsoluteSize.X),math.max(220,gui.AbsoluteSize.Y)
    local touch=UserInputService.PreferredInput==Enum.PreferredInput.Touch
    local compact=touch or w<900 or h<530
    local size=compact and math.clamp(math.floor(w*.085),44,56) or 72
    local gap=compact and 9 or 13
    slots.Size=UDim2.fromOffset(size*3+gap*2,size+18);slots.Position=UDim2.new(.5,0,1,compact and -8 or -12)
    for i,id in ipairs(P.PROPERTIES) do local v=slotViews[id];v.f.Position=UDim2.fromOffset((i-1)*(size+gap),0);v.f.Size=UDim2.fromOffset(size,size);v.k.Visible=false;v.name.TextSize=compact and 9 or 11;v.state.TextSize=compact and 9 or 10 end
    profile.Size=UDim2.fromOffset(compact and 166 or 222,58);profile.Position=UDim2.new(0,10,compact and 0 or 1,compact and 5 or -20);credits.Position=UDim2.new(1,-10,0,compact and 5 or 7);credits.Size=UDim2.fromOffset(compact and 136 or 176,38);cr.TextSize=compact and 11 or 14
    -- Desktop vertical navigation; touch controls remain native and unobstructed.
    if compact then
        nav.AnchorPoint=Vector2.new(.5,0);nav.Position=UDim2.new(.5,0,0,62);nav.Size=UDim2.fromOffset(math.min(w-16,316),46);navCap.MaxSize=Vector2.new(340,52)
        for i,b in ipairs({menu,research,guide}) do b.Position=UDim2.new((i-1)/3,4,0,3);b.Size=UDim2.new(1/3,-8,0,44);b.TextSize=12 end
        top.Position=UDim2.fromOffset(8,112);top.Size=UDim2.fromOffset(math.min(292,w*.42),90);limit.MaxSize=Vector2.new(292,90)
        zone.Size=UDim2.new(1,-16,0,21);zone.TextSize=12;selected.Position=UDim2.fromOffset(8,24);selected.Size=UDim2.new(1,-16,0,34);selected.TextSize=10;feedback.Position=UDim2.fromOffset(8,59);feedback.Size=UDim2.new(1,-16,0,28);feedback.TextSize=10
    else
        nav.AnchorPoint=Vector2.new(0,.5);nav.Position=UDim2.new(0,10,.5,0);nav.Size=UDim2.fromOffset(104,156);navCap.MaxSize=Vector2.new(104,156)
        for i,b in ipairs({menu,research,guide}) do b.Position=UDim2.fromOffset(4,(i-1)*50+4);b.Size=UDim2.new(1,-8,0,44);b.TextSize=13 end
        top.Position=UDim2.fromOffset(10,8);top.Size=UDim2.fromOffset(332,116);limit.MaxSize=Vector2.new(440,116)
        zone.Size=UDim2.new(1,-20,0,24);zone.TextSize=14;selected.Position=UDim2.fromOffset(10,27);selected.Size=UDim2.new(1,-20,0,50);selected.TextSize=13;feedback.Position=UDim2.fromOffset(10,78);feedback.Size=UDim2.new(1,-20,0,34);feedback.TextSize=13
    end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeHUD);UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(resizeHUD);resizeHUD()
local function openMenu()
    if loaded and P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll")) then show(page=="closed" and "home" or "closed") end
end
menu.Activated:Connect(openMenu)
UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode[Controls.KEYS.menu] and not UserInputService:GetFocusedTextBox() then openMenu() end
end)
local function currentZone()
    local char=player.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then return "SECTOR ZERO" end
    local pos=root.Position
    for _,id in ipairs({"LAB","SPAWN","TRAIN"}) do
        local z=C.ZONES[id]
        if math.abs(pos.X-z.x)<=z.width/2 and math.abs(pos.Z-z.z)<=z.depth/2 then
            return "SECTOR ZERO / "..id
        end
    end
    return "SECTOR ZERO / TRÂNSITO"
end
local Http=game:GetService("HttpService")
local toastUntil=0
local toastMessage=""
local function inventory()
    local raw=player:GetAttribute("BR_Inventory")
    if type(raw)~="string" then inv=nil; return end
    local ok,s=pcall(function() return Http:JSONDecode(raw) end)
    inv=ok and P.inventory(s) or nil
end
player:GetAttributeChangedSignal("BR_Inventory"):Connect(inventory)
inventory()
player:GetAttributeChangedSignal("BR_InventoryStatus"):Connect(function()
    local message=player:GetAttribute("BR_InventoryStatus")
    local kind=P.feedback(message)
    if kind=="unlock" or kind=="error" then toastMessage=message; toastUntil=os.clock()+3 end
end)
local function update()
    local mode=player:GetAttribute("BR_DuelMode")
    local blocked=not P.canOpen(mode,player:GetAttribute("BR_Ragdoll"))
    if blocked and page~="closed" and loaded then show("closed") end
    local showingResult=mode=="result" and P.remaining(player:GetAttribute("BR_DuelResultUntil"),workspace:GetServerTimeNow())>0
    local visible=loaded and page=="closed" and mode~="match" and mode~="queue" and not showingResult and player:GetAttribute("BR_LocalInventoryOpen")~=true
    top.Visible=visible; nav.Visible=loaded and page=="closed" and not blocked and not showingResult; slots.Visible=visible and not blocked
    research.Text=(player:GetAttribute("BR_LocalInventoryOpen")==true and "Fechar" or "Pesquisa").." ("..Controls.KEYS.inventory..")"
    local z=currentZone(); zone.Text=z.."  •  BANCADA "..tostring(player:GetAttribute("BR_Station") or "—")
    local now=workspace:GetServerTimeNow()
    local remaining=P.remaining(player:GetAttribute("BR_ReadyAt"),now)
    selected.Text=string.format("Selecionada: %s | Aplicado %s/2: %s\nCombinação: %s • %.1fs",tostring(player:GetAttribute("BR_Selected") or "—"),tostring(player:GetAttribute("BR_AppliedCount") or 0),tostring(player:GetAttribute("BR_Applied") or "—"),tostring(player:GetAttribute("BR_Combo") or "—"),remaining)
    local status=tostring(player:GetAttribute("BR_Status") or "")
    if os.clock()<toastUntil then status=toastMessage end
    if z=="SECTOR ZERO / TRAIN" or player:GetAttribute("BR_Ragdoll")==true then
        status=tostring(player:GetAttribute("BR_ImpactStatus") or status).." • Proteção "..string.format("%.1fs",P.remaining(player:GetAttribute("BR_ImpactReadyAt"),now))
    end
    local kind=P.feedback(status)
    feedback.TextColor3=kind=="error" and U.amber or (kind=="success" and U.green or (kind=="unlock" and U.cyan or U.muted))
    feedback.Text=status
    local profileStatus=player:GetAttribute("BR_ProfileStatus")
    if type(profileStatus)=="string" and string.find(profileStatus,"pendente",1,true) then feedback.Text=profileStatus; feedback.TextColor3=U.amber end
    profile.Visible=visible;credits.Visible=visible
    local appliedKey=player:GetAttribute("BR_AppliedKey") or ""
    local applied=P.components(appliedKey) or {}
    local selectedKey=player:GetAttribute("BR_SelectedKey") or ""
    local core=workspace:FindFirstChild("BR_Prototype")
    local cube=core and core:FindFirstChild("Cube_"..player.UserId)
    local running=cube and cube:IsA("BasePart") and not cube.Anchored and cube:GetAttribute("BR_RecipeKey")==appliedKey
    lv.Text=inv and ("Nível "..tostring(inv.level)) or "Nível —"
    xpFill.Size=UDim2.fromScale(inv and math.clamp(P.progress(inv) or 0,0,1) or 0,1)
    xpLabel.Text=inv and (tostring(inv.xp).." / "..tostring(inv.nextLevelXP).." XP") or ""
    cr.Text=inv and ("Pesquisa: "..tostring(inv.credits)) or "Pesquisa: —"
    for id,v in pairs(slotViews) do
        local available=inv~=nil and inv.discovered[id]==true
        local chosen=selectedKey==id
        local equipped=inv~=nil and inv.equipped==id
        local isApplied=table.find(applied,id)~=nil
        v.f.Active=available and not blocked;v.f.Selectable=v.f.Active
        v.f.BackgroundColor3=chosen and Color3.fromRGB(28,59,103) or Color3.fromRGB(19,35,65)
        v.edge.Color=chosen and Color3.fromRGB(50,236,255) or (equipped and U.amber or Color3.fromRGB(115,146,185));v.edge.Thickness=chosen and 2.8 or 1.3
        v.halo.Visible=chosen;v.mark.Visible=chosen
        v.gem.Visible=available -- preserve approved icon; locked state not a fake unlock
        v.name.TextColor3=available and U.text or U.muted
        v.state.Text=not available and "BLOQ." or (chosen and "SELECIONADO" or (equipped and "EQUIPADO" or (isApplied and (running and "EM TESTE" or "APLICADO") or "DISPONÍVEL")))
        v.state.TextColor3=chosen and U.cyan or (isApplied and running and U.green or (equipped and U.amber or U.muted))
        v.shade.Visible=not available or (isApplied and remaining>0)
        v.timer.Text=not available and "—" or string.format("%.1fs",remaining)
        -- BR_ReadyAt is the station cooldown; no fabricated per-power timer or active duration.
    end
end
top.Visible=false; nav.Visible=false; slots.Visible=false; profile.Visible=false; credits.Visible=false
preferences(); show("loading")
task.spawn(function()
    -- Readiness is real, not a fabricated percentage. Timeout allows a functional retry/continue.
    local deadline=os.clock()+30
    repeat
        local world=workspace:FindFirstChild("BR_Prototype")
        if world and world:FindFirstChild("SectorZero") and inv then loaded=true; break end
        task.wait(.2)
    until os.clock()>=deadline
    local ready=loaded
    loaded=true; show("home")
    if not ready then subtitle.Text="Mundo ou perfil ainda indisponíveis. Experimentos aguardam perfil seguro." end
end)
script.Destroying:Connect(function() navGui:Destroy(); gui:Destroy() end)
task.spawn(function() while gui.Parent do update(); task.wait(.2) end end)
]====]},
    {parent = sp, class = "LocalScript", name = "InputAudit", source = [====[
-- Studio-only diagnostic. Does not bind, sink, disable or override native actions.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local player=Players.LocalPlayer
task.delay(4,function()
    if not player.Parent then return end
    print("[BR P09] INPUT AUDIT — inspect F9 > Action Bindings too")
    for name,info in pairs(CAS:GetAllBoundActionInfo()) do
        local names={}
        for _,input in pairs(info.inputTypes or {}) do table.insert(names,tostring(input)) end
        print("[BR P09] CAS",name,table.concat(names,", "))
    end
    local scripts=player:FindFirstChild("PlayerScripts")
    if scripts then
        local module=scripts:FindFirstChild("PlayerModule")
        print("[BR P09] PlayerModule present",module~=nil,"CameraModule present",module~=nil and module:FindFirstChild("CameraModule",true)~=nil)
        for _,item in ipairs(scripts:GetDescendants()) do
            if item:IsA("InputContext") or item:IsA("InputAction") or item:IsA("InputBinding") then print("[BR P09] IAS",item:GetFullName()) end
        end
    end
    local ok,enabled=pcall(function() return workspace.PlayerScriptsUseInputActionSystem end)
    print("[BR P09] IAS workspace setting",ok and tostring(enabled) or "unavailable")
end)
]====]},
    {parent = sp, class = "LocalScript", name = "Interaction", source = [====[
-- Native prompt presentation, client-only filtering and a server-confirmed tutorial.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("ControlConfig"))
local U=require(shared:WaitForChild("PresentationUI"))
local P=require(shared:WaitForChild("PresentationRules"))
local world=workspace:WaitForChild("BR_Prototype")
local prompts={}
local signs={}
local connections={}
local function connect(signal,fn) local c=signal:Connect(fn); table.insert(connections,c) end
local function blocked()
    return player:GetAttribute("BR_LocalMenuOpen")==true or player:GetAttribute("BR_LocalInventoryOpen")==true
        or not P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll"))
        or player:GetAttribute("BR_Inventory")==nil
end
local function refresh()
    local closed=blocked()
    local count=player:GetAttribute("BR_AppliedCount") or 0
    local applicable=player:GetAttribute("BR_SelectedApplicable")==true
    for prompt in pairs(prompts) do
        local kind=prompt:GetAttribute("BR_PromptKind")
        local owner=prompt:GetAttribute("BR_OwnerUserId") or 0
        local visible=C.visible(kind,owner,player.UserId,applicable,count,closed)
        if kind=="reset" then visible=visible and (count>0 or player:GetAttribute("BR_SelectedKey")~="") end
        prompt.Enabled=visible==true
    end
    for sign in pairs(signs) do
        local parent=sign.Parent
        local owner=parent and parent:GetAttribute("BR_OwnerUserId")
        if owner~=nil then sign.Enabled=owner==player.UserId end
    end
end
local function track(item)
    if item:IsA("ProximityPrompt") and item:GetAttribute("BR_PromptKind") then prompts[item]=true end
    if item:IsA("BillboardGui") and item.Name=="BR_ObjectSign" and item.Parent and (string.sub(item.Parent.Name,1,9)=="Activate_" or string.sub(item.Parent.Name,1,6)=="Reset_") then signs[item]=true end
end
connect(world.DescendantAdded,function(item)
    if item:IsA("ProximityPrompt") or item:IsA("BillboardGui") then
        task.defer(function() if item:IsDescendantOf(world) then track(item); refresh() end end)
    end
end)
connect(world.DescendantRemoving,function(item) prompts[item]=nil; signs[item]=nil end)
for _,item in ipairs(world:GetDescendants()) do track(item) end
for _,name in ipairs({"BR_LocalMenuOpen","BR_LocalInventoryOpen","BR_DuelMode","BR_Ragdoll","BR_Inventory","BR_SelectedKey","BR_SelectedApplicable","BR_AppliedCount"}) do
    connect(player:GetAttributeChangedSignal(name),refresh)
end
local gui=Instance.new("ScreenGui"); gui.Name="BR_Tutorial"; gui.ResetOnSpawn=false; gui.DisplayOrder=2
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; gui.ClipToDeviceSafeArea=true; gui.Parent=player:WaitForChild("PlayerGui")
local card=U.panelFrame(gui,"Guide"); card.AnchorPoint=Vector2.new(.5,1); card.Position=UDim2.new(.5,0,1,-104); card.Size=UDim2.new(.60,0,0,72)
local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(360,72); cap.Parent=card
local title=U.label(card,"Title","PRIMEIRO EXPERIMENTO",12); title.TextColor3=U.cyan; title.Position=UDim2.fromOffset(8,3); title.Size=UDim2.new(1,-16,0,20)
local instruction=U.label(card,"Instruction","",14); instruction.Position=UDim2.fromOffset(8,23); instruction.Size=UDim2.new(1,-16,0,44)
local marker=Instance.new("BillboardGui"); marker.Name="BR_GuideMarker"; marker.Size=UDim2.fromOffset(116,32); marker.StudsOffset=Vector3.new(0,7,0); marker.AlwaysOnTop=true; marker.MaxDistance=250; marker.Parent=gui
local arrow=U.label(marker,"Arrow","↓ OBJETIVO",14); arrow.TextColor3=U.cyan; arrow.TextStrokeTransparency=.25; arrow.TextXAlignment=Enum.TextXAlignment.Center; arrow.Size=UDim2.fromScale(1,1)
local names={Elasticity="Elasticidade",Antigravity="Antigravidade",Propulsion="Propulsão"}
local hidden=false
local lastStep=nil
local completedAt=0
local initialized=false
local Http=game:GetService("HttpService")
local function hint(action)
    local input=UserInputService.PreferredInput
    if input==Enum.PreferredInput.Touch then return "toque no comando" end
    if input==Enum.PreferredInput.Gamepad then return action=="activate" and "Y / triângulo" or "X / quadrado" end
    return C.KEYS[action] or "E"
end
local function update()
    if gui.AbsoluteSize.Y<530 then
        card.AnchorPoint=Vector2.new(1,0);card.Position=UDim2.new(1,-8,0,112);card.Size=UDim2.new(.48,0,0,72)
    else
        card.AnchorPoint=Vector2.new(.5,1);card.Position=UDim2.new(.5,0,1,-104);card.Size=UDim2.new(.60,0,0,72)
    end
    local step=player:GetAttribute("BR_TutorialStep") or 0
    if not initialized then
        local raw=player:GetAttribute("BR_Inventory")
        if type(raw)=="string" then
            local ok,s=pcall(function() return Http:JSONDecode(raw) end)
            if ok and P.inventory(s) then hidden=s.completed.combined_activation==true; initialized=true end
        end
    end
    if step~=lastStep then
        if lastStep~=nil then hidden=false end
        lastStep=step
        if step==5 then completedAt=os.clock() end
    end
    local visible=not blocked() and not hidden and (step<5 or os.clock()-completedAt<8)
    card.Visible=visible; marker.Enabled=visible and step<5
    if not visible then return end
    local station=player:GetAttribute("BR_Station")
    if not station then
        title.Text="AGUARDANDO BANCADA"; instruction.Text="O laboratório está cheio. Aguarde uma bancada livre."; marker.Adornee=nil; return
    end
    local count=player:GetAttribute("BR_AppliedCount") or 0
    local applied=player:GetAttribute("BR_AppliedKey") or ""
    local goal,id=C.goal(step,count,player:GetAttribute("BR_SelectedKey") or "",player:GetAttribute("BR_SelectedApplicable")==true,applied)
    title.Text=step>=5 and "EXPERIMENTO CONCLUÍDO" or string.format("PRIMEIRO EXPERIMENTO • %d/5",step+1)
    title.TextColor3=step>=5 and U.green or U.cyan
    local target
    if goal=="source" then
        target=world:FindFirstChild("Source_"..id)
        instruction.Text=(step>=3 and "Combine: extraia uma propriedade diferente. " or "Siga a ponte até o laboratório. ")..names[id].." • "..hint("extract")
    elseif goal=="apply" then
        target=world:FindFirstChild("Console_"..player.UserId)
        instruction.Text=(count==1 and "Adicione a segunda propriedade" or "Aplique a propriedade").." na bancada "..station.." • "..hint("apply")
    elseif goal=="activate" then
        target=world:FindFirstChild("Activate_"..player.UserId)
        local ready=P.remaining(player:GetAttribute("BR_ReadyAt"),workspace:GetServerTimeNow())
        instruction.Text=(count==2 and "Ative a combinação!" or "Ative e observe o cubo!").." • "..hint("activate")..(ready>0 and string.format(" • aguarde %.1fs",ready) or "")
    elseif goal=="reset" then
        target=world:FindFirstChild("Reset_"..player.UserId)
        instruction.Text="Reinicie a bancada para começar com uma propriedade • "..hint("reset")
    else instruction.Text="Você combinou e ativou propriedades. Veja suas receitas em Pesquisa." end
    marker.Adornee=target and target:IsA("BasePart") and target or nil
end
connect(player:GetAttributeChangedSignal("BR_LocalGuideToggle"),function()
    hidden=not hidden
    if not hidden and lastStep==5 then completedAt=os.clock() end
    update()
end)
connect(UserInputService:GetPropertyChangedSignal("PreferredInput"),update)
task.spawn(function() while gui.Parent do update(); task.wait(.25) end end)
script.Destroying:Connect(function()
    for _,c in ipairs(connections) do c:Disconnect() end
    for prompt in pairs(prompts) do if prompt.Parent then prompt.Enabled=true end end
    for sign in pairs(signs) do if sign.Parent then sign.Enabled=true end end
    gui:Destroy()
end)
refresh()
]====]},
    {parent = sp, class = "LocalScript", name = "Inventory", source = [====[
-- P05 inventory view. Client sends only equip intent; all rewards and ownership are server-side.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local HttpService=game:GetService("HttpService")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local Presentation=require(shared:WaitForChild("InventoryPresentation"))
local P=require(shared:WaitForChild("PresentationRules"))
local C=require(shared:WaitForChild("ControlConfig"))
local GuiService=game:GetService("GuiService")
local U=require(shared:WaitForChild("PresentationUI"))
local remote=shared:WaitForChild("BR_InventoryAction")
local gui=Instance.new("ScreenGui")
gui.Name="BR_InventoryHUD"
gui.ResetOnSpawn=false
gui.DisplayOrder=5
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; gui.ClipToDeviceSafeArea=true
gui.Parent=player:WaitForChild("PlayerGui")
local function rounded(object,radius)
    local c=Instance.new("UICorner")
    c.CornerRadius=UDim.new(0,6)
    c.Parent=object
end
local function text(parent,name,value,size,color)
    local t=Instance.new("TextLabel")
    t.Name=name; t.Text=value
    t.BackgroundTransparency=1; t.TextColor3=color
    t.Font=Enum.Font.GothamMedium; t.TextSize=size
    t.TextWrapped=true; t.TextXAlignment=Enum.TextXAlignment.Left
    t.Parent=parent
    return t
end
local function button(parent,name,value,color)
    local b=Instance.new("TextButton")
    b.Name=name; b.Text=value
    b.Font=Enum.Font.GothamBold; b.TextSize=15
    b.TextColor3=Color3.fromRGB(245,248,255)
    b.BackgroundColor3=color; b.TextWrapped=true
    b.Selectable=true; b.Parent=parent; rounded(b,8)
    return b
end
local white=U.text
local muted=U.muted
local blue=U.edge
local toggle=button(gui,"Toggle","Inventário (B)",blue)
toggle.AnchorPoint=Vector2.new(1,0)
toggle.Position=UDim2.new(1,-8,0,60); toggle.Size=UDim2.fromOffset(84,48)
toggle.Text="Pesquisa ("..C.KEYS.inventory..")"
toggle.Visible=false
local panel=Instance.new("Frame")
panel.Name="InventoryPanel"
panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.Position=UDim2.new(.5,0,.5,28)
panel.Size=UDim2.new(.94,0,.94,-64)
panel.BackgroundColor3=U.bg
panel.Visible=false
panel.Parent=gui; rounded(panel,12)
local limit=Instance.new("UISizeConstraint")
limit.MaxSize=Vector2.new(620,640); limit.Parent=panel
local header=text(panel,"Header","INVENTÁRIO",19,white)
header.Position=UDim2.fromOffset(12,6); header.Size=UDim2.new(1,-70,0,34)
local close=button(panel,"Close","X",Color3.fromRGB(80,90,110))
close.Position=UDim2.new(1,-56,0,6); close.Size=UDim2.fromOffset(48,44)
local summary=text(panel,"Progress","Carregando…",15,white)
summary.Position=UDim2.fromOffset(12,46); summary.Size=UDim2.new(1,-24,0,44)
local track=Instance.new("Frame")
track.Position=UDim2.fromOffset(12,94); track.Size=UDim2.new(1,-24,0,8)
track.BackgroundColor3=Color3.fromRGB(45,58,80); track.Parent=panel; rounded(track,4)
local fill=Instance.new("Frame")
fill.Size=UDim2.fromScale(0,1); fill.BackgroundColor3=U.cyan
fill.Parent=track; rounded(fill,4)
local status=text(panel,"Status","",13,muted)
status.Position=UDim2.fromOffset(12,105); status.Size=UDim2.new(1,-24,0,38)
local scroll=Instance.new("ScrollingFrame")
scroll.Name="Items"; scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0
scroll.Position=UDim2.fromOffset(10,106); scroll.Size=UDim2.new(1,-20,1,-116)
scroll.CanvasSize=UDim2.new(); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
scroll.ScrollBarThickness=6; scroll.Parent=panel
local list=Instance.new("UIListLayout")
list.Padding=UDim.new(0,5); list.SortOrder=Enum.SortOrder.LayoutOrder; list.Parent=scroll
-- Scroll telemetry with item content; small landscape screens retain usable item area.
summary.Parent=scroll; summary.LayoutOrder=-3; summary.Size=UDim2.new(1,-8,0,48)
track.Parent=scroll; track.LayoutOrder=-2; track.Size=UDim2.new(1,-8,0,8); track.Visible=false
status.Parent=scroll; status.LayoutOrder=-1; status.Size=UDim2.new(1,-8,0,44)
local rows={}
local headings={}
local view="items"
local itemsTab=button(panel,"ItemsTab","Inventário",U.edge)
itemsTab.Position=UDim2.new(0,12,0,56); itemsTab.Size=UDim2.new(.5,-16,0,44)
local progressTab=button(panel,"ProgressTab","Progressão",U.edge)
progressTab.Position=UDim2.new(.5,4,0,56); progressTab.Size=UDim2.new(.5,-16,0,44)
local order=0
local function heading(label,category)
    order+=1
    local t=text(scroll,"Heading",label,16,white)
    t.LayoutOrder=order; t.Size=UDim2.new(1,-8,0,28)
    headings[category]=t
end
local function addRow(category,id,def)
    order+=1
    local row=Instance.new("Frame")
    row.Name=id; row.LayoutOrder=order; row.Size=UDim2.new(1,-8,0,68)
    row.BackgroundColor3=U.panel; row.Parent=scroll; rounded(row,8)
    if category=="challenges" then
        local glyph=text(row,"Glyph",def.glyph,17,U.cyan)
        glyph.Position=UDim2.fromOffset(8,13); glyph.Size=UDim2.fromOffset(36,42)
    else
        local icon=U.icon(row,id); icon.Position=UDim2.fromOffset(8,18); icon.Size=UDim2.fromOffset(36,32)
    end
    local details=text(row,"Details",def.label,14,white)
    details.Position=UDim2.fromOffset(50,4)
    details.Size=UDim2.new(1,category=="properties" and -157 or -58,1,-8)
    local b=nil
    if category=="properties" then
        b=button(row,"Equip","Bloqueado",blue)
        b.Position=UDim2.new(1,-102,0.5,-21); b.Size=UDim2.fromOffset(94,44)
        b.Active=false; b.AutoButtonColor=false
        b.Activated:Connect(function()
            if b.Active and panel.Visible then remote:FireServer("equip",id) end
        end)
    end
    rows[id]={frame=row,category=category,details=details,button=b,def=def}
end
heading("PROPRIEDADES","properties")
for _,id in ipairs({"Elasticity","Antigravity","Propulsion"}) do addRow("properties",id,Presentation.properties[id]) end
heading("RECEITAS DESCOBERTAS","recipes")
for _,id in ipairs({"Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"}) do addRow("recipes",id,Presentation.recipes[id]) end
heading("DESAFIOS INTRODUTÓRIOS","challenges")
for _,id in ipairs({"first_discovery","first_activation","explore_beacon","first_recipe","combined_activation"}) do addRow("challenges",id,Presentation.challenges[id]) end

local function setVisible(visible)
    panel.Visible=visible
    if player:GetAttribute("BR_LocalInventoryOpen")~=visible then player:SetAttribute("BR_LocalInventoryOpen",visible) end
    if visible then
        U.animate(panel,player:GetAttribute("BR_LocalReducedMotion")==true)
        if UserInputService.PreferredInput==Enum.PreferredInput.Gamepad then GuiService.SelectedObject=itemsTab end
    elseif GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then GuiService.SelectedObject=nil end
end
local function refresh()
    local blocked=not P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll")) or player:GetAttribute("BR_LocalMenuOpen")==true
    gui.Enabled=not blocked
    if blocked then setVisible(false) end
    local encoded=player:GetAttribute("BR_Inventory")
    local ok,s=pcall(function() return HttpService:JSONDecode(encoded) end)
    if not ok or not P.inventory(s) then
        summary.Text=type(encoded)=="string" and "Dados de pesquisa indisponíveis." or "Aguardando dados…"
        track.Visible=false; status.Text=""
        for _,row in pairs(rows) do
            row.frame.Visible=(view=="items" and row.category~="challenges") or (view=="progress" and row.category=="challenges")
            row.details.Text=row.def.label.." • Aguardando dados"
            if row.button then row.button.Active=false; row.button.AutoButtonColor=false; row.button.Text="Indisponível" end
        end
        return
    end
    summary.Text=string.format("Nível %d • %d XP / %d XP\nCréditos de pesquisa: %d (sem loja)",s.level,s.xp,s.nextLevelXP,s.credits)
    local ratio=P.progress(s)
    track.Visible=ratio~=nil
    fill.Size=UDim2.fromScale(ratio or 0,1)
    status.Text=tostring(player:GetAttribute("BR_InventoryStatus") or "")
    local kind=P.feedback(status.Text)
    status.TextColor3=kind=="error" and U.amber or (kind=="unlock" and U.cyan or muted)
    for id,row in pairs(rows) do
        local unlocked=false
        local stateText=""
        if row.category=="properties" then
            unlocked=s.discovered[id]==true
            local equipped=s.equipped==id
            stateText=equipped and "EQUIPADO" or (unlocked and "Descoberto" or "Não descoberto")
            row.button.Text=equipped and "Equipado" or (unlocked and "Equipar" or "Bloqueado")
            row.button.Active=unlocked and not equipped and not blocked
            row.button.AutoButtonColor=row.button.Active
        elseif row.category=="recipes" then
            unlocked=s.recipes[id]==true
            stateText=unlocked and "Registrada" or "Não registrada"
        else
            unlocked=s.completed[id]==true
            stateText=unlocked and "Concluído" or "Pendente"
        end
        row.frame.Visible=(view=="items" and row.category~="challenges") or (view=="progress" and row.category=="challenges")
        row.details.TextColor3=unlocked and U.text or U.muted
        row.details.Text=row.def.label.." • "..stateText.."\n"..row.def.description
    end
end
local function changeVisibility()
    if gui.Enabled then setVisible(not panel.Visible) end
end
local function switch(nextView)
    view=nextView; scroll.CanvasPosition=Vector2.zero
    for category,h in pairs(headings) do h.Visible=(view=="progress")==(category=="challenges") end
    refresh()
end
itemsTab.Activated:Connect(function() switch("items") end)
progressTab.Activated:Connect(function() switch("progress") end)
toggle.Activated:Connect(changeVisibility)
player:GetAttributeChangedSignal("BR_LocalInventoryToggle"):Connect(changeVisibility)
close.Activated:Connect(function() setVisible(false) end)
UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode[C.KEYS.inventory] and not UserInputService:GetFocusedTextBox() then changeVisibility() end
end)
for _,name in ipairs({"BR_Inventory","BR_InventoryStatus","BR_DuelMode","BR_Ragdoll","BR_LocalMenuOpen"}) do
    player:GetAttributeChangedSignal(name):Connect(refresh)
end
switch("items")
]====]},
    {parent = sp, class = "LocalScript", name = "R5WorldFX", source = [====[
-- ART008-R5 / native client cosmetics on P09 CORE; no changes to physics, remote, or inventory authority.
local Players=game:GetService("Players");local Lighting=game:GetService("Lighting");local Run=game:GetService("RunService")
local player=Players.LocalPlayer;local world=workspace:WaitForChild("BR_Prototype")
local root=Instance.new("Folder");root.Name="ART008_R5_LocalFX";root.Parent=workspace
local function effect(class,name) local x=Instance.new(class);x.Name=name;x.Parent=Lighting;return x end
local bloom=effect("BloomEffect","R5LocalBloom");local correction=effect("ColorCorrectionEffect","R5LocalColor");correction.Saturation=.11;correction.Contrast=.06
local function part(name,size,cf,color,material)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=root;return p
end
local sources={};local function attach(p)
 if not p:IsA("BasePart") or sources[p] or not p:IsDescendantOf(world) then return end
 local key=p:GetAttribute("BR_VisualKey");if type(key)~="string" or not string.match(key,"^property%.") then return end
 local obj={parts={},phase=0,source=p}
 local c=p.Color;local center=p.Position
 local lamp=part("Emitter",Vector3.new(.15,.15,.15),CFrame.new(center+Vector3.new(0,2,0)),c,Enum.Material.Neon);lamp.Transparency=1;table.insert(obj.parts,lamp)
 local l=Instance.new("PointLight");l.Name="R5SourceLight";l.Color=c;l.Range=13;l.Brightness=.8;l.Shadows=false;l.Parent=lamp;obj.light=l
 for i=1,12 do local a=(i-1)*math.pi/6;local v=Vector3.new(math.cos(a)*4,0,math.sin(a)*4);local q=part("Orbital",Vector3.new(.11,.11,1.95),CFrame.lookAt(center+v,center+v+Vector3.new(-math.sin(a),0,math.cos(a))),c,Enum.Material.Neon);table.insert(obj.parts,q) end
 sources[p]=obj
end
for _,p in ipairs(world:GetDescendants()) do attach(p) end
local added=world.DescendantAdded:Connect(function(o) if o:IsA("BasePart") then task.defer(attach,o) end end)
local function quality()
 local q=player:GetAttribute("BR_LocalQuality") or "low";local reduced=player:GetAttribute("BR_LocalReducedMotion")==true
 bloom.Intensity=q=="high" and .58 or (q=="medium" and .38 or .23);bloom.Size=q=="high" and 26 or 18;bloom.Threshold=1.15
 for _,s in pairs(sources) do s.light.Enabled=q~="low";s.light.Brightness=q=="high" and 1.2 or .6 end
 return reduced,q
end
local reduced,q=quality();local pref=player:GetAttributeChangedSignal("BR_LocalQuality"):Connect(function() reduced,q=quality() end);local motion=player:GetAttributeChangedSignal("BR_LocalReducedMotion"):Connect(function() reduced,q=quality() end)
local elapsed=0;local heartbeat=Run.RenderStepped:Connect(function(dt)
 elapsed+=dt;if elapsed<(q=="low" and .125 or .05) then return end;local step=elapsed;elapsed=0
 for p,s in pairs(sources) do
  if not p:IsDescendantOf(world) then for _,v in ipairs(s.parts) do v:Destroy() end;sources[p]=nil
  else
   local center=p.Position+Vector3.new(0,1.2,0);s.parts[1].Position=center
   if not reduced then s.phase+=step*.22 end
   for j=2,#s.parts do local a=(j-2)*math.pi/6+s.phase;local v=Vector3.new(math.cos(a)*4,0,math.sin(a)*4);local d=Vector3.new(-math.sin(a),0,math.cos(a));s.parts[j].CFrame=CFrame.lookAt(center+v,center+v+d) end
  end
 end
end)
script.Destroying:Connect(function() heartbeat:Disconnect();added:Disconnect();pref:Disconnect();motion:Disconnect();root:Destroy();bloom:Destroy();correction:Destroy() end)
]====]},
    {parent = ss, class = "ModuleScript", name = "ActionGuard", source = [====[
-- Server observations; never trust local attributes or client-reported positions/targets.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local R=require(script.Parent:WaitForChild("SecurityRules"))
local G={}
local records={}
local exempt,competitive
local function live(p)
    if p.Parent~=Players then return nil end
    local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
    local r=c and c:FindFirstChild("HumanoidRootPart")
    if not h or h.Health<=0 or not r or not r:IsA("BasePart") or r.Anchored then return nil end
    return r,h
end
function G.rebase(p)
    records[p]=nil -- trusted server teleport or recovery only
end
local function sample(p)
    local root,hum=live(p)
    if not root then records[p]=nil; return false end
    local pos=root.Position; local now=os.clock()
    if not R.vector(pos.X,pos.Y,pos.Z) then return false end
    local v=root.AssemblyLinearVelocity
    if not R.vector(v.X,v.Y,v.Z) then return false end
    local s=records[p]
    if not s or s.root~=root then
        records[p]={root=root,pos=pos,at=now,observedAt=now,credit=12,blockedUntil=0,groundAt=now,ground=hum.FloorMaterial~=Enum.Material.Air and root.CFrame or nil}
        return true
    end
    local dt=now-s.at
    local observationGap=now-s.observedAt
    s.observedAt=now
    local bypass=exempt and exempt(p) or false
    if bypass then
        s.pos=pos; s.at=now; s.credit=12; s.blockedUntil=0; s.suspect=nil; s.ground=nil
        return true
    end
    if dt<=0 then return now>=s.blockedUntil and not s.suspect end
    local dx,dz=pos.X-s.pos.X,pos.Z-s.pos.Z
    -- A stale trusted baseline is not a genuine scheduler gap.
    local effectiveDt=observationGap>1.5 and dt or math.min(dt,1.5)
    local ok,credit=R.travel(dx,dz,effectiveDt,hum.WalkSpeed,s.credit)
    if not ok or not R.vertical(pos.Y-s.pos.Y,effectiveDt) then
        s.suspect=s.suspect or now
        s.blockedUntil=now+1.5
        -- Do not accept an implausible destination as the new baseline.
        -- Only correct outside competition, after sustained evidence and from a recent grounded sample.
        if now-s.suspect>=.75 and s.ground and now-s.groundAt<=3 and v.Y>=-25 and not (competitive and competitive(p)) then
            local char=p.Character
            if char and root.Parent==char then
                local corrected=pcall(function()
                    local relative=root.CFrame:ToObjectSpace(char:GetPivot())
                    char:PivotTo(s.ground*relative)
                    root.AssemblyLinearVelocity=Vector3.zero; root.AssemblyAngularVelocity=Vector3.zero
                end)
                if corrected then s.pos=root.Position; s.at=now; s.credit=12; s.suspect=nil end
            end
        end
        return false
    end
    if s.suspect then
        if observationGap>1.5 then
            -- Long server scheduling gaps without an established trusted ground
            -- cannot prove cheating. Keep the temporary action quarantine.
            s.suspect=nil
        elseif math.abs(dx)+math.abs(dz)+math.max(0,pos.Y-s.pos.Y)>4 then return false
        else s.suspect=nil end
    end
    s.pos=pos; s.at=now; s.credit=credit
    if hum.FloorMaterial~=Enum.Material.Air then s.ground=root.CFrame; s.groundAt=now end
    return now>=s.blockedUntil
end
function G.allowed(p)
    return sample(p)
end
function G.near(p,target,range)
    local root=live(p)
    if not root or not target or not target:IsA("BasePart") or not target.Anchored or not target:IsDescendantOf(workspace) then return false end
    return R.distance((root.Position-target.Position).Magnitude,range) and G.allowed(p)
end
function G.start(legitimate,inCompetition)
    exempt=legitimate; competitive=inCompetition
    Players.PlayerRemoving:Connect(function(p) records[p]=nil end)
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt
        if elapsed<.25 then return end
        elapsed=0
        for _,p in ipairs(Players:GetPlayers()) do sample(p) end
    end)
end
return table.freeze(G)
]====]},
    {parent = ss, class = "ModuleScript", name = "AlphaAccess", source = [====[
-- Pure access policy. Studio remains isolated; hosted alpha is explicitly allowlisted.
local A={}
local function id(n)
    return type(n)=="number" and n>0 and n<=9007199254740991 and n%1==0
end
function A.parse(raw)
    if type(raw)~="string" or #raw>512 or not raw:match("^%d[%d, ]*$") then return nil end
    local out,n={},0
    for token in raw:gmatch("[^,]+") do
        local trimmed=token:match("^%s*(%d+)%s*$")
        local value=trimmed and tonumber(trimmed)
        if not id(value) or out[value] then return nil end
        out[value]=true; n=n+1
        if n>8 then return nil end
    end
    -- Reject empty comma elements, including trailing commas.
    local _,commas=raw:gsub(",","")
    if n~=commas+1 then return nil end
    return out
end
function A.allowed(studio,settings,universe,place,user)
    if studio==true then return true end
    if type(settings)~="table" or settings.enabled~=true or not id(universe) or not id(place)
        or not id(user) or settings.universe~=universe or settings.place~=place then return false end
    local list=A.parse(settings.users)
    return list~=nil and list[user]==true
end
return table.freeze(A)
]====]},
    {parent = ss, class = "ModuleScript", name = "AlphaSession", source = [====[
-- Read immutable-at-start server-only settings; never trust a client attribute.
local RunService=game:GetService("RunService")
local ServerStorage=game:GetService("ServerStorage")
local Access=require(script.Parent:WaitForChild("AlphaAccess"))
local config=ServerStorage:FindFirstChild("BR_Alpha01Access")
local settings=nil
if config and config:IsA("Folder") then
    settings={enabled=config:GetAttribute("Enabled"),universe=config:GetAttribute("UniverseId"),
        place=config:GetAttribute("PlaceId"),users=config:GetAttribute("UserIds")}
end
local studio=RunService:IsStudio()
local universe,place=game.GameId,game.PlaceId
local A={}
function A.allowed(player)
    return Access.allowed(studio,settings,universe,place,player.UserId)
end
return table.freeze(A)
]====]},
    {parent = ss, class = "ModuleScript", name = "AlphaWorld", source = [====[
-- ART008 R5 subset: native geometry approximations based on the supplied model generator.
-- Exact mesh templates are optional, local, approved imports. Never execute the isolated installer.
local Storage=game:GetService("ServerStorage")
local Lighting=game:GetService("Lighting")
local Region=require(script.Parent:WaitForChild("RegionService"))
local A={}
local colors={navy={35,52,87},navy2={23,39,67},metal={99,117,152},steel={139,157,181},white={248,242,240},cream={239,230,211},cyan={22,243,255},orange={255,170,40},purple={224,84,255},blue={54,167,255},red={255,80,107},screen={22,101,174},glass={138,219,246},water={73,183,209}}
-- ID, pivot (studs), yaw, scale, original GLB bounds size and centre. Selected from R5;
-- fountain, towers and lab consoles relocated/rescaled to preserve P09 lanes and spawn.
local specs={
 {"R5_FOUNTAIN",-21,12.03,-189,0,.42,{33.94,5.263,33.94},{0,2.631,0}},
 {"R5_TOWER1",62,12,-122,0,.85,{35,65.45,31},{0,32.725,0}},
 {"R5_TOWER2",-65,12,-123,0,.85,{32,82.45,27},{0,41.225,0}},
 {"R5_LAB_PIPE",-36,29,-28,90,.8,{16.3,10.1,2.3},{0,5.05,0}},
 {"R5_LAB_PIPE",36,29,28,90,.8,{16.3,10.1,2.3},{0,5.05,0}},
 {"R5_LAB_CONSOLE",-46,16,0,90,.65,{9,6.85,4.785},{0,3.425,-.0425}},
 {"R5_LAB_CONSOLE",46,16,0,-90,.65,{9,6.85,4.785},{0,3.425,-.0425}},
 {"R5_ARENA_BLUE",-192,16,32,90,.86,{14,12,2.01},{0,6,-.205}},
 {"R5_ARENA_RED",-128,16,32,-90,.86,{14,12,2.01},{0,6,-.205}},
}
local function vec(t) return Vector3.new(t[1],t[2],t[3]) end
local function tint(key) local c=colors[key]; return Color3.fromRGB(c[1],c[2],c[3]) end
local function native(m,s)
    local id,scale=s[1],s[6]
    local base=CFrame.new(s[2],s[3],s[4])*CFrame.Angles(0,math.rad(s[5]),0)
    local n=0
    local function piece(size,cf,key,mat,shape)
        local p=Instance.new("Part"); p.Name=id.."_Native"; p.Size=size*scale
        p.CFrame=base*CFrame.new(cf.Position*scale)*cf.Rotation
        p.Color=tint(key); p.Material=Enum.Material[mat or "Metal"]
        if shape then p.Shape=Enum.PartType[shape] end
        p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
        p:SetAttribute("BR_Decoration",true);p:SetAttribute("BR_GraphicDetail",false);p.Parent=m;n+=1
        return p
    end
    local function box(x,y,z,sx,sy,sz,k,mat) return piece(Vector3.new(sx,sy,sz),CFrame.new(x,y,z),k,mat) end
    local function bar(a,b,w,h,k,mat)
        a=vec(a);b=vec(b);local direction=(b-a).Unit;local up=math.abs(direction.Y)>.98 and Vector3.zAxis or Vector3.yAxis
        return piece(Vector3.new(w,h,(a-b).Magnitude),CFrame.lookAt((a+b)/2,b,up),k,mat)
    end
    local function ring(r,y,w,h,k,mat,segments)
        for i=0,segments-1 do
            local a=i*2*math.pi/segments;local b=(i+1)*2*math.pi/segments
            bar({r*math.cos(a),y,r*math.sin(a)},{r*math.cos(b),y,r*math.sin(b)},w,h,k,mat)
        end
    end
    if id=="R5_FOUNTAIN" then
        -- R5 crown radius 16.5 and two emissive bands; simplified native segments.
        ring(15.8,.35,1.5,.7,"navy","Metal",16)
        ring(16.8,.8,.34,.23,"orange","Neon",16)
        ring(15.3,.85,.28,.23,"cyan","Neon",16)
        for i=0,5 do
            local a=i*math.pi/3;local x,z=math.cos(a),math.sin(a)
            bar({x*15.8,1.1,z*15.8},{x*13,4.2,z*13},.18,.18,"water","Glass")
            bar({x*13,4.2,z*13},{x*11.5,1.1,z*11.5},.18,.18,"water","Glass")
        end
    elseif id=="R5_TOWER1" or id=="R5_TOWER2" then
        local w,d,h,k=32,28,55,"orange";if id=="R5_TOWER2" then w,d,h,k=29,24,72,"cyan" end
        box(0,.7,0,w+3,1.4,d+3,"cream")
        for i=0,2 do
            local ww,dd,hh=w-i*4,d-i*3,h/3-.75;local yy=1.4+i*h/3
            box(0,yy+hh/2,0,ww,hh,dd,"navy")
            box(0,yy+hh,0,ww+1.4,1.05,dd+1.4,"white")
            box(0,yy+hh-.68,0,ww+1.6,.2,dd+1.6,k,"Neon")
            for j=-1,1 do
                box(j*ww/3,yy+hh/2,-dd/2-.1,ww/5,hh*.7,.22,"screen","Glass")
                box(j*ww/3,yy+hh*.84,-dd/2-.25,ww/5,.13,.14,"blue","Neon")
            end
        end
        box(0,h+4,0,2,8,2,"steel");box(0,h+8,0,.7,3,.7,k,"Neon")
    elseif id=="R5_LAB_PIPE" then
        local p={{-7,0,0},{-7,7,0},{-5,9,0},{5,9,0},{7,7,0},{7,0,0}}
        for i=1,#p-1 do
            bar(p[i],p[i+1],1.7,1.7,"metal")
            local a,b=p[i],p[i+1];bar({a[1],a[2],-.9},{b[1],b[2],-.9},.18,.18,"cyan","Neon")
        end
        for _,x in ipairs({-7,7}) do for _,y in ipairs({1.5,5.5}) do box(x,y,0,2.3,.42,2.3,"orange") end end
    elseif id=="R5_LAB_CONSOLE" then
        box(0,.55,0,9,1.1,4.5,"navy");box(0,2,0,7.8,2.7,3.8,"metal");box(0,3.65,0,8.6,.55,4.7,"navy")
        box(0,3.55,-2.36,8,.16,.15,"cyan","Neon");box(0,5.25,.7,7,3.2,.55,"navy2");box(0,5.25,.34,6.5,2.7,.14,"screen","Glass")
        for _,x in ipairs({-2.7,2.7}) do box(x,4.05,-1,.9,.4,1.1,x<0 and "orange" or "cyan","Neon") end
        for i=0,5 do box(.9+i*.32,4.8+i%3*.18,.2,.12,.65+i%3*.18,.08,"cyan","Neon") end
    else
        local hue=id=="R5_ARENA_RED" and "red" or "blue"
        local p={{-6,0,0},{-6,8,0},{-3.5,11,0},{3.5,11,0},{6,8,0},{6,0,0}}
        for i=1,#p-1 do local a,b=p[i],p[i+1];bar(a,b,1.6,2,"metal");bar({a[1],a[2],-1.05},{b[1],b[2],-1.05},.32,.25,hue,"Neon") end
    end
    return n
end
local function imported(folder,s,limit)
    local template=folder and folder:FindFirstChild(s[1]);if not template then return nil end
    local clone,count=Region.cloneVisual(template,math.min(120,limit));if not clone then return nil end
    local ok=pcall(function()
        local cf,size=clone:GetBoundingBox();local expected=vec(s[7]);local ratios={size.X/expected.X,size.Y/expected.Y,size.Z/expected.Z}
        for _,ratio in ipairs(ratios) do assert(math.abs(ratio-1)<.12,"R5 import scale/orientation") end
        clone:ScaleTo(clone:GetScale()*s[6]);cf,size=clone:GetBoundingBox()
        local dest=CFrame.new(s[2],s[3],s[4])*CFrame.Angles(0,math.rad(s[5]),0)*CFrame.new(vec(s[8])*s[6])
        clone:PivotTo(dest*cf:ToObjectSpace(clone:GetPivot()))
    end)
    if not ok then clone:Destroy();return nil end
    return clone,count
end
function A.build(world)
    local root=Instance.new("Folder");root.Name="ART008_Alpha01";root.Parent=world
    local folder=Storage:FindFirstChild("ART008_AlphaModels")
    local baseline=world:FindFirstChild("SectorZero")
    local budget=math.min(280,800-70-(baseline and baseline:GetAttribute("BR_StaticParts") or 430))
    local total,meshes=0,0
    for i,s in ipairs(specs) do
        local model,count=imported(folder,s,budget-total)
        if model then meshes+=1 else model=Instance.new("Model");count=native(model,s) end
        if total+count<=budget then
            model.Name=s[1].."_"..i;model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;model.Parent=root;total+=count
        else model:Destroy() end
    end
    root:SetAttribute("BR_NativeOrMeshParts",total);root:SetAttribute("BR_ImportedPlacements",meshes)
    -- R5 illumination, no second competing global post-processing stack.
    Lighting.ClockTime=15.2;Lighting.Brightness=2.3;Lighting.ExposureCompensation=.05
    Lighting.Ambient=Color3.fromRGB(96,111,153);Lighting.OutdoorAmbient=Color3.fromRGB(147,158,181)
    Lighting.EnvironmentDiffuseScale=.55;Lighting.EnvironmentSpecularScale=.75
    local a=Lighting:FindFirstChild("BR_SectorAtmosphere")
    if a and a:IsA("Atmosphere") then a.Color=Color3.fromRGB(198,222,255);a.Decay=Color3.fromRGB(111,141,189);a.Density=.18;a.Haze=.65 end
    print("[BR Alpha01] art parts",total,"imported placements",meshes)
end
return table.freeze(A)
]====]},
    {parent = ss, class = "ModuleScript", name = "ArchitectureKit", source = [====[
-- Original procedural ART002 kit. Local pivot = center of base; front = -Z.
-- Descriptors only; collision is never inferred from visual assets.
local K={}
local function p(x,y,z,sx,sy,sz,material,color,detail,shape,rx,ry,rz)
    return {x=x,y=y,z=z,sx=sx,sy=sy,sz=sz,material=material,color=color,detail=detail==true,
        shape=shape or "Block",rx=rx or 0,ry=ry or 0,rz=rz or 0}
end
K.PALETTE=table.freeze({Graphite="#151922",Titanium="#343D49",Concrete="#B7BEC7",Cyan="#00E5FF",Amber="#FFB020",Violet="#9254FF",Green="#31DB86",Orange="#FF8B35",Glass="#507B96",White="#E7EFFA"})
local function panel(x,y,z,sx,sy,sz) return p(x,y,z,sx,sy,sz,"Metal","Titanium") end
local function concrete(x,y,z,sx,sy,sz) return p(x,y,z,sx,sy,sz,"Concrete","Concrete") end
local function glow(x,y,z,sx,sy,sz,color) return p(x,y,z,sx,sy,sz,"Neon",color or "Cyan",true) end
local function glass(x,y,z,sx,sy,sz) return p(x,y,z,sx,sy,sz,"Glass","Glass",true) end
local function frame(width,height,depth,color)
    return {panel(-width/2+1,height/2,0,2,height,depth),panel(width/2-1,height/2,0,2,height,depth),
        panel(0,height-1,0,width-4,2,depth),
        glow(-width/2+1,height/2,-depth/2+0.05,0.18,height-2,0.08,color),
        glow(width/2-1,height/2,-depth/2+0.05,0.18,height-2,0.08,color)}
end
local function machine(width,height,depth,mode)
    local list={panel(0,0.5,0,width,1,depth),panel(0,height-0.65,0,width,0.7,depth-1),
        panel(-width/2+0.65,height/2,0,1.3,height-1,depth-1),
        panel(width/2-0.65,height/2,0,1.3,height-1,depth-1),
        glow(0,0.65,-depth/2+0.03,width-1,0.16,0.05,"Amber"),
        glass(0,height-1.15,-0.5,width-3,1,depth-2)}
    local count=mode==3 and 3 or (mode==2 and 2 or 1)
    for i=1,count do
        local x=(i-(count+1)/2)*2.7
        table.insert(list,panel(x,1.4,0,2.3,0.8,2.3))
        table.insert(list,glow(x,1.85,0,1.8,0.1,1.8,i==3 and "Violet" or "Cyan"))
    end
    return list
end
local builders={}
builders["BR-ARC-001"]=function() return {concrete(0,0.5,0,16,1,16)} end
builders["BR-ARC-002"]=function() return {concrete(0,6,0,16,12,1)} end
builders["BR-ARC-003"]=function() return {concrete(-7,6,0,2,12,1),concrete(7,6,0,2,12,1),concrete(0,1,0,12,2,1),concrete(0,11,0,12,2,1),glass(0,6,0,12,8,0.35)} end
builders["BR-ARC-004"]=function() return {concrete(-6,6,0,4,12,1),concrete(6,6,0,4,12,1),concrete(0,11,0,8,2,1)} end
builders["BR-ARC-005"]=function() return {concrete(0,6,0,2,12,2),glow(0,1,-0.98,1.8,0.25,0.04),glow(0,11,-0.98,1.8,0.25,0.04)} end
builders["BR-ARC-006"]=function() return {concrete(0,0.5,0,16,1,16)} end
builders["BR-ARC-007"]=function() return {panel(-2,5,0,4,10,1),panel(2,5,0,4,10,1),glow(-0.3,7,-0.48,0.12,1,0.02),glow(0.3,7,-0.48,0.12,1,0.02)} end
builders["BR-ARC-008"]=function() return {p(0,2,0,8,4,16,"Concrete","Concrete",false,"Wedge")} end
builders["BR-ARC-009"]=function()
    local list={}
    for i=1,12 do table.insert(list,concrete(0,i*0.25,-6+i-0.5,8,i*0.5,1)) end
    return list
end
builders["BR-ARC-010"]=function()
    return {panel(-7.75,1.5,0,0.5,3,0.5),panel(0,1.5,0,0.5,3,0.5),panel(7.75,1.5,0,0.5,3,0.5),
        panel(0,2.8,0,16,0.4,0.6),panel(0,1.4,0,16,0.3,0.4)}
end
builders["BR-ARC-011"]=function() return {panel(0,0.5,0,16,1,8)} end
builders["BR-ARC-012"]=function() return {panel(0,0.45,0,8,0.9,2),glow(0,0.975,0,7.5,0.05,1.5)} end
builders["BR-ARC-013"]=function() return {p(0,1.5,0,6,3,0.2,"SmoothPlastic","Titanium")} end
builders["BR-ARC-014"]=function() return {p(0,0.025,0,16,0.05,1,"SmoothPlastic","Cyan",true)} end
builders["BR-MCH-001"]=function() return machine(8,5,6,1) end
builders["BR-MCH-002"]=function() return machine(10,5,6,2) end
builders["BR-MCH-003"]=function() return machine(12,6,7,3) end
builders["BR-MCH-004"]=function()
    local list={panel(0,0.4,0,4,0.8,4),panel(0,8.6,0,4,0.8,4),glass(0,4.5,0,3.2,7.4,3.2),glow(0,1,0,2.8,0.1,2.8,"Violet")}
    for _,x in ipairs({-1.7,1.7}) do for _,z in ipairs({-1.7,1.7}) do table.insert(list,panel(x,4.5,z,0.5,8,0.5)) end end
    return list
end
builders["BR-MCH-005"]=function() return frame(12,14,4,"Cyan") end
builders["BR-MCH-006"]=function()
    local list={panel(0,0.5,0,16,1,16),p(0,10,0,5,5,5,"Neon","Violet",false,"Block",45,45,0),
        p(0,10,0,3,10,3,"Neon","Violet",true,"Block",0,45,25)}
    for _,x in ipairs({-6,6}) do for _,z in ipairs({-6,6}) do table.insert(list,panel(x,10,z,1.5,19,1.5)) end end
    for i=0,7 do
        local a=i*math.pi/4
        table.insert(list,p(6*math.cos(a),19,6*math.sin(a),4.7,2,1.3,"Metal","Titanium",false,"Block",0,90-math.deg(a),0))
        table.insert(list,p(6*math.cos(a),17.85,6*math.sin(a),4.5,0.2,0.9,"Neon","Violet",true,"Block",0,90-math.deg(a),0))
    end
    return list
end
builders["BR-INT-001"]=function()
    return {panel(0,0.45,0,8,0.9,8),p(0,0.95,-3.7,7.5,0.1,0.3,"Neon","Cyan"),p(0,0.95,3.7,7.5,0.1,0.3,"Neon","Cyan"),
        p(-3.7,0.95,0,0.3,0.1,7.5,"Neon","Cyan"),p(3.7,0.95,0,0.3,0.1,7.5,"Neon","Cyan")}
end
builders["BR-INT-004"]=function() return {panel(0,0.35,0,6,0.7,3),panel(0,1.5,0,3,2.3,2),p(0,2.56,0,5.5,0.25,2.8,"Metal","Titanium",false,"Block",-12),glow(0,2.86,-0.4,4.5,0.1,1.5)} end
builders["BR-INT-006"]=function(color) return {p(0,1.5,0,1,2.2,1,"Neon",color or "Violet",false,"Block",0,45,10)} end
builders["BR-INT-007"]=function() return {p(0,2,0,4,4,4,"SmoothPlastic","Concrete")} end
builders["BR-INT-008"]=function() return {p(0,2,0,4,4,4,"SmoothPlastic","Concrete",false,"Ball")} end
builders["BR-INT-009"]=function() return {p(0,2,0,4,4,4,"SmoothPlastic","Concrete",false,"Cylinder",0,0,90)} end
-- Nominal XYZ envelopes from manifest.json, not the concept boards.
K.DIMENSIONS=table.freeze({
    ["BR-ARC-001"]={16,1,16},["BR-ARC-002"]={16,12,1},["BR-ARC-003"]={16,12,1},["BR-ARC-004"]={16,12,1},["BR-ARC-005"]={2,12,2},
    ["BR-ARC-006"]={16,1,16},["BR-ARC-007"]={8,10,1},["BR-ARC-008"]={8,4,16},["BR-ARC-009"]={8,6,12},["BR-ARC-010"]={16,3,1},
    ["BR-ARC-011"]={16,1,8},["BR-ARC-012"]={8,1,2},["BR-ARC-013"]={6,3,0.2},["BR-ARC-014"]={16,0.05,1},
    ["BR-MCH-001"]={8,5,6},["BR-MCH-002"]={10,5,6},["BR-MCH-003"]={12,6,7},["BR-MCH-004"]={4,9,4},["BR-MCH-005"]={12,14,4},["BR-MCH-006"]={16,20,16},
    ["BR-INT-001"]={8,1,8},["BR-INT-004"]={6,3,3},["BR-INT-006"]={2,3,2},["BR-INT-007"]={4,4,4},["BR-INT-008"]={4,4,4},["BR-INT-009"]={4,4,4},
})
K.LIMITS=table.freeze({
    ["BR-ARC-001"]=5,["BR-ARC-002"]=3,["BR-ARC-003"]=5,["BR-ARC-004"]=3,["BR-ARC-005"]=3,["BR-ARC-006"]=1,["BR-ARC-007"]=4,
    ["BR-ARC-008"]=3,["BR-ARC-009"]=12,["BR-ARC-010"]=7,["BR-ARC-011"]=1,["BR-ARC-012"]=2,["BR-ARC-013"]=1,["BR-ARC-014"]=1,
    ["BR-MCH-001"]=12,["BR-MCH-002"]=14,["BR-MCH-003"]=18,["BR-MCH-004"]=12,["BR-MCH-005"]=12,["BR-MCH-006"]=24,
    ["BR-INT-001"]=6,["BR-INT-004"]=5,["BR-INT-006"]=4,["BR-INT-007"]=1,["BR-INT-008"]=1,["BR-INT-009"]=1,
})
function K.build(id,color)
    local builder=assert(builders[id],"unknown ART002 asset")
    local parts=builder(color)
    assert(#parts<=K.LIMITS[id],"asset exceeds part budget")
    return parts
end
return table.freeze(K)
]====]},
    {parent = ss, class = "ModuleScript", name = "ArenaRules", source = [====[
-- Pure server policy; no Roblox engine or client state.
local Rules = {}
Rules.CENTER_X = 200
Rules.CENTER_Z = 0
Rules.TOP_Y = 10
Rules.HALF = 20
Rules.ROUND_SECONDS = 90
Rules.MAX_ROUNDS = 3
Rules.WIN_POINTS = 2
Rules.SPAWN_GRACE = 3
Rules.INTERMISSION = 2
Rules.ATTACK_COOLDOWN = 1.6
Rules.HIT_IMMUNITY = 2
Rules.REQUEST_INTERVAL = 0.2
Rules.ATTACK_RANGE = 15
Rules.QUEUE_RANGE = 10
Rules.KIT = table.freeze({"Elasticity","Antigravity","Propulsion","Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"})
function Rules.finite(n)
    return type(n) == "number" and n == n and n > -math.huge and n < math.huge
end
function Rules.onRing(x,y,z)
    return Rules.finite(x) and Rules.finite(y) and Rules.finite(z)
        and math.abs(x-Rules.CENTER_X) <= Rules.HALF and math.abs(z-Rules.CENTER_Z) <= Rules.HALF
        and y >= Rules.TOP_Y-3 and y <= Rules.TOP_Y+45
end
function Rules.nearRing(x,y,z)
    return Rules.finite(x) and Rules.finite(y) and Rules.finite(z)
        and math.abs(x-Rules.CENTER_X) <= Rules.HALF+12 and math.abs(z-Rules.CENTER_Z) <= Rules.HALF+12
        and y >= -10 and y <= Rules.TOP_Y+60
end
function Rules.action(action)
    return type(action) == "string" and (action == "attack" or action == "cycle" or action == "leave")
end
function Rules.canAttack(now, phase, attackReady, victimReady, attackerDown, victimDown, distance, attackerInside, victimInside)
    if phase ~= "round" or not attackerInside or not victimInside then return false, "outside" end
    if not Rules.finite(now) or not Rules.finite(attackReady) or not Rules.finite(victimReady)
        or not Rules.finite(distance) or distance < 0 then return false, "invalid" end
    if attackerDown or victimDown or now < victimReady then return false, "protected" end
    if now < attackReady then return false, "cooldown" end
    if distance > Rules.ATTACK_RANGE then return false, "range" end
    return true
end
-- Evaluate both contestants in the same tick; simultaneous exits are a draw.
function Rules.roundResult(aInside,bInside,expired)
    if not aInside and not bInside then return "draw" end
    if not aInside then return "b" end
    if not bInside then return "a" end
    if expired then return "draw" end
    return nil
end
function Rules.advance(round,a,b,result)
    if result=="a" then a=a+1 elseif result=="b" then b=b+1 elseif result~="draw" then return nil end
    local done = a>=Rules.WIN_POINTS or b>=Rules.WIN_POINTS or round>=Rules.MAX_ROUNDS
    local winner = nil
    if done then winner = a>b and "a" or (b>a and "b" or "draw") end
    return {a=a,b=b,done=done,winner=winner,nextRound=round+1}
end
function Rules.nextKit(index)
    return index % #Rules.KIT + 1
end
return table.freeze(Rules)
]====]},
    {parent = ss, class = "ModuleScript", name = "ArenaService", source = [====[
-- One optional 1x1 match per server. No damage, purchases, arbitrary targets or client physics.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")
local Rules = require(script.Parent:WaitForChild("ArenaRules"))
local ImpactRules = require(script.Parent:WaitForChild("ImpactRules"))
local Ragdoll = require(script.Parent:WaitForChild("RagdollService"))
local Knockback = require(script.Parent:WaitForChild("KnockbackService"))
local shared = ReplicatedStorage:WaitForChild("BreakReality")
local C = require(shared:WaitForChild("WorldConfig"))
local location = C.ARENA
local Combinations = require(shared:WaitForChild("Combinations"))
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Protocol=require(script.Parent:WaitForChild("DuelProtocol"))
local Registry=require(script.Parent:WaitForChild("InteractionRegistry"))
local Arena = {}
local match, waiting, gate, ring
local requests = {}
local preloads = {}
local waitingTicket=0
local serial=0
local function ticket() serial+=1; return serial end
local started = false
local GROUP = "BR_Duel"
local function serverTime(deadline)
    return workspace:GetServerTimeNow() + math.max(0, deadline-os.clock())
end
local function attr(p, name, value)
    if p.Parent == Players then p:SetAttribute("BR_Duel"..name, value) end
end
local function tell(p, text) attr(p,"Status",text) end
local function live(p)
    if p.Parent ~= Players then return nil end
    local char = p.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or not root or not root:IsA("BasePart") or hum.Health <= 0
        or root.Anchored or not char.Parent then return nil end
    return char,hum,root
end
local function inside(root)
    local p=root.Position
    return Rules.onRing(C.arenaLocal(p.X,p.Y,p.Z,Rules.CENTER_X,Rules.TOP_Y,Rules.CENTER_Z))
end
local function entry(p)
    if match then
        if match.a.player==p then return match.a,match.b end
        if match.b.player==p then return match.b,match.a end
    end
    return nil
end
function Arena.isActive(p) return entry(p) ~= nil end
function Arena.isEngaged(p) return waiting==p or Arena.isActive(p) end
function Arena.isDown(p) local e=entry(p); return e~=nil and e.down~=nil end
local function snapshot(e, m)
    local p=e.player
    attr(p,"Ticket",m.ticket)
    attr(p,"Phase",m.phase)
    attr(p,"Round",m.round)
    attr(p,"Score",e==m.a and m.sa or m.sb)
    attr(p,"OtherScore",e==m.a and m.sb or m.sa)
    attr(p,"Other",e==m.a and m.b.player.DisplayName or m.a.player.DisplayName)
    attr(p,"Recipe",Combinations.recipes[Rules.KIT[e.kit]].label)
    attr(p,"EndsAt",serverTime(m.deadline))
    attr(p,"AttackAt",serverTime(e.attackAt))
    attr(p,"ProtectedAt",serverTime(e.protectedAt))
    attr(p,"Down",e.down~=nil)
    attr(p,"Mode","match")
end
local function refresh(m)
    snapshot(m.a,m); snapshot(m.b,m)
end
local function clearView(p, mode, message)
    attr(p,"Ticket",mode=="queue" and waitingTicket or 0); attr(p,"Phase","idle"); attr(p,"Down",false)
    attr(p,"Round",0); attr(p,"Score",0); attr(p,"OtherScore",0)
    attr(p,"Other",""); attr(p,"Recipe",""); attr(p,"EndsAt",0)
    attr(p,"AttackAt",0); attr(p,"ProtectedAt",0)
    tell(p,message)
    if mode=="result" then attr(p,"ResultUntil",workspace:GetServerTimeNow()+7) else attr(p,"ResultUntil",0) end
    attr(p,"Mode",mode)
end
local function eligible(p, blocked)
    local char, hum, root=live(p)
    if not char or hum.RigType~=Enum.HumanoidRigType.R15 or hum.Sit or hum.PlatformStand
        or not hum.EvaluateStateMachine or blocked(p) then return false end
    local dist=(root.Position-gate.Position).Magnitude
    return Rules.finite(dist) and dist<=math.min(Rules.QUEUE_RANGE,10)
end
local function upright(root, hum, x,z, top, faceX)
    local h=hum.HipHeight+root.Size.Y*0.5+0.5
    if not Rules.finite(h) then h=4 end
    local pos=Vector3.new(x,top+math.clamp(h,3,12),z)
    return CFrame.lookAt(pos,pos+Vector3.new(faceX,0,0))
end
local function move(e, cf)
    local char,_,root=live(e.player)
    if char~=e.char or not root then return false end
    local relative=root.CFrame:ToObjectSpace(char:GetPivot())
    char:PivotTo(cf*relative)
    Guard.rebase(e.player)
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    return true
end
local function restoreDown(e, cf)
    local state=e.down
    if not state then return true end
    e.down=nil
    local ok, err=pcall(Ragdoll.restore,state,cf)
    Guard.rebase(e.player)
    if not ok then
        warn("[BR P04] Ragdoll restore failed:",err)
        local p=e.player
        if p.Parent==Players and p.Character==state.character and state.humanoid.Health>0 then
            task.spawn(function()
                if p.Parent==Players and p.Character==state.character then
                    pcall(function() p:LoadCharacterAsync() end)
                end
            end)
        end
    end
    return ok
end
local function classify(e)
    for _, part in ipairs(e.char:GetDescendants()) do
        if part:IsA("BasePart") and not e.groups[part] then
            e.groups[part]=part.CollisionGroup
            part.CollisionGroup=GROUP
        end
    end
end
local function undoGroups(e)
    if e.parts then e.parts:Disconnect(); e.parts=nil end
    for part,group in pairs(e.groups) do
        if part.Parent then part.CollisionGroup=group end
    end
    -- Newly inserted body/accessory parts can be classified by the P03 watcher.
    if e.char.Parent then
        for _, part in ipairs(e.char:GetDescendants()) do
            if part:IsA("BasePart") and (part.CollisionGroup==GROUP or part.CollisionGroup=="BR_Ragdoll") then
                part.CollisionGroup="BR_Avatars"
            end
        end
    end
end
local function exit(e, message, moveBack)
    restoreDown(e)
    local ok,err=pcall(function()
        undoGroups(e)
        local char,hum,root=live(e.player)
        if moveBack and e.entered and char and char==e.char then
            move(e,upright(root,hum,C.GATE.x+(e.side*4),C.GATE.returnZ,C.GATE.returnY,1))
        end
    end)
    if not ok then
        warn("[BR] Exit cleanup:",err)
        local p=e.player
        if p.Parent==Players and p.Character==e.char then task.spawn(function() if p.Parent==Players and p.Character==e.char then pcall(function() p:LoadCharacterAsync() end) end end) end
    end
    clearView(e.player,"result",message)
end
local function endMatch(m, winner, reason)
    if match~=m then return end
    match=nil -- invalidate requests before cleanup
    local aScore=tostring(m.sa).." x "..tostring(m.sb)
    local bScore=tostring(m.sb).." x "..tostring(m.sa)
    local aText=winner=="a" and "Vitória!" or (winner=="b" and "Derrota." or "Empate.")
    local bText=winner=="b" and "Vitória!" or (winner=="a" and "Derrota." or "Empate.")
    exit(m.a,aText.." Placar "..aScore.." (você x adversário). "..reason,true)
    exit(m.b,bText.." Placar "..bScore.." (você x adversário). "..reason,true)
end
local function valid(e)
    local char,hum,root=live(e.player)
    return char==e.char and hum~=nil and root~=nil
end
local function positionRound(e)
    local char,hum,root=live(e.player)
    if not char or char~=e.char then return false end
    local target=upright(root,hum,location.x+e.side*9,location.z,location.floor,-e.side)
    if not restoreDown(e,target) then return false end
    classify(e)
    if not e.parts then
        e.parts=e.char.DescendantAdded:Connect(function(part)
            if part:IsA("BasePart") then
                e.groups[part]=e.groups[part] or "BR_Avatars"
                part.CollisionGroup=GROUP
            end
        end)
    end
    local moved=move(e,target)
    if moved then e.entered=true end
    return moved
end
local function startRound(m)
    local a,b=positionRound(m.a),positionRound(m.b)
    if not a or not b then
        endMatch(m,a and "a" or (b and "b" or "draw"),"Personagem indisponível.")
        return
    end
    local now=os.clock()
    m.phase="round"
    m.deadline=now+Rules.ROUND_SECONDS
    for _,e in ipairs({m.a,m.b}) do
        e.attackAt=now+Rules.SPAWN_GRACE
        e.protectedAt=now+Rules.SPAWN_GRACE
        tell(e.player,"Round "..m.round..": proteção inicial de 3s.")
    end
    refresh(m)
end
local function newEntry(p,side)
    return {player=p,char=p.Character,side=side,kit=1,groups={},attackAt=0,protectedAt=0}
end
local function beginMatch(a,b)
    local m={a=newEntry(a,-1),b=newEntry(b,1),sa=0,sb=0,round=1,phase="preparing",deadline=os.clock()+8,ticket=ticket(),readyA=false,readyB=false}
    match=m; waiting=nil; waitingTicket=0
    tell(a,"Preparando arena…"); tell(b,"Preparando arena…"); refresh(m)
    -- Preload is best effort; authoritative eligibility and deadline are checked again.
    local function prepare(e,flag)
        preloads[e.player]=m
        task.spawn(function()
            pcall(function() e.player:RequestStreamAroundAsync(Vector3.new(location.x,location.floor,location.z),4) end)
            if preloads[e.player]==m then preloads[e.player]=nil end
            if match==m then m[flag]=true end
        end)
    end
    prepare(m.a,"readyA"); prepare(m.b,"readyB")
end
local function scoreRound(m,result)
    local nextState=Rules.advance(m.round,m.sa,m.sb,result)
    m.sa,m.sb=nextState.a,nextState.b
    if nextState.done then endMatch(m,nextState.winner,"Partida encerrada."); return end
    m.phase="intermission"
    m.deadline=os.clock()+Rules.INTERMISSION
    m.round=nextState.nextRound
    -- Return both immediately, without damage/death or losing inventory.
    local a,b=positionRound(m.a),positionRound(m.b)
    if not a or not b then endMatch(m,a and "a" or (b and "b" or "draw"),"Personagem indisponível."); return end
    for _,e in ipairs({m.a,m.b}) do tell(e.player,"Próximo round em 2s.") end
    refresh(m)
end
local function attack(m,a,b)
    local _,ah,ar=live(a.player)
    local bc,bh,br=live(b.player)
    if not ar or not br or not ah or not bh or not valid(a) or not valid(b) or not Guard.allowed(a.player) then return end
    if ah.Sit or bh.Sit or ah.PlatformStand or bh.PlatformStand then return end
    local now=os.clock()
    if now>=m.deadline then return end
    local direction=br.Position-ar.Position
    local allowed,reason=Rules.canAttack(now,m.phase,a.attackAt,b.protectedAt,a.down~=nil,b.down~=nil,direction.Magnitude,inside(ar),inside(br))
    if not allowed then
        local hints={outside="Somente durante o round e dentro da arena.",protected="Jogador protegido ou em recuperação.",cooldown="Aguarde a recarga.",range="Aproxime-se do adversário."}
        tell(a.player,hints[reason] or "Ataque recusado.")
        return
    end
    if Vector3.new(direction.X,0,direction.Z).Magnitude<0.1 then tell(a.player,"Afaste-se um pouco."); return end
    -- Commit cooldown before attempting the physical effect.
    a.attackAt=now+Rules.ATTACK_COOLDOWN
    local recipe=Combinations.recipes[Rules.KIT[a.kit]]
    local profile=ImpactRules.profile(recipe)
    if not profile then snapshot(a,m); return end
    local began,state=pcall(Ragdoll.begin,bc,bh,br)
    if not began then
        warn("[BR P04] Ragdoll begin failed:",state)
        if b.player.Parent==Players and b.player.Character==bc then
            task.spawn(function()
                if b.player.Parent==Players and b.player.Character==bc then pcall(function() b.player:LoadCharacterAsync() end) end
            end)
        end
        endMatch(m,"draw","Falha de preparação física."); return
    end
    if not state then tell(a.player,"Rig do adversário incompatível."); snapshot(a,m); return end
    state.ends=now+profile.duration
    state.started=now; state.profile=profile; state.direction=direction
    state.bounced=false
    b.down=state
    b.protectedAt=state.ends+Rules.HIT_IMMUNITY
    local ok,applied=pcall(Knockback.apply,state,profile,direction)
    if not ok or not applied then
        if not restoreDown(b) then endMatch(m,"draw","Falha de recuperação."); return end
        tell(a.player,"Impacto cancelado.")
    else
        tell(a.player,"Impacto: "..recipe.label)
        tell(b.player,"Recebeu: "..recipe.label)
    end
    refresh(m)
end
local function tickDown(m,e,now)
    local state=e.down
    if not state then return true end
    if now>=state.ends then
        local p=state.root.Position
        local x=math.clamp(p.X,location.x-Rules.HALF+1,location.x+Rules.HALF-1)
        local z=math.clamp(p.Z,location.z-Rules.HALF+1,location.z+Rules.HALF-1)
        if not restoreDown(e,upright(state.root,state.humanoid,x,z,location.floor,-e.side)) then return false end
        e.protectedAt=now+Rules.HIT_IMMUNITY
        tell(e.player,"Recuperado. Proteção breve.")
        snapshot(e,m)
        return true
    end
    local ok,validVelocity=pcall(Knockback.limit,state)
    if not ok or not validVelocity then return false end
    if state.profile.elastic and not state.bounced and now-state.started>0.35 and state.root.AssemblyLinearVelocity.Y < -5 then
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances={ring}
        if workspace:Raycast(state.root.Position,Vector3.new(0,-4,0),params) then
            state.bounced=true
            local good,applied=pcall(Knockback.apply,state,{up=12,forward=8},state.direction)
            if not good or not applied then return false end
        end
    end
    return true
end
local function makePart(parent,name,size,pos,color)
    local p=Instance.new("Part")
    p.Name,p.Size,p.Position,p.Color=name,size,pos,color
    p.Anchored=true; p.Parent=parent
    return p
end
function Arena.start(world, blocked, impactActive)
    assert(not started,"Arena already started")
    started=true
    if not PhysicsService:IsCollisionGroupRegistered(GROUP) then PhysicsService:RegisterCollisionGroup(GROUP) end
    for _,other in ipairs({GROUP,"BR_Avatars","BR_Ragdoll","BR_Cubes"}) do
        if PhysicsService:IsCollisionGroupRegistered(other) then PhysicsService:CollisionGroupSetCollidable(GROUP,other,false) end
    end
    local folder=Instance.new("Model")
    folder.Name="P04_Arena"; folder.ModelStreamingMode=Enum.ModelStreamingMode.Persistent; folder.Parent=world
    gate=makePart(folder,"DuelGate",Vector3.new(8,1,8),Vector3.new(C.GATE.x,C.GATE.y,C.GATE.z),Color3.fromRGB(255,145,66))
    assert(location.half==Rules.HALF,"arena competitive dimensions changed")
    ring=makePart(folder,"DuelRing",Vector3.new(Rules.HALF*2,1,Rules.HALF*2),Vector3.new(location.x,location.floor-0.5,location.z),Color3.fromRGB(34,40,51))
    local line=makePart(folder,"CenterLine",Vector3.new(0.2,0.05,Rules.HALF*2),Vector3.new(location.x,location.floor+0.03,location.z),Color3.fromRGB(230,230,235))
    line.CanCollide=false; line.CanTouch=false; line.CanQuery=false
    for _,side in ipairs({-1,1}) do
        local marker=makePart(folder,"SpawnMark",Vector3.new(5,0.05,5),Vector3.new(location.x+side*9,location.floor+0.04,location.z),side<0 and Color3.fromRGB(0,229,255) or Color3.fromRGB(255,139,53))
        marker.CanCollide=false; marker.CanTouch=false; marker.CanQuery=false
    end
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText="Entrar na fila"; prompt.ObjectText="Arena PvP opcional 1x1"
    prompt.MaxActivationDistance=math.min(Rules.QUEUE_RANGE,10)
    prompt:SetAttribute("BR_PromptKind","gate"); prompt:SetAttribute("BR_OwnerUserId",0)
    prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton; prompt.ClickablePrompt=true
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.RequiresLineOfSight=false
    prompt.Parent=gate
    Registry.register("DuelGate",prompt,gate,0,math.min(Rules.QUEUE_RANGE,10))
    local remote=Instance.new("RemoteEvent")
    remote.Name="BR_DuelAction"
    remote.Parent=shared
    local function request(p)
        if p.Parent~=Players then return false end
        local now=os.clock()
        if now-(requests[p] or -math.huge)<Rules.REQUEST_INTERVAL then return false end
        requests[p]=now; return true
    end
    prompt.Triggered:Connect(function(p)
        if not request(p) or preloads[p] or not Registry.allowed("DuelGate",p,gate,prompt) or Arena.isActive(p) or not eligible(p,blocked) or not Guard.allowed(p) then return end
        if match then clearView(p,"result","Arena ocupada. Tente depois."); return end
        if waiting==p then clearView(p,"queue","Aguardando adversário."); return end
        if waiting and not eligible(waiting,blocked) then clearView(waiting,"idle","Fila cancelada."); waiting=nil end
        if waiting then beginMatch(waiting,p)
        else waiting=p; waitingTicket=ticket(); clearView(p,"queue","Aguardando adversário. Permaneça no portal.") end
    end)
    remote.OnServerEvent:Connect(function(p,action,received,...)
        if not request(p) then return end
        local a,b=entry(p)
        local expected=a and match.ticket or (waiting==p and waitingTicket or 0)
        if not Protocol.intent(action,received,expected,select("#",...)) then return end
        if action=="leave" then
            if waiting==p then waiting=nil; clearView(p,"idle","Fila cancelada.") end
            if a then endMatch(match,a==match.a and "b" or "a","Desistência.") end
            return
        end
        if not a or not match or match.phase~="round" or not valid(a) or a.down or blocked(p) then return end
        if action=="cycle" then a.kit=Rules.nextKit(a.kit); snapshot(a,match)
        elseif action=="attack" then
            local m=match
            local ok,err=pcall(attack,m,a,b)
            if not ok then warn("[BR P04] Attack failed:",err); endMatch(m,"draw","Impacto interrompido.") end
        end
    end)
    Players.PlayerRemoving:Connect(function(p)
        requests[p]=nil
        if waiting==p then waiting=nil end
        local a=entry(p)
        if a then endMatch(match,a==match.a and "b" or "a","Adversário desconectado.") end
    end)
    local elapsed, intrusionElapsed=0,0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        intrusionElapsed+=dt
        if elapsed<0.1 then return end
        elapsed=0
        if waiting and not eligible(waiting,blocked) then clearView(waiting,"idle","Fila cancelada."); waiting=nil end
        if intrusionElapsed>=0.5 then
            intrusionElapsed=0
            for _, p in ipairs(Players:GetPlayers()) do
                if not Arena.isActive(p) and not (impactActive and impactActive(p)) then
                    local char,hum,root=live(p)
                    if char and Rules.nearRing(C.arenaLocal(root.Position.X,root.Position.Y,root.Position.Z,Rules.CENTER_X,Rules.TOP_Y,Rules.CENTER_Z)) then
                        local ok,err=pcall(move,{player=p,char=char},upright(root,hum,C.GATE.x,C.GATE.returnZ,C.GATE.returnY,1))
                        if not ok then warn("[BR P04] Intruder recovery:",err) end
                    end
                end
            end
        end
        local m=match
        if not m then return end
        local ok,err=pcall(function()
            local a,b=valid(m.a),valid(m.b)
            if not a or not b then endMatch(m,a and "a" or (b and "b" or "draw"),"Personagem reiniciado."); return end
            local now=os.clock()
            if m.phase=="preparing" then
                if not eligible(m.a.player,blocked) or not eligible(m.b.player,blocked) then endMatch(m,"draw","Preparação cancelada."); return end
                if now>=m.deadline then endMatch(m,"draw","Tempo de preparação excedido."); return end
                if Protocol.ready(m.readyA,m.readyB,now,m.deadline)=="start" then
                    if not Guard.allowed(m.a.player) or not Guard.allowed(m.b.player) then endMatch(m,"draw","Posição de entrada indisponível."); return end
                    startRound(m)
                end
                return
            end
            if blocked(m.a.player) or blocked(m.b.player) then endMatch(m,"draw","Perfil ou estado indisponível."); return end
            if m.phase=="intermission" then
                if now>=m.deadline then startRound(m) end
                return
            end
            if m.phase~="round" then return end
            local _,_,ar=live(m.a.player)
            local _,_,br=live(m.b.player)
            local result=Rules.roundResult(inside(ar),inside(br),now>=m.deadline)
            if result then scoreRound(m,result); return end
            if not tickDown(m,m.a,now) or not tickDown(m,m.b,now) then endMatch(m,"draw","Recuperação interrompida."); return end
        end)
        if not ok then warn("[BR P04] Arena update:",err); endMatch(m,"draw","Erro de segurança; duelo encerrado.") end
    end)
end
return table.freeze(Arena)
]====]},
    {parent = ss, class = "ModuleScript", name = "DuelProtocol", source = [====[
-- Session-scoped duel intents, no client target or score.
local D={}
function D.intent(action,ticket,expected,extra)
    return extra==0 and type(ticket)=="number" and ticket==expected and ticket>0
        and (action=="leave" or action=="cycle" or action=="attack")
end
function D.ready(a,b,now,deadline)
    if now>=deadline then return "cancel" end
    if not a or not b then return "wait" end
    return "start"
end
function D.outcome(a,b,expired)
    if not a and not b then return "draw" end
    if not a then return "b" end
    if not b then return "a" end
    if expired then return "draw" end
    return nil
end
return table.freeze(D)
]====]},
    {parent = ss, class = "ModuleScript", name = "ImpactRules", source = [====[
-- Pure numeric policy, usable with Roblox or a standalone Lua test.
local Rules = {}
Rules.MAX_ACTIVE = 8
Rules.MAX_LINEAR = 55
Rules.MAX_ANGULAR = 14
Rules.MAX_IMPULSE = 12000
Rules.MAX_MASS = 500
Rules.DURATION = 1.6
Rules.IMMUNITY = 2
Rules.SPAWN_GRACE = 3
Rules.REQUEST_INTERVAL = 0.25
Rules.RANGE = 9
function Rules.finite(n)
    return type(n) == "number" and n == n and n > -math.huge and n < math.huge
end
function Rules.inZone(x, y, z)
    return Rules.finite(x) and Rules.finite(y) and Rules.finite(z)
        and math.abs(x) <= 38 and y >= -2 and y <= 35 and z >= 96 and z <= 155
end
function Rules.canImpact(now, nextHit, active, count, safe)
    if not Rules.finite(now) or not Rules.finite(nextHit) or not Rules.finite(count) or count < 0 then return false, "invalid" end
    if safe then return false, "safe" end
    if active then return false, "active" end
    if now < nextHit then return false, "immune" end
    if count >= Rules.MAX_ACTIVE then return false, "capacity" end
    return true
end
-- Convert existing cube recipes into conservative one-shot avatar impacts.
-- No sustained anti-gravity force on avatars; lift is a bounded upward impulse.
function Rules.profile(recipe)
    if type(recipe) ~= "table" or not Rules.finite(recipe.up) or not Rules.finite(recipe.forward)
        or not Rules.finite(recipe.gravityDuration) or recipe.up < 0 or recipe.forward < 0
        or recipe.gravityDuration < 0 or type(recipe.elastic) ~= "boolean" then return nil end
    local up = math.clamp(recipe.up * 0.48 + (recipe.gravityDuration > 0 and 14 or 0), 8, 30)
    local forward = math.clamp(10 + recipe.forward * 0.58, 10, 38)
    local magnitude = math.sqrt(up * up + forward * forward)
    if magnitude > Rules.MAX_LINEAR then
        local factor = Rules.MAX_LINEAR / magnitude
        up, forward = up * factor, forward * factor
    end
    return {up = up, forward = forward, elastic = recipe.elastic,
        duration = math.min(Rules.DURATION + (recipe.gravityDuration > 0 and 0.4 or 0), 2)}
end
function Rules.impulseScale(mass, speed)
    if not Rules.finite(mass) or not Rules.finite(speed) or mass <= 0 or mass > Rules.MAX_MASS or speed < 0 then return nil end
    if speed == 0 then return 0 end
    return math.min(1, Rules.MAX_IMPULSE / (mass * speed), Rules.MAX_LINEAR / speed)
end
return table.freeze(Rules)
]====]},
    {parent = ss, class = "ModuleScript", name = "ImpactService", source = [====[
-- Isolated, self-only environmental tests. Future PvP must use a separate authorized entry point.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("BreakReality")
local C = require(shared:WaitForChild("WorldConfig"))
local Rules = require(script.Parent:WaitForChild("ImpactRules"))
local Ragdoll = require(script.Parent:WaitForChild("RagdollService"))
local Knockback = require(script.Parent:WaitForChild("KnockbackService"))
local Impact = {}
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Registry=require(script.Parent:WaitForChild("InteractionRegistry"))
local records, active = {}, {}
local activeCount = 0
local started = false
local floor, resolveRecipe, blockedByArena
local pads = {}
local function tell(player, text)
    player:SetAttribute("BR_ImpactStatus", text)
end
local function sync(player, record)
    player:SetAttribute("BR_Ragdoll", active[player] ~= nil)
    player:SetAttribute("BR_ImpactReadyAt", workspace:GetServerTimeNow() + math.max(0, record.nextHit - os.clock()))
end
local function inZone(root)
    local p = root.Position
    return Rules.inZone(C.impactLocal(p.X,p.Y,p.Z))
end
local function recovery(state)
    local x = ((state.player.UserId % 8) - 3.5) * 8
    local h = state.humanoid.HipHeight + state.root.Size.Y * 0.5 + 0.5
    if not Rules.finite(h) then h = 4 end
    return CFrame.new(C.impactWorld(x,math.clamp(h,3,12),88))
end
local function finish(player, move, reason)
    local state = active[player]
    if not state then return end
    active[player] = nil
    activeCount -= 1
    local rec = records[player]
    if rec then rec.nextHit = math.max(rec.nextHit, os.clock() + Rules.IMMUNITY) end
    local ok, err = pcall(function()
        Ragdoll.restore(state, move and recovery(state) or nil)
        Guard.rebase(player)
    end)
    if not ok then
        warn("[BR P03] Recovery error:", err)
        -- Fail safe: clear stuck character by requesting an ordinary respawn.
        if move and player.Parent == Players and player.Character == state.character and state.humanoid.Health > 0 then
            task.spawn(function()
                if player.Parent == Players and player.Character == state.character then
                    pcall(function() player:LoadCharacterAsync() end)
                end
            end)
        end
    end
    if rec and player.Parent == Players then
        sync(player, rec)
        tell(player, reason or "Recuperado. Aguarde a proteção.")
    end
end
function Impact.isActive(player) return active[player] ~= nil end
local function disconnect(rec)
    if rec.death then rec.death:Disconnect(); rec.death = nil end
    if rec.parts then rec.parts:Disconnect(); rec.parts = nil end
end
local function watch(player)
    if records[player] then return end
    local rec = {nextHit=os.clock()+Rules.SPAWN_GRACE, lastRequest=-math.huge}
    records[player] = rec
    local function characterAdded(character)
        if records[player] ~= rec or player.Character ~= character then return end
        finish(player, false, "Novo personagem.")
        disconnect(rec)
        rec.nextHit = os.clock()+Rules.SPAWN_GRACE
        rec.lastRequest = -math.huge
        local function classify(part)
            if part:IsA("BasePart") then part.CollisionGroup = "BR_Avatars" end
        end
        rec.parts = character.DescendantAdded:Connect(classify)
        for _, part in ipairs(character:GetDescendants()) do classify(part) end
        local hum = character:FindFirstChildOfClass("Humanoid")
        if hum then rec.death = hum.Died:Connect(function() finish(player, false, "Personagem reiniciado.") end) end
        sync(player, rec)
        tell(player, "Zona de impactos: siga a ponte oeste para treinamento.")
    end
    rec.added = player.CharacterAdded:Connect(characterAdded)
    rec.removing = player.CharacterRemoving:Connect(function(character)
        if active[player] and active[player].character == character then finish(player, false) end
        disconnect(rec)
    end)
    if player.Character then characterAdded(player.Character) else sync(player, rec) end
end
local function tryImpact(player, pad, contact)
    local rec = records[player]
    if (blockedByArena and blockedByArena(player)) or not rec or player.Parent ~= Players or not pads[pad] or not pad:IsDescendantOf(workspace) or not pad.Anchored then return end
    local now = os.clock()
    if now - rec.lastRequest < Rules.REQUEST_INTERVAL then return end
    rec.lastRequest = now
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or root.Anchored or not hum or hum.Health <= 0 then return end
    local allowed, reason = Rules.canImpact(now, rec.nextHit, active[player] ~= nil, activeCount, not inZone(root))
    if not allowed then
        if reason == "safe" then tell(player, "Área protegida.")
        elseif reason == "immune" then tell(player, "Proteção de impacto ativa.")
        elseif reason == "capacity" then tell(player, "Área ocupada. Tente novamente.") end
        return
    end
    local distance = (root.Position - pad.Position).Magnitude
    if not Rules.finite(distance) or distance > (contact and Rules.RANGE or math.min(Rules.RANGE,9)) then return end
    -- Contact is a hint only: check actual root position in the bumper's volume.
    if contact then
        local offset = pad.CFrame:PointToObjectSpace(root.Position)
        if math.abs(offset.X) > pad.Size.X/2+2 or math.abs(offset.Z) > pad.Size.Z/2+2 or math.abs(offset.Y) > pad.Size.Y/2+3 then return end
    end
    local recipe = resolveRecipe(player, pads[pad])
    local profile = Rules.profile(recipe)
    if not profile then tell(player, "Aplique uma receita na bancada primeiro."); return end
    local state, failure = Ragdoll.begin(char, hum, root)
    if not state then
        rec.nextHit = now + Rules.IMMUNITY
        sync(player, rec)
        tell(player, "Ragdoll indisponível para este personagem R15.")
        return
    end
    state.player, state.profile, state.started = player, profile, now
    state.ends = now + profile.duration
    state.bounced = false
    active[player], activeCount = state, activeCount + 1
    rec.nextHit = state.ends + Rules.IMMUNITY
    local ok, applied = pcall(Knockback.apply, state, profile)
    if not ok or not applied then finish(player, true, "Impacto cancelado com segurança."); return end
    sync(player, rec)
    tell(player, "Impacto: " .. recipe.label)
end
local function part(parent, name, size, position, color)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position, p.Color = name, size, position, color
    p.Anchored = true
    p.Parent = parent
    return p
end
function Impact.start(world, resolver, blocked, trainingFloor)
    assert(not started, "Impact already started")
    started = true
    resolveRecipe = resolver
    blockedByArena = blocked
    Ragdoll.init()
    local zone = Instance.new("Folder")
    zone.Name = "P03_ImpactZone"
    zone.Parent = world
    assert(trainingFloor and trainingFloor:IsA("BasePart"),"training floor missing")
    floor = trainingFloor
    local sign = part(zone, "SafeEntry", Vector3.new(70,0.15,8), Vector3.new(C.impactWorld(0,0.08,88)), Color3.fromRGB(57,142,114))
    sign.CanCollide = false; sign.CanTouch=false; sign.CanQuery=false
    local stripe = part(zone, "ImpactBoundary", Vector3.new(76,0.15,1), Vector3.new(C.impactWorld(0,0.08,96)), Color3.fromRGB(240,179,61))
    stripe.CanCollide = false; stripe.CanTouch=false; stripe.CanQuery=false
    local specs = {
        {"Elasticity","Elasticidade",Color3.fromRGB(49,219,134)},
        {"Antigravity","Antigravidade",Color3.fromRGB(146,84,255)},
        {"Propulsion","Propulsão",Color3.fromRGB(255,139,53)},
        {"Applied","Receita da bancada",Color3.fromRGB(130,220,160)},
    }
    for i, spec in ipairs(specs) do
        local pad = part(zone, "Impact_"..spec[1], Vector3.new(6,0.5,6), Vector3.new(C.impactWorld((i-2.5)*16,0.25,112)), spec[3])
        pads[pad] = spec[1]
        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText, prompt.ObjectText = "Testar impacto", spec[2]
        prompt.MaxActivationDistance = math.min(Rules.RANGE,9)
        prompt:SetAttribute("BR_PromptKind","impact"); prompt:SetAttribute("BR_OwnerUserId",0)
        prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton; prompt.ClickablePrompt=true
        prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
        prompt.RequiresLineOfSight = false
        prompt.Parent = pad
        Registry.register(pad.Name,prompt,pad,0,prompt.MaxActivationDistance)
        prompt.Triggered:Connect(function(player) if Registry.allowed(pad.Name,player,pad,prompt) then tryImpact(player, pad, false) end end)
    end
    local bumper = part(zone, "ContactBumper", Vector3.new(10,1,4), Vector3.new(C.impactWorld(0,0.5,134)), Color3.fromRGB(235,170,70))
    bumper.CanCollide = false
    pads[bumper] = "Propulsion"
    bumper.Touched:Connect(function(hit)
        local char = hit.Parent
        local player = char and Players:GetPlayerFromCharacter(char)
        if player then tryImpact(player, bumper, true) end
    end)
    Players.PlayerAdded:Connect(watch)
    for _, player in ipairs(Players:GetPlayers()) do watch(player) end
    Players.PlayerRemoving:Connect(function(player)
        finish(player, false)
        local rec = records[player]
        if rec then
            disconnect(rec)
            rec.added:Disconnect()
            rec.removing:Disconnect()
            records[player] = nil
        end
    end)
    local elapsed = 0
    RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.1 then return end
        elapsed = 0
        local now = os.clock()
        for player, state in pairs(active) do
            if player.Character ~= state.character or not state.root.Parent or state.humanoid.Health <= 0 then
                finish(player, false)
            elseif not inZone(state.root) or now >= state.ends then
                finish(player, true)
            else
                local ok, valid = pcall(Knockback.limit, state)
                if not ok or not valid then
                    finish(player, true, "Impacto interrompido.")
                elseif state.profile.elastic and not state.bounced and now-state.started > 0.35
                    and state.root.AssemblyLinearVelocity.Y < -5 then
                    local params = RaycastParams.new()
                    params.FilterType = Enum.RaycastFilterType.Include
                    params.FilterDescendantsInstances = {floor}
                    if workspace:Raycast(state.root.Position, Vector3.new(0,-4,0), params) then
                        state.bounced = true
                        local success, applied = pcall(Knockback.apply, state, {up=12,forward=0})
                        if not success or not applied then finish(player, true) end
                    end
                end
            end
        end
    end)
end
return table.freeze(Impact)
]====]},
    {parent = ss, class = "ModuleScript", name = "InteractionRegistry", source = [====[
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
]====]},
    {parent = ss, class = "ModuleScript", name = "InventoryService", source = [====[
-- Authoritative profile access; persistence is injected by the server bootstrap.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local HttpService=game:GetService("HttpService")
local Rules=require(script.Parent:WaitForChild("ProgressionRules"))
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("WorldConfig"))
local Inventory={}
local profiles, requests={},{}
local started=false
local persistence
local preferenceRequests={}
local function active(player)
    return persistence and persistence.ready(player) and profiles[player] or nil
end
local function sync(player,s)
    if player.Parent==Players then player:SetAttribute("BR_Inventory",HttpService:JSONEncode(Rules.snapshot(s))) end
end
local function status(player,message)
    if player.Parent==Players then player:SetAttribute("BR_InventoryStatus",message) end
end
local function setup(player,profile,preferences)
    if profiles[player] or player.Parent~=Players then return end
    profiles[player]=profile
    -- Keep original reset-on-spawn selection semantics.
    Rules.clear(profile)
    player:SetAttribute("BR_LocalQuality",preferences.quality)
    player:SetAttribute("BR_LocalReducedMotion",preferences.reducedMotion)
    sync(player,profile)
    status(player,"Explore os núcleos e complete desafios.")
end
function Inventory.ready(player)
    return active(player)~=nil
end
function Inventory.has(player,id)
    local s=active(player)
    return s~=nil and Rules.isProperty(id) and s.discovered[id]==true
end
function Inventory.discover(player,id)
    local s=active(player)
    if not s then return false end
    if Rules.discover(s,id) then sync(player,s); status(player,"Nova propriedade descoberta!") end
    return Inventory.has(player,id)
end
function Inventory.equip(player,id)
    local s=active(player)
    if not s or not Rules.equip(s,id) then return false end
    sync(player,s)
    return true
end
function Inventory.clear(player)
    local s=active(player)
    if s and Rules.clear(s) then sync(player,s) end
end
function Inventory.recordRecipe(player,key)
    local s=active(player)
    if s and Rules.recordRecipe(s,key) then sync(player,s); status(player,"Nova receita registrada!") end
end
function Inventory.activated(player,key)
    local s=active(player)
    if s and Rules.activated(s,key) then sync(player,s); status(player,"Desafio concluído! Recompensas recebidas.") end
end
-- Detached copy for trusted diagnostics; never exposed as a client grant.
function Inventory.export(player)
    local s=active(player)
    return s and Rules.export(s) or nil
end
local function liveRoot(player)
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health<=0 or not root or not root:IsA("BasePart") or root.Anchored then return nil end
    return root
end
local function request(player)
    if player.Parent~=Players or not active(player) then return false end
    local now=os.clock()
    if now-(requests[player] or -math.huge)<0.25 then return false end
    requests[player]=now
    return true
end
function Inventory.start(world,blocked,onEquip,adapter,registry,alphaAccess)
    assert(not started,"Inventory already started")
    started=true
    persistence=assert(adapter,"Missing persistence adapter")
    Players.PlayerRemoving:Connect(function(player) profiles[player]=nil; requests[player]=nil; preferenceRequests[player]=nil end)
    persistence.start(setup,alphaAccess)
    local remote=Instance.new("RemoteEvent")
    remote.Name="BR_InventoryAction"
    remote.Parent=shared
    remote.OnServerEvent:Connect(function(player,action,id,...)
        if not request(player) then return end
        if action=="preference" then
            if player.Parent~=Players or select("#",...)~=1 or not active(player) or blocked(player) then return end
            local now=os.clock()
            if now-(preferenceRequests[player] or -math.huge)<0.25 then return end
            preferenceRequests[player]=now
            persistence.preference(player,id,(...))
            return
        end
        if select("#",...)~=0 or action~="equip" or not Rules.isProperty(id) then return end
        if blocked(player) or not liveRoot(player) or not Inventory.has(player,id) then
            status(player,"Seleção indisponível ou propriedade não descoberta.")
            return
        end
        -- The bootstrap owns the laboratory selection and calls Inventory.equip.
        if onEquip(player,id) then status(player,"Propriedade equipada.") else status(player,"Bancada indisponível.") end
    end)
    local terminal=Instance.new("Part")
    terminal.Name="ExplorationBeacon"
    terminal.Size=Vector3.new(5,5,5)
    terminal.Position=Vector3.new(C.TERMINAL.x,C.TERMINAL.y,C.TERMINAL.z)
    terminal.Anchored=true
    terminal.Color=Color3.fromRGB(70,190,125)
    terminal.Material=Enum.Material.Neon
    terminal:SetAttribute("BR_VisualKey","challenge.explore_beacon")
    terminal.Parent=world
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText="Investigar"
    prompt.ObjectText="Terminal de exploração"
    prompt.MaxActivationDistance=9
    prompt:SetAttribute("BR_PromptKind","terminal"); prompt:SetAttribute("BR_OwnerUserId",0)
    prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton; prompt.ClickablePrompt=true
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.RequiresLineOfSight=false
    prompt.Parent=terminal
    if registry then registry.register("ExplorationBeacon",prompt,terminal,0,9) end
    prompt.Triggered:Connect(function(player)
        if not request(player) or blocked(player) or (registry and not registry.allowed("ExplorationBeacon",player,terminal,prompt)) or not terminal:IsDescendantOf(workspace) or not terminal.Anchored or not prompt.Enabled or prompt.Parent~=terminal then return end
        local root=liveRoot(player)
        if not root or not ((root.Position-terminal.Position).Magnitude<=9) then return end
        local s=active(player)
        if not s then return end
        if Rules.explore(s) then sync(player,s); status(player,"Terminal descoberto! Desafio e recompensa registrados.")
        else status(player,"Terminal já registrado.") end
    end)
end
return table.freeze(Inventory)
]====]},
    {parent = ss, class = "ModuleScript", name = "KnockbackService", source = [====[
-- No client-supplied vectors, force or target; one mass-scaled impulse.
local Rules = require(script.Parent:WaitForChild("ImpactRules"))
local Ragdoll = require(script.Parent:WaitForChild("RagdollService"))
local Knockback = {}
local function validVector(v)
    return Rules.finite(v.X) and Rules.finite(v.Y) and Rules.finite(v.Z)
end
function Knockback.apply(state, profile, direction)
    local roots = Ragdoll.assemblies(state.parts)
    local total = 0
    for _, root in ipairs(roots) do
        if not Rules.finite(root.AssemblyMass) or root.AssemblyMass <= 0 then return false end
        total += root.AssemblyMass
    end
    if direction and (not validVector(direction) or direction.Magnitude < 0.001) then return false end
    local delta = Vector3.new(0, profile.up, profile.forward)
    if direction then
        local flat = Vector3.new(direction.X, 0, direction.Z)
        if flat.Magnitude < 0.001 then return false end
        delta = Vector3.new(0, profile.up, 0) + flat.Unit * profile.forward
    end
    local factor = Rules.impulseScale(total, delta.Magnitude)
    if not factor then return false end
    -- Validate all mass before applying anything. Reset initial velocity, not additive.
    for _, root in ipairs(roots) do
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root:ApplyImpulse(delta * (root.AssemblyMass * factor))
    end
    return true
end
function Knockback.limit(state)
    for _, root in ipairs(Ragdoll.assemblies(state.parts)) do
        local linear, angular = root.AssemblyLinearVelocity, root.AssemblyAngularVelocity
        if not validVector(linear) or not validVector(angular) then return false end
        if linear.Magnitude > Rules.MAX_LINEAR then root.AssemblyLinearVelocity = linear.Unit * Rules.MAX_LINEAR end
        if angular.Magnitude > Rules.MAX_ANGULAR then root.AssemblyAngularVelocity = angular.Unit * Rules.MAX_ANGULAR end
    end
    return true
end
return table.freeze(Knockback)
]====]},
    {parent = ss, class = "ModuleScript", name = "MemoryProfileStore", source = [====[
-- In-memory UpdateAsync fake, no access to live DataStore.
local M={}
function M.new(copy)
    local self={records={},calls=0,failBefore=0,failAfter=0,replay=false}
    function self:UpdateAsync(key,transform)
        self.calls=self.calls+1
        if self.failBefore>0 then self.failBefore=self.failBefore-1; error("mock unavailable") end
        local old=self.records[key]
        if self.replay then transform(old and copy(old) or nil) end
        local result=transform(old and copy(old) or nil)
        if result==nil then return nil end
        self.records[key]=copy(result)
        if self.failAfter>0 then self.failAfter=self.failAfter-1; error("mock response lost") end
        return copy(result)
    end
    return self
end
return table.freeze(M)
]====]},
    {parent = ss, class = "ModuleScript", name = "PersistenceRules", source = [====[
-- P08 storage envelope v2; P05 profile schema remains v1 for BR_Inventory.
local D={}
D.VERSION=2
D.LEASE=180
D.SAFETY=20
D.AUTOSAVE=60
D.RETRY=10
D.MAX_ATTEMPTS=4
D.STORE="BR_Profiles_v1"
D.LIVE_ENABLED=false -- explicit release gate; Studio ALWAYS uses isolated memory.
local properties={Elasticity=true,Antigravity=true,Propulsion=true}
local recipes={["Antigravity+Elasticity"]={"Antigravity","Elasticity"},["Elasticity+Propulsion"]={"Elasticity","Propulsion"},["Antigravity+Propulsion"]={"Antigravity","Propulsion"}}
local rewards={first_discovery={20,5},first_activation={40,10},explore_beacon={35,10},first_recipe={50,15},combined_activation={60,20}}
function D.integer(n)
    return type(n)=="number" and n>=0 and n<=9007199254740991 and n%1==0
end
function D.copy(t)
    local out={}
    for k,v in pairs(t) do out[k]=type(v)=="table" and D.copy(v) or v end
    return out
end
local profileFields={schemaVersion=true,revision=true,xp=true,credits=true,discovered=true,recipes=true,completed=true,equipped=true}
local envelopeFields={version=true,generation=true,sequence=true,owner=true,expires=true,profile=true,preferences=true}
local preferenceFields={quality=true,reducedMotion=true}
local function known(t,fields)
    for k in pairs(t) do if not fields[k] then return false end end
    return true
end
local function map(m,allowed)
    if type(m)~="table" then return false end
    for k,v in pairs(m) do if not allowed[k] or v~=true then return false end end
    return true
end
-- All MVP awards are finite and represented by the existing P05 ledger.
-- Refuse inconsistent/unknown records rather than silently dropping data.
function D.validProfile(p)
    if type(p)~="table" or not known(p,profileFields) or p.schemaVersion~=1 or not D.integer(p.revision) or not D.integer(p.xp) or not D.integer(p.credits)
        or not map(p.discovered,properties) or not map(p.recipes,recipes) or not map(p.completed,rewards)
        or type(p.equipped)~="string" or (p.equipped~="" and not p.discovered[p.equipped]) then return false end
    local xp,credits=0,0
    for _ in pairs(p.discovered) do xp=xp+15 end
    for k in pairs(p.recipes) do
        local pair=recipes[k]
        if not p.discovered[pair[1]] or not p.discovered[pair[2]] then return false end
        xp=xp+25
    end
    for k in pairs(p.completed) do xp=xp+rewards[k][1]; credits=credits+rewards[k][2] end
    if p.completed.first_activation and not p.discovered.Antigravity then return false end
    if p.completed.explore_beacon and not p.discovered.Propulsion then return false end
    if (next(p.discovered)~=nil)~= (p.completed.first_discovery==true) then return false end
    if (next(p.recipes)~=nil)~=(p.completed.first_recipe==true) then return false end
    if p.completed.combined_activation and (not p.completed.first_activation or not p.completed.first_recipe) then return false end
    return xp==p.xp and credits==p.credits
end
function D.defaults()
    return {quality="low",reducedMotion=false}
end
function D.validPreferences(p)
    return type(p)=="table" and known(p,preferenceFields) and (p.quality=="low" or p.quality=="medium" or p.quality=="high") and type(p.reducedMotion)=="boolean"
end
function D.preference(p,key,value)
    if not D.validPreferences(p) then return nil end
    local n={quality=p.quality,reducedMotion=p.reducedMotion}
    if key=="quality" and (value=="low" or value=="medium" or value=="high") then n.quality=value
    elseif key=="reducedMotion" and type(value)=="boolean" then n.reducedMotion=value
    else return nil end
    return n
end
local function clean(p)
    return {schemaVersion=1,revision=p.revision,xp=p.xp,credits=p.credits,discovered=D.copy(p.discovered),recipes=D.copy(p.recipes),completed=D.copy(p.completed),equipped=p.equipped}
end
function D.decode(raw,newProfile)
    if raw==nil then
        if not D.validProfile(newProfile) then return nil,"invalid_default" end
        return {version=2,generation=0,sequence=0,owner="",expires=0,profile=clean(newProfile),preferences=D.defaults()}
    end
    if type(raw)~="table" then return nil,"invalid_record" end
    -- Explicit migration only for the exact known P05 bare export schema.
    if raw.version==nil and raw.schemaVersion==1 and D.validProfile(raw) then
        return {version=2,generation=0,sequence=0,owner="",expires=0,profile=clean(raw),preferences=D.defaults()}
    end
    if raw.version~=2 then return nil,"unsupported_version" end
    if not known(raw,envelopeFields) or not D.integer(raw.generation) or not D.integer(raw.sequence) or not D.integer(raw.expires)
        or type(raw.owner)~="string" or #raw.owner>160
        or (raw.owner=="" and raw.expires~=0) or (raw.owner~="" and raw.expires==0)
        or not D.validProfile(raw.profile) or not D.validPreferences(raw.preferences) then return nil,"invalid_record" end
    return {version=2,generation=raw.generation,sequence=raw.sequence,owner=raw.owner,expires=raw.expires,profile=clean(raw.profile),preferences={quality=raw.preferences.quality,reducedMotion=raw.preferences.reducedMotion}}
end
function D.acquire(raw,defaultProfile,token,now,recoveryOnly)
    if type(token)~="string" or token=="" or #token>160 or not D.integer(now) then return nil,"invalid_session" end
    if recoveryOnly and (type(raw)~="table" or raw.version~=2 or raw.owner~=token or not D.integer(raw.expires) or raw.expires<=now) then return nil,"not_owned" end
    local r,why=D.decode(raw,defaultProfile)
    if not r then return nil,why end
    if r.owner~="" and r.owner~=token and r.expires>now then return nil,"locked" end
    if r.owner~=token or r.expires<=now then
        if r.generation>=9007199254740991 then return nil,"invalid_record" end
        r.generation=r.generation+1; r.sequence=0
    end
    r.owner=token; r.expires=now+D.LEASE
    return r
end
function D.monotone(old,new)
    if not D.validProfile(old) or not D.validProfile(new) or new.revision<old.revision or new.xp<old.xp or new.credits<old.credits then return false end
    for _,field in ipairs({"discovered","recipes","completed"}) do
        for id in pairs(old[field]) do if new[field][id]~=true then return false end end
    end
    if new.revision==old.revision and (old.xp~=new.xp or old.credits~=new.credits or old.equipped~=new.equipped) then return false end
    return true
end
function D.save(raw,token,generation,sequence,profile,preferences,now,release)
    if raw==nil then return nil,"missing_record" end
    local r,why=D.decode(raw,nil)
    if not r then return nil,why end
    if not D.integer(now) or not D.integer(sequence) or not D.integer(generation) then return nil,"invalid_session" end
    if r.owner~=token or r.generation~=generation or r.expires<=now then return nil,"lost_session" end
    if sequence<=r.sequence then return nil,"stale_sequence" end
    if not D.monotone(r.profile,profile) or not D.validPreferences(preferences) then return nil,"invalid_snapshot" end
    r.profile=clean(profile); r.preferences={quality=preferences.quality,reducedMotion=preferences.reducedMotion}
    r.sequence=sequence
    r.owner=release and "" or token; r.expires=release and 0 or now+D.LEASE
    return r
end
return table.freeze(D)
]====]},
    {parent = ss, class = "ModuleScript", name = "PersistenceService", source = [====[
-- Server-only lifecycle. Live access is deliberately gated pending release review.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local D=require(script.Parent:WaitForChild("PersistenceRules"))
local S=require(script.Parent:WaitForChild("ProfileSession"))
local M=require(script.Parent:WaitForChild("MemoryProfileStore"))
local R=require(script.Parent:WaitForChild("ProgressionRules"))
local Service={}
local entries={}
local started=false
local stopping=false
local api
local inflight=0
local MAX_INFLIGHT=4
local onLoaded
local access
local function status(p,value)
    if p.Parent==Players then p:SetAttribute("BR_ProfileStatus",value) end
end
local close
local function fail(p,e,reason)
    if e.session and not e.session.lost and os.time()<e.session.expires then close(e) else e.phase="failed" end
    status(p,"Perfil indisponível. Nenhum dado foi substituído.")
    warn("[BR P08] profile unavailable:",reason)
    if p.Parent==Players then p:Kick("Seu perfil não está disponível com segurança. Tente entrar novamente.") end
end
close=function(e)
    if e.phase=="failed" or e.phase=="closing" then return end
    e.phase="closing"
    e.closeDeadline=os.clock()+25
    e.due=0
    if e.session then e.session.closing=true end
end
local function process(p,e)
    if e.running or os.clock()<e.due or inflight>=MAX_INFLIGHT then return end
    e.running=true
    task.spawn(function()
        local ok,err=pcall(function()
            if e.phase=="loading" then
                e.attempted=true
                local session,why=api.open(e.key,e.token)
                if session then
                    e.session=session
                    if e.phase=="closing" or p.Parent~=Players or stopping then
                        close(e)
                    elseif api.ready(session) then
                        e.phase="active"
                        e.due=os.clock()+D.AUTOSAVE+math.random(0,8)
                        onLoaded(p,session.profile,session.preferences)
                        status(p,"Alpha: perfil temporário carregado.")
                    else
                        fail(p,e,"expired_load")
                    end
                elseif e.phase=="closing" then
                    -- An ambiguous acquisition may have committed; retry same token
                    -- to release if possible, never open gameplay.
                    e.due=os.clock()+2
                else
                    if why~="budget" then e.attempts=e.attempts+1 end
                    if e.attempts>=D.MAX_ATTEMPTS or os.clock()>=e.loadDeadline then fail(p,e,why)
                    else e.due=os.clock()+math.min(8,2^math.max(1,e.attempts)) end
                end
            elseif e.phase=="active" then
                if not api.ready(e.session) then fail(p,e,"lease_expired"); return end
                local saved,why=api.flush(e.session,false)
                if e.phase=="closing" then e.due=0; return end
                if saved then
                    e.due=os.clock()+D.AUTOSAVE+math.random(0,8)
                    status(p,"Progresso temporário salvo neste servidor.")
                elseif e.session.lost or not api.ready(e.session) then fail(p,e,why)
                else e.due=os.clock()+D.RETRY; status(p,"Salvamento pendente. Tentaremos novamente.") end
            elseif e.phase=="closing" then
                if os.clock()>=e.closeDeadline then
                    warn("[BR P08] final save deadline reached")
                    entries[p]=nil; return
                end
                if not e.session then
                    -- Only retry an attempted open; never create a profile for a
                    -- player who left before any request was issued.
                    if not e.attempted then entries[p]=nil; return end
                    local session,why=api.open(e.key,e.token,true)
                    if session then e.session=session; session.closing=true
                    elseif why=="not_owned" or why=="locked" or why=="invalid_record" or why=="unsupported_version" then entries[p]=nil; return
                    else e.due=os.clock()+2; return end
                end
                local saved,why=api.flush(e.session,true)
                if saved or e.session.lost then
                    if not saved then warn("[BR P08] final save not confirmed:",why) end
                    entries[p]=nil
                else e.due=os.clock()+2 end
            end
        end)
        e.running=false
        if not ok then
            warn("[BR P08] lifecycle error:",err)
            if e.phase=="closing" then e.due=os.clock()+2 else fail(p,e,"internal_error") end
        end
    end)
end
local function add(p)
    if stopping or entries[p] or p.Parent~=Players then return end
    if access and not access.allowed(p) then p:Kick("Alpha fechada: conta não autorizada."); return end
    local token=HttpService:GenerateGUID(false)
    entries[p]={key="u:"..tostring(p.UserId),token=token,phase="loading",attempts=0,due=0,loadDeadline=os.clock()+30}
    status(p,"Carregando perfil…")
end
function Service.ready(p)
    local e=entries[p]
    return e~=nil and e.phase=="active" and api.ready(e.session)
end
function Service.preference(p,key,value)
    if not Service.ready(p) then return false end
    local s=entries[p].session
    local updated=D.preference(s.preferences,key,value)
    if not updated then return false end
    s.preferences=updated
    p:SetAttribute("BR_LocalQuality",updated.quality)
    p:SetAttribute("BR_LocalReducedMotion",updated.reducedMotion)
    return true
end
function Service.start(loaded,alphaAccess)
    assert(not started,"Persistence already started")
    started=true; onLoaded=loaded; access=alphaAccess
    local studio=RunService:IsStudio()
    assert(D.LIVE_ENABLED==false,"Production persistence forbidden in Alpha 01")
    if not studio and not access then
        local function reject(p) p:Kick("Alpha fechada: configuração não autorizada.") end
        Players.PlayerAdded:Connect(reject)
        for _,p in ipairs(Players:GetPlayers()) do reject(p) end
        return
    end
    -- Both Studio and hosted alpha use a fresh server-local store. No production API.
    local backend=M.new(D.copy)
    local store={}
    function store:UpdateAsync(key,transform)
        if inflight>=MAX_INFLIGHT then error("local concurrency limit") end
        inflight=inflight+1
        local ok,result=pcall(function() return backend:UpdateAsync(key,transform) end)
        inflight=inflight-1
        if not ok then error(result) end
        return result
    end
    local function budget(_urgent)
        return inflight<MAX_INFLIGHT
    end
    api=S.new(D,store,os.time,budget,R.new)
    Players.PlayerAdded:Connect(add)
    Players.PlayerRemoving:Connect(function(p)
        local e=entries[p]
        if e then if e.phase=="failed" then entries[p]=nil else close(e) end end
    end)
    for _,p in ipairs(Players:GetPlayers()) do add(p) end
    local function tick()
        for p,e in pairs(entries) do
            if e.phase=="active" and not api.ready(e.session) and not e.running then fail(p,e,"lease_expired") end
            if e.phase=="loading" and os.clock()>=e.loadDeadline and not e.running then fail(p,e,"load_timeout") end
            if e.phase=="closing" then process(p,e) end
        end
        if stopping then return end
        for p,e in pairs(entries) do
            if e.phase=="loading" and not e.running and os.clock()>=e.due then
                process(p,e)
            elseif e.phase=="active" then process(p,e) end
        end
    end
    task.spawn(function() while not stopping do tick(); task.wait(1) end end)
    game:BindToClose(function()
        stopping=true
        local deadline=os.clock()+25
        for _,e in pairs(entries) do close(e) end
        while next(entries) and os.clock()<deadline do
            tick()
            for p,e in pairs(entries) do if e.phase=="failed" then entries[p]=nil end end
            task.wait(.2)
        end
        if next(entries) then warn("[BR P08] shutdown ended with unconfirmed saves") end
    end)
end
return table.freeze(Service)
]====]},
    {parent = ss, class = "ModuleScript", name = "PhysicsEffects", source = [====[
-- P02: one bounded activation per cube; authoritative server only.
local Effects = {}
local FORCE = "BR_Force"
local ATTACHMENT = "BR_Attachment"

function Effects.clear(state)
    state.token += 1
    local cube = state.cube
    for _, child in cube:GetChildren() do
        if child.Name == FORCE or child.Name == ATTACHMENT then child:Destroy() end
    end
    cube.CustomPhysicalProperties = nil
end

function Effects.park(state)
    Effects.clear(state)
    local cube = state.cube
    cube.Anchored = true
    cube.CFrame = CFrame.new(state.home)
    cube.AssemblyLinearVelocity = Vector3.zero
    cube.AssemblyAngularVelocity = Vector3.zero
end

function Effects.activate(state, recipe, bounce)
    Effects.park(state)
    local cube = state.cube
    if recipe.elastic then
        cube.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, bounce, 1, 100)
    end
    cube.Anchored = false
    local canSet = cube:CanSetNetworkOwnership()
    if not canSet then Effects.park(state); return false end
    cube:SetNetworkOwner(nil)
    local mass = cube.AssemblyMass
    if recipe.gravityDuration > 0 then
        local attachment = Instance.new("Attachment")
        attachment.Name = ATTACHMENT
        attachment.Parent = cube
        local force = Instance.new("VectorForce")
        force.Name = FORCE
        force.Attachment0 = attachment
        force.RelativeTo = Enum.ActuatorRelativeTo.World
        force.ApplyAtCenterOfMass = true
        force.Force = Vector3.new(0, mass * workspace.Gravity, 0)
        force.Parent = cube
        local token = state.token
        task.delay(recipe.gravityDuration, function()
            if state.token ~= token or not cube.Parent then return end
            -- Only expire gravity; elasticity must survive the floating phase.
            force:Destroy()
            attachment:Destroy()
        end)
    end
    cube:ApplyImpulse(Vector3.new(0, recipe.up, recipe.forward * (state.forwardSign or 1)) * mass)
    return true
end

return table.freeze(Effects)
]====]},
    {parent = ss, class = "ModuleScript", name = "ProfileSession", source = [====[
-- Pure session adapter; injected UpdateAsync-compatible store, clock and budget.
-- No waits inside transform callbacks. No fallback profile on failed read.
local S={}
function S.new(D,store,clock,budget,defaultProfile)
    local api={}
    local function update(key,transform,urgent)
        if not budget(urgent) then return nil,"budget" end
        local reason="cancelled"
        local ok,result=pcall(function()
            return store:UpdateAsync(key,function(old)
                local value,why=transform(old,clock())
                reason=why or "cancelled"
                return value
            end)
        end)
        if not ok then return nil,"storage_error" end
        if result==nil then return nil,reason end
        return result
    end
    function api.open(key,token,recoveryOnly)
        local r,why=update(key,function(old,now) return D.acquire(old,defaultProfile(),token,now,recoveryOnly) end,recoveryOnly==true)
        if not r then return nil,why end
        if r.owner~=token then return nil,"lost_session" end
        return {key=key,token=token,generation=r.generation,sequence=r.sequence,expires=r.expires,
            profile=D.copy(r.profile),preferences=D.copy(r.preferences),busy=false,closing=false,lost=false}
    end
    function api.ready(s)
        return s~=nil and not s.closing and not s.lost and clock()<s.expires-D.SAFETY
    end
    function api.flush(s,release)
        if s.lost then return false,"lost_session" end
        if s.busy then return false,"busy" end
        if clock()>=s.expires then s.lost=true; return false,"lost_session" end
        if s.closing and not release then return false,"closing" end
        s.busy=true
        -- Sequence advances even when response is lost: later snapshots cannot roll back.
        s.sequence=s.sequence+1
        local seq=s.sequence
        local profile=D.copy(s.profile)
        local preferences=D.copy(s.preferences)
        local r,why=update(s.key,function(old,now)
            return D.save(old,s.token,s.generation,seq,profile,preferences,now,release)
        end,release==true)
        s.busy=false
        if not r then
            if why=="lost_session" or why=="stale_sequence" or why=="invalid_snapshot" or why=="missing_record" or why=="unsupported_version" or why=="invalid_record" then s.lost=true end
            return false,why
        end
        if r.generation~=s.generation or r.sequence~=seq or r.owner~=(release and "" or s.token) then s.lost=true; return false,"unexpected_response" end
        s.expires=r.expires
        if release then s.lost=true end
        return true
    end
    return api
end
return table.freeze(S)
]====]},
    {parent = ss, class = "ModuleScript", name = "ProgressionRules", source = [====[
-- Pure progression domain. All grants are finite, catalogued and idempotent.
local R = {}
R.VERSION = 1
R.PROPERTIES = table.freeze({"Elasticity","Antigravity","Propulsion"})
R.RECIPES = table.freeze({"Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"})
R.CHALLENGES = table.freeze({"first_discovery","first_activation","explore_beacon","first_recipe","combined_activation"})
local propertySet = {Elasticity=true,Antigravity=true,Propulsion=true}
local recipeParts = {
    ["Antigravity+Elasticity"]={"Antigravity","Elasticity"},
    ["Elasticity+Propulsion"]={"Elasticity","Propulsion"},
    ["Antigravity+Propulsion"]={"Antigravity","Propulsion"},
}
local rewards = {
    first_discovery={xp=20,credits=5},
    first_activation={xp=40,credits=10,unlock="Antigravity"},
    explore_beacon={xp=35,credits=10,unlock="Propulsion"},
    first_recipe={xp=50,credits=15},
    combined_activation={xp=60,credits=20},
}
function R.new()
    return {schemaVersion=R.VERSION, revision=0, xp=0, credits=0, discovered={}, recipes={}, completed={}, equipped=""}
end
function R.level(xp)
    return math.floor(xp/100)+1
end
function R.isProperty(id)
    return type(id)=="string" and propertySet[id]==true
end
local function grantProperty(s,id)
    if not R.isProperty(id) or s.discovered[id] then return false end
    s.discovered[id]=true
    s.xp=s.xp+15
    return true
end
-- Private reward ledger; only trusted domain events below can complete challenges.
local function complete(s,id)
    local reward=rewards[id]
    if not reward or s.completed[id] then return false end
    s.completed[id]=true
    s.xp=s.xp+reward.xp
    s.credits=s.credits+reward.credits
    if reward.unlock then grantProperty(s,reward.unlock) end
    return true
end
local function changed(s)
    s.revision=s.revision+1
    return true
end
function R.discover(s,id)
    if not grantProperty(s,id) then return false end
    complete(s,"first_discovery")
    return changed(s)
end
function R.equip(s,id)
    if not R.isProperty(id) or not s.discovered[id] then return false end
    if s.equipped==id then return true end
    s.equipped=id
    return changed(s)
end
function R.clear(s)
    if s.equipped=="" then return false end
    s.equipped=""
    return changed(s)
end
function R.explore(s)
    if not complete(s,"explore_beacon") then return false end
    complete(s,"first_discovery")
    return changed(s)
end
function R.recordRecipe(s,key)
    if type(key)~="string" then return false end
    local parts=recipeParts[key]
    if not parts or s.recipes[key] or not s.discovered[parts[1]] or not s.discovered[parts[2]] then return false end
    s.recipes[key]=true
    s.xp=s.xp+25
    complete(s,"first_recipe")
    return changed(s)
end
function R.activated(s,key)
    if type(key)~="string" then return false end
    if not s.discovered[key] and not (recipeParts[key] and s.recipes[key]) then return false end
    local first=complete(s,"first_activation")
    local combined=recipeParts[key] and complete(s,"combined_activation")
    if first or combined then return changed(s) end
    return false
end
local function copyMap(source)
    local result={}
    for id,value in pairs(source) do result[id]=value end
    return result
end
-- Detached, JSON/DataStore-safe v1 record. Derived level is not persisted.
function R.export(s)
    return {schemaVersion=s.schemaVersion,revision=s.revision,xp=s.xp,credits=s.credits,
        discovered=copyMap(s.discovered),recipes=copyMap(s.recipes),completed=copyMap(s.completed),equipped=s.equipped}
end
function R.snapshot(s)
    local view=R.export(s)
    view.level=R.level(s.xp)
    view.nextLevelXP=view.level*100
    return view
end
return table.freeze(R)
]====]},
    {parent = ss, class = "Script", name = "Prototype", source = [====[
-- P06: Sector Zero cumulative gameplay; layout is data-driven.
-- No paid assets, persistence or external services.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("BreakReality")
local Properties = require(shared:WaitForChild("Properties"))
local Combinations = require(shared:WaitForChild("Combinations"))
local Effects = require(script.Parent:WaitForChild("PhysicsEffects"))
local Impact = require(script.Parent:WaitForChild("ImpactService"))
local Arena = require(script.Parent:WaitForChild("ArenaService"))
local Inventory = require(script.Parent:WaitForChild("InventoryService"))
local Persistence = require(script.Parent:WaitForChild("PersistenceService"))
local Alpha=require(script.Parent:WaitForChild("AlphaSession"))
local Art=require(script.Parent:WaitForChild("AlphaWorld"))
local C = require(shared:WaitForChild("WorldConfig"))
local World = require(script.Parent:WaitForChild("WorldBuilder"))
local Controls=require(shared:WaitForChild("ControlConfig"))
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Registry=require(script.Parent:WaitForChild("InteractionRegistry"))
local Regions=require(script.Parent:WaitForChild("RegionService"))
local RANGE=Controls.RANGE.station
local COOLDOWN = 2
local MAX_STATIONS = C.STATION_COUNT
local old = workspace:FindFirstChild("BR_Prototype")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "BR_Prototype"
world.Parent = workspace
local Allocation=require(script.Parent:WaitForChild("StationAllocation"))
local slots=Allocation.new(MAX_STATIONS)
local states = {}
-- Cubes never push avatars or one another; anchored scenery remains solid.
local CUBES, AVATARS = "BR_Cubes", "BR_Avatars"
for _, group in {CUBES, AVATARS} do
    if not PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:RegisterCollisionGroup(group) end
end
PhysicsService:CollisionGroupSetCollidable(CUBES, CUBES, false)
PhysicsService:CollisionGroupSetCollidable(CUBES, AVATARS, false)

local function part(name, size, position, color, anchored)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position, p.Color, p.Anchored = name, size, position, color, anchored
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = world
    return p
end
local function prompt(parent, action, object, key, kind, owner, range)
    local p = Instance.new("ProximityPrompt")
    p.ActionText, p.ObjectText = action, object
    p.KeyboardKeyCode = key
    p.MaxActivationDistance=range
    p:SetAttribute("BR_PromptKind",kind)
    p:SetAttribute("BR_OwnerUserId",owner or 0)
    p.ClickablePrompt=true
    p.RequiresLineOfSight = false
    p.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
    p.GamepadKeyCode=kind=="activate" and Enum.KeyCode.ButtonY or Enum.KeyCode.ButtonX
    p.Parent = parent
    Registry.register(parent.Name,p,parent,owner or 0,range)
    return p
end
local function near(player, target, trigger, range)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return player.Parent==Players and root and root:IsA("BasePart") and not root.Anchored and hum and hum.Health>0
        and target.Anchored and target:IsDescendantOf(world) and trigger.Enabled and trigger.Parent==target
        and (root.Position-target.Position).Magnitude<=range
end
local function msg(player, value)
    player:SetAttribute("BR_Status", value)
end
-- Read-only confirmed presentation signal. No client-supplied targets, no new RemoteEvent.
local function visualEvent(player,kind,key,target,origin)
    player:SetAttribute("BR_PresentationEvent",HttpService:JSONEncode({
        kind=kind,key=key,target=target.Name,origin=origin and origin.Name or "",
        at=workspace:GetServerTimeNow(),
    }))
end
local function allowed(player, state, target, trigger, range)
    if states[player] ~= state or Impact.isActive(player) or Arena.isEngaged(player) then return false end
    if not Inventory.ready(player) then msg(player,"Aguarde o carregamento seguro do perfil."); return false end
    local now = os.clock()
    if now - (state.lastRequest or -math.huge) < 0.25 then return false end
    state.lastRequest = now
    if not Registry.allowed(target.Name,player,target,trigger) or not near(player,target,trigger,range) or not Guard.allowed(player) then msg(player, "Aproxime-se da estação."); return false end
    return true
end
local function ready(player, state)
    local now = workspace:GetServerTimeNow()
    if now < state.nextAction then msg(player, "Aguarde a recarga."); return false end
    state.nextAction = now + COOLDOWN
    player:SetAttribute("BR_ReadyAt", state.nextAction)
    return true
end
local function syncApplied(state, player)
    local recipe = Combinations.resolve(state.applied)
    player:SetAttribute("BR_Applied", #state.applied > 0 and Combinations.labels(state.applied) or "—")
    player:SetAttribute("BR_AppliedCount", #state.applied)
    player:SetAttribute("BR_Combo", #state.applied == 2 and recipe and recipe.label or "—")
    player:SetAttribute("BR_SelectedApplicable",state.selected~=nil and not table.find(state.applied,state.selected) and #state.applied<2)
    player:SetAttribute("BR_SelectedKey",state.selected or "")
    state.cube.Color = recipe and recipe.color or Color3.fromRGB(220, 225, 235)
    local visualKey=Combinations.key(state.applied)
    player:SetAttribute("BR_AppliedKey",visualKey or "")
    state.cube:SetAttribute("BR_VisualKey", visualKey and ("cube."..visualKey) or "cube.default")
    state.cube:SetAttribute("BR_RecipeKey", visualKey or "")
end
local function reset(state, player)
    Effects.park(state)
    state.selected, state.applied = nil, {}
    Inventory.clear(player)
    player:SetAttribute("BR_ReadyAt", state.nextAction)
    player:SetAttribute("BR_Selected", "—")
    syncApplied(state, player)
    msg(player, "Extraia uma propriedade de um núcleo colorido.")
end

local floors = World.build(world)
local artOK,artError=pcall(Art.build,world)
if not artOK then
    local partial=world:FindFirstChild("ART008_Alpha01"); if partial then partial:Destroy() end
    warn("[BR Alpha01] visual layer failed; gameplay retained:",artError)
end
local spawn = Instance.new("SpawnLocation")
spawn.Name = "BR_Spawn"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(C.SPAWN.x,C.SPAWN.y,C.SPAWN.z)
spawn.Color = Color3.fromRGB(0,229,255)
spawn.Material = Enum.Material.SmoothPlastic
spawn.Transparency = 1
spawn:SetAttribute("BR_VisualKey","spawn.pad")
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration=0
spawn.Parent = world
-- Session selection is synchronized with inventory; applications still require the owned station.
local function selectProperty(player,id)
    local state=states[player]
    if not state or not Inventory.ready(player) or not Inventory.equip(player,id) then return false end
    state.selected=id
    player:SetAttribute("BR_Selected",Properties[id].label)
    player:SetAttribute("BR_SelectedKey",id)
    player:SetAttribute("BR_SelectedApplicable",not table.find(state.applied,id) and #state.applied<2)
    return true
end
Inventory.start(world,function(player)
    return Impact.isActive(player) or Arena.isEngaged(player) or not Guard.allowed(player)
end,selectProperty,Persistence,Registry,Alpha)
local function sign(part,content,color,offset)
    local gui=Instance.new("BillboardGui"); gui.Name="BR_ObjectSign"; gui.Size=UDim2.fromOffset(150,42); gui.StudsOffset=Vector3.new(0,offset,0); gui.MaxDistance=42; gui.Parent=part
    local t=Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundColor3=Color3.fromRGB(21,25,34); t.BackgroundTransparency=.12; t.TextColor3=color; t.TextScaled=true; t.TextWrapped=true; t.Font=Enum.Font.GothamBold; t.Text=content; t.Parent=gui
end
local function tutorial(player,state,event)
    state.tutorial=Controls.advance(state.tutorial,event,#state.applied)
    player:SetAttribute("BR_TutorialStep",state.tutorial)
end
local sourceIds = {"Elasticity", "Antigravity", "Propulsion"}
for i, id in ipairs(sourceIds) do
    local def = Properties[id]
    local p = part("Source_" .. id, Vector3.new(6, 5, 6), Vector3.new(C.SOURCE_X[i], C.SOURCE_Y, C.SOURCE_Z), def.color, true)
    p.Material = Enum.Material.Neon
    p:SetAttribute("BR_VisualKey", "property."..id)
    sign(p,def.label.."\nNÚCLEO",def.color,4.5)
    local extraction=prompt(p,"Extrair",def.label,Enum.KeyCode[Controls.KEYS.extract],"source",0,Controls.RANGE.source)
    extraction.Triggered:Connect(function(player)
        local state = states[player]
        if not state or not allowed(player,state,p,extraction,Controls.RANGE.source) or not ready(player, state) then return end
        if not Inventory.discover(player,id) or not selectProperty(player,id) then return end
        msg(player, "Propriedade extraída. Vá à sua bancada.")
        visualEvent(player,"extraction",id,p,nil)
        tutorial(player,state,"extract")
    end)
end
part("ElevatedTarget", Vector3.new(12, 1, 12), Vector3.new(C.TARGET.x,C.TARGET.y,C.TARGET.z), Color3.fromRGB(77, 128, 140), true)

local function setup(player)
    if states[player] or player.Parent~=Players or not Alpha.allowed(player) then return end
    player.RespawnLocation = spawn
    local index=slots.claim(player)
    if not index then msg(player,"Laboratório cheio. Aguardando bancada."); return end
    local layout = C.station(index)
    local home = Vector3.new(layout.x, layout.y, layout.z)
    local cube = part("Cube_" .. player.UserId, Vector3.new(3, 3, 3), home, Color3.fromRGB(220, 225, 235), true)
    local console = part("Console_" .. player.UserId, Vector3.new(4, 2, 3), Vector3.new(layout.x,layout.y-1,layout.consoleZ), Color3.fromRGB(41, 102, 103), true)
    cube.CollisionGroup = CUBES
    cube:SetAttribute("BR_EffectPulse",0)
    console.Material=Enum.Material.Metal
    console:SetAttribute("BR_VisualKey","station.console")
    console:SetAttribute("BR_StationIndex",index)
    local state = {cube = cube, console = console, home = home, index = index, tutorial=0, nextAction = 0, token = 0, applied = {}, layout=layout, forwardSign=layout.direction}
    states[player] = state
    player.RespawnLocation = spawn
    player:SetAttribute("BR_Station", index)
    reset(state, player)
    player:SetAttribute("BR_TutorialStep",0)
    local label=string.format("Bancada %02d • %s",index,player.DisplayName)
    sign(console,label,Color3.fromRGB(0,229,255),4)
    for _,object in ipairs({cube,console}) do object:SetAttribute("BR_OwnerUserId",player.UserId); object:SetAttribute("BR_StationIndex",index) end
    local function control(name, offset, color)
        return part(name .. "_" .. player.UserId, Vector3.new(3, 2, 3), console.Position + Vector3.new(offset, 0, 0), color, true)
    end
    local activate = control("Activate", 5, Color3.fromRGB(45, 140, 85))
    local restart = control("Reset", -5, Color3.fromRGB(145, 65, 65))
    state.activate, state.restart = activate, restart
    for _,object in ipairs({activate,restart}) do object:SetAttribute("BR_OwnerUserId",player.UserId); object:SetAttribute("BR_StationIndex",index) end
    sign(activate,"ATIVAR",Color3.fromRGB(49,219,134),2.2)
    sign(restart,"REINICIAR",Color3.fromRGB(255,176,32),2.2)
    local applyPrompt=prompt(console,"Aplicar",label,Enum.KeyCode[Controls.KEYS.apply],"apply",player.UserId,RANGE)
    applyPrompt.Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor,state,console,applyPrompt,RANGE) then return end
        if not state.selected or not Inventory.has(actor,state.selected) then msg(actor, "Extraia ou equipe uma propriedade primeiro."); return end
        local nextIds, reason = Combinations.add(state.applied, state.selected)
        if not nextIds then
            if reason == "duplicate" then msg(actor, "Propriedade já aplicada.")
            elseif reason == "full" then msg(actor, "Limite de 2. Reinicie com R para trocar.")
            else msg(actor, "Combinação incompatível.") end
            return
        end
        Effects.park(state)
        state.applied = nextIds
        syncApplied(state, actor)
        tutorial(actor,state,"apply")
        local recipe = Combinations.resolve(nextIds)
        if #nextIds == 2 then
            Inventory.recordRecipe(actor,Combinations.key(nextIds))
            msg(actor, "Combinação criada: " .. recipe.label .. ". Ative com F.")
            visualEvent(actor,"combination",Combinations.key(nextIds),cube,console)
        else
            msg(actor, "Aplicado! Ative com F ou extraia outra propriedade.")
            visualEvent(actor,"transfer",state.selected,cube,console)
        end
    end)
    local activation=prompt(activate,"Ativar",label,Enum.KeyCode[Controls.KEYS.activate],"activate",player.UserId,RANGE)
    activation.Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor,state,activate,activation,RANGE) then return end
        local recipe = Combinations.resolve(state.applied)
        if not recipe then msg(actor, "Aplique uma propriedade primeiro."); return end
        if not ready(actor, state) then return end
        local ok, activated = pcall(Effects.activate, state, recipe, Properties.Elasticity.bounce)
        if not ok or not activated then
            if not ok then warn("[BREAK REALITY] Falha ao ativar efeito:", activated) end
            Effects.park(state)
            msg(actor, "Objeto indisponível; tente novamente.")
            return
        end
        cube:SetAttribute("BR_EffectPulse",(cube:GetAttribute("BR_EffectPulse") or 0)+1)
        Inventory.activated(actor,Combinations.key(state.applied))
        tutorial(actor,state,"activate")
        msg(actor, "Efeito ativado: " .. recipe.label)
    end)
    local resetPrompt=prompt(restart,"Reiniciar",label,Enum.KeyCode[Controls.KEYS.reset],"reset",player.UserId,RANGE)
    resetPrompt.Triggered:Connect(function(actor)
        if actor == player and allowed(actor,state,restart,resetPrompt,RANGE) then
            reset(state,actor)
            msg(actor,"Bancada reiniciada. Extraia ou equipe uma propriedade.")
        end
    end)
    local function characterAdded(char)
        if state.charConnection then state.charConnection:Disconnect() end
        if state.deathConnection then state.deathConnection:Disconnect() end
        local function classify(item)
            if item:IsA("BasePart") then item.CollisionGroup = AVATARS end
        end
        state.charConnection = char.DescendantAdded:Connect(classify)
        for _, item in char:GetDescendants() do classify(item) end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then state.deathConnection = hum.Died:Connect(function()
            if states[player] == state then reset(state, player) end
        end) end
        if states[player] == state then reset(state, player) end
    end
    state.spawnConnection = player.CharacterAdded:Connect(characterAdded)
    if player.Character then characterAdded(player.Character) end
end
Players.PlayerAdded:Connect(setup)
for _, player in Players:GetPlayers() do setup(player) end
Players.PlayerRemoving:Connect(function(player)
    local nextPlayer=slots.release(player,function(p) return p.Parent==Players end)
    local state = states[player]
    if not state then return end
    states[player]=nil
    if state.charConnection then state.charConnection:Disconnect() end
    if state.spawnConnection then state.spawnConnection:Disconnect() end
    if state.deathConnection then state.deathConnection:Disconnect() end
    Effects.clear(state)
    state.cube:Destroy()
    state.console:Destroy()
    state.activate:Destroy()
    state.restart:Destroy()
    if nextPlayer then setup(nextPlayer) end
end)

-- Bound simulation and recover escaped cubes. One shared 10 Hz monitor.
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed < 0.1 then return end
    elapsed = 0
    for player, state in states do
        local cube = state.cube
        if not cube.Anchored then
            local pos = cube.Position
            if not C.cubeInside(pos.X,pos.Y,pos.Z,state.layout) then
                reset(state, player)
                msg(player, "Cubo recuperado. Extraia novamente.")
            else
                local velocity = cube.AssemblyLinearVelocity
                local angular=cube.AssemblyAngularVelocity
                if not C.finite(velocity.Magnitude) or not C.finite(angular.Magnitude) then reset(state,player)
                elseif not cube:CanSetNetworkOwnership() then reset(state,player)
                else
                    if cube:GetNetworkOwner()~=nil then cube:SetNetworkOwner(nil) end
                    if velocity.Magnitude > 90 then cube.AssemblyLinearVelocity = velocity.Unit * 90 end
                    if angular.Magnitude>25 then cube.AssemblyAngularVelocity=angular.Unit*25 end
                end
            end
        end
    end
end)

-- Environmental and duel impact services are mutually exclusive.
Impact.start(world, function(player, id)
    if id == "Applied" then
        local state = states[player]
        return state and Combinations.resolve(state.applied) or nil
    end
    return Combinations.recipes[id]
end, function(player) return Arena.isEngaged(player) or not Inventory.ready(player) or not Guard.allowed(player) end, floors.TRAIN)
Arena.start(world, function(player) return Impact.isActive(player) or not Inventory.ready(player) end,Impact.isActive)
Guard.start(function(p) return Impact.isActive(p) or Arena.isDown(p) end,Arena.isActive)
Regions.start(world)
World.finalizeCollisionGroups()
World.startRecovery(spawn,function(player) return Impact.isActive(player) or Arena.isActive(player) end)
]====]},
    {parent = ss, class = "ModuleScript", name = "RagdollService", source = [====[
-- R15 standard body: legacy Motor6D and upgraded AnimationConstraint.
local PhysicsService = game:GetService("PhysicsService")
local Ragdoll = {}
local GROUP = "BR_Ragdoll"
local BODY = {Head=true, UpperTorso=true, LowerTorso=true,
    LeftUpperArm=true, LeftLowerArm=true, LeftHand=true, RightUpperArm=true, RightLowerArm=true, RightHand=true,
    LeftUpperLeg=true, LeftLowerLeg=true, LeftFoot=true, RightUpperLeg=true, RightLowerLeg=true, RightFoot=true}
local JOINTS = {Neck=35, Waist=25, LeftShoulder=75, RightShoulder=75,
    LeftElbow=45, RightElbow=45, LeftWrist=30, RightWrist=30,
    LeftHip=55, RightHip=55, LeftKnee=45, RightKnee=45, LeftAnkle=30, RightAnkle=30}

function Ragdoll.init()
    if not PhysicsService:IsCollisionGroupRegistered(GROUP) then PhysicsService:RegisterCollisionGroup(GROUP) end
    for _, other in {GROUP, "BR_Avatars", "BR_Cubes"} do
        if PhysicsService:IsCollisionGroupRegistered(other) then PhysicsService:CollisionGroupSetCollidable(GROUP, other, false) end
    end
end
local function assemblies(parts)
    local result, seen = {}, {}
    for _, saved in ipairs(parts) do
        local part = saved.part
        if part.Parent then
            local root = part.AssemblyRootPart
            if root and not root.Anchored and not seen[root] then seen[root] = true; table.insert(result, root) end
        end
    end
    return result
end
Ragdoll.assemblies = assemblies

local function zero(state)
    for _, root in ipairs(assemblies(state.parts)) do
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

function Ragdoll.restore(state, recovery)
    if state.restored then return end
    state.restored = true
    local char, hum = state.character, state.humanoid
    if char.Parent then zero(state) end
    -- Restore original joints before removing temporary constraints.
    for _, saved in ipairs(state.joints) do
        if saved.joint.Parent then saved.joint.Enabled = saved.enabled end
        if saved.socket and saved.socket.Parent then saved.socket.Enabled = saved.socketEnabled end
    end
    for i = #state.created, 1, -1 do state.created[i]:Destroy() end
    for _, saved in ipairs(state.parts) do
        if saved.part.Parent then
            saved.part.CanCollide = saved.collide
            saved.part.CollisionGroup = saved.group
        end
    end
    if hum.Parent then
        hum.RequiresNeck = state.requiresNeck
        hum.AutoRotate = state.autoRotate
        hum.PlatformStand = state.platformStand
        hum.EvaluateStateMachine = state.evaluate
    end
    if char.Parent then
        if recovery and hum.Parent and hum.Health > 0 and state.root.Parent then
            char:PivotTo(recovery * state.rootToPivot)
        end
        zero(state)
        if hum.Parent and hum.Health > 0 and state.evaluate and not state.platformStand then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        for _, root in ipairs(assemblies(state.parts)) do
            if root:CanSetNetworkOwnership() then root:SetNetworkOwnershipAuto() end
        end
    end
end

function Ragdoll.begin(character, humanoid, root)
    if humanoid.RigType ~= Enum.HumanoidRigType.R15 or humanoid.Health <= 0
        or humanoid.Sit or humanoid.PlatformStand or not humanoid.EvaluateStateMachine or root.Anchored then return nil, "rig" end
    local state = {character=character, humanoid=humanoid, root=root, rootToPivot=root.CFrame:ToObjectSpace(character:GetPivot()),
        requiresNeck=humanoid.RequiresNeck, autoRotate=humanoid.AutoRotate, platformStand=humanoid.PlatformStand,
        evaluate=humanoid.EvaluateStateMachine, joints={}, parts={}, created={}}
    local parts = {}
    for name in pairs(BODY) do
        local part = character:FindFirstChild(name)
        if not part or not part:IsA("BasePart") or part.Anchored then return nil, "rig" end
        parts[part] = true
        table.insert(state.parts, {part=part, collide=part.CanCollide, group=part.CollisionGroup})
    end
    table.insert(state.parts, {part=root, collide=root.CanCollide, group=root.CollisionGroup})
    local descendants = character:GetDescendants()
    local seen, rootJoint = {}, false
    for _, joint in ipairs(descendants) do
        local isJoint = joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")
        if isJoint and joint.Enabled and ((joint.Part0 == root and joint.Part1 == character:FindFirstChild("LowerTorso")) or (joint.Part1 == root and joint.Part0 == character:FindFirstChild("LowerTorso"))) then rootJoint = true end
        if JOINTS[joint.Name] and isJoint then
            local p0, p1 = joint.Part0, joint.Part1
            if parts[p0] and parts[p1] and joint.Enabled then
                if seen[joint.Name] then return nil, "rig" end
                seen[joint.Name] = true
                local saved = {joint=joint, enabled=joint.Enabled, p0=p0, p1=p1}
                for _, candidate in ipairs(descendants) do
                    if candidate:IsA("BallSocketConstraint") and candidate.Attachment0 and candidate.Attachment1 then
                        local a,b = candidate.Attachment0.Parent,candidate.Attachment1.Parent
                        if (a==p0 and b==p1) or (a==p1 and b==p0) then
                            if saved.socket then return nil, "rig" end
                            saved.socket, saved.socketEnabled = candidate, candidate.Enabled
                        end
                    end
                end
                table.insert(state.joints, saved)
            end
        end
    end
    -- Fail closed for custom/advanced rigs or incomplete character loading.
    if not rootJoint or #state.joints ~= 14 then return nil, "rig" end
    local function create(class, parent)
        local object = Instance.new(class)
        table.insert(state.created, object)
        object.Name = "BR_Ragdoll_" .. class
        object.Parent = parent
        return object
    end
    local ok, err = pcall(function()
        humanoid.RequiresNeck = false
        humanoid.AutoRotate = false
        humanoid.PlatformStand = true
        humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        humanoid.EvaluateStateMachine = false
        for _, saved in ipairs(state.joints) do
            local joint = saved.joint
            if saved.socket then
                saved.socket.Enabled = true
            else
                local a = create("Attachment", saved.p0)
                local b = create("Attachment", saved.p1)
                a.CFrame, b.CFrame = joint.C0, joint.C1
                local socket = create("BallSocketConstraint", saved.p0)
                socket.Attachment0, socket.Attachment1 = a, b
                socket.LimitsEnabled, socket.UpperAngle = true, JOINTS[joint.Name]
                socket.TwistLimitsEnabled, socket.TwistLowerAngle, socket.TwistUpperAngle = true, -30, 30
            end
            joint.Enabled = false
        end
        for _, saved in ipairs(state.parts) do
            saved.part.CollisionGroup = GROUP
            saved.part.CanCollide = saved.part ~= root
        end
        for _, assembly in ipairs(assemblies(state.parts)) do
            assert(assembly:CanSetNetworkOwnership(), "ownership unavailable")
            assembly:SetNetworkOwner(nil)
        end
    end)
    if not ok then
        Ragdoll.restore(state)
        warn("[BR P03] Ragdoll rollback:", err)
        return nil, "rig"
    end
    return state
end
return table.freeze(Ragdoll)
]====]},
    {parent = ss, class = "ModuleScript", name = "RegionService", source = [====[
-- Server-side progressive mounting of approved *visual-only* Studio templates.
-- Never load from a client asset ID or delete gameplay floors/anchors on unload.
local Players=game:GetService("Players")
local ServerStorage=game:GetService("ServerStorage")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local R=require(shared:WaitForChild("RegionConfig"))
local C=require(shared:WaitForChild("WorldConfig"))
local S={}
local allowed={Model=true,Folder=true,Part=true,WedgePart=true,CornerWedgePart=true,MeshPart=true,
    SurfaceAppearance=true,Texture=true,Decal=true,SpecialMesh=true,Attachment=true,PointLight=true,SpotLight=true,SurfaceLight=true}
local function validate(model,limit)
    if not model or not model:IsA("Model") or not model.Archivable or not R.finite(limit) or limit<1 or limit%1~=0 or limit>R.MAX_REGION_PARTS then return nil end
    local descendants=model:GetDescendants()
    if #descendants>R.MAX_DESCENDANTS then return nil end
    local count,lights=0,0
    for _,item in ipairs(descendants) do
        if not allowed[item.ClassName] or not item.Archivable then return nil end
        if item:IsA("BasePart") then
            local size=item.Size
            if not R.finite(size.X) or not R.finite(size.Y) or not R.finite(size.Z) or math.max(size.X,size.Y,size.Z)>256 then return nil end
            count+=1
        elseif item:IsA("Light") then lights+=1 end
    end
    if count<1 or count>limit or lights>R.MAX_LIGHTS then return nil end
    return count
end
function S.cloneVisual(model,limit)
    local count=validate(model,limit)
    if not count then return nil,"invalid_template" end
    local clone=model:Clone()
    if not clone or validate(clone,limit)~=count then if clone then clone:Destroy() end; return nil,"clone_failed" end
    local objects=clone:GetDescendants()
    table.insert(objects,clone)
    for _,item in ipairs(objects) do
        for _,tag in ipairs(CollectionService:GetTags(item)) do CollectionService:RemoveTag(item,tag) end
        for key in pairs(item:GetAttributes()) do item:SetAttribute(key,nil) end
        if item:IsA("BasePart") then
            item.Anchored=true; item.CanCollide=false; item.CanTouch=false; item.CanQuery=false; item.CastShadow=false
            item:SetAttribute("BR_Decoration",true)
            -- Silhouette stays visible in low quality; optional lights are the first reduction.
            item:SetAttribute("BR_GraphicDetail",false)
        elseif item:IsA("Model") then item.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
        elseif item:IsA("Light") then item.Name="BR_DetailLight"; item.Shadows=false; item.Range=math.min(item.Range,32); item.Brightness=math.min(item.Brightness,2) end
    end
    return clone,count
end
function S.start(world)
    local regions=R.regions(C)
    local templates=ServerStorage:FindFirstChild("BR_ArtTemplates")
    local mounted={}
    local entries={}
    local total=0
    local perRegion={}
    local seen={}
    for _,p in ipairs(R.PACKAGES) do
        assert(R.valid(p,regions) and not seen[p.id],"invalid ART manifest")
        seen[p.id]=true
        table.insert(entries,{spec=p,lastNear=0,failed=false})
    end
    local root=Instance.new("Folder"); root.Name="BR_RegionVisuals"; root.Parent=world
    root:SetAttribute("BR_ManifestVersion",R.VERSION)
    root:SetAttribute("BR_MountedParts",0)
    root:SetAttribute("BR_TargetMapSize",R.TARGET_HALF*2)
    if #entries==0 then return end
    local function distance(region)
        local nearest=math.huge
        for _,p in ipairs(Players:GetPlayers()) do
            local char=p.Character; local r=char and char:FindFirstChild("HumanoidRootPart")
            if r and r:IsA("BasePart") then nearest=math.min(nearest,R.distance(r.Position.X,r.Position.Z,region)) end
        end
        return nearest
    end
    local function mount(e)
        local p=e.spec
        local template=templates and templates:FindFirstChild(p.template)
        if not template then e.failed=true; warn("[BR] missing approved visual template",p.template); return end
        if total+p.maxParts>R.MAX_MOUNTED_PARTS or (perRegion[p.region] or 0)+p.maxParts>R.MAX_REGION_PARTS then return false end
        local clone,count=S.cloneVisual(template,p.maxParts)
        if not clone then e.failed=true; warn("[BR] visual rejected",p.id); return end
        local ok=pcall(function()
            clone.Name=p.id; clone:SetAttribute("BR_ArtID",p.id)
            clone:PivotTo(CFrame.new(p.x,p.y,p.z)*CFrame.Angles(0,math.rad(p.yaw),0))
            local region=regions[p.region]
            for _,part in ipairs(clone:GetDescendants()) do
                if part:IsA("BasePart") then
                    local pos=part.Position; local extent=part.Size.Magnitude/2
                    assert(R.finite(pos.X) and R.finite(pos.Y) and R.finite(pos.Z) and math.abs(pos.Y)+extent<=512,"visual Y bounds")
                    assert(math.abs(pos.X)+extent<=R.TARGET_HALF and math.abs(pos.Z)+extent<=R.TARGET_HALF,"visual world bounds")
                    assert(R.distance(pos.X,pos.Z,region)<=extent+8,"visual outside region")
                end
            end
            clone.Parent=root
        end)
        if not ok then clone:Destroy(); e.failed=true; return end
        mounted[e]={model=clone,count=count}; total+=count
        perRegion[p.region]=(perRegion[p.region] or 0)+count
        return true
    end
    task.spawn(function()
        while root.Parent and world.Parent do
            local now=os.clock()
            local distances={}
            for id,region in pairs(regions) do distances[id]=distance(region) end
            for _,e in ipairs(entries) do
                local d=distances[e.spec.region]
                if d<=R.UNLOAD_MARGIN then e.lastNear=now end
                local m=mounted[e]
                if m and R.shouldUnload(d,now-e.lastNear) then
                    m.model:Destroy(); total-=m.count; mounted[e]=nil
                    perRegion[e.spec.region]-=m.count
                end
            end
            for _,e in ipairs(entries) do
                if not mounted[e] and not e.failed and distances[e.spec.region]<=R.LOAD_MARGIN then
                    local ok,changed=pcall(mount,e)
                    if not ok then e.failed=true; warn("[BR] region mount failed",e.spec.id) end
                    if not ok or changed~=false then break end
                end
            end
            root:SetAttribute("BR_MountedParts",total)
            task.wait(1)
        end
        for _,m in pairs(mounted) do m.model:Destroy() end
    end)
end
return table.freeze(S)
]====]},
    {parent = ss, class = "ModuleScript", name = "SecurityRules", source = [====[
-- Conservative motion policy: horizontal only, latency allowance and no punitive bans.
local R={}
function R.finite(n) return type(n)=="number" and n==n and n>-math.huge and n<math.huge end
function R.motion(dx,dz,dt,walk,exempt)
    if not R.finite(dx) or not R.finite(dz) or not R.finite(dt) or not R.finite(walk) or dt<=0 then return false end
    if exempt or dt>1.5 then return true end
    local limit=math.clamp(walk,16,32)*dt+12
    return dx*dx+dz*dz<=limit*limit
end
-- Rolling travel credit prevents repeatedly exploiting the latency allowance.
function R.travel(dx,dz,dt,walk,credit)
    if not R.vector(dx,0,dz) or not R.finite(dt) or dt<=0 or not R.finite(walk) or not R.finite(credit) then return false,0 end
    if dt>1.5 then return true,12 end
    local available=math.min(24,math.max(0,credit)+math.clamp(walk,16,32)*dt)
    local distance=math.sqrt(dx*dx+dz*dz)
    return distance<=available,math.max(0,available-distance)
end
-- Fast upward displacement only; downward free fall is not cheating.
function R.vertical(dy,dt)
    if not R.finite(dy) or not R.finite(dt) or dt<=0 then return false end
    return dt>1.5 or dy<=75*dt+12
end
function R.distance(n,limit)
    return R.finite(n) and R.finite(limit) and n>=0 and n<=limit
end
function R.vector(x,y,z) return R.finite(x) and R.finite(y) and R.finite(z) end
return table.freeze(R)
]====]},
    {parent = ss, class = "ModuleScript", name = "StationAllocation", source = [====[
-- Deterministic per-server allocator; player instances are opaque keys.
local A={}
function A.new(limit)
    assert(type(limit)=="number" and limit>=1 and limit%1==0,"invalid capacity")
    local assigned,slots,pending={},{},{}
    local serial=0
    local api={}
    function api.claim(player)
        if assigned[player] then return assigned[player] end
        for i=1,limit do
            if not slots[i] then
                slots[i]=player; assigned[player]=i; pending[player]=nil
                return i
            end
        end
        if not pending[player] then serial=serial+1; pending[player]=serial end
        return nil
    end
    function api.release(player,valid)
        pending[player]=nil
        local slot=assigned[player]
        if not slot then return nil end
        assigned[player]=nil; slots[slot]=nil
        local nextPlayer,nextOrder=nil,math.huge
        for waiting,order in pairs(pending) do
            if not valid(waiting) then pending[waiting]=nil
            elseif order<nextOrder then nextPlayer,nextOrder=waiting,order end
        end
        return nextPlayer
    end
    return api
end
return table.freeze(A)
]====]},
    {parent = ss, class = "ModuleScript", name = "WorldBuilder", source = [====[
-- Server runtime adapter for the pure Sector Zero plan.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local PhysicsService=game:GetService("PhysicsService")
local Lighting=game:GetService("Lighting")
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("WorldConfig"))
local Kit=require(script.Parent:WaitForChild("ArchitectureKit"))
local Plan=require(script.Parent:WaitForChild("WorldPlan"))
local W={}
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local GUARD="BR_WalkBarrier"
local function color(key)
    local hex=assert(Kit.PALETTE[key],"unknown palette key")
    return Color3.fromRGB(tonumber(hex:sub(2,3),16),tonumber(hex:sub(4,5),16),tonumber(hex:sub(6,7),16))
end
local function rotation(rx,ry,rz)
    return CFrame.Angles(0,math.rad(ry),0)*CFrame.Angles(math.rad(rx),0,math.rad(rz))
end
local function createPart(parent,s,base,physical,detail)
    local p=Instance.new(s.shape=="Wedge" and "WedgePart" or "Part")
    p.Name=s.name or s.material
    p.Size=Vector3.new(s.sx,s.sy,s.sz)
    p.CFrame=base*CFrame.new(s.x,s.y,s.z)*rotation(s.rx,s.ry,s.rz)
    if p:IsA("Part") then
        if s.shape=="Ball" then p.Shape=Enum.PartType.Ball
        elseif s.shape=="Cylinder" then p.Shape=Enum.PartType.Cylinder end
    end
    p.Anchored=true
    p.Material=Enum.Material[s.material]
    p.Color=color(s.color)
    p.CanCollide=physical
    p.CanTouch=false
    p.CanQuery=physical
    p.CastShadow=false
    if s.kind=="guard" then p.CollisionGroup=GUARD end
    if s.material=="Glass" then p.Transparency=0.55 end
    p:SetAttribute("BR_Decoration",not physical)
    p:SetAttribute("BR_GraphicDetail",detail==true)
    p.Parent=parent
    return p
end
local function sign(part,label)
    for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
        local gui=Instance.new("SurfaceGui")
        gui.Face=face
        gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
        gui.CanvasSize=Vector2.new(600,300)
        gui.LightInfluence=0
        gui.Parent=part
        local t=Instance.new("TextLabel")
        t.Size=UDim2.fromScale(1,1)
        t.BackgroundColor3=color("Graphite")
        t.BackgroundTransparency=0.08
        t.TextColor3=color("Cyan")
        t.TextScaled=true
        t.TextWrapped=true
        t.Font=Enum.Font.GothamBold
        t.Text=label
        t.Parent=gui
    end
end
local function lighting(world)
    Lighting.Ambient=Color3.fromRGB(106,111,133)
    Lighting.OutdoorAmbient=Color3.fromRGB(128,124,150)
    Lighting.ClockTime=17
    Lighting.Brightness=2
    local atmosphere=Lighting:FindFirstChild("BR_SectorAtmosphere")
    if not atmosphere then atmosphere=Instance.new("Atmosphere"); atmosphere.Name="BR_SectorAtmosphere"; atmosphere.Parent=Lighting end
    if atmosphere:IsA("Atmosphere") then
        atmosphere.Color=Color3.fromRGB(185,165,219)
        atmosphere.Decay=Color3.fromRGB(95,75,140)
        atmosphere.Density=0.22
        atmosphere.Haze=1
        atmosphere.Glare=0
    end
    local function lamp(name,x,y,z,hue)
        local anchor=Instance.new("Part")
        anchor.Name=name
        anchor.Size=Vector3.new(0.2,0.2,0.2)
        anchor.Position=Vector3.new(x,y,z)
        anchor.Transparency=1; anchor.Anchored=true
        anchor.CanCollide=false; anchor.CanTouch=false; anchor.CanQuery=false; anchor.CastShadow=false
        anchor:SetAttribute("BR_Decoration",true)
        anchor.Parent=world
        local l=Instance.new("PointLight")
        l.Name="BR_DetailLight"; l.Color=color(hue); l.Range=26; l.Brightness=1.2
        l.Shadows=false; l.Enabled=true; l.Parent=anchor
    end
    lamp("CoreLamp",C.CORE.x,C.CORE.y+10,C.CORE.z,"Violet")
    lamp("SpawnLamp",C.SPAWN.x,C.ZONES.SPAWN.floor+10,C.SPAWN.z,"Cyan")
    lamp("TrainingLamp",C.ZONES.TRAIN.x,C.ZONES.TRAIN.floor+12,C.ZONES.TRAIN.z,"Cyan")
end
function W.build(world)
    assert(not world:FindFirstChild("SectorZero"),"Sector Zero already exists")
    if not PhysicsService:IsCollisionGroupRegistered(GUARD) then PhysicsService:RegisterCollisionGroup(GUARD) end
    for _,group in ipairs({"BR_Cubes","BR_Ragdoll","BR_Duel"}) do
        if PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:CollisionGroupSetCollidable(GUARD,group,false) end
    end
    local plan=Plan.build(C,Kit)
    local root=Instance.new("Folder")
    root.Name="SectorZero"
    local floors={}
    local ok,err=pcall(function()
        local structural=Instance.new("Model"); structural.Name="Structure"; structural.ModelStreamingMode=Enum.ModelStreamingMode.Persistent; structural.Parent=root
        local visual=Instance.new("Folder"); visual.Name="Visual"; visual.Parent=root
        for _,s in ipairs(plan.parts) do
            local physical=s.kind=="floor" or s.kind=="guard"
            local p=createPart(physical and structural or visual,s,CFrame.new(),physical,s.kind=="detail")
            for id,name in pairs(plan.floorNames) do if s.name==name then floors[id]=p end end
        end
        for i,m in ipairs(plan.models) do
            local model=Instance.new("Model")
            model.Name=m.id.."_"..i
            model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
            model:SetAttribute("BR_ArtID",m.id)
            local dims=Kit.DIMENSIONS[m.id]
            model:SetAttribute("BR_NominalSize",Vector3.new(dims[1],dims[2],dims[3]))
            model.Parent=visual
            local base=CFrame.new(m.x,m.y,m.z)*CFrame.Angles(0,math.rad(m.yaw),0)
            for _,s in ipairs(m.parts) do
                local p=createPart(model,s,base,false,s.detail)
                if m.label~="" then sign(p,m.label) end
            end
            model.WorldPivot=base
        end
        lighting(visual)
        local count=0
        for _,item in ipairs(root:GetDescendants()) do if item:IsA("BasePart") then count+=1 end end
        assert(count==plan.count+3,"world plan count mismatch")
        assert(count+C.GAMEPLAY_RESERVE<=C.STATIC_BUDGET,"static budget exceeded")
        root:SetAttribute("BR_StaticParts",count)
        root:SetAttribute("BR_StaticBudget",C.STATIC_BUDGET)
        root:SetAttribute("BR_GameplayReserve",C.GAMEPLAY_RESERVE)
        assert(floors.LAB and floors.SPAWN and floors.TRAIN,"missing gameplay floors")
    end)
    if not ok then root:Destroy(); error(err) end
    root.Parent=world
    -- The stock Baseplate would catch falls below the floating islands.
    local baseplate=workspace:FindFirstChild("Baseplate")
    if baseplate and baseplate:IsA("BasePart") then
        baseplate.CanCollide=false; baseplate.CanTouch=false; baseplate.CanQuery=false; baseplate.Transparency=1
    end
    local defaultSpawn=workspace:FindFirstChild("SpawnLocation")
    if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn.Enabled=false end
    return floors
end
-- Called after Ragdoll/Arena register their collision groups.
function W.finalizeCollisionGroups()
    for _,group in ipairs({"BR_Cubes","BR_Ragdoll","BR_Duel"}) do
        if PhysicsService:IsCollisionGroupRegistered(group) then PhysicsService:CollisionGroupSetCollidable(GUARD,group,false) end
    end
end
function W.startRecovery(spawn,blocked)
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<C.RECOVERY_INTERVAL then return end
        elapsed=0
        for _,player in ipairs(Players:GetPlayers()) do
            if not blocked(player) then
                local char=player.Character
                local hum=char and char:FindFirstChildOfClass("Humanoid")
                local root=char and char:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") and hum and hum.Health>0 and not root.Anchored then
                    local p=root.Position
                    if C.outsideWorld(p.X,p.Y,p.Z) then
                        local ok,err=pcall(function()
                            local h=hum.HipHeight+root.Size.Y/2+1
                            if not C.finite(h) then h=5 end
                            hum.Sit=false
                            char:PivotTo(CFrame.new(C.SPAWN.x,C.ZONES.SPAWN.floor+math.clamp(h,4,14),C.SPAWN.z))
                            Guard.rebase(player)
                            root.AssemblyLinearVelocity=Vector3.zero
                            root.AssemblyAngularVelocity=Vector3.zero
                            player.RespawnLocation=spawn
                            player:SetAttribute("BR_Status","Você retornou ao spawn com segurança.")
                        end)
                        if not ok then warn("[BR P06] Fall recovery:",err) end
                    end
                end
            end
        end
    end)
end
return table.freeze(W)
]====]},
    {parent = ss, class = "ModuleScript", name = "WorldPlan", source = [====[
-- Pure deterministic plan; no engine objects, randomness or network.
local P={}
function P.build(C,K)
    local plan={parts={},models={},floorNames={},count=0}
    local function solid(name,x,y,z,sx,sy,sz,material,color,kind,rx,ry,rz)
        table.insert(plan.parts,{name=name,x=x,y=y,z=z,sx=sx,sy=sy,sz=sz,material=material,color=color,
            kind=kind,rx=rx or 0,ry=ry or 0,rz=rz or 0})
        plan.count=plan.count+1
    end
    local function model(id,x,y,z,yaw,color,label)
        local parts=K.build(id,color)
        table.insert(plan.models,{id=id,x=x,y=y,z=z,yaw=yaw or 0,parts=parts,label=label or ""})
        plan.count=plan.count+#parts
    end
    local function platform(id)
        local z=C.ZONES[id]
        local name=id.."Floor"
        solid(name,z.x,z.floor-0.5,z.z,z.width,1,z.depth,"Concrete","Titanium","floor")
        plan.floorNames[id]=name
        solid(id.."Undercarriage",z.x,z.floor-4,z.z,z.width-6,6,z.depth-6,"Metal","Graphite","decor")
        solid(id.."FloatingBase",z.x,z.floor-10,z.z,z.width-18,6,z.depth-18,"Slate","Graphite","decor")
        for _,side in ipairs({-1,1}) do
            solid(id.."EdgeBand",z.x+side*(z.width/2-1),z.floor-2,z.z,1,0.3,z.depth-3,"Neon","Cyan","detail")
        end
    end
    local function guard(name,x,y,z,sx,sz)
        solid(name,x,y+1.5,z,sx,3,sz,"Metal","Titanium","guard")
    end
    -- Guard edges, with openings at the actual bridge endpoints.
    local function side(id,axis,edge,low,high,openLow,openHigh)
        local z=C.ZONES[id]
        local function segment(a,b)
            if b-a<=0.01 then return end
            if axis=="x" then guard(id.."Guard",edge,z.floor,(a+b)/2,0.65,b-a)
            else guard(id.."Guard",(a+b)/2,z.floor,edge,b-a,0.65) end
        end
        if openLow then segment(low,openLow); segment(openHigh,high) else segment(low,high) end
    end
    for _,id in ipairs({"LAB","SPAWN","TRAIN"}) do platform(id) end
    -- Derive perimeter coordinates from the shared technical zone dimensions.
    local function perimeter(id,west,east,south,north)
        local z=C.ZONES[id]
        local minX,maxX=z.x-z.width/2,z.x+z.width/2
        local minZ,maxZ=z.z-z.depth/2,z.z+z.depth/2
        local function edge(axis,fixed,lo,hi,opening)
            if opening then side(id,axis,fixed,lo,hi,opening.center-opening.half,opening.center+opening.half)
            else side(id,axis,fixed,lo,hi) end
        end
        edge("x",minX,minZ,maxZ,west)
        edge("x",maxX,minZ,maxZ,east)
        edge("z",minZ,minX,maxX,south)
        edge("z",maxZ,minX,maxX,north)
    end
    local south=C.BRIDGES.SOUTH
    local training=C.BRIDGES.TRAIN_ACCESS
    perimeter("LAB",{center=training.az,half=training.width/2+5},nil,{center=south.bx,half=south.width/2+1},nil)
    perimeter("SPAWN",nil,nil,nil,{center=south.ax,half=south.width/2+1})
    perimeter("TRAIN",nil,{center=training.bz,half=training.width/2+5},nil,nil)
    local atan2=math.atan2 or math.atan
    local function bridge(id)
        local b=C.BRIDGES[id]
        if not b.enabled then return end
        local dx,dy,dz=b.bx-b.ax,b.by-b.ay,b.bz-b.az
        local horizontal=math.sqrt(dx*dx+dz*dz)
        local length=math.sqrt(horizontal*horizontal+dy*dy)
        local slope=math.atan(dy/horizontal)
        local yaw=math.deg(atan2(dx,dz))
        local nx,ny,nz=-dx/horizontal*math.sin(slope),math.cos(slope),-dz/horizontal*math.sin(slope)
        local cx,cy,cz=(b.ax+b.bx)/2,(b.ay+b.by)/2,(b.az+b.bz)/2
        local pitch=-math.deg(slope)
        -- One continuous sloped collision surface; top face joins exact endpoints.
        solid(id.."Deck",cx-nx/2,cy-ny/2,cz-nz/2,b.width,1,length,"Metal","Titanium","floor",pitch,yaw)
        local rightX,rightZ=dz/horizontal,-dx/horizontal
        for _,s in ipairs({-1,1}) do
            local offset=s*(b.width/2-0.3)
            solid(id.."Guard",cx+rightX*offset+nx*1.5,cy+ny*1.5,cz+rightZ*offset+nz*1.5,
                0.6,3,length,"Metal","Titanium","guard",pitch,yaw)
            solid(id.."Guide",cx+rightX*(offset-s*0.4)+nx*0.04,cy+ny*0.04,cz+rightZ*(offset-s*0.4)+nz*0.04,
                0.18,0.05,length,"Neon","Cyan","decor",pitch,yaw)
        end
    end
    bridge("SOUTH"); bridge("TRAIN_ACCESS")
    -- Lab interior: retain central circulation and 8 outward-facing physics lanes.
    local lab=C.ZONES.LAB
    for _,x in ipairs({-40,40}) do
        for _,z in ipairs({-40,0,40}) do
            model("BR-ARC-005",lab.x+x,lab.floor,lab.z+z,0)
            solid("Tower",lab.x+x,lab.floor+24,lab.z+z,3,24,3,"Concrete","Titanium","decor")
        end
    end
    for _,x in ipairs({-24,-8,8,24}) do
        model("BR-ARC-003",lab.x+x,lab.floor,lab.z+lab.depth/2-1,0)
        if math.abs(x)>8 then model("BR-ARC-003",lab.x+x,lab.floor,lab.z-lab.depth/2+1,180) end
    end
    -- Open central canopy, ring at Y58 (no player-accessible mezzanine).
    for i=0,7 do
        local a=i*math.pi/4
        solid("CrownSegment",lab.x+32*math.cos(a),C.CROWN_Y,lab.z+32*math.sin(a),25,4,6,"Metal","Graphite","decor",0,90-math.deg(a))
        solid("CrownLight",lab.x+32*math.cos(a),C.CROWN_Y-2.1,lab.z+32*math.sin(a),24,0.2,2,"Neon","Violet","detail",0,90-math.deg(a))
    end
    model("BR-MCH-006",C.CORE.x,C.CORE.y,C.CORE.z,0)
    for _,placement in ipairs(C.ART) do model(placement.id,placement.x,placement.y,placement.z,placement.yaw) end
    for i=1,C.STATION_COUNT do
        local s=C.station(i)
        local color=s.direction==1 and "Cyan" or "Amber"
        solid("StationMark_"..i,s.x,lab.floor+0.035,s.z,6,0.06,6,"SmoothPlastic",color,"decor")
        solid("LaneLine_"..i,s.x-4,lab.floor+0.025,s.z+s.direction*17,0.15,0.04,30,"Neon",color,"decor")
        solid("LaneLine_"..i,s.x+4,lab.floor+0.025,s.z+s.direction*17,0.15,0.04,30,"Neon",color,"decor")
        -- Machine panels are behind the console, not on prompt or cube hitboxes.
        solid("StationNumber_"..i,s.x,lab.floor+0.03,s.consoleZ,4,0.04,3,"Metal","Graphite","detail")
    end
    local colors={"Green","Violet","Orange"}
    for i,x in ipairs(C.SOURCE_X) do
        model("BR-INT-006",x,lab.floor+5.6,C.SOURCE_Z,0,colors[i])
    end
    model("BR-ARC-013",lab.x,lab.floor+8,lab.z-lab.depth/2+6,0,nil,"SECTOR ZERO  /  LAB")
    model("BR-ARC-013",training.ax+3,lab.floor+3,training.az,90,nil,"TRAINING")
    model("BR-ARC-013",C.TERMINAL.x,lab.floor+4,C.TERMINAL.z+4,180,nil,"RESEARCH  /  TERMINAL")
    -- Spawn: arrival pad is the real SpawnLocation; this is its visual trim.
    local sp=C.ZONES.SPAWN
    model("BR-INT-001",C.SPAWN.x,sp.floor,C.SPAWN.z,0)
    model("BR-MCH-005",sp.x,sp.floor,south.az-4,0)
    model("BR-ARC-013",sp.x,sp.floor+8,south.az-3,0,nil,"SECTOR ZERO  /  LAB →")
    model("BR-ARC-013",C.GATE.x,sp.floor+3,C.GATE.z-6,180,nil,"PVP  /  OPTIONAL")
    for _,x in ipairs({-24,24}) do
        for _,z in ipairs({-18,18}) do model("BR-ARC-005",sp.x+x,sp.floor,sp.z+z,0) end
    end
    for _,z in ipairs({-14,14}) do
        model("BR-ARC-014",sp.x,sp.floor+0.015,sp.z+z,90)
    end
    -- Training gallery: visual prototypes outside pad trajectories/recovery.
    local tr=C.ZONES.TRAIN
    for _,x in ipairs({-40,40}) do
        for _,z in ipairs({-40,40}) do model("BR-ARC-005",tr.x+x,tr.floor,tr.z+z,0) end
    end
    model("BR-ARC-013",training.bx-3,tr.floor+3,training.bz,90,nil,"TRAINING  /  LAB")
    model("BR-ARC-013",tr.x,tr.floor+5,tr.z-tr.depth/2+6,0,nil,"IMPACTS  /  SAFE ENTRY")
    -- P07 finish: visual-only skirt, edge strips and sector markings; ArenaService
    -- owns the sole competitive floor. Nothing extends its walkable footprint.
    local a=C.ARENA
    local h=a.half
    solid("ArenaSkirt",a.x,a.floor-2.5,a.z,2*h-1,3,2*h-1,"Metal","Graphite","decor")
    solid("ArenaLowerCore",a.x,a.floor-6,a.z,2*h-9,4,2*h-9,"Metal","Titanium","decor")
    for _,side in ipairs({-1,1}) do
        local hue=side<0 and "Cyan" or "Amber"
        solid("ArenaEdge",a.x+side*(h-.35),a.floor+.025,a.z,.3,.04,2*h-.4,"Neon",hue,"decor")
        solid("ArenaEdge",a.x,a.floor+.025,a.z+side*(h-.35),2*h-.4,.04,.3,"Neon","Violet","decor")
        for _,z in ipairs({-h+2,h-2}) do
            solid("ArenaCornerMark",a.x+side*(h-2),a.floor+.035,a.z+z,3,.05,3,"SmoothPlastic",hue,"decor")
            solid("ArenaUnderLight",a.x+side*(h-2),a.floor-2,a.z+z,1,.25,1,"Neon","Violet","detail")
        end
        solid("ArenaLane",a.x+side*12,a.floor+.025,a.z,0.15,.04,2*h-5,"SmoothPlastic",hue,"decor")
    end
    -- Reserved zones are not walkable; only functional 40x40 arena is generated by ArenaService.
    assert(plan.count+C.GAMEPLAY_RESERVE<=C.STATIC_BUDGET,"Sector Zero exceeds static part budget")
    return plan
end
return table.freeze(P)
]====]},
    {parent = rs, class = "ModuleScript", name = "AudioPresentation", source = [====[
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
]====]},
    {parent = rs, class = "ModuleScript", name = "Combinations", source = [====[
-- P02: canonical, order-independent recipes; no mutable player state here.
local Properties = require(script.Parent:WaitForChild("Properties"))
local Combinations = {}
Combinations.MAX_PROPERTIES = 2

local function recipe(label, up, forward, gravityDuration, elastic, color)
    return table.freeze({
        label = label, up = up, forward = forward,
        gravityDuration = gravityDuration, elastic = elastic, color = color,
    })
end
local recipes = table.freeze({
    Elasticity = recipe(Properties.Elasticity.label, 60, 0, 0, true, Properties.Elasticity.color),
    Antigravity = recipe(Properties.Antigravity.label, 10, 0, Properties.Antigravity.duration, false, Properties.Antigravity.color),
    Propulsion = recipe(Properties.Propulsion.label, 12, Properties.Propulsion.speed, 0, false, Properties.Propulsion.color),
    ["Antigravity+Elasticity"] = recipe("Salto flutuante", 12, 0, 1.6, true, Color3.fromRGB(119, 145, 255)),
    ["Elasticity+Propulsion"] = recipe("Ricochete", 48, 32, 0, true, Color3.fromRGB(255, 112, 155)),
    ["Antigravity+Propulsion"] = recipe("Voo curto", 11, 18, 1.8, false, Color3.fromRGB(111, 222, 173)),
})
Combinations.recipes = recipes

function Combinations.key(ids)
    if type(ids) ~= "table" or #ids < 1 or #ids > Combinations.MAX_PROPERTIES then
        return nil
    end
    local first = ids[1]
    if type(first) ~= "string" or not Properties[first] then return nil end
    if #ids == 1 then return first end
    local second = ids[2]
    if type(second) ~= "string" or not Properties[second] or first == second then return nil end
    if first > second then first, second = second, first end
    return first .. "+" .. second
end

function Combinations.resolve(ids)
    local key = Combinations.key(ids)
    if not key then return nil end
    return recipes[key]
end

-- Returns a fresh list on success; original list never changes on failure.
function Combinations.add(ids, id)
    if type(ids) ~= "table" or type(id) ~= "string" or not Properties[id] then
        return nil, "invalid"
    end
    if #ids > 0 and not Combinations.resolve(ids) then return nil, "invalid" end
    if table.find(ids, id) then return nil, "duplicate" end
    if #ids >= Combinations.MAX_PROPERTIES then return nil, "full" end
    local nextIds = table.clone(ids)
    table.insert(nextIds, id)
    if not Combinations.resolve(nextIds) then return nil, "incompatible" end
    return nextIds
end

function Combinations.labels(ids)
    local labels = {}
    for _, id in ipairs(ids) do
        local def = Properties[id]
        if def then table.insert(labels, def.label) end
    end
    return table.concat(labels, " + ")
end

return table.freeze(Combinations)
]====]},
    {parent = rs, class = "ModuleScript", name = "ControlConfig", source = [====[
-- Project-only input policy; never override native I/O, movement or camera.
local C={}
C.KEYS=table.freeze({inventory="B",menu="M",quality="K",extract="E",apply="E",activate="F",reset="R"})
C.RANGE=table.freeze({source=7,station=7,terminal=9,impact=9,gate=10})
function C.visible(kind,owner,user,selected,count,blocked)
    if blocked or (owner~=0 and owner~=user) then return false end
    if kind=="apply" then return selected and count<2 end
    if kind=="activate" then return count>0 end
    return true
end
-- Tutorial only advances from confirmed server events. Reset/respawn do not grant progress.
function C.advance(step,event,count)
    if step==0 and event=="extract" then return 1 end
    if step==1 and event=="apply" and count==1 then return 2 end
    if step==2 and event=="activate" and count>0 then return count==2 and 5 or 3 end
    if step==3 and event=="apply" and count==2 then return 4 end
    if step==4 and event=="activate" and count==2 then return 5 end
    return step
end
-- Pick a distinct source deterministically, using canonical applied recipe key.
function C.goal(step,count,selected,applicable,applied)
    if step>=5 then return "done" end
    if step==0 then return "source","Elasticity" end
    if step==1 then
        if count>=1 then return "reset" end
        if selected=="" then return "source","Elasticity" end
        return "apply"
    end
    if step==2 and count>0 then return "activate" end
    if step>=3 and count==2 then return "activate" end
    if applicable then return "apply" end
    local other=applied=="Elasticity" and "Antigravity" or "Elasticity"
    return "source",other
end
return table.freeze(C)
]====]},
    {parent = rs, class = "ModuleScript", name = "InventoryPresentation", source = [====[
-- Presentation-only catalog. Empty asset slots are intentional: no external assets.
-- Stable IDs match the gameplay catalog; UI/visual adapters may consume this later.
local function item(label,description,glyph)
    return table.freeze({label=label,description=description,glyph=glyph,icon="",modelKey="",animation="",sound="",effectKey=""})
end
return table.freeze({
    properties=table.freeze({
        Elasticity=item("Elasticidade","Quiques controlados","E"),
        Antigravity=item("Antigravidade","Elevação e flutuação","A"),
        Propulsion=item("Propulsão","Impulso direcional","P"),
    }),
    recipes=table.freeze({
        ["Antigravity+Elasticity"]=item("Salto flutuante","Elasticidade + Antigravidade","SF"),
        ["Elasticity+Propulsion"]=item("Ricochete","Elasticidade + Propulsão","R"),
        ["Antigravity+Propulsion"]=item("Voo curto","Antigravidade + Propulsão","VC"),
    }),
    challenges=table.freeze({
        first_discovery=item("Primeira descoberta","Descubra uma propriedade • 20 XP / 5 créditos","1"),
        first_activation=item("Experimento inicial","Ative seu cubo • 40 XP / 10 créditos + Antigravidade","2"),
        explore_beacon=item("Explore o laboratório","Encontre o terminal verde • 35 XP / 10 créditos + Propulsão","3"),
        first_recipe=item("Alquimia","Aplique duas propriedades distintas • 50 XP / 15 créditos","4"),
        combined_activation=item("Quebre a realidade","Ative uma combinação • 60 XP / 20 créditos","5"),
    }),
})
]====]},
    {parent = rs, class = "ModuleScript", name = "PresentationRules", source = [====[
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
]====]},
    {parent = rs, class = "ModuleScript", name = "PresentationUI", source = [====[
-- Drop-in candidate for existing shared PresentationUI API. No new remote calls.
local TweenService=game:GetService('TweenService')
local P=require(script.Parent:WaitForChild('PresentationRules'))
local U={bg=Color3.fromRGB(16,33,61),panel=Color3.fromRGB(27,48,81),edge=Color3.fromRGB(70,115,158),text=Color3.fromRGB(245,248,255),muted=Color3.fromRGB(177,197,223),cyan=Color3.fromRGB(38,201,203),amber=Color3.fromRGB(255,170,41),green=Color3.fromRGB(49,219,134),violet=Color3.fromRGB(146,84,255)}
local function grad(o,a,b)
    local g=Instance.new('UIGradient');g.Color=ColorSequence.new(a,b);g.Rotation=90;g.Parent=o;return g
end
function U.corner(o)
    local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,12);c.Parent=o
end
local function outline(o,c)
    local s=Instance.new('UIStroke');s.Color=c;s.Thickness=1.5;s.Parent=o;return s
end
function U.panelFrame(parent,name)
    local f=Instance.new('Frame');f.Name=name;f.BackgroundColor3=U.bg;f.BorderSizePixel=0;f.Parent=parent
    U.corner(f);outline(f,U.edge);grad(f,Color3.fromRGB(255,255,255),Color3.fromRGB(155,184,216));return f
end
function U.label(parent,name,value,size)
    local l=Instance.new('TextLabel');l.Name=name;l.Text=value;l.TextSize=size;l.TextColor3=U.text;l.BackgroundTransparency=1;l.TextWrapped=true;l.Font=Enum.Font.GothamMedium;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
function U.button(parent,name,value,accent)
    local b=Instance.new('TextButton');b.Name=name;b.Text=value;b.TextSize=14;b.TextColor3=accent and U.bg or U.text;b.BackgroundColor3=accent and U.amber or U.edge;b.BorderSizePixel=0;b.TextWrapped=true;b.Font=Enum.Font.GothamBold;b.Selectable=true;b.Parent=parent;U.corner(b)
    outline(b,accent and Color3.fromRGB(255,218,136) or U.edge);grad(b,Color3.new(1,1,1),Color3.fromRGB(180,195,211));return b
end
function U.place(o,x,y,w,h) o.Position=UDim2.new(x,0,0,y);o.Size=UDim2.new(w,0,0,h) end
function U.color(key) local c=P.COLORS[key];return c and Color3.fromRGB(c[1],c[2],c[3]) or U.cyan end
-- R4: original illustrated PNGs take priority. Native fallback is 3D, not the final PNG artwork.
-- Authorized uploads use the existing ART008_R3_Images registry to preserve compatibility.
local function piece(wm,class,size,cf,color,material)
    local p=Instance.new(class);p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=wm;return p
end
local function triangle(wm,a,b,c,color)
    -- Split a triangle along the altitude to the longest edge; two thin wedge prisms.
    local ab,ac,bc=b-a,c-a,c-b
    if ab:Dot(ab)>ac:Dot(ac) and ab:Dot(ab)>bc:Dot(bc) then a,c=c,a
    elseif ac:Dot(ac)>bc:Dot(bc) then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    local n=ac:Cross(ab);if n.Magnitude<.001 or bc.Magnitude<.001 then return end
    local right=n.Unit;local back=bc.Unit;local up=bc:Cross(right).Unit
    local h=math.abs(ab:Dot(up));if h<.002 then return end
    local d1,d2=math.abs(ab:Dot(back)),math.abs(ac:Dot(back))
    if d1>.002 then piece(wm,'WedgePart',Vector3.new(.025,h,d1),CFrame.fromMatrix((a+b)/2,right,up,back),color,Enum.Material.SmoothPlastic) end
    if d2>.002 then piece(wm,'WedgePart',Vector3.new(.025,h,d2),CFrame.fromMatrix((a+c)/2,-right,up,-back),color,Enum.Material.SmoothPlastic) end
end
local function crystal(wm,cf,r,h,color,asym)
    local top=cf:PointToWorldSpace(Vector3.new(asym*r,h,0));local bottom=cf:PointToWorldSpace(Vector3.new(-asym*r,-h*.85,0))
    local belt={};for j=1,5 do local a=(j-1)*math.pi*2/5;belt[j]=cf:PointToWorldSpace(Vector3.new(math.cos(a)*r,0,math.sin(a)*r)) end
    local shades={.28,.05,.36,.12,.48}
    for j=1,5 do local k=j%5+1;local light=color:Lerp(Color3.new(1,1,1),shades[j]);local dark=color:Lerp(Color3.fromRGB(12,23,48),shades[k]);triangle(wm,top,belt[j],belt[k],light);triangle(wm,bottom,belt[k],belt[j],dark) end
    -- Thin highlights on two upper edges; do not simulate lighting inside the viewport.
    for j=1,2 do local b=belt[j];local v=b-top;piece(wm,'Part',Vector3.new(.025,.025,v.Magnitude),CFrame.lookAt((b+top)/2,b),color:Lerp(Color3.new(1,1,1),.65),Enum.Material.SmoothPlastic) end
end
local function orbit(wm,center,rx,rz,tilt,color)
    local cf=CFrame.new(center)*CFrame.Angles(tilt,0,.14)
    for j=0,11 do local a=j*math.pi/6;local b=(j+1)*math.pi/6
        local x=cf:PointToWorldSpace(Vector3.new(rx*math.cos(a),0,rz*math.sin(a)))
        local y=cf:PointToWorldSpace(Vector3.new(rx*math.cos(b),0,rz*math.sin(b)))
        piece(wm,'Part',Vector3.new(.075,.075,(x-y).Magnitude+.015),CFrame.lookAt((x+y)/2,y),color,Enum.Material.SmoothPlastic)
    end
end
local function gem(parent,key)
    local v=Instance.new('ViewportFrame');v.BackgroundTransparency=1;v.Size=UDim2.fromScale(1,1);v.LightColor=Color3.new(1,1,1);v.Ambient=Color3.fromRGB(140,150,190);v.LightDirection=Vector3.new(-1,-1,-1);v.Parent=parent
    local camera=Instance.new('Camera');camera.CFrame=CFrame.lookAt(Vector3.new(4,2,8),Vector3.zero);camera.FieldOfView=35;camera.Parent=v;v.CurrentCamera=camera
    local wm=Instance.new('WorldModel');wm.Parent=v
    local ids=P.components(key) or {};if #ids==0 then return end
    -- Optional artist-imported 3D assets: exact recipe key, normalized in Studio, no IDs invented here.
    local registry=script.Parent:FindFirstChild('ART008_R4_IconModels');local template=registry and registry:FindFirstChild(key)
    if template and template:IsA('Model') and template:FindFirstChildWhichIsA('BasePart',true) then
        local copy=template:Clone();if copy then
            for _,o in ipairs(copy:GetDescendants()) do
                if o:IsA('LuaSourceContainer') or o:IsA('Sound') or o:IsA('ProximityPrompt') then o:Destroy()
                elseif o:IsA('BasePart') then o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false end
            end
            copy.Parent=wm;local bounds,size=copy:GetBoundingBox();local span=math.max(size.X,size.Y,size.Z)
            if span>.001 then copy:PivotTo(CFrame.new(-bounds.Position)*copy:GetPivot());camera.CFrame=CFrame.lookAt(Vector3.new(.5,.25,1).Unit*span*2.15,Vector3.zero);return end
            copy:Destroy()
        end
    end
    local count=#ids
    for i,id in ipairs(ids) do
        local offset=(i-(count+1)/2)*1.45;local scale=count==1 and 1 or .66;local cf=CFrame.new(offset,0,0)*CFrame.Angles(.12,math.rad(25),id=='Elasticity' and -.36 or .12);local color=U.color(id)
        if id=='Elasticity' then crystal(wm,cf,.85*scale,1.13*scale,color,.32)
        elseif id=='Antigravity' then crystal(wm,cf,.71*scale,1.30*scale,color,0);orbit(wm,Vector3.new(offset,-.06,0),1.17*scale,.86*scale,.24,color:Lerp(Color3.new(1,1,1),.36))
        else crystal(wm,cf*CFrame.new(.24*scale,.48*scale,0),.52*scale,.66*scale,color,.28);crystal(wm,cf*CFrame.new(-.17*scale,-.50*scale,0),.57*scale,.72*scale,color,.28) end
    end
end
function U.icon(parent,key)
    local f=Instance.new('Frame');f.Name='PropertyIcon';f.BackgroundTransparency=1;f.Parent=parent
    local registry=script.Parent:FindFirstChild('ART008_R3_Images');local asset=registry and registry:FindFirstChild(key)
    if asset and asset:IsA('StringValue') and string.match(asset.Value,'^rbxassetid://%d+$') then
        local im=Instance.new('ImageLabel');im.BackgroundTransparency=1;im.Size=UDim2.fromScale(1,1);im.ScaleType=Enum.ScaleType.Fit;im.Image=asset.Value;im.Parent=f
    else gem(f,key) end
    return f
end
local transitions=setmetatable({},{__mode='k'})
function U.animate(object,reduced)
    local prev=transitions[object];if prev then prev:Cancel();transitions[object]=nil end
    if reduced then object.BackgroundTransparency=0;return end
    object.BackgroundTransparency=.25;local tween=TweenService:Create(object,TweenInfo.new(.16),{BackgroundTransparency=0});transitions[object]=tween;tween:Play()
end
return table.freeze(U)
]====]},
    {parent = rs, class = "ModuleScript", name = "Properties", source = [====[
-- Initial P01 values; tune only after Studio playtests.
return table.freeze({
    Elasticity = table.freeze({label = "Elasticidade", color = Color3.fromRGB(49, 219, 134), bounce = 0.95}),
    Antigravity = table.freeze({label = "Antigravidade", color = Color3.fromRGB(146, 84, 255), duration = 2.5}),
    Propulsion = table.freeze({label = "Propulsão", color = Color3.fromRGB(255, 139, 53), speed = 55}),
})
]====]},
    {parent = rs, class = "ModuleScript", name = "RegionConfig", source = [====[
-- ART008 integration envelope only. Active gameplay coordinates remain WorldConfig P09A.
local R={}
R.VERSION=1
R.TARGET_HALF=768
R.LOAD_MARGIN=160
R.UNLOAD_MARGIN=240
R.IDLE_SECONDS=30
R.MAX_REGION_PARTS=400
R.MAX_MOUNTED_PARTS=800
R.MAX_DESCENDANTS=1500
R.MAX_LIGHTS=16
R.EXTRA_REGIONS=table.freeze({})
-- No ART008 placements until the approved technical manifest arrives.
R.PACKAGES=table.freeze({})
function R.finite(n) return type(n)=="number" and n==n and n>-math.huge and n<math.huge end
function R.distance(x,z,region)
    if not R.finite(x) or not R.finite(z) then return math.huge end
    local dx=math.max(0,math.abs(x-region.x)-region.width/2)
    local dz=math.max(0,math.abs(z-region.z)-region.depth/2)
    return math.sqrt(dx*dx+dz*dz)
end
function R.regions(config)
    local out={}
    for id,z in pairs(config.ZONES) do
        out[id]={x=z.x,z=z.z,width=z.width,depth=z.depth,floor=z.floor}
    end
    for id,z in pairs(R.EXTRA_REGIONS) do
        assert(type(id)=="string" and not out[id] and R.finite(z.x) and R.finite(z.z) and R.finite(z.width) and R.finite(z.depth) and R.finite(z.floor),"invalid new region")
        assert(z.width>0 and z.depth>0 and math.abs(z.x)+z.width/2<=R.TARGET_HALF and math.abs(z.z)+z.depth/2<=R.TARGET_HALF,"region exceeds planned envelope")
        out[id]={x=z.x,z=z.z,width=z.width,depth=z.depth,floor=z.floor}
    end
    return out
end
function R.valid(p,regions)
    if type(p)~="table" or type(p.id)~="string" or not string.match(p.id,"^[%w_-]+$") or #p.id>64
        or type(p.template)~="string" or not string.match(p.template,"^[%w_-]+$") or #p.template>64
        or type(p.region)~="string" or not regions[p.region] then return false end
    if not R.finite(p.x) or not R.finite(p.y) or not R.finite(p.z) or not R.finite(p.yaw)
        or math.abs(p.x)>R.TARGET_HALF or math.abs(p.z)>R.TARGET_HALF or math.abs(p.y)>512 or math.abs(p.yaw)>360
        or not R.finite(p.maxParts) or p.maxParts%1~=0 or p.maxParts<1 or p.maxParts>R.MAX_REGION_PARTS then return false end
    return R.distance(p.x,p.z,regions[p.region])==0
end
function R.shouldUnload(distance,idle)
    return distance>R.UNLOAD_MARGIN and idle>=R.IDLE_SECONDS
end
return table.freeze(R)
]====]},
    {parent = rs, class = "ModuleScript", name = "WorldConfig", source = [====[
-- ART002 coordinates in studs. X east, Y up, Z north. Floor is top surface.
-- Engine-independent configuration, shared by server, UI and tests.
local C={}
C.MIN=-256
C.MAX=256
C.STATIC_BUDGET=800
C.GAMEPLAY_RESERVE=70
C.FALL_Y=-24
C.RECOVERY_INTERVAL=0.2
local function zone(x,z,width,depth,floor,phase)
    return table.freeze({x=x,z=z,width=width,depth=depth,floor=floor,phase=phase})
end
C.ZONES=table.freeze({
    LAB=zone(0,0,96,96,16,"P06"),
    SPAWN=zone(0,-176,64,48,12,"P06"),
    TRAIN=zone(-160,-112,96,96,16,"P06"),
    PVP=zone(-160,32,112,112,16,"P07"),
    ELASTIC=zone(160,-16,112,112,12,"P07"),
    GRAVITY=zone(160,160,112,112,16,"P07"),
    FRACTURE=zone(0,176,96,80,18,"future"),
    DEPOT=zone(-160,-208,64,64,12,"future"),
    HANGAR=zone(160,-208,64,64,12,"future"),
})
local function bridge(ax,ay,az,bx,by,bz,width,enabled)
    return table.freeze({ax=ax,ay=ay,az=az,bx=bx,by=by,bz=bz,width=width,enabled=enabled})
end
C.BRIDGES=table.freeze({
    SOUTH=bridge(0,12,-152,0,16,-48,16,true),
    WEST=bridge(-48,16,0,-104,16,0,14,false),
    EAST=bridge(48,16,0,104,12,0,14,false),
    NORTH=bridge(0,16,48,0,18,136,16,false),
    NE=bridge(160,12,40,160,16,104,12,false),
    TRAIN=bridge(-160,16,-64,-160,16,-24,12,false),
    -- P06 connection, because the original TRAIN bridge terminates in reserved PvP.
    TRAIN_ACCESS=bridge(-48,16,-32,-112,16,-112,12,true),
})
C.SPAWN=table.freeze({x=0,y=12.5,z=-176})
C.GATE=table.freeze({x=20,y=12.5,z=-184,returnY=12,returnZ=-168})
C.ARENA=table.freeze({x=-160,z=32,floor=16,half=20})
C.TERMINAL=table.freeze({x=0,y=18.5,z=40})
C.TARGET=table.freeze({x=0,y=29,z=28})
C.CORE=table.freeze({x=0,y=38,z=0})
C.CROWN_Y=58
-- Technical placements. Adjusted capsules and training display samples avoid gameplay lanes.
C.ART=table.freeze({
    {id="BR-MCH-001",x=-24,y=16,z=20,yaw=90},
    {id="BR-MCH-001",x=-24,y=16,z=-20,yaw=90},
    {id="BR-MCH-002",x=24,y=16,z=20,yaw=-90},
    {id="BR-MCH-002",x=24,y=16,z=-20,yaw=-90},
    {id="BR-MCH-003",x=0,y=16,z=28,yaw=0},
    {id="BR-MCH-004",x=-44,y=16,z=0,yaw=0},
    {id="BR-MCH-004",x=44,y=16,z=0,yaw=0},
    {id="BR-MCH-005",x=0,y=16,z=-44,yaw=0},
    {id="BR-INT-004",x=-16,y=12,z=-176,yaw=90},
    {id="BR-INT-004",x=16,y=12,z=-176,yaw=-90},
    {id="BR-INT-007",x=-200,y=16,z=-154,yaw=0},
    {id="BR-INT-008",x=-195,y=16,z=-154,yaw=0},
    {id="BR-INT-009",x=-190,y=16,z=-154,yaw=0},
})
C.SOURCE_X=table.freeze({-22,0,22})
C.SOURCE_Y=19
C.SOURCE_Z=0
C.STATION_COUNT=8
C.CUBE_LANE_X=9.5
-- Preserve the original 48-stud outbound budget, including flight beyond the edge.
C.CUBE_FORWARD=48
C.CUBE_BACK=5
C.CUBE_MIN_Y=8
C.CUBE_MAX_Y=81
function C.station(index)
    assert(index>=1 and index<=C.STATION_COUNT and index%1==0,"invalid station")
    local direction=index<=4 and 1 or -1
    local column=(index-1)%4
    return {x=(column-1.5)*22,y=C.ZONES.LAB.floor+3,z=direction*10,direction=direction,
        consoleZ=direction*4}
end
function C.finite(n)
    return type(n)=="number" and n==n and n>-math.huge and n<math.huge
end
function C.cubeInside(x,y,z,station)
    if not C.finite(x) or not C.finite(y) or not C.finite(z) then return false end
    local forward=(z-station.z)*station.direction
    return y>=C.CUBE_MIN_Y and y<=C.CUBE_MAX_Y and math.abs(x-station.x)<=C.CUBE_LANE_X
        and forward>=-C.CUBE_BACK and forward<=C.CUBE_FORWARD
end
-- P03 rules use a stable reference frame centered at (0,0,120).
-- Only this adapter maps reference coordinates to the technical training zone.
function C.impactWorld(x,y,z)
    local t=C.ZONES.TRAIN
    return x+t.x,y+t.floor,z+t.z-120
end
function C.impactLocal(x,y,z)
    local t=C.ZONES.TRAIN
    return x-t.x,y-t.floor,z-t.z+120
end
-- P04 numeric rules retain the original reference frame and all limits.
function C.arenaLocal(x,y,z,refX,refY,refZ)
    return x-C.ARENA.x+refX,y-C.ARENA.floor+refY,z-C.ARENA.z+refZ
end
function C.outsideWorld(x,y,z)
    return not C.finite(x) or not C.finite(y) or not C.finite(z)
        or y<C.FALL_Y or x<C.MIN or x>C.MAX or z<C.MIN or z>C.MAX
end
return table.freeze(C)
]====]},
}
local folders = {}
local ok, err = pcall(function()
    for _, parent in {rs, ss, sp} do
        local folder = Instance.new("Folder")
        folder.Name = "BreakReality"
        folders[parent] = folder
    end
    for _, spec in ipairs(specs) do
        local scriptObject = Instance.new(spec.class)
        scriptObject.Name = spec.name
        scriptObject.Parent = folders[spec.parent]
        scriptObject.Source = spec.source
    end
    for parent, folder in pairs(folders) do folder.Parent = parent end
end)
if not ok then
    for _, folder in pairs(folders) do folder:Destroy() end
    error(err)
end
local defaultSpawn = workspace:FindFirstChild("SpawnLocation")
if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then defaultSpawn.Enabled = false end
print("BREAK REALITY P10_ALPHA01 installed (43 scripts). Save locally, then Play with R15. No publication.")
