"""Generate Lua data fixture for stage04b4_rebuild_runtime.lua; no Roblox claim."""
import pathlib,json,re,sys
root=pathlib.Path(__file__).resolve().parents[1]
def read(n):return (root/'src/server'/f'{n}.luau').read_text()
def doc(n):return json.loads(read(n).split('[==[',1)[1].split(']==]')[0])
art=read("ArtDataR03")
d={k:json.loads(re.search(rf'{k}\s*=\[=\[(.*?)\]=\]',art,re.S)[1]) for k in ['manifest','inventory','requirements']}
data={'plan':doc('Stage04B4RebuildPlan'),'native':doc('Stage04B4NativeModules'),'manifest':d['manifest'],'inventory':d['inventory'],'req':d['requirements']}
def l(x):
 if isinstance(x,dict):return '{'+','.join('['+json.dumps(k,ensure_ascii=False)+']='+l(v) for k,v in x.items())+'}'
 if isinstance(x,list):return '{'+','.join(l(v) for v in x)+'}'
 if x is None:return 'nil'
 if isinstance(x,bool):return str(x).lower()
 if isinstance(x,str):return json.dumps(x,ensure_ascii=False)
 return str(x)
pathlib.Path(sys.argv[1]).write_text("return "+l(data))
