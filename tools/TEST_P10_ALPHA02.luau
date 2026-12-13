-- Run after MONTAR_ALPHA02 in Edit mode; does not run engine gameplay.
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
local ss=game:GetService("ServerScriptService"):WaitForChild("BreakReality")
local rs=game:GetService("ReplicatedStorage"):WaitForChild("BreakReality")
local L=require(ss:WaitForChild("Alpha02Layout"))
local C=require(rs:WaitForChild("WorldConfig"))
local stage=assert(workspace:FindFirstChild("BR_Alpha02Prepared"),"[BR ALPHA02 IMPORT] mount first")
assert(stage:GetAttribute("BR_Alpha02")==true)
local total=0
for id,spec in pairs(L.regions) do
    local model=assert(stage:FindFirstChild(id));local count=0
    for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then assert(p:IsA("MeshPart") and p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery);count+=1 end
        assert(not p:IsA("LuaSourceContainer"))
    end
    assert(count==spec.count,id);total+=count
end
assert(total==557 and C.ARENA.half==20 and C.STATION_COUNT==8)
assert(require(ss.PersistenceRules).LIVE_ENABLED==false)
assert(not require(ss.AlphaAccess).allowed(false,nil,1,2,3))
local folder=rs:FindFirstChild("ART008_R3_Images")
local missing={}
for _,k in ipairs({"Logo","Elasticity","Antigravity","Propulsion","Antigravity+Elasticity","Antigravity+Propulsion","Elasticity+Propulsion"}) do
    local v=folder and folder:FindFirstChild(k)
    if not v or not v:IsA("StringValue") or not v.Value:match("^rbxassetid://%d+$") then table.insert(missing,k) end
end
print("BR_ALPHA02_GEOMETRY_OK 557 meshes / six regions. Engine playtest pending.")
if #missing>0 then warn("[BR ALPHA02 ART] IDs pending: "..table.concat(missing,", ")) else print("BR_ALPHA02_IMAGES_REGISTERED — verify image loading in Play") end
