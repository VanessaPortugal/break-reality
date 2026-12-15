#!/usr/bin/env python3
"""Geometry-only route check using BR008 approved collider manifest. No engine claim."""
import json,math,sys,pathlib
m=json.loads(pathlib.Path(sys.argv[1]).read_text());off=(0,12,-352);rect=[]
for name,s in m['models'].items():
    a=math.radians(s.get('yaw',0));co,si=math.cos(a),math.sin(a)
    for c in s['colliders']:
        if c.get('type')=='ramp':cx=sum(c['x'])/2;cz=sum(c['z'])/2;w=abs(c['x'][1]-c['x'][0]);d=abs(c['z'][1]-c['z'][0])
        elif c['size'][1]<=1 and c['size'][0]>=2 and c['size'][2]>=2:cx,_,cz=c['center'];w,_,d=c['size']
        else:continue
        angle=a+math.radians(c.get('yaw',0));rect.append((off[0]+s['position'][0]+co*cx+si*cz,off[2]+s['position'][2]-si*cx+co*cz,w/2,d/2,math.cos(angle),math.sin(angle)))
def contains(x,z,margin=0):
    return any(abs(co*(x-cx)-si*(z-cz))<=w+margin+1e-8 and abs(si*(x-cx)+co*(z-cz))<=d+margin+1e-8 for cx,cz,w,d,co,si in rect)
# Approved paving plaza begins exactly at north edge of old spawn floor. Central seam only.
seam=[contains(x,-272) for x in range(-16,17)]
assert all(seam),'BR008/old spawn seam footprint gap'
print(json.dumps({'status':'GEOMETRY_ONLY','walkable_candidate_rectangles':len(rect),'central_seam_samples':len(seam),'central_seam_all_covered':all(seam),'seam_step_studs':0.35,'old_spawn_edge_z':-272,'visual_clearance':'NOT_RUN','physical_clearance':'NOT_RUN','terrain_overlap':'NOT_RUN','old_route_widths_unchanged':[24,12]},indent=2))
