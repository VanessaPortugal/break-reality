-- P08 storage envelope v2; P05 profile schema remains v1 for BR_Inventory.
local D={}
D.VERSION=2
D.LEASE=180
D.SAFETY=20
D.AUTOSAVE=60
D.RETRY=10
D.MAX_ATTEMPTS=4
D.STORE="BR_Profiles_v1"
D.LIVE_ENABLED=false -- explicit release gate; Studio ALWAYS uses isolated memory.
local properties={Elasticity=true,Antigravity=true,Propulsion=true}
local recipes={["Antigravity+Elasticity"]={"Antigravity","Elasticity"},["Elasticity+Propulsion"]={"Elasticity","Propulsion"},["Antigravity+Propulsion"]={"Antigravity","Propulsion"}}
local rewards={first_discovery={20,5},first_activation={40,10},explore_beacon={35,10},first_recipe={50,15},combined_activation={60,20},a03_extract={15,4},a03_explorer={80,25},a03_gravity={65,20},a03_propulsion={65,20},a03_duel={60,15},a03_secret={90,30}}
function D.integer(n)
    return type(n)=="number" and n>=0 and n<=9007199254740991 and n%1==0
end
function D.copy(t)
    local out={}
    for k,v in pairs(t) do out[k]=type(v)=="table" and D.copy(v) or v end
    return out
end
local profileFields={schemaVersion=true,revision=true,xp=true,credits=true,discovered=true,recipes=true,completed=true,equipped=true}
local envelopeFields={version=true,generation=true,sequence=true,owner=true,expires=true,profile=true,preferences=true}
local preferenceFields={quality=true,reducedMotion=true}
local function known(t,fields)
    for k in pairs(t) do if not fields[k] then return false end end
    return true
end
local function map(m,allowed)
    if type(m)~="table" then return false end
    for k,v in pairs(m) do if not allowed[k] or v~=true then return false end end
    return true
end
-- All MVP awards are finite and represented by the existing P05 ledger.
-- Refuse inconsistent/unknown records rather than silently dropping data.
function D.validProfile(p)
    if type(p)~="table" or not known(p,profileFields) or p.schemaVersion~=1 or not D.integer(p.revision) or not D.integer(p.xp) or not D.integer(p.credits)
        or not map(p.discovered,properties) or not map(p.recipes,recipes) or not map(p.completed,rewards)
        or type(p.equipped)~="string" or (p.equipped~="" and not p.discovered[p.equipped]) then return false end
    local xp,credits=0,0
    for _ in pairs(p.discovered) do xp=xp+15 end
    for k in pairs(p.recipes) do
        local pair=recipes[k]
        if not p.discovered[pair[1]] or not p.discovered[pair[2]] then return false end
        xp=xp+25
    end
    for k in pairs(p.completed) do xp=xp+rewards[k][1]; credits=credits+rewards[k][2] end
    if p.completed.first_activation and not p.discovered.Antigravity then return false end
    if p.completed.explore_beacon and not p.discovered.Propulsion then return false end
    if (next(p.discovered)~=nil)~= (p.completed.first_discovery==true) then return false end
    if (next(p.recipes)~=nil)~=(p.completed.first_recipe==true) then return false end
    if p.completed.combined_activation and (not p.completed.first_activation or not p.completed.first_recipe) then return false end
    return xp==p.xp and credits==p.credits
end
function D.defaults()
    return {quality="low",reducedMotion=false}
end
function D.validPreferences(p)
    return type(p)=="table" and known(p,preferenceFields) and (p.quality=="low" or p.quality=="medium" or p.quality=="high") and type(p.reducedMotion)=="boolean"
end
function D.preference(p,key,value)
    if not D.validPreferences(p) then return nil end
    local n={quality=p.quality,reducedMotion=p.reducedMotion}
    if key=="quality" and (value=="low" or value=="medium" or value=="high") then n.quality=value
    elseif key=="reducedMotion" and type(value)=="boolean" then n.reducedMotion=value
    else return nil end
    return n
