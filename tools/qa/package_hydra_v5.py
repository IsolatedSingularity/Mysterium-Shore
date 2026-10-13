"""Package one V5 source-clock preview without gain normalization or actor edits."""
from pathlib import Path
import hashlib,json,math,subprocess,wave,zipfile
import numpy as np
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[2]
QA=ROOT/'artifacts/qa/hydra-v5'
OUT=ROOT/'docs/reviews/aftermath-hydra-v5'
V4=ROOT.parent/'hydra-v4-worktree'

def sheet(name,cells,cols=2):
    im=Image.new('RGB',(480*cols,292*math.ceil(len(cells)/cols)),(16,20,25));draw=ImageDraw.Draw(im)
    for i,(label,path) in enumerate(cells):
        x,y=i%cols*480,i//cols*292
        im.paste(Image.open(path),(x,y+22));draw.text((x+5,y+5),label,fill='white')
    im.save(OUT/name)

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    motion=QA/'motion-01';data=json.loads((motion/'timing.json').read_text());frames=data['frames']
    ts=np.array([f['elapsed'] for f in frames]);hashes=[hashlib.sha256((motion/f['file']).read_bytes()).hexdigest() for f in frames]
    concat=['ffconcat version 1.0']
    for i,f in enumerate(frames):
        dt=frames[i+1]['elapsed']-f['elapsed'] if i+1<len(frames) else 1/30
        concat += ["file '"+(motion/f['file']).as_posix()+"'",'option framerate 1000',f'duration {dt:.6f}']
    path=QA/'preview.ffconcat';path.write_text('\n'.join(concat)+'\n')
    subprocess.run(['ffmpeg','-v','error','-nostdin','-itsoffset',str(ts[0]),'-safe','0','-f','concat','-i',str(path),'-i',str(motion/'Master.wav'),'-vf','fps=30','-c:v','libx264','-crf','18','-preset','fast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',str(OUT/'preview-with-audio.mp4')],check=True)
    subprocess.run(['ffmpeg','-v','error','-nostdin','-i',str(motion/'Master.wav'),'-c:a','flac',str(OUT/'Master-review.flac')],check=True)
    cells=[]
    for label in ['road-390','coast-420','rim-450']:
        cells += [('V4 '+label,V4/'artifacts/qa/hydra-v4/views-final'/(label+'.png')),('V5 '+label,QA/'views-delivery'/(label+'.png'))]
    sheet('fixed-comparisons.png',cells)
    fixed=json.loads((QA/'views-delivery/manifest.json').read_text())['frames']
    visibility={}
    for view in ['road','coast','rim','principal','distant']:
        samples=[f for f in fixed if f['file'].startswith(view+'-')]
        visibility[view]={'both_complete_bounds':sum(all(c['complete_bounds'] for c in f['crowns']) for f in samples),'samples':len(samples)}
    windows={}
    for label,start,end in [('birth',0,25),('stationary',25,34),('walking_stopping',80,110),('distant_examples',115,137)]:
        ids=[i for i,f in enumerate(frames) if start<=f['elapsed']<end];tt=ts[ids]
        windows[label]={'frames':len(ids),'distinct':len({hashes[i] for i in ids}),'source_fps':float((len(ids)-1)/(tt[-1]-tt[0])),'max_gap_ms':float(np.diff(tt).max()*1000)}
    with wave.open(str(motion/'Master.wav'),'rb') as w:
        rate,channels=w.getframerate(),w.getnchannels();pcm=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
    living=[f for f in frames if f['motion']['performance_stage']=='living']
    samples=[];events={}
    predicates={
        'hunter fixation / other aversion':lambda m:m['personas']['heads'][0]['attention_kind']=='player' and m['personas']['heads'][1]['attention_kind']=='elsewhere' and m['personas']['optics']==[3,3],
        'STATIC / BLACK':lambda m:0 in m['personas']['optics'] and 2 in m['personas']['optics'],
        'pull / brace or arrest':lambda m:m['personas']['states'][0]=='pull' and m['personas']['states'][1] in ['brace','arrest'],
    }
    for label,predicate in predicates.items():
        found=[f for f in living if predicate(f['motion'])]
        events[label]={'sample_count':len(found),'first_seconds':found[0]['elapsed'] if found else None}
        if found:
            f=found[min(len(found)-1,30)];samples.append((f"{label} {f['elapsed']:.2f}s",motion/f['file']))
    release=None
    for before,after in zip(living,living[1:]):
        if any(before['motion']['personas']['optics'][h]==2 and after['motion']['personas']['optics'][h]!=2 for h in range(2)):
            release=after;break
    events['black_release_seconds']=release['elapsed'] if release else None
    if release:samples.append((f"BLACK release {release['elapsed']:.2f}s",motion/release['file']))
    for t in [116,124,132]:
        f=min(frames,key=lambda f:abs(f['elapsed']-t));samples.append((f"distant look {f['elapsed']:.2f}s",motion/f['file']))
    if samples:sheet('performance-samples.png',samples)
    births=[]
    for stage in ['suppressed_pressure','breakout','struggle','failed_separation','heavy_recovery','living']:
        found=[f for f in frames if f['motion']['performance_stage']==stage and f['fade']<.01]
        if found:
            f=found[len(found)//2] if stage!='living' else found[0];births.append((f"{stage} {f['elapsed']:.2f}s",motion/f['file']))
    sheet('birth-stages.png',births,3)
    metrics={'source_commit':data['source_commit'],'disposition':'REVISE','frames':len(frames),'distinct_frames':len(set(hashes)),
        'windows':windows,'max_gap_ms':float(np.diff(ts).max()*1000),'capture_failures':data['png_save_failures'],
        'audio':{'peak_dbfs':float(20*np.log10(max(abs(pcm)))),'rms_dbfs':float(20*np.log10(np.sqrt(np.mean(pcm**2)))),
                 'pre_limiter_peak_dbfs':20*math.log10(data['pre_limiter_peak']),'clipped_samples':int(np.count_nonzero(abs(pcm)>=32767/32768)),
                 'finite':data['float_mix_finite'],'dropped_frames':data['dropped_audio_frames'],'rate':rate,'channels':channels,
                 'normalization':False,'subjective_listening':'Pending user'},
        'crossing':data['crossing'],'full_crown_bounds':visibility,'events':events,
        'final_vocal_performance':frames[-1]['vocal_performance'],
        'living_clamp_hits':frames[-1]['motion']['clamp_hits'],
        'visibility_limit':'Full projected mesh AABBs replace optical-center admission; actual images still require silhouette/depth/occlusion judgment. No camera compensation.',
        'sync_limit':'Same runtime state and source frame timestamps. Audio device latency/acoustic onset not independently calibrated.'}
    (OUT/'measurements.json').write_text(json.dumps(metrics,indent=2)+'\n')
    with zipfile.ZipFile(OUT/'evidence-traces.zip','w',zipfile.ZIP_DEFLATED) as z:
        paths=[motion/'timing.json',QA/'agency.json',QA/'static.json',QA/'safety-delivery/persona-safety.json',QA/'safety-final/persona-safety.json',QA/'views-delivery/manifest.json']
        for f in paths:z.write(f,f.relative_to(QA))
        for folder in ['views-delivery','views-01','views-final']:
            for name in ['road-390.png','coast-420.png','rim-450.png']:
                f=QA/folder/name;z.write(f,f.relative_to(QA))
    print(json.dumps(metrics,indent=2))
if __name__=='__main__':main()
