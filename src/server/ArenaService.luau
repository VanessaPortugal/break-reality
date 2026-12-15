-- One optional 1x1 match per server. No damage, purchases, arbitrary targets or client physics.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicsService = game:GetService("PhysicsService")
local Rules = require(script.Parent:WaitForChild("ArenaRules"))
local ImpactRules = require(script.Parent:WaitForChild("ImpactRules"))
local Ragdoll = require(script.Parent:WaitForChild("RagdollService"))
local Knockback = require(script.Parent:WaitForChild("KnockbackService"))
local shared = ReplicatedStorage:WaitForChild("BreakReality")
local C = require(shared:WaitForChild("WorldConfig"))
local location = C.ARENA
local Combinations = require(shared:WaitForChild("Combinations"))
local Guard=require(script.Parent:WaitForChild("ActionGuard"))
local Protocol=require(script.Parent:WaitForChild("DuelProtocol"))
local Registry=require(script.Parent:WaitForChild("InteractionRegistry"))
local Arena = {}
local match, waiting, gate, ring
local requests = {}
local preloads = {}
local waitingTicket=0
local serial=0
local function ticket() serial+=1; return serial end
local started = false
local GROUP = "BR_Duel"
local function serverTime(deadline)
    return workspace:GetServerTimeNow() + math.max(0, deadline-os.clock())
end
local function attr(p, name, value)
    if p.Parent == Players then p:SetAttribute("BR_Duel"..name, value) end
end
local function tell(p, text) attr(p,"Status",text) end
local function live(p)
    if p.Parent ~= Players then return nil end
    local char = p.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or not root or not root:IsA("BasePart") or hum.Health <= 0
        or root.Anchored or not char.Parent then return nil end
    return char,hum,root
end
local function inside(root)
    local p=root.Position
    return Rules.onRing(C.arenaLocal(p.X,p.Y,p.Z,Rules.CENTER_X,Rules.TOP_Y,Rules.CENTER_Z))
end
local function entry(p)
    if match then
        if match.a.player==p then return match.a,match.b end
        if match.b.player==p then return match.b,match.a end
    end
    return nil
end
function Arena.isActive(p) return entry(p) ~= nil end
function Arena.isEngaged(p) return waiting==p or Arena.isActive(p) end
function Arena.isDown(p) local e=entry(p); return e~=nil and e.down~=nil end
local function snapshot(e, m)
    local p=e.player
    attr(p,"Ticket",m.ticket)
    attr(p,"Phase",m.phase)
    attr(p,"Round",m.round)
    attr(p,"Score",e==m.a and m.sa or m.sb)
    attr(p,"OtherScore",e==m.a and m.sb or m.sa)
    attr(p,"Other",e==m.a and m.b.player.DisplayName or m.a.player.DisplayName)
    attr(p,"Recipe",Combinations.recipes[Rules.KIT[e.kit]].label)
    attr(p,"EndsAt",serverTime(m.deadline))
    attr(p,"AttackAt",serverTime(e.attackAt))
    attr(p,"ProtectedAt",serverTime(e.protectedAt))
    attr(p,"Down",e.down~=nil)
    attr(p,"Mode","match")
end
local function refresh(m)
    snapshot(m.a,m); snapshot(m.b,m)
end
local function clearView(p, mode, message)
    attr(p,"Ticket",mode=="queue" and waitingTicket or 0); attr(p,"Phase","idle"); attr(p,"Down",false)
    attr(p,"Round",0); attr(p,"Score",0); attr(p,"OtherScore",0)
    attr(p,"Other",""); attr(p,"Recipe",""); attr(p,"EndsAt",0)
    attr(p,"AttackAt",0); attr(p,"ProtectedAt",0)
    tell(p,message)
    if mode=="result" then attr(p,"ResultUntil",workspace:GetServerTimeNow()+7) else attr(p,"ResultUntil",0) end
    attr(p,"Mode",mode)
end
local function eligible(p, blocked)
    local char, hum, root=live(p)
    if not char or hum.RigType~=Enum.HumanoidRigType.R15 or hum.Sit or hum.PlatformStand
        or not hum.EvaluateStateMachine or blocked(p) then return false end
    local dist=(root.Position-gate.Position).Magnitude
    return Rules.finite(dist) and dist<=math.min(Rules.QUEUE_RANGE,10)
