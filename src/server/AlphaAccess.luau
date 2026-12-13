-- Pure access policy. Studio remains isolated; hosted alpha is explicitly allowlisted.
local A={}
local function id(n)
    return type(n)=="number" and n>0 and n<=9007199254740991 and n%1==0
end
function A.parse(raw)
    if type(raw)~="string" or #raw>512 or not raw:match("^%d[%d, ]*$") then return nil end
    local out,n={},0
    for token in raw:gmatch("[^,]+") do
        local trimmed=token:match("^%s*(%d+)%s*$")
        local value=trimmed and tonumber(trimmed)
        if not id(value) or out[value] then return nil end
        out[value]=true; n=n+1
        if n>8 then return nil end
    end
    -- Reject empty comma elements, including trailing commas.
    local _,commas=raw:gsub(",","")
    if n~=commas+1 then return nil end
    return out
end
function A.allowed(studio,settings,universe,place,user)
    if studio==true then return true end
    if type(settings)~="table" or settings.enabled~=true or not id(universe) or not id(place)
        or not id(user) or settings.universe~=universe or settings.place~=place then return false end
    local list=A.parse(settings.users)
    return list~=nil and list[user]==true
end
return table.freeze(A)
