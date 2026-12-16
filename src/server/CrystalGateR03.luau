-- Pure per-user/per-point cooldown gate. Server RNG, tokens and monotonic clock only.
-- No client visibility state can authorize a collection.
local G={}
local function token(x) return type(x)=="string" and #x>0 and #x<=96 and x:match("^[%w_:%-]+$")~=nil end
local function finite(n) return type(n)=="number" and n==n and n>=0 and n<9007199254740991 end
function G.new(points)
    assert(type(points)=="table","Missing point registry")
    local approved={};local n=0
    for id,species in pairs(points) do
        assert(token(id) and (species==true or token(species)),"Bad point registry")
        approved[id]=species;n=n+1
    end
    assert(n>=4 and n<=128,"Need four distinct verified points; upper bound 128")
    local cooldowns={};local users=0
    local C={}
    function C.collect(user,point,now,event,roll,delay,grant)
        if not token(user) or not approved[point] or not finite(now) or not token(event) or not finite(roll) or roll>=1 or not finite(delay) or delay%1~=0 or delay<60 or delay>120 or type(grant)~="function" then return false end
        local u=cooldowns[user]
        if not u and users>=512 then return false end
        if u and now<(u[point] or 0) then return false end
        -- The domain deduplicates tokens and enforces the 20-drop session cap.
        local ok,rarity=grant(point,event,roll,approved[point]~=true and approved[point] or nil)
        if not ok then return false end
        if not u then u={};cooldowns[user]=u;users=users+1 end
        u[point]=now+delay
        return true,rarity,u[point]
    end
    function C.view(user)
        local result={};for k,v in pairs(cooldowns[user] or {}) do result[k]=v end;return result
    end
    return C
end
return G
