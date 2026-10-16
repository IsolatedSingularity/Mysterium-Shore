from pathlib import Path
import json,shutil,hashlib,subprocess,statistics,html
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parents[2];Q=R/'artifacts/qa/old-b-integrated';P=R/'docs/reviews/old-b-integrated-20261015'
for src,dst in [('old-B-480','old-B-480'),('candidate-480-final','candidate-480'),('old-B-360','old-B-360-DIAGNOSTIC'),('candidate-360','candidate-360-DIAGNOSTIC'),('oldB-detail','old-B-detail-DIAGNOSTIC'),('candidate-detail','candidate-detail-DIAGNOSTIC'),('candidate-480-first','first-candidate-480')]:
 (P/dst).mkdir(exist_ok=True)
 for f in (Q/src).iterdir():
  if f.suffix in ['.png','.json']:shutil.copy2(f,P/dst/f.name)
checks=P/'checks';checks.mkdir(exist_ok=True)
for src,dst in [('checks-2/candidate-checks.json','first-candidate-checks.json'),('checks-final/candidate-checks.json','final-candidate-checks.json'),('integrated-safety.json','integrated-safety.json'),('integrated-water.json','integrated-water.json'),('r3-safety.json','baseline-safety.json')]:shutil.copy2(Q/src,checks/dst)
logs=P/'logs';logs.mkdir(exist_ok=True)
for f in Q.glob('*.log'):shutil.copy2(f,logs/f.name)
# Native images are pasted 1:1. Only labels/padding are added.
def sheet(names,file,left='old-B-480',right='candidate-480'):
 im=Image.new('RGB',(976,len(names)*298+32),(19,25,28));d=ImageDraw.Draw(im)
 d.text((8,8),'OLD B | directional reference, not accepted',fill='#d5dede');d.text((500,8),'INTEGRATED TRIAL | REVISE / HOLD',fill='#ffc095')
 for j,n in enumerate(names):
  y=32+j*298;d.text((8,y+3),n,fill='white')
  for x,folder in [(0,left),(496,right)]:
   frame=Image.open(P/folder/n);assert frame.size==(480,270);im.paste(frame,(x,y+23))
 im.save(P/file)
sheet(['approach-0.810.png','forward-0.810.png','return-0.940.png'],'decision-comparison-native.png')
sheet(['01-shaft-rim.png','02-r3-landing.png','04-cross-shaft.png','forward-0.750.png','forward-0.780.png','forward-0.940.png','forward-0.985.png'],'route-comparison-native.png')
sheet(['DIAGNOSTIC-rock-civil-machine.png','DIAGNOSTIC-saddle.png'],'DIAGNOSTIC-contact-comparison.png','old-B-detail-DIAGNOSTIC','candidate-detail-DIAGNOSTIC')
# Actual trace/camera comparison, retaining every discrepancy rather than rounding it away.
a=json.load(open(Q/'oldB-walk/manifest.json'));b=json.load(open(Q/'candidate-walk/manifest.json'));diff=[]
for i,(x,y) in enumerate(zip(a['frames'],b['frames'])):
 for k in ['eye','origin','fov','near','far','position','physics_tick']:
  if x[k]!=y[k]:diff.append(dict(frame=i,key=k,old=x[k],candidate=y[k]))
walk=dict(old_complete=a['complete'],candidate_complete=b['complete'],old_airborne_ticks=a['airborne_ticks'],candidate_airborne_ticks=b['airborne_ticks'],old_frames=len(a['frames']),candidate_frames=len(b['frames']),trace_exact=a['trace']==b['trace'],camera_differences=diff,policy=a['protocol'])
(P/'walk-comparison.json').write_text(json.dumps(walk,indent=2))
for mode in ['oldB','candidate']:
 shutil.copy2(Q/(mode+'-walk')/'manifest.json',P/(mode+'-walk-manifest.json'))
 subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-n','-framerate','15','-i',str(Q/(mode+'-walk')/'walk-%04d.png'),'-c:v','libx264','-preset','fast','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(P/(mode+'-walk-native-480x270.mp4'))],check=True)
 # Representative ordinary-motion frame pairs, labelled separately from still cameras.
 samples=[0,250,500,700,950,1099];im=Image.new('RGB',(976,6*298),(19,25,28));draw=ImageDraw.Draw(im)
 for row,index in enumerate(samples):
  y=row*298;draw.text((8,y+3),f'Ordinary input | frame {index} | time {index/15:.2f}s | OLD B left / CANDIDATE right',fill='white')
  for x,m in [(0,'oldB'),(496,'candidate')]:im.paste(Image.open(Q/(m+'-walk')/('walk-%04d.png'%index)),(x,y+24))
 im.save(P/'walk-comparison-native.png')
