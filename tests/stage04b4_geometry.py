"""Offline B4 footprint/asset/voxel budget contract, not engine validation."""
import json, math, pathlib, re
R=pathlib.Path(__file__).resolve().parents[1]
def src(n):return (R/'src/server'/f'{n}.luau').read_text()
d={k:json.loads(v) for k,v in re.findall(r'(\w+)\s*=\[=\[(.*?)\]=\]',src('ArtDataR03'),re.S)}
m=d['manifest']['models'];req=d['requirements']; inv=d['inventory']
p=src('Stage04B4Plan')
def rows(k):
    # Entire balanced literal table (rows cannot have nested tables).
    start=p.index('P.'+k+'={')+len('P.'+k+'={')
    t=p[start:]; depth=1
    for i,c in enumerate(t):
        if c=='{':depth+=1
        if c=='}':depth-=1
        if depth==0:return json.loads('['+t[:i].replace('{','[').replace('}',']').strip().rstrip(',')+']')
    raise AssertionError(k)
land,water=rows('land'),rows('water')
def intersects(a,b,epsilon=1e-6):
    return min(a[1],b[1])-max(a[0],b[0])>epsilon and min(a[3],b[3])-max(a[2],b[2])>epsilon
def inside(a,b):
    return a[0]>=b[0]-1e-5 and a[1]<=b[1]+1e-5 and a[2]>=b[2]-1e-5 and a[3]<=b[3]+1e-5
for group in (land,water):
    for i,a in enumerate(group):
        assert a[0]<a[1] and a[2]<a[3] and inside(a,[-768,768,-768,-464]),a
        assert all(not intersects(a,b) for b in group[i+1:]),a
        if group is water:assert all(v%4==0 for v in a),a
assert not any(intersects(a,b) for a in land for b in water)
assert [-200,-168,-768,-464] in water and [168,200,-768,-464] in water
def bounds(key,x,z,yaw):
    s=m[key];a=math.radians(yaw);co,si=math.cos(a),math.sin(a)
    v=[(x+co*dx+si*dz,z-si*dx+co*dz) for dx in (s['bounds'][0][0],s['bounds'][1][0]) for dz in (s['bounds'][0][2],s['bounds'][1][2])]
    return [min(t[0] for t in v),max(t[0] for t in v),min(t[1] for t in v),max(t[1] for t in v)]
placements=rows('buildings')
for key,template in [('trees','tree_0'),('lamps','lamp_0'),('benches','bench_0'),('flowers','flowers_0'),('roads','east_link')]:
    for i,(x,z) in enumerate(rows(key),1):
        placements.append([key+str(i),('tree_1' if key=='trees' and i%2==0 else template),x,z,90 if key=='roads' else 0])
footprints=[]
meshes=colliders=lights=0
for name,key,x,z,yaw in placements:
    s=m[key];r=bounds(key,x,z,yaw)
    assert inv[s['asset_id']]['sha256']==s['sha256'] and s['asset_id'] in req
    area=(r[1]-r[0])*(r[3]-r[2])
    covered=sum(max(0,min(r[1],a[1])-max(r[0],a[0]))*max(0,min(r[3],a[3])-max(r[2],a[2])) for a in land)
    assert abs(area-covered)<1e-4,name
    assert not any(intersects(r,b) for _,b in footprints),(name,[n for n,b in footprints if intersects(r,b)])
    footprints.append((name,r))
    meshes+=req[s['asset_id']]['mesh_nodes'];colliders+=len(s['colliders'])
    if key in ('lamp_0','BR_ARC_002_INTERIOR_R04_LAYOUT','BR_MON_002'): lights+=len(s['lights'])
b2=json.loads(re.search(r'planJson\s*=\[=\[(.*?)\]=\]',src('Stage04B2Plan'),re.S)[1])
for n,r in footprints:
    for b in b2['placements']:
        rb=bounds(b['template'],b['x'],b['z'],b['yaw'])
        assert not intersects(r,rb), (n,b['name'],r,rb)
# Walkable surfaces, two quays/rail sets, ground, coastal paths.
structural=2+2*len(land)+16+24+len(rows('paths'))
parts=meshes+colliders+structural
assert parts<=850 and lights<=16,(parts,lights)
assert len(rows('buildings'))==9 and len(rows('residentialLots'))==4
w=src('WorldBuilder');b=src('Stage04B4Candidate')
assert 'District.mount(world)' in w and 'BR_Stage04B4QA' in w and 'RunService:IsStudio()' in w
assert 'rollbackWater' in w and 'BLOCKED_BASE_WORLD_RUNNING' in w
assert 'Enum.Material.Water' in b and 'ReadVoxels' in b and 'WriteVoxels' in b and 'terrain:Clear' not in b
print(f'PASS B4 {len(placements)} approved placements, {meshes} meshes, {colliders} colliders, {structural} structural parts, total {parts}/850; {lights}/16 lights; {len(water)} disjoint aligned voxel regions')
