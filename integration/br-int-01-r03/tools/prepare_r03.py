#!/usr/bin/env python3
"""BR-INT-01 R03, stage 01: offline source verification and gated cumulative QA builder.
No network, Roblox API, uploads, secrets, DataStore, publication or overwrite.
"""
import argparse, collections, csv, hashlib, importlib.util, io, json, os, pathlib, re, struct, sys, tempfile, xml.etree.ElementTree as E, zipfile
P=pathlib.Path
ROOT=P(__file__).resolve().parents[1]
LIB_SHA='44db52876def400771f6ab16ab55dc5be924bf808db40b0df0c88deee506cd76'
PATCH_SHA='3efc558947c44a96b5052297c6347926ddd3728874b872e41b87a40fd1f66181'
MANIFEST_SHA='1662a386d6db014bc3b22a9d71163ec1f8125c0cfc5d0c971af009c61076f3d4'
REQUIREMENTS_SHA='5bbbd48c1d53366865b3e106282a434c49d3dc33da4c41f0544cfdbed5e48c2f'
SOURCE_DATA_SHA={'GLB_INVENTORY.json': 'e67abd0a290bc04b8ee47d037318477343bd2da2326f5711d6e9ca7b3a11bafb', 'LOT_APPROVALS.json': 'e1169115526e418484d2a2a4100d675da6a7016125964d7fe5269fd3f20e5d67', 'ORIGEM_R4.json': '155318401abbf7e2cb29aba454f9760dc5046dd950916aa2f305c56587aa0cbe', 'QUEST_CATALOG_R03.csv': '5cc085859b87aaae2a5f32066ccde7ba04b07c96de5fdc17d00eee3c7510204d', 'placements.csv': 'cad8aff1688a8ddf09c4b9a7c553f399f52bc121a192805f054a081a53c430b3'}
OWNER='12185514645'
PREFIX='BR_BATCH_010_R01/'
BASE_COMMIT='cb1f535905550d803bd1935c0b00e969ee181083'
DOC_COMMIT='29c89c9698785630b8792c9ec9cabb2383e813db'
R4={
 'Elasticity':('108840711476947','e98ff95fe9cdc24c05857b2f03114071bd4974575a2c38c6609c69e2ab088c8b'),
 'Antigravity':('99119564357362','ab784a1fce818fab34f4b6731bc08f7a6e7c9e4b48fe1dbd3ca60e53ee92d88b'),
 'Propulsion':('97572951177235','d7e5955b4237a85db1f930c9f4dae7d725b37c4706121da005ea3fb71cfaae59'),
 'Antigravity+Elasticity':('116304750391117','b82439f5401ba8a67e3943ce7d83151dd823276dd935f4322f1ae6cbc66b0705'),
 'Antigravity+Propulsion':('129850509154574','81dab9ada71fe4bc42a1f9bb380b4617c8c88f2d80a8b095f47c9bcb81cc1ccd'),
 'Elasticity+Propulsion':('125754906635764','804a9b853fdccf19fe0938ad03c0d7eff3cefee3e110020454e275f7028bae0f'),
 'Logo':('96384652289949','9e4d50f0d5ed4bbd5b59353af1c6427270345aaf4b981b7f2842e79bdf6e2234')}
LEGACY={'first_discovery':(20,5),'first_activation':(40,10),'explore_beacon':(35,10),'first_recipe':(50,15),'combined_activation':(60,20)}
class Blocked(Exception):pass
def need(ok,message):
    if not ok:raise Blocked(message)
