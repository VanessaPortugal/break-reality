-- ART008 R5 subset: native geometry approximations based on the supplied model generator.
-- Exact mesh templates are optional, local, approved imports. Never execute the isolated installer.
local Storage=game:GetService("ServerStorage")
local Lighting=game:GetService("Lighting")
local Region=require(script.Parent:WaitForChild("RegionService"))
local A={}
local colors={navy={35,52,87},navy2={23,39,67},metal={99,117,152},steel={139,157,181},white={248,242,240},cream={239,230,211},cyan={22,243,255},orange={255,170,40},purple={224,84,255},blue={54,167,255},red={255,80,107},screen={22,101,174},glass={138,219,246},water={73,183,209}}
-- ID, pivot (studs), yaw, scale, original GLB bounds size and centre. Selected from R5;
-- fountain, towers and lab consoles relocated/rescaled to preserve P09 lanes and spawn.
local specs={
 {"R5_FOUNTAIN",-21,12.03,-189,0,.42,{33.94,5.263,33.94},{0,2.631,0}},
 {"R5_TOWER1",62,12,-122,0,.85,{35,65.45,31},{0,32.725,0}},
 {"R5_TOWER2",-65,12,-123,0,.85,{32,82.45,27},{0,41.225,0}},
 {"R5_LAB_PIPE",-36,29,-28,90,.8,{16.3,10.1,2.3},{0,5.05,0}},
 {"R5_LAB_PIPE",36,29,28,90,.8,{16.3,10.1,2.3},{0,5.05,0}},
 {"R5_LAB_CONSOLE",-46,16,0,90,.65,{9,6.85,4.785},{0,3.425,-.0425}},
 {"R5_LAB_CONSOLE",46,16,0,-90,.65,{9,6.85,4.785},{0,3.425,-.0425}},
 {"R5_ARENA_BLUE",-192,16,32,90,.86,{14,12,2.01},{0,6,-.205}},
 {"R5_ARENA_RED",-128,16,32,-90,.86,{14,12,2.01},{0,6,-.205}},
}
local function vec(t) return Vector3.new(t[1],t[2],t[3]) end
local function tint(key) local c=colors[key]; return Color3.fromRGB(c[1],c[2],c[3]) end
local function native(m,s)
    local id,scale=s[1],s[6]
    local base=CFrame.new(s[2],s[3],s[4])*CFrame.Angles(0,math.rad(s[5]),0)
    local n=0
    local function piece(size,cf,key,mat,shape)
        local p=Instance.new("Part"); p.Name=id.."_Native"; p.Size=size*scale
        p.CFrame=base*CFrame.new(cf.Position*scale)*cf.Rotation
        p.Color=tint(key); p.Material=Enum.Material[mat or "Metal"]
        if shape then p.Shape=Enum.PartType[shape] end
        p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
        p:SetAttribute("BR_Decoration",true);p:SetAttribute("BR_GraphicDetail",false);p.Parent=m;n+=1
        return p
    end
    local function box(x,y,z,sx,sy,sz,k,mat) return piece(Vector3.new(sx,sy,sz),CFrame.new(x,y,z),k,mat) end
    local function bar(a,b,w,h,k,mat)
        a=vec(a);b=vec(b);local direction=(b-a).Unit;local up=math.abs(direction.Y)>.98 and Vector3.zAxis or Vector3.yAxis
        return piece(Vector3.new(w,h,(a-b).Magnitude),CFrame.lookAt((a+b)/2,b,up),k,mat)
    end
    local function ring(r,y,w,h,k,mat,segments)
        for i=0,segments-1 do
            local a=i*2*math.pi/segments;local b=(i+1)*2*math.pi/segments
            bar({r*math.cos(a),y,r*math.sin(a)},{r*math.cos(b),y,r*math.sin(b)},w,h,k,mat)
        end
    end
    if id=="R5_FOUNTAIN" then
        -- R5 crown radius 16.5 and two emissive bands; simplified native segments.
        ring(15.8,.35,1.5,.7,"navy","Metal",16)
        ring(16.8,.8,.34,.23,"orange","Neon",16)
        ring(15.3,.85,.28,.23,"cyan","Neon",16)
        for i=0,5 do
            local a=i*math.pi/3;local x,z=math.cos(a),math.sin(a)
            bar({x*15.8,1.1,z*15.8},{x*13,4.2,z*13},.18,.18,"water","Glass")
            bar({x*13,4.2,z*13},{x*11.5,1.1,z*11.5},.18,.18,"water","Glass")
        end
    elseif id=="R5_TOWER1" or id=="R5_TOWER2" then
        local w,d,h,k=32,28,55,"orange";if id=="R5_TOWER2" then w,d,h,k=29,24,72,"cyan" end
        box(0,.7,0,w+3,1.4,d+3,"cream")
        for i=0,2 do
            local ww,dd,hh=w-i*4,d-i*3,h/3-.75;local yy=1.4+i*h/3
            box(0,yy+hh/2,0,ww,hh,dd,"navy")
            box(0,yy+hh,0,ww+1.4,1.05,dd+1.4,"white")
            box(0,yy+hh-.68,0,ww+1.6,.2,dd+1.6,k,"Neon")
            for j=-1,1 do
                box(j*ww/3,yy+hh/2,-dd/2-.1,ww/5,hh*.7,.22,"screen","Glass")
                box(j*ww/3,yy+hh*.84,-dd/2-.25,ww/5,.13,.14,"blue","Neon")
            end
        end
        box(0,h+4,0,2,8,2,"steel");box(0,h+8,0,.7,3,.7,k,"Neon")
    elseif id=="R5_LAB_PIPE" then
        local p={{-7,0,0},{-7,7,0},{-5,9,0},{5,9,0},{7,7,0},{7,0,0}}
        for i=1,#p-1 do
            bar(p[i],p[i+1],1.7,1.7,"metal")
            local a,b=p[i],p[i+1];bar({a[1],a[2],-.9},{b[1],b[2],-.9},.18,.18,"cyan","Neon")
        end
        for _,x in ipairs({-7,7}) do for _,y in ipairs({1.5,5.5}) do box(x,y,0,2.3,.42,2.3,"orange") end end
    elseif id=="R5_LAB_CONSOLE" then
        box(0,.55,0,9,1.1,4.5,"navy");box(0,2,0,7.8,2.7,3.8,"metal");box(0,3.65,0,8.6,.55,4.7,"navy")
        box(0,3.55,-2.36,8,.16,.15,"cyan","Neon");box(0,5.25,.7,7,3.2,.55,"navy2");box(0,5.25,.34,6.5,2.7,.14,"screen","Glass")
        for _,x in ipairs({-2.7,2.7}) do box(x,4.05,-1,.9,.4,1.1,x<0 and "orange" or "cyan","Neon") end
        for i=0,5 do box(.9+i*.32,4.8+i%3*.18,.2,.12,.65+i%3*.18,.08,"cyan","Neon") end
    else
        local hue=id=="R5_ARENA_RED" and "red" or "blue"
        local p={{-6,0,0},{-6,8,0},{-3.5,11,0},{3.5,11,0},{6,8,0},{6,0,0}}
        for i=1,#p-1 do local a,b=p[i],p[i+1];bar(a,b,1.6,2,"metal");bar({a[1],a[2],-1.05},{b[1],b[2],-1.05},.32,.25,hue,"Neon") end
    end
    return n
