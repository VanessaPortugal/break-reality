-- Execute the exact native policy suite under Lua 5.4 with a minimal freeze adapter.
-- No Roblox runtime. Native Luau CI runs the original file without translation.
table.freeze=table.freeze or function(t) return t end
local realRequire=require
require=function(name)
    if name=="../src/server/ArenaRules" then return assert(loadfile("src/server/ArenaRules.luau"))() end
    return realRequire(name)
end
local f=assert(io.open("tests/arena_rules_native.luau"))
local s=f:read("*a"); f:close()
s=s:gsub("n %+= 1","n = n + 1")
assert(load(s))()
