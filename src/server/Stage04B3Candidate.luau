-- Detached, additive Studio QA geometry. No Terrain mutation or live service changes.
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local P=require(script.Parent:WaitForChild("Stage04B3Plan"))
local Loader=require(script.Parent:WaitForChild("ArtLoaderR03"))
local Art=require(script.Parent:WaitForChild("ArtDataR03"))
local B={}
local navy=Color3.fromRGB(25,34,52)
local stone=Color3.fromRGB(82,94,107)
local cyan=Color3.fromRGB(37,224,255)
local violet=Color3.fromRGB(153,76,255)
local gold=Color3.fromRGB(235,190,91)
local function model(parent,name)
    local m=Instance.new("Model");m.Name=name;m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;m.Parent=parent;return m
end
local function box(parent,name,x,y,z,w,h,d,color,mat,solid,floor)
    local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(w,h,d);p.CFrame=CFrame.new(x,y,z)
    p.Anchored=true;p.CanCollide=solid;p.CanTouch=false;p.CanQuery=solid;p.CastShadow=solid
    p.Color=color;p.Material=mat
    if floor then p:SetAttribute("BR_WalkFloor",true) end
    p.Parent=parent;return p
end
local function deck(parent,name,x,z,w,d)
    return box(parent,name,x,11.4,z,w,1,d,stone,Enum.Material.Concrete,true,true)
end
local function glow(parent,name,x,y,z,w,h,d,c)
    return box(parent,name,x,y,z,w,h,d,c,Enum.Material.Neon,false,false)
end
local function water(parent,name,x,z,w,d)
    local p=box(parent,name,x,10.65,z,w,.2,d,Color3.fromRGB(18,92,132),Enum.Material.Glass,false,false)
    p.Transparency=.28;p.Reflectance=.08
end
local function V(v)return Vector3.new(v[1],v[2],v[3])end
local function approved(parent,templates,s,name,x,z,yaw)
    local chunk=model(parent,name);local m=assert(templates[s.asset_id]):Clone();m.Name="Visual";m.Parent=chunk
    local origin=CFrame.new(x,11.9,z)*CFrame.Angles(0,math.rad(yaw),0)
    local b=m:GetBoundingBox();local pivotOffset=m:GetPivot():ToObjectSpace(b)
    m:PivotTo(origin*CFrame.new((V(s.bounds[1])+V(s.bounds[2]))*.5)*pivotOffset:Inverse())
    local names={}
    for _,o in ipairs(m:GetDescendants()) do
        if o:IsA("MeshPart") then
            names[o.Name]=o;o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false
            o:SetAttribute("BR_Decoration",true)
        end
    end
    for n,h in pairs(s.glow or {}) do
        local o=assert(names[n]);o.Material=Enum.Material.Neon
        o.Color=Color3.fromRGB(tonumber(h:sub(2,3),16),tonumber(h:sub(4,5),16),tonumber(h:sub(6,7),16))
    end
    for i,c in ipairs(s.colliders) do
        local cf,size
        if c.type=="ramp" then
            local dx,dz,dy=c.x[2]-c.x[1],c.z[2]-c.z[1],c.height[2]-c.height[1]
            cf=CFrame.new((c.x[1]+c.x[2])/2,(c.height[1]+c.height[2])/2,(c.z[1]+c.z[2])/2)
            if c.axis=="x" then cf=cf*CFrame.Angles(0,0,math.atan2(dy,dx));size=Vector3.new(math.sqrt(dx*dx+dy*dy),.14,dz)
            else assert(c.axis=="z");cf=cf*CFrame.Angles(-math.atan2(dy,dz),0,0);size=Vector3.new(dx,.14,math.sqrt(dz*dz+dy*dy)) end
            cf=cf*CFrame.new(0,-.07,0)
        else
            size=V(c.size);cf=CFrame.new(V(c.center))*CFrame.Angles(0,math.rad(c.yaw or 0),0)
        end
        local p=box(chunk,"Collider_"..i,0,0,0,size.X,size.Y,size.Z,stone,Enum.Material.SmoothPlastic,true,false)
        p.CFrame=origin*cf;p.Transparency=1;p.CastShadow=false
        if c.type=="ramp" or (size.Y<=1 and size.X>=2 and size.Z>=2) then p:SetAttribute("BR_WalkFloor",true) end
    end
end
local function tower(parent,x,z,h,w,d,accent)
    -- Closed skyline shell, not a fake accessible interior.
    box(parent,"Tower",x,11.9+h/2,z,w,h,d,navy,Enum.Material.Metal,true,false)
    box(parent,"GlassFacade",x,11.9+h/2,z-d/2-.12,w*.76,h*.82,.25,stone,Enum.Material.Glass,false,false)
    for i=1,3 do glow(parent,"FacadeBand",x,12+h*i/4,z-d/2-.3,w*.82,.32,.2,accent) end
    glow(parent,"Crown",x,12+h,z,w,.5,d,accent)
