-- EDIT MODE ONLY. Run only AFTER founder authorizes a restricted Roblox upload.
-- Enter the actual private test universe/place and explicitly authorized Roblox UserIds.
local ENABLED=false
local UNIVERSE_ID=0
local PLACE_ID=0
local TESTER_USER_IDS="" -- e.g. comma-separated numeric Roblox IDs, max 8; no passwords
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
assert(ENABLED==true,"Closed alpha disabled; founder authorization required")
assert(game.GameId==UNIVERSE_ID and game.PlaceId==PLACE_ID and UNIVERSE_ID>0 and PLACE_ID>0,"Open the authorized test place in Studio")
local ss=game:GetService("ServerScriptService"):WaitForChild("BreakReality")
local policy=require(ss:WaitForChild("AlphaAccess"))
assert(policy.parse(TESTER_USER_IDS),"Invalid tester UserIds")
assert(require(ss:WaitForChild("PersistenceRules")).LIVE_ENABLED==false,"Production store must stay off")
local storage=game:GetService("ServerStorage")
local folder=storage:FindFirstChild("BR_Alpha01Access")
if not folder then folder=Instance.new("Folder"); folder.Name="BR_Alpha01Access"; folder.Parent=storage end
assert(folder:IsA("Folder"),"Invalid access config")
folder:SetAttribute("Enabled",false)
folder:SetAttribute("UniverseId",UNIVERSE_ID)
folder:SetAttribute("PlaceId",PLACE_ID)
folder:SetAttribute("UserIds",TESTER_USER_IDS)
folder:SetAttribute("Enabled",true)
print("BR_ALPHA01_ACCESS_CONFIGURED. No upload or publication executed.")
