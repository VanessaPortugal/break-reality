-- ALPHA02, Edit mode only. Import six BR_A02_*.glb first.
local Run=game:GetService("RunService");assert(not Run:IsRunning(),"Stop Play first")
local L=require(game:GetService("ServerScriptService"):WaitForChild("BreakReality"):WaitForChild("Alpha02Layout"))
local materials={
    ["anti"]={rgb=Color3.fromRGB(146,84,255),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["bark"]={rgb=Color3.fromRGB(112,72,57),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["black"]={rgb=Color3.fromRGB(14,24,48),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["blue"]={rgb=Color3.fromRGB(52,94,158),material=Enum.Material.Metal,transparency=0.0,emissive=false},
    ["bluelit"]={rgb=Color3.fromRGB(54,167,255),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["brass"]={rgb=Color3.fromRGB(217,162,84),material=Enum.Material.Metal,transparency=0.0,emissive=false},
    ["cavern"]={rgb=Color3.fromRGB(76,71,107),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["cream"]={rgb=Color3.fromRGB(243,227,226),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["cyan"]={rgb=Color3.fromRGB(33,205,232),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["darkfloor"]={rgb=Color3.fromRGB(38,56,88),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["deep"]={rgb=Color3.fromRGB(21,37,63),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["displayglass"]={rgb=Color3.fromRGB(138,219,246),material=Enum.Material.Glass,transparency=0.7607843137254902,emissive=false},
    ["glass"]={rgb=Color3.fromRGB(53,130,186),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["glasslit"]={rgb=Color3.fromRGB(121,197,229),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["grout"]={rgb=Color3.fromRGB(83,95,128),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["leaf"]={rgb=Color3.fromRGB(71,151,43),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["leafdark"]={rgb=Color3.fromRGB(40,110,64),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["leafsun"]={rgb=Color3.fromRGB(161,214,90),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["metal"]={rgb=Color3.fromRGB(99,117,152),material=Enum.Material.Metal,transparency=0.0,emissive=false},
    ["navy"]={rgb=Color3.fromRGB(35,52,87),material=Enum.Material.Metal,transparency=0.0,emissive=false},
    ["navy2"]={rgb=Color3.fromRGB(23,39,67),material=Enum.Material.Metal,transparency=0.0,emissive=false},
    ["neoncyan"]={rgb=Color3.fromRGB(22,243,255),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["neonorange"]={rgb=Color3.fromRGB(255,170,40),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["neonpurple"]={rgb=Color3.fromRGB(224,84,255),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["neonwhite"]={rgb=Color3.fromRGB(239,251,255),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["orange"]={rgb=Color3.fromRGB(255,151,27),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["paveA"]={rgb=Color3.fromRGB(169,175,201),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["paveB"]={rgb=Color3.fromRGB(193,188,207),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["paveC"]={rgb=Color3.fromRGB(150,158,190),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["purple"]={rgb=Color3.fromRGB(151,68,229),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["redneon"]={rgb=Color3.fromRGB(255,80,107),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["rock"]={rgb=Color3.fromRGB(133,144,173),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["rockdark"]={rgb=Color3.fromRGB(89,105,132),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["screen"]={rgb=Color3.fromRGB(22,101,174),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["seat"]={rgb=Color3.fromRGB(217,155,69),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["steel"]={rgb=Color3.fromRGB(139,157,181),material=Enum.Material.Metal,transparency=0.0,emissive=false},
    ["teal"]={rgb=Color3.fromRGB(47,139,140),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["violetlight"]={rgb=Color3.fromRGB(242,183,255),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["warm"]={rgb=Color3.fromRGB(255,240,182),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["warmstone"]={rgb=Color3.fromRGB(214,196,188),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["water"]={rgb=Color3.fromRGB(73,183,209),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["waterfall"]={rgb=Color3.fromRGB(43,203,239),material=Enum.Material.Glass,transparency=0.47058823529411764,emissive=false},
    ["white"]={rgb=Color3.fromRGB(248,242,240),material=Enum.Material.SmoothPlastic,transparency=0.0,emissive=false},
    ["windowblue"]={rgb=Color3.fromRGB(93,208,243),material=Enum.Material.Neon,transparency=0.0,emissive=true},
    ["windowwarm"]={rgb=Color3.fromRGB(255,204,120),material=Enum.Material.Neon,transparency=0.0,emissive=true},
}
local function vec(a) return Vector3.new(a[1],a[2],a[3]) end
local function bounds(model)
    local lo=Vector3.new(math.huge,math.huge,math.huge);local hi=-lo
    for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then
            local cf,s=p.CFrame,p.Size/2
            local r,u,b=cf.RightVector,cf.UpVector,cf.LookVector
            local e=Vector3.new(math.abs(r.X)*s.X+math.abs(u.X)*s.Y+math.abs(b.X)*s.Z,math.abs(r.Y)*s.X+math.abs(u.Y)*s.Y+math.abs(b.Y)*s.Z,math.abs(r.Z)*s.X+math.abs(u.Z)*s.Y+math.abs(b.Z)*s.Z)
            local a,c=p.Position-e,p.Position+e
            lo=Vector3.new(math.min(lo.X,a.X),math.min(lo.Y,a.Y),math.min(lo.Z,a.Z));hi=Vector3.new(math.max(hi.X,c.X),math.max(hi.Y,c.Y),math.max(hi.Z,c.Z))
        end
    end
    return (lo+hi)/2,hi-lo
end
local function close(a,b) return math.abs(a-b)<=math.max(.18,math.abs(b)*.025) end
local allowed={Model=true,Folder=true,MeshPart=true,SurfaceAppearance=true,Texture=true,Decal=true,Attachment=true}
local function meshName(p,model)
    local node=p
    while node and node~=model do
        local key=node.Name:match("^(%u+_%d%d%d%d_[%w]+)")
        if key then return key end
        node=node.Parent
    end
    return nil
end
assert(not workspace:FindFirstChild("BR_Alpha02Prepared"),"Already assembled; use a fresh copy for another assembly")
local stage=Instance.new("Folder");stage.Name="BR_Alpha02Prepared"
local sources={}
local ok,why=pcall(function()
    for id,spec in pairs(L.regions) do
        local source=assert(workspace:FindFirstChild("BR_A02_"..id),"[BR ALPHA02 IMPORT] Missing BR_A02_"..id.."; check Explorer name")
        assert(source:IsA("Model"),"Import as Model with Merge Meshes OFF: "..id)
        table.insert(sources,source)
        for _,o in ipairs(source:GetDescendants()) do assert(allowed[o.ClassName],"Forbidden instance "..o.ClassName.." in "..id) end
        local copy=assert(source:Clone(),"Clone failed");copy.Name=id;copy.Parent=stage
        local names={};local n=0
        for _,p in ipairs(copy:GetDescendants()) do
            if p:IsA("MeshPart") then
                n+=1;local key=assert(meshName(p,copy),"Missing original mesh name "..p.Name)
                assert(not names[key],"Duplicate mesh "..key);names[key]=p
                p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=id~="TERRAIN";p.RenderFidelity=Enum.RenderFidelity.Automatic
                p:SetAttribute("BR_Decoration",true);p:SetAttribute("BR_GraphicDetail",false)
                local mat=materials[key:match("_([%w]+)$")]
                if mat then
                    p.Material=mat.material;p.Transparency=mat.transparency
                    if mat.emissive or not p:FindFirstChildWhichIsA("SurfaceAppearance") then p.Color=mat.rgb end
                end
            end
        end
        assert(n==spec.count,"Wrong mesh count "..id..": "..n.." expected "..spec.count..". Reimport; do not merge meshes.")
        local center,size=bounds(copy);local expected=vec(spec.size)
        assert(size.X>0 and size.Y>0 and size.Z>0,"Invalid mesh bounds")
        local ratio=expected.X/size.X
        assert(ratio>=.01 and ratio<=100 and close(size.Y*ratio,expected.Y) and close(size.Z*ratio,expected.Z),"Wrong axes or nonuniform scale: "..id..". Reimport in studs, Y up.")
        if math.abs(ratio-1)>.001 then copy:ScaleTo(copy:GetScale()*ratio) end
        center,size=bounds(copy)
        copy:PivotTo(CFrame.new(vec(spec.center)-center)*copy:GetPivot())
        local _,final=bounds(copy);assert(close(final.X,expected.X) and close(final.Y,expected.Y) and close(final.Z,expected.Z),"Final bounds mismatch "..id)
        for name,pos in pairs(spec.marks) do
            local p=assert(names[name],"Landmark missing "..name)
            -- Position may be importer pivot; world AABB center computed from geometry part CFrame.
            assert((p.Position-vec(pos)).Magnitude<=math.max(1.5,expected.Magnitude*.008),"Wrong orientation or mesh pivot: "..name.."; inspect importer settings")
        end
        copy.ModelStreamingMode=Enum.ModelStreamingMode.Default
        print("[BR ALPHA02 IMPORT] OK",id,n)
    end
end)
if not ok then stage:Destroy();error(why) end
stage:SetAttribute("BR_Alpha02",true);stage.Parent=workspace
-- Remove only the six selected imported copies after successful validation, not original GLB files.
for _,source in ipairs(sources) do source:Destroy() end
local light=game:GetService("Lighting");light.ClockTime=15.2;light.Brightness=2.3;light.ExposureCompensation=.05;light.Ambient=Color3.fromRGB(96,111,153);light.OutdoorAmbient=Color3.fromRGB(147,158,181);light.EnvironmentDiffuseScale=.55;light.EnvironmentSpecularScale=.75;light.GlobalShadows=true
workspace.StreamingEnabled=true
print("BR_ALPHA02_MONTAGEM_OK — 6 regiões de malhas reais. Save locally, then Play. No game publication.")
