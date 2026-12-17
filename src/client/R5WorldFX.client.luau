-- ART008-R5 / native client cosmetics on P09 CORE; no changes to physics, remote, or inventory authority.
local Players=game:GetService("Players");local Lighting=game:GetService("Lighting");local Run=game:GetService("RunService")
local player=Players.LocalPlayer;local world=workspace:WaitForChild("BR_Prototype")
local root=Instance.new("Folder");root.Name="ART008_R5_LocalFX";root.Parent=workspace
local function effect(class,name) local x=Instance.new(class);x.Name=name;x.Parent=Lighting;return x end
local bloom=effect("BloomEffect","R5LocalBloom");local correction=effect("ColorCorrectionEffect","R5LocalColor");correction.Saturation=.09;correction.Contrast=.07
local function part(name,size,cf,color,material)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=root;return p
end
local sources={};local function attach(p)
 if not p:IsA("BasePart") or sources[p] or not p:IsDescendantOf(world) then return end
 local key=p:GetAttribute("BR_VisualKey");if type(key)~="string" or not string.match(key,"^property%.") then return end
 local obj={parts={},phase=0,source=p}
 local c=p.Color;local center=p.Position
 local lamp=part("Emitter",Vector3.new(.15,.15,.15),CFrame.new(center+Vector3.new(0,2,0)),c,Enum.Material.Neon);lamp.Transparency=1;table.insert(obj.parts,lamp)
 local l=Instance.new("PointLight");l.Name="R5SourceLight";l.Color=c;l.Range=13;l.Brightness=.8;l.Shadows=false;l.Parent=lamp;obj.light=l
 for i=1,12 do local a=(i-1)*math.pi/6;local v=Vector3.new(math.cos(a)*4,0,math.sin(a)*4);local q=part("Orbital",Vector3.new(.11,.11,1.95),CFrame.lookAt(center+v,center+v+Vector3.new(-math.sin(a),0,math.cos(a))),c,Enum.Material.Neon);table.insert(obj.parts,q) end
 sources[p]=obj
end
for _,p in ipairs(world:GetDescendants()) do attach(p) end
local added=world.DescendantAdded:Connect(function(o) if o:IsA("BasePart") then task.defer(attach,o) end end)
local function quality()
 local q=player:GetAttribute("BR_LocalQuality") or "low";local reduced=player:GetAttribute("BR_LocalReducedMotion")==true
 bloom.Intensity=q=="high" and .28 or (q=="medium" and .16 or .06);bloom.Size=q=="high" and 22 or 14;bloom.Threshold=1.5
 for _,s in pairs(sources) do s.light.Enabled=q~="low";s.light.Brightness=q=="high" and 1.2 or .6 end
 return reduced,q
end
local reduced,q=quality();local pref=player:GetAttributeChangedSignal("BR_LocalQuality"):Connect(function() reduced,q=quality() end);local motion=player:GetAttributeChangedSignal("BR_LocalReducedMotion"):Connect(function() reduced,q=quality() end)
local elapsed=0;local heartbeat=Run.RenderStepped:Connect(function(dt)
 elapsed+=dt;if elapsed<(q=="low" and .125 or .05) then return end;local step=elapsed;elapsed=0
 for p,s in pairs(sources) do
  if not p:IsDescendantOf(world) then for _,v in ipairs(s.parts) do v:Destroy() end;sources[p]=nil
  else
   local center=p.Position+Vector3.new(0,1.2,0);s.parts[1].Position=center
   if not reduced then s.phase+=step*.22 end
   for j=2,#s.parts do local cam=workspace.CurrentCamera;local close=cam and (cam.CFrame.Position-center).Magnitude<180;local visible=close and (q~="low" or j%3==2);s.parts[j].Transparency=visible and 0 or 1;if visible then local a=(j-2)*math.pi/6+s.phase;local v=Vector3.new(math.cos(a)*4,0,math.sin(a)*4);local d=Vector3.new(-math.sin(a),0,math.cos(a));s.parts[j].CFrame=CFrame.lookAt(center+v,center+v+d) end end
  end
 end
end)
script.Destroying:Connect(function() heartbeat:Disconnect();added:Disconnect();pref:Disconnect();motion:Disconnect();root:Destroy();bloom:Destroy();correction:Destroy() end)
