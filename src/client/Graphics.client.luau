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
local shadows=setmetatable({}, {__mode="k"})
local function apply(item)
    local low=player:GetAttribute("BR_LocalQuality")~="medium" and player:GetAttribute("BR_LocalQuality")~="high"
    if item:IsA("BasePart") and item:GetAttribute("BR_Decoration")==true then
        if shadows[item]==nil then shadows[item]=item.CastShadow end
        item.CastShadow=not low and shadows[item] or false
    end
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
