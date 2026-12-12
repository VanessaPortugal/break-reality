-- Pure session adapter; injected UpdateAsync-compatible store, clock and budget.
-- No waits inside transform callbacks. No fallback profile on failed read.
local S={}
function S.new(D,store,clock,budget,defaultProfile)
    local api={}
    local function update(key,transform,urgent)
        if not budget(urgent) then return nil,"budget" end
        local reason="cancelled"
        local ok,result=pcall(function()
            return store:UpdateAsync(key,function(old)
                local value,why=transform(old,clock())
                reason=why or "cancelled"
                return value
            end)
        end)
        if not ok then return nil,"storage_error" end
        if result==nil then return nil,reason end
        return result
    end
    function api.open(key,token,recoveryOnly)
        local r,why=update(key,function(old,now) return D.acquire(old,defaultProfile(),token,now,recoveryOnly) end,recoveryOnly==true)
        if not r then return nil,why end
        if r.owner~=token then return nil,"lost_session" end
        return {key=key,token=token,generation=r.generation,sequence=r.sequence,expires=r.expires,
            profile=D.copy(r.profile),preferences=D.copy(r.preferences),busy=false,closing=false,lost=false}
    end
    function api.ready(s)
        return s~=nil and not s.closing and not s.lost and clock()<s.expires-D.SAFETY
    end
    function api.flush(s,release)
        if s.lost then return false,"lost_session" end
        if s.busy then return false,"busy" end
        if clock()>=s.expires then s.lost=true; return false,"lost_session" end
        if s.closing and not release then return false,"closing" end
        s.busy=true
        -- Sequence advances even when response is lost: later snapshots cannot roll back.
        s.sequence=s.sequence+1
        local seq=s.sequence
        local profile=D.copy(s.profile)
        local preferences=D.copy(s.preferences)
        local r,why=update(s.key,function(old,now)
            return D.save(old,s.token,s.generation,seq,profile,preferences,now,release)
        end,release==true)
        s.busy=false
        if not r then
            if why=="lost_session" or why=="stale_sequence" or why=="invalid_snapshot" or why=="missing_record" or why=="unsupported_version" or why=="invalid_record" then s.lost=true end
            return false,why
        end
        if r.generation~=s.generation or r.sequence~=seq or r.owner~=(release and "" or s.token) then s.lost=true; return false,"unexpected_response" end
        s.expires=r.expires
        if release then s.lost=true end
        return true
    end
    return api
end
return table.freeze(S)
