-- Local graphics controller. Preferences are session-only attributes on this client.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local P=require(ReplicatedStorage:WaitForChild("BreakReality"):WaitForChild("PresentationRules"))
local world=workspace:WaitForChild("BR_Prototype")
local function apply(item)
    local low=player:GetAttribute("BR_LocalQuality")~="medium" and player:GetAttribute("BR_LocalQuality")~="high"
    if item:IsA("BasePart") and item:GetAttribute("BR_GraphicDetail")==true
        and item:GetAttribute("BR_Decoration")==true and not item.CanCollide then
        item.LocalTransparencyModifier=low and 1 or 0
    elseif item:IsA("PointLight") and item.Name=="BR_DetailLight" then item.Enabled=not low end
end
local function refresh()
    for _,item in ipairs(world:GetDescendants()) do apply(item) end
end
world.DescendantAdded:Connect(apply)
player:GetAttributeChangedSignal("BR_LocalQuality"):Connect(refresh)
UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.K and P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll")) then
        player:SetAttribute("BR_LocalQuality",P.nextQuality(player:GetAttribute("BR_LocalQuality")))
    end
end)
refresh()
