"""Scaled survey drawings and unretouched comparison sheets for the design gate."""
import json,pathlib,math,shutil,re,hashlib
import numpy as np
from PIL import Image,ImageDraw,ImageFont
ROOT=pathlib.Path(__file__).resolve().parents[2];P=ROOT/'docs/reviews/nihei-composition-20261015';QA=ROOT/'artifacts/qa'
atlas=json.loads((QA/'composition-survey/atlas.json').read_text());concepts=json.loads((P/'concepts.json').read_text());fit=json.loads((P/'fit-checks.json').read_text())
FONT='C:/Windows/Fonts/segoeui.ttf';BOLD='C:/Windows/Fonts/segoeuib.ttf'
def font(n=18,bold=False):return ImageFont.truetype(BOLD if bold else FONT,n)
def canvas(w,h,title,subtitle):
 im=Image.new('RGB',(w,h),'#111a21');d=ImageDraw.Draw(im);d.text((28,22),title,font=font(27,True),fill='#e6e8e6');d.text((28,65),subtitle,font=font(17),fill='#abbcc4');return im,d
def basis(p):
 if p['kind']=='box':
  y=p.get('yaw',0);c=math.cos(y);s=math.sin(y);return np.array(p['at']),np.array([[c,0,s],[0,1,0],[-s,0,c]]),np.array(p['size'])/2
 a=np.array(p['a']);b=np.array(p['b']);y=(b-a)/np.linalg.norm(b-a);x=np.cross(y,[0,1,0]) if abs(y[1])<.98 else np.array([1,0,0]);x=x/np.linalg.norm(x)
 return (a+b)/2,np.column_stack([x,y,np.cross(x,y)]),np.array([p['radius'],np.linalg.norm(b-a)/2,p['radius']])
def vertices(p):
 c,b,h=basis(p);corners=np.array([[x,y,z] for x in [-1,1] for y in [-1,1] for z in [-1,1]])*h
 return corners@b.T+c
EDGES=[(i,j) for i in range(8) for j in range(i+1,8) if bin(i^j).count('1')==1]
TRIS=np.array([[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]])
def cut(tris,n,value):
 dist=tris@n-value;mask=(dist.min(1)<=0)&(dist.max(1)>=0);tris=tris[mask];dist=dist[mask];result=[]
 for t,ds in zip(tris,dist):
  pts=[]
  for a,b in [(0,1),(1,2),(2,0)]:
   if ds[a]*ds[b]<0:pts.append(t[a]+(t[b]-t[a])*ds[a]/(ds[a]-ds[b]))
   elif abs(ds[a])<1e-5:pts.append(t[a])
  if len(pts)>=2:result.append((pts[0],pts[1]))
 return result
wall=np.fromfile(QA/'composition-survey/wall.bin',dtype='<f4').reshape(-1,3,3)
protected=np.fromfile(QA/'composition-survey/protected.bin',dtype='<f4').reshape(-1,3)
for item in atlas['inventory']:
 if item['path'].startswith('RitualBreakoff/Fracture_'):
  start=item['offset']//12;wall=np.concatenate([wall,protected[start:start+item['vertices']].reshape(-1,3,3)])
