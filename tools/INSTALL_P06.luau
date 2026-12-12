-- P06 cumulative offline installer. Paste in Studio Command Bar, Edit mode.
-- Fresh local Baseplate only. No publishing, network, external assets or Rojo required.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing")
local rs = game:GetService("ReplicatedStorage")
local ss = game:GetService("ServerScriptService")
local sp = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
for _, parent in {rs, ss, sp} do
    assert(not parent:FindFirstChild("BreakReality"), "Existing BreakReality; use a fresh Baseplate")
end
assert(not ss:FindFirstChild("Prototype") and not sp:FindFirstChild("HUD"), "Existing prototype; use a fresh Baseplate")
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
local gui=Instance.new("ScreenGui")
gui.Name="BR_DuelHUD"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")

local panel=Instance.new("Frame")
panel.Name="Panel"
panel.AnchorPoint=Vector2.new(0.5,0)
panel.Position=UDim2.new(0.5,0,0,8)
panel.Size=UDim2.new(0.94,0,0.27,0)
panel.BackgroundColor3=Color3.fromRGB(18,27,43)
panel.BackgroundTransparency=0.1
panel.Parent=gui
local limit=Instance.new("UISizeConstraint")
limit.MaxSize=Vector2.new(680,148)
limit.Parent=panel
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,12)
corner.Parent=panel
local label=Instance.new("TextLabel")
label.BackgroundTransparency=1
label.Size=UDim2.new(1,-16,1,-12)
label.Position=UDim2.fromOffset(8,6)
label.TextColor3=Color3.fromRGB(235,245,255)
label.Font=Enum.Font.GothamMedium
label.TextScaled=true
label.TextWrapped=true
label.Parent=panel
local textLimit=Instance.new("UITextSizeConstraint")
textLimit.MinTextSize=10; textLimit.MaxTextSize=19
textLimit.Parent=label

local buttons=Instance.new("Frame")
buttons.AnchorPoint=Vector2.new(0.5,1)
buttons.Position=UDim2.new(0.5,0,1,-14)
buttons.Size=UDim2.new(0.60,0,0,50)
buttons.BackgroundTransparency=1
buttons.Parent=gui
local buttonLimit=Instance.new("UISizeConstraint")
buttonLimit.MinSize=Vector2.new(204,50)
buttonLimit.MaxSize=Vector2.new(510,50)
buttonLimit.Parent=buttons
local row=Instance.new("UIListLayout")
row.FillDirection=Enum.FillDirection.Horizontal
row.HorizontalAlignment=Enum.HorizontalAlignment.Center
row.VerticalAlignment=Enum.VerticalAlignment.Center
row.Padding=UDim.new(0,5)
row.Parent=buttons

local function send(action)
    local mode=player:GetAttribute("BR_DuelMode")
    if mode=="match" or (mode=="queue" and action=="leave") then remote:FireServer(action) end
end
local function button(text,action,color,order)
    local b=Instance.new("TextButton")
    b.Name=action
    b.Text=text; b.TextColor3=Color3.fromRGB(255,255,255)
    b.Font=Enum.Font.GothamBold
    b.TextScaled=true; b.TextWrapped=true
    b.Size=UDim2.new(1/3,-4,1,0)
    b.BackgroundColor3=color
    b.LayoutOrder=order
    b.Parent=buttons
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,10); c.Parent=b
    local l=Instance.new("UITextSizeConstraint"); l.MinTextSize=10; l.MaxTextSize=16; l.Parent=b
    b.Activated:Connect(function() send(action) end)
    return b
end
local cycle=button("Poder (Q)","cycle",Color3.fromRGB(75,100,175),1)
local hit=button("Impacto (G)","attack",Color3.fromRGB(194,92,45),2)
local leave=button("Sair (L)","leave",Color3.fromRGB(65,76,88),3)
local function timeLeft(name)
    return math.max(0,(player:GetAttribute(name) or 0)-workspace:GetServerTimeNow())
