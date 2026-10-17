"""Preserve review media without gain changes; summarize recorded evidence."""
from pathlib import Path
from collections import Counter
import hashlib, json, shutil, subprocess, wave
import numpy as np
from PIL import Image, ImageDraw

TASK = Path(__file__).resolve().parents[2]
RAW = TASK/'artifacts/believability'
PACKET = TASK/'docs/reviews/r4-b-believability-20261017'
MEDIA = PACKET/'media'
EVIDENCE = PACKET/'evidence'

def dump(p, data):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(data, indent=2)+'\n', encoding='utf-8')

def sha(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()

def ff(*args):
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-nostdin',*map(str,args)],check=True)

def stats(samples):
    x=np.asarray(samples,dtype=float)
    return {'n':len(x),'p50':float(np.percentile(x,50)),'p95':float(np.percentile(x,95)),
            'p99':float(np.percentile(x,99)),'max':float(x.max()),
            'over_16_67':int(sum(x>16.67)),'over_33_3':int(sum(x>33.3))}

def level(path,start=0,end=None):
    with wave.open(str(path)) as w:
        rate=w.getframerate();channels=w.getnchannels();assert w.getsampwidth()==2
        x=np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').reshape(-1,channels)/32768.
    x=x[int(start*rate):None if end is None else int(end*rate)]
    return {'seconds':len(x)/rate,'rms_dbfs':float(20*np.log10(max(1e-12,np.sqrt(np.mean(x*x))))),
            'peak_dbfs':float(20*np.log10(max(1e-12,abs(x).max()))),'clipped_samples':int(sum((abs(x)>=32767/32768).ravel()))}

def run():
    MEDIA.mkdir(parents=True,exist_ok=True);EVIDENCE.mkdir(parents=True,exist_ok=True)
    a=json.loads((RAW/'baseline-standing/manifest.json').read_text())
    b=json.loads((RAW/'final-views/manifest.json').read_text())
    matching=[]
    for label,folder in [('baseline','baseline-standing'),('final','final-views')]:
        dest=MEDIA/label;dest.mkdir(exist_ok=True)
        for p in (RAW/folder).glob('*.png'): shutil.copy2(p,dest/p.name)
        shutil.copy2(RAW/folder/'manifest.json',EVIDENCE/f'{label}-views.json')
    for av,bv in zip(a['views'],b['views']):
        assert av['name']==bv['name']
        matching.append({'name':av['name'],'camera_equal':av['camera']==bv['camera'],
           'fov_equal':av['fov']==bv['fov'],
           'weather_differences':{k:[av['weather'][k],bv['weather'][k]] for k in av['weather'] if av['weather'][k]!=bv['weather'][k]}})
    dump(EVIDENCE/'comparison-fixtures.json',{'views':matching,'limits':'Same cameras, FOV, daylight, clock, wind strength, rain, saturation and film. Startup-sampled wind direction differs by about 0.013 degrees. Shader TIME, particle and water phase are not pixel-locked. Historical four-way media are not matched fixtures.'})
    groups=[['opening','road-squall','road-forest','forest','hill'],['beach','beach-relief','drainage','metal','rim'],['coast-lull','coast-squall','junction','shelter-outside','shelter-inside']]
    for index,names in enumerate(groups,1):
        sheet=Image.new('RGB',(960,300*len(names)),(18,18,18));draw=ImageDraw.Draw(sheet)
        for row,name in enumerate(names):
            for col,label in enumerate(['baseline','final']):
                p=MEDIA/label/(name+'.png');im=Image.open(p);assert im.size==(480,270)
                sheet.paste(im,(col*480,row*300+30));draw.text((col*480+8,row*300+8),f'{label}: {name}',fill='white')
        sheet.save(MEDIA/f'final-comparison-{index}.png')
    motion=json.loads((RAW/'natural-motion/manifest.json').read_text())
    events=json.loads((RAW/'natural-motion/material-events.json').read_text())
    shutil.copy2(RAW/'natural-motion/manifest.json',EVIDENCE/'motion.json')
    shutil.copy2(RAW/'natural-motion/material-events.json',EVIDENCE/'material-events.json')
    ff('-i',RAW/'natural.avi','-c:v','libx264','-preset','medium','-crf','16','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',MEDIA/'natural-weather.mp4')
    ff('-i',RAW/'natural.avi','-vn','-c:a','flac',MEDIA/'game-mix-full.flac')
    for label in ['Master','Rain','Wind','Shore','RainContacts','Maritime']:
        ff('-i',RAW/'natural-motion'/f'{label}.wav','-c:a','flac',MEDIA/f'{label}.flac')
    chapters={x['name']:x['frame']/30 for x in motion['chapters']}
    clips={'walking-beach':(chapters['beach-standing-natural'],11),
           'rain-materials':(chapters['car-rain-natural'],24),
           'storm-lull':(chapters['storm-to-lull-continuous-1x'],45),
           'shelter-crossing':(chapters['continuous-shelter-crossing'],chapters['forest-wind-natural']-chapters['continuous-shelter-crossing'])}
    for name,(start,duration) in clips.items():
        ff('-ss',start,'-i',RAW/'natural.avi','-t',duration,'-c:v','libx264','-crf','16','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',MEDIA/(name+'.mp4'))
    audio={label:level(RAW/'natural-motion'/f'{label}.wav') for label in ['Master','Rain','Wind','Shore','RainContacts','Maritime']}
    installed={p.stem:level(p) for p in (RAW/'installed-audio-complete').glob('*.wav')}
    offset=motion['recording_start_frame']/30
    by_chapter={}
    for i,c in enumerate(motion['chapters']):
        start=c['frame']/30-offset
        end=motion['chapters'][i+1]['frame']/30-offset if i+1<len(motion['chapters']) else None
        by_chapter[c['name']]={label:level(RAW/'natural-motion'/f'{label}.wav',start,end) for label in ['Master','Rain','Wind','Shore','RainContacts','Maritime']}
    hashes={p.name:sha(p) for p in (TASK/'assets/audio/weather/materials').glob('*.ogg')}
    dump(EVIDENCE/'audio-analysis.json',{'candidate':audio,'installed_30s_audit':installed,'chapters':by_chapter,
        'event_counts':dict(Counter(e['surface'] for e in events)),'source_hashes':hashes,
        'stem_start_movie_seconds':offset,'route_failures':motion['route_failures'],
        'siren_count_max':max(x['siren']['siren_count'] for x in motion['samples']),
        'limitations':'No headphone listening performed. Installed audit and candidate spans differ and are not a controlled loudness A/B. FLAC has no normalization or added effects. Diagnostic child-bus stems precede Environment/master effects and cannot be summed to recreate the master. Full game-mix aligns with movie; stems begin at recorded frame.'})
    shutil.copy2(RAW/'installed-audio-complete/audit.json',EVIDENCE/'installed-audio-audit.json')
    performance={}
    for name in ['baseline-profile','final-profile']:
        d=json.loads((RAW/name/'profile.json').read_text());columns=d['columns'];rows=d['frames']
        performance[name]={'info':d['info'],'passes':{},'sections':{}}
        for p in [0,1]:
            subset=[x for x in rows if x[0]==p]
            performance[name]['passes'][p]={k:stats([x[columns.index(k)] for x in subset]) for k in ['wall_ms','render_cpu_ms','render_gpu_ms']}
        for section in sorted(set(x[1] for x in rows)):
            performance[name]['sections'][section]=stats([x[columns.index('wall_ms')] for x in rows if x[1]==section])
        shutil.copy2(RAW/name/'profile.json',EVIDENCE/(name+'.json'))
    dump(EVIDENCE/'performance.json',performance)
    for p in RAW.glob('*.txt'):shutil.copy2(p,EVIDENCE/p.name)
    for rel in ['checks-terrain-owner/checks.json','contacts-graphical.json','response-graphical/checks.json','startup/state.json','safety.json','coastal.json','checks-final/checks.json','checks-diagnostic/checks.json']:
        p=RAW/rel
        if p.exists():shutil.copy2(p,EVIDENCE/rel.replace('/','-'))
    print(json.dumps({'audio':audio,'events':dict(Counter(e['surface'] for e in events)),
       'performance':{k:{p:v['wall_ms'] for p,v in d['passes'].items()} for k,d in performance.items()}},indent=2))

if __name__=='__main__':run()
