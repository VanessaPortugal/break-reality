-- Execute exact production pure modules via Lua 5.4; no network.
table.freeze=function(t) return t end
local paths={["../src/server/PersistenceRules"]="src/server/PersistenceRules.luau",["../src/server/ProfileSession"]="src/server/ProfileSession.luau",["../src/server/MemoryProfileStore"]="src/server/MemoryProfileStore.luau",["../src/server/ProgressionRules"]="src/server/ProgressionRules.luau"}
local original=require
require=function(name)
    if paths[name] then return assert(loadfile(paths[name]))() end
    return original(name)
end
local f=assert(io.open("tests/persistence_native.luau")); local s=f:read("*a"); f:close()
s=s:gsub(": any",""):gsub(": boolean",""):gsub(": string","")
assert(load(s))()
