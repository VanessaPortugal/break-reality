-- Lua 5.4 lifecycle mocks; not a Roblox engine, physics or network test.
table.freeze = function(t) return t end
math.clamp = function(n,a,b) return math.max(a,math.min(b,n)) end
local VM = {}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},VM) end
VM.__index = function(v,k)
    local m = math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)
    if k=="Magnitude" then return m end
    if k=="Unit" then return vec(v.X/m,v.Y/m,v.Z/m) end
end
VM.__mul = function(v,n) return vec(v.X*n,v.Y*n,v.Z*n) end
VM.__add = function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
Vector3 = {new=vec,zero=vec(0,0,0)}
local CF = setmetatable({ToObjectSpace=function(self,v) return v end},{__mul=function(a,b) return a end})
local physics={groups={BR_Avatars=true,BR_Cubes=true},pairs={}}
function physics:IsCollisionGroupRegistered(n) return self.groups[n] end
function physics:RegisterCollisionGroup(n) self.groups[n]=true end
function physics:CollisionGroupSetCollidable(a,b,v) self.pairs[a..b]=v end
game={GetService=function() return physics end}
Enum={HumanoidRigType={R15="R15"},HumanoidStateType={Physics="Physics",GettingUp="GettingUp"}}
local created={}
local function object(class,name)
    local o={Class=class,Name=name,Parent=true}
    function o:IsA(c) return self.Class==c or (self.Class=="Part" and c=="BasePart") end
    function o:Destroy() self.Parent=nil; self.destroyed=true end
    return o
end
Instance={new=function(class) local o=object(class,class); table.insert(created,o); return o end}
warn=function(...) end
local modules={}
script={Parent={WaitForChild=function(self,n) return n end}}
require=function(n)
    if modules[n] then return modules[n] end
    local f=assert(io.open("src/server/"..n..".luau")); local source=f:read("*a"); f:close()
    source=source:gsub('in {GROUP, "BR_Avatars", "BR_Cubes"} do','in ipairs({GROUP, "BR_Avatars", "BR_Cubes"}) do')
    source=source:gsub('total %+= root.AssemblyMass','total = total + root.AssemblyMass')
    modules[n]=assert(load(source))(); return modules[n]
end
local R,K=require("RagdollService"),require("KnockbackService")
local jointSpecs={
    {"Root","HumanoidRootPart","LowerTorso"},{"Waist","LowerTorso","UpperTorso"},{"Neck","UpperTorso","Head"},
    {"LeftShoulder","UpperTorso","LeftUpperArm"},{"LeftElbow","LeftUpperArm","LeftLowerArm"},{"LeftWrist","LeftLowerArm","LeftHand"},
    {"RightShoulder","UpperTorso","RightUpperArm"},{"RightElbow","RightUpperArm","RightLowerArm"},{"RightWrist","RightLowerArm","RightHand"},
    {"LeftHip","LowerTorso","LeftUpperLeg"},{"LeftKnee","LeftUpperLeg","LeftLowerLeg"},{"LeftAnkle","LeftLowerLeg","LeftFoot"},
    {"RightHip","LowerTorso","RightUpperLeg"},{"RightKnee","RightUpperLeg","RightLowerLeg"},{"RightAnkle","RightLowerLeg","RightFoot"}}
local function rig(upgraded)
    local char={Parent=true,parts={},desc={},joints={},sockets={}}
    function char:FindFirstChild(n) return self.parts[n] end
    function char:GetDescendants() return self.desc end
    function char:GetPivot() return CF end
    function char:PivotTo(cf) self.pivots=(self.pivots or 0)+1 end
    local function part(n)
        if char.parts[n] then return char.parts[n] end
        local p=object("Part",n); p.Parent=char; p.Anchored=false; p.CanCollide=false; p.CollisionGroup="BR_Avatars"
        p.AssemblyMass=2; p.AssemblyRootPart=p; p.CFrame=CF; p.AssemblyLinearVelocity=Vector3.zero; p.AssemblyAngularVelocity=Vector3.zero
        function p:CanSetNetworkOwnership() return not self.deny end
        function p:SetNetworkOwner(owner) self.owner=owner==nil and "server" or owner end
        function p:SetNetworkOwnershipAuto() self.owner="auto" end
        function p:ApplyImpulse(v) self.impulse=v; self.calls=(self.calls or 0)+1 end
        char.parts[n]=p; table.insert(char.desc,p); return p
    end
    for _, spec in ipairs(jointSpecs) do
        local j=object(upgraded and "AnimationConstraint" or "Motor6D",spec[1]); j.Parent=char
        j.Part0,j.Part1=part(spec[2]),part(spec[3]); j.C0,j.C1=CF,CF; j.Enabled=true
        char.joints[j.Name]=j; table.insert(char.desc,j)
        if upgraded and spec[1]~="Root" then
            local s=object("BallSocketConstraint",spec[1].."Socket"); s.Parent=char; s.Enabled=false
            s.Attachment0={Parent=j.Part0}; s.Attachment1={Parent=j.Part1}
            table.insert(char.sockets,s); table.insert(char.desc,s)
        end
    end
    local hum={Parent=char,RigType="R15",Health=100,Sit=false,PlatformStand=false,EvaluateStateMachine=true,RequiresNeck=true,AutoRotate=true}
    function hum:ChangeState(s) self.state=s end
    return char,hum,char.parts.HumanoidRootPart
