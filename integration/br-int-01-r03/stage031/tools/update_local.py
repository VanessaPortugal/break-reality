#!/usr/bin/env python3
"""Offline, fail-closed source update on an existing .rbxlx copy. No network or publishing."""
import argparse, copy, hashlib, json, os, pathlib, re, tempfile, xml.etree.ElementTree as ET
BASE=pathlib.Path(__file__).resolve().parents[4]
TOOLS=pathlib.Path(__file__).resolve().parent
def need(value,msg):
    if not value:raise ValueError(msg)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(s):
    b=s.encode('utf-8');return hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()
def getname(item):return item.findtext('Properties/string[@name="Name"]')
def child(parent,name):
    xs=[i for i in parent.findall('Item') if getname(i)==name]
    need(len(xs)==1,'Missing or ambiguous '+name);return xs[0]
def props(item,name):
    xs=item.findall(f'Properties/*[@name="{name}"]')
    need(len(xs)==1,'Missing or duplicate property '+str(getname(item))+'/'+name);return xs[0]
def folders(root):
    return {'server':child(child(root,'ServerScriptService'),'BreakReality'),
            'shared':child(child(root,'ReplicatedStorage'),'BreakReality'),
            'client':child(child(child(root,'StarterPlayer'),'StarterPlayerScripts'),'BreakReality')}
classes={'Script':'.server.luau','LocalScript':'.client.luau','ModuleScript':'.luau'}
def sources(root):
    result={}
    for group,folder in folders(root).items():
        for obj in folder.findall('Item'):
            cls=obj.get('class')
            if cls not in classes:continue
            key=f'src/{group}/{getname(obj)}{classes[cls]}'
            need(key not in result and (group=='client')==(cls=='LocalScript') and (cls!='Script' or group=='server'),'Unexpected script: '+key)
            result[key]=obj
    return result
def source_map(root):return {k:blob(props(v,'Source').text or '') for k,v in sources(root).items()}
def xml(raw):
    need(b'<!DOCTYPE' not in raw.upper() and b'<!ENTITY' not in raw.upper(),'DTD/entity not accepted')
    root=ET.fromstring(raw,parser=ET.XMLParser(target=ET.TreeBuilder(insert_comments=True)))
    need(root.tag=='roblox','Roblox XML expected');return root
def check_art(root,data):
    template=child(child(root,'ServerStorage'),'BR008_Imported')
    need(template.get('class')=='Folder','Invalid BR008 library')
    models=template.findall('Item');need(len(models)==18 and {getname(x) for x in models}==set(data['requirements']),'18 original BR008 templates required')
    allowed={'Model','Folder','MeshPart','SurfaceAppearance','Texture','Decal','Attachment'}
    total=0
    for model in models:
        id=getname(model);need(model.get('class')=='Model','Not Model '+id)
        desc=list(model.iter('Item'));need(all(x.get('class') in allowed for x in desc),'Unexpected BR008 class '+id)
        mesh=[x for x in desc if x.get('class')=='MeshPart'];total+=len(mesh)
        need(len(mesh)==data['requirements'][id]['mesh_nodes'],'Mesh count '+id)
        def mid(m):
            p=props(m,'MeshId');value=(p.text or '').strip() or (p.findtext('url') or '')
            match=re.fullmatch(r'rbxassetid://([1-9][0-9]*)',value) or re.search(r'[?&]id=([1-9][0-9]*)',value)
            need(match,'Invalid mesh ID '+id);return match.group(1)
        need({mid(m) for m in mesh}=={str(v) for v in data['registry']['models'][id]['mesh_ids']},'Receipt mismatch '+id)
        names=[getname(m) for m in mesh]
        need(all(names.count(n)==1 for n in data['requirements'][id]['required_names']),'Required mesh name '+id)
    need(total==390,'390 original template meshes required')
    workspace=child(root,'Workspace');alpha=child(workspace,'BR_Alpha02Prepared')
    need(alpha.get('class')=='Folder','Alpha02 original art folder required')
    for name,count in {'PLAZA':255,'LAB':170,'TRAIN':72,'ARENA':42,'ROAD':2,'TERRAIN':16}.items():
        region=child(alpha,name);need(region.get('class')=='Model','Invalid original region '+name)
        desc=list(region.iter('Item'));need(sum(x.get('class')=='MeshPart' for x in desc)==count,'Alpha02 mesh count '+name)
        need(not any(x.get('class') in ('Script','LocalScript','ModuleScript','ProximityPrompt','RemoteEvent','RemoteFunction') for x in desc),'Unexpected alpha executable')
    return total
