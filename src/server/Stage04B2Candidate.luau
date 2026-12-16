-- Stage 04B.2: reversible Studio-only expansion using the approved BR008 originals.
-- No InsertService, uploads, placeholders, live gameplay activation or persistent changes.
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local SS=game:GetService("ServerStorage")
local Loader=require(script.Parent:WaitForChild("ArtLoaderR03"))
local Art=require(script.Parent:WaitForChild("ArtDataR03"))
local P=require(script.Parent:WaitForChild("Stage04B2Plan"))
local plan=Http:JSONDecode(P.planJson)
local source=Http:JSONDecode(Art.manifest).models
local inventory=Http:JSONDecode(Art.inventory)
local E={}
local function vec(v)return Vector3.new(v[1],v[2],v[3])end
local function ensure(ok,reason)assert(ok,"[BR04B2 BLOCKED] "..reason)end
local function part(parent,name,size,cf)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true
    p.CanCollide=true;p.CanTouch=false;p.CanQuery=true;p.Transparency=1;p.CastShadow=false;p.Parent=parent
    return p
end
local function physical(parent,name,c,origin)
    if c.type=="ramp" then
        ensure(c.axis=="x" or c.axis=="z","unknown ramp")
        local dx,dz,dy=c.x[2]-c.x[1],c.z[2]-c.z[1],c.height[2]-c.height[1]
        local surf=CFrame.new((c.x[1]+c.x[2])/2,(c.height[1]+c.height[2])/2,(c.z[1]+c.z[2])/2)
        local size
        if c.axis=="x" then surf=surf*CFrame.Angles(0,0,math.atan2(dy,dx));size=Vector3.new(math.sqrt(dx*dx+dy*dy),.14,dz)
        else surf=surf*CFrame.Angles(-math.atan2(dy,dz),0,0);size=Vector3.new(dx,.14,math.sqrt(dz*dz+dy*dy)) end
        local p=part(parent,name,size,origin*surf*CFrame.new(0,-.07,0));p:SetAttribute("BR_WalkFloor",true)
        return p
    end
    local p=part(parent,name,vec(c.size),origin*CFrame.new(vec(c.center))*CFrame.Angles(0,math.rad(c.yaw or 0),0))
    if c.size[2]<=1 and c.size[1]>=2 and c.size[3]>=2 then p:SetAttribute("BR_WalkFloor",true) end
    return p
end
local rects={}
for _,r in ipairs(plan.placements) do
    local s=source[r.template]
    ensure(s and inventory[s.asset_id] and inventory[s.asset_id].sha256==s.sha256,"unapproved template in plan")
    local a=math.rad(r.yaw or 0);local co,si=math.cos(a),math.sin(a)
    for _,c in ipairs(s.colliders) do
        local x,z,w,d
        if c.type=="ramp" then x=(c.x[1]+c.x[2])/2;z=(c.z[1]+c.z[2])/2;w=c.x[2]-c.x[1];d=c.z[2]-c.z[1]
        elseif c.size and c.size[2]<=1 and c.size[1]>=2 and c.size[3]>=2 then x=c.center[1];z=c.center[3];w=c.size[1];d=c.size[3] end
        if w and w>0 and d>0 then
            local b=a+math.rad(c.yaw or 0)
            table.insert(rects,{r.x+co*x+si*z,r.z-si*x+co*z,w/2,d/2,math.cos(b),math.sin(b)})
        end
    end
end
function E.contains(x,z,margin)
    margin=margin or 0
    if x< -768-margin or x>768+margin or z< -768-margin or z> -464+margin then return false end
    for _,r in ipairs(rects) do
        local dx,dz=x-r[1],z-r[2]
        if math.abs(r[5]*dx-r[6]*dz)<=r[3]+margin and math.abs(r[6]*dx+r[5]*dz)<=r[4]+margin then return true end
    end
    return false
end
local function color(hex)
    return Color3.fromRGB(tonumber(hex:sub(2,3),16),tonumber(hex:sub(4,5),16),tonumber(hex:sub(6,7),16))
end
function E.prepare()
    ensure(RunService:IsStudio(),"Studio-only QA candidate")
    local checked=Loader.validate()
    local root=Instance.new("Folder");root.Name="BR04B2_IntegratedQA"
    local ok,err=pcall(function()
        local total,colliders,meshes=0,0,0
        for _,r in ipairs(plan.placements) do
            local s=source[r.template]
            ensure(checked[s.asset_id],"source model missing")
            local chunk=Instance.new("Model");chunk.Name=r.name;chunk.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;chunk.Parent=root
            chunk:SetAttribute("BR_04B2Zone",r.zone)
            local m=checked[s.asset_id]:Clone();ensure(m,"clone failed");m.Name="Visual";m.Parent=chunk
            local origin=CFrame.new(r.x,r.y,r.z)*CFrame.Angles(0,math.rad(r.yaw or 0),0)
            local bbox=m:GetBoundingBox();local pivotOffset=m:GetPivot():ToObjectSpace(bbox)
            m:PivotTo(origin*CFrame.new((vec(s.bounds[1])+vec(s.bounds[2]))*.5)*pivotOffset:Inverse())
            local byName={}
            for _,o in ipairs(m:GetDescendants()) do
                if o:IsA("MeshPart") then
                    ensure(not byName[o.Name],"duplicate mesh names");byName[o.Name]=o
                    o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
                    o:SetAttribute("BR_Decoration",true);meshes=meshes+1
                end
            end
            for n,hex in pairs(s.glow or {}) do
                ensure(byName[n],"approved glow name missing")
                byName[n].Material=Enum.Material.Neon;byName[n].Color=color(hex)
            end
            local collision=Instance.new("Folder");collision.Name="Colliders";collision.Parent=chunk
            for i,c in ipairs(s.colliders) do physical(collision,"Collider_"..i,c,origin);colliders=colliders+1 end
            total=total+1
        end
        ensure(total==104,"placement count mismatch")
        root:SetAttribute("BR_QAOnly",true)
        root:SetAttribute("BR_Placements",total)
        root:SetAttribute("BR_Colliders",colliders)
        root:SetAttribute("BR_Meshes",meshes)
        root:SetAttribute("BR_CanalWater","NOT_BUILT")
        root:SetAttribute("BR_StudioCollision","NOT_VALIDATED")
    end)
    if not ok then root:Destroy();error("[BR04B2 BLOCKED] "..tostring(err),2) end
    return root -- Caller decides when to parent. Not published or engine-homologated.
end
return table.freeze(E)