route=np.array(atlas['route']);center=np.array(atlas['center'])
def plan():
 im,d=canvas(1440,1000,'R3 SITE ATLAS | horizontal cut at depth 80 m','DIAGNOSTIC DRAWING. All dimensions in metres. Equal X/Z scale; native gameplay is shown separately.')
 for k,(key,concept) in enumerate(concepts.items()):
  ox=360+720*k;oy=450;scale=2.65
  def xy(p):return (ox+p[0]*scale,oy+(p[2]-196)*scale)
  d.text((36+k*720,115),key+' | '+concept['name'].split(' / ')[0],font=font(21,True),fill='#d8dfdc')
  for x in range(-100,101,20):
   d.line([(ox+x*scale,oy-110*scale),(ox+x*scale,oy+110*scale)],fill='#24333d');d.text((ox+x*scale-10,oy+111*scale),str(x),font=font(12),fill='#82939d')
  for z in range(-100,101,20):d.line([(ox-110*scale,oy+z*scale),(ox+110*scale,oy+z*scale)],fill='#24333d')
  for r in [atlas['wall_rings'][0],atlas['wall_rings'][16]]:
   points=[xy(p) for p in r['points']];d.line(points+[points[0]],fill='#9aaab1' if r['depth']==80 else '#495963',width=2)
  d.line([xy(p) for p in route],fill='#465d6d',width=2)
  for m in atlas['mounts']:
   if 65<=m['depth']<=90:d.line([xy(m['wall']),xy(m['end'])],fill='#735e41')
  for p in concept['parts']:
   if p['role']=='human_scale':continue
   verts=vertices(p);flag=any(c['part']==p['id'] for c in fit[key]['conflicts'])
   for a,b in cut(verts[TRIS],np.array([0,1,0]),-80):d.line([xy(a),xy(b)],fill='#ef7867' if flag else '#7bd0c6',width=2)
  # Preserved bay 01 pressure line, using the source inset and surveyed radial wall.
  line=np.array(atlas['main_line_junctions']['80'])
  x,y=xy(line);d.ellipse((x-6,y-6,x+6,y+6),outline='#e7b86d',width=3)
  for t in [.37,.585,.75,.78,.81,.94]:
   p=route[round(t*640)+1];x,y=xy(p);d.ellipse((x-4,y-4,x+4,y+4),fill='#c4d5f3');d.text((x+6,y-17),str(t),font=font(14),fill='#d5e5fc')
  d.text((ox-135,oy-22),'PRESERVED CENTRAL VOID',font=font(15,True),fill='#77929e')
  x=40+k*720;d.line([(x,830),(x+20*scale,830)],fill='white',width=3);d.text((x,840),'20 m',font=font(15),fill='white')
  d.text((x,887),'Grey: wall at -80 / -0.51 m. Blue: route at all depths.',font=font(16),fill='#abbcc4')
  d.text((x,915),'Teal: concept cut. Ochre: existing mounts / primary pipe.',font=font(16),fill='#abbcc4')
  d.text((x,943),'Red: flagged proposal envelope. Not a gameplay or safety PASS.',font=font(16),fill='#ef9384')
 im.save(P/'plan.png')
def section_sheet():
 im,d=canvas(1560,1250,'R3 SITE ATLAS | measured vertical sections','DIAGNOSTIC DRAWING. True metric scale per panel. Proposed parts use enclosing section envelopes.')
 configs=[('A radial / azimuth 1.10',1.1,'A',0,0),('B radial / azimuth 1.70',1.7,'B',1,0),('North-south shaft section / X=0',0,None,0,1),('B longitudinal tangent / radial offset 70 m',1.7,'B',1,1)]
 for title,a,key,col,row in configs:
  ox=385+780*col;oy=175+530*row;scale=2.5
  radial=np.array([math.sin(a),0,-math.cos(a)]);tan=np.array([math.cos(a),0,math.sin(a)])
  tangent_cut=row==1 and col==1;n=radial if tangent_cut else tan;val=float(n@center)+(70 if tangent_cut else 0);horizontal=tan if tangent_cut else radial
  def xy(p):return (ox+float((p-center)@horizontal)*scale,oy-float(p[1])*scale)
  d.text((30+780*col,oy-50),title,font=font(20,True),fill='#d9e2e3')
  for depth in range(0,131,20):
   y=oy+depth*scale;d.line([(ox-310,y),(ox+310,y)],fill='#283740');d.text((ox-350,y-10),str(depth),font=font(14),fill='#9bb0ba')
  for x in range(-120,121,20):d.line([(ox+x*scale,oy),(ox+x*scale,oy+130*scale)],fill='#22323b')
  for lo,hi in [(4,9.5),(46,51.5),(94,99.5)]:
   d.rectangle((ox-310,oy+lo*scale,ox+310,oy+hi*scale),fill='#31302b')
  for u,v in cut(wall,n,val):
   if min(u[1],v[1])>=-135:d.line([xy(u),xy(v)],fill='#aab9bd',width=2)
  # Full route projection is shown faintly; crossing markers identify the section corridor.
  d.line([xy(p) for p in route],fill='#43576b',width=1)
  for p in route:
   if abs(p@n-val)<2.5:
    x,y=xy(p);d.ellipse((x-2,y-2,x+2,y+2),fill='#b4d4ff')
  if key:
   flags={c['part'] for c in fit[key]['conflicts']}
   for p in concepts[key]['parts']:
    if p['role']=='human_scale':continue
    for u,v in cut(vertices(p)[TRIS],n,val):d.line([xy(u),xy(v)],fill='#ed8170' if p['id'] in flags else '#73cbc1',width=3)
  level=atlas['water_level'];d.line([(ox-240,oy-level*scale),(ox+240,oy-level*scale)],fill='#b74d60',width=2)
  d.text((ox-230,oy-level*scale+6),'Rest water '+str(level)+' m',font=font(13),fill='#e08b98')
  d.line([(ox-310,oy+370),(ox-260,oy+370)],fill='white',width=3);d.text((ox-250,oy+359),'20 m; depths below rim',font=font(14),fill='#aabac4')
 d.text((35,1165),'Collar bands: 4-9.5, 46-51.5, 94-99.5 m. Faint blue is an out-of-plane route projection, not a section cut.',font=font(18),fill='#c0cbd0')
 d.text((35,1197),'Red highlights include true protected-geometry conflicts AND conservative cylinder envelopes; water contact alone is not seal failure.',font=font(17),fill='#ec9b8d')
 im.save(P/'sections.png')