end
local function upright(root, hum, x,z, top, faceX)
    local h=hum.HipHeight+root.Size.Y*0.5+0.5
    if not Rules.finite(h) then h=4 end
    local pos=Vector3.new(x,top+math.clamp(h,3,12),z)
    return CFrame.lookAt(pos,pos+Vector3.new(faceX,0,0))
end
local function move(e, cf)
    local char,_,root=live(e.player)
    if char~=e.char or not root then return false end
    local relative=root.CFrame:ToObjectSpace(char:GetPivot())
    char:PivotTo(cf*relative)
    Guard.rebase(e.player)
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    return true
end
local function restoreDown(e, cf)
    local state=e.down
    if not state then return true end
    e.down=nil
    local ok, err=pcall(Ragdoll.restore,state,cf)
    Guard.rebase(e.player)
    if not ok then
        warn("[BR P04] Ragdoll restore failed:",err)
        local p=e.player
        if p.Parent==Players and p.Character==state.character and state.humanoid.Health>0 then
            task.spawn(function()
                if p.Parent==Players and p.Character==state.character then
                    pcall(function() p:LoadCharacterAsync() end)
                end
            end)
        end
    end
    return ok
end
local function classify(e)
    for _, part in ipairs(e.char:GetDescendants()) do
        if part:IsA("BasePart") and not e.groups[part] then
            e.groups[part]=part.CollisionGroup
            part.CollisionGroup=GROUP
        end
    end
end
local function undoGroups(e)
    if e.parts then e.parts:Disconnect(); e.parts=nil end
    for part,group in pairs(e.groups) do
        if part.Parent then part.CollisionGroup=group end
    end
    -- Newly inserted body/accessory parts can be classified by the P03 watcher.
    if e.char.Parent then
        for _, part in ipairs(e.char:GetDescendants()) do
            if part:IsA("BasePart") and (part.CollisionGroup==GROUP or part.CollisionGroup=="BR_Ragdoll") then
                part.CollisionGroup="BR_Avatars"
            end
        end
    end
end
local function exit(e, message, moveBack)
    restoreDown(e)
    local ok,err=pcall(function()
        undoGroups(e)
        local char,hum,root=live(e.player)
        if moveBack and e.entered and char and char==e.char then
            move(e,upright(root,hum,C.GATE.x+(e.side*4),C.GATE.returnZ,C.GATE.returnY,1))
        end
    end)
    if not ok then
        warn("[BR] Exit cleanup:",err)
        local p=e.player
        if p.Parent==Players and p.Character==e.char then task.spawn(function() if p.Parent==Players and p.Character==e.char then pcall(function() p:LoadCharacterAsync() end) end end) end
    end
    clearView(e.player,"result",message)
end
local function endMatch(m, winner, reason)
    if match~=m then return end
    match=nil -- invalidate requests before cleanup
    local aScore=tostring(m.sa).." x "..tostring(m.sb)
    local bScore=tostring(m.sb).." x "..tostring(m.sa)
    local aText=winner=="a" and "Vitória!" or (winner=="b" and "Derrota." or "Empate.")
    local bText=winner=="b" and "Vitória!" or (winner=="a" and "Derrota." or "Empate.")
    exit(m.a,aText.." Placar "..aScore.." (você x adversário). "..reason,true)
    exit(m.b,bText.." Placar "..bScore.." (você x adversário). "..reason,true)
end
local function valid(e)
    local char,hum,root=live(e.player)
    return char==e.char and hum~=nil and root~=nil
end
local function positionRound(e)
    local char,hum,root=live(e.player)
    if not char or char~=e.char then return false end
    local target=upright(root,hum,location.x+e.side*9,location.z,location.floor,-e.side)
    if not restoreDown(e,target) then return false end
    classify(e)
    if not e.parts then
        e.parts=e.char.DescendantAdded:Connect(function(part)
            if part:IsA("BasePart") then
                e.groups[part]=e.groups[part] or "BR_Avatars"
                part.CollisionGroup=GROUP
            end
        end)
    end
    local moved=move(e,target)
    if moved then e.entered=true end
    return moved
end
local function startRound(m)
    local a,b=positionRound(m.a),positionRound(m.b)
    if not a or not b then
        endMatch(m,a and "a" or (b and "b" or "draw"),"Personagem indisponível.")
        return
    end
    local now=os.clock()
    m.phase="round"
    m.deadline=now+Rules.ROUND_SECONDS
    for _,e in ipairs({m.a,m.b}) do
        e.attackAt=now+Rules.SPAWN_GRACE
        e.protectedAt=now+Rules.SPAWN_GRACE
        tell(e.player,"Round "..m.round..": proteção inicial de 3s.")
    end
    refresh(m)
