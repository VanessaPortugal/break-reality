#!/usr/bin/env python3
"""Local-only cumulative patch. Requires the actual mounted and validated Alpha02 FINAL."""
import argparse, hashlib, json, os, re, sys, tempfile, xml.etree.ElementTree as E
from pathlib import Path
HERE=Path(__file__).resolve().parent
BASE='BREAK_REALITY_P10_ALPHA02_FINAL.rbxlx'
OUT='BREAK_REALITY_P10_ALPHA03_QA.rbxlx'
REWARDS={'a03_extract':(15,4),'a03_explorer':(80,25),'a03_gravity':(65,20),'a03_propulsion':(65,20),'a03_duel':(60,15),'a03_secret':(90,30)}
COUNTS={'PLAZA':255,'LAB':170,'TRAIN':72,'ARENA':42,'ROAD':2,'TERRAIN':16}
IDS={'PLAZA':'93041025057455','LAB':'129281335842012','TRAIN':'130814333585039','ARENA':'106047040429317','ROAD':'136244675601304','TERRAIN':'72458932509376','Logo':'96384652289949','Elasticity':'108840711476947','Antigravity':'99119564357362','Propulsion':'97572951177235','Antigravity+Elasticity':'116304750391117','Antigravity+Propulsion':'129850509154574','Elasticity+Propulsion':'125754906635764'}
class Stop(Exception): pass
def need(ok,msg):
    if not ok: raise Stop(msg)
def replace(s,a,b):
    need(s.count(a)==1,'Ancora ausente ou ambigua: '+a[:100]);return s.replace(a,b,1)
def named(i): return i.findtext('Properties/string[@name="Name"]')
def child(i,name):
    rows=[x for x in i.findall('Item') if named(x)==name or (i.tag=='roblox' and x.get('class')==name)]
    need(len(rows)==1,'Objeto ausente/duplicado: '+name);return rows[0]
def prop(i,n):
    p=i.find('Properties/*[@name="'+n+'"]');need(p is not None,'Propriedade ausente: '+str(named(i))+' '+n);return p
def blob(s):
    b=s.encode('utf8');return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def source(i):return prop(i,'Source').text or ''
def filekey(i):return named(i)+{'Script':'.server','LocalScript':'.client','ModuleScript':''}[i.get('class')]+'.luau'
def groups(root):
    return [child(child(root,'ServerScriptService'),'BreakReality'),child(child(root,'ReplicatedStorage'),'BreakReality'),child(child(child(root,'StarterPlayer'),'StarterPlayerScripts'),'BreakReality')]
def source_map(root):
    rows=[i for group in groups(root) for i in group.findall('Item') if i.get('class') in {'Script','LocalScript','ModuleScript'}]
    result={filekey(i):i for i in rows};need(len(result)==len(rows),'Fonte duplicada');return result
def verify_art(root):
    w=child(root,'Workspace');stage=child(w,'BR_Alpha02Prepared');rs=groups(root)[1]
    images=child(rs,'ART008_R3_Images');receipt=prop(child(rs,'BR_Alpha02FinalReceipt'),'Value').text
    need(receipt=='cloud,'+','.join(IDS.values()),'Recibo ALPHA02 ou IDs corporativos divergentes')
    for k,n in COUNTS.items():
        m=child(stage,k);need(sum(x.get('class')=='MeshPart' for x in m.iter('Item'))==n,'Malhas divergentes: '+k)
        need(not any(x.get('class') in ('Script','LocalScript','ModuleScript') for x in m.iter('Item')),'Script inesperado no modelo '+k)
    for k in list(IDS)[6:]:need(prop(child(images,k),'Value').text=='rbxassetid://'+IDS[k],'Imagem divergente '+k)
    return E.tostring(stage),E.tostring(images),receipt