def axon():
 im,d=canvas(1500,1020,'R3 SITE ATLAS | connected structure and support','DIAGNOSTIC AXONOMETRIC. Same metre scale on all axes. Existing walls kept as wire contours; no atmospheric changes implied.')
 for col,key in enumerate(['A','B']):
  ox=375+750*col;oy=400;s=2.8
  def xy(p):
   x,y,z=np.array(p)-center;return (ox+s*(.8*x-.6*z),oy+s*(.28*x+.38*z-.88*y))
  for r in atlas['wall_rings'][:25:3]:d.line([xy(p) for p in r['points']+[r['points'][0]]],fill='#334650')
  d.line([xy(p) for p in route],fill='#8ba5bd',width=2)
  for m in atlas['mounts']:
   if .8<m['angle']<2.2:d.line([xy(m['wall']),xy(m['end'])],fill='#7b6646')
  flags={c['part'] for c in fit[key]['conflicts']}
  for p in concepts[key]['parts']:
   if p['role']=='human_scale':continue
   v=vertices(p)
   for i,j in EDGES:d.line([xy(v[i]),xy(v[j])],fill='#df8170' if p['id'] in flags else '#73c5bd',width=1)
  d.text((35+col*750,120),key+' | '+concepts[key]['name'].split(' / ')[0],font=font(23,True),fill='#dde6e5')
  d.text((35+col*750,900),'Teal: civil/pressure proxy bounds. Blue: protected helix.',font=font(17),fill='#bdcdd3')
  d.text((35+col*750,930),'Ochre: existing rock mounts. Red: flagged proposed members.',font=font(17),fill='#d3bca1')
 im.save(P/'axonometric.png')
def sheets():
 dirs={'Existing':QA/'composition-baseline','Rejected C':QA/'composition-C','A BLOCKOUT':QA/'composition-A-protocol-final','B BLOCKOUT':QA/'composition-B-protocol-final'}
 views=['01-shaft-rim','02-r3-landing','03-lower-stair','04-cross-shaft','approach-0.750','approach-0.780','approach-0.810','approach-0.840','forward-0.370','forward-0.585','forward-0.750','forward-0.780','forward-0.810','forward-0.940','forward-0.985','return-0.585','return-0.810','return-0.940']
 for name,folder in dirs.items():
  dst=P/'native'/name.replace(' ','-');dst.mkdir(parents=True,exist_ok=True)
  for f in folder.glob('*.png'):shutil.copy2(f,dst/f.name)
  for f in ['manifest.json','preservation.json']:shutil.copy2(folder/f,dst/f)
 for title,selected in [('fixed',views[:4]),('approach',views[4:8]),('ordinary',views[10:15]),('return',views[15:])]:
  im=Image.new('RGB',(1920,len(selected)*305),'#101b22');d=ImageDraw.Draw(im)
  for row,v in enumerate(selected):
   for col,(name,folder) in enumerate(dirs.items()):
    im.paste(Image.open(folder/(v+'.png')),(col*480,row*305+35));d.text((col*480+8,row*305+8),name+' | '+v,font=font(15),fill='white')
  im.save(P/(title+'-comparison.png'))
 # Compact user-facing primary pair, no resampling of the 480x270 source frames.
 im=Image.new('RGB',(960,610),'#111c22');d=ImageDraw.Draw(im)
 for col,name in enumerate(['A BLOCKOUT','B BLOCKOUT']):
  for row,v in enumerate(['approach-0.810','forward-0.810']):
   im.paste(Image.open(dirs[name]/(v+'.png')),(col*480,row*305+35));d.text((col*480+8,row*305+8),name+' | '+('fixed .81' if row==0 else 'ordinary forward .81'),font=font(16),fill='white')
 im.save(P/'decision-pair.png')
 manifests={k:json.loads((v/'manifest.json').read_text()) for k,v in dirs.items()}
 fields=['eye','origin','fov','near','far'];base=manifests['Existing']['frames']
 cameras={k:{'frames':len(v['frames']),'camera_differences':[{'view':a['file'],'fields':[f for f in fields if a[f]!=b[f]]} for a,b in zip(base,v['frames']) if any(a[f]!=b[f] for f in fields)]} for k,v in manifests.items()}
 (P/'camera-equivalence.json').write_text(json.dumps(cameras,indent=2))
 print('Cameras:',cameras)
