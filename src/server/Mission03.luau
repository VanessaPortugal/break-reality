-- Server-owned missions. No reward RemoteEvent and no client-submitted completion.
local Players=game:GetService('Players')
local Run=game:GetService('RunService')
local Http=game:GetService('HttpService')
local M={}
local tracked,visits,last={}, {}, {}
local zones={{'Norte',0,250,65,65},{'Jardim',350,105,50,34},{'Oeste',-260,-235,26,50}}
function M.activation(player,state,key)
    if key~='Antigravity' and key~='Propulsion' then return end
    tracked[player]={state=state,token=state.token,origin=state.cube.Position,key=key,untilAt=os.clock()+3}
end
local function live(p)
    local c=p.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local r=c and c:FindFirstChild('HumanoidRootPart')
    if h and h.Health>0 and r and r:IsA('BasePart') and not r.Anchored then return r end
end
function M.start(world,Inventory,Guard,blocked)
    local secret=Instance.new('Part');secret.Name='BR_Anomaly';secret.Size=Vector3.new(3,4,3);secret.Position=Vector3.new(-330,14,305);secret.Anchored=true;secret.CanCollide=false;secret.CanTouch=false;secret.Material=Enum.Material.Neon;secret.Color=Color3.fromRGB(157,91,230);secret.Parent=world
    local prompt=Instance.new('ProximityPrompt');prompt.ActionText='Investigar';prompt.ObjectText='Anomalia';prompt.MaxActivationDistance=8;prompt.HoldDuration=.5;prompt.Parent=secret
    prompt.Triggered:Connect(function(p)
        if Inventory.ready(p) and not blocked(p) and Guard.near(p,secret,8) then Inventory.mission(p,'a03_secret') end
    end)
    Players.PlayerRemoving:Connect(function(p) tracked[p]=nil;visits[p]=nil;last[p]=nil end)
    local elapsed=0;local survey=0
    Run.Heartbeat:Connect(function(dt)
        elapsed=elapsed+dt;survey=survey+dt;if elapsed<.1 then return end;elapsed=0
        for p,q in pairs(tracked) do
            local s=q.state;local cube=s.cube
            if p.Parent~=Players or not Inventory.ready(p) or s.token~=q.token or os.clock()>q.untilAt or not cube.Parent or cube.Anchored or cube:GetNetworkOwner()~=nil then tracked[p]=nil
            else
                local d=cube.Position-q.origin
                local done=(q.key=='Antigravity' and d.Y>=8) or (q.key=='Propulsion' and d.Z*s.forwardSign>=20)
                if done then Inventory.mission(p,q.key=='Antigravity' and 'a03_gravity' or 'a03_propulsion');tracked[p]=nil end
            end
        end
        if survey<.5 then return end;survey=0
        for _,p in ipairs(Players:GetPlayers()) do
            if Inventory.ready(p) then
                local v=visits[p] or {};visits[p]=v;local r=live(p)
                if r and not blocked(p) and Guard.allowed(p) then
                    for _,z in ipairs(zones) do
                        if math.abs(r.Position.X-z[2])<=z[4] and math.abs(r.Position.Z-z[3])<=z[5] and r.Position.Y>=11 and r.Position.Y<=35 then
                            local now=os.clock();local k=z[1]
                            if not v[k] then
                                local prev=last[p];if prev and prev.key==k and now-prev.at>=1.5 then v[k]=true;last[p]=nil else if not prev or prev.key~=k then last[p]={key=k,at=now} end end
                            end
                            break
                        end
                    end
                    local inside=false;for _,z in ipairs(zones) do if math.abs(r.Position.X-z[2])<=z[4] and math.abs(r.Position.Z-z[3])<=z[5] and r.Position.Y>=11 and r.Position.Y<=35 then inside=true end end;if not inside then last[p]=nil end
                else last[p]=nil end
                local count=0;for _ in pairs(v) do count=count+1 end
                if count==#zones then Inventory.mission(p,'a03_explorer') end
                local encoded=Http:JSONEncode({count=count,visited=v})
                if p:GetAttribute('BR_MissionProgress')~=encoded then p:SetAttribute('BR_MissionProgress',encoded) end
            end
        end
    end)
end
return table.freeze(M)
