"""Prepare actual ART008 geometry, preserving triangles and PBR materials; no mesh simplification."""
import io, zipfile, pathlib, json, hashlib, math, re, collections, sys
import numpy as np
import trimesh
from trimesh.visual.texture import TextureVisuals
from trimesh.visual.color import ColorVisuals
root=pathlib.Path(__file__).resolve().parents[1]
z=zipfile.ZipFile(sys.argv[1]); output=root/'IMPORTAR/01_CENAS'; output.mkdir(parents=True,exist_ok=True)
manifest={}; audit=[]; obstacles=[]

def load(path): return trimesh.load(io.BytesIO(z.read(path)),file_type='glb',process=False)
def region(r): return load(f'ATIVO/20_R5_MUNDO/regioes/{r}_R5.glb')
def extract(scene):
    for node in sorted(scene.graph.nodes_geometry):
        t,g=scene.graph[node]; m=scene.geometry[g].copy();m.apply_transform(t); yield node,m

def namekey(m):
    if not hasattr(m.visual,"material"): return "vertexcolor", "vertexcolor"
    mat=m.visual.material
    h=hashlib.sha256()
    for key,val in sorted(mat._data.items()):
        h.update(key.encode()); h.update(val.tobytes() if hasattr(val,"tobytes") else repr(val).encode())
    return re.sub(r'[^A-Za-z0-9]','',mat.name or 'material'),h.hexdigest()

def bounds(meshes):return np.array([np.min([m.bounds[0] for m in meshes],axis=0),np.max([m.bounds[1] for m in meshes],axis=0)])

def place_model(meshes,x,y,zz,maxdims):
    b=bounds(meshes); size=b[1]-b[0]; factor=min(np.array(maxdims)/np.maximum(size,.0001)); anchor=np.array([(b[0,0]+b[1,0])/2,b[0,1],(b[0,2]+b[1,2])/2]); result=[]
    for m in meshes:
        m=m.copy();m.apply_translation(-anchor);m.apply_scale(factor);m.apply_translation([x,y,zz]);result.append(m)
    return result

def add_obstacle(region,group,meshes):
    b=bounds(meshes); size=b[1]-b[0]; center=b.mean(axis=0)
    # Conservative box only for selected visibly solid ground-level objects, not arches/pavers/foliage.
    if size[0]<1.5 or size[2]<1.5 or size[1]<1.5: return
    # Shrink horizontal footprint to leave walkways and avoid bounding empty ornament space.
    obstacles.append(dict(region=region,id=group,x=round(float(center[0]),3),y=round(float(b[0,1]+min(size[1],12)/2),3),z=round(float(center[2]),3),sx=round(float(size[0]*.72),3),sy=round(float(min(size[1],12)),3),sz=round(float(size[2]*.72),3)))

