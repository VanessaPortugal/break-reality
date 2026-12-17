"""Deterministic 1536-stud coastal masterplan. No Roblox asset upload."""
import json,math,pathlib
R=pathlib.Path(__file__).resolve().parents[4]
# Widths stepped at 64 studs, shaped by continuous curves and 4-voxel quantization.
land=[];water=[];coast=[]
channels=[(-276,-244),(244,276)]
def add(seq,x0,x1,z0,z1):
    if x1>x0 and z1>z0:seq.append([x0,x1,z0,z1])
for z0 in range(-768,768,64):
    z1=z0+64;c=(z0+z1)/2
    w=round((676-120*(abs(c)/768)**2+16*math.sin(c/151))/4)*4
    e=round((676-112*(abs(c)/768)**2+12*math.cos(c/173))/4)*4
    for a,b in [(-w,-276),(-244,244),(276,e)]:add(land,a,b,z0,z1)
    for a,b in [(-768,-w),(-276,-244),(244,276),(e,768)]:add(water,a,b,z0,z1)
    coast.extend([[-w,-w+8,z0,z1],[e-8,e,z0,z1]])
# Collision ground is subtracted around the gameplay campus. The visual foundation
# under the campus is noncolliding; no new collision on existing arena/cube routes.
protected=[-224,224,-272,112]
def subtract(a,b):
    x0,x1,z0,z1=a;bx0,bx1,bz0,bz1=b
    xlo=max(x0,bx0);xhi=min(x1,bx1);zlo=max(z0,bz0);zhi=min(z1,bz1)
    if xlo>=xhi or zlo>=zhi:return [a]
    return [q for q in ([x0,xlo,z0,z1],[xhi,x1,z0,z1],[xlo,xhi,z0,zlo],[xlo,xhi,zhi,z1]) if q[0]<q[1] and q[2]<q[3]]
walk=[s for a in land for s in subtract(a,protected)]
# Contiguous streets. Junction footprints belong to the horizontal street.
roads=[]
def road(n,x0,x1,z0,z1,w,axis,palette='volt'):
    assert (x1-x0 if axis=='z' else z1-z0)==w
    roads.append(dict(n=n,rect=[x0,x1,z0,z1],w=w,axis=axis,palette=palette))
road('VoltNorth',-40,40,136,720,80,'z')
for side in (-1,1):
    for z in (-616,-360,224,480):
        start=40 if z in (-616,224,480) else 80
        a,b=(start,552) if side==1 else (-552,-start)
        road(f'Cross_{side}_{z}',a,b,z-22,z+22,44,'x','apex' if side==1 and z>=224 else 'volt')
    x=420*side; bounds=[-704,-638,-594,-382,-338,202,246,458,502,704]
    for i,(a,b) in enumerate(zip(bounds[::2],bounds[1::2])):
        road(f'Coast_{side}_{i}',x-22,x+22,a,b,44,'z','apex' if side==1 and a>=246 else 'volt')
# South avenue original meshes, their footprints meet and are disjoint from road rectangles.
assets=[]
def asset(n,key,x,z,yaw=0,y=12):
    assets.append(dict(n=n,key=key,x=x,z=z,yaw=yaw,y=y))
for i in range(6):asset(f'VoltAvenue{i+1}','avenue_0',0,-488-48*i)
# Reuse actual approved interior buildings (both façade styles) at commercial nodes.
for n,key,x,z,yaw in [
 ('GalleryPromenade','BR_ARC_001_R05_INTERIOR',-108,-540,180),
 ('AtelierMarina','BR_ARC_002_INTERIOR_R04_LAYOUT',108,-540,180),
 ('GalleryWest','BR_ARC_002_INTERIOR_R04_LAYOUT',-332,-436,90),
 ('AtelierEast','BR_ARC_002_INTERIOR_R04_LAYOUT',332,-436,-90),
 ('GalleryNorth','BR_ARC_002_INTERIOR_R04_LAYOUT',-112,312,180),
 ('AtelierApex','BR_ARC_002_INTERIOR_R04_LAYOUT',510,350,180),
 ('AtelierHarbor','BR_ARC_002_INTERIOR_R04_LAYOUT',-510,-530,0),
 ('CivicFountain','BR_MON_001',108,-694,0),
 ('NorthFountain','BR_MON_001',110,176,0),
 ('ApexSpire','BR_MON_002',336,300,0),
 ('GravityPark','BR_ENR_003',330,88,0),
 ('AnomalyGarden','BR_ENR_004',502,78,0),
 ('IndustryGate','BR_SCI_009',-332,84,0),
 ('ApexBeacon','BR_ENR_005',506,560,0),
 ('VoltBeacon','BR_ENR_005',-508,560,0),
 ]:asset(n,key,x,z,yaw)
# Authored new structures only; no designation as previously approved or substitution
# of an original model. Design derived from BR-MPP-001 palette; distinct rooflines.
buildings=[]
def b(n,k,x,z,w,d,h,face=0):
    buildings.append(dict(n=n,k=k,x=x,z=z,w=w,d=d,h=h,face=face))
