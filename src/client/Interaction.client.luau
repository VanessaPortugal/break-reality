-- Native prompt presentation, client-only filtering and a server-confirmed tutorial.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("ControlConfig"))
local U=require(shared:WaitForChild("PresentationUI"))
local P=require(shared:WaitForChild("PresentationRules"))
local world=workspace:WaitForChild("BR_Prototype")
local prompts={}
local signs={}
local connections={}
local function connect(signal,fn) local c=signal:Connect(fn); table.insert(connections,c) end
local function blocked()
    return player:GetAttribute("BR_LocalMenuOpen")==true or player:GetAttribute("BR_LocalInventoryOpen")==true or player:GetAttribute("BR_LocalMissionsOpen")==true
        or not P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll"))
        or player:GetAttribute("BR_Inventory")==nil
end
local function refresh()
    local closed=blocked()
    local count=player:GetAttribute("BR_AppliedCount") or 0
    local applicable=player:GetAttribute("BR_SelectedApplicable")==true
    for prompt in pairs(prompts) do
        local kind=prompt:GetAttribute("BR_PromptKind")
        local owner=prompt:GetAttribute("BR_OwnerUserId") or 0
        local visible=C.visible(kind,owner,player.UserId,applicable,count,closed)
        if kind=="reset" then visible=visible and (count>0 or player:GetAttribute("BR_SelectedKey")~="") end
        prompt.Enabled=visible==true
    end
    for sign in pairs(signs) do
        local parent=sign.Parent
        local owner=parent and parent:GetAttribute("BR_OwnerUserId")
        if owner~=nil then sign.Enabled=owner==player.UserId end
    end
end
local function track(item)
    if item:IsA("ProximityPrompt") and item:GetAttribute("BR_PromptKind") then prompts[item]=true end
    if item:IsA("BillboardGui") and item.Name=="BR_ObjectSign" and item.Parent and (string.sub(item.Parent.Name,1,9)=="Activate_" or string.sub(item.Parent.Name,1,6)=="Reset_") then signs[item]=true end
end
connect(world.DescendantAdded,function(item)
    if item:IsA("ProximityPrompt") or item:IsA("BillboardGui") then
        task.defer(function() if item:IsDescendantOf(world) then track(item); refresh() end end)
    end
end)
connect(world.DescendantRemoving,function(item) prompts[item]=nil; signs[item]=nil end)
for _,item in ipairs(world:GetDescendants()) do track(item) end
for _,name in ipairs({"BR_LocalMenuOpen","BR_LocalInventoryOpen","BR_LocalMissionsOpen","BR_DuelMode","BR_Ragdoll","BR_Inventory","BR_SelectedKey","BR_SelectedApplicable","BR_AppliedCount"}) do
    connect(player:GetAttributeChangedSignal(name),refresh)
end
local gui=Instance.new("ScreenGui"); gui.Name="BR_Tutorial"; gui.ResetOnSpawn=false; gui.DisplayOrder=2
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; gui.ClipToDeviceSafeArea=true; gui.Parent=player:WaitForChild("PlayerGui")
local card=U.panelFrame(gui,"Guide");card.Visible=false
card:SetAttribute("BR_GuideLayoutReady",false)
local guideScale=Instance.new("UIScale");guideScale.Name="BR_GuideScale";guideScale.Parent=card
local title=U.label(card,"Title","PRIMEIRO EXPERIMENTO",12); title.TextColor3=U.cyan; title.Position=UDim2.fromOffset(10,4); title.Size=UDim2.new(1,-20,0,22);title.TextScaled=true
local titleLimit=Instance.new("UITextSizeConstraint");titleLimit.MinTextSize=9;titleLimit.MaxTextSize=13;titleLimit.Parent=title
local instruction=U.label(card,"Instruction","",14); instruction.Position=UDim2.fromOffset(10,27); instruction.Size=UDim2.new(1,-20,1,-34);instruction.TextScaled=true
local textLimit=Instance.new("UITextSizeConstraint");textLimit.MinTextSize=10;textLimit.MaxTextSize=15;textLimit.Parent=instruction
local marker=Instance.new("BillboardGui"); marker.Name="BR_GuideMarker"; marker.Size=UDim2.fromOffset(116,32); marker.StudsOffset=Vector3.new(0,7,0); marker.AlwaysOnTop=true; marker.MaxDistance=250; marker.Parent=gui
local arrow=U.label(marker,"Arrow","↓ OBJETIVO",14); arrow.TextColor3=U.cyan; arrow.TextStrokeTransparency=.25; arrow.TextXAlignment=Enum.TextXAlignment.Center; arrow.Size=UDim2.fromScale(1,1)
local names={Elasticity="Elasticidade",Antigravity="Antigravidade",Propulsion="Propulsão"}
local hidden=false
local lastStep=nil
local completedAt=0
local initialized=false
local Http=game:GetService("HttpService")
local function hint(action)
    local input=UserInputService.PreferredInput
    if input==Enum.PreferredInput.Touch then return "toque no comando" end
    if input==Enum.PreferredInput.Gamepad then return action=="activate" and "Y / triângulo" or "X / quadrado" end
    return C.KEYS[action] or "E"
