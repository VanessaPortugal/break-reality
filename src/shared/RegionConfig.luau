-- ART008 integration envelope only. Active gameplay coordinates remain WorldConfig P09A.
local R={}
R.VERSION=1
R.TARGET_HALF=768
R.LOAD_MARGIN=160
R.UNLOAD_MARGIN=240
R.IDLE_SECONDS=30
R.MAX_REGION_PARTS=400
R.MAX_MOUNTED_PARTS=800
R.MAX_DESCENDANTS=1500
R.MAX_LIGHTS=16
R.EXTRA_REGIONS=table.freeze({})
-- No ART008 placements until the approved technical manifest arrives.
R.PACKAGES=table.freeze({})
function R.finite(n) return type(n)=="number" and n==n and n>-math.huge and n<math.huge end
function R.distance(x,z,region)
    if not R.finite(x) or not R.finite(z) then return math.huge end
    local dx=math.max(0,math.abs(x-region.x)-region.width/2)
    local dz=math.max(0,math.abs(z-region.z)-region.depth/2)
    return math.sqrt(dx*dx+dz*dz)
end
function R.regions(config)
    local out={}
    for id,z in pairs(config.ZONES) do
        out[id]={x=z.x,z=z.z,width=z.width,depth=z.depth,floor=z.floor}
    end
    for id,z in pairs(R.EXTRA_REGIONS) do
        assert(type(id)=="string" and not out[id] and R.finite(z.x) and R.finite(z.z) and R.finite(z.width) and R.finite(z.depth) and R.finite(z.floor),"invalid new region")
        assert(z.width>0 and z.depth>0 and math.abs(z.x)+z.width/2<=R.TARGET_HALF and math.abs(z.z)+z.depth/2<=R.TARGET_HALF,"region exceeds planned envelope")
        out[id]={x=z.x,z=z.z,width=z.width,depth=z.depth,floor=z.floor}
    end
    return out
end
function R.valid(p,regions)
    if type(p)~="table" or type(p.id)~="string" or not string.match(p.id,"^[%w_-]+$") or #p.id>64
        or type(p.template)~="string" or not string.match(p.template,"^[%w_-]+$") or #p.template>64
        or type(p.region)~="string" or not regions[p.region] then return false end
    if not R.finite(p.x) or not R.finite(p.y) or not R.finite(p.z) or not R.finite(p.yaw)
        or math.abs(p.x)>R.TARGET_HALF or math.abs(p.z)>R.TARGET_HALF or math.abs(p.y)>512 or math.abs(p.yaw)>360
        or not R.finite(p.maxParts) or p.maxParts%1~=0 or p.maxParts<1 or p.maxParts>R.MAX_REGION_PARTS then return false end
    return R.distance(p.x,p.z,regions[p.region])==0
end
function R.shouldUnload(distance,idle)
    return distance>R.UNLOAD_MARGIN and idle>=R.IDLE_SECONDS
end
return table.freeze(R)
