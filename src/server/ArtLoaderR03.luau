-- BR-INT-01 R03 / BR008 R02. Server-side assembly, no upload or generic visual fallback.
-- A trusted local registry and actual Studio-imported templates are mandatory.
local SS=game:GetService("ServerStorage")
local Http=game:GetService("HttpService")
local A={}
local cfg=require(script.Parent:WaitForChild("ArtDataR03"))
local data=Http:JSONDecode(cfg.manifest)
local requirements=Http:JSONDecode(cfg.requirements)
local inventory=Http:JSONDecode(cfg.inventory)
local registry=Http:JSONDecode(cfg.registry)
local offset=Vector3.new(0,12,-352) -- QA hypothesis, never scales the source.
local function V(a) return Vector3.new(a[1],a[2],a[3]) end
local function fail(message) error("BLOCKED_ART_IMPORT: "..message,2) end
local function ensure(ok,message) if not ok then fail(message) end end
local function hex(s) return Color3.fromRGB(tonumber(s:sub(2,3),16),tonumber(s:sub(4,5),16),tonumber(s:sub(6,7),16)) end
local allowed={Model=true,Folder=true,MeshPart=true,SurfaceAppearance=true,Texture=true,Decal=true,Attachment=true}
local function names(m)
    local out,duplicate={},{}
    for _,o in ipairs(m:GetDescendants()) do
        if o:IsA("MeshPart") then
            if out[o.Name] then duplicate[o.Name]=true end
            out[o.Name]=o
        end
    end
    return out,duplicate
end
local function contentId(s)
    return tostring(s):match("^rbxassetid://(%d+)$") or tostring(s):match("[?&]id=(%d+)")
end
function A.validate()
    local source=SS:FindFirstChild("BR008_Imported")
    ensure(source and source:IsA("Folder"),"Missing BR008_Imported")
    ensure(not source:FindFirstChild("BR008_DISTRICT"),"Do not duplicate district composition")
    ensure(registry.owner=="12185514645","Unverified owner")
    local models={}
    local modelCount=0
    for id,req in pairs(requirements) do
        local receipt=registry.models[id]
        ensure(receipt and receipt.source_sha256==inventory[id].sha256 and receipt.studio_status=="LOAD_VERIFIED" and receipt.moderation=="Approved" and receipt.permission=="VERIFIED","Unverified import receipt: "..id)
        local m=source:FindFirstChild(id)
        ensure(m and m:IsA("Model") and m.Archivable,"Missing template: "..id)
        local count=0
        local actualIds={}
        for _,o in ipairs(m:GetDescendants()) do
            ensure(allowed[o.ClassName] and o.Archivable,"Unexpected descendant: "..id.."/"..o.ClassName)
            if o:IsA("MeshPart") then
                local mid=contentId(o.MeshId)
                ensure(mid and mid~="0","Missing mesh ID: "..id.."/"..o.Name)
                actualIds[mid]=true;count=count+1
            end
        end
        ensure(count==req.mesh_nodes,"Mesh count mismatch: "..id)
        local listed={}
        for _,mid in ipairs(receipt.mesh_ids or {}) do listed[tostring(mid)]=true end
        for mid in pairs(actualIds) do ensure(listed[mid],"Unexpected mesh ID: "..id) end
        for mid in pairs(listed) do ensure(actualIds[mid],"Receipt mesh ID missing: "..id) end
        local byName,duplicates=names(m)
        for _,n in ipairs(req.required_names) do ensure(byName[n] and not duplicates[n],"Missing or duplicate effect node: "..id.."/"..n) end
        local _,size=m:GetBoundingBox()
        local diff=size-V(req.size)
        ensure(math.abs(diff.X)<.25 and math.abs(diff.Y)<.25 and math.abs(diff.Z)<.25,"Scale/axis mismatch: "..id)
        models[id]=m;modelCount=modelCount+1
    end
    ensure(modelCount==18,"Expected exactly 18 BR008 templates")
    local count,colliders=0,0
    for _,s in pairs(data.models) do
        ensure(models[s.asset_id] and inventory[s.asset_id].sha256==s.sha256,"Manifest source mismatch")
        count=count+1;colliders=colliders+#s.colliders
    end
    ensure(count==121 and colliders==581,"Original placement/collider counts changed")
    return models
