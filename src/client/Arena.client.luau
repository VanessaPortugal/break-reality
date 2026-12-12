-- Client intent only; no target, vectors, score, cooldown or recipe ID sent.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local remote=shared:WaitForChild("BR_DuelAction")
local U=require(shared:WaitForChild("PresentationUI"))
local P=require(shared:WaitForChild("PresentationRules"))
local gui=Instance.new("ScreenGui")
gui.Name="BR_DuelHUD"
gui.ResetOnSpawn=false
gui.DisplayOrder=6
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; gui.ClipToDeviceSafeArea=true
gui.Parent=player:WaitForChild("PlayerGui")

local panel=Instance.new("Frame")
panel.Name="Panel"
panel.AnchorPoint=Vector2.new(0.5,0)
panel.Position=UDim2.new(0.5,0,0,8)
panel.Size=UDim2.new(0.94,0,0.27,0)
panel.BackgroundColor3=U.bg
panel.BackgroundTransparency=0.1
panel.Parent=gui
local limit=Instance.new("UISizeConstraint")
limit.MaxSize=Vector2.new(680,148)
limit.Parent=panel
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,6)
corner.Parent=panel
local stroke=Instance.new("UIStroke"); stroke.Color=U.cyan; stroke.Thickness=1; stroke.Parent=panel
local score=U.label(panel,"Score","",27)
score.Font=Enum.Font.GothamBold; score.TextXAlignment=Enum.TextXAlignment.Center
score.Position=UDim2.fromOffset(8,24); score.Size=UDim2.new(1,-16,0,32)
local clock=U.label(panel,"Clock","",13); clock.TextColor3=U.cyan; clock.TextXAlignment=Enum.TextXAlignment.Center
clock.Position=UDim2.fromOffset(8,3); clock.Size=UDim2.new(1,-16,0,22)
local label=Instance.new("TextLabel")
label.BackgroundTransparency=1
label.Size=UDim2.new(1,-16,1,-60)
label.Position=UDim2.fromOffset(8,58)
label.TextColor3=U.text
label.Font=Enum.Font.GothamMedium
label.TextSize=13
label.TextScaled=false
label.TextWrapped=true
label.Parent=panel
local textLimit=Instance.new("UITextSizeConstraint")
textLimit.MinTextSize=10; textLimit.MaxTextSize=16
textLimit.Parent=label

local buttons=Instance.new("Frame")
buttons.AnchorPoint=Vector2.new(0.5,1)
buttons.Position=UDim2.new(0.5,0,1,-14)
buttons.Size=UDim2.new(0.54,0,0,50)
buttons.BackgroundTransparency=1
buttons.Parent=gui
local buttonLimit=Instance.new("UISizeConstraint")
buttonLimit.MinSize=Vector2.new(150,50)
buttonLimit.MaxSize=Vector2.new(330,50)
buttonLimit.Parent=buttons
local row=Instance.new("UIListLayout")
row.FillDirection=Enum.FillDirection.Horizontal
row.HorizontalAlignment=Enum.HorizontalAlignment.Center
row.VerticalAlignment=Enum.VerticalAlignment.Center
row.Padding=UDim.new(0,5)
row.Parent=buttons

local function send(action)
    if action=="cycle" and (player:GetAttribute("BR_DuelPhase")~="round" or player:GetAttribute("BR_DuelDown")==true) then return end
    if action=="attack" and (player:GetAttribute("BR_DuelPhase")~="round" or player:GetAttribute("BR_DuelDown")==true or P.remaining(player:GetAttribute("BR_DuelAttackAt"),workspace:GetServerTimeNow())>0) then return end
    local mode=player:GetAttribute("BR_DuelMode")
    if mode=="match" or (mode=="queue" and action=="leave") then
        local ticket=player:GetAttribute("BR_DuelTicket")
        if type(ticket)=="number" and ticket>0 then remote:FireServer(action,ticket) end
    end
end
local function button(text,action,color,order)
    local b=Instance.new("TextButton")
    b.Name=action; b.Selectable=true
    b.Text=text; b.TextColor3=Color3.fromRGB(255,255,255)
    b.Font=Enum.Font.GothamBold
    b.TextScaled=true; b.TextWrapped=true
    b.Size=UDim2.new(1/3,-4,1,0)
    b.BackgroundColor3=color
    b.LayoutOrder=order
    b.Parent=buttons
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=b
    local l=Instance.new("UITextSizeConstraint"); l.MinTextSize=10; l.MaxTextSize=16; l.Parent=b
    b.Activated:Connect(function() send(action) end)
    return b
