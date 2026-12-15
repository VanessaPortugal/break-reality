-- R03 journal: read-only view of existing server-confirmed ledger. No reward remote.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local shared=game:GetService("ReplicatedStorage"):WaitForChild("BreakReality")
local catalog=require(shared:WaitForChild("QuestCatalogR03"))
local p=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="BR_Missions";gui.ResetOnSpawn=false;gui.DisplayOrder=9;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.Parent=p:WaitForChild("PlayerGui")
local items={}
local english={first_discovery="Discover a property at a core.",first_activation="Apply a property and activate your cube.",explore_beacon="Investigate the laboratory terminal.",first_recipe="Register a combination of two properties.",combined_activation="Activate a valid combination.",story_research="Activate three distinct verified experiments.",science_recipes="Register all three canonical recipes."}
for _,q in ipairs(catalog) do if english[q.id] then table.insert(items,q) end end
local function label(parent,content,size)
    local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(235,242,255);l.Font=Enum.Font.Gotham;l.TextSize=size;l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left;l.Text=content;l.Parent=parent;return l
end
local panel=Instance.new("Frame");panel.Name="Journal";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.fromScale(.92,.82);panel.BackgroundColor3=Color3.fromRGB(12,24,45);panel.Visible=false;panel.Parent=gui
local cap=Instance.new("UISizeConstraint");cap.MaxSize=Vector2.new(520,530);cap.Parent=panel
local corner=Instance.new("UICorner");corner.Parent=panel
local title=label(panel,"QUEST JOURNAL / VOLT CITY",18);title.Position=UDim2.fromOffset(12,4);title.Size=UDim2.new(1,-96,0,40)
local close=Instance.new("TextButton");close.Text="Close";close.TextColor3=Color3.new(1,1,1);close.BackgroundColor3=Color3.fromRGB(27,57,85);close.Size=UDim2.fromOffset(70,36);close.Position=UDim2.new(1,-80,0,6);close.Parent=panel
local scroll=Instance.new("ScrollingFrame");scroll.BackgroundTransparency=1;scroll.Position=UDim2.fromOffset(10,48);scroll.Size=UDim2.new(1,-20,1,-60);scroll.CanvasSize=UDim2.new();scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.ScrollBarThickness=4;scroll.Parent=panel
local list=Instance.new("UIListLayout");list.Padding=UDim.new(0,6);list.Parent=scroll
local rows={}
for _,q in ipairs(items) do local row=label(scroll,"",14);row.Size=UDim2.new(1,-6,0,76);rows[q.id]=row end
local function blocked() return p:GetAttribute("BR_LocalMenuOpen")==true or p:GetAttribute("BR_LocalInventoryOpen")==true or p:GetAttribute("BR_DuelMode")=="match" or p:GetAttribute("BR_DuelMode")=="queue" or p:GetAttribute("BR_Ragdoll")==true end
local function refresh()
    local raw=p:GetAttribute("BR_Inventory");local ok,inv=pcall(function() return Http:JSONDecode(raw or "{}") end)
    local done=ok and type(inv)=="table" and type(inv.completed)=="table" and inv.completed or {}
    local extendedRaw=p:GetAttribute("BR_ResearchR03")
    local extOK,ext=pcall(function() return Http:JSONDecode(extendedRaw or "{}") end)
    local recipes=0;if ok and type(inv)=="table" and type(inv.recipes)=="table" then for _ in pairs(inv.recipes) do recipes=recipes+1 end end
    for _,q in ipairs(items) do
        local progress=q.id=="science_recipes" and recipes or (q.id=="story_research" and extOK and type(ext)=="table" and ext.experiments or nil)
        rows[q.id].Text=(done[q.id] and "CLAIMED" or "AVAILABLE").."  /  "..q.name.."\n"..english[q.id]..(type(progress)=="number" and ("  "..math.min(progress,3).."/3") or "").."\n"..q.xp.." XP  ·  "..q.credits.." RC"
    end
    if blocked() then panel.Visible=false end
    p:SetAttribute("BR_LocalMissionsOpen",panel.Visible)
end
close.Activated:Connect(function() panel.Visible=false;refresh() end)
p:GetAttributeChangedSignal("BR_LocalMissionToggle"):Connect(function() if not blocked() then panel.Visible=not panel.Visible;refresh() end end)
for _,k in ipairs({"BR_Inventory","BR_ResearchR03","BR_LocalMenuOpen","BR_LocalInventoryOpen","BR_DuelMode","BR_Ragdoll"}) do p:GetAttributeChangedSignal(k):Connect(refresh) end
refresh()
