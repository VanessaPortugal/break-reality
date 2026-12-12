-- Server-only lifecycle. Live access is deliberately gated pending release review.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local D=require(script.Parent:WaitForChild("PersistenceRules"))
local S=require(script.Parent:WaitForChild("ProfileSession"))
local M=require(script.Parent:WaitForChild("MemoryProfileStore"))
local R=require(script.Parent:WaitForChild("ProgressionRules"))
local Service={}
local entries={}
local started=false
local stopping=false
local api
local inflight=0
local MAX_INFLIGHT=4
local onLoaded
local function status(p,value)
    if p.Parent==Players then p:SetAttribute("BR_ProfileStatus",value) end
end
local close
local function fail(p,e,reason)
    if e.session and not e.session.lost and os.time()<e.session.expires then close(e) else e.phase="failed" end
    status(p,"Perfil indisponível. Nenhum dado foi substituído.")
    warn("[BR P08] profile unavailable:",reason)
    if p.Parent==Players then p:Kick("Seu perfil não está disponível com segurança. Tente entrar novamente.") end
end
close=function(e)
    if e.phase=="failed" or e.phase=="closing" then return end
    e.phase="closing"
    e.closeDeadline=os.clock()+25
    e.due=0
    if e.session then e.session.closing=true end
end
local function process(p,e)
    if e.running or os.clock()<e.due or inflight>=MAX_INFLIGHT then return end
    e.running=true
    task.spawn(function()
        local ok,err=pcall(function()
            if e.phase=="loading" then
                e.attempted=true
                local session,why=api.open(e.key,e.token)
                if session then
                    e.session=session
                    if e.phase=="closing" or p.Parent~=Players or stopping then
                        close(e)
                    elseif api.ready(session) then
                        e.phase="active"
                        e.due=os.clock()+D.AUTOSAVE+math.random(0,8)
                        onLoaded(p,session.profile,session.preferences)
                        status(p,"Perfil carregado.")
                    else
                        fail(p,e,"expired_load")
                    end
                elseif e.phase=="closing" then
                    -- An ambiguous acquisition may have committed; retry same token
                    -- to release if possible, never open gameplay.
                    e.due=os.clock()+2
                else
                    if why~="budget" then e.attempts=e.attempts+1 end
                    if e.attempts>=D.MAX_ATTEMPTS or os.clock()>=e.loadDeadline then fail(p,e,why)
                    else e.due=os.clock()+math.min(8,2^math.max(1,e.attempts)) end
                end
            elseif e.phase=="active" then
                if not api.ready(e.session) then fail(p,e,"lease_expired"); return end
                local saved,why=api.flush(e.session,false)
                if e.phase=="closing" then e.due=0; return end
                if saved then
                    e.due=os.clock()+D.AUTOSAVE+math.random(0,8)
                    status(p,"Progresso salvo.")
                elseif e.session.lost or not api.ready(e.session) then fail(p,e,why)
                else e.due=os.clock()+D.RETRY; status(p,"Salvamento pendente. Tentaremos novamente.") end
            elseif e.phase=="closing" then
                if os.clock()>=e.closeDeadline then
                    warn("[BR P08] final save deadline reached")
                    entries[p]=nil; return
                end
                if not e.session then
                    -- Only retry an attempted open; never create a profile for a
                    -- player who left before any request was issued.
                    if not e.attempted then entries[p]=nil; return end
                    local session,why=api.open(e.key,e.token,true)
                    if session then e.session=session; session.closing=true
                    elseif why=="not_owned" or why=="locked" or why=="invalid_record" or why=="unsupported_version" then entries[p]=nil; return
                    else e.due=os.clock()+2; return end
                end
                local saved,why=api.flush(e.session,true)
                if saved or e.session.lost then
                    if not saved then warn("[BR P08] final save not confirmed:",why) end
                    entries[p]=nil
                else e.due=os.clock()+2 end
            end
        end)
        e.running=false
        if not ok then
            warn("[BR P08] lifecycle error:",err)
            if e.phase=="closing" then e.due=os.clock()+2 else fail(p,e,"internal_error") end
        end
    end)
end
local function add(p)
    if stopping or entries[p] or p.Parent~=Players then return end
    local token=HttpService:GenerateGUID(false)
    entries[p]={key="u:"..tostring(p.UserId),token=token,phase="loading",attempts=0,due=0,loadDeadline=os.clock()+30}
    status(p,"Carregando perfil…")
end
function Service.ready(p)
    local e=entries[p]
    return e~=nil and e.phase=="active" and api.ready(e.session)
end
function Service.preference(p,key,value)
    if not Service.ready(p) then return false end
    local s=entries[p].session
    local updated=D.preference(s.preferences,key,value)
    if not updated then return false end
    s.preferences=updated
    p:SetAttribute("BR_LocalQuality",updated.quality)
    p:SetAttribute("BR_LocalReducedMotion",updated.reducedMotion)
    return true
end
function Service.start(loaded)
    assert(not started,"Persistence already started")
    started=true; onLoaded=loaded
    local studio=RunService:IsStudio()
    if not studio and not D.LIVE_ENABLED then
        local function reject(p) p:Kick("Persistência em revisão. Ambiente real ainda não autorizado.") end
        Players.PlayerAdded:Connect(reject)
        for _,p in ipairs(Players:GetPlayers()) do reject(p) end
        return
    end
    local backend
    local native
    if studio then backend=M.new(D.copy)
    else
        native=game:GetService("DataStoreService")
        backend=native:GetDataStore(D.STORE)
    end
    local store={}
    function store:UpdateAsync(key,transform)
        if inflight>=MAX_INFLIGHT then error("local concurrency limit") end
        inflight=inflight+1
        local ok,result=pcall(function() return backend:UpdateAsync(key,transform) end)
        inflight=inflight-1
        if not ok then error(result) end
        return result
    end
    local function budget(urgent)
        if inflight>=MAX_INFLIGHT then return false end
        if not native then return true end
        local reserve=(urgent and 1 or 3)+inflight
        local ok,available=pcall(function()
            return native:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.StandardRead)>=reserve
                and native:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.StandardWrite)>=reserve
        end)
        return ok and available
    end
    api=S.new(D,store,os.time,budget,R.new)
    Players.PlayerAdded:Connect(add)
    Players.PlayerRemoving:Connect(function(p)
        local e=entries[p]
        if e then if e.phase=="failed" then entries[p]=nil else close(e) end end
    end)
    for _,p in ipairs(Players:GetPlayers()) do add(p) end
    local function tick()
        for p,e in pairs(entries) do
            if e.phase=="active" and not api.ready(e.session) and not e.running then fail(p,e,"lease_expired") end
            if e.phase=="loading" and os.clock()>=e.loadDeadline and not e.running then fail(p,e,"load_timeout") end
            if e.phase=="closing" then process(p,e) end
        end
        if stopping then return end
        for p,e in pairs(entries) do
            if e.phase=="loading" and not e.running and os.clock()>=e.due then
                process(p,e)
            elseif e.phase=="active" then process(p,e) end
        end
    end
    task.spawn(function() while not stopping do tick(); task.wait(1) end end)
    game:BindToClose(function()
        stopping=true
        local deadline=os.clock()+25
        for _,e in pairs(entries) do close(e) end
        while next(entries) and os.clock()<deadline do
            tick()
            for p,e in pairs(entries) do if e.phase=="failed" then entries[p]=nil end end
            task.wait(.2)
        end
        if next(entries) then warn("[BR P08] shutdown ended with unconfirmed saves") end
    end)
end
return table.freeze(Service)
