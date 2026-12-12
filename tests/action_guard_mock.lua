-- Mock ActionGuard actual runtime sampling, no Roblox engine.
table.freeze=function(t) return t end
math.clamp=function(x,a,b) return math.max(a,math.min(b,x)) end
local R=assert(loadfile("src/server/SecurityRules.luau"))()
local now=0; os.clock=function() return now end
local function signal()
    local s={listeners={}}
    function s:Connect(fn) table.insert(self.listeners,fn) end
    function s:Fire(...) for _,f in ipairs(self.listeners) do f(...) end end
    return s
end
local mt={}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt) end
mt.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
Vector3={zero=vec(0,0,0)}
Enum={Material={Air="Air"}}
workspace={}
local players={PlayerRemoving=signal(),members={}}
function players:GetPlayers() return self.members end
local run={Heartbeat=signal()}
game={GetService=function(_,name) return ({Players=players,RunService=run})[name] end}
script={Parent={WaitForChild=function(_,name) return name end}}
require=function(name) assert(name=="SecurityRules"); return R end
local G=assert(loadfile("src/server/ActionGuard.luau"))()
local function create()
    local p={Parent=players,exempt=false,competition=false}
    local root={Position=vec(0,19,0),AssemblyLinearVelocity=Vector3.zero,AssemblyAngularVelocity=Vector3.zero,Anchored=false,IsA=function(_,name) return name=="BasePart" end}
    local hum={Health=100,WalkSpeed=16,FloorMaterial="Ground"}
    local char={root=root}
    root.Parent=char
    local function frame(pos) return setmetatable({pos=pos,ToObjectSpace=function() return {} end},{__mul=function(a) return a end}) end
    local function move(x,y,z) root.Position=vec(x,y,z); root.CFrame=frame(root.Position) end
    function char:FindFirstChildOfClass() return hum end
    function char:FindFirstChild() return root end
    function char:GetPivot() return root.CFrame end
    function char:PivotTo(cf) move(cf.pos.X,cf.pos.Y,cf.pos.Z) end
    p.Character=char; p.move=move; p.root=root; p.hum=hum
    move(0,19,0); table.insert(players.members,p)
    return p
end
G.start(function(p) return p.exempt end,function(p) return p.competition end)
local n=0
local function check(x,m) assert(x,m); n=n+1 end
local a=create()
check(G.allowed(a),"baseline")
now=.25; a.move(4,19,0); check(G.allowed(a),"normal walk")
local target={Position=vec(4,19,0),Anchored=true,IsA=function() return true end,IsDescendantOf=function(_,w) return w==workspace end}
check(G.near(a,target,7),"near anchored target")
target.Anchored=false; check(not G.near(a,target,7),"unanchored rejected"); target.Anchored=true
now=.5; a.move(100,19,0); check(not G.allowed(a),"teleport quarantine")
now=.9; check(not G.allowed(a),"sustained anomaly")
now=1.3; check(not G.allowed(a) and a.root.Position.X==4,"correct grounded anomaly")
now=3; check(G.allowed(a),"quarantine expires")
a.exempt=true; now=3.1; a.move(150,40,0); check(G.allowed(a),"legitimate impulse")
a.exempt=false; G.rebase(a); a.move(0,19,0); check(G.allowed(a),"trusted server transition")
a.competition=true; now=3.4; a.move(90,19,0); check(not G.allowed(a),"arena attack blocked on anomaly")
now=4.3; check(not G.allowed(a) and a.root.Position.X==90,"no competitive correction")
now=5.1; check(not G.allowed(a),"sustained suspicious destination not accepted as scheduler gap")
G.rebase(a); a.move(0,19,0); check(G.allowed(a),"new round trusted reset")
a.root.AssemblyLinearVelocity=vec(0/0,0,0); check(not G.allowed(a),"nonfinite velocity rejected")
a.root.AssemblyLinearVelocity=Vector3.zero
players.PlayerRemoving:Fire(a); a.Parent=nil; check(not G.allowed(a),"disconnect refused")
print("P09 ActionGuard mock checks passed: "..n)
