-- In-memory UpdateAsync fake, no access to live DataStore.
local M={}
function M.new(copy)
    local self={records={},calls=0,failBefore=0,failAfter=0,replay=false}
    function self:UpdateAsync(key,transform)
        self.calls=self.calls+1
        if self.failBefore>0 then self.failBefore=self.failBefore-1; error("mock unavailable") end
        local old=self.records[key]
        if self.replay then transform(old and copy(old) or nil) end
        local result=transform(old and copy(old) or nil)
        if result==nil then return nil end
        self.records[key]=copy(result)
        if self.failAfter>0 then self.failAfter=self.failAfter-1; error("mock response lost") end
        return copy(result)
    end
    return self
end
return table.freeze(M)
