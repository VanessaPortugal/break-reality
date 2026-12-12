-- Actual ArenaService lifecycle with a synthetic engine. No real physics or clients.
table.freeze=function(t) return t end
math.clamp=function(n,a,b) return math.max(a,math.min(b,n)) end
local function loadModule(path)
    local f=assert(io.open(path)); local s=f:read("*a"); f:close()
    s=s:gsub("([%w_%.]+)%s*%+=%s*([%w_%.]+)","%1=%1+%2")
    return assert(load(s,"@"..path))()
end
local Rules=loadModule("src/server/ArenaRules.luau")
local Protocol=loadModule("src/server/DuelProtocol.luau")
local C=loadModule("src/shared/WorldConfig.luau")
local now=100
os.clock=function() return now end
local deferred={}
task={spawn=function(fn) table.insert(deferred,fn) end}
local function drain()
    while #deferred>0 do table.remove(deferred,1)() end
end
local function signal()
    local s={listeners={}}
    function s:Connect(fn)
        local c={fn=fn,active=true}
        function c:Disconnect() self.active=false end
        table.insert(self.listeners,c); return c
    end
    function s:Once(fn)
        local c; c=self:Connect(function(...) c:Disconnect(); fn(...) end); return c
    end
    function s:Fire(...) for _,c in ipairs(self.listeners) do if c.active then c.fn(...) end end end
    return s
end
local vmt={}
local function vec(x,y,z)
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},vmt)
end
vmt.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vmt.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
Vector3={new=vec,zero=vec(0,0,0)}
local cmt={}
local function cf(pos) return setmetatable({pos=pos,ToObjectSpace=function() return {} end},cmt) end
cmt.__mul=function(a) return a end
CFrame={lookAt=function(pos) return cf(pos) end}
Enum={HumanoidRigType={R15=15},ModelStreamingMode={Persistent=1},ProximityPromptExclusivity={OnePerButton=1},KeyCode={E=1,ButtonX=2},RaycastFilterType={Include=1}}
Color3={fromRGB=function(...) return {...} end}
workspace={GetServerTimeNow=function() return now+1000 end}
local world={Parent=workspace}
local shared={WaitForChild=function(_,name) return name end}
local players={members={},PlayerRemoving=signal()}
function players:GetPlayers() return self.members end
local run={Heartbeat=signal()}
local groups={BR_Avatars=true,BR_Ragdoll=true,BR_Cubes=true}
local physics={IsCollisionGroupRegistered=function(_,n) return groups[n] end,RegisterCollisionGroup=function(_,n) groups[n]=true end,CollisionGroupSetCollidable=function() end}
local services={Players=players,RunService=run,ReplicatedStorage={WaitForChild=function() return shared end},PhysicsService=physics}
game={GetService=function(_,name) return assert(services[name]) end}
script={Parent={WaitForChild=function(_,name) return name end}}
local objects={}
Instance={new=function(class)
    local o={ClassName=class,Enabled=true,Triggered=signal(),OnServerEvent=signal(),Destroying=signal(),attrs={}}
    function o:IsA(name) return name==self.ClassName or (self.ClassName=="Part" and name=="BasePart") end
    function o:IsDescendantOf(target)
        local p=self.Parent
        while p do if p==target then return true end; p=p.Parent end
        return false
    end
    function o:SetAttribute(k,v) self.attrs[k]=v end
    table.insert(objects,o); return o
end}
local function find(name)
    for _,o in ipairs(objects) do if o.Name==name or o.ClassName==name then return o end end
    error("missing "..name)
end
local function player(id)
    local p={UserId=id,DisplayName="Test"..id,Parent=players,attrs={},prefetch=0,moves=0}
    function p:SetAttribute(k,v) self.attrs[k]=v end
    function p:RequestStreamAroundAsync() self.prefetch=self.prefetch+1 end
    function p:LoadCharacterAsync() self.respawned=true end
    local root={Anchored=false,Size=vec(2,2,1),AssemblyLinearVelocity=Vector3.zero,AssemblyAngularVelocity=Vector3.zero,CollisionGroup="BR_Avatars",IsA=function(_,name) return name=="BasePart" end}
    local hum={Health=100,RigType=15,Sit=false,PlatformStand=false,EvaluateStateMachine=true,HipHeight=2}
    local char={Parent=workspace,DescendantAdded=signal()}
    root.Parent=char
    function p:move(x,y,z) root.Position=vec(x,y,z); root.CFrame=cf(root.Position) end
    function char:FindFirstChildOfClass() return hum end
    function char:FindFirstChild() return root end
    function char:GetDescendants() return {root} end
    function char:GetPivot() return root.CFrame end
    function char:PivotTo(target) p.moves=p.moves+1; p:move(target.pos.X,target.pos.Y,target.pos.Z) end
    p.Character=char; p.root=root
    p:move(C.GATE.x,C.GATE.y+3,C.GATE.z)
    table.insert(players.members,p)
    return p
end
local hits,restores,rebases=0,0,0
local guard={allowed=function(p) return not p.suspect end,rebase=function() rebases=rebases+1 end}
local rag={begin=function(c,h,r) h.PlatformStand=true; return {character=c,humanoid=h,root=r} end,
    restore=function(s,target) restores=restores+1; s.humanoid.PlatformStand=false; if target then s.character:PivotTo(target) end end}