end
function B.contains(x,z,margin)return P.contains(x,z,margin)end
function B.prepare()
    assert(RunService:IsStudio(),"BR04B3 Studio QA only")
    local templates=Loader.validate()
    local source=Http:JSONDecode(Art.manifest).models
    local root=Instance.new("Folder");root.Name="BR04B3_UrbanQA"
    local ok,err=pcall(function()
        for i,r in ipairs(P.land) do
            local m=model(root,"Coast_"..i);deck(m,"Land",(r[1]+r[2])/2,(r[3]+r[4])/2,r[2]-r[1],r[4]-r[3])
        end
        for _,s in ipairs({-1,1}) do
            local m=model(root,"Canal_"..s)
            water(m,"Water",184*s,-608,32,288)
            for _,x in ipairs({168,200}) do
                -- Split retaining wall at the existing B2 bridge opening (44 studs).
                for _,span in ipairs({{-752,-638},{-594,-464}}) do
                    box(m,"Quay",s*x,10.3,(span[1]+span[2])/2,1.2,3,span[2]-span[1],stone,Enum.Material.Concrete,true,false)
                    glow(m,"QuayLight",s*x,11.85,(span[1]+span[2])/2,.25,.18,span[2]-span[1],cyan)
                end
            end
            water(m,"Sea",s*660,-608,216,320)
            -- Coastal inlets flank the progressively narrower headland.
            for _,r in ipairs({{384,464,-720,-512},{464,504,-700,-532},{504,536,-672,-560},{536,552,-648,-584}}) do
                local w=r[2]-r[1];local x=s*(r[1]+r[2])/2
                water(m,"InletSouth",x,(-768+r[3])/2,w,r[3]+768)
                water(m,"InletNorth",x,(r[4]-464)/2,w,-464-r[4])
            end
            water(m,"SouthSea",s*212,-760,344,16)
            local bridge=model(root,"Bridge_"..s)
            for _,z in ipairs({-637,-595}) do
                box(bridge,"Guardrail",s*184,14.1,z,32,3,.5,navy,Enum.Material.Metal,true,false)
                glow(bridge,"RailLight",s*184,15.7,z,32,.3,.3,cyan)
                for _,dx in ipairs({-15,15}) do
                    box(bridge,"Pylon",s*184+dx,19,z,1.6,14,1.6,stone,Enum.Material.Metal,true,false)
                    glow(bridge,"Beacon",s*184+dx,26,z,2,.6,2,cyan)
                end
            end
        end
        for _,r in ipairs(P.blocks) do
            local m=model(root,r[1]);m:SetAttribute("BR_DistrictType",r[6])
            local x,z=r[2],r[3]
            if r[6]=="apex" then
                tower(m,x,z,78,38,36,gold)
                for _,dz in ipairs({-56,56}) do tower(m,x,z+dz,38,28,24,violet) end
                glow(m,"ApexCrest",x,92,z,12,3,12,gold)
            elseif r[6]=="commercial" then
                for _,dx in ipairs({-32,32}) do
                    tower(m,x+dx,z-24,32+math.abs(dx)/4,24,19,cyan)
                end
            else
                for _,dx in ipairs({-30,30}) do
                    tower(m,x+dx,z+8,24,24,22,violet)
                    tower(m,x+dx,z-28,32,24,22,cyan)
                end
            end
        end
        for _,r in ipairs(P.shops) do approved(root,templates,source[r[2]],r[1],r[3],r[4]+18,r[5]) end
        for i,r in ipairs(P.trees) do approved(root,templates,source.tree_0,"Tree_"..i,r[1],r[2],0) end
        for i,r in ipairs({{-156,-500},{156,-500},{-230,-548},{230,-548},{-350,-730},{350,-730}}) do
            approved(root,templates,source.lamp_0,"Lamp_"..i,r[1],r[2],0)
        end
        root:SetAttribute("BR_QAOnly",true)
        root:SetAttribute("BR_VisualStatus","PROCEDURAL_CANDIDATE_NOT_ART_APPROVED")
        root:SetAttribute("BR_WaterStatus","VISUAL_ONLY_NO_SWIMMING")
        root:SetAttribute("BR_DistrictCount",#P.blocks)
        local parts=0
        for _,v in ipairs(root:GetDescendants()) do if v:IsA("BasePart") then parts=parts+1 end end
        assert(parts<=800,"B3 added part budget exceeded")
        root:SetAttribute("BR_Parts",parts)
    end)
    if not ok then root:Destroy();error("[BR04B3 BLOCKED] "..tostring(err),2) end
    return root
end
return table.freeze(B)
