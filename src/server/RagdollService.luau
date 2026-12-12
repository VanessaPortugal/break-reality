-- R15 standard body: legacy Motor6D and upgraded AnimationConstraint.
local PhysicsService = game:GetService("PhysicsService")
local Ragdoll = {}
local GROUP = "BR_Ragdoll"
local BODY = {Head=true, UpperTorso=true, LowerTorso=true,
    LeftUpperArm=true, LeftLowerArm=true, LeftHand=true, RightUpperArm=true, RightLowerArm=true, RightHand=true,
    LeftUpperLeg=true, LeftLowerLeg=true, LeftFoot=true, RightUpperLeg=true, RightLowerLeg=true, RightFoot=true}
local JOINTS = {Neck=35, Waist=25, LeftShoulder=75, RightShoulder=75,
    LeftElbow=45, RightElbow=45, LeftWrist=30, RightWrist=30,
    LeftHip=55, RightHip=55, LeftKnee=45, RightKnee=45, LeftAnkle=30, RightAnkle=30}

function Ragdoll.init()
    if not PhysicsService:IsCollisionGroupRegistered(GROUP) then PhysicsService:RegisterCollisionGroup(GROUP) end
    for _, other in {GROUP, "BR_Avatars", "BR_Cubes"} do
        if PhysicsService:IsCollisionGroupRegistered(other) then PhysicsService:CollisionGroupSetCollidable(GROUP, other, false) end
    end
end
local function assemblies(parts)
    local result, seen = {}, {}
    for _, saved in ipairs(parts) do
        local part = saved.part
        if part.Parent then
            local root = part.AssemblyRootPart
            if root and not root.Anchored and not seen[root] then seen[root] = true; table.insert(result, root) end
        end
    end
    return result
end
Ragdoll.assemblies = assemblies

local function zero(state)
    for _, root in ipairs(assemblies(state.parts)) do
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

function Ragdoll.restore(state, recovery)
    if state.restored then return end
    state.restored = true
    local char, hum = state.character, state.humanoid
    if char.Parent then zero(state) end
    -- Restore original joints before removing temporary constraints.
    for _, saved in ipairs(state.joints) do
        if saved.joint.Parent then saved.joint.Enabled = saved.enabled end
        if saved.socket and saved.socket.Parent then saved.socket.Enabled = saved.socketEnabled end
    end
    for i = #state.created, 1, -1 do state.created[i]:Destroy() end
    for _, saved in ipairs(state.parts) do
        if saved.part.Parent then
            saved.part.CanCollide = saved.collide
            saved.part.CollisionGroup = saved.group
        end
    end
    if hum.Parent then
        hum.RequiresNeck = state.requiresNeck
        hum.AutoRotate = state.autoRotate
        hum.PlatformStand = state.platformStand
        hum.EvaluateStateMachine = state.evaluate
    end
    if char.Parent then
        if recovery and hum.Parent and hum.Health > 0 and state.root.Parent then
            char:PivotTo(recovery * state.rootToPivot)
        end
        zero(state)
        if hum.Parent and hum.Health > 0 and state.evaluate and not state.platformStand then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        for _, root in ipairs(assemblies(state.parts)) do
            if root:CanSetNetworkOwnership() then root:SetNetworkOwnershipAuto() end
        end
    end
end

function Ragdoll.begin(character, humanoid, root)
    if humanoid.RigType ~= Enum.HumanoidRigType.R15 or humanoid.Health <= 0
        or humanoid.Sit or humanoid.PlatformStand or not humanoid.EvaluateStateMachine or root.Anchored then return nil, "rig" end
    local state = {character=character, humanoid=humanoid, root=root, rootToPivot=root.CFrame:ToObjectSpace(character:GetPivot()),
        requiresNeck=humanoid.RequiresNeck, autoRotate=humanoid.AutoRotate, platformStand=humanoid.PlatformStand,
        evaluate=humanoid.EvaluateStateMachine, joints={}, parts={}, created={}}
    local parts = {}
    for name in pairs(BODY) do
        local part = character:FindFirstChild(name)
        if not part or not part:IsA("BasePart") or part.Anchored then return nil, "rig" end
        parts[part] = true
        table.insert(state.parts, {part=part, collide=part.CanCollide, group=part.CollisionGroup})
    end
    table.insert(state.parts, {part=root, collide=root.CanCollide, group=root.CollisionGroup})
    local descendants = character:GetDescendants()
    local seen, rootJoint = {}, false
    for _, joint in ipairs(descendants) do
        local isJoint = joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")
        if isJoint and joint.Enabled and ((joint.Part0 == root and joint.Part1 == character:FindFirstChild("LowerTorso")) or (joint.Part1 == root and joint.Part0 == character:FindFirstChild("LowerTorso"))) then rootJoint = true end
        if JOINTS[joint.Name] and isJoint then
            local p0, p1 = joint.Part0, joint.Part1
            if parts[p0] and parts[p1] and joint.Enabled then
                if seen[joint.Name] then return nil, "rig" end
                seen[joint.Name] = true
                local saved = {joint=joint, enabled=joint.Enabled, p0=p0, p1=p1}
                for _, candidate in ipairs(descendants) do
                    if candidate:IsA("BallSocketConstraint") and candidate.Attachment0 and candidate.Attachment1 then
                        local a,b = candidate.Attachment0.Parent,candidate.Attachment1.Parent
                        if (a==p0 and b==p1) or (a==p1 and b==p0) then
                            if saved.socket then return nil, "rig" end
                            saved.socket, saved.socketEnabled = candidate, candidate.Enabled
                        end
                    end
                end
                table.insert(state.joints, saved)
            end
        end
    end
    -- Fail closed for custom/advanced rigs or incomplete character loading.
    if not rootJoint or #state.joints ~= 14 then return nil, "rig" end
    local function create(class, parent)
        local object = Instance.new(class)
        table.insert(state.created, object)
        object.Name = "BR_Ragdoll_" .. class
        object.Parent = parent
        return object
    end
    local ok, err = pcall(function()
        humanoid.RequiresNeck = false
        humanoid.AutoRotate = false
        humanoid.PlatformStand = true
        humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        humanoid.EvaluateStateMachine = false
        for _, saved in ipairs(state.joints) do
            local joint = saved.joint
            if saved.socket then
                saved.socket.Enabled = true
            else
                local a = create("Attachment", saved.p0)
                local b = create("Attachment", saved.p1)
                a.CFrame, b.CFrame = joint.C0, joint.C1
                local socket = create("BallSocketConstraint", saved.p0)
                socket.Attachment0, socket.Attachment1 = a, b
                socket.LimitsEnabled, socket.UpperAngle = true, JOINTS[joint.Name]
                socket.TwistLimitsEnabled, socket.TwistLowerAngle, socket.TwistUpperAngle = true, -30, 30
            end
            joint.Enabled = false
        end
        for _, saved in ipairs(state.parts) do
            saved.part.CollisionGroup = GROUP
            saved.part.CanCollide = saved.part ~= root
        end
        for _, assembly in ipairs(assemblies(state.parts)) do
            assert(assembly:CanSetNetworkOwnership(), "ownership unavailable")
            assembly:SetNetworkOwner(nil)
        end
    end)
    if not ok then
        Ragdoll.restore(state)
        warn("[BR P03] Ragdoll rollback:", err)
        return nil, "rig"
    end
    return state
end
return table.freeze(Ragdoll)
