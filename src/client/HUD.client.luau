-- ART003 shell. Menu and loading are client presentation only; gameplay continues on server.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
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
overlay.BackgroundColor3=U.bg; overlay.BackgroundTransparency=.55; overlay.BorderSizePixel=0; overlay.Active=true; overlay.Parent=gui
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
local studio=add(U.label(scroll,"Studio","PLAY VOLTAGE!   /   SECTOR ZERO",13),24); studio.TextColor3=U.cyan
local title=add(U.label(scroll,"Title","BREAK\nREALITY",32),82); title.Font=Enum.Font.GothamBold
 title.RichText=true; title.Text='BREAK\n<font color="#00E5FF">REALITY</font>'
local subtitle=add(U.label(scroll,"Subtitle","Preparando Sector Zero…",16),50)
local enter=add(U.button(scroll,"Continue","Continuar",true),48)
local settings=add(U.button(scroll,"Settings","Configurações",false),48)
local help=add(U.button(scroll,"Help","Como jogar",false),48)
local quality=add(U.button(scroll,"Quality","Qualidade: baixa (K)",false),48)
local motion=add(U.button(scroll,"Motion","Movimento reduzido: desligado",false),48)
local helpText=add(U.label(scroll,"HelpText","Explore os núcleos coloridos. E: extrair/aplicar; F: ativar; R: reiniciar. B: inventário; M: menu; K: gráficos. I/O: câmera nativa. No toque, use os prompts e botões. Arena voluntária no spawn: Q/G/L ou botões para poder, impacto e saída.",14),150)
local back=add(U.button(scroll,"Back","Voltar",false),48)
local loaded=false; local page="loading"
local cameraState=nil
local function layoutMenu()
    local cam=workspace.CurrentCamera
    local wide=cam and cam.ViewportSize.X>=720 and cam.ViewportSize.X>cam.ViewportSize.Y
    if wide and page~="loading" then
        card.AnchorPoint=Vector2.new(0,.5); card.Position=UDim2.fromScale(.04,.5); card.Size=UDim2.new(.40,0,.92,0)
    else
        card.AnchorPoint=Vector2.new(.5,.5); card.Position=UDim2.fromScale(.5,.5); card.Size=UDim2.new(.94,0,.94,0)
    end
end
local function spawnRoot()
    local char=player.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then return nil end
    local z=C.ZONES.SPAWN; local p=root.Position
    if math.abs(p.X-z.x)<=z.width/2-3 and math.abs(p.Z-z.z)<=z.depth/2-3 and p.Y>=z.floor and p.Y<=z.floor+12 then return root end
    return nil
end
local function restoreCamera()
    if not cameraState then return end
    local old=cameraState; cameraState=nil
    local cam=old.camera
    if cam==workspace.CurrentCamera then
        local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then cam.CameraSubject=hum elseif old.subject and old.subject.Parent then cam.CameraSubject=old.subject end
        cam.CameraType=old.cameraType
    end
end
local function cinematic()
    if cameraState or player:GetAttribute("BR_LocalReducedMotion")==true then return end
    local root=spawnRoot(); local cam=workspace.CurrentCamera
    if not root or not cam or cam.CameraType==Enum.CameraType.Scriptable then return end
    cameraState={camera=cam,root=root,start=root.Position,cameraType=cam.CameraType,subject=cam.CameraSubject}
    cam.CameraType=Enum.CameraType.Scriptable
    cam.CFrame=CFrame.lookAt(Vector3.new(72,84,-112),Vector3.new(0,30,0))
    cam.Focus=CFrame.new(0,30,0)
end
local function reduced() return player:GetAttribute("BR_LocalReducedMotion")==true end
local function show(which)
    page=which
    layoutMenu()
    overlay.Visible=which~="closed"
    if which=="closed" then restoreCamera() elseif which~="loading" then cinematic() end
    player:SetAttribute("BR_LocalMenuOpen",overlay.Visible)
    subtitle.Text=which=="loading" and "Aguardando mundo e dados de pesquisa…" or (which=="settings" and "Preferências do perfil • sem impacto nas regras" or "Descubra. Extraia. Combine.")
    enter.Visible=which=="home"; settings.Visible=which=="home"; help.Visible=which=="home"
    quality.Visible=which=="settings"; motion.Visible=which=="settings"; helpText.Visible=which=="help"; back.Visible=which=="settings" or which=="help"
    if overlay.Visible then
        scroll.CanvasPosition=Vector2.zero; U.animate(card,reduced())
        if UserInputService.PreferredInput==Enum.PreferredInput.Gamepad and which~="loading" then
            GuiService.SelectedObject=which=="home" and enter or (which=="settings" and quality or back)
        end
    elseif GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(overlay) then GuiService.SelectedObject=nil end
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
guide.Activated:Connect(function() player:SetAttribute("BR_LocalGuideToggle",true) end)
local slots=U.panelFrame(gui,"Properties"); slots.AnchorPoint=Vector2.new(.5,1); slots.Position=UDim2.new(.5,0,1,-12); slots.Size=UDim2.fromOffset(216,56)
local slotViews={}
for i,id in ipairs(P.PROPERTIES) do
    local f=U.panelFrame(slots,id); f.Position=UDim2.fromOffset((i-1)*72+3,3); f.Size=UDim2.fromOffset(66,50)
    local icon=U.icon(f,id); icon.Position=UDim2.fromOffset(21,3); icon.Size=UDim2.fromOffset(24,24)
    local name=U.label(f,"Name",({ "ELAS","ANTI","PROP" })[i],10); name.TextXAlignment=Enum.TextXAlignment.Center; name.Position=UDim2.fromOffset(0,29); name.Size=UDim2.new(1,0,0,16)
    slotViews[id]=f
end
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
local inv=nil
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
    if overlay.Visible then layoutMenu() end
    if cameraState and (spawnRoot()~=cameraState.root or (cameraState.root.Position-cameraState.start).Magnitude>3 or workspace.CurrentCamera~=cameraState.camera) then show("closed") end
    if cameraState and reduced() then restoreCamera() end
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
    for id,f in pairs(slotViews) do
        f.BackgroundColor3=inv and inv.equipped==id and U.edge or U.bg
        f.PropertyIcon.Visible=inv~=nil and inv.discovered[id]==true
        local label=f:FindFirstChild("Name")
        if label and label:IsA("TextLabel") then label.TextColor3=inv and inv.discovered[id]==true and U.text or U.muted end
    end
    -- On narrow screens reserve 88 px for the menu so text never overlaps.
    top.Size=UDim2.new(1,-16,0,116)
end
top.Visible=false; nav.Visible=false; slots.Visible=false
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
player.CharacterRemoving:Connect(function() if page~="closed" and loaded then show("closed") else restoreCamera() end end)
script.Destroying:Connect(function() restoreCamera(); navGui:Destroy() end)
task.spawn(function() while gui.Parent do update(); task.wait(.2) end; restoreCamera() end)
