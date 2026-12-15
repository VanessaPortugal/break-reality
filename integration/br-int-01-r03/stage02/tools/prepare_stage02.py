#!/usr/bin/env python3
"""Offline overlay on a real Stage01 QA file. Source and art gates remain mandatory."""
import argparse,hashlib,importlib.util,json,os,pathlib,re,tempfile,xml.etree.ElementTree as E
P=pathlib.Path;ROOT=P(__file__).resolve().parents[1]
def need(x,msg):
    if not x:raise ValueError(msg)
def blob(v):
    b=v.encode();return hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()
def apply(src,plan):
    out=dict(src)
    for e in plan['edits']:
        k=e['file'];need(out[k].count(e['old'])==1,'Missing or ambiguous anchor '+k);out[k]=out[k].replace(e['old'],e['new'],1)
    for e in plan['tail_edits']:
        k=e['file'];need(out[k].count(e['marker'])==1 and out[k].endswith(e['tail']),'Tail mismatch '+k);out[k]=out[k].split(e['marker'],1)[0]+e['new']
    for k,v in plan['replacement_sources'].items():need(k in out,'Missing replacement '+k);out[k]=(ROOT/v).read_text()
    for k,v in plan['new_sources'].items():need(k not in out,'Duplicate new module '+k);out[k]=(ROOT/v).read_text()
    return out
def main():
    p=argparse.ArgumentParser();p.add_argument('stage01_package',type=P);p.add_argument('stage01_rbxlx',type=P);p.add_argument('registry',type=P);p.add_argument('output',type=P);a=p.parse_args()
    need(not a.output.exists() and a.output.resolve()!=a.stage01_rbxlx.resolve(),'Never overwrite a source or output')
    spec=importlib.util.spec_from_file_location('prepare01',a.stage01_package/'tools/prepare_r03.py');s=importlib.util.module_from_spec(spec);spec.loader.exec_module(s)
    m,r,i,_=s.load_specs();reg=s.validate_registry(s.read_json(a.registry),r,i)
    with tempfile.TemporaryDirectory() as tmp:
        alpha=s.load_alpha03_patch(P(tmp));root=E.parse(a.stage01_rbxlx).getroot();templates=s.verify_templates(alpha,root,r,reg)
        original=alpha.verify_art(root);template_bytes=E.tostring(templates)
        source={k:alpha.source(v) for k,v in alpha.source_map(root).items()}
        expected=json.loads((ROOT/'tools/stage01_source_blobs.json').read_text());need(set(source)==set(expected) and len(source)==50,'Wrong stage01 source set')
        for k,v in source.items():
            if k=='ArtDataR03.luau':need(v==s.data_source(m,r,i,reg),'Stage01 live art registry differs')
            else:need(blob(v)==expected[k],'Stage01 source hash mismatch '+k)
        plan=json.loads((ROOT/'tools/stage02_patch.json').read_text());new=apply(source,plan);scripts=alpha.source_map(root)
        for k,v in new.items():
            if k in scripts:alpha.prop(scripts[k],'Source').text=v
        ss,rs,_=alpha.groups(root)
        for k in plan['new_sources']:s.add_module(ss,root,k.removesuffix('.luau'),new[k])
        need(alpha.verify_art(root)==original and E.tostring(templates)==template_bytes,'Art changed')
        a.output.parent.mkdir(parents=True,exist_ok=True);fd,temp=tempfile.mkstemp(dir=a.output.parent,suffix='.tmp');os.close(fd)
        try:
            E.ElementTree(root).write(temp,encoding='utf-8',xml_declaration=True);check=E.parse(temp).getroot()
            need({k:alpha.source(v) for k,v in alpha.source_map(check).items()}==new,'Serialized source mismatch')
            need(alpha.verify_art(check)==original and E.tostring(s.verify_templates(alpha,check,r,reg))==template_bytes,'Serialized art mismatch')
            os.link(temp,a.output)
        finally:P(temp).unlink(missing_ok=True)
    print('CANDIDATE ONLY / STUDIO NOT_RUN:',a.output,hashlib.sha256(a.output.read_bytes()).hexdigest())
if __name__=='__main__':
    try:main()
    except Exception as e:raise SystemExit('BLOCKED: '+str(e))
