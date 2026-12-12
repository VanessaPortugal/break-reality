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
