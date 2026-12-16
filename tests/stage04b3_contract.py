"""Offline source/approved asset/installer contracts; not engine physics."""
import hashlib,json,pathlib,re
R=pathlib.Path(__file__).resolve().parents[1]
def blob(p):
 b=p.read_bytes();return hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()
I=R/'integration/br-int-01-r03'
pins=json.loads((I/'stage04b3/tools/source_versions_b3.json').read_text())
for path,h in pins['source_blobs'].items(): assert blob(R/path)==h,path
for path,h in pins['accepted']['stage04b2'].items():
 if path not in pins['source_blobs']:assert blob(R/path)==h,path
assert pins['accepted']['stage04b2']['src/server/Stage04B2Candidate.luau']=='698dc8e2d6dfef2f8edd28f99c4169c374f8fef9'
art=(R/'src/server/ArtDataR03.luau').read_text()
d={k:json.loads(v) for k,v in re.findall(r'(\w+)\s*=\[=\[(.*?)\]=\]',art,re.S)}
assert len(d['manifest']['models'])==121 and len(d['requirements'])==18
assert sum(v['mesh_nodes'] for v in d['requirements'].values())==390
for name,n in [('BR_ARC_002_INTERIOR_R04_LAYOUT',1),('BR_ARC_001_R05_INTERIOR',1),('tree_0',8),('lamp_0',6)]:
 s=d['manifest']['models'][name];assert d['inventory'][s['asset_id']]['sha256']==s['sha256']
# Bounding budget: procedural <= 300; approved 166 visual meshes and 316 colliders.
wb=(R/'src/server/WorldBuilder.luau').read_text()
assert 'District.mount(world)' in wb and 'RunService:IsStudio()' in wb and 'BR_Stage04B3QA' in wb
assert 'candidate:Destroy();error(city,2)' in wb
assert 'BR_WalkFloor' in (R/'src/server/Stage04B3Candidate.luau').read_text()
print('PASS B3 pinned files, unchanged gameplay sources, 18 approved templates, QA gate and recovery contract')
