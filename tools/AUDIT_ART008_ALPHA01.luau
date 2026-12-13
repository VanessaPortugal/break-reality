-- Edit mode only: inspect already imported local models. No upload, replacement or execution.
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
local ss=game:GetService("ServerScriptService"):WaitForChild("BreakReality")
local region=require(ss:WaitForChild("RegionService"))
local templates=game:GetService("ServerStorage"):FindFirstChild("BR_ArtTemplates")
assert(templates and templates:IsA("Folder"),"No approved R5 models imported")
local names={}
for _,model in ipairs(templates:GetChildren()) do
    assert(not names[model.Name],"Duplicate template name: "..model.Name)
    names[model.Name]=true
    local ok,copy,count=pcall(region.cloneVisual,model,400)
    if ok and copy then
        local _,size=copy:GetBoundingBox()
        print("BR_ART008_OK",model.Name,count,size)
        copy:Destroy()
    else
        warn("BR_ART008_REJECT",model.Name,ok and count or copy)
    end
end
print("Audit complete. No geometry mounted or gameplay altered.")
