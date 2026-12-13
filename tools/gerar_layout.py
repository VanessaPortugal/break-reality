import json, pathlib, math
r=pathlib.Path(__file__).resolve().parents[1];m=json.loads((r/'docs/manifesto_malhas.json').read_text());regions=m['regions']
def vec(v):return '{'+','.join(f'{x:.5f}' for x in v)+'}'
# 4 asymmetric mesh landmarks per scene verify correct orientation after import.
s=['-- Generated from measured original ART008-R5 geometry. No asset IDs.','local L={}','L.regions={']
for k,v in regions.items():
    c=v['center'];parts=v['parts']; sent=[]
    for axis,sign in [(0,1),(0,-1),(2,1),(2,-1)]:
        p=max(parts,key=lambda p:sign*(p['center'][axis]-c[axis]));
        if p not in sent:sent.append(p)
    s.append(f'    {k}={{size={vec(v["size"])},center={vec(c)},count={v["meshes"]},marks={{')
    for p in sent:s.append(f'        ["{p["name"]}"]={vec(p["center"])},')
    s.append('    }},')
s+=['}','L.obstacles={']
for o in m['colliders']:s.append('    {"'+o['region']+'_'+o['id']+'",'+','.join(str(o[k]) for k in ('x','y','z','sx','sy','sz'))+'},')
s+=['}','-- Collider slabs: physical only, art is the exact imported geometry.','L.floors={','    {"SPAWN",0,12,-176,320,192},','    {"LAB",0,16,0,96,96},','    {"TRAIN",-160,16,-112,96,96},','    {"LabWest",-88,16,0,80,192},','    {"LabEast",88,16,0,80,192},','}','L.routes={','    {"South",0,12,-80,0,16,-48,24},','    {"Training",-48,16,-32,-112,16,-112,12},','}','function L.contains(x,z,margin)','    for _,f in ipairs(L.floors) do if math.abs(x-f[2])<=f[5]/2+margin and math.abs(z-f[4])<=f[6]/2+margin then return true end end','    for _,b in ipairs(L.routes) do','        local dx,dz=b[5]-b[2],b[7]-b[4];local t=math.clamp(((x-b[2])*dx+(z-b[4])*dz)/(dx*dx+dz*dz),0,1)','        if (x-b[2]-dx*t)^2+(z-b[4]-dz*t)^2<=(b[8]/2+margin)^2 then return true end','    end','    return false','end','return table.freeze(L)']
(r/'src/server/Alpha02Layout.luau').write_text('\n'.join(s)+'\n')