end
local function refresh()
    local mode=player:GetAttribute("BR_DuelMode")
    local inMatch=mode=="match"
    local queued=mode=="queue"
    local result=mode=="result" and timeLeft("BR_DuelResultUntil")>0
    gui.Enabled=inMatch or queued or result
    if not gui.Enabled then return end
    -- Keep queue/result panel below the laboratory HUD; match uses the top.
    panel.Position=inMatch and UDim2.new(0.5,0,0,8) or UDim2.new(0.5,0,0.46,0)
    panel.Size=inMatch and UDim2.new(0.94,0,0.27,0) or UDim2.new(0.88,0,0,72)
    buttons.Visible=inMatch or queued
    cycle.Visible=inMatch; hit.Visible=inMatch; leave.Visible=inMatch or queued
    local status=tostring(player:GetAttribute("BR_DuelStatus") or "")
    local text
    if inMatch then
        local phase=player:GetAttribute("BR_DuelPhase")
        local ready=phase=="round" and not player:GetAttribute("BR_DuelDown") and timeLeft("BR_DuelAttackAt")<=0
        hit.AutoButtonColor=ready
        hit.Text=ready and "Impacto (G)" or "Aguarde"
        text=string.format("ARENA 1x1 • Round %d/3 | %s\nVocê %d x %d %s\n%s | Proteção %.1fs | Recarga %.1fs\n%s",
            player:GetAttribute("BR_DuelRound") or 0, tostring(math.ceil(timeLeft("BR_DuelEndsAt"))).."s",
            player:GetAttribute("BR_DuelScore") or 0, player:GetAttribute("BR_DuelOtherScore") or 0,
            tostring(player:GetAttribute("BR_DuelOther") or "Adversário"),
            tostring(player:GetAttribute("BR_DuelRecipe") or "—"), timeLeft("BR_DuelProtectedAt"),timeLeft("BR_DuelAttackAt"),status)
    else
        text="ARENA 1x1\n"..status
    end
    if label.Text~=text then label.Text=text end
end
UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end
    local key=input.KeyCode
    if key==Enum.KeyCode.Q or key==Enum.KeyCode.ButtonY then send("cycle")
    elseif key==Enum.KeyCode.G or key==Enum.KeyCode.ButtonR2 then send("attack")
    elseif key==Enum.KeyCode.L or key==Enum.KeyCode.ButtonB then send("leave") end
end)
for _,n in ipairs({"Mode","Phase","Round","Score","OtherScore","Other","Recipe","EndsAt","AttackAt","ProtectedAt","Down","Status","ResultUntil"}) do
    player:GetAttributeChangedSignal("BR_Duel"..n):Connect(refresh)
end
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt
    if elapsed>=0.1 then elapsed=0; refresh() end