end
local function box(parent,name,size,cf)
    local p=Instance.new("Part")
    p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true;p.Transparency=1
    p.CanCollide=true;p.CanTouch=false;p.CanQuery=true;p.CastShadow=false;p.Parent=parent
    return p
end
local function physical(parent,name,c,origin)
    if c.type=="ramp" then
        ensure(c.axis=="x" or c.axis=="z","Invalid ramp axis")
        local dx=c.x[2]-c.x[1];local dz=c.z[2]-c.z[1];local dy=c.height[2]-c.height[1]
        local thickness=.14
        local surface=CFrame.new((c.x[1]+c.x[2])/2,(c.height[1]+c.height[2])/2,(c.z[1]+c.z[2])/2)
        local size
        if c.axis=="x" then surface=surface*CFrame.Angles(0,0,math.atan2(dy,dx));size=Vector3.new(math.sqrt(dx*dx+dy*dy),thickness,dz)
        else surface=surface*CFrame.Angles(-math.atan2(dy,dz),0,0);size=Vector3.new(dx,thickness,math.sqrt(dz*dz+dy*dy)) end
        return box(parent,name,size,origin*surface*CFrame.new(0,-thickness/2,0))
    end
    return box(parent,name,V(c.size),origin*CFrame.new(V(c.center))*CFrame.Angles(0,math.rad(c.yaw or 0),0))
end
function A.mount(world)
    ensure(not world:FindFirstChild("BR008_Integrated"),"District already mounted")
    local source=A.validate()
    local root=Instance.new("Folder");root.Name="BR008_Integrated"
    local ok,err=pcall(function()
        local placements,colliders,meshes=0,0,0
        for name,s in pairs(data.models) do
            local chunk=Instance.new("Model");chunk.Name=name;chunk.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;chunk.Parent=root
            local m=source[s.asset_id]:Clone();ensure(m,"Clone failed: "..name);m.Name="Visual";m.Parent=chunk
            local origin=CFrame.new(offset+V(s.position))*CFrame.Angles(0,math.rad(s.yaw or 0),0)
            local b=m:GetBoundingBox();local pivotOffset=m:GetPivot():ToObjectSpace(b)
            local center=(V(s.bounds[1])+V(s.bounds[2]))*.5
            m:PivotTo(origin*CFrame.new(center)*pivotOffset:Inverse())
            local byName=names(m)
            for _,o in ipairs(m:GetDescendants()) do
                if o:IsA("BasePart") then
                    o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
                    o:SetAttribute("BR_Decoration",true);o:SetAttribute("BR_GraphicDetail",false)
                    meshes=meshes+1
                end
            end
            -- Approved static glow only. Dynamic BR007 profiles/groups are a separate diff.
            for n,color in pairs(s.glow or {}) do
                ensure(byName[n],"Glow node unavailable: "..name.."/"..n)
                byName[n].Material=Enum.Material.Neon;byName[n].Color=hex(color)
            end
            local croot=Instance.new("Folder");croot.Name="Colliders";croot.Parent=chunk
            for i,c in ipairs(s.colliders) do physical(croot,"Collider_"..i,c,origin);colliders=colliders+1 end
            placements=placements+1
        end
        ensure(placements==121 and colliders==581 and meshes==1052,"Mounted counts mismatch")
        root:SetAttribute("BR_Placements",placements);root:SetAttribute("BR_Colliders",colliders);root:SetAttribute("BR_Meshes",meshes)
        root.Parent=world
    end)
    if not ok then root:Destroy();fail(tostring(err)) end
    return root
end
-- Region envelope is bounded by the actual BR008 source. Fall-Y protection remains in WorldConfig.
-- Seam at z=-272 matches the existing Alpha02 spawn slab. Engine validation is still required.
function A.contains(x,z,margin)
    margin=margin or 0
    local function rect(x0,x1,z0,z1)
        return x>=x0-margin and x<=x1+margin and z>=z0-margin and z<=z1+margin
    end
    return rect(-40,40,-464,-352) or rect(-56,56,-352,-272) or rect(56,88,-330,-286)
end
return table.freeze(A)
