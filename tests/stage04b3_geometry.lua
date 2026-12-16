-- Pure Lua 5.4 mock: checks exact plan, not Studio engine.
table.freeze=function(t)return t end
local P=assert(loadfile("src/server/Stage04B3Plan.luau"))()
local n=0
local function check(v,msg)assert(v,msg);n=n+1 end
check(#P.blocks==10,"district count")
local counts={}
for _,b in ipairs(P.blocks) do counts[b[6]]=(counts[b[6]] or 0)+1;check(P.contains(b[2],b[3]),b[1]) end
check(counts.commercial==4 and counts.residential==4 and counts.apex==2,"allocation 80/20")
for _,r in ipairs(P.land) do
    check(r[1]<r[2] and r[3]<r[4],"positive size")
    check(r[1]>=-768 and r[2]<=768 and r[3]>=-768 and r[4]<=768,"world boundary")
    check(not (r[1]<200 and r[2]>168) and not (r[1]<-168 and r[2]>-200),"no land in canal")
end
for i,a in ipairs(P.land) do for j,b in ipairs(P.land) do if i<j then
    check(not(a[1]<b[2] and a[2]>b[1] and a[3]<b[4] and a[4]>b[3]),"overlap")
end end end
for _,x in ipairs({-184,184}) do check(not P.contains(x,-550),"canal non-walkable");check(P.contains(x-17,-616) and P.contains(x+17,-616),"bridge abutments") end
for _,r in ipairs(P.shops) do check(P.contains(r[3],r[4]+18),"shop floor") end
for _,r in ipairs(P.trees) do check(P.contains(r[1],r[2]),"tree floor") end
-- Source geometry adapter syntax only (not Luau compiler or engine).
assert(loadfile("src/server/Stage04B3Candidate.luau"))
assert(loadfile("src/server/WorldBuilder.luau"))
print("PASS B3 plan assertions: "..n.."; Lua 5.4 syntax adapter parsed")
