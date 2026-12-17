-- Pure Lua runtime test for the actual voxel transaction; not Roblox engine.
table.freeze=function(t)return t end
local P=assert(loadfile("src/server/Stage04B4Plan.luau"))()
local function vec(x,y,z)return {X=x,Y=y,Z=z} end
Vector3={new=vec};CFrame={new=vec}
Color3={fromRGB=function(r,g,b)return {r,g,b} end}
Region3={new=function(a,b)return {a=a,b=b} end}
Enum={Material={Water="Water"}}
game={GetService=function(_,name)return {} end}
script={Parent={WaitForChild=function(_,name)return name end}}
require=function(name) if name=="Stage04B4Plan" then return P else return {} end end
local B=assert(loadfile("src/server/Stage04B4Candidate.luau"))()
assert(loadfile("src/server/WorldBuilder.luau"))
local function terrain(occupied,failure)
    local t={WaterColor="old",WaterTransparency=.1,WaterReflectance=.2,WaterWaveSize=.3,WaterWaveSpeed=4,read=0,fill=0,restore=0}
    function t:ReadVoxels(r,grid)
        assert(grid==4 and r.a.X%4==0 and r.b.Z%4==0 and r.a.Y==-4 and r.b.Y==8)
        self.read=self.read+1
        return {{{"Air"}}},{{{occupied and self.read==2 and .5 or 0}}}
    end
    function t:FillBlock(cf,size,material)
        self.fill=self.fill+1
        assert(self.read==#P.water and size.Y==12 and cf.Y==2 and material=="Water")
        if self.fill==failure then error("injected fill failure") end
    end
    function t:WriteVoxels(region,grid,material,occupancy)
        assert(grid==4 and material[1][1][1]=="Air" and occupancy[1][1][1]==0)
        self.restore=self.restore+1
    end
    return t
end
local t=terrain(false)
local apply,rollback=B.prepareWater(t)
assert(t.read==#P.water and t.fill==0)
apply();assert(t.fill==#P.water and t.WaterTransparency==.3)
rollback();assert(t.restore==#P.water and t.WaterColor=="old" and t.WaterWaveSpeed==4)
rollback();assert(t.restore==#P.water)
local t2=terrain(true);assert(not pcall(B.prepareWater,t2) and t2.fill==0)
local t3=terrain(false,3);apply,rollback=B.prepareWater(t3)
assert(not pcall(apply));rollback();assert(t3.restore==3 and t3.WaterColor=="old")
local hidden={}; local tiles={}
for _,n in ipairs(P.hideTerrain) do
    tiles[string.format("TERRAIN_%04d_vertexcolor",n)]={Transparency=0,CastShadow=true,CanCollide=false,IsA=function(_,c)return c=="MeshPart" end}
end
B.hideAlpha({FindFirstChild=function(_,n)return tiles[n] end},hidden)
assert(#hidden==6)
for _,v in ipairs(hidden) do assert(v[2]==0 and v[3] and v[1].Transparency==1 and not v[1].CastShadow) end
assert(B.contains(250,-616) and not B.contains(184,-550))
print("PASS B4 water mock: successful fill, exact rollback, occupied protection, injected partial write rollback, six Alpha02 masks, syntax")
