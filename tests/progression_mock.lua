-- Standalone Lua 5.4 adapter for the exact native progression suite.
table.freeze=table.freeze or function(t) return t end
local nativeRequire=require
require=function(name)
    if name=="../src/server/ProgressionRules" then return assert(loadfile("src/server/ProgressionRules.luau"))() end
    return nativeRequire(name)
end
assert(loadfile("tests/progression_native.luau"))()
