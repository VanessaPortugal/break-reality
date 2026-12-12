-- Project-only input policy; never override native I/O, movement or camera.
local C={}
C.KEYS=table.freeze({inventory="B",menu="M",quality="K",extract="E",apply="E",activate="F",reset="R"})
C.RANGE=table.freeze({source=7,station=7,terminal=9,impact=9,gate=10})
function C.visible(kind,owner,user,selected,count,blocked)
    if blocked or (owner~=0 and owner~=user) then return false end
    if kind=="apply" then return selected and count<2 end
    if kind=="activate" then return count>0 end
    return true
end
-- Tutorial only advances from confirmed server events. Reset/respawn do not grant progress.
function C.advance(step,event,count)
    if step==0 and event=="extract" then return 1 end
    if step==1 and event=="apply" and count==1 then return 2 end
    if step==2 and event=="activate" and count>0 then return 3 end
    if step==3 and event=="apply" and count==2 then return 4 end
    if step==4 and event=="activate" and count==2 then return 5 end
    return step
end
return table.freeze(C)