end)
refresh()
]====]},
    {parent = sp, class = "LocalScript", name = "Graphics", source = [====[
-- Local presentation only. No remote, gameplay collider changes or per-frame loops.
local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local root=workspace:WaitForChild("BR_Prototype",30)
local sector=root and root:WaitForChild("SectorZero",30)
if not sector then return end
local low=true
local function apply(item)
    if item:IsA("BasePart") and item:GetAttribute("BR_GraphicDetail")==true
        and item:GetAttribute("BR_Decoration")==true and not item.CanCollide then
        item.LocalTransparencyModifier=low and 1 or 0
    elseif item:IsA("PointLight") and item.Name=="BR_DetailLight" then
        item.Enabled=not low
    end
end
local function applyAll()
    for _,item in ipairs(sector:GetDescendants()) do apply(item) end
end
sector.DescendantAdded:Connect(apply)
applyAll()
local gui=Instance.new("ScreenGui")
gui.Name="BR_Graphics"
gui.ResetOnSpawn=false
gui.DisplayOrder=2
gui.Parent=player:WaitForChild("PlayerGui")
local button=Instance.new("TextButton")
button.Name="Quality"
button.AnchorPoint=Vector2.new(1,0)
button.Position=UDim2.new(1,-8,0.39,0)
button.Size=UDim2.fromOffset(116,44)
button.BackgroundColor3=Color3.fromRGB(52,61,73)
button.TextColor3=Color3.fromRGB(235,242,255)
button.TextSize=14
button.Font=Enum.Font.GothamBold
button.TextWrapped=true
button.Text="Gráficos: baixo (K)"
button.Parent=gui
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,8)
corner.Parent=button
local function visible()
    gui.Enabled=player:GetAttribute("BR_DuelMode")~="match" and player:GetAttribute("BR_Ragdoll")~=true
end
local function toggle()
    if not gui.Enabled then return end
    low=not low
    button.Text=low and "Gráficos: baixo (K)" or "Gráficos: normal (K)"
    applyAll()
end
button.Activated:Connect(toggle)
UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.K then toggle() end
end)
player:GetAttributeChangedSignal("BR_DuelMode"):Connect(visible)
player:GetAttributeChangedSignal("BR_Ragdoll"):Connect(visible)
visible()
]====]},
    {parent = sp, class = "LocalScript", name = "HUD", source = [====[
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BR_HUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0.94, 0, 0.36, 0)
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(760, 184)
sizeLimit.Parent = label
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 8)
label.BackgroundColor3 = Color3.fromRGB(18, 27, 43)
label.BackgroundTransparency = 0.13
label.TextColor3 = Color3.fromRGB(235, 245, 255)
label.TextWrapped = true
label.TextScaled = true
local constraint = Instance.new("UITextSizeConstraint")
constraint.MinTextSize, constraint.MaxTextSize = 10, 18
constraint.Parent = label
label.Font = Enum.Font.GothamMedium
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = label
local function refresh()
    gui.Enabled = player:GetAttribute("BR_DuelMode") ~= "match"
    local remaining = math.max(0, (player:GetAttribute("BR_ReadyAt") or 0) - workspace:GetServerTimeNow())
    local text = string.format("SECTOR ZERO | P06 • Bancada %s\nExtraído: %s | Aplicado (%d/2): %s\nCombinação: %s | Recarga: %.1fs\n%s",
        tostring(player:GetAttribute("BR_Station") or "—"),
        tostring(player:GetAttribute("BR_Selected") or "—"),
        player:GetAttribute("BR_AppliedCount") or 0,
        tostring(player:GetAttribute("BR_Applied") or "—"),
        tostring(player:GetAttribute("BR_Combo") or "—"),
        remaining,
        tostring(player:GetAttribute("BR_Status") or "Carregando…"))
    local protected = math.max(0, (player:GetAttribute("BR_ImpactReadyAt") or 0) - workspace:GetServerTimeNow())
    local impactStatus = tostring(player:GetAttribute("BR_ImpactStatus") or "—")
    text ..= string.format("\n%s | Proteção: %.1fs\n%s", player:GetAttribute("BR_Ragdoll") and "Ragdoll" or "Impactos", protected, impactStatus)
    if label.Text ~= text then label.Text = text end
end
for _, name in {"BR_Station", "BR_Selected", "BR_Applied", "BR_AppliedCount", "BR_Combo", "BR_Status", "BR_ReadyAt", "BR_Ragdoll", "BR_ImpactReadyAt", "BR_ImpactStatus", "BR_DuelMode"} do
    player:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed >= 0.1 then elapsed = 0; refresh() end
end)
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
local remote=shared:WaitForChild("BR_InventoryAction")
local gui=Instance.new("ScreenGui")
gui.Name="BR_InventoryHUD"
gui.ResetOnSpawn=false
gui.DisplayOrder=5
gui.Parent=player:WaitForChild("PlayerGui")
local function rounded(object,radius)
    local c=Instance.new("UICorner")
    c.CornerRadius=UDim.new(0,radius)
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
    b.Parent=parent; rounded(b,8)
    return b
end
local white=Color3.fromRGB(235,242,255)
local muted=Color3.fromRGB(170,185,205)
local blue=Color3.fromRGB(65,104,174)
local toggle=button(gui,"Toggle","Inventário (I)",blue)
toggle.Position=UDim2.new(0,8,0.43,0); toggle.Size=UDim2.fromOffset(112,44)
local panel=Instance.new("Frame")
panel.Name="InventoryPanel"
panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.Position=UDim2.fromScale(0.5,0.52)
panel.Size=UDim2.fromScale(0.94,0.84)
panel.BackgroundColor3=Color3.fromRGB(18,27,43)
panel.Visible=false
panel.Parent=gui; rounded(panel,12)
local limit=Instance.new("UISizeConstraint")
limit.MaxSize=Vector2.new(620,640); limit.Parent=panel
local header=text(panel,"Header","INVENTÁRIO",19,white)
header.Position=UDim2.fromOffset(12,6); header.Size=UDim2.new(1,-70,0,34)
local close=button(panel,"Close","X",Color3.fromRGB(80,90,110))
close.Position=UDim2.new(1,-49,0,6); close.Size=UDim2.fromOffset(41,38)
local summary=text(panel,"Progress","Carregando…",15,white)
summary.Position=UDim2.fromOffset(12,46); summary.Size=UDim2.new(1,-24,0,44)
local track=Instance.new("Frame")
track.Position=UDim2.fromOffset(12,94); track.Size=UDim2.new(1,-24,0,8)
track.BackgroundColor3=Color3.fromRGB(45,58,80); track.Parent=panel; rounded(track,4)
local fill=Instance.new("Frame")
fill.Size=UDim2.fromScale(0,1); fill.BackgroundColor3=Color3.fromRGB(82,205,157)
fill.Parent=track; rounded(fill,4)
local status=text(panel,"Status","",13,muted)
status.Position=UDim2.fromOffset(12,105); status.Size=UDim2.new(1,-24,0,38)
local scroll=Instance.new("ScrollingFrame")
scroll.Name="Items"; scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0
scroll.Position=UDim2.fromOffset(10,148); scroll.Size=UDim2.new(1,-20,1,-158)
scroll.CanvasSize=UDim2.new(); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
scroll.ScrollBarThickness=6; scroll.Parent=panel
local list=Instance.new("UIListLayout")
list.Padding=UDim.new(0,5); list.SortOrder=Enum.SortOrder.LayoutOrder; list.Parent=scroll
local rows={}
local order=0
local function heading(label)
    order+=1
    local t=text(scroll,"Heading",label,16,white)
    t.LayoutOrder=order; t.Size=UDim2.new(1,-8,0,28)
