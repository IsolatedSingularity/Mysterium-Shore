"""Temporary spatial masses from surveyed shaft, never production assets."""
import json,math,pathlib
import numpy as np
ROOT=pathlib.Path(__file__).resolve().parents[2]
P=ROOT/'docs/reviews/nihei-composition-20261015'
atlas=json.loads((ROOT/'artifacts/qa/composition-survey/atlas.json').read_text())
C=np.array(atlas['center']); concepts={}
def radial(a):return np.array([math.sin(a),0,-math.cos(a)])
def wall(a,d):
 rings=atlas['wall_rings'];row=d/5;lo=min(61,int(row));hi=min(61,lo+1)
 col=(a%(2*math.pi))*160/(2*math.pi);i=int(col);j=(i+1)%160;u=col-i
 def point(r):return np.array(rings[r]['points'][i])*(1-u)+np.array(rings[r]['points'][j])*u
 return point(lo)*(1-(row-lo))+point(hi)*(row-lo)
def at(a,d,inset):return wall(a,d)-radial(a)*inset
parts=[]
def box(name,p,size,yaw=0,color='8b9999',role='civil'):
 parts.append(dict(id=name,kind='box',at=list(map(float,p)),size=list(map(float,size)),yaw=yaw,color=color,role=role))
def pipe(name,a,b,r,color='617d79',role='pressure'):
 parts.append(dict(id=name,kind='pipe',a=list(map(float,a)),b=list(map(float,b)),radius=r,color=color,role=role))
def beam(name,a,b,w,h,color='8b9999',role='civil'):
 # Horizontal beams use the exact box orientation; inclined support mass uses cylinder proxy.
 a=np.array(a);b=np.array(b);v=b-a
 if abs(v[1])<.001:box(name,(a+b)/2,[w,h,np.linalg.norm(v)],math.atan2(v[0],v[2]),color,role)
 else:pipe(name,a,b,w/2,color,role)
def rail(name,a,b):
 a=np.array(a);b=np.array(b)
 beam(name+'top',a+[0,1.05,0],b+[0,1.05,0],.065,.065,'b9a27d','human_scale')
 for i in range(math.ceil(np.linalg.norm(b-a)/2)+1):
  q=a+(b-a)*i/math.ceil(np.linalg.norm(b-a)/2)
  pipe(name+'post'+str(i),q,q+[0,1.05,0],.045,'b9a27d','human_scale')
# A: later-east location, architectural depth brought INTO existing shaft. No excavation.
a=1.1;origin=C+radial(a)*62+np.array([0,-88,0]);tangent=np.array([math.cos(a),0,math.sin(a)])
def local(x,y,z):return origin+tangent*x+np.array([0,y,0])-radial(a)*z
for x,width in [(6,4),(18,3)]:
 box('A_wall_'+str(x),local(x,17,-12),[width,34,24],-a)
# Single bounded correction: open the north side rather than screen the chamber.
for z in [-2,-22]:box('A_north_pier_'+str(z),local(-17,17,z),[4,34,4],-a)
box('A_north_lintel',local(-17,32.5,-12),[4,3,24],-a)
box('A_main_roof',local(-5.5,33,-12),[27,3,24],-a)
box('A_main_sill',local(-5.5,0,-12),[27,3,24],-a)
box('A_small_roof',local(12,23,-16),[10,2,16],-a)
box('A_small_floor',local(12,8,-16),[10,2,16],-a)
# Back wall remains the surveyed rock, interrupted by retained pressure rack.
for x in [-14,3,17]:
 front=local(x,-1,-3);back=local(x,-4,-30)
 beam('A_embedded_corbel_'+str(x),front,back,5,8,role='rock_bearing')
