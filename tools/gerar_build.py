import pathlib,xml.etree.ElementTree as E,re,hashlib,json,sys
root=pathlib.Path(__file__).resolve().parents[1]
base=pathlib.Path(sys.argv[1]); tree=E.parse(base); xml=tree.getroot(); groups={'shared':('rs','ReplicatedStorage'),'server':('ss','ServerScriptService'),'client':('sp','StarterPlayer')}
def name(item):return item.findtext('Properties/string[@name="Name"]')
def child(item,n):return next(i for i in item.findall('Item') if name(i)==n)
refs={i.attrib.get('referent') for i in xml.iter('Item')}
entries=[]; hashes={}
for typ,(short,service) in groups.items():
    s=child(xml,service)
    if typ=='client':s=child(s,'StarterPlayerScripts')
    folder=child(s,'BreakReality')
    for p in sorted((root/'src'/typ).glob('*.luau')):
        code=p.read_text();n=p.stem.removesuffix('.client').removesuffix('.server');cls='LocalScript' if p.name.endswith('.client.luau') else 'Script' if p.name.endswith('.server.luau') else 'ModuleScript'
        matches=[i for i in folder.findall('Item') if name(i)==n]
        if matches: i=matches[0];props=i.find('Properties'); src=props.find('*[@name="Source"]');src.text=code
        else:
            ref='RBXALPHA02_'+n;assert ref not in refs;refs.add(ref);i=E.SubElement(folder,'Item',{'class':cls,'referent':ref});props=E.SubElement(i,'Properties');E.SubElement(props,'string',{'name':'Name'}).text=n;E.SubElement(props,'ProtectedString',{'name':'Source'}).text=code
        assert i.attrib['class']==cls
        entries.append((short,cls,n,code));b=p.read_bytes();hashes[str(p.relative_to(root))]=hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
assert len(entries)==44
out=root/'BREAK_REALITY_P10_ALPHA02_PREPARAR.rbxlx';tree.write(out,encoding='utf-8',xml_declaration=True)
# Derive cumulative installer from previously delivered template, replacing entire list.
prev=pathlib.Path(sys.argv[2]).read_text();prefix=prev[:prev.index('local specs = {')].replace('P10_ALPHA01','P10_ALPHA02');suffix=prev[prev.rindex('\n}\nlocal folders = {}'):].replace('P10_ALPHA01 installed (43 scripts)','P10_ALPHA02 installed (44 scripts); import original GLBs and run MONTAR_ALPHA02 before Play')
installer=prefix+'local specs = {\n'+'\n'.join(f'    {{parent = {g}, class = "{c}", name = "{n}", source = [====[\n{s}]====]}},' for g,c,n,s in sorted(entries))+suffix
(root/'tools/INSTALL_P10_ALPHA02.luau').write_text(installer)
(root/'docs/SOURCE_GIT_BLOBS.json').write_text(json.dumps(hashes,indent=2))
# Verify generated XML and installer exact sources.
xt=E.parse(out).getroot();actual={}
for typ,(short,service) in groups.items():
    p=child(xt,service)
    if typ=='client':p=child(p,'StarterPlayerScripts')
    for i in child(p,'BreakReality').findall('Item'):
        actual[(short,i.attrib['class'],name(i))]=i.findtext('Properties/*[@name="Source"]')
assert actual=={(g,c,n):s for g,c,n,s in entries}
pat=r'\{parent = (\w+), class = "([^"]+)", name = "([^"]+)", source = \[(=*)\[\n([\s\S]*?)\]\4\]\},'
assert {(g,c,n):s for g,c,n,_,s in re.findall(pat,installer)}==actual
for (g,c,n),s in actual.items():
    for owner,req in re.findall(r'require\((script\.Parent|shared):WaitForChild\("([^"]+)"\)\)',s):assert (g if owner=='script.Parent' else 'rs','ModuleScript',req) in actual,(n,req)
print('XML+installer+references: 44 exact sources')
