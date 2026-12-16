-- Mock events, players, vectors and attributes; not Roblox networking or JSON encoding.
table.freeze=function(t) return t end
local function signal()
    local s={listeners={}}
    function s:Connect(fn) table.insert(self.listeners,fn) end
    function s:Fire(...) for _,fn in ipairs(self.listeners) do fn(...) end end
    return s
end
local mt={}
local function vector(x,y,z) return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt) end
mt.__sub=function(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
Vector3={new=vector}; Color3={fromRGB=function(...) return {...} end}
Enum={Material={Neon=1},KeyCode={E=1,ButtonX=2},ProximityPromptExclusivity={OnePerButton=1}}
workspace={}; local world={Parent=workspace}; local shared={WaitForChild=function(_,name) return name end}
local players={PlayerAdded=signal(),PlayerRemoving=signal(),members={}}
function players:GetPlayers() return self.members end
local replicated={WaitForChild=function() return shared end}
local http={JSONEncode=function(_,s) return s end}
game={GetService=function(_,name) return ({Players=players,ReplicatedStorage=replicated,HttpService=http})[name] end}
local created={}
Instance={new=function(class)
    local o={class=class,Enabled=true,OnServerEvent=signal(),Triggered=signal()}
    function o:SetAttribute(k,v) self[k]=v end
    function o:IsDescendantOf(target) return self.Parent==world and target==workspace end
    created[class]=o
    return o
end}
local now=100; os.clock=function() return now end
local function player()
    local root={Position=vector(0,3,0),Anchored=false,IsA=function(_,c) return c=="BasePart" end}
    local hum={Health=100}
    local p={Parent=players,UserId=#players.members+1,attrs={},root=root,hum=hum}
    function p:Kick(reason) error("Unexpected profile rejection: "..reason) end
    p.Character={FindFirstChildOfClass=function() return hum end,FindFirstChild=function() return root end}
    function p:SetAttribute(k,v) self.attrs[k]=v end
    table.insert(players.members,p)
    return p
end
local a,b=player(),player()
local R=assert(loadfile("src/server/ProgressionRules.luau"))()
script={Parent={WaitForChild=function(_,name) return name end}}
local C=assert(loadfile("src/shared/WorldConfig.luau"))()
local modules={WorldConfig=C,ProgressionRules=R}
require=function(name)
    if not modules[name] then modules[name]=assert(loadfile("src/server/"..name..".luau"))() end
    return modules[name]
end
local S=assert(loadfile("src/server/InventoryService.luau"))()
local sessions={}
local ready={}
local prefs={}
local adapter={}
function adapter.ready(p) return ready[p]==true end
function adapter.start(loaded)
    local function setup(p)
        sessions[p]=R.new(); prefs[p]={quality="low",reducedMotion=false}; ready[p]=true
        loaded(p,sessions[p],prefs[p])
    end
    players.PlayerAdded:Connect(setup)
    players.PlayerRemoving:Connect(function(p) ready[p]=nil end)
    for _,p in ipairs(players:GetPlayers()) do setup(p) end
end
function adapter.preference(p,key,value)
    if key=="quality" and (value=="low" or value=="medium" or value=="high") then prefs[p].quality=value; return true end
    if key=="reducedMotion" and type(value)=="boolean" then prefs[p].reducedMotion=value; return true end
    return false
end
local equipCalls=0
S.start(world,function(p) return p.blocked==true end,function(p,id)
    equipCalls=equipCalls+1
    if p.noStation then return false end
    return S.equip(p,id)
end,adapter)
local remote=created.RemoteEvent.OnServerEvent
local prompt=created.ProximityPrompt.Triggered
local function send(p,...) now=now+1; remote:Fire(p,...) end
local function investigate(p) now=now+1; prompt:Fire(p) end
local n=0
local function check(x,msg) assert(x,msg); n=n+1 end
check(S.export(a).xp==0 and S.export(b).xp==0,"existing player setup")
ready[a]=false
check(not S.discover(a,"Elasticity") and not S.has(a,"Elasticity") and S.export(a)==nil,"unloaded profile fail closed")
ready[a]=true
send(a,"preference","xp",999); send(a,"preference","quality","high"); send(a,"preference","reducedMotion",true)
check(prefs[a].quality=="high" and prefs[a].reducedMotion and S.export(a).xp==0 and prefs[b].quality=="low","preferences isolated; no grant")
send(a,"preference","quality","low","extra")
check(prefs[a].quality=="high","preference extra arg refused")
check(created.RemoteEvent.Name=="BR_InventoryAction" and created.RemoteEvent.Parent==shared,"remote location")
send(a,"grant","Elasticity"); send(a,"equip","Elasticity"); send(a,"equip",{})
check(equipCalls==0 and S.export(a).xp==0,"grant and locked/malformed equip rejected")
check(S.discover(a,"Elasticity") and S.has(a,"Elasticity") and not S.has(b,"Elasticity"),"trusted grant isolated")
send(a,"equip","Elasticity",b)
check(equipCalls==0,"extra target rejected")
a.blocked=true; send(a,"equip","Elasticity")
check(equipCalls==0,"duel or impact blocked")
a.blocked=false; a.hum.Health=0; send(a,"equip","Elasticity")
check(equipCalls==0,"dead blocked")
a.hum.Health=100; a.root.Anchored=true; send(a,"equip","Elasticity")
check(equipCalls==0,"anchored blocked")
a.root.Anchored=false; a.noStation=true; send(a,"equip","Elasticity")
check(equipCalls==1 and S.export(a).equipped=="","station callback refuses")
a.noStation=false; send(a,"equip","Elasticity")
check(equipCalls==2 and S.export(a).equipped=="Elasticity","valid equip")
remote:Fire(a,"equip","Elasticity")
check(equipCalls==2,"rate limit")
S.clear(a); check(S.export(a).equipped=="" and S.has(a,"Elasticity"),"clear retains discoveries")
S.activated(a,"Elasticity"); check(S.has(a,"Antigravity"),"trusted activation unlock")
S.recordRecipe(a,"Antigravity+Elasticity"); S.activated(a,"Antigravity+Elasticity")
check(S.export(a).completed.combined_activation,"trusted combination challenge")
local before=S.export(a).xp
investigate(a); check(S.export(a).xp==before,"distant terminal refused")
a.root.Position=vector(C.TERMINAL.x,C.TERMINAL.y,C.TERMINAL.z); a.blocked=true; investigate(a)
check(S.export(a).xp==before,"terminal blocked in combat")
a.blocked=false; a.hum.Health=0; investigate(a)
check(S.export(a).xp==before,"terminal dead refused")
a.hum.Health=100
created.ProximityPrompt.Enabled=false; investigate(a); check(S.export(a).xp==before,"disabled terminal rejected")
created.ProximityPrompt.Enabled=true
created.Part.Anchored=false; investigate(a); check(S.export(a).xp==before,"unanchored terminal rejected")
created.Part.Anchored=true
 a.root.Position=vector(C.TERMINAL.x+10,C.TERMINAL.y,C.TERMINAL.z); investigate(a); check(S.export(a).xp==before,"new range enforced")
 a.root.Position=vector(C.TERMINAL.x,C.TERMINAL.y,C.TERMINAL.z); investigate(a)
check(S.has(a,"Propulsion") and S.export(a).xp==before+50,"near terminal unlock")
investigate(a); check(S.export(a).xp==before+50,"terminal reward once")
check(S.export(b).xp==0 and not S.has(b,"Propulsion"),"second player untouched")
b.root.Position=vector(C.TERMINAL.x,C.TERMINAL.y,C.TERMINAL.z); investigate(b)
check(S.export(b).xp==70,"independent terminal reward")
local c=player(); players.PlayerAdded:Fire(c)
check(S.export(c).xp==0,"late join setup")
local export=S.export(a); export.discovered.Elasticity=false
check(S.has(a,"Elasticity"),"service export detached")
players.PlayerRemoving:Fire(a); a.Parent=nil; send(a,"equip","Elasticity"); investigate(a)
check(S.export(a)==nil and not S.has(a,"Elasticity"),"disconnect cleanup")
check(S.export(b).xp==70 and S.export(c).xp==0,"disconnect isolation")
check(b.attrs.BR_ResearchR03.sessionOnly and b.attrs.BR_ResearchR03.shopEnabled==false,"session-only shop remains closed")
check(b.attrs.BR_ResearchR03.journal.explore_beacon.state=="COMPLETED" and c.attrs.BR_ResearchR03.journal.explore_beacon.state~="COMPLETED","journal matches isolated legacy grant")
check(not S.mission(b,"a03_duel") and S.export(b).xp==70,"historical award cannot be farmed")
print("P05 inventory service mock assertions passed: "..n)