end
local n=0
local function check(x,m) assert(x,m); n=n+1 end
local function all(t,p) for _,v in pairs(t) do if not p(v) then return false end end return true end
R.init(); R.init()
check(physics.groups.BR_Ragdoll and physics.pairs.BR_RagdollBR_Avatars==false and physics.pairs.BR_RagdollBR_Cubes==false,"collision isolation")
local c,h,root=rig(false)
local s=assert(R.begin(c,h,root))
check(#s.joints==14 and #s.parts==16 and #s.created==42,"standard legacy rig")
check(h.PlatformStand and not h.RequiresNeck and not h.EvaluateStateMachine and not h.AutoRotate,"humanoid disabled")
check(c.joints.Root.Enabled and all(s.joints,function(j) return not j.joint.Enabled end),"root retained")
check(all(c.parts,function(p) return p.CollisionGroup=="BR_Ragdoll" and p.owner=="server" and p.CanCollide==(p~=root) end),"ragdoll collision and ownership")
check(K.apply(s,{up=12,forward=18}),"impulse succeeds")
check(all(c.parts,function(p) return p.calls==1 and p.impulse.Y==24 and p.impulse.Z==36 end),"mass scaled once")
root.AssemblyLinearVelocity=vec(0,90,0); root.AssemblyAngularVelocity=vec(30,0,0)
check(K.limit(s) and math.abs(root.AssemblyLinearVelocity.Magnitude-55)<1e-8 and math.abs(root.AssemblyAngularVelocity.Magnitude-14)<1e-8,"caps")
root.AssemblyLinearVelocity=vec(0/0,0,0); check(not K.limit(s),"invalid velocity rejected")
root.AssemblyMass=501; check(not K.apply(s,{up=12,forward=18}) and root.calls==1,"mass rejected before impulse")
root.AssemblyMass=2
R.restore(s,CF); R.restore(s,CF)
check(c.pivots==1 and h.state=="GettingUp","idempotent recovery")
check(h.RequiresNeck and h.AutoRotate and h.EvaluateStateMachine and not h.PlatformStand,"humanoid restored")
check(all(c.joints,function(j) return j.Enabled end) and all(s.created,function(o) return o.destroyed end),"joints restored and objects destroyed")
check(all(c.parts,function(p) return p.CollisionGroup=="BR_Avatars" and not p.CanCollide and p.owner=="auto" and p.AssemblyLinearVelocity==Vector3.zero end),"physics restored")
c,h,root=rig(true); s=assert(R.begin(c,h,root))
check(#s.created==0 and all(c.sockets,function(o) return o.Enabled end),"upgraded sockets reused")
R.restore(s,CF)
check(all(c.sockets,function(o) return not o.Enabled end) and all(c.joints,function(j) return j.Enabled end),"upgraded sockets restored")
c,h,root=rig(false); s=assert(R.begin(c,h,root)); h.Health=0; R.restore(s,CF)
check(not c.pivots and h.state~="GettingUp" and all(s.created,function(o) return o.destroyed end),"death cleanup no recovery teleport")
c,h,root=rig(false); c.joints.Neck.Enabled=false
check(R.begin(c,h,root)==nil and not h.PlatformStand,"incomplete rig untouched")
c,h,root=rig(false); c.joints.Root.Enabled=false
check(R.begin(c,h,root)==nil and h.RequiresNeck,"missing root refused")
c,h,root=rig(false); h.RigType="R6"
check(R.begin(c,h,root)==nil,"R6 refused")
c,h,root=rig(false); root.deny=true; created={}
check(R.begin(c,h,root)==nil and not h.PlatformStand and h.RequiresNeck,"ownership failure rollback")
check(all(created,function(o) return o.destroyed end) and all(c.joints,function(j) return j.Enabled end),"rollback removes temporary constraints")
-- P04: directional impulse is server-derived; vertical component is not aim.
c,h,root=rig(false); s=assert(R.begin(c,h,root))
check(K.apply(s,{up=12,forward=18},vec(3,99,4)),"directional impulse")
check(all(c.parts,function(p) return math.abs(p.impulse.X-21.6)<1e-8 and p.impulse.Y==24 and math.abs(p.impulse.Z-28.8)<1e-8 end),"normalized horizontal direction")
check(not K.apply(s,{up=12,forward=18},vec(0,5,0)) and root.calls==1,"vertical-only aim rejected")
check(not K.apply(s,{up=12,forward=18},vec(0/0,0,1)) and root.calls==1,"nonfinite direction rejected")
check(K.apply(s,{up=12,forward=18},vec(-1,0,0)) and root.impulse.X==-36 and root.impulse.Z==0,"opposite direction")
R.restore(s,CF)
check(all(c.joints,function(j) return j.Enabled end),"directional recovery")
print("P03/P04 lifecycle mock assertions passed: "..n)