def modify(code):
    out=dict(code)
    def edit(k,a,b):out[k]=replace(out[k],a,b)
    def before(k,a,b):edit(k,a,b+a)
    # Keep existing 5 challenge IDs and awards unchanged. Add six finite mission awards.
    r='ProgressionRules.luau';d='PersistenceRules.luau';i='InventoryService.luau';p='Prototype.server.luau';w='WorldBuilder.luau';c='WorldConfig.luau';a='ArenaService.luau';h='HUD.client.luau'
    old='"first_discovery","first_activation","explore_beacon","first_recipe","combined_activation"'
    edit(r,old,old+','+','.join('"'+k+'"' for k in REWARDS))
    before(r,'    combined_activation={xp=60,credits=20},',''.join(f'    {k}={{xp={xp},credits={cr}}},\n' for k,(xp,cr) in REWARDS.items()))
    before(r,'local function copyMap(source)', 'local missionIds={'+','.join(k+'=true' for k in REWARDS)+'}\nfunction R.mission(s,id)\n    if type(id)~="string" or not missionIds[id] or not complete(s,id) then return false end\n    return changed(s)\nend\n')
    edit(d,'combined_activation={60,20}}','combined_activation={60,20},'+','.join(f'{k}={{{xp},{cr}}}' for k,(xp,cr) in REWARDS.items())+'}')
    before(i,'-- Detached copy for trusted diagnostics;', 'function Inventory.mission(player,id)\n    local s=active(player)\n    if s and Rules.mission(s,id) then sync(player,s);status(player,"Desafio concluído! Missão e recompensa registradas.");return true end\n    return false\nend\n')
    before(p,'local RANGE=Controls.RANGE.station','local Mission=require(script.Parent:WaitForChild("Mission03"))\n')
    edit(p,'tutorial(player,state,"extract")','tutorial(player,state,"extract")\n        Inventory.mission(player,"a03_extract")')
    edit(p,'Inventory.activated(actor,Combinations.key(state.applied))','Inventory.activated(actor,Combinations.key(state.applied))\n        Mission.activation(actor,state,Combinations.key(state.applied))')
    edit(p,'Regions.start(world)','Regions.start(world)\nMission.start(world,Inventory,Guard,function(player) return Impact.isActive(player) or Arena.isEngaged(player) end)')
    before(a,'local function scoreRound(m,result)','local MissionInventory=require(script.Parent:WaitForChild("InventoryService"))\n')
    edit(a,'local function scoreRound(m,result)\n','local function scoreRound(m,result)\n    if valid(m.a) and valid(m.b) then MissionInventory.mission(m.a.player,"a03_duel");MissionInventory.mission(m.b.player,"a03_duel") end\n')
    before(w,'local function collider(parent','local City=require(script.Parent:WaitForChild("City03"))\n')
    edit(w,'    return floors\n','    City.build(world,world:FindFirstChild("BR_Alpha02Prepared"),Layout)\n    return floors\n')
    edit(w,' or not Layout.contains(p.X,p.Z,8)','')
    edit(w,'Lighting.Brightness=2.3;Lighting.ExposureCompensation=.05','Lighting.Brightness=1.75;Lighting.ExposureCompensation=-.12')
    edit(w,'Lighting.Ambient=Color3.fromRGB(96,111,153);Lighting.OutdoorAmbient=Color3.fromRGB(147,158,181)','Lighting.Ambient=Color3.fromRGB(91,98,117);Lighting.OutdoorAmbient=Color3.fromRGB(135,143,159)')
    edit(w,'a.Density=.18;a.Offset=.08','a.Density=.12;a.Offset=.05')
    edit(c,'C.MIN=-300\nC.MAX=300','C.MIN=-512\nC.MAX=512')
    g='Graphics.client.luau';fx='R5WorldFX.client.luau'
    before(g,'local function apply(item)','local shadows=setmetatable({}, {__mode="k"})\n')
    before(g,'    if item:IsA("BasePart") and item:GetAttribute("BR_GraphicDetail")==true','    if item:IsA("BasePart") and item:GetAttribute("BR_Decoration")==true then\n        if shadows[item]==nil then shadows[item]=item.CastShadow end\n        item.CastShadow=not low and shadows[item] or false\n    end\n')
    edit(fx,'correction.Saturation=.11;correction.Contrast=.06','correction.Saturation=.16;correction.Contrast=.10')
    edit(fx,'bloom.Intensity=q=="high" and .58 or (q=="medium" and .38 or .23);bloom.Size=q=="high" and 26 or 18;bloom.Threshold=1.15','bloom.Intensity=q=="high" and .40 or (q=="medium" and .24 or .10);bloom.Size=q=="high" and 24 or 16;bloom.Threshold=1.35')
    edit(fx,'for j=2,#s.parts do local a=(j-2)*math.pi/6+s.phase;','for j=2,#s.parts do local cam=workspace.CurrentCamera;local close=cam and (cam.CFrame.Position-center).Magnitude<180;s.parts[j].Transparency=(not close or (q=="low" and j%3~=2)) and 1 or 0; local a=(j-2)*math.pi/6+s.phase;')
    # UI fourth tab uses existing safe-area layout; native input remains intact.
    before(h,'guide.Activated:Connect(function()','local missions=U.button(nav,"Missions","Missões",false)\nmissions.Activated:Connect(function() player:SetAttribute("BR_LocalMissionToggle",not player:GetAttribute("BR_LocalMissionToggle")) end)\n')
    edit(h,'ipairs({menu,research,guide})','ipairs({menu,research,guide,missions})')
    edit(h,'b.Position=UDim2.new((i-1)/3,3,0,3);b.Size=UDim2.new(1/3,-6,0,44);b.TextSize=narrow and 10 or 13','b.Position=UDim2.new((i-1)/4,2,0,3);b.Size=UDim2.new(1/4,-4,0,44);b.TextSize=narrow and 9 or 11')
    edit(h,'return "SECTOR ZERO / TRÂNSITO"','if pos.X>300 and pos.Z>200 then return "APEX / DISTRITO" end\n    return "VOLT CITY / TRÂNSITO"')
    edit(h,'PLAY VOLTAGE!   /   ALPHA 02','PLAY VOLTAGE!   /   ALPHA 03')
    for k in ['City03.luau','Mission03.luau','Missions.client.luau']:out[k]=(HERE/'src'/k).read_text()
    return out

