"""Exact horizontal/radial intersections; visible facing is NOT a regular grid."""
import pathlib,json,numpy as np,math,shutil
ROOT=pathlib.Path(__file__).resolve().parents[2];Q=ROOT/'artifacts/qa';P=ROOT/'docs/reviews/nihei-composition-20261015'
a=json.loads((Q/'composition-survey-detailed/atlas.json').read_text());tris=np.fromfile(Q/'composition-survey-detailed/wall.bin',dtype='<f4').reshape(-1,3,3).astype(float);center=np.array(a['center']);rings=[]
raw=np.fromfile(Q/'composition-survey-detailed/protected.bin',dtype='<f4').reshape(-1,3)
for item in a['inventory']:
 if item['path'].startswith('RitualBreakoff/Fracture_') and 'Collision' not in item['path']:
  start=item['offset']//12;tris=np.concatenate([tris,raw[start:start+item['vertices']].reshape(-1,3,3)])
for depth in range(0,311,5):
 y=-max(.51,min(309.9999,depth));ds=tris[:,:,1]-y;t=tris[(ds.min(1)<=0)&(ds.max(1)>=0)];segments=[]
 for tri in t:
  points=[]
  for i,j in [(0,1),(1,2),(2,0)]:
   d0=tri[i,1]-y;d1=tri[j,1]-y
   if d0*d1<0:points.append(tri[i]+(tri[j]-tri[i])*d0/(d0-d1))
   elif abs(d0)<1e-8:points.append(tri[i])
  if len(points)>1 and np.linalg.norm(points[0]-points[1])>1e-8:segments.append([points[0],points[1]])
 seg=np.array(segments)[:,:,[0,2]]-center[[0,2]];u=seg[:,0];v=seg[:,1]-u;points=[]
 def cross(x,z):return x[...,0]*z[...,1]-x[...,1]*z[...,0]
 for col in range(160):
  angle=col*2*math.pi/160;r=np.array([math.sin(angle),-math.cos(angle)]);den=cross(r,v);valid=np.abs(den)>1e-9
  dist=np.divide(cross(u,v),den,out=np.full(len(den),np.inf),where=valid);param=np.divide(cross(u,r),den,out=np.full(len(den),np.inf),where=valid)
  # Float32 shared-edge rounding can leave u=1.000005 at exact azimuth seams.
  # This is a drawing reconstruction tolerance, not a changed safety-test tolerance.
  hits=dist[(dist>0)&(param>=-1e-4)&(param<=1+1e-4)];assert len(hits),(depth,col)
  p=center+np.array([r[0]*hits.min(),y,r[1]*hits.min()]);points.append(p.tolist())
 rings.append({'depth':depth,'sample_y':y,'points':points})
a['wall_rings']=rings;a['ring_method']='Fresh actual visible facing plus intact ritual panel horizontal cuts then radial ray intersection. No visible-mesh regular-grid assumption. Top contour is at -0.51 m below entrance clipping, not exact rim; bottom cut 0.1 mm above mesh end.'
if not (P/'invalid-survey-grid-indexed.json').exists():
 (P/'invalid-survey-grid-indexed.json').write_bytes((Q/'composition-survey/atlas.json').read_bytes())
(Q/'composition-survey/atlas.json').write_text(json.dumps(a,indent=2))
print('Repaired',len(rings),'rings;',len(rings)*160,'exact section ray intersections')
