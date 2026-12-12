-- No client-supplied vectors, force or target; one mass-scaled impulse.
local Rules = require(script.Parent:WaitForChild("ImpactRules"))
local Ragdoll = require(script.Parent:WaitForChild("RagdollService"))
local Knockback = {}
local function validVector(v)
    return Rules.finite(v.X) and Rules.finite(v.Y) and Rules.finite(v.Z)
end
function Knockback.apply(state, profile, direction)
    local roots = Ragdoll.assemblies(state.parts)
    local total = 0
    for _, root in ipairs(roots) do
        if not Rules.finite(root.AssemblyMass) or root.AssemblyMass <= 0 then return false end
        total += root.AssemblyMass
    end
    if direction and (not validVector(direction) or direction.Magnitude < 0.001) then return false end
    local delta = Vector3.new(0, profile.up, profile.forward)
    if direction then
        local flat = Vector3.new(direction.X, 0, direction.Z)
        if flat.Magnitude < 0.001 then return false end
        delta = Vector3.new(0, profile.up, 0) + flat.Unit * profile.forward
    end
    local factor = Rules.impulseScale(total, delta.Magnitude)
    if not factor then return false end
    -- Validate all mass before applying anything. Reset initial velocity, not additive.
    for _, root in ipairs(roots) do
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root:ApplyImpulse(delta * (root.AssemblyMass * factor))
    end
    return true
end
function Knockback.limit(state)
    for _, root in ipairs(Ragdoll.assemblies(state.parts)) do
        local linear, angular = root.AssemblyLinearVelocity, root.AssemblyAngularVelocity
        if not validVector(linear) or not validVector(angular) then return false end
        if linear.Magnitude > Rules.MAX_LINEAR then root.AssemblyLinearVelocity = linear.Unit * Rules.MAX_LINEAR end
        if angular.Magnitude > Rules.MAX_ANGULAR then root.AssemblyAngularVelocity = angular.Unit * Rules.MAX_ANGULAR end
    end
    return true
end
return table.freeze(Knockback)
