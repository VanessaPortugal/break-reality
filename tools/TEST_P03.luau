-- Studio Command Bar, Edit mode, after INSTALL_P03; also a future headless engine smoke task.
-- No gameplay start, character spawning, publication or HTTP requests.
local rs = game:GetService("ReplicatedStorage"):FindFirstChild("BreakReality")
local ss = game:GetService("ServerScriptService"):FindFirstChild("BreakReality")
local sp = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
assert(rs and ss and sp, "Install P03 first")
local cf = sp:FindFirstChild("BreakReality")
assert(cf and cf:FindFirstChild("HUD") and cf.HUD:IsA("LocalScript"), "HUD missing")
assert(ss:FindFirstChild("Prototype") and ss.Prototype:IsA("Script"), "Server bootstrap missing")
local modules = {}
local count = 0
for _, spec in ipairs({{rs,"Properties"},{rs,"Combinations"},{ss,"PhysicsEffects"},{ss,"ImpactRules"},{ss,"RagdollService"},{ss,"KnockbackService"},{ss,"ImpactService"}}) do
    local m = spec[1]:FindFirstChild(spec[2])
    assert(m and m:IsA("ModuleScript"), "Missing module "..spec[2])
    modules[spec[2]] = require(m)
    assert(type(modules[spec[2]]) == "table", "Bad module "..spec[2])
    count += 1
end
local rules, combos = modules.ImpactRules, modules.Combinations
local recipes = 0
for _, recipe in pairs(combos.recipes) do
    local profile = assert(rules.profile(recipe))
    assert(profile.up^2 + profile.forward^2 <= rules.MAX_LINEAR^2, "Unbounded profile")
    recipes += 1
end
assert(recipes == 6, "Missing recipe")
assert(not rules.inZone(0,3,-30), "Spawn not protected")
assert(not rules.inZone(0,3,3), "Lab not protected")
assert(rules.inZone(0,3,112), "Impact zone missing")
assert(type(modules.RagdollService.begin)=="function" and type(modules.RagdollService.restore)=="function")
assert(type(modules.KnockbackService.apply)=="function" and type(modules.ImpactService.start)=="function")
print("BR_P03_ENGINE_SMOKE_OK modules="..count.." recipes="..recipes)
