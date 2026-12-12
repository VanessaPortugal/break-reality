-- Optional offline Lua 5.4 harness, run from repository root.
-- Mocks only; NOT Roblox physics or native Luau.
table.freeze = function(t) return t end
local vecmeta = {__mul = function(v,m) return {X=v.X*m,Y=v.Y*m,Z=v.Z*m} end}
Vector3 = {new = function(x,y,z) return setmetatable({X=x,Y=y,Z=z}, vecmeta) end, zero = {X=0,Y=0,Z=0}}
CFrame = {new = function(v) return v end}
PhysicalProperties = {new = function(...) return {...} end}
workspace = {Gravity = 196.2}
Enum = {ActuatorRelativeTo = {World = 'World'}}
local objects, callbacks = {}, {}
Instance = {new=function(class)
    local o = {ClassName=class, Destroy=function(self) self.Parent=nil; self.destroyed=true end}
    table.insert(objects,o); return o
end}
task = {delay = function(duration, fn) table.insert(callbacks, {duration=duration, fn=fn}) end}
local cube = {Parent={}, AssemblyMass=3, allowOwner=true, GetChildren=function(self)
    local list={}; for _,o in ipairs(objects) do if o.Parent==self then table.insert(list,o) end end; return list
end, CanSetNetworkOwnership=function(self) return self.allowOwner end,
SetNetworkOwner=function(self, owner) self.serverOwner=(owner==nil) end,
ApplyImpulse=function(self, impulse) self.impulse=impulse; self.impulses=(self.impulses or 0)+1 end}
local state={cube=cube,token=0,home=Vector3.new(1,2,3)}
local file=assert(io.open('src/server/PhysicsEffects.luau'))
local src=file:read('*a'); file:close()
src=src:gsub('state.token %+= 1','state.token = state.token + 1'):gsub('in cube:GetChildren%(%) do','in ipairs(cube:GetChildren()) do')
local E=assert(load(src))()
local n=0; local function check(x,msg) assert(x,msg); n=n+1 end
local a={elastic=true,gravityDuration=1.6,up=12,forward=0}
local b={elastic=false,gravityDuration=1.8,up=11,forward=18}
check(E.activate(state,a,.95),'activate A')
check(cube.serverOwner and not cube.Anchored,'server owner')
check(#cube:GetChildren()==2 and cube.CustomPhysicalProperties[3]==.95,'force and bounce')
check(cube.impulse.Y==36 and cube.impulse.Z==0,'mass-scaled A')
check(callbacks[1].duration==1.6,'duration A')
check(E.activate(state,b,.95),'activate B')
check(#cube:GetChildren()==2 and cube.CustomPhysicalProperties==nil,'one force, clear old bounce')
check(cube.impulse.Y==33 and cube.impulse.Z==54 and cube.impulses==2,'mass-scaled B exactly once')
callbacks[1].fn()
check(#cube:GetChildren()==2,'stale callback cannot touch B')
callbacks[2].fn()
check(#cube:GetChildren()==0,'B expiry')
check(E.activate(state,a,.95),'activate A again')
callbacks[3].fn()
check(#cube:GetChildren()==0 and cube.CustomPhysicalProperties[3]==.95,'A expiry preserves bounce')
check(E.activate(state,a,.95),'activate A before reset')
E.park(state); callbacks[4].fn()
check(#cube:GetChildren()==0 and cube.Anchored and cube.CustomPhysicalProperties==nil,'reset clears and invalidates delayed expiry')
check(cube.CFrame==state.home and cube.AssemblyLinearVelocity==Vector3.zero and cube.AssemblyAngularVelocity==Vector3.zero,'reset location and velocity')
cube.allowOwner=false
check(E.activate(state,b,.95)==false and cube.Anchored and #cube:GetChildren()==0,'ownership failure is safe')
cube.allowOwner=true
state.forwardSign=-1
check(E.activate(state,b,.95),'mirrored lane activation')
check(cube.impulse.Y==33 and cube.impulse.Z==-54,'mirrored horizontal impulse only')
E.park(state)
state.forwardSign=1
check(E.activate(state,b,.95) and cube.impulse.Z==54,'positive lane preserved')
print('Physics lifecycle mock checks passed: '..n..' (no Roblox physics engine)')
