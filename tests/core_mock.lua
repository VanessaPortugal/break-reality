table.freeze=function(t) return t end
math.clamp=function(x,a,b) return math.max(a,math.min(b,x)) end
local original=require
require=function(name)
    local path=string.match(name,"^%.%./(.+)$")
    if path then return assert(loadfile(path..".luau"))() end
    return original(name)
end
local f=assert(io.open("tests/core_native.luau")); local s=f:read("*a"); f:close()
s=s:gsub(":any",""):gsub(":boolean",""):gsub(":string",""):gsub(":number","")
assert(load(s))()
