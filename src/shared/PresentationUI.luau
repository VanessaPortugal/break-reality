-- Drop-in candidate for existing shared PresentationUI API. No new remote calls.
local TweenService=game:GetService('TweenService')
local P=require(script.Parent:WaitForChild('PresentationRules'))
local U={bg=Color3.fromRGB(16,33,61),panel=Color3.fromRGB(27,48,81),edge=Color3.fromRGB(70,115,158),text=Color3.fromRGB(245,248,255),muted=Color3.fromRGB(177,197,223),cyan=Color3.fromRGB(38,201,203),amber=Color3.fromRGB(255,170,41),green=Color3.fromRGB(49,219,134),violet=Color3.fromRGB(146,84,255)}
local function grad(o,a,b)
    local g=Instance.new('UIGradient');g.Color=ColorSequence.new(a,b);g.Rotation=90;g.Parent=o;return g
end
function U.corner(o)
    local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,12);c.Parent=o
end
local function outline(o,c)
    local s=Instance.new('UIStroke');s.Color=c;s.Thickness=1.5;s.Parent=o;return s
end
function U.panelFrame(parent,name)
    local f=Instance.new('Frame');f.Name=name;f.BackgroundColor3=U.bg;f.BorderSizePixel=0;f.Parent=parent
    U.corner(f);outline(f,U.edge);grad(f,Color3.fromRGB(255,255,255),Color3.fromRGB(155,184,216));return f
end
function U.label(parent,name,value,size)
    local l=Instance.new('TextLabel');l.Name=name;l.Text=value;l.TextSize=size;l.TextColor3=U.text;l.BackgroundTransparency=1;l.TextWrapped=true;l.Font=Enum.Font.GothamMedium;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
function U.button(parent,name,value,accent)
    local b=Instance.new('TextButton');b.Name=name;b.Text=value;b.TextSize=14;b.TextColor3=accent and U.bg or U.text;b.BackgroundColor3=accent and U.amber or U.edge;b.BorderSizePixel=0;b.TextWrapped=true;b.Font=Enum.Font.GothamBold;b.Selectable=true;b.Parent=parent;U.corner(b)
    outline(b,accent and Color3.fromRGB(255,218,136) or U.edge);grad(b,Color3.new(1,1,1),Color3.fromRGB(180,195,211));return b
end
function U.place(o,x,y,w,h) o.Position=UDim2.new(x,0,0,y);o.Size=UDim2.new(w,0,0,h) end
function U.color(key) local c=P.COLORS[key];return c and Color3.fromRGB(c[1],c[2],c[3]) or U.cyan end
-- R4: original illustrated PNGs take priority. Native fallback is 3D, not the final PNG artwork.
-- Authorized uploads use the existing ART008_R3_Images registry to preserve compatibility.
local function piece(wm,class,size,cf,color,material)
    local p=Instance.new(class);p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=wm;return p
end
local function triangle(wm,a,b,c,color)
    -- Split a triangle along the altitude to the longest edge; two thin wedge prisms.
    local ab,ac,bc=b-a,c-a,c-b
    if ab:Dot(ab)>ac:Dot(ac) and ab:Dot(ab)>bc:Dot(bc) then a,c=c,a
    elseif ac:Dot(ac)>bc:Dot(bc) then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    local n=ac:Cross(ab);if n.Magnitude<.001 or bc.Magnitude<.001 then return end
    local right=n.Unit;local back=bc.Unit;local up=bc:Cross(right).Unit
    local h=math.abs(ab:Dot(up));if h<.002 then return end
    local d1,d2=math.abs(ab:Dot(back)),math.abs(ac:Dot(back))
    if d1>.002 then piece(wm,'WedgePart',Vector3.new(.025,h,d1),CFrame.fromMatrix((a+b)/2,right,up,back),color,Enum.Material.SmoothPlastic) end
    if d2>.002 then piece(wm,'WedgePart',Vector3.new(.025,h,d2),CFrame.fromMatrix((a+c)/2,-right,up,-back),color,Enum.Material.SmoothPlastic) end
end
local function crystal(wm,cf,r,h,color,asym)
    local top=cf:PointToWorldSpace(Vector3.new(asym*r,h,0));local bottom=cf:PointToWorldSpace(Vector3.new(-asym*r,-h*.85,0))
    local belt={};for j=1,5 do local a=(j-1)*math.pi*2/5;belt[j]=cf:PointToWorldSpace(Vector3.new(math.cos(a)*r,0,math.sin(a)*r)) end
    local shades={.28,.05,.36,.12,.48}
    for j=1,5 do local k=j%5+1;local light=color:Lerp(Color3.new(1,1,1),shades[j]);local dark=color:Lerp(Color3.fromRGB(12,23,48),shades[k]);triangle(wm,top,belt[j],belt[k],light);triangle(wm,bottom,belt[k],belt[j],dark) end
    -- Thin highlights on two upper edges; do not simulate lighting inside the viewport.
    for j=1,2 do local b=belt[j];local v=b-top;piece(wm,'Part',Vector3.new(.025,.025,v.Magnitude),CFrame.lookAt((b+top)/2,b),color:Lerp(Color3.new(1,1,1),.65),Enum.Material.SmoothPlastic) end
