"""Bounded source-clock preview; duplicates and stalls are reported, not hidden."""
from pathlib import Path
import hashlib, json, math, subprocess, wave, zipfile
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
QA = ROOT / 'artifacts/qa/hydra-v4'
OUT = ROOT / 'docs/reviews/aftermath-hydra-v4'
OUT.mkdir(parents=True, exist_ok=True)
motion = QA / 'motion-01'
data = json.loads((motion / 'timing.json').read_text())
frames = data['frames']
ts = np.array([f['elapsed'] for f in frames])
hashes = [hashlib.sha256((motion / f['file']).read_bytes()).hexdigest() for f in frames]
concat = ['ffconcat version 1.0']
for i, f in enumerate(frames):
    dt = frames[i+1]['elapsed'] - f['elapsed'] if i+1 < len(frames) else 1/30
    concat += ["file '" + (motion/f['file']).as_posix() + "'", 'option framerate 1000', f'duration {dt:.6f}']
path = QA / 'preview.ffconcat'
path.write_text('\n'.join(concat)+'\n')
video = OUT / 'preview-with-audio.mp4'
if video.exists():
    raise RuntimeError('Refusing to overwrite review media')
subprocess.run(['ffmpeg','-v','error','-nostdin','-itsoffset',str(ts[0]),'-safe','0','-f','concat','-i',str(path),'-i',str(motion/'Master.wav'),'-vf','fps=30','-c:v','libx264','-crf','18','-preset','fast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',str(video)], check=True)
subprocess.run(['ffmpeg','-v','error','-nostdin','-i',str(motion/'Master.wav'),'-c:a','flac',str(OUT/'Master-review.flac')],check=True)

def sheet(name, cells, columns=2):
    img = Image.new('RGB',(480*columns,292*math.ceil(len(cells)/columns)),(16,20,25))
    draw = ImageDraw.Draw(img)
    for i,(label,file) in enumerate(cells):
        x,y=i%columns*480,i//columns*292
        img.paste(Image.open(file),(x,y+22))
        draw.text((x+5,y+5),label,fill='white')
    img.save(OUT/name)

cells=[]
for label in ['road-390','coast-420','rim-450']:
    for folder,version in [('v3-views','v3'),('views-final','v4')]:
        cells.append((version+' '+label,QA/folder/(label+'.png')))
sheet('fixed-comparisons.png',cells)
selected=[]
for stage in ['disturbance','suppressed_pressure','breakout','struggle','failed_separation','heavy_recovery','living']:
    found=[f for f in frames if f['motion']['performance_stage']==stage and f['fade']<0.01]
    if found:
        f=found[len(found)//2] if stage!='living' else found[0]
        selected.append((f"{stage} {f['elapsed']:.2f}s",motion/f['file']))
sheet('birth-states.png',selected,3)
edges=[]
for h in range(2):
    for i,f in enumerate(frames[1:],1):
        prev=frames[i-1]['motion']['personas']['optics'][h]
        now=f['motion']['personas']['optics'][h]
        if (prev==0)!=(now==0) and f['motion']['growth']==1:
            edges.append({'head':h,'elapsed':f['elapsed'],'kind':'on' if now==0 else 'off',
                          'audio':f['interference'][h], 'optical_age':f['motion']['personas']['optical_age'][h]})
cells=[]
for h in range(2):
    for kind in ['on','off']:
        e=next((e for e in edges if e['head']==h and e['kind']==kind),None)
        if e:
            f=min(frames,key=lambda f:abs(f['elapsed']-e['elapsed']))
            cells.append((f"STATIC {kind} head{h} {f['elapsed']:.2f}s",motion/f['file']))
sheet('static-edges.png',cells)
sheet('distant-comparison.png',[(v+' distant',QA/p/'distant-420.png') for v,p in [('v3','v3-views'),('v4','views-final')]])
with wave.open(str(motion/'Master.wav'),'rb') as w:
    rate,channels=w.getframerate(),w.getnchannels()
    pcm=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
windows={}
for name,start,end in [('recovery_birth',0,25),('stationary',25,34),('walking_stopping_turning',80,110)]:
    ids=[i for i,f in enumerate(frames) if start<=f['elapsed']<end]
    times=ts[ids]
    windows[name]={'frames':len(ids),'distinct':len({hashes[i] for i in ids}),
                   'source_fps':(len(ids)-1)/(times[-1]-times[0]),'max_gap_ms':float(np.diff(times).max()*1000)}
metrics={'source_commit':data['source_commit'],'disposition':'REVISE',
         'frames':len(frames),'distinct':len(set(hashes)), 'windows':windows,
         'max_gap_ms':float(np.diff(ts).max()*1000),'capture_save_failures':data['png_save_failures'],
         'audio':{'peak_dbfs':20*math.log10(max(abs(pcm))), 'pre_limiter_peak_dbfs':20*math.log10(data['pre_limiter_peak']),
                  'rms_dbfs':20*math.log10(float(np.sqrt(np.mean(pcm**2)))), 'clipped_samples':int(np.count_nonzero(abs(pcm)>=32767/32768)),
                  'finite':data['float_mix_finite'],'dropped_frames':data['dropped_audio_frames'],'rate':rate,'channels':channels,
                  'normalization':False,'subjective_listening':'Pending user'},
         'static_edges':edges,'crossing':data['crossing'],
         'sync_limit':'Same runtime state consumed after tower update. Audio device latency and acoustic onset not independently calibrated.',
         'camera_limit':'Identical v3 cameras: road/rim pitch70, coast68. Secondary crown can cross lower frame edge; ordinary lower-pitch look cannot keep both heads visible.'}
(OUT/'measurements.json').write_text(json.dumps(metrics,indent=2)+'\n')
with zipfile.ZipFile(OUT/'evidence-traces.zip','w',zipfile.ZIP_DEFLATED) as z:
    for file in [motion/'timing.json',QA/'static.json',QA/'preservation.json',QA/'generated-cleanup.json',QA/'baseline/persona-safety.json',QA/'candidate/persona-safety.json',QA/'final/persona-safety.json',QA/'delivery/persona-safety.json']:
        z.write(file,file.relative_to(QA))
    for folder in ['v3-views','views-01','views-final']:
        for file in (QA/folder).glob('*'):
            z.write(file,file.relative_to(QA))
print(json.dumps({k:v for k,v in metrics.items() if k!='static_edges'},indent=2))