end
local cycle=button("Poder (Q)","cycle",U.edge,1)
local hit=button("Impacto (G)","attack",Color3.fromRGB(172,85,31),2)
local leave=button("Sair (L)","leave",U.edge,3)
local function timeLeft(name)
    return P.remaining(player:GetAttribute(name),workspace:GetServerTimeNow())
end
local function refresh()
    local mode=player:GetAttribute("BR_DuelMode")
    local inMatch=mode=="match"
    local queued=mode=="queue"
    local result=mode=="result" and timeLeft("BR_DuelResultUntil")>0
    gui.Enabled=inMatch or queued or result
    if not gui.Enabled then return end
    -- Keep queue/result panel below the laboratory HUD; match uses the top.
    panel.Position=inMatch and UDim2.new(0.5,0,0,8) or UDim2.new(0.5,0,0.36,0)
    panel.Size=inMatch and UDim2.new(0.94,0,0,132) or UDim2.new(0.88,0,0,98)
    score.Visible=inMatch; clock.Visible=inMatch
    label.Position=inMatch and UDim2.fromOffset(8,58) or UDim2.fromOffset(8,8)
    label.Size=inMatch and UDim2.new(1,-16,1,-62) or UDim2.new(1,-16,1,-16)
    buttons.Visible=inMatch or queued
    cycle.Visible=inMatch; hit.Visible=inMatch; leave.Visible=inMatch or queued
    local input=UserInputService.PreferredInput
    cycle.Text=input==Enum.PreferredInput.Gamepad and "Poder (Y)" or (input==Enum.PreferredInput.Touch and "Poder" or "Poder (Q)")
    leave.Text=input==Enum.PreferredInput.KeyboardAndMouse and "Sair (L)" or "Sair"
    local status=tostring(player:GetAttribute("BR_DuelStatus") or "")
    local text
    if inMatch then
        local phase=player:GetAttribute("BR_DuelPhase")
        local ready=phase=="round" and not player:GetAttribute("BR_DuelDown") and timeLeft("BR_DuelAttackAt")<=0
        local canCycle=phase=="round" and not player:GetAttribute("BR_DuelDown")
        cycle.Active=canCycle; cycle.AutoButtonColor=canCycle
        hit.AutoButtonColor=ready
        hit.Active=ready
        hit.Text=ready and (input==Enum.PreferredInput.Gamepad and "Impacto (X)" or (input==Enum.PreferredInput.Touch and "Impacto" or "Impacto (G)")) or "Aguarde"
        local seconds=math.ceil(timeLeft("BR_DuelEndsAt"))
        clock.Text=phase=="preparing" and "PREPARANDO ARENA" or string.format("ARENA 1x1  /  ROUND %s/3  •  %02d:%02d",tostring(player:GetAttribute("BR_DuelRound") or 0),math.floor(seconds/60),seconds%60)
        score.Text=string.format("%s   :   %s",tostring(player:GetAttribute("BR_DuelScore") or 0),tostring(player:GetAttribute("BR_DuelOtherScore") or 0))
        text=string.format("Você × %s   |   %s\nProteção %.1fs • Recarga %.1fs\n%s",
            tostring(player:GetAttribute("BR_DuelOther") or "Adversário"),
            tostring(player:GetAttribute("BR_DuelRecipe") or "—"), timeLeft("BR_DuelProtectedAt"),timeLeft("BR_DuelAttackAt"),status)

    else
        text=(result and "RESULTADO / ARENA 1x1" or "FILA / ARENA 1x1").."\n"..status
    end
    if label.Text~=text then label.Text=text end
    stroke.Color=result and U.amber or U.cyan
end
UserInputService.InputBegan:Connect(function(input,processed)
    if processed or UserInputService:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if key==Enum.KeyCode.Q or key==Enum.KeyCode.ButtonY then send("cycle")
    elseif key==Enum.KeyCode.G or (key==Enum.KeyCode.ButtonX and player:GetAttribute("BR_DuelMode")=="match") then send("attack")
    elseif key==Enum.KeyCode.L then send("leave") end
end)
for _,n in ipairs({"Mode","Phase","Round","Score","OtherScore","Other","Recipe","EndsAt","AttackAt","ProtectedAt","Down","Status","ResultUntil"}) do
    player:GetAttributeChangedSignal("BR_Duel"..n):Connect(refresh)
end
local elapsed=0
local heartbeat=RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt
    if elapsed>=0.1 then elapsed=0; refresh() end
end)
script.Destroying:Connect(function() heartbeat:Disconnect(); gui:Destroy() end)
refresh()
