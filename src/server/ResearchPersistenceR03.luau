-- OFFLINE FIXTURE CONTRACT ONLY. Do not connect to Roblox DataStoreService.
-- Separate extension envelope, never BR_Profiles_v1/P08 envelope; no live adapter.
local D=require(script.Parent:WaitForChild("ResearchDomainR03"))
local Legacy=require(script.Parent:WaitForChild("PersistenceRules"))
local E={}
E.SCHEMA="BR_RESEARCH_R03_EXTENSION"
E.VERSION=1
E.LEASE=180
local function integer(x) return type(x)=="number" and x>=0 and x<9007199254740991 and x%1==0 end
local function token(x) return type(x)=="string" and #x>0 and #x<=96 and x:match("^[%w_:%-]+$")~=nil end
local function keys(t,allowed) if type(t)~="table" then return false end;for k in pairs(t) do if not allowed[k] then return false end end;return true end
local function equal(a,b)
    if type(a)~=type(b) then return false end
    if type(a)~="table" then return a==b end
    for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
    for k in pairs(b) do if a[k]==nil then return false end end
    return true
end
local function subset(a,b)
    for k,v in pairs(a) do if not equal(v,b[k]) then return false end end;return true
end
local fields={schema=true,version=true,generation=true,sequence=true,owner=true,expires=true,state=true,last=true}
local opFields={id=true,kind=true,item=true,sequence=true,expectedRevision=true,revision=true,generation=true,owner=true}
local kinds={purchase=true,exchange=true,equip=true,progress=true}
function E.validate(r)
    if not keys(r,fields) or r.schema~=E.SCHEMA or r.version~=E.VERSION or not integer(r.generation) or not integer(r.sequence) or not integer(r.expires) or type(r.owner)~="string" or (r.owner~="" and not token(r.owner)) or ((r.owner=="")~=(r.expires==0)) or not D.validate(r.state,Legacy.validProfile) or r.state.sessionOnly then return false end
    if r.sequence==0 then return r.last==nil end
    local q=r.last
    if not keys(q,opFields) or not token(q.id) or not token(q.owner) or not kinds[q.kind] or not integer(q.sequence) or q.sequence~=r.sequence or not integer(q.generation) or q.generation~=r.generation or not integer(q.expectedRevision) or not integer(q.revision) or q.revision~=r.state.revision or q.expectedRevision>=q.revision or q.id~=q.owner..":"..tostring(q.generation)..":"..tostring(q.sequence) or (r.owner~="" and q.owner~=r.owner) then return false end
    if q.kind=="progress" then return q.item==nil end
    if not token(q.item) then return false end
    if q.kind=="purchase" then return r.state.purchases[q.item]==true end
    if q.kind=="equip" then return r.state.equippedCosmetics[q.item]==true end
    return (r.state.exchanged[q.item] or 0)>0
end
local function envelope(s)
    return {schema=E.SCHEMA,version=E.VERSION,generation=0,sequence=0,owner="",expires=0,state=s}
end
-- Only explicit fixture migration. Unknown data or existing P08 envelopes must NOT be overwritten.
function E.decode(raw,defaultLegacy)
    if raw==nil then
        if not Legacy.validProfile(defaultLegacy) then return nil,"invalid_default" end
        return envelope(D.fixture(D.new(defaultLegacy,Legacy.validProfile),Legacy.validProfile))
    end
    if E.validate(raw) then return Legacy.copy(raw) end
    if Legacy.validProfile(raw) then return envelope(D.fixture(D.new(raw,Legacy.validProfile),Legacy.validProfile)) end
    if type(raw)=="table" and raw.version==2 and raw.legacy~=nil then
        local n=D.migrateV2(raw,Legacy.validProfile);if n then return envelope(n) end
    end
    return nil,"invalid_or_unsupported_record"
end
function E.acquire(raw,defaultLegacy,owner,now)
    if not token(owner) or #owner>64 or not integer(now) or not integer(now+E.LEASE) then return nil,"invalid_session" end
    local r,why=E.decode(raw,defaultLegacy);if not r then return nil,why end
    if r.owner~="" and r.owner~=owner and r.expires>now then return nil,"locked" end
    if r.owner~=owner or r.expires<=now then
        if not integer(r.generation+1) then return nil,"generation_overflow" end
        r.generation=r.generation+1;r.sequence=0;r.last=nil
    end
    r.owner=owner;r.expires=now+E.LEASE;return r,"acquired"
