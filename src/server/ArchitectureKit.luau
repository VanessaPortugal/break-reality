-- Original procedural ART002 kit. Local pivot = center of base; front = -Z.
-- Descriptors only; collision is never inferred from visual assets.
local K={}
local function p(x,y,z,sx,sy,sz,material,color,detail,shape,rx,ry,rz)
    return {x=x,y=y,z=z,sx=sx,sy=sy,sz=sz,material=material,color=color,detail=detail==true,
        shape=shape or "Block",rx=rx or 0,ry=ry or 0,rz=rz or 0}
end
K.PALETTE=table.freeze({Graphite="#151922",Titanium="#343D49",Concrete="#B7BEC7",Cyan="#00E5FF",Amber="#FFB020",Violet="#9254FF",Green="#31DB86",Orange="#FF8B35",Glass="#507B96",White="#E7EFFA"})
local function panel(x,y,z,sx,sy,sz) return p(x,y,z,sx,sy,sz,"Metal","Titanium") end
local function concrete(x,y,z,sx,sy,sz) return p(x,y,z,sx,sy,sz,"Concrete","Concrete") end
local function glow(x,y,z,sx,sy,sz,color) return p(x,y,z,sx,sy,sz,"Neon",color or "Cyan",true) end
local function glass(x,y,z,sx,sy,sz) return p(x,y,z,sx,sy,sz,"Glass","Glass",true) end
local function frame(width,height,depth,color)
    return {panel(-width/2+1,height/2,0,2,height,depth),panel(width/2-1,height/2,0,2,height,depth),
        panel(0,height-1,0,width-4,2,depth),
        glow(-width/2+1,height/2,-depth/2+0.05,0.18,height-2,0.08,color),
        glow(width/2-1,height/2,-depth/2+0.05,0.18,height-2,0.08,color)}
end
local function machine(width,height,depth,mode)
    local list={panel(0,0.5,0,width,1,depth),panel(0,height-0.65,0,width,0.7,depth-1),
        panel(-width/2+0.65,height/2,0,1.3,height-1,depth-1),
        panel(width/2-0.65,height/2,0,1.3,height-1,depth-1),
        glow(0,0.65,-depth/2+0.03,width-1,0.16,0.05,"Amber"),
        glass(0,height-1.15,-0.5,width-3,1,depth-2)}
    local count=mode==3 and 3 or (mode==2 and 2 or 1)
    for i=1,count do
        local x=(i-(count+1)/2)*2.7
        table.insert(list,panel(x,1.4,0,2.3,0.8,2.3))
        table.insert(list,glow(x,1.85,0,1.8,0.1,1.8,i==3 and "Violet" or "Cyan"))
    end
    return list
end
local builders={}
builders["BR-ARC-001"]=function() return {concrete(0,0.5,0,16,1,16)} end
builders["BR-ARC-002"]=function() return {concrete(0,6,0,16,12,1)} end
builders["BR-ARC-003"]=function() return {concrete(-7,6,0,2,12,1),concrete(7,6,0,2,12,1),concrete(0,1,0,12,2,1),concrete(0,11,0,12,2,1),glass(0,6,0,12,8,0.35)} end
builders["BR-ARC-004"]=function() return {concrete(-6,6,0,4,12,1),concrete(6,6,0,4,12,1),concrete(0,11,0,8,2,1)} end
builders["BR-ARC-005"]=function() return {concrete(0,6,0,2,12,2),glow(0,1,-0.98,1.8,0.25,0.04),glow(0,11,-0.98,1.8,0.25,0.04)} end
builders["BR-ARC-006"]=function() return {concrete(0,0.5,0,16,1,16)} end
builders["BR-ARC-007"]=function() return {panel(-2,5,0,4,10,1),panel(2,5,0,4,10,1),glow(-0.3,7,-0.48,0.12,1,0.02),glow(0.3,7,-0.48,0.12,1,0.02)} end
builders["BR-ARC-008"]=function() return {p(0,2,0,8,4,16,"Concrete","Concrete",false,"Wedge")} end
builders["BR-ARC-009"]=function()
    local list={}
    for i=1,12 do table.insert(list,concrete(0,i*0.25,-6+i-0.5,8,i*0.5,1)) end
    return list
end
builders["BR-ARC-010"]=function()
    return {panel(-7.75,1.5,0,0.5,3,0.5),panel(0,1.5,0,0.5,3,0.5),panel(7.75,1.5,0,0.5,3,0.5),
        panel(0,2.8,0,16,0.4,0.6),panel(0,1.4,0,16,0.3,0.4)}
end
builders["BR-ARC-011"]=function() return {panel(0,0.5,0,16,1,8)} end
builders["BR-ARC-012"]=function() return {panel(0,0.45,0,8,0.9,2),glow(0,0.975,0,7.5,0.05,1.5)} end
builders["BR-ARC-013"]=function() return {p(0,1.5,0,6,3,0.2,"SmoothPlastic","Titanium")} end
builders["BR-ARC-014"]=function() return {p(0,0.025,0,16,0.05,1,"SmoothPlastic","Cyan",true)} end
builders["BR-MCH-001"]=function() return machine(8,5,6,1) end
builders["BR-MCH-002"]=function() return machine(10,5,6,2) end
builders["BR-MCH-003"]=function() return machine(12,6,7,3) end
builders["BR-MCH-004"]=function()
    local list={panel(0,0.4,0,4,0.8,4),panel(0,8.6,0,4,0.8,4),glass(0,4.5,0,3.2,7.4,3.2),glow(0,1,0,2.8,0.1,2.8,"Violet")}
    for _,x in ipairs({-1.7,1.7}) do for _,z in ipairs({-1.7,1.7}) do table.insert(list,panel(x,4.5,z,0.5,8,0.5)) end end
    return list
