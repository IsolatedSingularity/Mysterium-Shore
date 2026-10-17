"""Publish native comparisons, measured profiles and unretouched game clips."""
from pathlib import Path
import gzip, hashlib, json, math, shutil, subprocess, sys
from PIL import Image, ImageDraw

TASK=Path(__file__).resolve().parents[2]
ROOT=TASK.parents[1]
RAW=TASK/'artifacts/rain-response-20261017'
OUT=TASK/'docs/reviews/r4-b-rain-response-20261017'
MEDIA=OUT/'media'
EV=OUT/'evidence'
for p in [MEDIA,EV]: p.mkdir(parents=True,exist_ok=True)

def dump(path,obj): path.write_text(json.dumps(obj,indent=2)+'\n',encoding='utf-8')
def sha(path):
    with path.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def run(args): return subprocess.check_output(args,stderr=subprocess.PIPE)

def stills():
    baseline=ROOT/'artifacts/r4b-followup-audit-20261017/baseline-views'
    final=RAW/'delivered-views-final'
    a=json.loads((baseline/'manifest.json').read_text())
    b=json.loads((final/'manifest.json').read_text())
    comparisons=[]
    for first,second in zip(a['views'],b['views']):
        assert first['name']==second['name']
        assert all(first[k]==second[k] for k in ['camera','fov','near','far'])
        assert all(first['weather'][k]==second['weather'][k] for k in ['rain_intensity','daylight','clock','film','saturation'])
        comparisons.append({'view':first['name'],'camera_lens_rain_light_film_clock_match':True})
    for label,path in [('baseline',baseline),('candidate',final),('first-candidate',RAW/'first-views')]:
        (MEDIA/label).mkdir(exist_ok=True)
        for p in path.glob('*.png'): shutil.copy2(p,MEDIA/label/p.name)
        shutil.copy2(path/'manifest.json',EV/(label+'-views.json'))
    views=[r['name'] for r in b['views']]
    for number,group in enumerate([views[:6],views[6:]],1):
        sheet=Image.new('RGB',(960,len(group)*290),(15,20,24))
        pen=ImageDraw.Draw(sheet)
        for row,name in enumerate(group):
            pen.text((5,row*290+4),name+' | PREVIOUS',fill='white')
            pen.text((485,row*290+4),'CANDIDATE / UNACCEPTED',fill='white')
            for col,folder in enumerate(['baseline','candidate']):
                with Image.open(MEDIA/folder/(name+'.png')) as im:
                    assert im.size==(480,270)
                    sheet.paste(im,(col*480,row*290+20))
        sheet.save(MEDIA/f'comparison-{number}.png')
    dump(EV/'camera-comparison.json',{'views':comparisons,'limits':'Particles, shader TIME and unrelated clocks are not pixel deterministic. Candidate wind response intentionally differs. Baseline sandbox denied shader caching; images are not performance evidence.'})

def performance():
    summary={}
    for name in ['baseline-first','baseline-repeat','candidate-first','candidate-repeat','packed-content-first','packed-content-repeat']:
        path=RAW/name/'profile.json'
        if not path.exists(): continue
        data=json.loads(path.read_text());rows=data['frames'];cols=data['columns']
        def quant(values,q):
            values=sorted(values);pos=(len(values)-1)*q;a=int(pos);b=min(a+1,len(values)-1)
            return values[a]+(values[b]-values[a])*(pos-a)
        wall=[r[cols.index('wall_ms')] for r in rows]
        summary[name]={'frames':len(rows),'p50_ms':quant(wall,.5),'p95_ms':quant(wall,.95),'p99_ms':quant(wall,.99),'max_ms':max(wall),
            'over_16_67':sum(v>16.67 for v in wall),'over_33_3':sum(v>33.3 for v in wall),
            'stalls':[dict(zip(cols,r)) for r in rows if r[cols.index('wall_ms')]>33.3],
            'info':data['info'],'sha256':sha(path)}
        summary[name]['source_commit']=('380d9a6d0e02cc6c0323a401ea18a0e9061f4013' if name.startswith('baseline') else
            'b2acfc68591e6de95799b5324e20f7b374209e39' if name.startswith('candidate') else
            json.loads((RAW/'staged/build-manifest.json').read_text())['source_commit'])
        for metric in ['render_cpu_ms','render_gpu_ms','draws']:
            vals=[r[cols.index(metric)] for r in rows]
            summary[name][metric]={'p95':quant(vals,.95),'max':max(vals)}
        with gzip.open(EV/(name+'.json.gz'),'wb') as f:f.write(path.read_bytes())
    dump(EV/'performance.json',summary)
    print(json.dumps({k:{a:v[a] for a in ['frames','p95_ms','p99_ms','max_ms','over_33_3']} for k,v in summary.items()},indent=2))