local knock={apply=function() hits=hits+1; return true end,limit=function() return true end}
local combo={recipes={}}
for _,key in ipairs(Rules.KIT) do combo.recipes[key]={label=key} end
local impact={profile=function() return {duration=1,elastic=false} end}
local registry=loadModule("src/server/InteractionRegistry.luau")
require=function(name)
    return assert(({ArenaRules=Rules,WorldConfig=C,Combinations=combo,ImpactRules=impact,RagdollService=rag,KnockbackService=knock,ActionGuard=guard,DuelProtocol=Protocol,InteractionRegistry=registry})[name],name)
end
warn=function(...) error(table.concat({...}," ")) end
local Arena=loadModule("src/server/ArenaService.luau")
Arena.start(world,function(p) return p.blocked==true end,function() return false end)
local prompt=find("ProximityPrompt")
local remote=find("BR_DuelAction").OnServerEvent
local function tick(dt) now=now+(dt or .25); run.Heartbeat:Fire(dt or .25) end
local function send(p,action,ticket,...) now=now+.25; remote:Fire(p,action,ticket,...) end
local function join(p) now=now+.25; prompt.Triggered:Fire(p) end
local function atGate(p) p:move(C.GATE.x,C.GATE.y+3,C.GATE.z) end
local function match(a,b)
    atGate(a); atGate(b); join(a); join(b); drain(); tick()
end
local n=0
local function check(v,m) assert(v,m); n=n+1 end
local a,b,c=player(-1),player(-2),player(-3)
join(a)
check(Arena.isEngaged(a) and not Arena.isActive(a) and a.attrs.BR_DuelMode=="queue","queue")
local queueTicket=a.attrs.BR_DuelTicket
send(a,"leave",queueTicket+1); check(Arena.isEngaged(a),"stale queue leave")
send(a,"leave",queueTicket); check(not Arena.isEngaged(a),"queue leave")
join(a); join(b)
check(Arena.isActive(a) and Arena.isActive(b) and a.attrs.BR_DuelPhase=="preparing","pair reserved")
local moves=a.moves+b.moves
a:move(C.GATE.x+30,C.GATE.y+3,C.GATE.z)
tick(); drain()
check(not Arena.isActive(a) and a.moves+b.moves==moves,"cancel no free teleport")
match(a,b)
local id=a.attrs.BR_DuelTicket
check(a.attrs.BR_DuelPhase=="round" and b.attrs.BR_DuelTicket==id and a.prefetch>0 and b.prefetch>0,"two-client preparation")
check(a.root.Position.X==C.ARENA.x-9 and b.root.Position.X==C.ARENA.x+9 and rebases>=2,"teleport sides")
join(c); check(not Arena.isEngaged(c),"third party excluded")
send(a,"cycle",id-1); check(a.attrs.BR_DuelRecipe==Rules.KIT[1],"stale match")
send(a,"cycle",id); check(a.attrs.BR_DuelRecipe==Rules.KIT[2],"valid kit")
send(c,"attack",id); check(hits==0,"spectator rejected")
a:move(C.ARENA.x-4,C.ARENA.floor+4,C.ARENA.z)
b:move(C.ARENA.x+4,C.ARENA.floor+4,C.ARENA.z)
send(a,"attack",id,"target"); check(hits==0,"extra argument rejected")
send(a,"attack",id); check(hits==0,"spawn protection")
tick(3.5); send(a,"attack",id); check(hits==1 and Arena.isDown(b),"authorized hit")
send(a,"attack",id); check(hits==1,"consecutive hit blocked")
tick(1.5); check(not Arena.isDown(b) and restores==1,"automatic recovery")
b:move(C.ARENA.x+25,C.ARENA.floor+4,C.ARENA.z)
tick(); check(a.attrs.BR_DuelScore==1 and b.attrs.BR_DuelOtherScore==1 and a.attrs.BR_DuelPhase=="intermission","ring-out score")
tick(2.2); check(a.attrs.BR_DuelRound==2 and a.attrs.BR_DuelPhase=="round","next round")
b:move(C.ARENA.x,C.ARENA.floor-5,C.ARENA.z)
tick(); check(not Arena.isActive(a) and not Arena.isActive(b),"match ends")
check(string.find(a.attrs.BR_DuelStatus,"Vitória!",1,true) and string.find(b.attrs.BR_DuelStatus,"Derrota.",1,true),"result")
check(string.find(a.attrs.BR_DuelStatus,"2 x 0",1,true) and string.find(b.attrs.BR_DuelStatus,"0 x 2",1,true),"own perspective")
check(a.root.Position.Z==C.GATE.returnZ and b.root.Position.Z==C.GATE.returnZ and a.root.CollisionGroup=="BR_Avatars","return and group restoration")
match(a,b); local newId=a.attrs.BR_DuelTicket
send(a,"leave",id); check(Arena.isActive(a),"old match cannot forfeit new")
send(a,"leave",newId); check(not Arena.isActive(b) and string.find(b.attrs.BR_DuelStatus,"Vitória!",1,true),"forfeit")
match(a,b); b.Parent=nil; players.PlayerRemoving:Fire(b)
check(not Arena.isActive(a) and a.root.Position.Z==C.GATE.returnZ,"disconnect return")
c.blocked=true; c:move(C.ARENA.x,C.ARENA.floor+4,C.ARENA.z); tick(.6)
check(c.root.Position.Z==C.GATE.returnZ,"intrusion returned even without ready profile")
print("Core arena lifecycle mock checks passed: "..n)
