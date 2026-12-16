"""Synthetic XML tests only; never claim this fixture is a playable level."""
import importlib.util,json,re,tempfile,xml.etree.ElementTree as E, pathlib, hashlib
P=pathlib.Path
tool=P('integration/br-int-01-r03/stage031/tools/update_local.py')
spec=importlib.util.spec_from_file_location('update_local',tool);u=importlib.util.module_from_spec(spec);spec.loader.exec_module(u)
def item(parent,cls,name,source=None):
    n=E.SubElement(parent,'Item',{'class':cls,'referent':'fixture_'+str(len(list(root.iter('Item'))))});props=E.SubElement(n,'Properties');E.SubElement(props,'string',{'name':'Name'}).text=name
    if source is not None:E.SubElement(props,'ProtectedString',{'name':'Source'}).text=source
    return n
def test(src,version,local_art):
    global root
    root=E.Element('roblox');ws=item(root,'Workspace','Workspace')
    alpha=item(ws,'Folder','BR_Alpha02Prepared')
    for name,count in {'PLAZA':255,'LAB':170,'TRAIN':72,'ARENA':42,'ROAD':2,'TERRAIN':16}.items():
        region=item(alpha,'Model',name)
        for i in range(count):item(region,'MeshPart','synthetic_'+str(i))
    ss=item(root,'ServerStorage','ServerStorage');lib=item(ss,'Folder','BR008_Imported')
    cfg={k:json.loads(v) for k,v in re.findall(r'(\w+)\s*=\[=\[(.*?)\]=\]',local_art,re.S)}
    for id,req in cfg['requirements'].items():
        m=item(lib,'Model',id);ids=cfg['registry']['models'][id]['mesh_ids'];names=req['required_names']
        for i in range(req['mesh_nodes']):
            obj=item(m,'MeshPart',names[i] if i<len(names) else 'synthetic_'+str(i))
            E.SubElement(obj.find('Properties'),'Content',{'name':'MeshId'}).text='rbxassetid://'+str(ids[i%len(ids)])
        # Extra properties preserved, not tested as actual model evidence.
        E.SubElement(m.find('Properties'),'string',{'name':'FixtureMetadata'}).text='KEEP'
    server=item(item(root,'ServerScriptService','ServerScriptService'),'Folder','BreakReality')
    shared=item(item(root,'ReplicatedStorage','ReplicatedStorage'),'Folder','BreakReality')
    client=item(item(item(root,'StarterPlayer','StarterPlayer'),'StarterPlayerScripts','StarterPlayerScripts'),'Folder','BreakReality')
    groups={'server':server,'shared':shared,'client':client}
    for path in sorted((src/'src').rglob('*.luau')):
        group=path.parent.name;name=path.name;cls='Script' if name.endswith('.server.luau') else ('LocalScript' if name.endswith('.client.luau') else 'ModuleScript')
        item(groups[group],cls,name.removesuffix(u.classes[cls]),local_art if name=="ArtDataR03.luau" else path.read_text())
    with tempfile.TemporaryDirectory() as t:
        t=P(t);inp=t/'original.rbxlx';out=t/'candidate.rbxlx';E.ElementTree(root).write(inp,encoding='utf-8',xml_declaration=True)
        orig=inp.read_bytes();r=u.update(inp,out)
        assert r['input_version']==version and inp.read_bytes()==orig and r['original_unchanged'] and r['source_count']==63
        committed=out.read_bytes()
        try:u.update(inp,out);raise AssertionError('Overwrite accepted')
        except ValueError:pass
        assert out.read_bytes()==committed
        broken=t/'unverified.rbxlx';obj=lib.findall('Item')[0];obj.remove(obj.findall('Item')[0]);E.ElementTree(root).write(broken,encoding='utf-8')
        badout=t/'bad.rbxlx'
        try:u.update(broken,badout);raise AssertionError('Missing art accepted')
        except ValueError:pass
        assert not badout.exists()
        # Restore template in original XML, corrupt a script; output still blocked.
        altered=u.xml(orig);one=next(iter(u.sources(altered).values()))
        u.props(one,'Source').text+='\n-- altered'
        E.ElementTree(altered).write(broken,encoding='utf-8')
        try:u.update(broken,badout);raise AssertionError('Unknown source accepted')
        except ValueError:pass
        assert not badout.exists()
    print('PASS synthetic',version,'update, non-code preservation, source/art gates, no overwrite, no partial output')
if __name__=='__main__':
    # Fixtures built from the exact 55/60 pinned source blobs locally. In repo clone,
    # tests may use explicitly supplied base source checkouts (not generated artifacts).
    import sys
    args=sys.argv[1:]
    assert len(args)==3,'Provide exact Stage02, Stage03 checkout folders and original recovered R03 XML'
    recovery=P(args[2]);original=recovery.read_bytes();root=u.xml(original)
    local_art=u.props(u.sources(root)['src/server/ArtDataR03.luau'],'Source').text
    with tempfile.TemporaryDirectory() as t:
        out=P(t)/'recovery_test.rbxlx';result=u.update(recovery,out)
        assert result['assembly']=='PREPARATION_ONLY' and result['source_count']==63 and recovery.read_bytes()==original
        assert u.props(u.sources(u.xml(out.read_bytes()))['src/server/ArtDataR03.luau'],'Source').text==local_art
    print('PASS actual recovered XML: registry + preparer preserved, disabled scripts, original unchanged; no Studio assembly')
    test(P(args[0]),'stage02',local_art);test(P(args[1]),'stage03',local_art)
