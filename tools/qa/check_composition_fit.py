"""Conservative spatial diagnostics, not structural certification or art acceptance."""
import json,pathlib,math
import numpy as np
ROOT=pathlib.Path(__file__).resolve().parents[2];P=ROOT/'docs/reviews/nihei-composition-20261015'
atlas=json.loads((ROOT/'artifacts/qa/composition-survey/atlas.json').read_text())
concepts=json.loads((P/'concepts.json').read_text());route=np.array(atlas['route'])+np.array([0,1,0])
raw=np.fromfile(ROOT/'artifacts/qa/composition-survey/protected.bin',dtype='<f4').reshape(-1,3)
results={}
def shape(p):
 if p['kind']=='box':
  a=p.get('yaw',0);cs=math.cos(a);sn=math.sin(a)
  return np.array(p['at']),np.array([[cs,0,sn],[0,1,0],[-sn,0,cs]]),np.array(p['size'])/2
 a=np.array(p['a']);b=np.array(p['b']);y=(b-a)/np.linalg.norm(b-a);x=np.cross(y,[0,1,0]) if abs(y[1])<.98 else np.array([1,0,0]);x=x/np.linalg.norm(x)
 return (a+b)/2,np.column_stack([x,y,np.cross(x,y)]),np.array([p['radius'],np.linalg.norm(b-a)/2,p['radius']])
def tri_box_overlap(v,h):
 # Separating-axis test, triangle vs enclosing OBB. For cylinders the box is conservative.
 lo=v.min(axis=1);hi=v.max(axis=1);sel=np.all(lo<=h,axis=1)&np.all(hi>=-h,axis=1);t=v[sel]
 if not len(t):return 0
 e=[t[:,1]-t[:,0],t[:,2]-t[:,1],t[:,0]-t[:,2]]
 axes=[np.cross(e[0],e[1])]+[np.cross(edge,axis) for edge in e for axis in np.eye(3)]
 alive=np.ones(len(t),bool)
 for ax in axes:
  proj=np.einsum('nij,nj->ni',t,ax);rad=np.abs(ax)@h
  alive&=(proj.min(axis=1)<=rad+1e-5)&(proj.max(axis=1)>=-rad-1e-5)
 return int(alive.sum())
for key,concept in concepts.items():
 records=[]
 for p in concept['parts']:
  c,b,h=shape(p);local=(route-c)@b
  close=np.where(np.all(np.abs(local)<h+np.array([2.5,2.5,2.5]),axis=1))[0].tolist()
  overlaps=[]
  for item in atlas['inventory']:
   start=item['offset']//12;v=(raw[start:start+item['vertices']]-c)@b
   if np.any(v.min(axis=0)>h) or np.any(v.max(axis=0)<-h):continue
   n=tri_box_overlap(v.reshape(-1,3,3),h)
   if n:overlaps.append({'owner':item['path'],'triangles_in_enclosing_box':n})
  if close or overlaps:records.append({'part':p['id'],'role':p['role'],'route_indices_in_2_5m_expanded_OBB':close,'protected_overlaps':overlaps})
 results[key]={'parts':len(concept['parts']),'conflicts':records,'disclaimer':'Exact triangle versus enclosing oriented-box SAT. Cylinders conservatively enclosed. Route is 2.5 m expanded OBB test, not capsule collision. New parts have no physics. Embedded rock-bearing ends intentionally enter rock; excavation untouched.'}
(P/'fit-checks.json').write_text(json.dumps(results,indent=2))
print({k:{'parts':r['parts'],'flagged_parts':len(r['conflicts']),'route_flagged':sum(bool(c['route_indices_in_2_5m_expanded_OBB']) for c in r['conflicts']),'protected_flagged':sum(bool(c['protected_overlaps']) for c in r['conflicts'])} for k,r in results.items()})