end
local function addRow(category,id,def)
    order+=1
    local row=Instance.new("Frame")
    row.Name=id; row.LayoutOrder=order; row.Size=UDim2.new(1,-8,0,68)
    row.BackgroundColor3=Color3.fromRGB(32,44,64); row.Parent=scroll; rounded(row,8)
    local image=Instance.new("ImageLabel")
    image.BackgroundTransparency=1; image.Size=UDim2.fromOffset(36,36); image.Position=UDim2.fromOffset(8,15)
    image.Image=def.icon; image.Visible=def.icon~=""; image.Parent=row
    local glyph=text(row,"Glyph",def.glyph,17,white)
    glyph.Position=UDim2.fromOffset(8,13); glyph.Size=UDim2.fromOffset(36,42)
    glyph.TextXAlignment=Enum.TextXAlignment.Center; glyph.Visible=not image.Visible
    local details=text(row,"Details",def.label,14,white)
    details.Position=UDim2.fromOffset(50,4)
    details.Size=UDim2.new(1,category=="properties" and -157 or -58,1,-8)
    local b=nil
    if category=="properties" then
        b=button(row,"Equip","Bloqueado",blue)
        b.Position=UDim2.new(1,-102,0.5,-21); b.Size=UDim2.fromOffset(94,42)
        b.Activated:Connect(function()
            if b.Active and panel.Visible then remote:FireServer("equip",id) end
        end)
    end
    rows[id]={category=category,details=details,button=b,def=def}
end
heading("PROPRIEDADES")
for _,id in ipairs({"Elasticity","Antigravity","Propulsion"}) do addRow("properties",id,Presentation.properties[id]) end
heading("RECEITAS DESCOBERTAS")
for _,id in ipairs({"Antigravity+Elasticity","Elasticity+Propulsion","Antigravity+Propulsion"}) do addRow("recipes",id,Presentation.recipes[id]) end
heading("DESAFIOS INTRODUTÓRIOS")
for _,id in ipairs({"first_discovery","first_activation","explore_beacon","first_recipe","combined_activation"}) do addRow("challenges",id,Presentation.challenges[id]) end

local function refresh()
    local blocked=player:GetAttribute("BR_DuelMode")=="match" or player:GetAttribute("BR_Ragdoll")==true
    gui.Enabled=not blocked
    if blocked then panel.Visible=false end
    local encoded=player:GetAttribute("BR_Inventory")
    if type(encoded)~="string" then return end
    local ok,s=pcall(function() return HttpService:JSONDecode(encoded) end)
    if not ok or type(s)~="table" then return end
    summary.Text=string.format("Nível %d • %d XP / %d XP\nCréditos de pesquisa: %d (sem loja)",s.level,s.xp,s.nextLevelXP,s.credits)
    fill.Size=UDim2.fromScale(math.clamp((s.xp%100)/100,0,1),1)
    status.Text=tostring(player:GetAttribute("BR_InventoryStatus") or "")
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
        row.details.Text=row.def.label.." • "..stateText.."\n"..row.def.description
    end
end
local function changeVisibility()
    if gui.Enabled then panel.Visible=not panel.Visible end
end
toggle.Activated:Connect(changeVisibility)
close.Activated:Connect(function() panel.Visible=false end)
UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.I then changeVisibility() end
end)
for _,name in ipairs({"BR_Inventory","BR_InventoryStatus","BR_DuelMode","BR_Ragdoll"}) do
    player:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()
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
local Arena = {}
local match, waiting, gate, ring
local requests = {}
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
local function snapshot(e, m)
    local p=e.player
    attr(p,"Mode","match")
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
end
local function refresh(m)
    snapshot(m.a,m); snapshot(m.b,m)