def sha(b):return hashlib.sha256(b).hexdigest()
def file_sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()
def read_json(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def load_specs():
    d=ROOT/'art'
    for name,digest in SOURCE_DATA_SHA.items():need(file_sha(d/name)==digest,'Pinned source data mismatch: '+name)
    m=read_json(d/'district_manifest.json');r=read_json(d/'IMPORT_REQUIREMENTS.json');i=read_json(d/'GLB_INVENTORY.json');a=read_json(d/'LOT_APPROVALS.json')
    need(file_sha(d/'district_manifest.json')==MANIFEST_SHA,'Original BR008 manifest hash mismatch')
    need(file_sha(d/'IMPORT_REQUIREMENTS.json')==REQUIREMENTS_SHA,'Original import requirements hash mismatch')
    need(len(i)==59 and len(r)==18,'Library or required template count mismatch')
    need(set(r)=={s['asset_id'] for s in m['models'].values()},'Required assets mismatch')
    need('BR008_DISTRICT' not in r,'Composition would duplicate geometry')
    need(len(m['models'])==121,'Original placements mismatch')
    need(sum(len(s['colliders']) for s in m['models'].values())==581,'Original colliders mismatch')
    need(sum(r[s['asset_id']]['mesh_nodes'] for s in m['models'].values())==1052,'Original mesh nodes mismatch')
    need(sum(c.get('type')=='ramp' for s in m['models'].values() for c in s['colliders'])==5,'Original ramps mismatch')
    for s in m['models'].values():need(s['sha256']==i[s['asset_id']]['sha256'],'Placement hash mismatch')
    need(set(a['lots'])=={f'{x:03}' for x in range(1,10)} and all(v['art']=='APPROVED' for v in a['lots'].values()),'Lot approval mismatch')
    return m,r,i,a
def catalog():
    need(file_sha(ROOT/'art/QUEST_CATALOG_R03.csv')==SOURCE_DATA_SHA['QUEST_CATALOG_R03.csv'],'R03 catalog hash mismatch')
    with (ROOT/'art/QUEST_CATALOG_R03.csv').open(encoding='utf-8-sig',newline='') as f:rows=list(csv.DictReader(f,delimiter=';'))
    need(len(rows)==100 and len({q['id'] for q in rows})==100,'R03 quest IDs mismatch')
    need(collections.Counter(q['fase'] for q in rows)=={'A':30,'B':59,'C':11},'Quest phase counts mismatch')
    for q in rows:
        need(re.fullmatch(r'[a-z0-9_]+',q['id']) and q['nome'] and q['objetivo'],'Invalid quest row')
        q['xp']=int(q['xp']);q['credits']=int(q['credits']);need(q['xp']>=0 and q['credits']>=0,'Invalid reward')
    need({q['id']:(q['xp'],q['credits']) for q in rows if q['id'] in LEGACY}==LEGACY,'Legacy rewards changed')
    return rows
def verify_glb(raw,entry):
    need(sha(raw)==entry['sha256'],'GLB hash mismatch')
    need(len(raw)>=20 and struct.unpack_from('<4sII',raw)==(b'glTF',2,len(raw)),'Invalid GLB header')
    n,t=struct.unpack_from('<II',raw,12);need(t==0x4e4f534a and 20+n<=len(raw),'Invalid GLB JSON chunk')
    d=json.loads(raw[20:20+n]);names=[x.get('name','') for x in d['nodes'] if 'mesh' in x]
    need(len(names)==entry['mesh_nodes'] and collections.Counter(names)==collections.Counter(entry['names']),'GLB geometry names/count mismatch')
def verify_library(path):
    m,r,i,a=load_specs();need(file_sha(path)==LIB_SHA,'BR010 source ZIP SHA-256 mismatch')
    with zipfile.ZipFile(path) as z:
        need(len(z.namelist())==138 and z.testzip() is None,'BR010 archive CRC/entry count mismatch')
        lines=z.read(PREFIX+'SHA256SUMS.txt').decode().splitlines();need(len(lines)==137,'Internal file hash count mismatch')
        for line in lines:
            h,name=line.split('  ',1);need(sha(z.read(PREFIX+name))==h,'Internal hash mismatch: '+name)
        for id,spec in i.items():verify_glb(z.read(PREFIX+'05_INTEGRATION/GLB/'+id+'.glb'),spec)
        for key,(_,h) in R4.items():
            name='logo_R3_transparente' if key=='Logo' else key
            need(sha(z.read(PREFIX+'05_INTEGRATION/R4/'+name+'.png'))==h,'R4 image hash mismatch: '+key)
        for name in ['district_manifest.json','IMPORT_REQUIREMENTS.json']:
            need(z.read(PREFIX+'02_DEMOS/B_DISTRICT/'+name)==(ROOT/'art'/name).read_bytes(),'Original district source mismatch')
    rows=catalog()
    return {'status':'SOURCE_VERIFIED_NOT_IMPORTED','library_sha256':LIB_SHA,'files_verified':137,'glbs_verified':59,'mandatory_models':18,'placements':121,'colliders':581,'ramps':5,'instanced_mesh_nodes':1052,'images_reused_by_hash':7,'quest_catalog_count':len(rows),'runtime':'NOT_RUN','roblox_uploads':0}
def validate_registry(reg,r,i):
    need(reg.get('owner')==OWNER,'BLOCKED_ART_IMPORT: owner mismatch')
    need(set(reg.get('models',{}))==set(r),'BLOCKED_ART_IMPORT: missing/excess required models')
    for k in r:
        e=reg['models'][k]
        need(e.get('source_sha256')==i[k]['sha256'],'BLOCKED_ART_IMPORT: wrong hash '+k)
        need(e.get('studio_status')=='LOAD_VERIFIED' and e.get('moderation')=='Approved' and e.get('permission')=='VERIFIED','BLOCKED_ART_IMPORT: unverified '+k)
        ids=e.get('mesh_ids',[])
        need(isinstance(ids,list) and len(ids)>0 and len(set(ids))==len(ids) and all(isinstance(x,str) and re.fullmatch(r'[1-9][0-9]*',x) for x in ids),'BLOCKED_ART_IMPORT: missing/invalid real mesh IDs '+k)
        need(isinstance(e.get('evidence'),str) and bool(e['evidence'].strip()),'BLOCKED_ART_IMPORT: missing load evidence '+k)
    return reg
def load_alpha03_patch(tmp):
    z=ROOT/'base/BREAK_REALITY_ALPHA03_QA_LINUX.zip';need(file_sha(z)==PATCH_SHA,'Original Alpha03 updater hash mismatch')
    with zipfile.ZipFile(z) as f:
        need(f.testzip() is None,'Alpha03 archive CRC mismatch')
        for name in ['atualizar.py','hashes.txt','src/City03.luau','src/Mission03.luau','src/Missions.client.luau']:
            p=tmp/name;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(f.read(name))
    spec=importlib.util.spec_from_file_location('alpha03_original',tmp/'atualizar.py');mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod);return mod
