"""Package actual wall-clock frames with their simultaneous, unnormalized Master.
Uses existing ffmpeg and bundled Python/Pillow/numpy. Refuses media overwrite.
"""
from pathlib import Path
import json
import shutil
import subprocess
import wave
import zipfile
import hashlib
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
QA = ROOT / 'artifacts/qa/r2-destruction'
OUT = ROOT / 'docs/reviews/r2-destruction-aftermath'
OUT.mkdir(parents=True, exist_ok=True)

def encode(args):
    subprocess.run(['ffmpeg','-v','error','-nostdin','-n',*map(str,args)],check=True)

def mux(run, name):
    frames=json.loads((run/'timing.json').read_text())['frames']
    concat=QA/(name+'.ffconcat')
    lines=['ffconcat version 1.0']
    for i,f in enumerate(frames):
        duration=frames[i+1]['elapsed']-f['elapsed'] if i+1<len(frames) else 1/15
        lines += ["file '%s'"%(run/f['file']).as_posix(),'option framerate 1000',f'duration {duration:.6f}']
    concat.write_text('\n'.join(lines)+'\n')
    full=QA/(name+'.mp4')
    encode(['-itsoffset',frames[0]['elapsed'],'-safe','0','-f','concat','-i',concat,
        '-i',run/'Master.wav','-vf','fps=30,scale=960:540:flags=neighbor',
        '-c:v','libx264','-crf','20','-preset','fast','-pix_fmt','yuv420p',
        '-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',full])
    return full,frames

def clip(source, name, start, duration):
    encode(['-ss',start,'-i',source,'-t',duration,'-c:v','libx264','-crf','20',
        '-preset','fast','-c:a','aac','-b:a','192k','-movflags','+faststart',OUT/name])

def sheet(name, items):
    im=Image.new('RGB',(960,290*((len(items)+1)//2))); draw=ImageDraw.Draw(im)
    for i,(label,path) in enumerate(items):
        x=i%2*480;y=i//2*290
        im.paste(Image.open(path),(x,y+20));draw.text((x+4,y+3),label,fill='white')
    im.save(OUT/name)

def metrics(path):
    with wave.open(str(path)) as w:
        rate=w.getframerate(); channels=w.getnchannels()
        x=np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').astype(float)/32768
    return {'seconds':len(x)/channels/rate,'peak_dbfs':float(20*np.log10(max(abs(x).max(),1e-12))),
        'rms_dbfs':float(20*np.log10(max(np.sqrt(np.mean(x*x)),1e-12))),
        'full_scale_samples':int((abs(x)>=32767/32768).sum())}

def main():
    run=QA/'delivery-audiofix'; pan=QA/'pan-final'; stills=QA/'aftermath-audit'
    trace=json.loads((run/'timing.json').read_text())
    events=max(trace['samples'],key=lambda s:len(s.get('breakoff',{}).get('events',[])))['breakoff']['events']
    assert events and all(e['voice_started'] for e in events), 'Dropped authored sound event'
    assert json.loads((run/'manifest.json').read_text())['passed'], 'Runtime route failed'
    active=[s for s in trace['samples'] if s['ritual_age']>=0]
    onset=active[0]['elapsed']-active[0]['ritual_age']
    full,frames=mux(run,'delivery-audiofix-full')
    clip(full,'ritual-ascent-destruction-recovery.mp4',onset-1,22)
    clip(full,'fracture-impact-settling.mp4',onset+11.8,7.5)
    # Include the normal jump, swim, interaction and recovery for route provenance.
    shutil.copyfile(full,OUT/'ordinary-route.mp4')
    panorama,pframes=mux(pan,'pan-audiofix-package')
    shutil.copyfile(panorama,OUT/'aftermath-reveal-panorama.mp4')
    encode(['-ss',onset,'-i',run/'Master.wav','-t','22','-c:a','pcm_s16le',OUT/'Master-review.wav'])
    encode(['-ss',onset+11.8,'-i',run/'ChasmFoley.wav','-t','7.5','-c:a','flac',OUT/'stone-events-postfader.flac'])
    items=[]
    for age in [12.6,13.2,14.3,15.5,16.5,17.5,18,18.4]:
        frame=min([f for f in frames if f['ritual_age']>=0],key=lambda f:abs(f['ritual_age']-age))
        filename=f'destruction-{age:04.1f}.png'
        shutil.copyfile(run/frame['file'],OUT/filename)
        items.append((f"Ritual age {frame['ritual_age']:.2f} s",OUT/filename))
    sheet('destruction-keyframes.png',items)
    items=[]
    for label in ['respawn-gap','respawn-cluster','road-blackened','road-lean','road-east']:
        for variant in ['baseline','candidate']:
            name=label+'-'+variant+'.png';shutil.copyfile(stills/name,OUT/name)
            items.append((label+' '+variant,OUT/name))
    sheet('aftermath-comparisons.png',items)
    sheet('pointwise-emergence.png',[(p.stem,p) for p in sorted(stills.glob('emergence-*.png'))])
    receipt=json.loads((QA/'delivery-audiofix-receipt.json').read_text())
    measurements={'source_commit':receipt['source_commit'],'source_onset_seconds':onset,
        'driver':trace['audio_driver'],'events':events,
        'all_event_voices_started':all(e['voice_started'] for e in events),
        'audio':{n:metrics(run/(n+'.wav')) for n in ['Master','ChasmFoley','Ritual']},
        'route':json.loads((run/'manifest.json').read_text()),
        'subjective_audition':'Unavailable; no listening quality acceptance claimed.',
        'clock':'Frame wall timestamps, simultaneous Master; no time stretching or Master normalization.',
        'known_visual_limit':'Blackened tower remains occluded in fixed view; identity incomplete.'}
    (OUT/'measurements.json').write_text(json.dumps(measurements,indent=2)+'\n')
    with zipfile.ZipFile(OUT/'evidence-traces.zip','w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for name in ['baseline-v2','candidate','correction','delivery-route','delivery-audiofix','pan-final','aftermath-stills','aftermath-final','aftermath-audit']:
            for filename in ['manifest.json','timing.json']:
                p=QA/name/filename
                if p.exists():z.write(p,name+'/'+filename)
        for p in QA.glob('*.log'):z.write(p,'logs/'+p.name)
        for p in QA.glob('*.json'):z.write(p,p.name)
        for p in QA.glob('baseline-horizon*.txt'):z.write(p,p.name)
    for p in QA.glob('baseline-horizon*.txt'):shutil.copyfile(p,OUT/p.name)
    (OUT/'sha256.json').write_text(json.dumps({p.name:hashlib.sha256(p.read_bytes()).hexdigest()
        for p in OUT.iterdir() if p.is_file()},indent=2)+'\n')
    print(json.dumps({'output':str(OUT),'onset':onset,'all_voices':measurements['all_event_voices_started'],
        'audio':measurements['audio']},indent=2))

if __name__=='__main__':main()