end
local function imported(folder,s,limit)
    local template=folder and folder:FindFirstChild(s[1]);if not template then return nil end
    local clone,count=Region.cloneVisual(template,math.min(120,limit));if not clone then return nil end
    local ok=pcall(function()
        local cf,size=clone:GetBoundingBox();local expected=vec(s[7]);local ratios={size.X/expected.X,size.Y/expected.Y,size.Z/expected.Z}
        for _,ratio in ipairs(ratios) do assert(math.abs(ratio-1)<.12,"R5 import scale/orientation") end
        clone:ScaleTo(clone:GetScale()*s[6]);cf,size=clone:GetBoundingBox()
        local dest=CFrame.new(s[2],s[3],s[4])*CFrame.Angles(0,math.rad(s[5]),0)*CFrame.new(vec(s[8])*s[6])
        clone:PivotTo(dest*cf:ToObjectSpace(clone:GetPivot()))
    end)
    if not ok then clone:Destroy();return nil end
    return clone,count
end
function A.build(world)
    local root=Instance.new("Folder");root.Name="ART008_Alpha01";root.Parent=world
    local folder=Storage:FindFirstChild("ART008_AlphaModels")
    local baseline=world:FindFirstChild("SectorZero")
    local budget=math.min(280,800-70-(baseline and baseline:GetAttribute("BR_StaticParts") or 430))
    local total,meshes=0,0
    for i,s in ipairs(specs) do
        local model,count=imported(folder,s,budget-total)
        if model then meshes+=1 else model=Instance.new("Model");count=native(model,s) end
        if total+count<=budget then
            model.Name=s[1].."_"..i;model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic;model.Parent=root;total+=count
        else model:Destroy() end
    end
    root:SetAttribute("BR_NativeOrMeshParts",total);root:SetAttribute("BR_ImportedPlacements",meshes)
    -- R5 illumination, no second competing global post-processing stack.
    Lighting.ClockTime=15.2;Lighting.Brightness=2.3;Lighting.ExposureCompensation=.05
    Lighting.Ambient=Color3.fromRGB(96,111,153);Lighting.OutdoorAmbient=Color3.fromRGB(147,158,181)
    Lighting.EnvironmentDiffuseScale=.55;Lighting.EnvironmentSpecularScale=.75
    local a=Lighting:FindFirstChild("BR_SectorAtmosphere")
    if a and a:IsA("Atmosphere") then a.Color=Color3.fromRGB(198,222,255);a.Decay=Color3.fromRGB(111,141,189);a.Density=.18;a.Haze=.65 end
    print("[BR Alpha01] art parts",total,"imported placements",meshes)
end
return table.freeze(A)
