-- Conservative motion policy: horizontal only, latency allowance and no punitive bans.
local R={}
function R.finite(n) return type(n)=="number" and n==n and n>-math.huge and n<math.huge end
function R.motion(dx,dz,dt,walk,exempt)
    if not R.finite(dx) or not R.finite(dz) or not R.finite(dt) or not R.finite(walk) or dt<=0 then return false end
    if exempt or dt>1.5 then return true end
    local limit=math.clamp(walk,16,32)*dt+12
    return dx*dx+dz*dz<=limit*limit
end
-- Rolling travel credit prevents repeatedly exploiting the latency allowance.
function R.travel(dx,dz,dt,walk,credit)
    if not R.vector(dx,0,dz) or not R.finite(dt) or dt<=0 or not R.finite(walk) or not R.finite(credit) then return false,0 end
    if dt>1.5 then return true,12 end
    local available=math.min(24,math.max(0,credit)+math.clamp(walk,16,32)*dt)
    local distance=math.sqrt(dx*dx+dz*dz)
    return distance<=available,math.max(0,available-distance)
end
-- Fast upward displacement only; downward free fall is not cheating.
function R.vertical(dy,dt)
    if not R.finite(dy) or not R.finite(dt) or dt<=0 then return false end
    return dt>1.5 or dy<=75*dt+12
end
function R.distance(n,limit)
    return R.finite(n) and R.finite(limit) and n>=0 and n<=limit
end
function R.vector(x,y,z) return R.finite(x) and R.finite(y) and R.finite(z) end
return table.freeze(R)