def fingerprint(root,original_keys):
    """Ignore only Source values and newly added code nodes. All other XML stays identical."""
    tmp=copy.deepcopy(root);groups=folders(tmp)
    for k,item in sources(tmp).items():
        if k not in original_keys:groups[k.split('/')[1]].remove(item)
        else:props(item,'Source').text='__CODE__'
    return sha(ET.tostring(tmp,encoding='utf-8'))
def update(input_path,output,base=BASE,tools=TOOLS):
    input_path=pathlib.Path(input_path);output=pathlib.Path(output)
    need(input_path.suffix.lower()=='.rbxlx','Abra a copia local no Studio e salve uma copia .rbxlx (XML), nao .rbxl.')
    need(output.suffix.lower()=='.rbxlx' and input_path.resolve()!=output.resolve() and not output.exists(),'Never overwrite originals or existing output')
    raw=input_path.read_bytes();need(len(raw)<=500_000_000,'XML too large; stop without changes')
    original_hash=sha(raw);root=xml(raw);actual=source_map(root)
    manifest=json.loads((tools/'source_versions.json').read_text())
    art_key='src/server/ArtDataR03.luau'
    # Preserve the verified local registry; Git deliberately contains NOT_RUN.
    need(actual.get(art_key)==manifest['verified_local_artdata_blob'],'Local verified BR008 registry absent or changed; use the recovered R03 XML.')
    normalized=dict(actual);normalized[art_key]=manifest['target'][art_key]
    versions=manifest['accepted'];matched=[k for k,v in versions.items() if v==normalized]
    need(len(matched)==1,'Source set/hash is not an exact Stage01, Stage02 or Stage03 copy. No change.')
    expected=dict(manifest['target'])
    final={k:(base/k).read_text(encoding='utf-8') for k in expected}
    need(all(blob(code)==expected[k] for k,code in final.items()),'Installer source integrity mismatch')
    local_art=props(sources(root)[art_key],'Source').text
    def without_registry(code):return re.sub(r'(registry\s*=\[=\[).*?(\]=\])',r'\1__REGISTRY__\2',code,flags=re.S)
    need(without_registry(local_art)==without_registry(final[art_key]),'Approved BR008 source manifest differs')
    final[art_key]=local_art;expected[art_key]=actual[art_key]
    data={k:json.loads(v) for k,v in re.findall(r'(\w+)\s*=\[=\[(.*?)\]=\]',local_art,re.S)}
    need(data['registry']['owner']=='12185514645' and all(r['studio_status']=='LOAD_VERIFIED' and r['moderation']=='Approved' and r['permission']=='VERIFIED' and r['mesh_ids'] and r['source_sha256']==data['inventory'][id]['sha256'] for id,r in data['registry']['models'].items()),'Unverified local registry')
    store=child(root,'ServerStorage');world=child(root,'Workspace')
    haslib=any(getname(i)=='BR008_Imported' for i in store.findall('Item'))
    hasalpha=any(getname(i)=='BR_Alpha02Prepared' for i in world.findall('Item'))
    need(haslib==hasalpha,'Partial assembly: preserve existing art; do not repeat preparer.')
    preparation_only=not haslib
    if preparation_only:
        prep=child(store,'BR_PREPARAR_R03')
        need(prep.get('class')=='ModuleScript' and blob(props(prep,'Source').text or '')==manifest['verified_preparer_blob'],'Verified original preparer required')
        need(all(i.findtext('Properties/bool[@name="Disabled"]')=='true' for i in sources(root).values() if i.get('class') in ('Script','LocalScript')),'Unassembled source must remain disabled')
    else:check_art(root,data)
    oldkeys=set(actual);before=fingerprint(root,oldkeys);groups=folders(root);existing=sources(root)
    refs={i.get('referent') for i in root.iter('Item')}
    for k,code in final.items():
        if k in existing:
            if actual[k]!=expected[k]:props(existing[k],'Source').text=code
        else:
            group=k.split('/')[1];name=pathlib.Path(k).name
            cls=next((c for c,e in classes.items() if name.endswith(e)),'ModuleScript')
            # suffix ordering above is Script, LocalScript, ModuleScript
            name=name.removesuffix(classes[cls]);ref='RBX_BR031_'+group+'_'+name
            need(ref not in refs,'Duplicate new referent');refs.add(ref)
            node=ET.SubElement(groups[group],'Item',{'class':cls,'referent':ref});pr=ET.SubElement(node,'Properties')
            ET.SubElement(pr,'string',{'name':'Name'}).text=name;ET.SubElement(pr,'ProtectedString',{'name':'Source'}).text=code
            if cls in ('Script','LocalScript') and preparation_only:ET.SubElement(pr,'bool',{'name':'Disabled'}).text='true'
    need(source_map(root)==expected and fingerprint(root,oldkeys)==before,'Source or non-code integrity failed')
    output.parent.mkdir(parents=False,exist_ok=True)
    fd,tmp=tempfile.mkstemp(dir=output.parent,suffix='.tmp');os.close(fd);tmp=pathlib.Path(tmp)
    try:
        ET.ElementTree(root).write(tmp,encoding='utf-8',xml_declaration=True)
        check=xml(tmp.read_bytes());need(source_map(check)==expected and fingerprint(check,oldkeys)==before,'Serialized copy failed')
        if not preparation_only:check_art(check,data)
        else:need(all(i.findtext('Properties/bool[@name="Disabled"]')=='true' for i in sources(check).values() if i.get('class') in ('Script','LocalScript')),'Unassembled copy must remain disabled')
        need(sha(input_path.read_bytes())==original_hash,'Original changed while preparing copy')
        os.link(tmp,output) # never replace; same destination volume; safe failure
    finally:tmp.unlink(missing_ok=True)
    return {'input_version':matched[0],'input_sha256':original_hash,'output_sha256':sha(output.read_bytes()),'source_count':len(expected),'original_unchanged':True,'studio':'NOT_RUN','assembly':'PREPARATION_ONLY' if preparation_only else 'XML_ART_CHECKED'}
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('input',nargs='?',type=pathlib.Path);p.add_argument('output',nargs='?',type=pathlib.Path);a=p.parse_args()
    if not a.input:
        import tkinter as tk
        from tkinter import filedialog
        win=tk.Tk();win.withdraw()
        selected=filedialog.askopenfilename(title='Selecione a copia local recuperada do BREAK REALITY',filetypes=[('Roblox XML','*.rbxlx')])
        win.destroy()
        if not selected:print('Cancelado. Nenhum arquivo alterado.');return
        a.input=pathlib.Path(selected)
    output=a.output or a.input.with_name(a.input.stem+'_STAGE031_CANDIDATO.rbxlx')
    result=update(a.input,output)
    print(json.dumps(result,indent=2));print('CANDIDATO LOCAL (nao homologado):',output)
    print('Original intacto. Se PREPARATION_ONLY, abra a copia LOCAL e execute uma unica vez o preparador original BR_PREPARAR_R03. Se XML_ART_CHECKED, nao execute o preparador novamente. Depois confira a montagem e use F5. Nao publique.')
if __name__=='__main__':
    try:main()
    except Exception as e:raise SystemExit('BLOCKED: '+str(e))
