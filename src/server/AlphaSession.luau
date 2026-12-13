-- Read immutable-at-start server-only settings; never trust a client attribute.
local RunService=game:GetService("RunService")
local ServerStorage=game:GetService("ServerStorage")
local Access=require(script.Parent:WaitForChild("AlphaAccess"))
local config=ServerStorage:FindFirstChild("BR_Alpha01Access")
local settings=nil
if config and config:IsA("Folder") then
    settings={enabled=config:GetAttribute("Enabled"),universe=config:GetAttribute("UniverseId"),
        place=config:GetAttribute("PlaceId"),users=config:GetAttribute("UserIds")}
end
local studio=RunService:IsStudio()
local universe,place=game.GameId,game.PlaceId
local A={}
function A.allowed(player)
    return Access.allowed(studio,settings,universe,place,player.UserId)
end
return table.freeze(A)
