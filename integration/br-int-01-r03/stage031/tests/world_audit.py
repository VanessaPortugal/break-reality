"""Deterministic 2D ground-route approximation from exact approved collider descriptors.
Not a Roblox engine collision, real MeshPart, physics, visual or performance test.
"""
import collections, json, math, re
from pathlib import Path

def read_data():
    s=Path('src/server/ArtDataR03.luau').read_text()
    return {k:json.loads(v) for k,v in re.findall(r'(\w+)\s*=\[=\[(.*?)\]=\]',s,re.S)}

def audit():
    data=read_data(); models=data['manifest']['models']; req=data['requirements']
    assert len(req)==18 and len(models)==121
    assert sum(x['mesh_nodes'] for x in req.values())==390
    assert sum(req[x['asset_id']]['mesh_nodes'] for x in models.values())==1052
    assert sum(len(x['colliders']) for x in models.values())==581
    assert 'Vector3.new(0,12,-352)' in Path('src/server/ArtLoaderR03.luau').read_text()
    # Each prism or ramp in world coordinates. Grid centres at integer studs.
    floors=[]; walls=[]
    def box(x,y,z,w,h,d,a,name):
        assert all(math.isfinite(n) for n in (x,y,z,w,h,d,a)) and min(w,h,d)>0
        c,s=math.cos(a),math.sin(a)
        def local(px,pz):
            dx,dz=px-x,pz-z
            return c*dx-s*dz,s*dx+c*dz
        item=(x,z,w/2,d/2,c,s,lambda px,pz:y+h/2,y-h/2,y+h/2,name)
        if h<=1 and w>=2 and d>=2 and y+h/2<20:floors.append(item)
        walls.append(item)
    def ramp(x,z,w,d,a,axis,lo,hi,name):
        assert w>0 and d>0 and abs(hi-lo)/ (w if axis=='x' else d)<=.3
        c,s=math.cos(a),math.sin(a)
        def height(px,pz):
            u,v=c*(px-x)-s*(pz-z),s*(px-x)+c*(pz-z)
            return lo+(hi-lo)*((u/w if axis=='x' else v/d)+.5)
        item=(x,z,w/2,d/2,c,s,height,min(lo,hi)-.14,max(lo,hi),name)
        floors.append(item)
    for name,m in models.items():
        a=math.radians(m.get('yaw',0));co,si=math.cos(a),math.sin(a)
        px,py,pz=m['position'];px+=0;py+=12;pz-=352
        assert m['sha256']==data['inventory'][m['asset_id']]['sha256']
        for i,c in enumerate(m['colliders']):
            tag=f'{name}/{i+1}'
            if c.get('type')=='ramp':
                x,z=sum(c['x'])/2,sum(c['z'])/2
                ramp(px+co*x+si*z,pz-si*x+co*z,c['x'][1]-c['x'][0],c['z'][1]-c['z'][0],a,c['axis'],py+c['height'][0],py+c['height'][1],tag)
            else:
                x,y,z=c['center'];w,h,d=c['size']
                box(px+co*x+si*z,py+y,pz-si*x+co*z,w,h,d,a+math.radians(c.get('yaw',0)),tag)
    # Alpha02 physical slab/obstacle definitions (exact source, not fake art).
    layout=Path('src/server/Alpha02Layout.luau').read_text()
    def section(key):
        return layout.split('L.'+key+'={',1)[1].split('\n}',1)[0]
    def rows(key):
        for name,num in re.findall(r'\{"([^"]+)",([^}]+)\}',section(key)):
            yield name,[float(v) for v in num.split(',')]
    for name,(x,y,z,w,d) in rows('floors'):box(x,y-.5,z,w,1,d,0,name)
    for name,(x,y,z,w,h,d) in rows('obstacles'):box(x,y,z,w,h,d,0,name)
    for name,(x1,y1,z1,x2,y2,z2,w) in rows('routes'):
        a=math.atan2(x2-x1,z2-z1)
        ramp((x1+x2)/2,(z1+z2)/2,w,math.hypot(x2-x1,z2-z1),a,'z',y1,y2,name)
    def cells(r,margin=0):
        x,z,w,d,c,s,*_=r;w+=margin;d+=margin
        ex=abs(c)*w+abs(s)*d;ez=abs(s)*w+abs(c)*d
        for px in range(math.ceil(x-ex),math.floor(x+ex)+1):
            for pz in range(math.ceil(z-ez),math.floor(z+ez)+1):
                dx,dz=px-x,pz-z
                if abs(c*dx-s*dz)<=w+1e-8 and abs(s*dx+c*dz)<=d+1e-8: yield px,pz
    ground={}
    for f in floors:
        for x,z in cells(f):
            h=f[6](x,z)
            if h<20 and (x,z) not in ground or (h<20 and h>ground.get((x,z),-100)):
                ground[x,z]=h
    blocked=set()
    for w in walls:
        for cell in cells(w,1):
            g=ground.get(cell)
            if g is not None and w[8]>g+.8 and w[7]<g+5.1:blocked.add(cell)
    walkable={k:v for k,v in ground.items() if k not in blocked}
    origin=(10,-235);assert origin in walkable
    visited={origin};todo=collections.deque([origin])
    while todo:
        c=todo.popleft()
        for n in ((c[0]+1,c[1]),(c[0]-1,c[1]),(c[0],c[1]+1),(c[0],c[1]-1)):
            if n in walkable and n not in visited and abs(walkable[n]-walkable[c])<=.8:
                visited.add(n);todo.append(n)
    targets={'arrival_plaza':(10,-235),'lab_entrance':(0,-40),'training_floor':(-160,-112),'district_seam':(0,-273),'avenue_south':(15,-449),'west_shop_approx':(-35,-326),'east_shop_approx':(35,-326),'monument_approach':(10,-331),'east_link':(80,-308)}
    def result(p):
        nearest=min((math.hypot(x-p[0],z-p[1]) for x,z in visited),default=999)
        return {'point':p,'walkable':p in walkable,'reachable_exact':p in visited,'nearest_reachable_studs':round(nearest,2)}
    # Report diagnostics; an inaccessible point is NOT silently treated as an approved anchor.
    report={'templates':18,'template_meshes':390,'placements':121,'mounted_meshes':1052,'colliders':581,
            'approx_grid_walkable_cells':len(walkable),'approx_reachable_cells':len(visited),
            'targets':{k:result(v) for k,v in targets.items()},
            'limitations':'1-stud projected grid, 1-stud obstacle expansion, 5.1-stud clearance, ground level only; ignores avatars, exact mesh collision, doors/physics/streaming. Not Studio proof.'}
    # Only assertions for known existing route/floor gates, not for approval of district interior.
    assert report['targets']['arrival_plaza']['reachable_exact']
    return report
if __name__=='__main__':print(json.dumps(audit(),indent=2))
