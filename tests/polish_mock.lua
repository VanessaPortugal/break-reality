table.freeze=function(t) return t end
math.clamp=math.clamp or function(x,a,b) return math.max(a,math.min(b,x)) end
local original=require
require=function(name)
    if name=="../src/shared/ControlConfig" then return assert(loadfile("src/shared/ControlConfig.luau"))() end
    if name=="../src/server/SecurityRules" then return assert(loadfile("src/server/SecurityRules.luau"))() end
    return original(name)
end
local f=assert(io.open("tests/polish_native.luau")); local s=f:read("*a"); f:close()
s=s:gsub(":any",""):gsub(":boolean",""):gsub(":string",""):gsub("n%+=1","n=n+1")
assert(load(s))()
