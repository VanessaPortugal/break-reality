-- Edit mode only. Paste actual approved image IDs, never fabricated. All seven required.
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
local ids={Logo=0,Elasticity=0,Antigravity=0,Propulsion=0,["Antigravity+Elasticity"]=0,["Antigravity+Propulsion"]=0,["Elasticity+Propulsion"]=0}
for key,id in pairs(ids) do assert(type(id)=="number" and id>0 and id%1==0 and id<=9007199254740991,"Missing approved ID: "..key) end
local shared=game:GetService("ReplicatedStorage"):WaitForChild("BreakReality")
local folder=shared:FindFirstChild("ART008_R3_Images")
if not folder then folder=Instance.new("Folder");folder.Name="ART008_R3_Images";folder.Parent=shared end
assert(folder:IsA("Folder"))
for key,id in pairs(ids) do
    local v=folder:FindFirstChild(key);if not v then v=Instance.new("StringValue");v.Name=key;v.Parent=folder end
    assert(v:IsA("StringValue"));v.Value="rbxassetid://"..string.format("%.0f",id)
end
print("BR_ALPHA02_R4_LOGO_OK — seven registered IDs, no upload performed.")
