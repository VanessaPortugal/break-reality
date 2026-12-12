-- Deterministic per-server allocator; player instances are opaque keys.
local A={}
function A.new(limit)
    assert(type(limit)=="number" and limit>=1 and limit%1==0,"invalid capacity")
    local assigned,slots,pending={},{},{}
    local serial=0
    local api={}
    function api.claim(player)
        if assigned[player] then return assigned[player] end
        for i=1,limit do
            if not slots[i] then
                slots[i]=player; assigned[player]=i; pending[player]=nil
                return i
            end
        end
        if not pending[player] then serial=serial+1; pending[player]=serial end
        return nil
    end
    function api.release(player,valid)
        pending[player]=nil
        local slot=assigned[player]
        if not slot then return nil end
        assigned[player]=nil; slots[slot]=nil
        local nextPlayer,nextOrder=nil,math.huge
        for waiting,order in pairs(pending) do
            if not valid(waiting) then pending[waiting]=nil
            elseif order<nextOrder then nextPlayer,nextOrder=waiting,order end
        end
        return nextPlayer
    end
    return api
end
return table.freeze(A)
