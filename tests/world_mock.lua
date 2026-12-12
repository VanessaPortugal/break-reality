-- Lua 5.4 adapter: exact production rules and plan; only type annotations/freeze adapted.
table.freeze=function(t) return t end
local paths={
    ["../src/shared/WorldConfig"]="src/shared/WorldConfig.luau",
    ["../src/server/ArchitectureKit"]="src/server/ArchitectureKit.luau",
    ["../src/server/WorldPlan"]="src/server/WorldPlan.luau",
    ["../src/server/ArenaRules"]="src/server/ArenaRules.luau",
    ["../src/server/ImpactRules"]="src/server/ImpactRules.luau",
}
local original=require
require=function(name)
    if paths[name] then return assert(loadfile(paths[name]))() end
    return original(name)
end
local f=assert(io.open("tests/world_native.luau"))
local s=f:read("*a"); f:close()
s=s:gsub(": any",""):gsub(": number",""):gsub(": boolean",""):gsub(": string","")
assert(load(s))()
