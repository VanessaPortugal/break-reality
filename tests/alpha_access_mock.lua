table.freeze=function(t) return t end
local original=require
require=function(path)
    if path=="../src/server/AlphaAccess" then return assert(loadfile("src/server/AlphaAccess.luau"))() end
    return original(path)
end
local f=assert(io.open("tests/alpha_access_native.luau")); local s=f:read("*a"); f:close()
s=s:gsub(":any",""):gsub(":boolean",""):gsub(":string",""):gsub("n%+=1","n=n+1")
assert(load(s))()