end
local function clearView(p, mode, message)
    attr(p,"Mode",mode); attr(p,"Phase","idle"); attr(p,"Down",false)
    attr(p,"Round",0); attr(p,"Score",0); attr(p,"OtherScore",0)
    attr(p,"Other",""); attr(p,"Recipe",""); attr(p,"EndsAt",0)
    attr(p,"AttackAt",0); attr(p,"ProtectedAt",0)
    tell(p,message)
    if mode=="result" then attr(p,"ResultUntil",workspace:GetServerTimeNow()+7) end
end
local function eligible(p, blocked)
    local char, hum, root=live(p)
    if not char or hum.RigType~=Enum.HumanoidRigType.R15 or hum.Sit or hum.PlatformStand
        or not hum.EvaluateStateMachine or blocked(p) then return false end
    local dist=(root.Position-gate.Position).Magnitude
    return Rules.finite(dist) and dist<=Rules.QUEUE_RANGE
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
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    return true
end
local function restoreDown(e, cf)
    local state=e.down
    if not state then return true end
    e.down=nil
    local ok, err=pcall(Ragdoll.restore,state,cf)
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
        if moveBack and char==e.char then
            move(e,upright(root,hum,C.GATE.x+(e.side*4),C.GATE.returnZ,C.GATE.returnY,1))
        end
    end)
    if not ok then warn("[BR P04] Exit cleanup:",err) end
    clearView(e.player,"result",message)
end
local function endMatch(m, winner, reason)
    if match~=m then return end
    match=nil -- invalidate requests before cleanup
    local score=tostring(m.sa).." x "..tostring(m.sb)
    local aText=winner=="a" and "Vitória!" or (winner=="b" and "Derrota." or "Empate.")
    local bText=winner=="b" and "Vitória!" or (winner=="a" and "Derrota." or "Empate.")
    exit(m.a,aText.." Placar "..score.." (A x B). "..reason,true)
    exit(m.b,bText.." Placar "..score.." (A x B). "..reason,true)
end
local function valid(e)
    local char,hum,root=live(e.player)
    return char==e.char and hum~=nil and root~=nil