box('A_machine_seat',local(-5,3,-13),[9,4,12],-a)
pipe('A_machine_proxy',local(-5,8,-7),local(-5,8,-20),4.2)
pipe('A_inlet_from_existing_penstock',atlas['main_line_junctions']['80'],local(-5,8,-20),1.7)
pipe('A_outlet_to_existing_lower_line',local(-5,8,-7),atlas['main_line_junctions']['89'],1.5)
# Lifting runways and 1 m rails are scale/space reservations, not authored crane artwork.
for x in [-12,2]:beam('A_runway_'+str(x),local(x,27,-2),local(x,27,-23),.6,1.2,'b9a27d','lifting')
beam('A_lifting_bridge',local(-12,27,-14),local(2,27,-14),1.2,1.2,'b9a27d','lifting')
rail('A_edge_',local(-14,1.6,0),local(3,1.6,0))
rail('A_service_',local(9,9,-8),local(16,9,-8))
concepts['A']={'name':'East twin chamber / inward-built C-side alternative','parts':parts,'excavation':'NONE. Outer historical C recess is not reproduced. 24 m deep chamber built inside surveyed wall; embedded corbel ends are deliberate rock interfaces.','controls':{'azimuth':1.1,'front_radius':62,'floor':-88,'main_height':34,'main_opening_width':19,'side_opening_width':8,'depth':24},'load_path':'roof/runway -> side webs -> deep radial corbels -> existing rock. Existing pressure bay 01 -> inlet -> seated machine -> lower main line.'}
# B: topological shaft spine, continuous battered piers, unequal open terraces.
parts=[]
for a,width in [(1.48,7.5),(1.98,3.5)]:
 for j,d in enumerate(range(10,114,4)):
  beam('B_spine_%.2f_%02d'%(a,j),at(a,d,24),at(a,min(d+4,118),24),width,width)
 for d in [14,39,61,88,113]:
  beam('B_rock_tie_%.2f_%d'%(a,d),at(a,d,24),wall(a,d)+radial(a)*1.0,3.2,4,role='rock_bearing')
  beam('B_corbel_%.2f_%d'%(a,d),at(a,d,24),wall(a,d+6)+radial(a)*1,3.6,4,role='rock_bearing')
# Slabs curve around existing wall, so the route can remain outside and behind them.
for name,d,a0,a1 in [('main_floor',89,1.43,1.99),('main_crown',54,1.43,1.99),('upper_service_floor',39,1.70,2.09),('upper_service_crown',25,1.70,2.09),('lower_manifold',111,1.17,1.99)]:
 for j in range(8):
  aa=a0+(a1-a0)*j/8;bb=a0+(a1-a0)*(j+1)/8
  pa=at(aa,d,15);pb=at(bb,d,15)
  beam('B_'+name+str(j),pa,pb,22,2.8)
  if 'floor' in name:rail('B_'+name+'rail'+str(j),at(aa,d-1.4,26),at(bb,d-1.4,26))
for a in [1.56,1.89]:
 beam('B_lifting_rail'+str(a),at(a,60,9),at(a,60,26),.65,1.2,'b9a27d','lifting')
beam('B_lifting_bridge',at(1.56,60,18),at(1.89,60,18),1.2,1.5,'b9a27d','lifting')
box('B_valve_seat',at(1.68,86,19),[10,5,13],-1.68)
pipe('B_valve_proxy',at(1.68,80,13),at(1.68,80,25),5.2)
# The branch is short at shaft scale and physically seated on the 70 m tie.
for name,d,inset,ra in [('feed',68,19,1.7),('drain',108,18,1.5)]:
 for j in range(10):
  aa=1.162+(1.68-1.162)*j/10;bb=1.162+(1.68-1.162)*(j+1)/10
  pipe('B_'+name+str(j),at(aa,d,inset),at(bb,d,inset),ra)
  if j%3==0:beam('B_'+name+'saddle'+str(j),at(aa,d+2,inset),wall(aa,d+5)+radial(aa),2.4,3,role='rock_bearing')
 pipe('B_'+name+'existing_junction',atlas['main_line_junctions'][str(d)],at(1.162,d,inset),ra)
pipe('B_feed_drop',at(1.68,68,19),at(1.68,80,19),1.7)
pipe('B_drain_drop',at(1.68,80,19),at(1.68,108,18),1.5)
concepts['B']={'name':'Shaft-integrated pressure buttress / open stacked courts','parts':parts,'excavation':'NONE. Open courts occupy existing shaft volume. Backing is actual untouched rock. Protected helix stays outside/behind civil spine.','controls':{'spine_azimuth':1.48,'secondary_web_azimuth':1.98,'wall_inset':24,'main_court_depths':[54,89],'upper_court_depths':[25,39],'lower_sill_depth':111},'load_path':'continuous battered spine + secondary web -> deep wall ties; stepped open courts share those webs. Existing bay 01 -> circumferential branch -> seated valve -> lower manifold. Protected stairs remain independent human-scale reference.'}
(P/'concepts.json').write_text(json.dumps(concepts,indent=2)+'\n')
print({k:len(v['parts']) for k,v in concepts.items()})