end
local function orbit(wm,center,rx,rz,tilt,color)
    local cf=CFrame.new(center)*CFrame.Angles(tilt,0,.14)
    for j=0,11 do local a=j*math.pi/6;local b=(j+1)*math.pi/6
        local x=cf:PointToWorldSpace(Vector3.new(rx*math.cos(a),0,rz*math.sin(a)))
        local y=cf:PointToWorldSpace(Vector3.new(rx*math.cos(b),0,rz*math.sin(b)))
        piece(wm,'Part',Vector3.new(.075,.075,(x-y).Magnitude+.015),CFrame.lookAt((x+y)/2,y),color,Enum.Material.SmoothPlastic)
    end
end
local function gem(parent,key)
    local v=Instance.new('ViewportFrame');v.BackgroundTransparency=1;v.Size=UDim2.fromScale(1,1);v.LightColor=Color3.new(1,1,1);v.Ambient=Color3.fromRGB(140,150,190);v.LightDirection=Vector3.new(-1,-1,-1);v.Parent=parent
    local camera=Instance.new('Camera');camera.CFrame=CFrame.lookAt(Vector3.new(4,2,8),Vector3.zero);camera.FieldOfView=35;camera.Parent=v;v.CurrentCamera=camera
    local wm=Instance.new('WorldModel');wm.Parent=v
    local ids=P.components(key) or {};if #ids==0 then return end
    -- Optional artist-imported 3D assets: exact recipe key, normalized in Studio, no IDs invented here.
    local registry=script.Parent:FindFirstChild('ART008_R4_IconModels');local template=registry and registry:FindFirstChild(key)
    if template and template:IsA('Model') and template:FindFirstChildWhichIsA('BasePart',true) then
        local copy=template:Clone();if copy then
            for _,o in ipairs(copy:GetDescendants()) do
                if o:IsA('LuaSourceContainer') or o:IsA('Sound') or o:IsA('ProximityPrompt') then o:Destroy()
                elseif o:IsA('BasePart') then o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false end
            end
            copy.Parent=wm;local bounds,size=copy:GetBoundingBox();local span=math.max(size.X,size.Y,size.Z)
            if span>.001 then copy:PivotTo(CFrame.new(-bounds.Position)*copy:GetPivot());camera.CFrame=CFrame.lookAt(Vector3.new(.5,.25,1).Unit*span*2.15,Vector3.zero);return end
            copy:Destroy()
        end
    end
    local count=#ids
    for i,id in ipairs(ids) do
        local offset=(i-(count+1)/2)*1.45;local scale=count==1 and 1 or .66;local cf=CFrame.new(offset,0,0)*CFrame.Angles(.12,math.rad(25),id=='Elasticity' and -.36 or .12);local color=U.color(id)
        if id=='Elasticity' then crystal(wm,cf,.85*scale,1.13*scale,color,.32)
        elseif id=='Antigravity' then crystal(wm,cf,.71*scale,1.30*scale,color,0);orbit(wm,Vector3.new(offset,-.06,0),1.17*scale,.86*scale,.24,color:Lerp(Color3.new(1,1,1),.36))
        else crystal(wm,cf*CFrame.new(.24*scale,.48*scale,0),.52*scale,.66*scale,color,.28);crystal(wm,cf*CFrame.new(-.17*scale,-.50*scale,0),.57*scale,.72*scale,color,.28) end
    end
end
function U.icon(parent,key)
    local f=Instance.new('Frame');f.Name='PropertyIcon';f.BackgroundTransparency=1;f.Parent=parent
    local registry=script.Parent:FindFirstChild('ART008_R3_Images');local asset=registry and registry:FindFirstChild(key)
    if asset and asset:IsA('StringValue') and string.match(asset.Value,'^rbxassetid://%d+$') then
        local im=Instance.new('ImageLabel');im.BackgroundTransparency=1;im.Size=UDim2.fromScale(1,1);im.ScaleType=Enum.ScaleType.Fit;im.Image=asset.Value;im.Parent=f
    else
        local missing=Instance.new("TextLabel");missing.Name="R4Missing";missing.Size=UDim2.fromScale(1,1);missing.BackgroundTransparency=1;missing.Text="R4\npendente";missing.TextScaled=true;missing.TextColor3=U.muted;missing.Parent=f
    end
    return f
end
local transitions=setmetatable({},{__mode='k'})
function U.animate(object,reduced)
    local prev=transitions[object];if prev then prev:Cancel();transitions[object]=nil end
    if reduced then object.BackgroundTransparency=0;return end
    object.BackgroundTransparency=.25;local tween=TweenService:Create(object,TweenInfo.new(.16),{BackgroundTransparency=0});transitions[object]=tween;tween:Play()
end
return table.freeze(U)
