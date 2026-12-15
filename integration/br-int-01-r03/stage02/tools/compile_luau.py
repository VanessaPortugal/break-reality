#!/usr/bin/env python3
"""Official Luau compile gate; no downloads, CI or network. Run on complete Git tree."""
import argparse,pathlib,shutil,subprocess,sys
p=argparse.ArgumentParser();p.add_argument('source_root',type=pathlib.Path);p.add_argument('--compiler',default='luau-compile');a=p.parse_args()
compiler=shutil.which(a.compiler)
if not compiler:sys.exit('BLOCKED_COMPILER: luau-compile not installed; official compile NOT_RUN')
files=sorted(a.source_root.rglob('*.luau'));assert files,'No Luau files'
fail=[]
for f in files:
    r=subprocess.run([compiler,str(f)],stdout=subprocess.DEVNULL,stderr=subprocess.PIPE,text=True)
    print(('PASS ' if r.returncode==0 else 'FAIL ')+str(f))
    if r.returncode:fail.append(str(f));print(r.stderr)
print(f'{len(files)-len(fail)}/{len(files)} official Luau compile pass')
sys.exit(bool(fail))
