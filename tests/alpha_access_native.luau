--!nonstrict
local A:any=require("../src/server/AlphaAccess")
local n=0
local function check(ok:boolean,msg:string) assert(ok,msg); n+=1 end
local s:any={enabled=true,universe=123,place=456,users="111, 222"}
check(A.allowed(true,nil,0,0,-1),"Studio synthetic user")
check(not A.allowed(false,nil,123,456,111),"default closed")
check(A.allowed(false,s,123,456,111) and A.allowed(false,s,123,456,222),"authorized")
check(not A.allowed(false,s,123,456,333),"unauthorized")
check(not A.allowed(false,s,124,456,111),"wrong universe")
check(not A.allowed(false,s,123,457,111),"wrong place")
check(not A.allowed(false,s,0,456,111),"unpublished")
check(not A.allowed(false,s,123,456,0/0),"bad player")
s.enabled=false; check(not A.allowed(false,s,123,456,111),"disabled"); s.enabled=true
for _,v in ipairs({"","0","-1","1,","1,,2","1, ,2","1,1","1e5","1.5","1,2,3,4,5,6,7,8,9","9007199254740992"}) do check(A.parse(v)==nil,"invalid list: "..v) end
check(A.parse("1,2,3,4,5,6,7,8")[8]==true,"eight players")
print("Alpha access checks passed: "..n)
