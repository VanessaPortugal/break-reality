-- P02: one bounded activation per cube; authoritative server only.
local Effects = {}
local FORCE = "BR_Force"
local ATTACHMENT = "BR_Attachment"

function Effects.clear(state)
    state.token += 1
    local cube = state.cube
    for _, child in cube:GetChildren() do
        if child.Name == FORCE or child.Name == ATTACHMENT then child:Destroy() end
    end
    cube.CustomPhysicalProperties = nil
end

function Effects.park(state)
    Effects.clear(state)
    local cube = state.cube
    cube.Anchored = true
    cube.CFrame = CFrame.new(state.home)
    cube.AssemblyLinearVelocity = Vector3.zero
    cube.AssemblyAngularVelocity = Vector3.zero
end

function Effects.activate(state, recipe, bounce)
    Effects.park(state)
    local cube = state.cube
    if recipe.elastic then
        cube.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, bounce, 1, 100)
    end
    cube.Anchored = false
    local canSet = cube:CanSetNetworkOwnership()
    if not canSet then Effects.park(state); return false end
    cube:SetNetworkOwner(nil)
    local mass = cube.AssemblyMass
    if recipe.gravityDuration > 0 then
        local attachment = Instance.new("Attachment")
        attachment.Name = ATTACHMENT
        attachment.Parent = cube
        local force = Instance.new("VectorForce")
        force.Name = FORCE
        force.Attachment0 = attachment
        force.RelativeTo = Enum.ActuatorRelativeTo.World
        force.ApplyAtCenterOfMass = true
        force.Force = Vector3.new(0, mass * workspace.Gravity, 0)
        force.Parent = cube
        local token = state.token
        task.delay(recipe.gravityDuration, function()
            if state.token ~= token or not cube.Parent then return end
            -- Only expire gravity; elasticity must survive the floating phase.
            force:Destroy()
            attachment:Destroy()
        end)
    end
    cube:ApplyImpulse(Vector3.new(0, recipe.up, recipe.forward * (state.forwardSign or 1)) * mass)
    return true
end

return table.freeze(Effects)
