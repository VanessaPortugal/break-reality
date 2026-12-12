-- Server-side progressive mounting of approved *visual-only* Studio templates.
-- Never load from a client asset ID or delete gameplay floors/anchors on unload.
local Players=game:GetService("Players")
local ServerStorage=game:GetService("ServerStorage")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CollectionService=game:GetService("CollectionService")
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local R=require(shared:WaitForChild("RegionConfig"))
local C=require(shared:WaitForChild("WorldConfig"))
local S={}
local allowed={Model=true,Folder=true,Part=true,WedgePart=true,CornerWedgePart=true,MeshPart=true,
    SurfaceAppearance=true,Texture=true,Decal=true,SpecialMesh=true,Attachment=true,PointLight=true,SpotLight=true,SurfaceLight=true}
local function validate(model,limit)
    if not model or not model:IsA("Model") or not model.Archivable or not R.finite(limit) or limit<1 or limit%1~=0 or limit>R.MAX_REGION_PARTS then return nil end
    local descendants=model:GetDescendants()
    if #descendants>R.MAX_DESCENDANTS then return nil end
    local count,lights=0,0
    for _,item in ipairs(descendants) do
        if not allowed[item.ClassName] or not item.Archivable then return nil end
        if item:IsA("BasePart") then
            local size=item.Size
            if not R.finite(size.X) or not R.finite(size.Y) or not R.finite(size.Z) or math.max(size.X,size.Y,size.Z)>256 then return nil end
            count+=1
        elseif item:IsA("Light") then lights+=1 end
    end
    if count<1 or count>limit or lights>R.MAX_LIGHTS then return nil end
    return count
end
function S.cloneVisual(model,limit)
    local count=validate(model,limit)
    if not count then return nil,"invalid_template" end
    local clone=model:Clone()
    if not clone or validate(clone,limit)~=count then if clone then clone:Destroy() end; return nil,"clone_failed" end
    local objects=clone:GetDescendants()
    table.insert(objects,clone)
    for _,item in ipairs(objects) do
        for _,tag in ipairs(CollectionService:GetTags(item)) do CollectionService:RemoveTag(item,tag) end
        for key in pairs(item:GetAttributes()) do item:SetAttribute(key,nil) end
        if item:IsA("BasePart") then
            item.Anchored=true; item.CanCollide=false; item.CanTouch=false; item.CanQuery=false; item.CastShadow=false
            item:SetAttribute("BR_Decoration",true)
            -- Silhouette stays visible in low quality; optional lights are the first reduction.
            item:SetAttribute("BR_GraphicDetail",false)
        elseif item:IsA("Model") then item.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
        elseif item:IsA("Light") then item.Name="BR_DetailLight"; item.Shadows=false; item.Range=math.min(item.Range,32); item.Brightness=math.min(item.Brightness,2) end
    end
    return clone,count
end
function S.start(world)
    local regions=R.regions(C)
    local templates=ServerStorage:FindFirstChild("BR_ArtTemplates")
    local mounted={}
    local entries={}
    local total=0
    local perRegion={}
    local seen={}
    for _,p in ipairs(R.PACKAGES) do
        assert(R.valid(p,regions) and not seen[p.id],"invalid ART manifest")
        seen[p.id]=true
        table.insert(entries,{spec=p,lastNear=0,failed=false})
    end
    local root=Instance.new("Folder"); root.Name="BR_RegionVisuals"; root.Parent=world
    root:SetAttribute("BR_ManifestVersion",R.VERSION)
    root:SetAttribute("BR_MountedParts",0)
    root:SetAttribute("BR_TargetMapSize",R.TARGET_HALF*2)
    if #entries==0 then return end
    local function distance(region)
        local nearest=math.huge
        for _,p in ipairs(Players:GetPlayers()) do
            local char=p.Character; local r=char and char:FindFirstChild("HumanoidRootPart")
            if r and r:IsA("BasePart") then nearest=math.min(nearest,R.distance(r.Position.X,r.Position.Z,region)) end
        end
        return nearest
    end
    local function mount(e)
        local p=e.spec
        local template=templates and templates:FindFirstChild(p.template)
        if not template then e.failed=true; warn("[BR] missing approved visual template",p.template); return end
        if total+p.maxParts>R.MAX_MOUNTED_PARTS or (perRegion[p.region] or 0)+p.maxParts>R.MAX_REGION_PARTS then return false end
        local clone,count=S.cloneVisual(template,p.maxParts)
        if not clone then e.failed=true; warn("[BR] visual rejected",p.id); return end
        local ok=pcall(function()
            clone.Name=p.id; clone:SetAttribute("BR_ArtID",p.id)
            clone:PivotTo(CFrame.new(p.x,p.y,p.z)*CFrame.Angles(0,math.rad(p.yaw),0))
            local region=regions[p.region]
            for _,part in ipairs(clone:GetDescendants()) do
                if part:IsA("BasePart") then
                    local pos=part.Position; local extent=part.Size.Magnitude/2
                    assert(R.finite(pos.X) and R.finite(pos.Y) and R.finite(pos.Z) and math.abs(pos.Y)+extent<=512,"visual Y bounds")
                    assert(math.abs(pos.X)+extent<=R.TARGET_HALF and math.abs(pos.Z)+extent<=R.TARGET_HALF,"visual world bounds")
                    assert(R.distance(pos.X,pos.Z,region)<=extent+8,"visual outside region")
                end
            end
            clone.Parent=root
        end)
        if not ok then clone:Destroy(); e.failed=true; return end
        mounted[e]={model=clone,count=count}; total+=count
        perRegion[p.region]=(perRegion[p.region] or 0)+count
        return true
    end
    task.spawn(function()
        while root.Parent and world.Parent do
            local now=os.clock()
            local distances={}
            for id,region in pairs(regions) do distances[id]=distance(region) end
            for _,e in ipairs(entries) do
                local d=distances[e.spec.region]
                if d<=R.UNLOAD_MARGIN then e.lastNear=now end
                local m=mounted[e]
                if m and R.shouldUnload(d,now-e.lastNear) then
                    m.model:Destroy(); total-=m.count; mounted[e]=nil
                    perRegion[e.spec.region]-=m.count
                end
            end
            for _,e in ipairs(entries) do
                if not mounted[e] and not e.failed and distances[e.spec.region]<=R.LOAD_MARGIN then
                    local ok,changed=pcall(mount,e)
                    if not ok then e.failed=true; warn("[BR] region mount failed",e.spec.id) end
                    if not ok or changed~=false then break end
                end
            end
            root:SetAttribute("BR_MountedParts",total)
            task.wait(1)
        end
        for _,m in pairs(mounted) do m.model:Destroy() end
    end)
end
return table.freeze(S)
