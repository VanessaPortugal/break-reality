#!/usr/bin/env python3
"""Stage04B3 fail-closed local XML updater. Stage031, Stage04B1 or Stage04B2 source sets only; no network."""
import argparse,hashlib,importlib.util,json,os,pathlib,tempfile,xml.etree.ElementTree as ET
ROOT=pathlib.Path(__file__).resolve().parents[4]
STAGE31=ROOT/'integration/br-int-01-r03/stage031/tools'
spec=importlib.util.spec_from_file_location('br31_update',STAGE31/'update_local.py')
u=importlib.util.module_from_spec(spec);spec.loader.exec_module(u)
PINS=pathlib.Path(__file__).resolve().parent/'source_versions_b3.json'
def need(v,s):
    if not v:raise ValueError(s)
def update(input_path,output_path):
    input_path=pathlib.Path(input_path);output_path=pathlib.Path(output_path)
    need(input_path.suffix.lower()=='.rbxlx' and output_path.suffix.lower()=='.rbxlx','Only .rbxlx XML is supported')
    need(input_path.resolve()!=output_path.resolve() and not output_path.exists(),'Output exists or would overwrite original')
    raw=input_path.read_bytes();need(len(raw)<=500_000_000,'XML too large')
    before_hash=u.sha(raw);root=u.xml(raw);actual=u.source_map(root)
    base=json.loads((STAGE31/'source_versions.json').read_text())
    b2=json.loads(PINS.read_text())
    need(actual.get('src/server/ArtDataR03.luau')==base['verified_local_artdata_blob'],'Verified original local art/registry absent')
    normalized=dict(actual);normalized['src/server/ArtDataR03.luau']=base['target']['src/server/ArtDataR03.luau']
    matched=[k for k,expected in b2['accepted'].items() if normalized==expected]
    need(len(matched)==1,'Expected complete exact Stage031, Stage04B1 or Stage04B2 source set; no partial or altered files')
    source_map={k:(ROOT/k).read_text(encoding='utf-8') for k in b2['source_blobs']}
    need(all(u.blob(v)==b2['source_blobs'][k] for k,v in source_map.items()),'Stage04B3 file hash mismatch')
    target=dict(b2['accepted'][matched[0]]);target.update(b2['source_blobs'])
    target['src/server/ArtDataR03.luau']=actual['src/server/ArtDataR03.luau']
    store=u.child(root,'ServerStorage');world=u.child(root,'Workspace')
    haslib=any(u.getname(i)=='BR008_Imported' for i in store.findall('Item'))
    hasalpha=any(u.getname(i)=='BR_Alpha02Prepared' for i in world.findall('Item'))
    need(haslib==hasalpha,'Partial art assembly')
    if haslib:
        local=u.props(u.sources(root)['src/server/ArtDataR03.luau'],'Source').text
        import re
        d={k:json.loads(v) for k,v in re.findall(r'(\w+)\s*=\[=\[(.*?)\]=\]',local,re.S)}
        u.check_art(root,d)
    else:
        prep=u.child(store,'BR_PREPARAR_R03')
        need(u.blob(u.props(prep,'Source').text or '')==base['verified_preparer_blob'],'Original preparer mismatch')
        need(all(i.findtext('Properties/bool[@name="Disabled"]')=='true' for i in u.sources(root).values() if i.get('class') in ('Script','LocalScript')),'Sources activated before original art assembly')
    old=set(actual);fingerprint=u.fingerprint(root,old);group=u.folders(root)['server'];existing=u.sources(root)
    for name,code in source_map.items():
        if name in existing:u.props(existing[name],'Source').text=code
        else:
            short=pathlib.Path(name).name.removesuffix('.luau')
            refs={i.get('referent') for i in root.iter('Item')}
            ref='RBX_BR04B3_'+short;need(ref not in refs,'Duplicate referent')
            node=ET.SubElement(group,'Item',{'class':'ModuleScript','referent':ref})
            props=ET.SubElement(node,'Properties')
            ET.SubElement(props,'string',{'name':'Name'}).text=short
            ET.SubElement(props,'ProtectedString',{'name':'Source'}).text=code
    need(u.source_map(root)==target and u.fingerprint(root,old)==fingerprint,'Unexpected source or non-code change')
    fd,tmp=tempfile.mkstemp(dir=output_path.parent,suffix='.tmp');os.close(fd);tmp=pathlib.Path(tmp)
    try:
        ET.ElementTree(root).write(tmp,encoding='utf-8',xml_declaration=True)
        final=u.xml(tmp.read_bytes())
        need(u.source_map(final)==target and u.fingerprint(final,old)==fingerprint,'Serialized integrity mismatch')
        need(u.sha(input_path.read_bytes())==before_hash,'Source file changed')
        os.link(tmp,output_path)
    finally:tmp.unlink(missing_ok=True)
    return {'accepted':matched[0],'original_sha256':before_hash,'output_sha256':u.sha(output_path.read_bytes()),'original_unchanged':True,'source_count':len(target),'mode':'QA_OPT_IN_ONLY','Roblox_Studio':'NOT_RUN'}
def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('input',type=pathlib.Path,nargs='?');ap.add_argument('output',type=pathlib.Path,nargs='?');args=ap.parse_args()
    if args.input is None:
        import tkinter as tk
        from tkinter import filedialog
        win=tk.Tk();win.withdraw();name=filedialog.askopenfilename(title='Selecione a copia Stage031 ou Stage04B1',filetypes=[('Roblox XML','*.rbxlx')]);win.destroy()
        if not name:print('Cancelado');return
        args.input=pathlib.Path(name)
    output=args.output or args.input.with_name(args.input.stem+'_STAGE04B3_QA.rbxlx')
    print(json.dumps(update(args.input,output),indent=2));print('Arquivo QA local (nao homologado):',output)
if __name__=='__main__':
    try:main()
    except Exception as exc:raise SystemExit('BLOCKED: '+str(exc))
