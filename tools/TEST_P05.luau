-- Studio Command Bar, Edit mode, after INSTALL_P05; also a future headless engine smoke task.
-- No gameplay start, character spawning, publication or HTTP requests.
local rs = game:GetService("ReplicatedStorage"):FindFirstChild("BreakReality")
local ss = game:GetService("ServerScriptService"):FindFirstChild("BreakReality")
local sp = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
assert(rs and ss and sp, "Install P05 first")
local cf = sp:FindFirstChild("BreakReality")
assert(cf and cf:FindFirstChild("HUD") and cf.HUD:IsA("LocalScript"), "HUD missing")
assert(cf:FindFirstChild("Arena") and cf.Arena:IsA("LocalScript"), "Arena HUD missing")
assert(cf:FindFirstChild("Inventory") and cf.Inventory:IsA("LocalScript"), "Inventory HUD missing")
assert(ss:FindFirstChild("Prototype") and ss.Prototype:IsA("Script"), "Server bootstrap missing")
local modules = {}
local count = 0
for _, spec in ipairs({{rs,"Properties"},{rs,"Combinations"},{ss,"PhysicsEffects"},{ss,"ImpactRules"},{ss,"RagdollService"},{ss,"KnockbackService"},{ss,"ImpactService"},{ss,"ArenaRules"},{ss,"ArenaService"},{ss,"ProgressionRules"},{ss,"InventoryService"},{rs,"InventoryPresentation"}}) do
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
local arena = modules.ArenaRules
assert(#arena.KIT==6 and arena.ROUND_SECONDS==90 and arena.MAX_ROUNDS==3 and arena.WIN_POINTS==2)
for _, id in ipairs(arena.KIT) do assert(combos.recipes[id], "Arena kit recipe missing: "..id) end
assert(type(modules.ArenaService.start)=="function" and type(modules.ArenaService.isActive)=="function")
assert(not arena.onRing(0,3,-30) and not arena.onRing(0,3,112) and arena.onRing(200,13,0))
local progress=modules.ProgressionRules
local profile=progress.new()
assert(profile.schemaVersion==1 and progress.discover(profile,"Elasticity") and progress.equip(profile,"Elasticity"))
assert(progress.activated(profile,"Elasticity") and profile.discovered.Antigravity)
assert(type(modules.InventoryService.start)=="function" and type(modules.InventoryService.export)=="function")
for _,id in ipairs(progress.PROPERTIES) do assert(modules.InventoryPresentation.properties[id] and combos.recipes[id]) end
for _,id in ipairs(progress.RECIPES) do assert(modules.InventoryPresentation.recipes[id] and combos.recipes[id]) end
for _,id in ipairs(progress.CHALLENGES) do assert(modules.InventoryPresentation.challenges[id]) end
print("BR_P05_ENGINE_SMOKE_OK modules="..count.." recipes="..recipes)
