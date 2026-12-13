-- Mock actual PersistenceService lifecycle, task scheduler, players and storage.
-- Lua 5.4 only; no Studio, no native DataStore, no real user identifiers.
table.freeze=function(t) return t end
local D=assert(loadfile("src/server/PersistenceRules.luau"))()
local S=assert(loadfile("src/server/ProfileSession.luau"))()
local M=assert(loadfile("src/server/MemoryProfileStore.luau"))()
local R=assert(loadfile("src/server/ProgressionRules.luau"))()
local store=M.new(D.copy)
local latency=0
local originalUpdate=store.UpdateAsync
function store:UpdateAsync(key,transform)
    if latency>0 then task.wait(latency) end
    return originalUpdate(self,key,transform)
end
local now=0
os.clock=function() return now end
os.time=function() return 1000+math.floor(now) end
math.random=function() return 0 end
local scheduled={}
local function resume(co)
    local ok,delay=coroutine.resume(co)
    assert(ok,delay)
    if coroutine.status(co)~="dead" then table.insert(scheduled,{co=co,at=now+(delay or 0)}) end
end
task={}
function task.spawn(fn) resume(coroutine.create(fn)) end
function task.wait(seconds) return coroutine.yield(seconds) end
local function advance(seconds)
    local finish=now+seconds
    while true do
        local earliest,index=math.huge,nil
        for i,item in ipairs(scheduled) do if item.at<earliest then earliest,index=item.at,i end end
        if not index or earliest>finish then break end
        now=earliest
        resume(table.remove(scheduled,index).co)
    end
    now=finish
end
local function signal()
    local s={listeners={}}
    function s:Connect(fn) table.insert(self.listeners,fn) end
    function s:Fire(...) for _,fn in ipairs(self.listeners) do fn(...) end end
    return s
end
local players={PlayerAdded=signal(),PlayerRemoving=signal(),members={}}
function players:GetPlayers() return self.members end
local function leave(p)
    if p.Parent~=players then return end
    players.PlayerRemoving:Fire(p)
    p.Parent=nil
    for i,v in ipairs(players.members) do if v==p then table.remove(players.members,i); break end end
end
local function join(id)
    local p={UserId=id,Parent=players,attrs={},kicked=false}
    function p:SetAttribute(k,v) self.attrs[k]=v end
    function p:Kick() self.kicked=true; leave(self) end
    table.insert(players.members,p); players.PlayerAdded:Fire(p)
    return p
end
local guid=0
local shutdown
local nativeCalls=0
local services={Players=players,RunService={IsStudio=function() return false end},HttpService={GenerateGUID=function() guid=guid+1; return "mock-token-"..guid end}}
game={}
function game:GetService(name)
    if name=="DataStoreService" then nativeCalls=nativeCalls+1; error("native DataStore forbidden") end
    return assert(services[name])
end
function game:BindToClose(fn) shutdown=fn end
warn=function() end
script={Parent={WaitForChild=function(_,name) return name end}}
require=function(name)
    return assert(({PersistenceRules=D,ProfileSession=S,MemoryProfileStore={new=function() return store end},ProgressionRules=R})[name])
end
local service=assert(loadfile("src/server/PersistenceService.luau"))()
local loaded={}
local A=assert(loadfile("src/server/AlphaAccess.luau"))()
local settings={enabled=true,universe=123,place=456,users="101,102,103,104"}
service.start(function(p,profile,prefs) loaded[p]={profile=profile,prefs=prefs} end,{allowed=function(p) return A.allowed(false,settings,123,456,p.UserId) end})
local n=0
local function check(x,msg) assert(x,msg); n=n+1 end
local refused=join(999)
check(refused.kicked and loaded[refused]==nil and store.records["u:999"]==nil,"unlisted account never loads profile")
local a=join(101)
check(not service.ready(a) and loaded[a]==nil,"initial profile unavailable")
advance(2)
check(service.ready(a) and loaded[a].profile.xp==0,"load via hosted alpha memory")
R.discover(loaded[a].profile,"Elasticity")
check(service.preference(a,"quality","high") and service.preference(a,"reducedMotion",true),"valid preferences")
check(not service.preference(a,"credits",999),"no client grants")
advance(61)
check(store.records["u:101"].profile.xp==35 and store.records["u:101"].preferences.quality=="high","autosave")
local b=join(102)
advance(2)
R.explore(loaded[b].profile)
store.failBefore=1
leave(b)
check(not service.ready(b),"disconnect blocks mutation")
advance(8)
check(store.records["u:102"].profile.xp==70 and store.records["u:102"].owner=="","final retry after failure")
local b2=join(102)
advance(2)
check(service.ready(b2) and loaded[b2].profile.xp==70 and not R.explore(loaded[b2].profile),"rejoin no duplicate")
latency=3
local c=join(103)
advance(1.5)
leave(c)
advance(10)
check(store.records["u:103"]~=nil and store.records["u:103"].owner=="" and loaded[c]==nil,"leave during in-flight load releases token")
latency=0
local bad=join(104)
store.records["u:104"]={version=99}
advance(25)
check(bad.kicked and loaded[bad]==nil and store.records["u:104"].version==99,"unknown version never overwritten")
R.activated(loaded[a].profile,"Elasticity")
local done=false
task.spawn(function() shutdown(); done=true end)
advance(26)
check(done and not service.ready(a) and not service.ready(b2),"shutdown completes and blocks grants")
check(store.records["u:101"].profile.xp==90 and store.records["u:101"].owner=="" and store.records["u:102"].owner=="","shutdown final snapshots")
check(nativeCalls==0,"hosted alpha never touches DataStoreService")
print("Alpha hosted lifecycle mock assertions passed: "..n)