end
local function clean(p)
    return {schemaVersion=1,revision=p.revision,xp=p.xp,credits=p.credits,discovered=D.copy(p.discovered),recipes=D.copy(p.recipes),completed=D.copy(p.completed),equipped=p.equipped}
end
function D.decode(raw,newProfile)
    if raw==nil then
        if not D.validProfile(newProfile) then return nil,"invalid_default" end
        return {version=2,generation=0,sequence=0,owner="",expires=0,profile=clean(newProfile),preferences=D.defaults()}
    end
    if type(raw)~="table" then return nil,"invalid_record" end
    -- Explicit migration only for the exact known P05 bare export schema.
    if raw.version==nil and raw.schemaVersion==1 and D.validProfile(raw) then
        return {version=2,generation=0,sequence=0,owner="",expires=0,profile=clean(raw),preferences=D.defaults()}
    end
    if raw.version~=2 then return nil,"unsupported_version" end
    if not known(raw,envelopeFields) or not D.integer(raw.generation) or not D.integer(raw.sequence) or not D.integer(raw.expires)
        or type(raw.owner)~="string" or #raw.owner>160
        or (raw.owner=="" and raw.expires~=0) or (raw.owner~="" and raw.expires==0)
        or not D.validProfile(raw.profile) or not D.validPreferences(raw.preferences) then return nil,"invalid_record" end
    return {version=2,generation=raw.generation,sequence=raw.sequence,owner=raw.owner,expires=raw.expires,profile=clean(raw.profile),preferences={quality=raw.preferences.quality,reducedMotion=raw.preferences.reducedMotion}}
end
function D.acquire(raw,defaultProfile,token,now,recoveryOnly)
    if type(token)~="string" or token=="" or #token>160 or not D.integer(now) then return nil,"invalid_session" end
    if recoveryOnly and (type(raw)~="table" or raw.version~=2 or raw.owner~=token or not D.integer(raw.expires) or raw.expires<=now) then return nil,"not_owned" end
    local r,why=D.decode(raw,defaultProfile)
    if not r then return nil,why end
    if r.owner~="" and r.owner~=token and r.expires>now then return nil,"locked" end
    if r.owner~=token or r.expires<=now then
        if r.generation>=9007199254740991 then return nil,"invalid_record" end
        r.generation=r.generation+1; r.sequence=0
    end
    r.owner=token; r.expires=now+D.LEASE
    return r
end
function D.monotone(old,new)
    if not D.validProfile(old) or not D.validProfile(new) or new.revision<old.revision or new.xp<old.xp or new.credits<old.credits then return false end
    for _,field in ipairs({"discovered","recipes","completed"}) do
        for id in pairs(old[field]) do if new[field][id]~=true then return false end end
    end
    if new.revision==old.revision and (old.xp~=new.xp or old.credits~=new.credits or old.equipped~=new.equipped) then return false end
    return true
end
function D.save(raw,token,generation,sequence,profile,preferences,now,release)
    if raw==nil then return nil,"missing_record" end
    local r,why=D.decode(raw,nil)
    if not r then return nil,why end
    if not D.integer(now) or not D.integer(sequence) or not D.integer(generation) then return nil,"invalid_session" end
    if r.owner~=token or r.generation~=generation or r.expires<=now then return nil,"lost_session" end
    if sequence<=r.sequence then return nil,"stale_sequence" end
    if not D.monotone(r.profile,profile) or not D.validPreferences(preferences) then return nil,"invalid_snapshot" end
    r.profile=clean(profile); r.preferences={quality=preferences.quality,reducedMotion=preferences.reducedMotion}
    r.sequence=sequence
    r.owner=release and "" or token; r.expires=release and 0 or now+D.LEASE
    return r
end
return table.freeze(D)
