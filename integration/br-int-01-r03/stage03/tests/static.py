"""Offline source, approved catalog and activation-boundary checks; run at repo root."""
from pathlib import Path
import csv
import hashlib
import json
import re

root = Path('.')
folder = root / 'integration/br-int-01-r03/stage03/tests'
base = {r['path']: r['sha'] for r in json.loads((folder/'base_source_blobs.json').read_text())}
changed = {
    'src/server/ResearchDomainR03.luau', 'src/server/ResearchSessionR03.luau',
    'src/server/CollectibleR03.luau', 'src/server/InventoryService.luau',
    'src/client/Missions.client.luau'
}
added = {
    'src/server/MissionCatalogR03.luau', 'src/server/MissionEventsR03.luau',
    'src/server/CrystalGateR03.luau', 'src/server/ResearchPersistenceR03.luau',
    'src/client/CrystalVisibilityR03.client.luau'
}
def git_blob(p):
    b = Path(p).read_bytes()
    return hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()

assert len(base) == 55
assert set(str(p) for p in Path('src').rglob('*') if p.is_file()) == set(base)|added
assert {p for p,sha in base.items() if git_blob(p)!=sha} == changed
print('PASS 50 unchanged original source blobs; 5 authorized modifications, 5 additions')

cat = root/'integration/br-int-01-r03/stage02/art/QUEST_CATALOG_R03.csv'
assert hashlib.sha256(cat.read_bytes()).hexdigest()=='68157003a556087969159ab4250615ebac12d02fd0414ec04642c24d2d518c72'
data=list(csv.DictReader(cat.open(encoding='utf-8-sig'), delimiter=';'))
assert len(data)==100 and len({row['id'] for row in data})==100
a={r['id']:(int(r['xp']),int(r['credits'])) for r in data if r['fase']=='A'}
assert len(a)==30 and sum(r['fase']=='B' for r in data)==59 and sum(r['fase']=='C' for r in data)==11
source=Path('src/server/MissionCatalogR03.luau').read_text()
matches=re.findall(r'\{id="([^"]+)",name="[^"]+",wave="(A[123])",xp=(\d+),rc=(\d+),target=(\d+),',source)
assert len(matches)==30
assert {i:(int(x),int(rc)) for i,w,x,rc,target in matches}==a
assert (sum(x for x,_ in a.values()),sum(rc for _,rc in a.values()))==(1080,289)
assert {w:(sum(1 for _,v,*_ in matches if v==w),sum(int(rc) for _,v,x,rc,_ in matches if v==w)) for w in ['A1','A2','A3']}=={'A1':(7,82),'A2':(5,47),'A3':(18,160)}
print('PASS approved 100-row catalog, exact 30 A entries, 59 B and 11 C unchanged')

for p in added|changed:
    content=Path(p).read_text()
    assert 'GetService("DataStoreService")' not in content, p
    assert 'MarketplaceService' not in content,p
    assert 'Publish' not in content,p
    if p!='src/server/InventoryService.luau':
        assert 'Instance.new("RemoteEvent")' not in content,p
bootstrap=Path('src/server/Prototype.server.luau').read_text()
for name in ('CollectibleR03','configureCollection','configureWorld','ResearchPersistenceR03'):
    assert name not in bootstrap,name
assert 'shopEnabled=false' in Path('src/server/ResearchDomainR03.luau').read_text()
print('PASS no new grant remote, spending service, live persistence or world binding')