end
local function newEntry(p,side)
    return {player=p,char=p.Character,side=side,kit=1,groups={},attackAt=0,protectedAt=0}
end
local function beginMatch(a,b)
    local m={a=newEntry(a,-1),b=newEntry(b,1),sa=0,sb=0,round=1,phase="preparing",deadline=os.clock()+8,ticket=ticket(),readyA=false,readyB=false}
    match=m; waiting=nil; waitingTicket=0
    tell(a,"Preparando arena…"); tell(b,"Preparando arena…"); refresh(m)
    -- Preload is best effort; authoritative eligibility and deadline are checked again.
    local function prepare(e,flag)
        preloads[e.player]=m
        task.spawn(function()
            pcall(function() e.player:RequestStreamAroundAsync(Vector3.new(location.x,location.floor,location.z),4) end)
            if preloads[e.player]==m then preloads[e.player]=nil end
            if match==m then m[flag]=true end
        end)
    end
    prepare(m.a,"readyA"); prepare(m.b,"readyB")
end
local MissionInventory=require(script.Parent:WaitForChild("InventoryService"))
local function scoreRound(m,result)
    if valid(m.a) and valid(m.b) then MissionInventory.mission(m.a.player,"a03_duel");MissionInventory.mission(m.b.player,"a03_duel") end
    local nextState=Rules.advance(m.round,m.sa,m.sb,result)
    m.sa,m.sb=nextState.a,nextState.b
    if nextState.done then endMatch(m,nextState.winner,"Partida encerrada."); return end
    m.phase="intermission"
    m.deadline=os.clock()+Rules.INTERMISSION
    m.round=nextState.nextRound
    -- Return both immediately, without damage/death or losing inventory.
    local a,b=positionRound(m.a),positionRound(m.b)
    if not a or not b then endMatch(m,a and "a" or (b and "b" or "draw"),"Personagem indisponível."); return end
    for _,e in ipairs({m.a,m.b}) do tell(e.player,"Próximo round em 2s.") end
    refresh(m)
end
local function attack(m,a,b)
    local _,ah,ar=live(a.player)
    local bc,bh,br=live(b.player)
    if not ar or not br or not ah or not bh or not valid(a) or not valid(b) or not Guard.allowed(a.player) then return end
    if ah.Sit or bh.Sit or ah.PlatformStand or bh.PlatformStand then return end
    local now=os.clock()
    if now>=m.deadline then return end
    local direction=br.Position-ar.Position
    local allowed,reason=Rules.canAttack(now,m.phase,a.attackAt,b.protectedAt,a.down~=nil,b.down~=nil,direction.Magnitude,inside(ar),inside(br))
    if not allowed then
        local hints={outside="Somente durante o round e dentro da arena.",protected="Jogador protegido ou em recuperação.",cooldown="Aguarde a recarga.",range="Aproxime-se do adversário."}
        tell(a.player,hints[reason] or "Ataque recusado.")
        return
    end
    if Vector3.new(direction.X,0,direction.Z).Magnitude<0.1 then tell(a.player,"Afaste-se um pouco."); return end
    -- Commit cooldown before attempting the physical effect.
    a.attackAt=now+Rules.ATTACK_COOLDOWN
    local recipe=Combinations.recipes[Rules.KIT[a.kit]]
    local profile=ImpactRules.profile(recipe)
    if not profile then snapshot(a,m); return end
    local began,state=pcall(Ragdoll.begin,bc,bh,br)
    if not began then
        warn("[BR P04] Ragdoll begin failed:",state)
        if b.player.Parent==Players and b.player.Character==bc then
            task.spawn(function()
                if b.player.Parent==Players and b.player.Character==bc then pcall(function() b.player:LoadCharacterAsync() end) end
            end)
        end
        endMatch(m,"draw","Falha de preparação física."); return
    end
    if not state then tell(a.player,"Rig do adversário incompatível."); snapshot(a,m); return end
    state.ends=now+profile.duration
    state.started=now; state.profile=profile; state.direction=direction
    state.bounced=false
    b.down=state
    b.protectedAt=state.ends+Rules.HIT_IMMUNITY
    local ok,applied=pcall(Knockback.apply,state,profile,direction)
    if not ok or not applied then
        if not restoreDown(b) then endMatch(m,"draw","Falha de recuperação."); return end
        tell(a.player,"Impacto cancelado.")
    else
        tell(a.player,"Impacto: "..recipe.label)
        tell(b.player,"Recebeu: "..recipe.label)
    end
    refresh(m)