perf=[]
for view in ['forward-0.750','forward-0.810','return-0.940']:
 row=dict(view=view)
 for mode in ['oldB','candidate']:
  d=json.load(open(Q/(mode+'-performance')/(view+'-timing.json')));t=sorted(d['frame_ms']);row[mode]=dict(draw_calls=d['draw_calls'],primitives=d['primitives'],median_ms=statistics.median(t),p95_ms=t[113],minimum_60fps_p95=t[113]<=16.67,stretch_144fps_p95=t[113]<=6.94)
 perf.append(row)
(P/'performance.json').write_text(json.dumps(dict(hardware='AMD Radeon 860M',renderer='Godot 4.7.1 Compatibility',resolution=[480,270],method='Sequential oldB then candidate. No fixed FPS, 60 warmup then 120 wall-clock frames per named view. No concurrent capture/check process. Desktop/VSync and sample-order effects remain; bounded evidence, not broad performance closure.',views=perf),indent=2))
# Compact local review viewer. No asset is uploaded or published.
frames=[f['file'] for f in json.load(open(P/'candidate-480/manifest.json'))['frames']]
body=''.join(f'<tr><th>{html.escape(f)}</th><td><img src="old-B-480/{f}"></td><td><img src="candidate-480/{f}"></td></tr>' for f in frames)
page='''<!doctype html><meta charset="utf-8"><title>Old B integrated trial: HOLD</title><style>body{background:#10171b;color:#dbe1e1;font:16px system-ui;margin:28px}h1{color:#f2c18d}p{max-width:970px;line-height:1.5}a{color:#9dd3df}img,video{image-rendering:pixelated;max-width:none}table{border-collapse:collapse}th{width:170px;text-align:left;padding:12px}td{padding:8px}summary{cursor:pointer}video{width:480px;height:270px}</style><h1>Old B integrated trial: REVISE / HOLD</h1><p>One candidate and one correction. Original 112 m staircase, rock, flood and protected contacts preserved. The machine remains marginal in ordinary views, and the service ledge has no staircase connection. This is not an installed or accepted build. The normal launcher still opens the verified V1 installation.</p><p><a href="README.md">Exact identity, verification and handoff</a> · <a href="DIAGNOSTIC-contact-comparison.png">Contact comparison</a> · <a href="performance.json">Bounded performance</a> · <a href="camera-equivalence.json">Fixed camera comparison</a></p><h2>Ordinary controller walk, then return</h2><p>OLD B left / candidate right. Native 480×270 at 15 captured frames/s. Automated route steering, no hero gaze. Same staging, 69° FOV, original renderer. Selected t=.735 to approximately .94 and back; not a full-route certification.</p><video controls src="oldB-walk-native-480x270.mp4"></video> <video controls src="candidate-walk-native-480x270.mp4"></video><h2>Matched native stills</h2><p>Each image below is 480×270 at 1:1. The “approach” views use the inherited historical target; “forward” views are ordinary tangent views.</p><table><tr><th>View</th><th>OLD B</th><th>Candidate</th></tr>'''+body+'''</table><h2>Off-route structural diagnostic</h2><p>These cameras explain geometry and cannot establish ordinary gameplay visibility.</p><img src="DIAGNOSTIC-contact-comparison.png"><details><summary>Actual 640×360 diagnostic pairs</summary>'''+''.join(f'<p>{f}</p><img src="old-B-360-DIAGNOSTIC/{f}"> <img src="candidate-360-DIAGNOSTIC/{f}">' for f in frames)+'''</details>'''
(P/'review.html').write_text(page,encoding='utf-8')
print('Packet prepared; fixed camera differences',json.load(open(P/'camera-equivalence.json'))['differences']);print('Walk trace exact',walk['trace_exact'],'camera differences',len(diff));print(json.dumps(perf))
