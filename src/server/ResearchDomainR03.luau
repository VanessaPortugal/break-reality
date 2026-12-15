-- Server-only, no Roblox API. Profile v2 session overlay; legacy v1 stays intact.
-- No yields: each operation is atomic in one Luau scheduler turn.
local D={}
local rewards={story_research={40,10},science_recipes={45,12},crystal_hunter={25,6},crystal_spectrum={35,10},crystal_rare={30,8},crystal_epic={50,15},brq_065={30,8}}
local rarity={Common={rc=1,exchange=1},Rare={rc=3,exchange=2},Epic={rc=8,exchange=5}}
local prices={neon_pulse=45,amethyst_core=80,golden_resonance=150,cherry_blossom=120,void_emperor=250,holographic_display=90}
local recipes={['Antigravity+Elasticity']=true,['Antigravity+Propulsion']=true,['Elasticity+Propulsion']=true}
local properties={Antigravity=true,Elasticity=true,Propulsion=true}
local function copy(t) local n={} for k,v in pairs(t) do n[k]=type(v)=='table' and copy(v) or v end return n end
local function integer(v) return type(v)=='number' and v>=0 and v<9007199254740991 and v%1==0 end
local function count(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
local function validToken(s) return type(s)=='string' and #s>0 and #s<=96 and s:match('^[%w_:%-]+$')~=nil end
local function claim(s,id)
    if not rewards[id] or s.claims[id] then return false end
    s.claims[id]=true;return true
end
function D.new(legacy,validate)
    assert(validate(legacy),'Invalid legacy profile')
    return {version=2,legacy=copy(legacy),claims={},experiments={},points={},drops={},collection={Common=0,Rare=0,Epic=0},exchanged={Common=0,Rare=0,Epic=0},purchases={},equippedCosmetics={},revision=0}
end
function D.totals(s)
    local xp,earned,spent=s.legacy.xp,s.legacy.credits,0
    for id in pairs(s.claims) do local r=rewards[id];xp=xp+r[1];earned=earned+r[2] end
    for _,drop in pairs(s.drops) do earned=earned+rarity[drop.rarity].rc end
    for r,n in pairs(s.exchanged) do earned=earned+rarity[r].exchange*n end
    for id in pairs(s.purchases) do spent=spent+prices[id] end
    return xp,earned,spent,earned-spent
end
function D.validate(s,validateLegacy)
    if type(s)~='table' or s.version~=2 or not validateLegacy(s.legacy) or not integer(s.revision) then return false end
    for _,k in ipairs({'claims','experiments','points','drops','collection','exchanged','purchases','equippedCosmetics'}) do if type(s[k])~='table' then return false end end
    if count(s.drops)>20 or count(s.points)>count(s.drops) then return false end
    local actual={Common=0,Rare=0,Epic=0};local visited={}
    for token,drop in pairs(s.drops) do
        if not validToken(token) or type(drop)~="table" or not validToken(drop.point) or not rarity[drop.rarity] then return false end
        actual[drop.rarity]=actual[drop.rarity]+1;visited[drop.point]=true
    end
    for r,n in pairs(s.collection) do if not rarity[r] or not integer(n) then return false end end
    for r,n in pairs(s.exchanged) do if not rarity[r] or not integer(n) then return false end end
    for r,n in pairs(actual) do if not integer(s.collection[r]) or not integer(s.exchanged[r]) or s.collection[r]+s.exchanged[r]~=n or (n>0 and s.collection[r]<1) then return false end end
    for id,v in pairs(s.claims) do if not rewards[id] or v~=true then return false end end
    for id,v in pairs(s.experiments) do if (not recipes[id] and not properties[id]) or v~=true or (not s.legacy.recipes[id] and not s.legacy.discovered[id]) then return false end end
    for id,v in pairs(s.points) do if not visited[id] or v~=true then return false end end
    for id in pairs(visited) do if not s.points[id] then return false end end
    for id,v in pairs(s.purchases) do if not prices[id] or v~=true then return false end end
    for id,v in pairs(s.equippedCosmetics) do if not s.purchases[id] or v~=true then return false end end
    if s.claims.story_research and count(s.experiments)<3 then return false end
    if s.claims.science_recipes and count(s.legacy.recipes)<3 then return false end
    if s.claims.crystal_hunter and count(s.points)<3 then return false end
    if s.claims.brq_065 and count(s.points)<4 then return false end
    if s.claims.crystal_rare and actual.Rare<1 then return false end
    if s.claims.crystal_epic and actual.Epic<1 then return false end
    if s.claims.crystal_spectrum and ((actual.Common>0 and 1 or 0)+(actual.Rare>0 and 1 or 0)+(actual.Epic>0 and 1 or 0))<2 then return false end
    local _,earned,spent,balance=D.totals(s)
    return integer(earned) and integer(spent) and integer(balance)
end
function D.syncLegacy(s,legacy,monotone)
    if not monotone(s.legacy,legacy) then return false end
    s.legacy=copy(legacy)
    if count(legacy.recipes)>=3 and claim(s,'science_recipes') then s.revision=s.revision+1 end
    return true
end
function D.experiment(s,key)
    if type(key)~='string' or (not recipes[key] and not properties[key]) or (not s.legacy.discovered[key] and not s.legacy.recipes[key]) or s.experiments[key] then return false end
    s.experiments[key]=true
    if count(s.experiments)>=3 then claim(s,'story_research') end
    s.revision=s.revision+1;return true
end
function D.rarity(roll)
    if type(roll)~='number' or roll~=roll or roll<0 or roll>=1 then return nil end
    return roll<.70 and 'Common' or (roll<.95 and 'Rare' or 'Epic')
end
-- Only the trusted server collectible adapter may call this. Never expose as remote.
function D.collect(s,point,token,r)
    if not validToken(point) or not validToken(token) or not rarity[r] or s.drops[token] or count(s.drops)>=20 then return false end
    s.drops[token]={point=point,rarity=r};s.points[point]=true;s.collection[r]=s.collection[r]+1
    if count(s.points)>=3 then claim(s,'crystal_hunter') end
    if count(s.points)>=4 then claim(s,'brq_065') end
    if r=='Rare' then claim(s,'crystal_rare') elseif r=='Epic' then claim(s,'crystal_epic') end
    local n=0 for _,v in pairs(s.collection) do if v>0 then n=n+1 end end
    if n>=2 then claim(s,'crystal_spectrum') end
    s.revision=s.revision+1;return true
end
function D.buy(s,id,enabled)
    -- The allowlist is server-owned. Empty until cosmetic art + UX have approval.
    if type(id)~='string' or not prices[id] or type(enabled)~='table' or not enabled[id] or s.purchases[id] then return false end
    local _,_,_,balance=D.totals(s)
    if balance<prices[id] then return false end
    s.purchases[id]=true;s.revision=s.revision+1;return true
end
function D.exchange(s,r,enabled)
    if not enabled or type(r)~='string' or not rarity[r] or s.collection[r]<2 then return false end
    -- Keep one. Each drop may be exchanged at most once; 20-drop cap bounds this ledger.
    s.collection[r]=s.collection[r]-1;s.exchanged[r]=s.exchanged[r]+1;s.revision=s.revision+1;return true
end
function D.view(s)
    local xp,earned,spent,balance=D.totals(s)
    local v=copy(s.legacy);v.xp=xp;v.credits=balance;v.level=math.floor(xp/100)+1;v.nextLevelXP=v.level*100
    v.revision=v.revision+s.revision
    for id in pairs(s.claims) do v.completed[id]=true end
    return v,{version=2,lifetimeEarnedRC=earned,lifetimeSpentRC=spent,balance=balance,collection=copy(s.collection),claims=copy(s.claims),experiments=count(s.experiments),points=count(s.points),drops=count(s.drops),purchases=copy(s.purchases),sessionOnly=true}
end
return D
