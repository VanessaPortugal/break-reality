-- R03 journal: read-only server snapshot. No reward or purchase remote; HUD BR009 is unchanged.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local shared=game:GetService("ReplicatedStorage"):WaitForChild("BreakReality")
local catalog=require(shared:WaitForChild("QuestCatalogR03"))
local p=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="BR_Missions";gui.ResetOnSpawn=false;gui.DisplayOrder=9;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.Parent=p:WaitForChild("PlayerGui")
local items={};for _,q in ipairs(catalog) do if q.phase=="A" then table.insert(items,q) end end
local function label(parent,content,size)
    local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(235,242,255);l.Font=Enum.Font.Gotham;l.TextSize=size;l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextYAlignment=Enum.TextYAlignment.Top;l.Text=content;l.Parent=parent;return l
end
local panel=Instance.new("Frame");panel.Name="Journal";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.fromScale(.94,.87);panel.BackgroundColor3=Color3.fromRGB(12,24,45);panel.Visible=false;panel.Parent=gui
local cap=Instance.new("UISizeConstraint");cap.MaxSize=Vector2.new(570,620);cap.Parent=panel
local corner=Instance.new("UICorner");corner.Parent=panel
local title=label(panel,"QUEST JOURNAL / VOLT CITY",17);title.Position=UDim2.fromOffset(12,8);title.Size=UDim2.new(1,-96,0,34)
local close=Instance.new("TextButton");close.Text="Close";close.TextColor3=Color3.new(1,1,1);close.BackgroundColor3=Color3.fromRGB(27,57,85);close.Size=UDim2.fromOffset(70,36);close.Position=UDim2.new(1,-80,0,6);close.Parent=panel
local balance=label(panel,"Loading research profile…",13);balance.Position=UDim2.fromOffset(12,43);balance.Size=UDim2.new(1,-24,0,88)
local walletButton=Instance.new("TextButton");walletButton.Text="Wallet & collection";walletButton.TextSize=13;walletButton.BackgroundColor3=Color3.fromRGB(27,57,85);walletButton.TextColor3=Color3.new(1,1,1);walletButton.Position=UDim2.fromOffset(12,134);walletButton.Size=UDim2.new(1,-24,0,32);walletButton.Parent=panel
local scroll=Instance.new("ScrollingFrame");scroll.BackgroundTransparency=1;scroll.Position=UDim2.fromOffset(10,174);scroll.Size=UDim2.new(1,-20,1,-186);scroll.CanvasSize=UDim2.new();scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.ScrollBarThickness=5;scroll.Parent=panel
local list=Instance.new("UIListLayout");list.SortOrder=Enum.SortOrder.LayoutOrder;list.Padding=UDim.new(0,8);list.Parent=scroll
local rows={}
for i,q in ipairs(items) do local row=label(scroll,"",13);row.Size=UDim2.new(1,-8,0,104);row.LayoutOrder=i;rows[q.id]=row end
local wallet=label(scroll,"",14);wallet.Size=UDim2.new(1,-8,0,300);wallet.LayoutOrder=0;wallet.Visible=false
local walletOpen=false
local function blocked() return p:GetAttribute("BR_LocalMenuOpen")==true or p:GetAttribute("BR_LocalInventoryOpen")==true or p:GetAttribute("BR_DuelMode")=="match" or p:GetAttribute("BR_DuelMode")=="queue" or p:GetAttribute("BR_Ragdoll")==true end
local function num(n) return type(n)=="number" and n==n and n>=0 and math.floor(n) or 0 end
local function refresh()
    local ok,ext=pcall(function() return Http:JSONDecode(p:GetAttribute("BR_ResearchR03") or "{}") end)
    ext=ok and type(ext)=="table" and ext or {}
    local j=type(ext.journal)=="table" and ext.journal or {}
    if type(ext.balance)=="number" then
        local h=type(ext.history)=="table" and ext.history or {}
        local owned=0;for _,v in pairs(type(ext.purchases)=="table" and ext.purchases or {}) do if v==true then owned=owned+1 end end
        balance.Text=("RC %d  |  Earned %d  |  Spent %d\nLegacy %d • Quests %d • Crystals %d • Exchange %d\nOwned cosmetics: %d\n%s"):format(num(ext.balance),num(ext.lifetimeEarnedRC),num(ext.lifetimeSpentRC),num(h.legacyRC),num(h.missionRC),num(h.collectionRC),num(h.exchangeRC),owned,ext.sessionOnly and "Test session — progress is not saved. Shop locked." or "Shop locked — persistence approval pending.")
    else balance.Text="Research profile loading. Shop locked." end
    local collection=type(ext.collection)=="table" and ext.collection or {}
    local preview=type(ext.shopPreview)=="table" and ext.shopPreview or {}
    local lines={"CRYSTAL COLLECTION",("Common: %d  |  Rare: %d  |  Epic: %d"):format(num(collection.Common),num(collection.Rare),num(collection.Epic)),
        ("Session pickups: %d / 20"):format(num(ext.drops)),ext.collectionEnabled==true and "Collection active" or "Collection locked — approved points pending.",
        "", "COSMETICS — TEST PRICES / LOCKED", "Visual only; no competitive advantage."}
    for _,item in ipairs({{"neon_pulse","Neon Pulse"},{"amethyst_core","Amethyst Core"},{"holographic_display","Holographic Display"},{"cherry_blossom","Cherry Blossom"},{"golden_resonance","Golden Resonance"},{"void_emperor","Void Emperor"}}) do
        local spec=preview[item[1]]
        if type(spec)=="table" then table.insert(lines,("%s  •  %d RC  •  %s"):format(item[2],num(spec.price),spec.equipped==true and "Equipped" or (spec.owned==true and "Owned" or "Locked"))) end
    end
    wallet.Text=table.concat(lines,"\n");wallet.Visible=walletOpen
    walletButton.Text=walletOpen and "Back to quests" or "Wallet & collection"
    for _,q in ipairs(items) do
        rows[q.id].Visible=not walletOpen
        local r=type(j[q.id])=="table" and j[q.id] or {}
        local st=r.state=="AVAILABLE" and "AVAILABLE" or (r.state=="COMPLETED" and "COMPLETED" or "LOCKED")
        local objective=type(r.objective)=="string" and r.objective or "Awaiting server profile."
        local reason=st=="LOCKED" and ("\n"..(type(r.reason)=="string" and r.reason or "Profile unavailable")) or ""
        local reward=r.historicalPaid==true and "Historical award retained — no repeat grant" or ("%d XP  ·  %d RC"):format(q.xp,q.credits)
        rows[q.id].Text=st.."  /  "..q.name.."\n"..objective.."  ("..num(r.progress).."/"..num(r.target)..")"..reason.."\n"..reward
    end
    if blocked() then panel.Visible=false end
    p:SetAttribute("BR_LocalMissionsOpen",panel.Visible)
end
walletButton.Activated:Connect(function() walletOpen=not walletOpen;scroll.CanvasPosition=Vector2.zero;refresh() end)
close.Activated:Connect(function() panel.Visible=false;refresh() end)
p:GetAttributeChangedSignal("BR_LocalMissionToggle"):Connect(function() if not blocked() then panel.Visible=not panel.Visible;refresh() end end)
for _,k in ipairs({"BR_ResearchR03","BR_LocalMenuOpen","BR_LocalInventoryOpen","BR_DuelMode","BR_Ragdoll"}) do p:GetAttributeChangedSignal(k):Connect(refresh) end
script.Destroying:Connect(function() gui:Destroy();p:SetAttribute("BR_LocalMissionsOpen",false) end)
refresh()
