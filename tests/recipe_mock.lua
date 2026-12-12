-- Optional Lua 5.4 harness; run from repository root.
-- Roblox and Luau helpers are mocked. table.freeze is a no-op in this test.
table.freeze = function(t) return t end
table.clone = function(t) local out = {} for k,v in pairs(t) do out[k]=v end return out end
table.find = function(t,x) for i,v in ipairs(t) do if v==x then return i end end end
Color3 = {fromRGB = function(r,g,b) return {r,g,b} end}
local shared = {WaitForChild=function(self,n) return n end}
script = {Parent=shared}
game = {GetService=function(self,n) return {WaitForChild=function(self,n) return shared end} end}
local loaded = {}
require = function(n)
    if not loaded[n] then loaded[n]=assert(loadfile('src/shared/'..n..'.luau'))() end
    return loaded[n]
end
local file=assert(io.open('tools/TEST_P02.luau'))
local src=file:read('*a'); file:close()
src=src:gsub('checks %+= 1','checks = checks + 1')
assert(load(src))()
