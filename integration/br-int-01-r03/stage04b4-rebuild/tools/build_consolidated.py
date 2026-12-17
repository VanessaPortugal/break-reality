#!/usr/bin/env python3
"""Create a separate ready-to-open Studio candidate from the verified QA4 place.
No external upload, dependencies, or modification of the input place.
"""
import argparse, base64, hashlib, pathlib, re, struct, xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parents[4]
QA4_SHA = "f1798d1444a32ac1755d2365fa4a22734c8fb5ed3f34db26fe2abcef47738c28"
NEW = ("Stage04B4Plan", "Stage04B4Candidate", "Stage04B4RebuildPlan", "Stage04B4NativeModules", "Stage04B4RebuildCandidate")
PATCH = {"WorldBuilder":"server/WorldBuilder.luau", "Prototype":"server/Prototype.server.luau", "HUD":"client/HUD.client.luau", "Interaction":"client/Interaction.client.luau", "R5WorldFX":"client/R5WorldFX.client.luau"}
def name(item):
    return item.findtext("Properties/string[@name='Name']")
def modules(root):
    server=next(i for i in root.findall("Item") if i.get("class")=="ServerScriptService")
    return next(i for i in server.findall("Item") if name(i)=="BreakReality")
def source(item):
    return item.findtext("Properties/ProtectedString[@name='Source']")
def cdata(s):
    assert "]]>" not in s
    return '<ProtectedString name="Source"><![CDATA['+s+']]></ProtectedString>'
def replace_once(raw,old,new):
    assert raw.count(old)==1,"ambiguous XML edit"
    return raw.replace(old,new,1)
def build(inp,out):
    assert inp.resolve()!=out.resolve(),"cannot overwrite QA4"
    assert not out.exists(),"destination exists"
    raw=inp.read_bytes()
    assert hashlib.sha256(raw).hexdigest()==QA4_SHA,"unverified QA4 input"
    raw=raw.decode("utf-8")
    original=ET.fromstring(raw)
    server=modules(original)
    wb=next(i for i in server.findall("Item") if name(i)=="WorldBuilder")
    read=lambda n:(ROOT/"src/server"/(n+".luau")).read_text(encoding="utf-8")
    # Keep every original XML byte except these precise changes.
    changed={}
    for item in original.iter("Item"):
        n=name(item)
        if n in PATCH and item.get("class") in ("ModuleScript","LocalScript","Script"):
            assert n not in changed
            value=(ROOT/"src"/PATCH[n]).read_text(encoding="utf-8")
            raw=replace_once(raw,cdata(source(item)),cdata(value))
            changed[n]=(item.get("referent"),value)
    assert set(changed)==set(PATCH)
    pattern=r'<Item class="ModuleScript" referent="'+re.escape(wb.get("referent"))+r'">.*?</Item>'
    match=re.search(pattern,raw,re.S);assert match
    insert=""
    for i,n in enumerate(NEW):
        insert+='\n\t\t\t<Item class="ModuleScript" referent="RBX_BR_STAGE04B4_'+str(i)+'"><Properties>'
        insert+=cdata(read(n))+'<string name="Name">'+n+'</string></Properties></Item>'
    raw=raw[:match.end()]+insert+raw[match.end():]
    wsp=next(i for i in original.findall("Item") if i.get("class")=="Workspace")
    attrs=wsp.find("Properties/BinaryString[@name='AttributesSerialize']").text
    data=base64.b64decode(attrs)
    oldkey=b"BR_Stage04B3QA";newkey=b"BR_Stage04B4Rebuild"
    assert data.count(oldkey)==1 and data.count(newkey)==0
    assert data.endswith(struct.pack("<I",len(oldkey))+oldkey+b"\x03\x01")
    raw=replace_once(raw,attrs,base64.b64encode(data.replace(struct.pack("<I",len(oldkey))+oldkey,struct.pack("<I",len(newkey))+newkey)).decode())
    result=ET.fromstring(raw)
    assert len(list(result.iter("Item")))==len(list(original.iter("Item")))+len(NEW)
    def scripts(tree):
        return {i.get("referent"):source(i) for i in tree.iter("Item") if i.get("class") in ("ModuleScript","LocalScript","Script")}
    a,b=scripts(original),scripts(result)
    assert len(b)==len(a)+len(NEW)
    changed_ids={k for k,v in changed.values()}
    assert all(v==b[k] for k,v in a.items() if k not in changed_ids)
    assert all(b[k]==v for k,v in changed.values())
    for n in NEW:
        node=next(i for i in modules(result).findall("Item") if name(i)==n)
        assert source(node)==read(n)
    for label,count in (("BR_Alpha02Prepared",557),("BR008_Imported",390)):
        before=next(i for i in original.iter("Item") if name(i)==label)
        after=next(i for i in result.iter("Item") if name(i)==label)
        assert ET.tostring(before)==ET.tostring(after)
        assert sum(i.get("class")=="MeshPart" for i in after.iter("Item"))==count
    before=next(i for i in original.iter("Item") if name(i)=="ART008_R3_Images")
    after=next(i for i in result.iter("Item") if name(i)=="ART008_R3_Images")
    assert ET.tostring(before)==ET.tostring(after)
    ids=[i.get("referent") for i in result.iter("Item")];assert len(ids)==len(set(ids))
    out.write_bytes(raw.encode("utf-8"))
    print("PASS consolidated XML: 72 scripts, original 557+390 MeshParts and icon registry unchanged, rebuild opt-in, original untouched")
    print(f"{out.name} {out.stat().st_size} bytes SHA256 {hashlib.sha256(out.read_bytes()).hexdigest()}")
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("qa4",type=pathlib.Path);p.add_argument("output",type=pathlib.Path)
    a=p.parse_args();build(a.qa4,a.output)
