import pathlib, json, hashlib, zipfile, struct, math, sys, collections
import numpy as np
import trimesh
R=pathlib.Path(__file__).resolve().parents[1]; M=json.loads((R/'docs/manifesto_malhas.json').read_text()); z=zipfile.ZipFile(sys.argv[1]); checks=0

def check(v,msg):
 global checks
 assert v,msg;checks+=1
for name,m in M['regions'].items():
 p=R/'IMPORTAR/01_CENAS'/m['file']; b=p.read_bytes(); check(hashlib.sha256(b).hexdigest()==m['sha256'],name+' hash'); sc=trimesh.load(p,process=False);check(len(sc.graph.nodes_geometry)==m['meshes'],name+' count');check(np.allclose(sc.extents,m['size'],atol=.01),name+' bounds');tris=[len(sc.geometry[g].faces) for n in sc.graph.nodes_geometry for _,g in [sc.graph[n]]];check(sum(tris)==m['triangles'] and max(tris)<=18000,name+' triangles');check(max(len(x.vertices) for x in sc.geometry.values())<=60000,name+' vertices');j=json.loads(b[20:20+struct.unpack_from('<I',b,12)[0]]);check(all('NORMAL' in q['attributes'] for x in j['meshes'] for q in x['primitives']),name+' normals'); print(name, len(tris),sum(tris),len(j.get('images',[])),'embedded images')
for p in (R/'IMPORTAR/02_IMAGENS').glob('*.png'):
 source='ATIVO/01_LOGOTIPO/logo_R3_transparente.png' if p.stem=='Logo' else 'ATIVO/16_INTERFACE_R3/icones/'+p.name
 check(p.read_bytes()==z.read(source),p.name+' original hash')
check(sum(v['meshes'] for v in M['regions'].values())==557,'mesh total')
# Walkable slabs and routes from Alpha02Layout. 2-stud raster, 1.5-stud character radius at obstacles.
floors=[(0,-176,320,192,12),(0,0,96,96,16),(-160,-112,96,96,16),(-88,0,80,192,16),(88,0,80,192,16)]
paths=[(0,-80,0,-48,12,16,24),(-48,-32,-112,-112,16,16,12)]
def floor(x,z):
 heights=[y for cx,cz,w,d,y in floors if abs(x-cx)<=w/2 and abs(z-cz)<=d/2]
 for ax,az,bx,bz,ay,by,w in paths:
  dx,dz=bx-ax,bz-az;t=((x-ax)*dx+(z-az)*dz)/(dx*dx+dz*dz)
  if 0<=t<=1 and math.hypot(x-ax-t*dx,z-az-t*dz)<=w/2:heights.append(ay+(by-ay)*t)
 return max(heights) if heights else None
def usable(x,z):
 y=floor(x,z)
 return y is not None and not any(abs(x-o['x'])<o['sx']/2+1.5 and abs(z-o['z'])<o['sz']/2+1.5 and o['y']+o['sy']/2>y+.5 for o in M['colliders'])
start=(0,-244);q=collections.deque([start]);seen={start};check(usable(*start),'spawn clear')
while q:
 x,z=q.popleft();a=floor(x,z)
 for dx,dz in ((2,0),(-2,0),(0,2),(0,-2)):
  pt=x+dx,z+dz
  if pt not in seen and usable(*pt) and abs(floor(*pt)-a)<=1.6:seen.add(pt);q.append(pt)
for x,z in [(8,-240),(8,-248),(-22,0),(0,0),(22,0),(0,40),(-160,-112),(-33,10),(-11,10),(11,10),(33,10),(-33,-10),(-11,-10),(11,-10),(33,-10)]:
 check(any((x-a)**2+(z-b)**2<=36 for a,b in seen),f'route to {(x,z)}')
check(all(floor(x,z) is None for x in range(-180,-139,5) for z in range(12,53,5)),'no unintended floor on PvP ring')
for o in M['colliders']:
 check(not (abs(o['x']+160)<20+o['sx']/2 and abs(o['z']-32)<20+o['sz']/2),'no collider in arena')
print('Offline geometry, files and route checks passed:',checks,'raster nodes:',len(seen))
