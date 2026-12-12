-- Native ART003 widgets, no image IDs or custom fonts.
local TweenService=game:GetService("TweenService")
local P=require(script.Parent:WaitForChild("PresentationRules"))
local U={}
U.bg=Color3.fromRGB(21,25,34)
U.panel=Color3.fromRGB(32,38,49)
U.edge=Color3.fromRGB(52,61,73)
U.text=Color3.fromRGB(242,245,248)
U.muted=Color3.fromRGB(183,190,199)
U.cyan=Color3.fromRGB(0,229,255)
U.amber=Color3.fromRGB(255,176,32)
U.green=Color3.fromRGB(49,219,134)
U.violet=Color3.fromRGB(146,84,255)
function U.corner(o)
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=o
end
function U.panelFrame(parent,name)
    local f=Instance.new("Frame"); f.Name=name; f.BackgroundColor3=U.bg; f.BorderSizePixel=0; f.Parent=parent
    U.corner(f)
    local s=Instance.new("UIStroke"); s.Color=U.edge; s.Thickness=1; s.Parent=f
    return f
end
function U.label(parent,name,value,size)
    local l=Instance.new("TextLabel"); l.Name=name; l.Text=value; l.TextSize=size
    l.TextColor3=U.text; l.BackgroundTransparency=1; l.TextWrapped=true
    l.Font=Enum.Font.GothamMedium; l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=parent
    return l
end
function U.button(parent,name,value,accent)
    local b=Instance.new("TextButton"); b.Name=name; b.Text=value; b.TextSize=14
    b.TextColor3=accent and U.bg or U.text; b.BackgroundColor3=accent and U.cyan or U.edge
    b.BorderSizePixel=0; b.TextWrapped=true; b.Font=Enum.Font.GothamBold; b.Selectable=true
    b.Parent=parent; U.corner(b); return b
end
function U.place(o,x,y,w,h)
    o.Position=UDim2.new(x,0,0,y); o.Size=UDim2.new(w,0,0,h)
end
function U.color(key)
    local c=P.COLORS[key]
    return c and Color3.fromRGB(c[1],c[2],c[3]) or U.cyan
end
local function line(parent,x1,y1,x2,y2,color)
    local dx,dy=x2-x1,y2-y1
    local f=Instance.new("Frame"); f.BorderSizePixel=0; f.BackgroundColor3=color
    f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromScale((x1+x2)/2,(y1+y2)/2)
    f.Size=UDim2.new(math.sqrt(dx*dx+dy*dy),0,0,2); f.Rotation=math.deg(math.atan2(dy,dx)); f.Parent=parent
end
local points={
    Elasticity={{.18,.18},{.82,.18},{.18,.39},{.82,.61},{.18,.82},{.82,.82}},
    Antigravity={{.5,.08},{.88,.5},{.5,.92},{.12,.5},{.5,.08}},
    Propulsion={{.15,.2},{.85,.5},{.15,.8},{.34,.5},{.15,.2}},
}
function U.icon(parent,key)
    local f=Instance.new("Frame"); f.Name="PropertyIcon"; f.BackgroundTransparency=1; f.Parent=parent
    local components=P.components(key) or {}
    for i,id in ipairs(components) do
        local cell=Instance.new("Frame"); cell.BackgroundTransparency=1; cell.Parent=f
        cell.Size=UDim2.fromScale(1/#components,1); cell.Position=UDim2.fromScale((i-1)/#components,0)
        local aspect=Instance.new("UIAspectRatioConstraint"); aspect.AspectRatio=1; aspect.Parent=cell
        local path=points[id]
        for j=1,#path-1 do line(cell,path[j][1],path[j][2],path[j+1][1],path[j+1][2],U.color(id)) end
        if id=="Antigravity" then line(cell,.08,.65,.92,.35,U.color(id)) end
    end
    return f
end
local transitions=setmetatable({},{__mode="k"})
function U.animate(object,reduced)
    local previous=transitions[object]
    if previous then previous:Cancel(); transitions[object]=nil end
    if reduced then object.BackgroundTransparency=0; return end
    object.BackgroundTransparency=.25
    local tween=TweenService:Create(object,TweenInfo.new(.16),{BackgroundTransparency=0})
    transitions[object]=tween
    tween:Play()
end
return table.freeze(U)