end
builders["BR-MCH-005"]=function() return frame(12,14,4,"Cyan") end
builders["BR-MCH-006"]=function()
    local list={panel(0,0.5,0,16,1,16),p(0,10,0,5,5,5,"Neon","Violet",false,"Block",45,45,0),
        p(0,10,0,3,10,3,"Neon","Violet",true,"Block",0,45,25)}
    for _,x in ipairs({-6,6}) do for _,z in ipairs({-6,6}) do table.insert(list,panel(x,10,z,1.5,19,1.5)) end end
    for i=0,7 do
        local a=i*math.pi/4
        table.insert(list,p(6*math.cos(a),19,6*math.sin(a),4.7,2,1.3,"Metal","Titanium",false,"Block",0,90-math.deg(a),0))
        table.insert(list,p(6*math.cos(a),17.85,6*math.sin(a),4.5,0.2,0.9,"Neon","Violet",true,"Block",0,90-math.deg(a),0))
    end
    return list
end
builders["BR-INT-001"]=function()
    return {panel(0,0.45,0,8,0.9,8),p(0,0.95,-3.7,7.5,0.1,0.3,"Neon","Cyan"),p(0,0.95,3.7,7.5,0.1,0.3,"Neon","Cyan"),
        p(-3.7,0.95,0,0.3,0.1,7.5,"Neon","Cyan"),p(3.7,0.95,0,0.3,0.1,7.5,"Neon","Cyan")}
end
builders["BR-INT-004"]=function() return {panel(0,0.35,0,6,0.7,3),panel(0,1.5,0,3,2.3,2),p(0,2.56,0,5.5,0.25,2.8,"Metal","Titanium",false,"Block",-12),glow(0,2.86,-0.4,4.5,0.1,1.5)} end
builders["BR-INT-006"]=function(color) return {p(0,1.5,0,1,2.2,1,"Neon",color or "Violet",false,"Block",0,45,10)} end
builders["BR-INT-007"]=function() return {p(0,2,0,4,4,4,"SmoothPlastic","Concrete")} end
builders["BR-INT-008"]=function() return {p(0,2,0,4,4,4,"SmoothPlastic","Concrete",false,"Ball")} end
builders["BR-INT-009"]=function() return {p(0,2,0,4,4,4,"SmoothPlastic","Concrete",false,"Cylinder",0,0,90)} end
-- Nominal XYZ envelopes from manifest.json, not the concept boards.
K.DIMENSIONS=table.freeze({
    ["BR-ARC-001"]={16,1,16},["BR-ARC-002"]={16,12,1},["BR-ARC-003"]={16,12,1},["BR-ARC-004"]={16,12,1},["BR-ARC-005"]={2,12,2},
    ["BR-ARC-006"]={16,1,16},["BR-ARC-007"]={8,10,1},["BR-ARC-008"]={8,4,16},["BR-ARC-009"]={8,6,12},["BR-ARC-010"]={16,3,1},
    ["BR-ARC-011"]={16,1,8},["BR-ARC-012"]={8,1,2},["BR-ARC-013"]={6,3,0.2},["BR-ARC-014"]={16,0.05,1},
    ["BR-MCH-001"]={8,5,6},["BR-MCH-002"]={10,5,6},["BR-MCH-003"]={12,6,7},["BR-MCH-004"]={4,9,4},["BR-MCH-005"]={12,14,4},["BR-MCH-006"]={16,20,16},
    ["BR-INT-001"]={8,1,8},["BR-INT-004"]={6,3,3},["BR-INT-006"]={2,3,2},["BR-INT-007"]={4,4,4},["BR-INT-008"]={4,4,4},["BR-INT-009"]={4,4,4},
})
K.LIMITS=table.freeze({
    ["BR-ARC-001"]=5,["BR-ARC-002"]=3,["BR-ARC-003"]=5,["BR-ARC-004"]=3,["BR-ARC-005"]=3,["BR-ARC-006"]=1,["BR-ARC-007"]=4,
    ["BR-ARC-008"]=3,["BR-ARC-009"]=12,["BR-ARC-010"]=7,["BR-ARC-011"]=1,["BR-ARC-012"]=2,["BR-ARC-013"]=1,["BR-ARC-014"]=1,
    ["BR-MCH-001"]=12,["BR-MCH-002"]=14,["BR-MCH-003"]=18,["BR-MCH-004"]=12,["BR-MCH-005"]=12,["BR-MCH-006"]=24,
    ["BR-INT-001"]=6,["BR-INT-004"]=5,["BR-INT-006"]=4,["BR-INT-007"]=1,["BR-INT-008"]=1,["BR-INT-009"]=1,
})
function K.build(id,color)
    local builder=assert(builders[id],"unknown ART002 asset")
    local parts=builder(color)
    assert(#parts<=K.LIMITS[id],"asset exceeds part budget")
    return parts
end
return table.freeze(K)