def verify_base(base02,base03,tmp):
    a=load_alpha03_patch(tmp);old=E.parse(base02).getroot();new=E.parse(base03).getroot()
    expected=dict(x.split() for x in (tmp/'hashes.txt').read_text().splitlines());source={k:a.source(v) for k,v in a.source_map(old).items()}
    need(set(expected)==set(source) and len(source)==44,'Base Alpha02 script set mismatch')
    for k,v in source.items():need(a.blob(v)==expected[k],'Base Alpha02 Git hash mismatch: '+k)
    actual={k:a.source(v) for k,v in a.source_map(new).items()};need(len(actual)==47 and actual==a.modify(source),'Alpha03 local source differs from recovered updater')
    need(a.verify_art(old)==a.verify_art(new),'Approved Alpha02 meshes or images changed in Alpha03')
    return a,new,actual

def literal(s):
    for n in range(1,10):
        pad='='*n
        if ']'+pad+']' not in s:return '['+pad+'['+s+']'+pad+']'
    raise Blocked('Unsafe Luau long string')
def data_source(m,r,i,reg):
    vals={'manifest':m,'requirements':r,'inventory':{k:i[k] for k in r},'registry':reg}
    return 'return {\n'+''.join('    '+k+'='+literal(json.dumps(v,ensure_ascii=True,separators=(',',':')))+',\n' for k,v in vals.items())+'}\n'
def quest_source(rows):
    # Only catalog fields for UI; untranslated design objectives stay offline in CSV.
    items=[{'id':q['id'],'phase':q['fase'],'category':q['categoria'],'name':q['nome'],'xp':q['xp'],'credits':q['credits'],'available':q['id'] in LEGACY} for q in rows]
    return 'return game:GetService("HttpService"):JSONDecode('+literal(json.dumps(items,ensure_ascii=True,separators=(',',':')))+')\n'
def change(source,old,new):
    need(source.count(old)==1,'Source anchor missing/ambiguous: '+old[:90]);return source.replace(old,new,1)
