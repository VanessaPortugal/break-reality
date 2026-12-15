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
local studio=add(U.label(scroll,"Studio","PLAY VOLTAGE!   /   ALPHA 03",13),24); studio.TextColor3=U.cyan
local title=add(U.label(scroll,"Title","BREAK REALITY • logo R4 pendente",24),48); title.Font=Enum.Font.GothamBold
local logo=Instance.new("ImageLabel");logo.Name="ApprovedLogo";logo.BackgroundTransparency=1;logo.ScaleType=Enum.ScaleType.Fit;logo.Parent=scroll;add(logo,116)
local imageRegistry=shared:FindFirstChild("ART008_R3_Images")
local logoAsset=imageRegistry and imageRegistry:FindFirstChild("Logo")
local hasLogo=logoAsset and logoAsset:IsA("StringValue") and logoAsset.Value:match("^rbxassetid://%d+$")
logo.Visible=hasLogo~=nil and hasLogo~=false;title.Visible=not logo.Visible
if hasLogo then logo.Image=logoAsset.Value else warn("[BR ALPHA02 ART] Logo.png not registered; menu uses labeled text only.") end
local subtitle=add(U.label(scroll,"Subtitle","Preparando Alpha 02…",16),50)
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
local missions=U.button(nav,"Missions","Missões",false)
missions.Activated:Connect(function() player:SetAttribute("BR_LocalMissionToggle",not player:GetAttribute("BR_LocalMissionToggle")) end)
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
    local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
    if w<1 or h<1 then return end
    local touch=UserInputService.PreferredInput==Enum.PreferredInput.Touch
    local compact=touch or w<900 or h<530
    local narrow=w<450
    local size=compact and math.clamp(math.floor(w*.075),44,52) or 66
    local gap=compact and 7 or 10
    slots.Size=UDim2.fromOffset(size*3+gap*2,size+18)
    slots.Position=UDim2.new(.5,0,1,(touch and narrow) and -94 or -12)
    for i,id in ipairs(P.PROPERTIES) do
        local v=slotViews[id];v.f.Position=UDim2.fromOffset((i-1)*(size+gap),0);v.f.Size=UDim2.fromOffset(size,size)
        v.k.Visible=false;v.name.TextSize=compact and 9 or 11;v.state.TextSize=compact and 9 or 10
    end
    -- Profile stays in the upper safe inset, never above the native thumbstick.
    local pw=narrow and math.floor(w*.37) or (compact and 146 or 206)
    profile.AnchorPoint=Vector2.zero;profile.Position=UDim2.fromOffset(6,6);profile.Size=UDim2.fromOffset(pw,48)
    avatar.Size=UDim2.fromOffset(32,32);avatar.Position=UDim2.fromOffset(4,6)
    lv.Position=UDim2.fromOffset(40,3);lv.Size=UDim2.new(1,-44,0,16);lv.TextSize=compact and 11 or 13
    xpTrack.Position=UDim2.fromOffset(40,20);xpTrack.Size=UDim2.new(1,-45,0,5)
    xpLabel.Position=UDim2.fromOffset(40,27);xpLabel.Size=UDim2.new(1,-44,0,18);xpLabel.TextSize=narrow and 8 or 10
    nav.AnchorPoint=Vector2.new(1,0);nav.Position=UDim2.new(1,-6,0,6)
    local nw=math.max(1,math.min(compact and 258 or 330,w-pw-18))
    nav.Size=UDim2.fromOffset(nw,50);navCap.MaxSize=Vector2.new(340,52)
    for i,b in ipairs({menu,research,guide,missions}) do
        b.Position=UDim2.new((i-1)/4,2,0,3);b.Size=UDim2.new(1/4,-4,0,44);b.TextSize=narrow and 9 or 11
    end
    top.Position=UDim2.fromOffset(6,60);top.Size=UDim2.fromOffset(math.min(compact and 250 or 300,math.floor(w*.44)),compact and 72 or 88)
    limit.MaxSize=Vector2.new(320,100)
    zone.Size=UDim2.new(1,-12,0,18);zone.Position=UDim2.fromOffset(6,2);zone.TextSize=compact and 10 or 12
    selected.Position=UDim2.fromOffset(6,20);selected.Size=UDim2.new(1,-12,0,compact and 24 or 31);selected.TextSize=compact and 10 or 12
    feedback.Position=UDim2.fromOffset(6,compact and 45 or 53);feedback.Size=UDim2.new(1,-12,0,compact and 25 or 32);feedback.TextSize=compact and 10 or 12
    card.Size=UDim2.fromOffset(math.max(1,math.min(w-12,450)),math.max(1,math.min(h-12,hasLogo and 360 or 320)))
    cap.MaxSize=Vector2.new(450,420)
    logo.Size=UDim2.new(1,-6,0,math.clamp(math.floor(h*.28),64,116))
    studio.Size=UDim2.new(1,-6,0,18);subtitle.Size=UDim2.new(1,-6,0,36)
    research.Text=narrow and "Itens" or "Pesquisa (B)"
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
    if pos.X>300 and pos.Z>200 then return "APEX / DISTRITO" end
    return "VOLT CITY / TRÂNSITO"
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
    research.Text=player:GetAttribute("BR_LocalInventoryOpen")==true and "Fechar" or (gui.AbsoluteSize.X<450 and "Itens" or "Pesquisa (B)")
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
    profile.Visible=visible;credits.Visible=false
    local appliedKey=player:GetAttribute("BR_AppliedKey") or ""
    local applied=P.components(appliedKey) or {}
    local selectedKey=player:GetAttribute("BR_SelectedKey") or ""
    local core=workspace:FindFirstChild("BR_Prototype")
    local cube=core and core:FindFirstChild("Cube_"..player.UserId)
    local running=cube and cube:IsA("BasePart") and not cube.Anchored and cube:GetAttribute("BR_RecipeKey")==appliedKey
    lv.Text=inv and ("Nível "..tostring(inv.level)) or "Nível —"
    xpFill.Size=UDim2.fromScale(inv and math.clamp(P.progress(inv) or 0,0,1) or 0,1)
    xpLabel.Text=inv and (tostring(inv.xp).." XP · "..tostring(inv.credits).." cr") or ""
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
        if world and world:GetAttribute("BR_ArtReady")==true and world:FindFirstChild("SectorZero") and inv then loaded=true; break end
        task.wait(.2)
    until os.clock()>=deadline
    local ready=loaded
    if ready then show("home") else show("loading"); subtitle.Text="Importação incompleta ou perfil indisponível. Confira Output [BR ALPHA02]." end
end)
script.Destroying:Connect(function() navGui:Destroy(); gui:Destroy() end)
task.spawn(function() while gui.Parent do update(); task.wait(.2) end end)
