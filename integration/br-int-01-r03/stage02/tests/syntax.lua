local n=0
for i=1,#arg do local p=arg[i];local f,err=loadfile(p);assert(f,p..': '..tostring(err));print('PARSE PASS '..p);n=n+1 end
assert(n>0,'No source files supplied')
print('TOTAL '..n..' parsed')