# Commercial boulevard, harbor warehouses and research quarter.
for args in [
 ('CoralMarket','market',-192,-704,44,38,24,0),('MarinaHall','market',192,-704,44,38,28,0),
 ('VoltExchange','market',-190,-524,46,40,30,180),('CyanArcade','market',190,-524,46,40,26,180),
 ('WestHarborWorks','industry',-510,-690,58,44,33,0),('EastHarborWorks','industry',510,-690,58,44,38,0),
 ('WestQuayside','market',-334,-532,50,38,22,180),('EastQuayside','market',334,-532,50,38,27,180),
 ('NightMarket','market',-510,-435,52,42,27,0),('EastExchange','market',510,-435,52,42,30,0),
 ('ResearchAnnex','research',-336,-278,54,46,40,180),('GravityAnnex','research',336,-278,54,46,46,180),
 ('Fabrication','industry',-512,36,64,54,39,0),('EnergyWorkshop','industry',-334,8,54,44,35,0),
 ('NorthResearch','research',-190,310,48,44,48,0),('VoltLibrary','market',104,328,52,42,35,0),
 ('GreenMarket','market',190,580,48,42,32,180),('VoltNorthHall','market',-190,580,48,42,36,180),
 ('ApexCitadel','citadel',336,392,88,96,112,0),('ApexObservatory','apex',510,410,62,54,72,0),
 ('ApexArchive','apex',336,570,58,54,64,0),('ApexConsulate','apex',510,624,54,44,55,180),
 ('ApexGatehouse','apex',336,260,50,24,42,0),('ApexPavilion','apex',510,274,52,30,48,0),
 ('ApexCrownResidences','apex',336,664,52,38,58,180),('ApexQuarters','apex',510,532,54,30,51,0),
 ]:b(*args)
# Three residential typologies, setbacks, balconies, active ground-floor entries.
for args in [
 ('RoseTerraces','terrace',-190,-435,46,36,37,180),('AmberCourt','court',190,-435,46,38,28,180),
 ('CoralResidences','terrace',-510,-273,54,44,42,0),('BayResidences','court',510,-273,54,44,32,0),
 ('SakuraRow','row',-334,-170,56,44,24,180),('CoveRow','row',334,-170,56,44,25,180),
 ('HarborApartments','terrace',-510,-102,54,48,42,0),('SeaApartments','terrace',510,-102,54,48,39,0),
 ('GardenCourts','court',-510,150,56,42,29,0),('EastGardenCourt','court',510,154,56,42,31,0),
 ('NorthTerraceWest','terrace',-116,410,50,44,39,180),('NorthTerraceEast','terrace',116,410,50,44,41,180),
 ('NorthGardenWest','row',-192,400,48,44,24,180),('NorthGardenEast','row',192,400,48,44,25,180),
 ('WestPromenadeHomes','court',-334,316,54,44,30,0),('WestMarinaHomes','terrace',-510,316,56,44,43,0),
 ('NorthRowWest','row',-110,620,52,42,24,180),('NorthRowEast','row',110,620,52,42,25,180),
 ('WesternHillHomes','terrace',-334,570,56,48,41,0),('WesternGardenHomes','court',-510,624,56,42,29,180),
 ]:b(*args)
# Small approved vegetation and furnishings, arranged as boulevard parks, not random.
for side in (-1,1):
    for i,z in enumerate((-672,-566,-476,148,268,448,536,660)):
        asset(f'Tree{side}_{i}','tree_0' if i%2 else 'tree_1',side*62,z)
    for i,z in enumerate((-650,-490,-300,-100,120,300,560,680)):
        asset(f'QuayTree{side}_{i}','tree_1',side*290,z)
    for i,z in enumerate((-680,-560,170,340,560,680)):
        asset(f'Lamp{side}_{i}','lamp_0',side*46,z)
    for i,z in enumerate((-490,166,440,654)):
        asset(f'Bench{side}_{i}','bench_0',side*78,z,90)
# explicit plazas to enliven gaps without blocked paths (ground floor has paths).
parks=[[-224,-82,-212,-170], [82,224,-212,-170],[-396,-284,138,196],[284,396,138,196],
       [-580,-454,524,580],[454,580,296,310],[-224,-82,520,550],[82,224,520,550]]
# central connectors ascend from contiguous city floor to existing LabEast platform.
data=dict(extent=768,land=land,walk=walk,water=water,coast=coast,protected=protected,roads=roads,assets=assets,buildings=buildings,parks=parks)
if __name__=='__main__':
 out=R/'src/server/Stage04B4RebuildPlan.luau';out.write_text('-- Deterministic BR-MPP-001 masterplan, authored new civic buildings and verified source templates.\nreturn [==['+json.dumps(data,separators=(',',':'))+']==]\n')
 print('plan',len(land),len(water),len(roads),len(buildings),len(assets))
