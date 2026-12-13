table.freeze=function(t) return t end
math.clamp=function(x,a,b) return math.max(a,math.min(b,x)) end
local req=require
require=function(p) if p:sub(1,3)=="../" then return assert(loadfile(p:sub(4)..".luau"))() end return req(p) end
local f=assert(io.open("tests/alpha02_layout_native.luau"));local s=f:read("*a");f:close()
s=s:gsub(":any",""):gsub(":boolean",""):gsub(":string",""):gsub("n%+=1","n=n+1"):gsub("count%+=s.count","count=count+s.count")
assert(load(s))()
