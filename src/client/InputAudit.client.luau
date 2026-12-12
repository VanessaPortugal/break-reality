-- Studio-only diagnostic. Does not bind, sink, disable or override native actions.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local player=Players.LocalPlayer
task.delay(4,function()
    if not player.Parent then return end
    print("[BR P09] INPUT AUDIT — inspect F9 > Action Bindings too")
    for name,info in pairs(CAS:GetAllBoundActionInfo()) do
        local names={}
        for _,input in pairs(info.inputTypes or {}) do table.insert(names,tostring(input)) end
        print("[BR P09] CAS",name,table.concat(names,", "))
    end
    local scripts=player:FindFirstChild("PlayerScripts")
    if scripts then
        local module=scripts:FindFirstChild("PlayerModule")
        print("[BR P09] PlayerModule present",module~=nil,"CameraModule present",module~=nil and module:FindFirstChild("CameraModule",true)~=nil)
        for _,item in ipairs(scripts:GetDescendants()) do
            if item:IsA("InputContext") or item:IsA("InputAction") or item:IsA("InputBinding") then print("[BR P09] IAS",item:GetFullName()) end
        end
    end
    local ok,enabled=pcall(function() return workspace.PlayerScriptsUseInputActionSystem end)
    print("[BR P09] IAS workspace setting",ok and tostring(enabled) or "unavailable")
end)