end
local function tickDown(m,e,now)
    local state=e.down
    if not state then return true end
    if now>=state.ends then
        local p=state.root.Position
        local x=math.clamp(p.X,location.x-Rules.HALF+1,location.x+Rules.HALF-1)
        local z=math.clamp(p.Z,location.z-Rules.HALF+1,location.z+Rules.HALF-1)
        if not restoreDown(e,upright(state.root,state.humanoid,x,z,location.floor,-e.side)) then return false end
        e.protectedAt=now+Rules.HIT_IMMUNITY
        tell(e.player,"Recuperado. Proteção breve.")
        snapshot(e,m)
        return true
    end
    local ok,validVelocity=pcall(Knockback.limit,state)
    if not ok or not validVelocity then return false end
    if state.profile.elastic and not state.bounced and now-state.started>0.35 and state.root.AssemblyLinearVelocity.Y < -5 then
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances={ring}
        if workspace:Raycast(state.root.Position,Vector3.new(0,-4,0),params) then
            state.bounced=true
            local good,applied=pcall(Knockback.apply,state,{up=12,forward=8},state.direction)
            if not good or not applied then return false end
        end
    end
    return true
end
local function makePart(parent,name,size,pos,color)
    local p=Instance.new("Part")
    p.Name,p.Size,p.Position,p.Color=name,size,pos,color
    p.Anchored=true; p.Parent=parent
    return p