end
local function positionRound(e)
    local char,hum,root=live(e.player)
    if char~=e.char then return false end
    local target=upright(root,hum,location.x+e.side*9,location.z,location.floor,-e.side)
    if not restoreDown(e,target) then return false end
    classify(e)
    return move(e,target)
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
    local m={a=newEntry(a,-1),b=newEntry(b,1),sa=0,sb=0,round=1,phase="starting",deadline=os.clock()}
    match=m; waiting=nil
    local ok,err=pcall(startRound,m)
    if not ok then warn("[BR P04] Start failed:",err); endMatch(m,"draw","Falha na preparação.") end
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
    if not ar or not br or not ah or not bh or not valid(a) or not valid(b) then return end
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
function Arena.start(world, blocked)
    assert(not started,"Arena already started")
    started=true
    if not PhysicsService:IsCollisionGroupRegistered(GROUP) then PhysicsService:RegisterCollisionGroup(GROUP) end
    for _,other in ipairs({GROUP,"BR_Avatars","BR_Ragdoll","BR_Cubes"}) do
        if PhysicsService:IsCollisionGroupRegistered(other) then PhysicsService:CollisionGroupSetCollidable(GROUP,other,false) end
    end
    local folder=Instance.new("Folder")
    folder.Name="P04_Arena"; folder.Parent=world
    gate=makePart(folder,"DuelGate",Vector3.new(8,1,8),Vector3.new(C.GATE.x,C.GATE.y,C.GATE.z),Color3.fromRGB(255,145,66))
    assert(location.half==Rules.HALF,"arena competitive dimensions changed")
    ring=makePart(folder,"DuelRing",Vector3.new(Rules.HALF*2,1,Rules.HALF*2),Vector3.new(location.x,location.floor-0.5,location.z),Color3.fromRGB(45,54,72))
    local line=makePart(folder,"CenterLine",Vector3.new(0.2,0.05,Rules.HALF*2),Vector3.new(location.x,location.floor+0.03,location.z),Color3.fromRGB(230,230,235))
    line.CanCollide=false; line.CanTouch=false; line.CanQuery=false
    for _,side in ipairs({-1,1}) do
        local marker=makePart(folder,"SpawnMark",Vector3.new(5,0.05,5),Vector3.new(location.x+side*9,location.floor+0.04,location.z),side<0 and Color3.fromRGB(80,160,255) or Color3.fromRGB(255,120,80))
        marker.CanCollide=false; marker.CanTouch=false; marker.CanQuery=false
    end
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText="Entrar na fila"; prompt.ObjectText="Arena PvP opcional 1x1"
    prompt.MaxActivationDistance=Rules.QUEUE_RANGE
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.RequiresLineOfSight=false
    prompt.Parent=gate
    local remote=Instance.new("RemoteEvent")
    remote.Name="BR_DuelAction"
    remote.Parent=shared
    local function request(p)
        local now=os.clock()
        if now-(requests[p] or -math.huge)<Rules.REQUEST_INTERVAL then return false end
        requests[p]=now; return true
    end
    prompt.Triggered:Connect(function(p)
        if not request(p) or Arena.isActive(p) or not eligible(p,blocked) then return end
        if match then clearView(p,"result","Arena ocupada. Tente depois."); return end
        if waiting==p then clearView(p,"queue","Aguardando adversário."); return end
        if waiting and not eligible(waiting,blocked) then clearView(waiting,"idle","Fila cancelada."); waiting=nil end
        if waiting then beginMatch(waiting,p)
        else waiting=p; clearView(p,"queue","Aguardando adversário. Permaneça no portal.") end
    end)
    remote.OnServerEvent:Connect(function(p,action,...)
        if not request(p) or select("#",...)~=0 or not Rules.action(action) then return end
        local a,b=entry(p)
        if action=="leave" then
            if waiting==p then waiting=nil; clearView(p,"idle","Fila cancelada.") end
            if a then endMatch(match,a==match.a and "b" or "a","Desistência.") end
            return
        end
        if not a or not match or match.phase~="round" or not valid(a) or a.down then return end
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
                if not Arena.isActive(p) and not blocked(p) then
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
    if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then return end
    local allowed, reason = Rules.canImpact(now, rec.nextHit, active[player] ~= nil, activeCount, not inZone(root))
    if not allowed then
        if reason == "safe" then tell(player, "Área protegida.")
        elseif reason == "immune" then tell(player, "Proteção de impacto ativa.")
        elseif reason == "capacity" then tell(player, "Área ocupada. Tente novamente.") end
        return
    end
    local distance = (root.Position - pad.Position).Magnitude
    if not Rules.finite(distance) or distance > Rules.RANGE then return end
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
        prompt.MaxActivationDistance = Rules.RANGE
        prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
        prompt.RequiresLineOfSight = false
        prompt.Parent = pad
        prompt.Triggered:Connect(function(player) tryImpact(player, pad, false) end)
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
    {parent = ss, class = "ModuleScript", name = "InventoryService", source = [====[
-- Session-only authoritative profile store. No DataStore, HTTP requests, client grants or paid items.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local HttpService=game:GetService("HttpService")
local Rules=require(script.Parent:WaitForChild("ProgressionRules"))
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("WorldConfig"))
local Inventory={}
local profiles, requests={},{}
local started=false
local function sync(player,s)
    if player.Parent==Players then player:SetAttribute("BR_Inventory",HttpService:JSONEncode(Rules.snapshot(s))) end
end
local function status(player,message)
    if player.Parent==Players then player:SetAttribute("BR_InventoryStatus",message) end
end
local function setup(player)
    if profiles[player] or player.Parent~=Players then return end
    profiles[player]=Rules.new()
    sync(player,profiles[player])
    status(player,"Explore os núcleos e complete desafios.")
end
function Inventory.has(player,id)
    local s=profiles[player]
    return s~=nil and Rules.isProperty(id) and s.discovered[id]==true
end
function Inventory.discover(player,id)
    local s=profiles[player]
    if not s then return false end
    if Rules.discover(s,id) then sync(player,s); status(player,"Nova propriedade descoberta!") end
    return Inventory.has(player,id)
end
function Inventory.equip(player,id)
    local s=profiles[player]
    if not s or not Rules.equip(s,id) then return false end
    sync(player,s)
    return true
end
function Inventory.clear(player)
    local s=profiles[player]
    if s and Rules.clear(s) then sync(player,s) end
end
function Inventory.recordRecipe(player,key)
    local s=profiles[player]
    if s and Rules.recordRecipe(s,key) then sync(player,s); status(player,"Nova receita registrada!") end
end
function Inventory.activated(player,key)
    local s=profiles[player]
    if s and Rules.activated(s,key) then sync(player,s); status(player,"Desafio concluído! Recompensas recebidas.") end
end
-- Future P08 adapter may read a detached record; no save/load is implemented here.
function Inventory.export(player)
    local s=profiles[player]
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
    if player.Parent~=Players or not profiles[player] then return false end
    local now=os.clock()
    if now-(requests[player] or -math.huge)<0.25 then return false end
    requests[player]=now
    return true
end
function Inventory.start(world,blocked,onEquip)
    assert(not started,"Inventory already started")
    started=true
    Players.PlayerAdded:Connect(setup)
    Players.PlayerRemoving:Connect(function(player) profiles[player]=nil; requests[player]=nil end)
    for _,player in ipairs(Players:GetPlayers()) do setup(player) end
    local remote=Instance.new("RemoteEvent")
    remote.Name="BR_InventoryAction"
    remote.Parent=shared
    remote.OnServerEvent:Connect(function(player,action,id,...)
        if not request(player) or select("#",...)~=0 or action~="equip" or not Rules.isProperty(id) then return end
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
    prompt.MaxActivationDistance=12
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.RequiresLineOfSight=false
    prompt.Parent=terminal
    prompt.Triggered:Connect(function(player)
        if not request(player) or blocked(player) or not terminal:IsDescendantOf(workspace) then return end
        local root=liveRoot(player)
        if not root or not ((root.Position-terminal.Position).Magnitude<=12) then return end
        local s=profiles[player]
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
local C = require(shared:WaitForChild("WorldConfig"))
local World = require(script.Parent:WaitForChild("WorldBuilder"))
local RANGE = 12
local COOLDOWN = 2
local MAX_STATIONS = C.STATION_COUNT
local old = workspace:FindFirstChild("BR_Prototype")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "BR_Prototype"
world.Parent = workspace
local stations = {}
local states = {}
local pending = {}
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
local function prompt(parent, action, object, key)
    local p = Instance.new("ProximityPrompt")
    p.ActionText, p.ObjectText = action, object
    p.KeyboardKeyCode = key
    p.MaxActivationDistance = RANGE
    p.RequiresLineOfSight = false
    p.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
    p.GamepadKeyCode = key == Enum.KeyCode.E and Enum.KeyCode.ButtonX or (key == Enum.KeyCode.F and Enum.KeyCode.ButtonY or Enum.KeyCode.ButtonB)
    p.Parent = parent
    return p
end
local function near(player, target)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return root and hum and hum.Health > 0 and (root.Position - target.Position).Magnitude <= RANGE
end
local function msg(player, value)
    player:SetAttribute("BR_Status", value)
end
local function allowed(player, state, target)
    if states[player] ~= state or Impact.isActive(player) or Arena.isActive(player) then return false end
    local now = os.clock()
    if now - (state.lastRequest or -math.huge) < 0.25 then return false end
    state.lastRequest = now
    if not near(player, target) then msg(player, "Aproxime-se da estação."); return false end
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
    state.cube.Color = recipe and recipe.color or Color3.fromRGB(220, 225, 235)
    local visualKey=Combinations.key(state.applied)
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
spawn.Parent = world
-- Session selection is synchronized with inventory; applications still require the owned station.
local function selectProperty(player,id)
    local state=states[player]
    if not state or not Inventory.equip(player,id) then return false end
    state.selected=id
    player:SetAttribute("BR_Selected",Properties[id].label)
    return true
end
Inventory.start(world,function(player)
    return Impact.isActive(player) or Arena.isActive(player)
end,selectProperty)
local sourceIds = {"Elasticity", "Antigravity", "Propulsion"}
for i, id in ipairs(sourceIds) do
    local def = Properties[id]
    local p = part("Source_" .. id, Vector3.new(6, 5, 6), Vector3.new(C.SOURCE_X[i], C.SOURCE_Y, C.SOURCE_Z), def.color, true)
    p.Material = Enum.Material.Neon
    p:SetAttribute("BR_VisualKey", "property."..id)
    prompt(p, "Extrair", def.label, Enum.KeyCode.E).Triggered:Connect(function(player)
        local state = states[player]
        if not state or not allowed(player, state, p) or not ready(player, state) then return end
        if not Inventory.discover(player,id) or not selectProperty(player,id) then return end
        msg(player, "Propriedade extraída. Vá à sua bancada.")
    end)
end
part("ElevatedTarget", Vector3.new(12, 1, 12), Vector3.new(C.TARGET.x,C.TARGET.y,C.TARGET.z), Color3.fromRGB(77, 128, 140), true)

local function setup(player)
    if states[player] then return end
    player.RespawnLocation = spawn
    local index
    for i = 1, MAX_STATIONS do if not stations[i] then index = i; break end end
    if not index then pending[player] = true; msg(player, "Laboratório cheio. Aguardando bancada."); return end
    pending[player] = nil
    stations[index] = player
    local layout = C.station(index)
    local home = Vector3.new(layout.x, layout.y, layout.z)
    local cube = part("Cube_" .. player.UserId, Vector3.new(3, 3, 3), home, Color3.fromRGB(220, 225, 235), true)
    local console = part("Console_" .. player.UserId, Vector3.new(4, 2, 3), Vector3.new(layout.x,layout.y-1,layout.consoleZ), Color3.fromRGB(41, 102, 103), true)
    cube.CollisionGroup = CUBES
    cube:SetAttribute("BR_EffectPulse",0)
    console.Material=Enum.Material.Metal
    console:SetAttribute("BR_VisualKey","station.console")
    console:SetAttribute("BR_StationIndex",index)
    local state = {cube = cube, console = console, home = home, index = index, nextAction = 0, token = 0, applied = {}, layout=layout, forwardSign=layout.direction}
    states[player] = state
    player.RespawnLocation = spawn
    player:SetAttribute("BR_Station", index)
    reset(state, player)
    local label = "Bancada " .. index
    local function control(name, offset, color)
        return part(name .. "_" .. player.UserId, Vector3.new(3, 2, 3), console.Position + Vector3.new(offset, 0, 0), color, true)
    end
    local activate = control("Activate", 5, Color3.fromRGB(45, 140, 85))
    local restart = control("Reset", -5, Color3.fromRGB(145, 65, 65))
    state.activate, state.restart = activate, restart
    prompt(console, "Aplicar", label, Enum.KeyCode.E).Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor, state, console) then return end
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
        local recipe = Combinations.resolve(nextIds)
        if #nextIds == 2 then
            Inventory.recordRecipe(actor,Combinations.key(nextIds))
            msg(actor, "Combinação criada: " .. recipe.label .. ". Ative com F.")
        else
            msg(actor, "Aplicado! Ative com F ou extraia outra propriedade.")
        end
    end)
    prompt(activate, "Ativar", label, Enum.KeyCode.F).Triggered:Connect(function(actor)
        if actor ~= player or not allowed(actor, state, activate) then return end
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
        msg(actor, "Efeito ativado: " .. recipe.label)
    end)
    prompt(restart, "Reiniciar", label, Enum.KeyCode.R).Triggered:Connect(function(actor)
        if actor == player and allowed(actor, state, restart) then reset(state, actor) end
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
    pending[player] = nil
    local state = states[player]
    if not state then return end
    states[player], stations[state.index] = nil, nil
    if state.charConnection then state.charConnection:Disconnect() end
    if state.spawnConnection then state.spawnConnection:Disconnect() end
    if state.deathConnection then state.deathConnection:Disconnect() end
    Effects.clear(state)
    state.cube:Destroy()
    state.console:Destroy()
    state.activate:Destroy()
    state.restart:Destroy()
    for waiting in pending do
        if waiting.Parent == Players then setup(waiting); break end
    end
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
                if velocity.Magnitude > 90 then cube.AssemblyLinearVelocity = velocity.Unit * 90 end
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
end, Arena.isActive, floors.TRAIN)
Arena.start(world, Impact.isActive)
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
        local structural=Instance.new("Folder"); structural.Name="Structure"; structural.Parent=root
        local visual=Instance.new("Folder"); visual.Name="Visual"; visual.Parent=root
        for _,s in ipairs(plan.parts) do
            local physical=s.kind=="floor" or s.kind=="guard"
            local p=createPart(physical and structural or visual,s,CFrame.new(),physical,s.kind=="detail")
            for id,name in pairs(plan.floorNames) do if s.name==name then floors[id]=p end end
        end
        for i,m in ipairs(plan.models) do
            local model=Instance.new("Model")
            model.Name=m.id.."_"..i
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
    -- Reserved zones are not walkable; only functional 40x40 arena is generated by ArenaService.
    assert(plan.count+C.GAMEPLAY_RESERVE<=C.STATIC_BUDGET,"Sector Zero exceeds static part budget")
    return plan
end
return table.freeze(P)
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
    {parent = rs, class = "ModuleScript", name = "Properties", source = [====[
-- Initial P01 values; tune only after Studio playtests.
return table.freeze({
    Elasticity = table.freeze({label = "Elasticidade", color = Color3.fromRGB(49, 219, 134), bounce = 0.95}),
    Antigravity = table.freeze({label = "Antigravidade", color = Color3.fromRGB(146, 84, 255), duration = 2.5}),
    Propulsion = table.freeze({label = "Propulsão", color = Color3.fromRGB(255, 139, 53), speed = 55}),
})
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
print("BREAK REALITY P06 installed (21 scripts). Save locally, then Play with R15. No publication.")