def patch_sources(code):
    out=dict(code);w='WorldBuilder.luau';p='Prototype.server.luau';a='ArenaService.luau';h='HUD.client.luau'
    out[w]=change(out[w],'local City=require(script.Parent:WaitForChild("City03"))','local District=require(script.Parent:WaitForChild("ArtLoaderR03"))')
    out[w]=change(out[w],'    City.build(world,world:FindFirstChild("BR_Alpha02Prepared"),Layout)','    District.mount(world)')
    out[w]=change(out[w],'if C.outsideWorld(p.X,p.Y,p.Z) then','if C.outsideWorld(p.X,p.Y,p.Z) or (not Layout.contains(p.X,p.Z,8) and not District.contains(p.X,p.Z,0)) then')
    out[p]=change(out[p],'local old = workspace:FindFirstChild("BR_Prototype")','require(script.Parent:WaitForChild("ArtLoaderR03")).validate()\nlocal old = workspace:FindFirstChild("BR_Prototype")')
    # Alpha03-only sample quests are not the R03 catalog. Preserve historical ledger keys,
    # stop new grants to avoid duplicate discovery/competitive rewards and unreachable objectives.
    out[p]=change(out[p],'        Inventory.mission(player,"a03_extract")\n','')
    out[p]=change(out[p],'        Mission.activation(actor,state,Combinations.key(state.applied))\n','')
    out[p]=change(out[p],'\nMission.start(world,Inventory,Guard,function(player) return Impact.isActive(player) or Arena.isEngaged(player) end)','')
    out[a]=change(out[a],'    if valid(m.a) and valid(m.b) then MissionInventory.mission(m.a.player,"a03_duel");MissionInventory.mission(m.b.player,"a03_duel") end\n','')
    out[h]=change(out[h],'U.button(nav,"Missions","Missões",false)','U.button(nav,"Missions","Quests",false)')
    out['Missions.client.luau']=(ROOT/'src/client/MissionsR03.client.luau').read_text()
    return out

def add_module(parent,root,name,code):
    ref='RBX_BRINT01R03_'+name
    need(not any(i.get('referent')==ref for i in root.iter('Item')),'Duplicate referent '+name)
    need(not any(i.findtext('Properties/string[@name="Name"]')==name for i in parent.findall('Item')),'Duplicate module '+name)
    node=E.SubElement(parent,'Item',{'class':'ModuleScript','referent':ref});props=E.SubElement(node,'Properties')
    E.SubElement(props,'string',{'name':'Name'}).text=name;E.SubElement(props,'ProtectedString',{'name':'Source'}).text=code

def mesh_id(item):
    p=item.find('Properties/*[@name="MeshId"]')
    if p is None:return None
    value=(p.text or '').strip() or (p.findtext('url') or '')
    m=re.fullmatch(r'rbxassetid://([1-9][0-9]*)',value) or re.search(r'[?&]id=([1-9][0-9]*)',value)
    return m.group(1) if m else None

def verify_templates(a,root,r,reg):
    try:folder=a.child(a.child(root,'ServerStorage'),'BR008_Imported')
    except Exception as e:raise Blocked('BLOCKED_ART_IMPORT: actual BR008_Imported templates absent from Alpha03 QA copy') from e
    need(folder.get('class')=='Folder','BLOCKED_ART_IMPORT: invalid template folder')
    models={a.named(x):x for x in folder.findall('Item')};need(len(folder.findall('Item'))==18 and set(models)==set(r),'BLOCKED_ART_IMPORT: required 18 exact templates absent or duplicated')
    allowed={'Model','Folder','MeshPart','SurfaceAppearance','Texture','Decal','Attachment'}
    for id,req in r.items():
        model=models[id];need(model.get('class')=='Model','BLOCKED_ART_IMPORT: not a Model '+id)
        objs=list(model.iter('Item'));need(all(x.get('class') in allowed for x in objs),'BLOCKED_ART_IMPORT: unexpected classes '+id)
        parts=[x for x in objs if x.get('class')=='MeshPart'];need(len(parts)==req['mesh_nodes'],'BLOCKED_ART_IMPORT: mesh count '+id)
        names=collections.Counter(a.named(x) for x in parts);need(all(names[n]==1 for n in req['required_names']),'BLOCKED_ART_IMPORT: required effect names '+id)
        need({mesh_id(x) for x in parts}==set(reg['models'][id]['mesh_ids']),'BLOCKED_ART_IMPORT: mesh ID mismatch '+id)
    return folder