def prepare(r,items):
    # World-transformed original triangles. Group by material and 160-stud spatial tile, 18k face cap.
    grouped=collections.defaultdict(list)
    for name,m in items:
        key,mat_hash=namekey(m); center=m.bounds.mean(axis=0)
        grouped[(key,mat_hash,math.floor(center[0]/160),math.floor(center[2]/160))].append(m)
    scene=trimesh.Scene(); allmesh=[]; parts=[]; index=0; total=0; largest=0
    for (key,_,tx,tz),meshes in sorted(grouped.items(),key=lambda v:(v[0][0],v[0][2],v[0][3],str(v[0][1]))):
        chunks=[]; curr=[]; faces=0; verts=0
        for m in meshes:
            nf,nv=len(m.faces),len(m.vertices)
            assert nf<=18000 and nv<=60000,(r,key,nf,nv)
            if curr and (faces+nf>18000 or verts+nv>60000):chunks.append(curr);curr=[];faces=verts=0
            curr.append(m);faces+=nf;verts+=nv
        if curr:chunks.append(curr)
        for chunk in chunks:
            # concatenate geometry and UVs without welding, keeping exact material of each group.
            vertices=[];fs=[];uv=[];normals=[];colors=[];offset=0
            for m in chunk:
                vertices.append(m.vertices.copy());fs.append(m.faces.copy()+offset);offset+=len(m.vertices)
                u=getattr(m.visual,'uv',None);uv.append(np.array(u) if u is not None else np.zeros((len(m.vertices),2)))
                normals.append(m.vertex_normals.copy())
                if key=="vertexcolor": colors.append(m.visual.vertex_colors.copy())
            v=np.concatenate(vertices);f=np.concatenate(fs); mm=trimesh.Trimesh(vertices=v,faces=f,vertex_normals=np.concatenate(normals),process=False,visual=(ColorVisuals(vertex_colors=np.concatenate(colors)) if key=="vertexcolor" else TextureVisuals(uv=np.concatenate(uv),material=chunk[0].visual.material)))
            assert len(mm.faces)<=18000 and len(mm.vertices)<=60000
            index+=1; total+=len(mm.faces);largest=max(largest,len(mm.faces));allmesh.append(mm)
            # Name suffix used by Studio material adapter.
            nm=f'{r}_{index:04d}_{key}'
            scene.add_geometry(mm,node_name=nm,geom_name=nm)
            parts.append({"name":nm,"center":mm.bounds.mean(axis=0).tolist(),"size":mm.extents.tolist(),"material":key})
    bb=bounds(allmesh); center=bb.mean(axis=0); size=bb[1]-bb[0]
    # Center scene for predictable importer placement; manifest restores exact world coordinates.
    scene.apply_translation(-center)
    out=output/f'BR_A02_{r}.glb';out.write_bytes(scene.export(file_type='glb',include_normals=True))
    reloaded=trimesh.load(out,process=False);actual=sum(len(reloaded.geometry[g].faces) for n in reloaded.graph.nodes_geometry for _,g in [reloaded.graph[n]])
    assert actual==total,(r,actual,total)
    assert np.allclose(reloaded.extents,size,atol=.005),(r,reloaded.extents,size)
    manifest[r]={'file':out.name,'center':center.round(5).tolist(),'size':size.round(5).tolist(),'meshes':index,'triangles':total,'max_triangles':largest,'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'parts':parts}
    print(r,index,total,largest,flush=True)

for r in ['PLAZA','LAB','TRAIN','ARENA','ROAD','TERRAIN']:
    sc=load('ATIVO/15_MUNDO_COMPLETO/TERRAIN.glb') if r=='TERRAIN' else region(r)
    items=list(extract(sc)); before=sum(len(m.faces) for _,m in items)
    if r=='LAB':
        group=collections.defaultdict(list)
        for n,m in items:group[n.split('_R2_')[0].split('_R5_')[0]].append((n,m))
        out=[]
        # Main reactor remains central, raised above head/cube lanes. Existing equipment moves to wings.
        for k, members in group.items():
            ms=[m for _,m in members]
            if k=='0002':
                for m in ms:m.apply_translation([0,10,0])
                audit.append({'region':r,'group':k,'action':'central reactor raised 10 studs, clears player area'})
            elif k.isdigit() and 3<=int(k)<=17:
                i=int(k)-3; b=bounds(ms);target=np.array([-66 if i%2==0 else 66,16,-72+(i//2)*20]); anchor=np.array([b.mean(axis=0)[0],b[0,1],b.mean(axis=0)[2]])
                for m in ms:m.apply_translation(target-anchor)
                add_obstacle(r,k,ms);audit.append({'region':r,'group':k,'action':'original machine relocated to wing','position':target.tolist()})
            elif k in ('R5_0118','R5_0119'):
                for m in ms:m.apply_translation([-24 if k=='R5_0118' else 24,0,0])
                add_obstacle(r,k,ms)
            elif k in ('0018','0019','0020','0021') or k.startswith('R5_012'):
                add_obstacle(r,k,ms)
            out.extend(members)
        # Exact original machine meshes as visual shells for the three existing source anchors.
        for i,k in enumerate(['0003','0004','0005']):
            for j,m in enumerate(place_model([m for _,m in group[k]],[-22,0,22][i],16.2,0,[5.6,5.0,5.6])):out.append((f'SOURCE{i}_{j}',m))
        # Eight original R5 consoles at existing gameplay anchors; no procedural substitute.
        cm=[m for _,m in extract(load('ATIVO/20_R5_MUNDO/modelos/R5_LAB_CONSOLE.glb'))]
        for i in range(8):
            x=(i%4-1.5)*22;zz=4 if i<4 else -4
            for j,m in enumerate(place_model(cm,x,17,zz,[3.8,2.0,2.8])):out.append((f'BENCH{i}_{j}',m))
        items=out
    elif r=='PLAZA':
        groups=collections.defaultdict(list)
        for n,m in items:groups[n.split('_R2_')[0].split('_R5_')[0]].append((n,m))
        for k,members in groups.items():
            name=members[0][0]
            if any('_'+i+'_' in name for i in ['R2_BLD01','R2_BLD02','R2_BLD03','R2_BLD04','R5_TOWER1','R5_TOWER2','R5_TOWER3','R5_FOUNTAIN','R2_URB02','R5_LOUNGE','R2_PLA06']):
                add_obstacle(r,k,[m for _,m in members])
        # No art displaced in plaza. Spawn and gate are moved to clear arrival corridor.
    elif r=='ROAD':
        # Include actual two R5 road meshes only. Other routes are deferred.
        items=[(n,m) for n,m in items if n in ('ROAD_surface_9','ROAD_surface_18')]
    elif r=='TERRAIN':
        # Preserve source terrain topology and colors. Lower the central campus relief to below the decks.
        for _,m in items:
            v=m.vertices.copy();x,zv=v[:,0],v[:,2]; blend=np.clip((np.maximum(np.abs(x),np.abs(zv+70))-300)/160,0,1)
            def footprint(cx,cz,w,d):
                dist=np.maximum(np.abs(x-cx)-w/2,np.abs(zv-cz)-d/2)
                return np.clip(1-dist/20,0,1)
            plateau=np.maximum.reduce([footprint(0,0,96,96),footprint(-88,0,80,192),footprint(88,0,80,192),footprint(-160,-112,96,96)])
            # Plaza deck remains at 12; ground cannot protrude into its circulation.
            plaza=np.clip(1-np.maximum(np.abs(x)-160,np.abs(zv+176)-96)/12,0,1)
            height=11.4+3.5*plateau*(1-plaza)
            v[:,1]=height*(1-blend)+v[:,1]*blend;m.vertices=v
    audit.append({'region':r,'source_triangles':before,'prepared_triangles':sum(len(m.faces) for _,m in items)})
    prepare(r,items)
# Keep colliders clear of approved spawn, arena, and experiment lanes. Exclude plaza overlap with lab/training access.
clear=[]
for o in obstacles:
    x,zv=o['x'],o['z'];sx,sz=o['sx']/2,o['sz']/2
    if o['region']=='PLAZA' and ((abs(x)<12+sx and -268-sz<zv<-226+sz) or (x<-112+sx and zv>-160-sz) or zv>-96-sz):continue
    if o['region']=='LAB' and abs(x)<48+sx:continue
    clear.append(o)
(root/'docs/manifesto_malhas.json').write_text(json.dumps({'regions':manifest,'colliders':clear,'changes':audit},indent=2,ensure_ascii=False))
for name in ['Elasticity','Antigravity','Propulsion','Antigravity+Elasticity','Antigravity+Propulsion','Elasticity+Propulsion']:
    (root/f'IMPORTAR/02_IMAGENS/{name}.png').write_bytes(z.read(f'ATIVO/16_INTERFACE_R3/icones/{name}.png'))
(root/'IMPORTAR/02_IMAGENS/Logo.png').write_bytes(z.read('ATIVO/01_LOGOTIPO/logo_R3_transparente.png'))
for n in z.namelist():
    if n.startswith('ATIVO/20_R5_MUNDO/texturas/') and n.endswith('.png'):(root/'IMPORTAR/03_TEXTURAS'/pathlib.Path(n).name).write_bytes(z.read(n))
(root/'docs/materiais_nativos.json').write_bytes(z.read('ATIVO/22_R5_INTEGRACAO/materiais_nativos.json'))