end
function Arena.start(world, blocked, impactActive)
    assert(not started,"Arena already started")
    started=true
    if not PhysicsService:IsCollisionGroupRegistered(GROUP) then PhysicsService:RegisterCollisionGroup(GROUP) end
    for _,other in ipairs({GROUP,"BR_Avatars","BR_Ragdoll","BR_Cubes"}) do
        if PhysicsService:IsCollisionGroupRegistered(other) then PhysicsService:CollisionGroupSetCollidable(GROUP,other,false) end
    end
    local folder=Instance.new("Model")
    folder.Name="P04_Arena"; folder.ModelStreamingMode=Enum.ModelStreamingMode.Persistent; folder.Parent=world
    gate=makePart(folder,"DuelGate",Vector3.new(8,1,8),Vector3.new(C.GATE.x,C.GATE.y,C.GATE.z),Color3.fromRGB(255,145,66))
    assert(location.half==Rules.HALF,"arena competitive dimensions changed")
    ring=makePart(folder,"DuelRing",Vector3.new(Rules.HALF*2,1,Rules.HALF*2),Vector3.new(location.x,location.floor-0.5,location.z),Color3.fromRGB(34,40,51))
    ring.Transparency=1
    local line=makePart(folder,"CenterLine",Vector3.new(0.2,0.05,Rules.HALF*2),Vector3.new(location.x,location.floor+0.03,location.z),Color3.fromRGB(230,230,235))
    line.CanCollide=false; line.CanTouch=false; line.CanQuery=false
    for _,side in ipairs({-1,1}) do
        local marker=makePart(folder,"SpawnMark",Vector3.new(5,0.05,5),Vector3.new(location.x+side*9,location.floor+0.04,location.z),side<0 and Color3.fromRGB(0,229,255) or Color3.fromRGB(255,139,53))
        marker.CanCollide=false; marker.CanTouch=false; marker.CanQuery=false
    end
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText="Entrar na fila"; prompt.ObjectText="Arena PvP opcional 1x1"
    prompt.MaxActivationDistance=math.min(Rules.QUEUE_RANGE,10)
    prompt:SetAttribute("BR_PromptKind","gate"); prompt:SetAttribute("BR_OwnerUserId",0)
    prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton; prompt.ClickablePrompt=true
    prompt.KeyboardKeyCode=Enum.KeyCode.E
    prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
    prompt.RequiresLineOfSight=false
    prompt.Parent=gate
    Registry.register("DuelGate",prompt,gate,0,math.min(Rules.QUEUE_RANGE,10))
    local remote=Instance.new("RemoteEvent")
    remote.Name="BR_DuelAction"
    remote.Parent=shared
    local function request(p)
        if p.Parent~=Players then return false end
        local now=os.clock()
        if now-(requests[p] or -math.huge)<Rules.REQUEST_INTERVAL then return false end
        requests[p]=now; return true
    end
    prompt.Triggered:Connect(function(p)
        if not request(p) or preloads[p] or not Registry.allowed("DuelGate",p,gate,prompt) or Arena.isActive(p) or not eligible(p,blocked) or not Guard.allowed(p) then return end
        if match then clearView(p,"result","Arena ocupada. Tente depois."); return end
        if waiting==p then clearView(p,"queue","Aguardando adversário."); return end
        if waiting and not eligible(waiting,blocked) then clearView(waiting,"idle","Fila cancelada."); waiting=nil end
        if waiting then beginMatch(waiting,p)
        else waiting=p; waitingTicket=ticket(); clearView(p,"queue","Aguardando adversário. Permaneça no portal.") end
    end)
    remote.OnServerEvent:Connect(function(p,action,received,...)
        if not request(p) then return end
        local a,b=entry(p)
        local expected=a and match.ticket or (waiting==p and waitingTicket or 0)
        if not Protocol.intent(action,received,expected,select("#",...)) then return end
        if action=="leave" then
            if waiting==p then waiting=nil; clearView(p,"idle","Fila cancelada.") end
            if a then endMatch(match,a==match.a and "b" or "a","Desistência.") end
            return
        end
        if not a or not match or match.phase~="round" or not valid(a) or a.down or blocked(p) then return end
        if action=="cycle" then a.kit=Rules.nextKit(a.kit); snapshot(a,match)
        elseif action=="attack" then
            local m=match
            local ok,err=pcall(attack,m,a,b)
            if not ok then warn("[BR P04] Attack failed:",err); endMatch(m,"draw","Impacto interrompido.") end
        end
    end)
    Players.PlayerRemoving:Connect(function(p)
        requests[p]=nil
        if waiting==p then waiting=nil end
        local a=entry(p)
        if a then endMatch(match,a==match.a and "b" or "a","Adversário desconectado.") end
    end)
    local elapsed, intrusionElapsed=0,0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        intrusionElapsed+=dt
        if elapsed<0.1 then return end
        elapsed=0
        if waiting and not eligible(waiting,blocked) then clearView(waiting,"idle","Fila cancelada."); waiting=nil end
        if intrusionElapsed>=0.5 then
            intrusionElapsed=0
            for _, p in ipairs(Players:GetPlayers()) do
                if not Arena.isActive(p) and not (impactActive and impactActive(p)) then
                    local char,hum,root=live(p)
                    if char and Rules.nearRing(C.arenaLocal(root.Position.X,root.Position.Y,root.Position.Z,Rules.CENTER_X,Rules.TOP_Y,Rules.CENTER_Z)) then
                        local ok,err=pcall(move,{player=p,char=char},upright(root,hum,C.GATE.x,C.GATE.returnZ,C.GATE.returnY,1))
                        if not ok then warn("[BR P04] Intruder recovery:",err) end
                    end
                end
            end
        end
        local m=match
        if not m then return end
        local ok,err=pcall(function()
            local a,b=valid(m.a),valid(m.b)
            if not a or not b then endMatch(m,a and "a" or (b and "b" or "draw"),"Personagem reiniciado."); return end
            local now=os.clock()
            if m.phase=="preparing" then
                if not eligible(m.a.player,blocked) or not eligible(m.b.player,blocked) then endMatch(m,"draw","Preparação cancelada."); return end
                if now>=m.deadline then endMatch(m,"draw","Tempo de preparação excedido."); return end
                if Protocol.ready(m.readyA,m.readyB,now,m.deadline)=="start" then
                    if not Guard.allowed(m.a.player) or not Guard.allowed(m.b.player) then endMatch(m,"draw","Posição de entrada indisponível."); return end
                    startRound(m)
                end
                return
            end
            if blocked(m.a.player) or blocked(m.b.player) then endMatch(m,"draw","Perfil ou estado indisponível."); return end
            if m.phase=="intermission" then
                if now>=m.deadline then startRound(m) end
                return
            end
            if m.phase~="round" then return end
            local _,_,ar=live(m.a.player)
            local _,_,br=live(m.b.player)
            local result=Rules.roundResult(inside(ar),inside(br),now>=m.deadline)
            if result then scoreRound(m,result); return end
            if not tickDown(m,m.a,now) or not tickDown(m,m.b,now) then endMatch(m,"draw","Recuperação interrompida."); return end
        end)
        if not ok then warn("[BR P04] Arena update:",err); endMatch(m,"draw","Erro de segurança; duelo encerrado.") end
    end)
end
return table.freeze(Arena)
