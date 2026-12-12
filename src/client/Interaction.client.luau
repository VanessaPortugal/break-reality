-- Native proximity UI is retained; only project prompts are locally filtered.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("BreakReality")
local C=require(shared:WaitForChild("ControlConfig"))
local U=require(shared:WaitForChild("PresentationUI"))
local P=require(shared:WaitForChild("PresentationRules"))
local world=workspace:WaitForChild("BR_Prototype")
local prompts={}
local connections={}
local function connect(signal,fn) local c=signal:Connect(fn); table.insert(connections,c); return c end
local function blocked()
    return player:GetAttribute("BR_LocalMenuOpen")==true or player:GetAttribute("BR_LocalInventoryOpen")==true
        or not P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll"))
        or player:GetAttribute("BR_Inventory")==nil
end
local function refresh()
    local closed=blocked()
    local count=player:GetAttribute("BR_AppliedCount") or 0
    local selected=player:GetAttribute("BR_SelectedApplicable")==true
    for prompt in pairs(prompts) do
        local kind=prompt:GetAttribute("BR_PromptKind")
        local owner=prompt:GetAttribute("BR_OwnerUserId") or 0
        local enabled=C.promptVisible(kind,owner,player.UserId,selected,count,closed)
        if kind=="reset" and not closed and owner==player.UserId then enabled=count>0 or player:GetAttribute("BR_Selected")~="—" end
        prompt.Enabled=enabled==true
    end
end
local function track(item)
    if item:IsA("ProximityPrompt") and item:GetAttribute("BR_PromptKind") then prompts[item]=true; refresh() end
end
connect(world.DescendantAdded,track)
connect(world.DescendantRemoving,function(item) prompts[item]=nil end)
for _,item in ipairs(world:GetDescendants()) do track(item) end
for _,name in ipairs({"BR_LocalMenuOpen","BR_LocalInventoryOpen","BR_DuelMode","BR_Ragdoll","BR_Inventory","BR_Selected","BR_SelectedApplicable","BR_AppliedCount"}) do
    connect(player:GetAttributeChangedSignal(name),refresh)
end
local gui=Instance.new("ScreenGui"); gui.Name="BR_Tutorial"; gui.ResetOnSpawn=false; gui.DisplayOrder=2
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets; gui.ClipToDeviceSafeArea=true; gui.Parent=player:WaitForChild("PlayerGui")
local card=U.panelFrame(gui,"Guide"); card.AnchorPoint=Vector2.new(.5,1); card.Position=UDim2.new(.5,0,1,-82); card.Size=UDim2.new(.64,0,0,76)
local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(380,76); cap.Parent=card
local title=U.label(card,"Title","PRIMEIRO EXPERIMENTO",12); title.TextColor3=U.cyan; title.Position=UDim2.fromOffset(8,3); title.Size=UDim2.new(1,-16,0,20)
local instruction=U.label(card,"Instruction","",14); instruction.Position=UDim2.fromOffset(8,23); instruction.Size=UDim2.new(1,-16,0,48)
local marker=Instance.new("BillboardGui"); marker.Name="BR_GuideMarker"; marker.Size=UDim2.fromOffset(120,42); marker.StudsOffset=Vector3.new(0,4.5,0); marker.AlwaysOnTop=true; marker.MaxDistance=250; marker.Parent=gui
local arrow=U.label(marker,"Arrow","↓ OBJETIVO",14); arrow.TextColor3=U.cyan; arrow.TextStrokeTransparency=.25; arrow.TextXAlignment=Enum.TextXAlignment.Center; arrow.Size=UDim2.fromScale(1,1)
local hidden=false
local previouslyCompleted=false
local initialized=false
local Http=game:GetService("HttpService")
local completedAt=nil
local lastStep=nil
local function guide()
    local step=player:GetAttribute("BR_TutorialStep") or 0
    if not initialized then
        local raw=player:GetAttribute("BR_Inventory")
        if type(raw)=="string" then
            local ok,data=pcall(function() return Http:JSONDecode(raw) end)
            if ok and P.inventory(data) then previouslyCompleted=data.completed.first_activation==true; initialized=true end
        end
    end
    if step~=lastStep then
        if lastStep~=nil then hidden=false end; lastStep=step
        if step==3 then completedAt=os.clock() end
    end
    if player:GetAttribute("BR_LocalGuideToggle") then
        player:SetAttribute("BR_LocalGuideToggle",false)
        if previouslyCompleted then previouslyCompleted=false; hidden=false else hidden=not hidden end
    end
    local visible=not blocked() and not hidden and not previouslyCompleted and (step<3 or (completedAt and os.clock()-completedAt<8))
    card.Visible=visible==true; marker.Enabled=visible==true and step<3
    local target
    if step==0 then
        target=world:FindFirstChild("Source_Elasticity")
        instruction.Text="1/3 • Atravesse a ponte e extraia Elasticidade no núcleo verde (E ou toque)."
    elseif step==1 then
        target=world:FindFirstChild("Console_"..player.UserId)
        instruction.Text="2/3 • Vá à SUA bancada "..tostring(player:GetAttribute("BR_Station") or "—").." e aplique (E ou toque)."
    elseif step==2 then
        target=world:FindFirstChild("Activate_"..player.UserId)
        instruction.Text="3/3 • Acione Ativar (F ou toque). Aguarde a recarga se necessário."
    else instruction.Text="Experimento concluído! Abra Pesquisa (B) para ver descobertas e receitas." end
    marker.Adornee=target and target:IsA("BasePart") and target or nil
    if step==1 and player:GetAttribute("BR_Selected")=="—" then instruction.Text="Extraia ou equipe novamente antes de aplicar na sua bancada."; marker.Adornee=world:FindFirstChild("Source_Elasticity") end
    if step==2 and (player:GetAttribute("BR_AppliedCount") or 0)==0 then instruction.Text="Aplique uma propriedade novamente antes de ativar."; marker.Adornee=world:FindFirstChild("Console_"..player.UserId) end
end
task.spawn(function() while gui.Parent do guide(); task.wait(.25) end end)
script.Destroying:Connect(function()
    for _,c in ipairs(connections) do c:Disconnect() end
    for prompt in pairs(prompts) do if prompt.Parent then prompt.Enabled=true end end
    gui:Destroy()
end)
refresh()
