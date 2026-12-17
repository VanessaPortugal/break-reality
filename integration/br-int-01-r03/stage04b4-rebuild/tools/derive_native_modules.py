"""Source-derived native low-poly LODs (not original MeshParts).
Each connected convex near-box retains its GLB extrema and material.
Reject unsupported geometry rather than silently substituting assets.
Requires the verified BR010 ZIP and NumPy; no upload to Roblox.
"""
import argparse, hashlib, json, struct, zipfile
from pathlib import Path
import numpy as np
ZIP_SHA='44db52876def400771f6ab16ab55dc5be924bf808db40b0df0c88deee506cd76'
SELECT=['BR_ARC_003','BR_ARC_004','BR_ARC_005','BR_ARC_006','BR_INT_101','BR_INT_102','BR_INT_106','BR_INT_107','BR_SCI_004','BR_PAV_004']
def parse(raw):
    assert raw[:4]==b'glTF'
    size=struct.unpack_from('<I',raw,12)[0];j=json.loads(raw[20:20+size]);buf=raw[28+size:]
    assert all(not any(k in n for k in ('matrix','rotation','scale','translation')) for n in j['nodes'])
    def read(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']]
        dt={5125:'<u4',5123:'<u2',5126:'<f4'}[a['componentType']]
        dim={'SCALAR':1,'VEC3':3}[a['type']]
        assert 'byteStride' not in v and 'sparse' not in a
        return np.frombuffer(buf,dtype=dt,count=a['count']*dim,offset=v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,dim)
    result=[];worst=1
    for node in j['nodes']:
        if 'mesh' not in node:continue
        for primitive in j['meshes'][node['mesh']]['primitives']:
            assert primitive.get('mode',4)==4
            verts=read(primitive['attributes']['POSITION']).astype(float);faces=read(primitive['indices']).reshape(-1,3)
            # Source has vertices distinct between solids. Do not weld separate solids.
            par=list(range(len(verts)))
            def root(i):
                while par[i]!=i:par[i]=par[par[i]];i=par[i]
                return i
            for a,b,c in faces:
                x=root(int(a)); par[root(int(b))]=x;par[root(int(c))]=x
            by={}
            for f in faces:by.setdefault(root(int(f[0])),[]).append(f)
            mat=j['materials'][primitive['material']];pbr=mat['pbrMetallicRoughness'];color=pbr['baseColorFactor'];mname=mat['name']
            for f in by.values():
                f=np.asarray(f);v=verts[np.unique(f)];mn=v.min(axis=0);mx=v.max(axis=0);s=mx-mn
                assert np.all(s>=.009),f'thin/degenerate geometry {mname}'
                vv=verts[f]-v.mean(axis=0);vol=abs(np.einsum('ij,ij->i',vv[:,0],np.cross(vv[:,1],vv[:,2])).sum()/6);ratio=vol/s.prod()
                worst=min(worst,ratio)
                if ratio<.72 or ratio>1.005:raise ValueError(f'non-box {mname}: ratio {ratio:.3f}')
                r=lambda x:round(float(x),5)
                result.append({'n':mname,'p':list(map(r,(mn+mx)/2)),'s':list(map(r,s)),
                  'rgb':[round(255*x) for x in color[:3]],'alpha':r(1-color[3]),
                  'mat':'Neon' if 'glow' in mname.lower() or 'emissiveFactor' in mat else ('Glass' if color[3]<.99 else ('Metal' if pbr.get('metallicFactor',0)>.2 else 'SmoothPlastic')),'volumeRatio':r(ratio)})
    return result,round(worst,5)
def build(src,dst):
    assert hashlib.sha256(src.read_bytes()).hexdigest()==ZIP_SHA
    z=zipfile.ZipFile(src);base='BR_BATCH_010_R01/05_INTEGRATION/GLB/';out={};skipped={}
    for name in SELECT:
        raw=z.read(base+name+'.glb')
        try:parts,ratio=parse(raw)
        except (ValueError,AssertionError) as e:skipped[name]=str(e);continue
        out[name]={'sha256':hashlib.sha256(raw).hexdigest(),'parts':parts,'minVolumeRatio':ratio}
    data={'sourceZipSHA256':ZIP_SHA,'method':'connected component AABB LOD; bevels omitted; original GLBs unchanged','assets':out,'skipped':skipped}
    dst.write_text('-- Generated from verified original BR010 geometry. Native low-poly LOD, not imported MeshParts.\nreturn [==['+json.dumps(data,separators=(',',':'))+']==]\n')
    print('Usable',[(k,len(v['parts']),v['minVolumeRatio']) for k,v in out.items()]);print('Rejected',skipped)
if __name__=='__main__':
 parser=argparse.ArgumentParser();parser.add_argument('zip',type=Path);parser.add_argument('out',type=Path);a=parser.parse_args();build(a.zip,a.out)
