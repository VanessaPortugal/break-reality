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