def install(base,out):
    need(base.is_file(),'FINAL ALPHA02 nao encontrado: '+str(base));need(base.name==BASE,'Use o arquivo FINAL, nao PREPARAR nem MONTAGEM')
    need(not out.exists(),'ALPHA03 ja existe; nenhum arquivo substituido: '+str(out))
    before_hash=hashlib.sha256(base.read_bytes()).hexdigest()
    tree=E.parse(base);root=tree.getroot();art=verify_art(root);original=source_map(root)
    expected=dict(line.split() for line in (HERE/'hashes.txt').read_text().splitlines() if line.strip())
    need(len(expected)==44 and set(original)==set(expected),'Conjunto de fontes divergente da ALPHA02')
    code={k:source(i) for k,i in original.items()}
    for k,s in code.items():
        need(blob(s)==expected[k],'Fonte local difere do GitHub cb1f535: '+k+'; nenhuma alteracao gravada')
    new=modify(code)
    need(len(new)==47,'Contagem de fontes inesperada')
    for k,i in original.items():prop(i,'Source').text=new[k]
    ss,rs,sp=groups(root)
    refs={i.get('referent') for i in root.iter('Item')}
    for k in set(new)-set(original):
        n=k.removesuffix('.luau').removesuffix('.client');cl='LocalScript' if k.endswith('.client.luau') else 'ModuleScript';ref='RBX_A03_'+n
        need(ref not in refs,'Referent duplicado '+n);item=E.SubElement(sp if cl=='LocalScript' else ss,'Item',{'class':cl,'referent':ref});props=E.SubElement(item,'Properties');E.SubElement(props,'string',{'name':'Name'}).text=n;E.SubElement(props,'ProtectedString',{'name':'Source'}).text=new[k]
    ws=child(root,'Workspace');need(prop(ws,'StreamingEnabled').text.lower()=='true','StreamingEnabled precisa estar ativo na build base')
    # XML property changes only if property already exists; engine settings are not runtime-scriptable.
    for n,value in [('StreamingMinRadius','128'),('StreamingTargetRadius','384')]:
        x=ws.find('Properties/*[@name="'+n+'"]')
        if x is not None:x.text=value
    need(verify_art(root)==art,'Arte alterada inesperadamente durante patch')
    out.parent.mkdir(parents=True,exist_ok=True)
    fd,tmp=tempfile.mkstemp(dir=out.parent,suffix='.tmp');os.close(fd)
    try:
        tree.write(tmp,encoding='utf-8',xml_declaration=True)
        result=E.parse(tmp).getroot();need(verify_art(result)==art,'Arte divergente apos serializacao')
        need({k:source(i) for k,i in source_map(result).items()}==new,'Fontes divergentes apos serializacao')
        need(hashlib.sha256(base.read_bytes()).hexdigest()==before_hash,'Base mudou durante o processo')
        # hard link is atomic and refuses overwrite, even on concurrent runs.
        os.link(tmp,out)
    finally:Path(tmp).unlink(missing_ok=True)
    report={'base':str(base),'base_sha256':before_hash,'output':str(out),'output_sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'git_base':'cb1f535905550d803bd1935c0b00e969ee181083','original_sources':44,'cumulative_sources':47,'changed_sources':sorted(k for k in new if code.get(k)!=new[k]),'meshes_preserved':557,'images_preserved':7,'uploads':0,'runtime_status':'pending Roblox Studio QA'}
    print(json.dumps(report,ensure_ascii=False,indent=2));print('\nALPHA03 QA GERADA:',out)
    return report

def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,default=Path.home()/'BreakReality/alpha02-corporativo/AUTOMACAO/estado_local'/BASE);p.add_argument('--out',type=Path);a=p.parse_args()
    try:install(a.base,a.out or a.base.with_name(OUT))
    except (Stop,OSError,E.ParseError,KeyError,ValueError) as e:print('INTERROMPIDO SEM REENVIO:',e,file=sys.stderr);return 2
    return 0
if __name__=='__main__':sys.exit(main())