def build(base02,base03,registry,output):
    m,r,i,_=load_specs();rows=catalog();reg=validate_registry(read_json(registry),r,i)
    need(not output.exists(),'Output already exists; refusing overwrite')
    need(base02.resolve()!=base03.resolve() and output.resolve() not in {base02.resolve(),base03.resolve()},'Input/output paths overlap')
    h02=file_sha(base02);h03=file_sha(base03)
    with tempfile.TemporaryDirectory() as tmp:
        a,root,code=verify_base(base02,base03,P(tmp));templates=verify_templates(a,root,r,reg)
        original=a.verify_art(root);template_bytes=E.tostring(templates);new=patch_sources(code);scripts=a.source_map(root)
        for k,v in new.items():a.prop(scripts[k],'Source').text=v
        ss,rs,_=a.groups(root)
        add_module(ss,root,'ArtLoaderR03',(ROOT/'src/server/ArtLoaderR03.luau').read_text())
        add_module(ss,root,'ArtDataR03',data_source(m,r,i,reg));add_module(rs,root,'QuestCatalogR03',quest_source(rows))
        need(len(a.source_map(root))==50,'Unexpected cumulative script count')
        need(a.verify_art(root)==original and E.tostring(templates)==template_bytes,'Original art altered')
        output.parent.mkdir(parents=True,exist_ok=True)
        fd,temp=tempfile.mkstemp(dir=output.parent,suffix='.tmp');os.close(fd)
        try:
            E.ElementTree(root).write(temp,encoding='utf-8',xml_declaration=True);check=E.parse(temp).getroot()
            need(a.verify_art(check)==original and E.tostring(verify_templates(a,check,r,reg))==template_bytes,'Serialized art mismatch')
            need(file_sha(base02)==h02 and file_sha(base03)==h03,'Source changed during patch')
            need({k:a.source(v) for k,v in a.source_map(check).items()}=={**new,'ArtLoaderR03.luau':(ROOT/'src/server/ArtLoaderR03.luau').read_text(),'ArtDataR03.luau':data_source(m,r,i,reg),'QuestCatalogR03.luau':quest_source(rows)},'Serialized sources mismatch')
            os.link(temp,output)
        finally:P(temp).unlink(missing_ok=True)
    return {'status':'CANDIDATE_LAYOUT_NOT_RUN','base02_sha256':h02,'base03_sha256':h03,'output_sha256':file_sha(output),'output':str(output),'scripts':50,'runtime':'NOT_RUN','roblox_uploads':0}
def main():
    p=argparse.ArgumentParser();sub=p.add_subparsers(dest='cmd',required=True)
    s=sub.add_parser('verify-library');s.add_argument('zip',type=P)
    s=sub.add_parser('verify-base');s.add_argument('alpha02',type=P);s.add_argument('alpha03',type=P)
    s=sub.add_parser('build');s.add_argument('alpha02',type=P);s.add_argument('alpha03',type=P);s.add_argument('registry',type=P);s.add_argument('output',type=P);s.add_argument('--candidate-layout',action='store_true')
    args=p.parse_args()
    try:
        if args.cmd=='verify-library':result=verify_library(args.zip)
        elif args.cmd=='verify-base':
            with tempfile.TemporaryDirectory() as tmp:verify_base(args.alpha02,args.alpha03,P(tmp))
            result={'status':'BASE_SOURCE_VERIFIED','alpha03_sha256':file_sha(args.alpha03)}
        else:
            need(args.candidate_layout,'Explicit QA candidate-layout flag required; no automatic production placement')
            result=build(args.alpha02,args.alpha03,args.registry,args.output)
        print(json.dumps(result,ensure_ascii=False,indent=2));return 0
    except (Blocked,OSError,ValueError,KeyError,TypeError,AttributeError,E.ParseError,zipfile.BadZipFile,struct.error) as e:
        print('BLOCKED:',e,file=sys.stderr);return 2
if __name__=='__main__':sys.exit(main())
