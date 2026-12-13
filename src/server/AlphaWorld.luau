-- Alpha 02: requires the actual R5 GLB imports. No procedural visual fallback.
local L=require(script.Parent:WaitForChild("Alpha02Layout"))
local A={}
function A.build(world)
    local stage=workspace:FindFirstChild("BR_Alpha02Prepared")
    assert(stage and stage:IsA("Folder") and stage:GetAttribute("BR_Alpha02") == true,"[BR ALPHA02 IMPORT] Execute MONTAR_ALPHA02 after importing the six GLBs. No fallback map.")
    for id,spec in pairs(L.regions) do
        local model=stage:FindFirstChild(id)
        assert(model and model:IsA("Model"),"[BR ALPHA02 IMPORT] Missing "..id)
        local count=0
        for _,o in ipairs(model:GetDescendants()) do
            assert(not o:IsA("LuaSourceContainer") and not o:IsA("ProximityPrompt"),"[BR ALPHA02 IMPORT] Unexpected executable/interaction")
            if o:IsA("BasePart") then
                assert(o:IsA("MeshPart") and o.Anchored and not o.CanCollide and not o.CanTouch and not o.CanQuery,"[BR ALPHA02 IMPORT] Unsafe visual "..o.Name)
                count+=1
            end
        end
        assert(count==spec.count,"[BR ALPHA02 IMPORT] Incomplete region "..id)
    end
    if not game:GetService("RunService"):IsStudio() then
        local shared=game:GetService("ReplicatedStorage"):WaitForChild("BreakReality")
        local images=shared:FindFirstChild("ART008_R3_Images")
        for _,key in ipairs({"Logo","Elasticity","Antigravity","Propulsion","Antigravity+Elasticity","Antigravity+Propulsion","Elasticity+Propulsion"}) do
            local image=images and images:FindFirstChild(key)
            assert(image and image:IsA("StringValue") and image.Value:match("^rbxassetid://%d+$"),"[BR ALPHA02 ART] Missing approved image "..key)
        end
    end
    stage.Parent=world
    world:SetAttribute("BR_ArtReady",true)
end
return table.freeze(A)
