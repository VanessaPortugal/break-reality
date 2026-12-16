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
        local p=box(parent,name,size,origin*surface*CFrame.new(0,-thickness/2,0));p:SetAttribute("BR_WalkFloor",true);return p
    end
    local p=box(parent,name,V(c.size),origin*CFrame.new(V(c.center))*CFrame.Angles(0,math.rad(c.yaw or 0),0))
    -- Thin horizontal surfaces only; walls and props are not checkpoints.
    if c.size[2]<=1 and c.size[1]>=2 and c.size[3]>=2 then p:SetAttribute("BR_WalkFloor",true) end
    return p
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
-- Precomputed actual horizontal collider footprints, not a bounding rectangle.
local walkRects={}
for _,s in pairs(data.models) do
    local angle=math.rad(s.yaw or 0);local co,si=math.cos(angle),math.sin(angle)
    for _,c in ipairs(s.colliders) do
        local cx,cz,w,d
        if c.type=="ramp" then cx=(c.x[1]+c.x[2])/2;cz=(c.z[1]+c.z[2])/2;w=math.abs(c.x[2]-c.x[1]);d=math.abs(c.z[2]-c.z[1])
        elseif c.size and c.size[2]<=1 and c.size[1]>=2 and c.size[3]>=2 then cx=c.center[1];cz=c.center[3];w=c.size[1];d=c.size[3] end
        if w and w>0 and d>0 then
            local a=angle+math.rad(c.yaw or 0)
            table.insert(walkRects,{offset.X+s.position[1]+co*cx+si*cz,offset.Z+s.position[3]-si*cx+co*cz,w/2,d/2,math.cos(a),math.sin(a)})
        end
    end
end
function A.contains(x,z,margin)
    margin=margin or 0
    if x< -56-margin or x>88+margin or z< -464-margin or z> -272+margin then return false end
    for _,r in ipairs(walkRects) do
        local dx,dz=x-r[1],z-r[2]
        if math.abs(r[5]*dx-r[6]*dz)<=r[3]+margin and math.abs(r[6]*dx+r[5]*dz)<=r[4]+margin then return true end
    end
    return false
end
-- Stage 04B: optional Studio-only detached candidate, never activated by bootstrap.
-- Reuse the exact approved avenue template and its eleven collider descriptors.
function A.prepareSouthExtension()
    ensure(game:GetService("RunService"):IsStudio(),"Studio only")
    local source=A.validate()
    local spec=data.models.avenue_0
    ensure(spec.asset_id=="BR_ROAD_001_BR008_R02" and #spec.colliders==11,"Unexpected avenue source")
    local root=Instance.new("Folder");root.Name="BR04B_SouthCandidate"
    local ok,err=pcall(function()
        for i=1,2 do
            local z=-488-(i-1)*48
            local chunk=Instance.new("Model");chunk.Name="SouthAvenue_"..i
            chunk.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;chunk.Parent=root
            local m=source[spec.asset_id]:Clone();ensure(m,"Clone failed");m.Name="Visual";m.Parent=chunk
            local origin=CFrame.new(0,12,z)
            local b=m:GetBoundingBox();local pivotOffset=m:GetPivot():ToObjectSpace(b)
            m:PivotTo(origin*CFrame.new((V(spec.bounds[1])+V(spec.bounds[2]))*.5)*pivotOffset:Inverse())
            local byName=names(m)
            for _,o in ipairs(m:GetDescendants()) do
                if o:IsA("BasePart") then
                    o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
                    o:SetAttribute("BR_Decoration",true);o:SetAttribute("BR_GraphicDetail",false)
                end
            end
            for n,color in pairs(spec.glow or {}) do
                ensure(byName[n],"Missing glow");byName[n].Material=Enum.Material.Neon;byName[n].Color=hex(color)
            end
            local croot=Instance.new("Folder");croot.Name="Colliders";croot.Parent=chunk
            for j,c in ipairs(spec.colliders) do physical(croot,"Collider_"..j,c,origin) end
        end
        root:SetAttribute("BR_QAOnly",true)
    end)
    if not ok then root:Destroy();fail(tostring(err)) end
    return root -- deliberately unparented: terrain clearance and recovery not yet verified
end
return table.freeze(A)