def viewer():
 rings=[r for r in atlas['wall_rings'] if r['depth']<=125];data={'rings':rings,'route':atlas['route'],'mounts':atlas['mounts'],'bearings':atlas['bearings'],'pressure_lines':atlas['pressure_lines'],'terrain_edge':[p for p in atlas['terrain_edge'] if abs(p[0])<150],'parts':{k:[{'v':vertices(p).tolist(),'flag':any(c['part']==p['id'] for c in fit[k]['conflicts']),'role':p['role']} for p in c['parts'] if p['role']!='human_scale'] for k,c in concepts.items()}}
 (P/'atlas-data.json').write_text(json.dumps(data,separators=(',',':')))
 html='''<!doctype html><html><head><meta charset="utf-8"><title>R3 Nihei spatial study | HOLD</title><style>
 body{margin:0;background:#10191f;color:#d5e0e4;font:17px/1.55 system-ui}main{max-width:1500px;margin:auto;padding:30px}h1,h2{color:#fff}p{max-width:1100px}a{color:#8cceef}section{margin:38px 0;padding-top:15px;border-top:1px solid #354650}img{max-width:100%;height:auto}canvas{width:100%;height:620px;background:#14222b;border:1px solid #425765}label{margin-right:18px}.badge{background:#6b322b;padding:8px 15px}summary{cursor:pointer;color:#8cceef}video{width:49%;max-width:720px}table{border-collapse:collapse}td,th{border:1px solid #3c515d;padding:10px;text-align:left}</style></head><body><main>
 <span class="badge">TEMPORARY BLOCKOUTS | R3 ARTISTIC HOLD | R4 BLOCKED</span><h1>One shaft, two architectural organizations</h1>
 <p><b>Recommendation: B as a spatial direction only.</b> Its continuous support links elevations; A remains a room encountered from below. Neither is ready for production: A corbels overlap the lower collar envelope; B upper ties cross protected route/fracture geometry. These negative results remain visible. No further correction follows this study.</p>
 <p>The existing collector and all industrial service batches remain preserved in source. A/B hide only the unaccepted collector in this temporary harness. Cameras, FOV, fog, route, flood and renderer remain unchanged. Existing installation lights remain; the hidden collector also hides its own child practical lamps in A/B. Flat civil/pressure proxies are not proposed finished artwork.</p>
 <p><a href="README.md">Full findings and exact provenance</a> · <a href="fit-checks.json">Fit conflicts</a> · <a href="camera-equivalence.json">Camera comparison</a> · <a href="concepts.json">Editable study specification</a></p>
 <img src="decision-pair.png" alt="Native A and B fixed versus ordinary forward views">
 <section><h2>Measured 3D site atlas</h2><p>Rotate the actual wall contours, route, bearings and industrial mounts. Proposed bounds are teal; flagged members are red. This is a diagnostic wire model, not a game render. The orange lines show the 294 existing industrial mounts, not invented supports.</p>
 <label>Layout <select id="layout"><option>A</option><option selected>B</option><option>Existing</option></select></label><label>Azimuth <input id="az" type="range" min="-180" max="180" value="35"></label><label>Elevation <input id="el" type="range" min="10" max="85" value="35"></label><label><input id="contacts" type="checkbox">Bearing contacts</label><canvas id="atlas" width="1400" height="620"></canvas>
 <p>All axes share one metre scale. Only the upper 125 m are shown; the closed sump continues to 310 m. The 112 m protected descent wraps 1.35 turns.</p></section>
 <section><h2>Scaled plan and sections</h2><img src="plan.png"><img src="sections.png"><img src="axonometric.png"></section>
 <section><h2>Fixed views and the rejected collector</h2><p>Four columns: existing local collector runtime, recreated rejected C diagnostic, A, B. The C reproduction moves visible facing only, matching the historical diagnostic limitation. A/B never change excavation. Images retain native pixels; labels sit outside them.</p><img src="fixed-comparison.png"><img src="approach-comparison.png"></section>
 <section><h2>Ordinary tangent views and return</h2><p>The historical .75/.78/.81 views aim toward C and are not ordinary forward vision. These additional views use route heading and fixed pitch, identically for all alternatives.</p><img src="ordinary-comparison.png"><img src="return-comparison.png"></section>
 <section><h2>Continuous down and up</h2><p>Production movement input on the original route, starting near t=.735, turning near .85, then returning. No hero-targeting or scripted glance. Temporary blocks have no collision: a successful walk certifies neither their clearance nor a new traversable room. Both walks complete with identical position traces. Eye orientation differs in 6 A frames and 12 B frames; those pairs are non-comparable. The 18 fixed still cameras match exactly. No listening test.</p><video controls src="A-walk.mp4"></video><video controls src="B-walk.mp4"></video><p><a href="walk-camera-check.json">Trace and camera comparability</a></p></section>
 <section><h2>Reference-informed relationships, asset gap</h2><p>The <a href="https://www.nant-de-drance.ch/en/the-power-plant">Nant de Drance operator photographs</a> show continuous lifting runways and pressure shells on seats with human maintenance access. The <a href="https://www.axpo.com/ch/de/energy/generation-and-distribution/hydropower/limmern-pumped-storage-power-plant.html">Limmern cavern description</a> supports unequal connected equipment spaces. These inform the design, not a literal hydroelectric simulation or copied architecture. The research packet still lacks a verified complete monumental architecture kit and a finished bespoke pressure machine. No new asset has been admitted.</p></section>
 </main><script>const data=DATA;const edges=EDGES;const cv=document.querySelector('canvas'),ctx=cv.getContext('2d');function draw(){ctx.clearRect(0,0,1400,620);let az=+document.querySelector('#az').value*Math.PI/180,el=+document.querySelector('#el').value*Math.PI/180;function p(v){let x=v[0],y=v[1]+60,z=v[2]-196;let u=x*Math.cos(az)-z*Math.sin(az),w=x*Math.sin(az)+z*Math.cos(az);return[700+u*2.8,310+(w*Math.sin(el)-y*Math.cos(el))*2.8]}function line(a,b,c,width=1){let x=p(a),y=p(b);ctx.strokeStyle=c;ctx.lineWidth=width;ctx.beginPath();ctx.moveTo(...x);ctx.lineTo(...y);ctx.stroke()}data.rings.filter((r,i)=>i%2===0).forEach(r=>r.points.forEach((v,i)=>line(v,r.points[(i+1)%160],'#3a505c')));data.route.forEach((v,i)=>i&&line(data.route[i-1],v,'#b8ccde',2));data.mounts.forEach(m=>line(m.wall,m.end,'#a1804f'));if(document.querySelector('#contacts').checked)data.bearings.forEach(b=>{line(b.upper,b.outer_seat,'#d4bb75');line(b.lower,b.outer_seat,'#d4bb75')});let mode=document.querySelector('#layout').value;(data.parts[mode]||[]).forEach(o=>edges.forEach(e=>line(o.v[e[0]],o.v[e[1]],o.flag?'#ed7966':'#77c9c1')));ctx.fillStyle='#d6e3ea';ctx.font='16px system-ui';ctx.fillText('DIAGNOSTIC ONLY | 20 m scale',24,35);ctx.strokeStyle='#d6e3ea';ctx.beginPath();ctx.moveTo(24,52);ctx.lineTo(80,52);ctx.stroke()}document.querySelectorAll('input,select').forEach(e=>e.addEventListener('input',draw));draw();</script></body></html>'''.replace('const data=DATA;', 'const data='+json.dumps(data,separators=(',',':'))+';').replace('const edges=EDGES;','const edges='+json.dumps(EDGES)+';')
 html=html.replace("data.mounts.forEach(m=>line(m.wall,m.end,'#a1804f'));","data.mounts.forEach(m=>line(m.wall,m.end,'#a1804f'));data.pressure_lines.forEach(l=>l.points.forEach((v,i)=>i&&line(l.points[i-1],v,Math.abs(l.angle-1.162)<.001?'#f0bd6d':'#527782',Math.abs(l.angle-1.162)<.001?3:1)));data.terrain_edge.forEach((v,i)=>i&&line(data.terrain_edge[i-1],v,'#91a68c',2));")
 html=html.replace('B upper ties cross protected route/fracture geometry','B upper ties, upper chamber crown and lower sill conflict with protected route/fracture geometry')
 (P/'review.html').write_text(html,encoding='utf-8')
plan();section_sheet();axon();sheets();viewer()
shutil.copy2(QA/'composition-survey/atlas.json',P/'survey.json')
print('Packet diagrams, native copies and viewer complete')
