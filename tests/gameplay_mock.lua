table.freeze=function(t) return t end
local original=require
require=function(name)
    if name=="../src/shared/ControlConfig" then return assert(loadfile("src/shared/ControlConfig.luau"))() end
    return original(name)
end
local f=assert(io.open("tests/gameplay_native.luau")); local s=f:read("*a"); f:close()
s=s:gsub(":any",""):gsub(":boolean",""):gsub(":string","")
assert(load(s))()
