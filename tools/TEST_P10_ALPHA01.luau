-- Studio Command Bar, Edit mode, after INSTALL_P10_ALPHA01; also a future headless engine smoke task.
-- No gameplay start, character spawning, publication or HTTP requests.
local rs = game:GetService("ReplicatedStorage"):FindFirstChild("BreakReality")
local ss = game:GetService("ServerScriptService"):FindFirstChild("BreakReality")
local sp = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
assert(rs and ss and sp, "Install P10_ALPHA01 first")
local cf = sp:FindFirstChild("BreakReality")
assert(cf and cf:FindFirstChild("HUD") and cf.HUD:IsA("LocalScript"), "HUD missing")
assert(cf:FindFirstChild("Arena") and cf.Arena:IsA("LocalScript"), "Arena HUD missing")
assert(cf:FindFirstChild("Inventory") and cf.Inventory:IsA("LocalScript"), "Inventory HUD missing")
assert(cf:FindFirstChild("Graphics") and cf.Graphics:IsA("LocalScript"), "Graphics control missing")
assert(cf:FindFirstChild("Effects") and cf.Effects:IsA("LocalScript"), "Effects adapter missing")
assert(cf:FindFirstChild("Interaction") and cf.Interaction:IsA("LocalScript"), "Interaction guide missing")
assert(cf:FindFirstChild("InputAudit") and cf.InputAudit:IsA("LocalScript"), "Input audit missing")
assert(ss:FindFirstChild("Prototype") and ss.Prototype:IsA("Script"), "Server bootstrap missing")
local modules = {}
local count = 0
for _, spec in ipairs({{rs,"Properties"},{rs,"Combinations"},{ss,"PhysicsEffects"},{ss,"ImpactRules"},{ss,"RagdollService"},{ss,"KnockbackService"},{ss,"ImpactService"},{ss,"ArenaRules"},{ss,"ArenaService"},{ss,"ProgressionRules"},{ss,"InventoryService"},{rs,"InventoryPresentation"},{rs,"WorldConfig"},{ss,"ArchitectureKit"},{ss,"WorldPlan"},{ss,"WorldBuilder"},{rs,"PresentationRules"},{rs,"PresentationUI"},{rs,"AudioPresentation"},{ss,"PersistenceRules"},{ss,"ProfileSession"},{ss,"MemoryProfileStore"},{ss,"PersistenceService"},{rs,"ControlConfig"},{ss,"SecurityRules"},{ss,"ActionGuard"},{ss,"DuelProtocol"},{ss,"InteractionRegistry"},{ss,"StationAllocation"},{ss,"RegionService"},{rs,"RegionConfig"},{ss,"AlphaAccess"},{ss,"AlphaSession"},{ss,"AlphaWorld"}}) do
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
local config=modules.WorldConfig
local plan=modules.WorldPlan.build(config,modules.ArchitectureKit)
assert(plan.count+3+config.GAMEPLAY_RESERVE<=config.STATIC_BUDGET,"World budget exceeded")
assert(config.STATION_COUNT==8 and config.ARENA.half*2==40,"Gameplay dimensions changed")
assert(arena.onRing(config.arenaLocal(config.ARENA.x,config.ARENA.floor+3,config.ARENA.z,200,10,0)))
assert(rules.inZone(config.impactLocal(config.ZONES.TRAIN.x,config.ZONES.TRAIN.floor+3,config.ZONES.TRAIN.z)))
local presentation=modules.PresentationRules
for _,id in ipairs(progress.PROPERTIES) do assert(#presentation.components(id)==1 and presentation.ART_LABELS[id]) end
for _,id in ipairs(progress.RECIPES) do assert(#presentation.components(id)==2 and presentation.ART_LABELS[id]) end
assert(presentation.LIMIT==64 and presentation.nextQuality("low")=="medium")
for key in pairs(modules.AudioPresentation.cues) do assert(modules.AudioPresentation.resolve(key)==nil,"Unauthorized audio") end
local arenaDecor=0
for _,part in ipairs(plan.parts) do
    if string.sub(part.name,1,5)=="Arena" then
        assert(part.kind=="decor" or part.kind=="detail","Arena finish changed physical geometry")
        arenaDecor+=1
    end
end
assert(arenaDecor==16,"Missing arena visual trim")
local d=modules.PersistenceRules
assert(d.LIVE_ENABLED==false,"Live gate must remain closed for experimental build")
local mem=modules.MemoryProfileStore.new(d.copy)
local fake=modules.ProfileSession.new(d,mem,function() return 1000 end,function() return true end,progress.new)
local session=assert(fake.open("synthetic:smoke","test"))
assert(progress.discover(session.profile,"Elasticity"))
assert(fake.flush(session,true))
local again=assert(fake.open("synthetic:smoke","test2"))
assert(again.profile.xp==35 and not progress.discover(again.profile,"Elasticity"))
assert(fake.flush(again,true))
local controls=modules.ControlConfig
assert(controls.KEYS.inventory=="B" and not controls.visible("apply",100,200,true,0,false))
assert(controls.advance(0,"extract",0)==1 and controls.advance(4,"activate",2)==5)
local rc=modules.RegionConfig
assert(rc.TARGET_HALF*2==1536 and #rc.PACKAGES==0)
local alloc=modules.StationAllocation.new(1)
assert(alloc.claim("a")==1 and alloc.claim("b")==nil)
assert(alloc.release("a",function() return true end)=="b" and alloc.claim("b")==1)
local visual=Instance.new("Model")
local part=Instance.new("Part")
part.Parent=visual
local copy=assert(modules.RegionService.cloneVisual(visual,2))
local cloned=assert(copy:FindFirstChildWhichIsA("BasePart",true))
assert(cloned.Anchored and not cloned.CanCollide and not cloned.CanTouch and not cloned.CanQuery)
copy:Destroy()
local unsafe=Instance.new("Script")
unsafe.Parent=visual
assert(not modules.RegionService.cloneVisual(visual,2))
visual:Destroy()
assert(modules.AlphaAccess.allowed(true,nil,0,0,-1))
assert(not modules.AlphaAccess.allowed(false,nil,1,2,3))
assert(type(modules.AlphaWorld.build)=="function")
assert(cf:FindFirstChild("R5WorldFX"),"R5 FX missing")
assert(count==34,"Unexpected module count")
print("BR_P10_ALPHA01_ENGINE_SMOKE_OK modules="..count.." recipes="..recipes)