end
local function owned(r,owner,generation,now)
    return E.validate(r) and token(owner) and integer(generation) and integer(now) and r.owner==owner and r.generation==generation and r.expires>now
end
function E.release(raw,owner,generation,now)
    if not owned(raw,owner,generation,now) then return nil,"lost_session" end
    local r=Legacy.copy(raw);r.owner="";r.expires=0;return r,"released"
end
local function monotoneProgress(old,new)
    if not D.validate(new,Legacy.validProfile) or new.sessionOnly or new.revision<=old.revision or not Legacy.monotone(old.legacy,new.legacy) then return false end
    -- A progress snapshot cannot create/spend property; spending has its own transaction.
    for _,k in ipairs({"purchases","equippedCosmetics","exchangedTokens","exchanged"}) do if not equal(old[k],new[k]) then return false end end
    for _,k in ipairs({"claims","experiments","points","drops"}) do if not subset(old[k],new[k]) then return false end end
    for k,v in pairs(old.world) do if not subset(v,new.world[k]) then return false end end
    for id in pairs(D.catalog.historical) do if new.legacy.completed[id] and not old.legacy.completed[id] then return false end end
    return true
end
local reqFields={id=true,kind=true,item=true,sequence=true,expectedRevision=true,snapshot=true}
local function request(q)
    if not keys(q,reqFields) or not token(q.id) or not kinds[q.kind] or not integer(q.sequence) or q.sequence<1 or not integer(q.expectedRevision) then return false end
    if q.kind=="progress" then return q.item==nil and type(q.snapshot)=="table" end
    return token(q.item) and q.snapshot==nil
end
function E.apply(raw,owner,generation,now,q,policy)
    if not owned(raw,owner,generation,now) then return nil,"lost_session" end
    if not request(q) or q.id~=owner..":"..tostring(generation)..":"..tostring(q.sequence) then return nil,"invalid_request" end
    local last=raw.last
    if last and q.id==last.id then
        if q.sequence==last.sequence and q.expectedRevision==last.expectedRevision and q.kind==last.kind and q.item==last.item and (q.kind~="progress" or (D.validate(q.snapshot,Legacy.validProfile) and equal(q.snapshot,raw.state))) then return Legacy.copy(raw),"replayed" end
        return nil,"reused_request"
    end
    if q.sequence~=raw.sequence+1 or q.expectedRevision~=raw.state.revision then return nil,"stale_or_out_of_order" end
    local r=Legacy.copy(raw);local st=r.state
    if type(policy)~="table" or policy.fixtureOnly~=true then return nil,"fixture_only" end
    if q.kind=="purchase" then
        if st.purchases[q.item] then return nil,"already_owned" end
        if not D.buy(st,q.item,policy.allowlist) then return nil,"not_purchasable" end
    elseif q.kind=="exchange" then
        if not D.exchange(st,q.item,policy.exchange==true) then return nil,"not_exchangeable" end
    elseif q.kind=="equip" then
        if not D.equip(st,q.item,policy.allowlist) then return nil,"not_equippable" end
    elseif q.kind=="progress" then
        if not monotoneProgress(st,q.snapshot) then return nil,"invalid_progress" end
        r.state=Legacy.copy(q.snapshot)
    end
    r.sequence=q.sequence;r.last={id=q.id,kind=q.kind,item=q.item,sequence=q.sequence,expectedRevision=q.expectedRevision,revision=r.state.revision,generation=generation,owner=owner}
    r.expires=now+E.LEASE
    if not E.validate(r) then return nil,"invalid_result" end
    return r,"committed"
end
-- Adapter for injected OFFLINE MemoryProfileStore only. Client cash/inventory never updates before a receipt.
-- Lost response is UNKNOWN; retry exactly the same operation or reload under a fresh lease.
function E.run(store,key,transform)
    local reason
    local ok,record=pcall(function()
        return store:UpdateAsync(key,function(raw)
            local nextRecord,why=transform(raw);reason=why;return nextRecord
        end)
    end)
    if not ok then return nil,"unknown_retry_or_reload" end
    if not record then return nil,reason end
    if not E.validate(record) then return nil,"invalid_receipt" end
    return record,reason
end
return E
