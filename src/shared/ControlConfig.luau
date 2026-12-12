-- Project hotkeys only. Native I/O camera zoom, backpack, movement and CoreGui untouched.
local C={}
C.KEYS=table.freeze({inventory="B",menu="M",quality="K",extract="E",apply="E",activate="F",reset="R"})
C.RANGE=table.freeze({source=7,station=7,terminal=9,impact=9,gate=10})
function C.promptVisible(kind,owner,user,selected,applied,blocked)
    if blocked then return false end
    if owner~=0 and owner~=user then return false end
    if kind=="apply" then return selected and applied<2 end
    if kind=="activate" then return applied>0 end
    if kind=="reset" then return applied>0 or selected end
    return true
end
function C.tutorial(previous,event)
    if previous==0 and event=="extract" then return 1 end
    if previous==1 and event=="apply" then return 2 end
    if previous==2 and event=="activate" then return 3 end
    return previous
end
return table.freeze(C)
