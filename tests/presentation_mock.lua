-- Runs the same P07 assertions in Lua 5.4 with only Luau syntax adapters.
table.freeze=function(t) return t end
local paths={["../src/shared/PresentationRules"]="src/shared/PresentationRules.luau",["../src/shared/AudioPresentation"]="src/shared/AudioPresentation.luau"}
local original=require
require=function(name)
    if paths[name] then return assert(loadfile(paths[name]))() end
    return original(name)
end
local f=assert(io.open("tests/presentation_native.luau"))
local s=f:read("*a"); f:close()
s=s:gsub(": any",""):gsub(": boolean",""):gsub(": string",""):gsub(": {%[string%]: {number}}","")
s=s:gsub("n%+=1","n=n+1"):gsub("cues%+=1","cues=cues+1")
assert(load(s))()
