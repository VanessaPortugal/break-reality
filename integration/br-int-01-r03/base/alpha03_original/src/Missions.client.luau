-- Local journal: server profile and progress are read-only; pinning is presentation only.
local Players=game:GetService('Players');local Http=game:GetService('HttpService');local p=Players.LocalPlayer
local gui=Instance.new('ScreenGui');gui.Name='BR_Missions';gui.ResetOnSpawn=false;gui.DisplayOrder=9;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.Parent=p:WaitForChild('PlayerGui')
local items={
 {'a03_extract','Principal','Primeira descoberta','Extraia uma propriedade em um núcleo.',15,4},
 {'first_activation','Principal','Cientista iniciante','Aplique uma propriedade na bancada e ative o cubo.',40,10},
 {'first_recipe','Pesquisa','Quebrando as leis da física','Aplique duas propriedades diferentes.',50,15},
 {'explore_beacon','Pesquisa','Terminal de pesquisa','Investigue o terminal do laboratório.',35,10},
 {'a03_explorer','Exploração','Explorador de VOLT CITY','Visite Praça Norte, Jardim Volt e Avenida Oeste.',80,25},
 {'a03_gravity','Habilidade','Domínio gravitacional','Eleve o cubo 8 studs com antigravidade pura.',65,20},
 {'a03_propulsion','Habilidade','Além dos limites','Mova o cubo 20 studs com propulsão pura.',65,20},
 {'combined_activation','Pesquisa','Ativação combinada','Ative uma receita dupla.',60,20},
 {'a03_duel','PvP opcional','Desafiante','Participe de uma rodada válida de duelo.',60,15},
 {'a03_secret','Secreta','Anomalia desconhecida','Investigue uma anomalia escondida na cidade.',90,30}}
local function text(parent,content,size)
 local l=Instance.new('TextLabel');l.BackgroundTransparency=1;l.TextColor3=Color3.fromRGB(235,242,255);l.Font=Enum.Font.Gotham;l.TextSize=size;l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left;l.Text=content;l.Parent=parent;return l
end
local function button(parent,content)
 local b=Instance.new('TextButton');b.BackgroundColor3=Color3.fromRGB(27,57,85);b.TextColor3=Color3.fromRGB(231,249,255);b.Font=Enum.Font.GothamBold;b.TextSize=13;b.TextWrapped=true;b.Text=content;b.Parent=parent;return b
end
local function rounded(o) local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,9);c.Parent=o end
local panel=Instance.new('Frame');panel.Name='Journal';panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.new(.92,0,.82,0);panel.BackgroundColor3=Color3.fromRGB(12,24,45);panel.Visible=false;panel.Parent=gui;rounded(panel)
local cap=Instance.new('UISizeConstraint');cap.MaxSize=Vector2.new(520,530);cap.Parent=panel
local header=text(panel,'MISSÕES / VOLT CITY',18);header.Position=UDim2.fromOffset(12,4);header.Size=UDim2.new(1,-100,0,40)
local close=button(panel,'Fechar');close.Position=UDim2.new(1,-84,0,6);close.Size=UDim2.fromOffset(76,36);rounded(close)
local scroll=Instance.new('ScrollingFrame');scroll.BackgroundTransparency=1;scroll.Position=UDim2.fromOffset(10,48);scroll.Size=UDim2.new(1,-20,1,-60);scroll.CanvasSize=UDim2.new();scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.ScrollBarThickness=4;scroll.Parent=panel
local layout=Instance.new('UIListLayout');layout.Padding=UDim.new(0,6);layout.Parent=scroll
local pin=text(gui,'',12);pin.AnchorPoint=Vector2.new(1,0);pin.Position=UDim2.new(1,-8,0,62);pin.Size=UDim2.new(.42,0,0,56);pin.BackgroundColor3=Color3.fromRGB(12,24,45);pin.BackgroundTransparency=.15;rounded(pin)
local pinCap=Instance.new('UISizeConstraint');pinCap.MaxSize=Vector2.new(240,56);pinCap.Parent=pin
local rows={};local selected=nil;local refresh
for _,q in ipairs(items) do
 local b=button(scroll,'');b.Size=UDim2.new(1,-6,0,69);rounded(b);rows[q[1]]=b;b.Activated:Connect(function() selected=q[1];panel.Visible=false;p:SetAttribute('BR_LocalMissionsOpen',false);p:SetAttribute('BR_LocalMissionPin',selected);if refresh then refresh() end end)
end
local daily=text(scroll,'Diárias: indisponíveis nesta alpha (persistência de produção desativada).',13);daily.Size=UDim2.new(1,-6,0,46)
local function decode(k) local raw=p:GetAttribute(k);if type(raw)~='string' then return {} end;local ok,v=pcall(function() return Http:JSONDecode(raw) end);return ok and type(v)=='table' and v or {} end
local function blocked() return p:GetAttribute('BR_LocalMenuOpen')==true or p:GetAttribute('BR_LocalInventoryOpen')==true or p:GetAttribute('BR_DuelMode')=='match' or p:GetAttribute('BR_DuelMode')=='queue' or p:GetAttribute('BR_Ragdoll')==true end
refresh=function()
 local inv=decode('BR_Inventory');local done=inv.completed or {};local data=decode('BR_MissionProgress');local active=nil
 for _,q in ipairs(items) do
  local progress=q[1]=='a03_explorer' and (' ['..(done[q[1]] and 3 or (data.count or 0))..'/3]') or (done[q[1]] and ' [1/1]' or ' [0/1]')
  rows[q[1]].Text=(done[q[1]] and '✓ ' or '')..q[2]..' · '..q[3]..progress..'\n'..q[4]..'\n+'..q[5]..' XP · +'..q[6]..' cr'
  if not done[q[1]] and (selected==q[1] or not active) then active=q end
 end
 if blocked() then panel.Visible=false;p:SetAttribute('BR_LocalMissionsOpen',false) end
 pin.Visible=not blocked() and not panel.Visible and active~=nil and inv.completed~=nil
 pin.Text=active and ('  MISSÃO: '..active[3]..(active[1]=='a03_explorer' and (' · '..(data.count or 0)..'/3') or '')..'\n  '..active[4]) or ''
end
close.Activated:Connect(function() panel.Visible=false;p:SetAttribute('BR_LocalMissionsOpen',false);refresh() end)
p:GetAttributeChangedSignal('BR_LocalMissionToggle'):Connect(function() if not blocked() then panel.Visible=not panel.Visible;p:SetAttribute('BR_LocalMissionsOpen',panel.Visible);refresh() end end)
for _,k in ipairs({'BR_Inventory','BR_MissionProgress','BR_LocalMenuOpen','BR_LocalInventoryOpen','BR_DuelMode','BR_Ragdoll','BR_LocalMissionPin'}) do p:GetAttributeChangedSignal(k):Connect(refresh) end
refresh()
