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
    local text = string.format("BREAK REALITY | P04 • Bancada %s\nExtraído: %s | Aplicado (%d/2): %s\nCombinação: %s | Recarga: %.1fs\n%s",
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
