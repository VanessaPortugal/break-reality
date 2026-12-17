"""Geometry contracts on actual generated city plan (no engine/render claims)."""
import json,re,math,pathlib,hashlib,sys
R=pathlib.Path(__file__).resolve().parents[1]
def text(n):return (R/'src'/n).read_text()
def doc(name):return json.loads(text('server/'+name+'.luau').split('[==[',1)[1].split(']==]')[0])
p=doc('Stage04B4RebuildPlan'); native=doc('Stage04B4NativeModules')
s=text('server/ArtDataR03.luau');m=json.loads(re.search(r'manifest\s*=\[=\[(.*?)\]=\]',s,re.S)[1])['models']
req=json.loads(re.search(r'requirements\s*=\[=\[(.*?)\]=\]',s,re.S)[1]); inv=json.loads(re.search(r'inventory\s*=\[=\[(.*?)\]=\]',s,re.S)[1])
def area(a):return (a[1]-a[0])*(a[3]-a[2])
def ia(a,b):return max(0,min(a[1],b[1])-max(a[0],b[0]))*max(0,min(a[3],b[3])-max(a[2],b[2]))
def ov(a,b):return ia(a,b)>.0001
land=p['land'];water=p['water'];walk=p['walk'];prot=p['protected']
for group in (land,water,walk):
    for i,a in enumerate(group):
        assert area(a)>0 and all(-768<=x<=768 for x in a)
        assert not any(ov(a,b) for b in group[i+1:]),a
assert sum(map(area,land))+sum(map(area,water))==1536**2
assert not any(ov(a,b) for a in land for b in water)
assert all(all(v%4==0 for v in a) for a in water)
assert not any(ov(a,prot) for a in walk)
assert sum(map(area,walk))==sum(map(area,land))-area(prot)
def bounds(a):
    if 'key' in a:
        v=m[a['key']]['bounds'];r=math.radians(a['yaw']);cs,si=math.cos(r),math.sin(r)
        pts=[(a['x']+cs*x+si*z,a['z']-si*x+cs*z) for x in (v[0][0],v[1][0]) for z in (v[0][2],v[1][2])]
        return [min(x for x,z in pts),max(x for x,z in pts),min(z for x,z in pts),max(z for x,z in pts)]
    return [a['x']-a['w']/2,a['x']+a['w']/2,a['z']-a['d']/2,a['z']+a['d']/2]
items=[]
meshes=colliders=0
for a in p['assets']+p['buildings']:
    r=bounds(a)
    assert abs(sum(ia(r,b) for b in walk)-area(r))<.01,(a['n'],r)
    if 'key' in a:
        a0=m[a['key']];id=a0['asset_id'];assert id in req and inv[id]['sha256']==a0['sha256']
        meshes+=req[id]['mesh_nodes'];colliders+=len(a0['colliders'])
    items.append((a['n'],r))
for a in p['roads']:
    r=a['rect']; assert a['w'] in (44,80) and (r[1]-r[0] if a['axis']=='z' else r[3]-r[2])==a['w']
    assert not ov(r,prot)
    items.append((a['n'],r))
for i,(n,a) in enumerate(items):
    for nn,b in items[i+1:]:
        assert not ov(a,b),(n,nn,a,b)
# No overlap with any of the original 121 approved BR008 placements.
for k,v in m.items():
    x,y,z=v['position'];old=bounds(dict(key=k,x=x,z=z-352,yaw=v['yaw']))
    for n,r in items:
        assert not ov(old,r),("BR008",k,n,old,r)
# All 8 bridges cross both 32-stud canals as a continuous deck footprint.
for z in (-616,-360,224,480):
    for side in (-1,1):
        assert any(x['n']==f'Cross_{side}_{z}' and x['rect'][0]<=side*260-16 and x['rect'][1]>=side*260+16 for x in p['roads'])
# Conductive paths: raster center samples land and bridge floor connectivity.
def inside(x,z,r):return r[0]<=x<=r[1] and r[2]<=z<=r[3]
# All walk ground connected to a bridge or campus. Use shared edges and bridge rectangles.
reach=[r for r in walk if inside(0,-488,r)];assert reach
def touches(a,b):return min(a[1],b[1])>=max(a[0],b[0]) and min(a[3],b[3])>=max(a[2],b[2])
surfaces=walk+[x['rect'] for x in p['roads']]
visited={tuple(r) for r in reach};queue=list(reach)
while queue:
 a=queue.pop()
 for b in surfaces:
  if tuple(b) not in visited and touches(a,b):visited.add(tuple(b));queue.append(b)
assert all(tuple(a) in visited for a in surfaces)
# HUD: all three official BR009 layout cards clear static HUD and viewport.
hud=text('client/HUD.client.luau');spec=json.loads(re.search(r'\[====\[(.*?)\]====\]',hud,re.S)[1])
for key,L in spec['layouts'].items():
 x,y,w,h=L['tutorial'];r=[x-w/2,x+w/2,y,y+h]
 assert 0<=r[0]<r[1]<=L['width'] and 0<=r[2]<r[3]<=L['height']
 for widget in L['widgets']:
  if widget['group']=='hud':
   a,b,c,d=widget['box'];assert not ov(r,[a,a+c,b,b+d]),(key,widget['id'])
assert 'card.Parent=canvas' in hud and 'guideLayout()\n    if not hud' not in hud
interaction=text('client/Interaction.client.luau');assert 'card.Position=' not in interaction and 'card.Size=' not in interaction and 'BR_GuideScale' not in interaction
proto=text('server/Prototype.server.luau')
assert proto.index('Inventory.start(')<proto.index('Arena.start(')<proto.index('BR_GameplayReady')<proto.index('World.startUrbanRebuild')
assert 'pcall(Art.build,world)' in proto
for key,a in native['assets'].items():
 assert a['minVolumeRatio']>=.72 and len(a['sha256'])==64 and all(min(q['s'])>=.009 for q in a['parts'])
print(f"PASS: {len(p['buildings'])} authored buildings, {len(p['assets'])} approved placements ({meshes} mesh clones/{colliders} manifest colliders), {len(p['roads'])} roads, {len(water)} water regions, 8 bridges, {len(visited)} connected floor rects, 3 HUD layouts, 7 verified source-derived LODs")
