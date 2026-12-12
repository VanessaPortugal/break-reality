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
