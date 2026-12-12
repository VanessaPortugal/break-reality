local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BR_HUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0.92, 0, 0, 104)
label.Position = UDim2.new(0.04, 0, 0, 12)
label.BackgroundColor3 = Color3.fromRGB(18, 27, 43)
label.BackgroundTransparency = 0.13
label.TextColor3 = Color3.fromRGB(235, 245, 255)
label.TextWrapped = true
label.TextScaled = true
local constraint = Instance.new("UITextSizeConstraint")
constraint.MinTextSize, constraint.MaxTextSize = 12, 18
constraint.Parent = label
label.Font = Enum.Font.GothamMedium
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = label
local function refresh()
    label.Text = string.format("BREAK REALITY | P01 • Bancada %s\nExtraído: %s | Aplicado: %s\n%s",
        tostring(player:GetAttribute("BR_Station") or "—"),
        tostring(player:GetAttribute("BR_Selected") or "—"),
        tostring(player:GetAttribute("BR_Applied") or "—"),
        tostring(player:GetAttribute("BR_Status") or "Carregando…") .. string.format("\nRecarga: %.1fs", math.max(0, (player:GetAttribute("BR_ReadyAt") or 0) - workspace:GetServerTimeNow())))
end
for _, name in {"BR_Station", "BR_Selected", "BR_Applied", "BR_Status"} do
    player:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed >= 0.1 then elapsed = 0; refresh() end
end)
