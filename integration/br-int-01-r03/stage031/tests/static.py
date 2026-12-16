import csv, hashlib,json,re
from pathlib import Path
root=Path('integration/br-int-01-r03/stage031')
m=json.loads((root/'tools/source_versions.json').read_text())
base=m['accepted']['stage03']
target=m['target']
def blob(path):
 b=Path(path).read_bytes()
 return hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()
expected_changes={
'src/client/CrystalVisibilityR03.client.luau','src/client/Interaction.client.luau','src/client/Missions.client.luau',
'src/server/ArenaService.luau','src/server/ImpactService.luau','src/server/PortalR03.luau','src/server/Prototype.server.luau',
'src/server/ResearchDomainR03.luau','src/server/WorldRecoveryR03.luau'}
expected_add={'src/server/BenchBridgeR031.luau','src/server/MissionRuntimeR031.luau','src/server/MissionWorldBridgeR031.luau'}
assert len(base)==60 and len(target)==63
assert set(target)=={str(p) for p in Path('src').rglob('*.luau')}
assert all(blob(k)==v for k,v in target.items())
assert {k for k,v in base.items() if target.get(k)!=v}==expected_changes
assert set(target)-set(base)==expected_add
assert all(base[k]==target[k] for k in ['src/server/ArtDataR03.luau','src/server/ArtLoaderR03.luau','src/server/Alpha02Layout.luau','src/server/WorldBuilder.luau','src/shared/WorldConfig.luau','src/client/HUD.client.luau','src/shared/QuestCatalogR03.luau','src/server/MissionCatalogR03.luau','src/server/PersistenceRules.luau','src/server/PersistenceService.luau'])
print('PASS 51/60 unchanged Stage03 sources; approved art/HUD/catalog/legacy persistence unchanged, 9 changes + 3 additions')
cat=Path('integration/br-int-01-r03/stage02/art/QUEST_CATALOG_R03.csv')
assert hashlib.sha256(cat.read_bytes()).hexdigest()=='68157003a556087969159ab4250615ebac12d02fd0414ec04642c24d2d518c72'
rows=list(csv.DictReader(cat.open(encoding='utf-8-sig'),delimiter=';'))
assert len(rows)==100 and sum(r['fase']=='A' for r in rows)==30
for k in expected_changes|expected_add:
 s=Path(k).read_text()
 assert 'GetService("DataStoreService")' not in s and 'MarketplaceService' not in s,k
 assert 'Instance.new("RemoteEvent")' not in s or k=='src/server/ArenaService.luau',k # existing unchanged remote in arena
prototype=Path('src/server/Prototype.server.luau').read_text()
assert 'MissionRuntime.start(' in prototype and 'MissionRuntime.training' in prototype
for illegal in ['ResearchPersistenceR03','CollectibleR03','PortalR03','BenchBridgeR031','Mission03']:
 assert illegal not in prototype,illegal
assert 'shopEnabled=false' in Path('src/server/ResearchDomainR03.luau').read_text()
assert not any('LIVE_ENABLED=true' in p.read_text() for p in Path('src/server').glob('*.luau'))
assert 'plans={}' in Path('src/server/MissionWorldBridgeR031.luau').read_text()
print('PASS exact 100 catalog rows, no live persistence/purchases/remote grants or unreviewed world activation')
# Check every require referring directly to the mapped source folder.
for path in Path('src').rglob('*.luau'):
 for owner,req in re.findall(r'require\((script\.Parent|shared):WaitForChild\("([^"]+)"\)\)',path.read_text()):
  group=path.parent if owner=='script.Parent' else Path('src/shared')
  assert (group/(req+'.luau')).exists(),(path,req)
print('PASS internal module dependency map')
