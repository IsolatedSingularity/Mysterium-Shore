"""Conservative actual-mesh broadphase: zero overlaps proves separated swept boxes.
A nonzero count is unresolved/conflicting, never a safety pass.
"""
from pathlib import Path
import json,sys
import numpy as np
p=Path(sys.argv[1]);g=json.loads((p/'geometry.json').read_text());data=json.loads((p/'comparison.json').read_text())
raw=np.fromfile(p/'protected.bin',dtype='<f4').reshape(-1,3)
tri=raw.reshape(-1,3,3);lo=tri.min(axis=1);hi=tri.max(axis=1)
old=np.fromfile(p/'wall-before.bin',dtype='<f4').reshape(-1,3,3)
route=np.array(g['route']);results=[]
for site in data['sites']:
 new=np.fromfile(p/(site['id']+'-wall.bin'),dtype='<f4').reshape(-1,3,3)
 changed=np.any(abs(new-old)>0.001,axis=(1,2));sweep=np.concatenate([old[changed],new[changed]],axis=1)
 sl=sweep.min(axis=1);sh=sweep.max(axis=1)
 mask=np.zeros(len(tri),dtype=bool)
 for a,b in zip(sl,sh): mask|=np.all(hi>=a-0.001,axis=1)&np.all(lo<=b+0.001,axis=1)
 owners=[]
 for entry in g['inventory']:
  k=entry['offset']//36;n=entry['vertices']//3;count=int(mask[k:k+n].sum())
  if count:owners.append({'owner':entry['path'],'triangles':count})
 contacts=[]
 for i,s in enumerate(g['bearings']):
  for name in ['upper','lower']:
   pt=np.array(s[name]);touch=np.any(np.all(pt>=sl-0.5,axis=1)&np.all(pt<=sh+0.5,axis=1))
   if touch:contacts.append({'station':i,'contact':name,'point':s[name]})
 assembly=np.fromfile(p/(site['id']+'-assembly.bin'),dtype='<f4').reshape(-1,3)
 # OBB in authored local frame, expanded by existing 2.5 m route safety margin.
 yaw=site['yaw'];c=np.cos(yaw);s=np.sin(yaw);basis=np.array([[c,0,s],[0,1,0],[-s,0,c]])
 local=(assembly-site['origin'])@basis;rp=(route+np.array([0,1,0])-site['origin'])@basis
 overlaps=np.where(np.all(rp>=local.min(axis=0)-2.5,axis=1)&np.all(rp<=local.max(axis=0)+2.5,axis=1))[0].tolist()
 protected_local=(raw-site['origin'])@basis
 protected_local_tri=protected_local.reshape(-1,3,3)
 assembly_overlap=np.all(protected_local_tri.max(axis=1)>=local.min(axis=0)-0.001,axis=1)&np.all(protected_local_tri.min(axis=1)<=local.max(axis=0)+0.001,axis=1)
 def nearest(at, faces):
  direction=np.array([at[0],0,at[2]-196.]);direction/=np.linalg.norm(direction);origin=at-direction*20
  e1=faces[:,1]-faces[:,0];e2=faces[:,2]-faces[:,0];h=np.cross(np.broadcast_to(direction,e2.shape),e2);det=(e1*h).sum(axis=1)
  inv=np.divide(1.,det,out=np.zeros_like(det),where=abs(det)>1e-10)
  delta=origin-faces[:,0];u=inv*(delta*h).sum(axis=1);q=np.cross(delta,e1);v=inv*(q*direction).sum(axis=1);t=inv*(e2*q).sum(axis=1)
  valid=(abs(det)>1e-10)&(u>=-1e-6)&(v>=-1e-6)&(u+v<=1+1e-6)&(t>=0)&(t<=100)
  return origin+direction*t[valid].min() if valid.any() else None
 collars=next(e for e in g['inventory'] if e['path']=='DescentRoute/ConcreteCollars')
 collar_faces=tri[collars['offset']//36:(collars['offset']//36)+collars['vertices']//3]
 old_surface=np.concatenate([old,collar_faces]);new_surface=np.concatenate([new,collar_faces]);displaced=[];max_reference_error=0.
 for i,station in enumerate(g['bearings']):
  for label in ['upper','lower']:
   at=np.array(station[label]);a=nearest(at,old_surface);b=nearest(at,new_surface)
   if a is not None:max_reference_error=max(max_reference_error,float(np.linalg.norm(a-at)))
   if a is None or b is None or np.linalg.norm(a-b)>0.002:displaced.append({'station':i,'contact':label,'original':station[label],'before_hit':a.tolist() if a is not None else None,'after_hit':b.tolist() if b is not None else None,'displacement_m':float(np.linalg.norm(a-b)) if a is not None and b is not None else None})
 result={'protected_triangle_AABB_overlaps_gallery_OBB':int(assembly_overlap.sum()),'bearing_rays':484,'max_reference_bearing_ray_error_m':max_reference_error,'displaced_bearing_hits':displaced,'id':site['id'],'changed_wall_triangles':int(changed.sum()),'protected_swept_AABB_overlap_triangles':int(mask.sum()),'owners':owners,'bearing_contacts_in_sweep_boxes_with_0_5m_margin':contacts,'assembly_route_obb_overlaps_2_5m_margin':overlaps,'assembly_local_bounds':[local.min(axis=0).tolist(),local.max(axis=0).tolist()]}
 results.append(result);print(site['id'], 'sweep broadphase',int(mask.sum()),'assembly broadphase',int(assembly_overlap.sum()),'displaced bearings',len(displaced),'route margin',len(overlaps))
(p/'clearance.json').write_text(json.dumps(results,indent=2))
