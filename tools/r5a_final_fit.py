"""Exact exported brain vs actual Godot terrain triangles, vectorized offline.
No geometry changes, rounded proxies or relaxed contact tolerance.
"""
import json,struct,hashlib
from pathlib import Path
import numpy as np
R=Path(__file__).resolve().parents[1]
source=R/'artifacts/r5a-final/terrain-fit-input.json'
site=json.loads(source.read_text());basis=np.array(site['basis_columns']).T
data=(R/'assets/models/organs/brain.glb').read_bytes();size=struct.unpack_from('<I',data,12)[0]
g=json.loads(data[20:20+size]);binary=data[28+size:]
def accessor(i):
 a=g['accessors'][i];n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
 dtype={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']]
 result=np.zeros((a['count'],n),dtype=dtype)
 if 'bufferView' in a:
  v=g['bufferViews'][a['bufferView']];start=v.get('byteOffset',0)+a.get('byteOffset',0)
  result=np.ndarray((a['count'],n),dtype=dtype,buffer=binary,offset=start,strides=(v.get('byteStride',np.dtype(dtype).itemsize*n),np.dtype(dtype).itemsize)).copy()
 if 'sparse' in a:
  s=a['sparse'];iv=s['indices'];vv=s['values'];it={5125:'<u4',5123:'<u2',5121:'u1'}[iv['componentType']]
  ids=np.frombuffer(binary,dtype=it,count=s['count'],offset=g['bufferViews'][iv['bufferView']].get('byteOffset',0)+iv.get('byteOffset',0))
  values=np.frombuffer(binary,dtype=dtype,count=s['count']*n,offset=g['bufferViews'][vv['bufferView']].get('byteOffset',0)+vv.get('byteOffset',0)).reshape(-1,n)
  result[ids]=values
 return result.astype(float)
p=g['meshes'][0]['primitives'][0];points=accessor(p['attributes']['POSITION'])
variants=[points]+[points+accessor(t['POSITION'])*weight for weight in [1.0,.5] for t in p.get('targets',[])]
triangles=np.unique(np.array(site['triangles']),axis=0)
samples=[]
for variant in variants:
 world=variant@basis.T;world[:,0]+=-11;world[:,2]+=28
 heights=np.full(len(world),np.nan)
 for tri in triangles:
  a,b,c=tri;ab=(b-a)[[0,2]];ac=(c-a)[[0,2]];det=ab[0]*ac[1]-ab[1]*ac[0]
  if abs(det)<1e-5:continue
  low=tri[:,[0,2]].min(axis=0);high=tri[:,[0,2]].max(axis=0)
  select=np.flatnonzero((world[:,0]>=low[0]-1e-5)&(world[:,0]<=high[0]+1e-5)&(world[:,2]>=low[1]-1e-5)&(world[:,2]<=high[1]+1e-5)&np.isnan(heights))
  d=world[select][:,[0,2]]-a[[0,2]]
  u=(d[:,0]*ac[1]-d[:,1]*ac[0])/det;v=(ab[0]*d[:,1]-ab[1]*d[:,0])/det
  inside=(u>=-1e-4)&(v>=-1e-4)&(u+v<=1.0001)
  heights[select[inside]]=a[1]+(b[1]-a[1])*u[inside]+(c[1]-a[1])*v[inside]
 assert np.isfinite(heights).all(),'Unsampled terrain vertices'
 samples.append((world,heights))
anchor=max(float((h-w[:,1]).max()) for w,h in samples)+.004
records=[]
for world,heights in samples:
 world[:,1]+=anchor;gap=world[:,1]-heights;i=int(gap.argmin())
 records.append({'vertices':len(world),'minimum_gap_m':float(gap.min()),'lowest_y':float(world[:,1].min()),'contact':world[i].tolist(),'bottom_10mm_vertices':int((gap<.010).sum()),'bounds_min':world.min(axis=0).tolist(),'bounds_max':world.max(axis=0).tolist()})
report={'brain_sha256':hashlib.sha256(data).hexdigest(),'terrain_input_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'basis_columns':site['basis_columns'],'anchor':[-11,anchor,28],'orientation_degrees':[-12,0,-24],'rest_and_max_morphs':records,'method':'Actual terrain triangles; all exported vertices in rest and each half/maximum morph. Only one morph active. No solver or mesh scan in gameplay.'}
(R/'artifacts/r5a-final/brain-contact-fit.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
