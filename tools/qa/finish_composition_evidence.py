import pathlib,json,subprocess,hashlib,shutil,numpy as np
from PIL import Image,ImageDraw,ImageFont
ROOT=pathlib.Path(__file__).resolve().parents[2];P=ROOT/'docs/reviews/nihei-composition-20261015';Q=ROOT/'artifacts/qa'
font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',16)
walks={}
for key,folder in [('Existing','composition-baseline-walk'),('A','composition-A-walk-final'),('B','composition-B-walk-final')]:
 source=Q/folder;manifest=json.loads((source/'manifest.json').read_text());walks[key]=manifest
 dst=P/(key+'-walk-manifest.json');shutil.copy2(source/'manifest.json',dst)
 if key=='Existing':continue
 labelled=Q/(folder+'-labelled');labelled.mkdir(exist_ok=True)
 for path in sorted(source.glob('walk-*.png')):
  im=Image.new('RGB',(480,300),'#101a20');im.paste(Image.open(path),(0,30));d=ImageDraw.Draw(im);d.text((7,5),'TEMPORARY BLOCKOUT '+key+' | original route',font=font,fill='white');im.save(labelled/path.name)
 subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','15','-i',str(labelled/'walk-%04d.png'),'-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(P/(key+'-walk.mp4'))],check=True)
 # Entire temporal evidence inspectable in bounded chronological contact sheets.
 paths=sorted(source.glob('walk-*.png'));sheet=Image.new('RGB',(1440,480),'#14212a');labels=[]
 for j,idx in enumerate(np.rint(np.linspace(0,len(paths)-1,18)).astype(int)):
  small=Image.open(paths[idx]).resize((240,135),Image.Resampling.NEAREST)
  # Six columns of unfiltered half-size temporal thumbnails, labelled as such.
  x=j%6*240;y=j//6*160;sheet.paste(small,(x,y+25));labels.append((x+5,y+5,f'{idx/15:.1f}s | {key} BLOCKOUT'))
 d=ImageDraw.Draw(sheet)
 for x,y,label in labels:d.text((x,y),label,font=ImageFont.load_default(size=14),fill='white')
 sheet.save(P/(key+'-walk-samples.png'))
base=walks['Existing'];result={}
for k,m in walks.items():
 fields=['eye','origin','fov','near','far'];diff=[i for i,(a,b) in enumerate(zip(base['frames'],m['frames'])) if any(a[f]!=b[f] for f in fields)]
 result[k]={'frames':len(m['frames']),'complete':m['complete'],'airborne_ticks':m['airborne_ticks'],'trace_identical_to_existing':m['trace']==base['trace'],'camera_mismatch_frame_count':len(diff),'camera_mismatch_indices':diff,'duration_seconds':len(m['frames'])/15,'limitations':'Scripted route-following ordinary input, fixed pitch per direction; noncolliding blockouts; no claim of whole-route safety or exact shader TIME/pixel equivalence.'}
(P/'walk-camera-check.json').write_text(json.dumps(result,indent=2))
a=json.loads((Q/'composition-survey/atlas.json').read_text());c=json.loads((P/'concepts.json').read_text());links=[('A','A_inlet_from_existing_penstock','a','80'),('A','A_outlet_to_existing_lower_line','b','89'),('B','B_feedexisting_junction','a','68'),('B','B_drainexisting_junction','a','108')]
r=[dict(option=k,part=id,gap_metres=float(np.linalg.norm(np.array(next(q for q in c[k]['parts'] if q['id']==id)[end])-np.array(a['main_line_junctions'][depth])))) for k,id,end,depth in links]
(P/'junction-checks.json').write_text(json.dumps(r,indent=2))
for f in ['A-v1.log','A-final.log','B-v1.log','composition-A-surveycorrected.log','composition-B-surveycorrected.log','composition-A-walk-corrected.log','composition-B-walk-corrected.log','composition-A-protocol-final.log','composition-B-protocol-final.log','composition-A-walk-final.log','composition-B-walk-final.log','baseline-walk.log','protection.log','survey.log','survey-detailed.log']:
 if (ROOT/'artifacts'/f).exists():shutil.copy2(ROOT/'artifacts'/f,P/f)
print(result);print('Junctions:',r)