end
local function update()
    local step=player:GetAttribute("BR_TutorialStep") or 0
    if not initialized then
        local raw=player:GetAttribute("BR_Inventory")
        if type(raw)=="string" then
            local ok,s=pcall(function() return Http:JSONDecode(raw) end)
            if ok and P.inventory(s) then hidden=s.completed.combined_activation==true; initialized=true end
        end
    end
    if step~=lastStep then
        if lastStep~=nil then hidden=false end
        lastStep=step
        if step==5 then completedAt=os.clock() end
    end
    local visible=card:GetAttribute("BR_GuideLayoutReady")==true and not blocked() and not hidden and (step<5 or os.clock()-completedAt<8)
    card.Visible=visible; marker.Enabled=visible and step<5
    if not visible then return end
    local station=player:GetAttribute("BR_Station")
    if not station then
        title.Text="AGUARDANDO BANCADA"; instruction.Text="O laboratório está cheio. Aguarde uma bancada livre."; marker.Adornee=nil; return
    end
    local count=player:GetAttribute("BR_AppliedCount") or 0
    local applied=player:GetAttribute("BR_AppliedKey") or ""
    local goal,id=C.goal(step,count,player:GetAttribute("BR_SelectedKey") or "",player:GetAttribute("BR_SelectedApplicable")==true,applied)
    title.Text=step>=5 and "EXPERIMENTO CONCLUÍDO" or string.format("PRIMEIRO EXPERIMENTO • %d/5",step+1)
    title.TextColor3=step>=5 and U.green or U.cyan
    local target
    if goal=="source" then
        target=world:FindFirstChild("Source_"..id)
        instruction.Text=(step>=3 and "Combine: extraia uma propriedade diferente. " or "Siga o caminho da praça até o laboratório. ")..names[id].." • "..hint("extract")
    elseif goal=="apply" then
        target=world:FindFirstChild("Console_"..player.UserId)
        instruction.Text=(count==1 and "Adicione a segunda propriedade" or "Aplique a propriedade").." na bancada "..station.." • "..hint("apply")
    elseif goal=="activate" then
        target=world:FindFirstChild("Activate_"..player.UserId)
        local ready=P.remaining(player:GetAttribute("BR_ReadyAt"),workspace:GetServerTimeNow())
        instruction.Text=(count==2 and "Ative a combinação!" or "Ative e observe o cubo!").." • "..hint("activate")..(ready>0 and string.format(" • aguarde %.1fs",ready) or "")
    elseif goal=="reset" then
        target=world:FindFirstChild("Reset_"..player.UserId)
        instruction.Text="Reinicie a bancada para começar com uma propriedade • "..hint("reset")
    else instruction.Text="Você combinou e ativou propriedades. Veja suas receitas em Pesquisa." end
    marker.Adornee=target and target:IsA("BasePart") and target or nil
end
connect(player:GetAttributeChangedSignal("BR_LocalGuideToggle"),function()
    hidden=not hidden
    if not hidden and lastStep==5 then completedAt=os.clock() end
    update()
end)
connect(card:GetAttributeChangedSignal("BR_GuideLayoutReady"),update)
connect(UserInputService:GetPropertyChangedSignal("PreferredInput"),update)
task.spawn(function() while gui.Parent do update(); task.wait(.25) end end)
script.Destroying:Connect(function()
    for _,c in ipairs(connections) do c:Disconnect() end
    for prompt in pairs(prompts) do if prompt.Parent then prompt.Enabled=true end end
    for sign in pairs(signs) do if sign.Parent then sign.Enabled=true end end
    gui:Destroy()
end)
refresh()