def media():
    source=RAW/'natural-motion-final';manifest=json.loads((source/'manifest.json').read_text())
    movie=source/'native.avi'
    chapters=manifest['chapters']
    def when(name):return next(c['frame'] for c in chapters if c['name']==name)/30
    specs=[('opening',when('opening-natural'),6),('ground-and-wind',when('ground-contact-squall'),8),
           ('sea-impacts',when('sea-impact-squall'),8),('screen-rain',when('windward-screen-rain'),8),
           ('puddle-drainage',when('drainage-natural'),12),('wet-metal',when('wet-metal-natural'),8),
           ('storm-to-lull',when('storm-to-lull-continuous-1x'),25),
           ('shelter-crossing',when('continuous-shelter-crossing'),when('forest-wind-natural')-when('continuous-shelter-crossing')),
           ('timber-rock',when('timber-rock-natural'),6)]
    provenance=[]
    samples=Image.new('RGB',(960,len(specs)*290),(15,20,24));pen=ImageDraw.Draw(samples)
    for row,(name,start,duration) in enumerate(specs):
        dest=MEDIA/(name+'.mp4')
        assert not dest.exists(), 'Do not overwrite published media'
        run(['ffmpeg','-v','error','-i',str(movie),'-ss',str(start),'-t',str(duration),'-c:v','libx264','-preset','medium','-crf','18','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k',str(dest)])
        provenance.append({'name':name,'start_s':start,'duration_s':duration,'sha256':sha(dest)})
        for col,offset in enumerate([1.0,min(duration-.1,3.0)]):
            image_path=source/f'{name}-sample-{col}.png'
            run(['ffmpeg','-v','error','-i',str(movie),'-ss',str(start+offset),'-frames:v','1',str(image_path)])
            with Image.open(image_path) as im:
                assert im.size==(480,270);samples.paste(im,(col*480,row*290+20))
            pen.text((col*480+5,row*290+4),f'{name} +{offset:.1f}s',fill='white')
    samples.save(MEDIA/'motion-samples.png')
    shutil.copy2(manifest_path:=source/'manifest.json',EV/'natural-motion.json')
    dump(EV/'media-provenance.json',{'source_commit':json.loads((RAW/'staged/build-manifest.json').read_text())['source_commit'],'raw_movie':str(movie),'raw_sha256':sha(movie),'clips':provenance,
        'limits':'Real 480x270 renderer, 30 fps playback, 1x unmodified weather/daylight/storage and actual game mix. Location cuts are explicit. H264/AAC are lossy. No subjective listening or full continuous human viewing claim. Movie frame indexing has possible one-frame offset.'})

def finalize():
    source=json.loads((RAW/'staged/build-manifest.json').read_text())['source_commit']
    patch=EV/'runtime-forward.patch'
    patch.write_bytes(run(['git','-C',str(TASK),'diff','f345b0577ee0f5c9289d3b60e58f8e8c93b49ad7',source,'--','src','shaders']))
    run(['git','-C',str(TASK),'apply','--reverse','--check','--',str(patch)])
    for name in ['safety.json','coastal.json','contacts.json','contacts-diagnostic.json','contacts-final.json','package-inventory.json','preservation-after.json']:
        if (RAW/name).exists(): shutil.copy2(RAW/name,EV/name)
    for name in ['metadata-tests.txt','static-validation.txt','diagnostic-console.txt','mip-diagnostic-console.txt','export-console.txt','exe-opening-first.txt','exe-opening-repeat.txt','staged-smoke.txt','staged-hydra.txt','installed-verification.txt','installed-smoke.txt','rollback-smoke.txt']:
        if (RAW/name).exists(): shutil.copy2(RAW/name,EV/name)
    for folder,file,name in [('response-check-final','checks.json','rain-response.json'),('startup','state.json','startup.json')]:
        shutil.copy2(RAW/folder/file,EV/name)
    # Seal canonical Git text bytes; original Windows logs remain under RAW.
    for p in OUT.rglob('*'):
        if p.is_file() and p.suffix in {'.md','.json','.txt','.patch'}:
            p.write_text(p.read_text(encoding='utf-8-sig'),encoding='utf-8',newline='\n')
    files={p.relative_to(OUT).as_posix():sha(p) for p in sorted(OUT.rglob('*')) if p.is_file() and p.name!='SHA256SUMS.json'}
    dump(OUT/'SHA256SUMS.json',files)
    print('Checksummed packet:',len(files),'files')

if __name__=='__main__':
    {'stills':stills,'performance':performance,'media':media,'finalize':finalize}[sys.argv[1]]()
