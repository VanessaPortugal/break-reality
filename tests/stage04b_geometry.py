# Offline geometry regression; no Roblox engine or external dependencies.
import json,re,pathlib,math
root=pathlib.Path(__file__).resolve().parents[1]
src=(root/'src/server/ArtDataR03.luau').read_text()
data=json.loads(re.search(r'manifest\s*=\[=\[(.*?)\]=\]',src,re.S)[1])
req=json.loads(re.search(r'requirements\s*=\[=\[(.*?)\]=\]',src,re.S)[1])
s=data['models']['avenue_0']
assert len(data['models'])==121 and sum(len(m['colliders']) for m in data['models'].values())==581
assert len(req)==18 and s['asset_id']=='BR_ROAD_001_BR008_R02'
assert req[s['asset_id']]['mesh_nodes']==12 and len(s['colliders'])==11
assert s['bounds'][0][0]==-40 and s['bounds'][1][0]==40
assert s['bounds'][0][2]==-24 and s['bounds'][1][2]==24
edge=-352+s['position'][2]-24
assert edge==-464
for z in (-488,-536):
    assert z+24==edge and z-24>=-768
    edge=z-24
assert edge==-560
# Conservative projected bounds of existing visual placements.
for name,m in data['models'].items():
    a=math.radians(m.get('yaw',0))
    pts=[(m['position'][0]+math.cos(a)*x+math.sin(a)*z,-352+m['position'][2]-math.sin(a)*x+math.cos(a)*z) for x in (m['bounds'][0][0],m['bounds'][1][0]) for z in (m['bounds'][0][2],m['bounds'][1][2])]
    assert not (max(p[0] for p in pts)>-40+1e-6 and min(p[0] for p in pts)<40-1e-6 and max(p[1] for p in pts)>-560+1e-6 and min(p[1] for p in pts)<-464-1e-6),name
print('PASS manifest counts, road width, seam, bounds and projected BR008 non-overlap; terrain and engine NOT_RUN')
