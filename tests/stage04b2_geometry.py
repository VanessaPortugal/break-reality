#!/usr/bin/env python3
"""Static approved-template geometry QA; NOT Roblox Studio, terrain or FPS."""
import json,math,pathlib,re
root=pathlib.Path(__file__).resolve().parents[1]
art=(root/'src/server/ArtDataR03.luau').read_text()
plan=(root/'src/server/Stage04B2Plan.luau').read_text()
m=json.loads(re.search(r'manifest\s*=\[=\[(.*?)\]=\]',art,re.S)[1])['models']
req=json.loads(re.search(r'requirements\s*=\[=\[(.*?)\]=\]',art,re.S)[1])
p=json.loads(re.search(r'planJson\s*=\[=\[(.*?)\]=\]',plan,re.S)[1])
rows=p['placements']
assert len(m)==121 and sum(len(v['colliders']) for v in m.values())==581
assert len(req)==18 and len(rows)==104 and len({r['name'] for r in rows})==104
counts={z:sum(r['zone']==z for r in rows) for z in {r['zone'] for r in rows}}
assert counts['AVENUE_80']==6 and counts['SECONDARY_44']==12 and counts['BRIDGE_DECK_QA']==2
assert sum(z.endswith('PROMENADE') for z in counts for _ in range(counts[z]))==72
assert sum(z.endswith('FURNITURE') for z in counts for _ in range(counts[z]))==12
assert len(p['canal_reservations'])==2 and all(c['status']=='RESERVED_NO_WATER' for c in p['canal_reservations'])
assert [(r['x'],r['z']) for r in rows if r['zone']=='AVENUE_80']==[(0,-488-48*i) for i in range(6)]
assert sorted((r['x'],r['z']) for r in rows if r['zone']=='BRIDGE_DECK_QA')==[(-184,-616),(184,-616)]
meshes=colliders=0
for r in rows:
    spec=m[r['template']];asset=spec['asset_id']
    assert asset in req and spec['sha256'] and r['y']==12
    meshes+=req[asset]['mesh_nodes'];colliders+=len(spec['colliders'])
    a=math.radians(r['yaw']);co,si=math.cos(a),math.sin(a)
    corners=[(r['x']+co*x+si*z,r['z']-si*x+co*z) for x in (spec['bounds'][0][0],spec['bounds'][1][0]) for z in (spec['bounds'][0][2],spec['bounds'][1][2])]
    assert all(-768-1e-5<=x<=768+1e-5 and -768-1e-5<=z<=-464+1e-5 for x,z in corners),r['name']
assert req[m['avenue_0']['asset_id']]['mesh_nodes']==12
assert all(abs(m[r['template']]['bounds'][1][0]-m[r['template']]['bounds'][0][0]-44)<.001 for r in rows if r['zone'] in ('SECONDARY_44','BRIDGE_DECK_QA'))
wb=(root/'src/server/WorldBuilder.luau').read_text()
assert 'RunService:IsStudio()' in wb and 'BR_Stage04B2QA' in wb and 'extension.contains' in wb
assert 'District.mount(world)' in wb
assert 'BR_04B2Zone' in (root/'src/server/Stage04B2Candidate.luau').read_text()
print(f'PASS offline static: original 121/581 unchanged; extension {len(rows)} placements, {meshes} reused approved meshes, {colliders} colliders; roads, promenades, two bridge decks, no water; Studio NOT_RUN')
