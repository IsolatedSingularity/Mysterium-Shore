"""Preserve measured frame clocks, original mix gains and negative evidence."""
from pathlib import Path
import hashlib
import json
import math
import subprocess
import sys
import wave
import zipfile
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
QA = ROOT/'artifacts/qa/hydra-root'
OUT = ROOT/'docs/reviews/hydra-root-performance'
OUT.mkdir(parents=True, exist_ok=True)


def sheet(name, cells):
    im = Image.new('RGB', (960, 292*math.ceil(len(cells)/2)), '#111820')
    draw = ImageDraw.Draw(im)
    for i, (label, path) in enumerate(cells):
        x, y = (i % 2)*480, (i//2)*292
        im.paste(Image.open(path).resize((480,270)), (x, y+22))
        draw.text((x+4,y+4),label, fill='white')
    im.save(OUT/name)


def package(name):
    run = QA/(name+'-motion')
    data = json.loads((run/'timing.json').read_text())
    frames = data['frames']
    ts = np.array([f['elapsed'] for f in frames])
    lines = ['ffconcat version 1.0']
    for i, f in enumerate(frames):
        dt = ts[i+1]-ts[i] if i+1<len(ts) else 1/30
        lines += [f"file '{(run/f['file']).as_posix()}'", 'option framerate 1000', f'duration {dt:.6f}']
    listing = QA/(name+'.ffconcat')
    listing.write_text('\n'.join(lines)+'\n')
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-itsoffset',str(ts[0]),'-safe','0','-f','concat','-i',str(listing),'-i',str(run/'Master.wav'),'-vf','fps=30','-c:v','libx264','-crf','18','-preset','fast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',str(OUT/(name+'.mp4'))],check=True)
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-i',str(run/'Master.wav'),'-c:a','flac',str(OUT/(name+'.flac'))],check=True)
    with wave.open(str(run/'Master.wav')) as w:
        pcm = np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
    db = lambda x: 20*math.log10(max(float(x),1e-12))
    living = [f for f in frames if f['motion']['performance_stage']=='living']
    levels = []
    for f in living:
        buses = f['bus_levels']
        if 'HydraAudit' not in buses: continue
        voice = buses['HydraAudit']['rms']
        weather = math.hypot(buses['Rain']['rms'],buses['Wind']['rms'])
        if max(f['vocal_performance']['gains'][2:4]+f['vocal_performance']['gains'][6:8])>.12 and voice>0:
            levels.append(db(voice)-db(weather))
    gaze=[]
    movement=[]
    for h in range(2):
        fixation = [math.degrees(f['motion']['personas']['gaze_error'][h]) for f in living if f['motion']['personas']['heads'][h]['attention_kind']=='player' and f['motion']['personas']['heads'][h]['optical']!=2]
        gaze.append(dict(samples=len(fixation),degrees_min=float(min(fixation)) if fixation else None,degrees_median=float(np.median(fixation)) if fixation else None,degrees_max=float(max(fixation)) if fixation else None))
        points = np.array([f['head_pixels'][h]['xy'] for f in living if not f['head_pixels'][h]['behind']])
        movement.append(dict(x_range=float(np.ptp(points[:,0])),y_range=float(np.ptp(points[:,1])),in_frame_samples=int(sum(0<=p[0]<480 and 0<=p[1]<270 for p in points))))
    events=[]; prior=[0,0]
    for f in living:
        for h,m in enumerate(f['motion']['personas']['heads']):
            if m['reaction_count']>prior[h]:
                events.append(dict(elapsed=f['elapsed'],head=h,state=m['state'],cause=m['decision_cause'],file=f['file']))
            prior[h]=m['reaction_count']
    visible={}
    for i in range(8):
        seen=[f for f in living if not f['horizon_projection'][i]['behind'] and 10<=f['horizon_projection'][i]['xy'][0]<470 and 10<=f['horizon_projection'][i]['xy'][1]<260]
        joint=np.array([f['horizon_projection'][i]['joints'] for f in living])
        visible[str(frames[-1]['horizon_projection'][i]['identity'])]=dict(center_in_frame_samples=len(seen),joint_range_degrees=np.degrees(np.ptp(joint,axis=0)).tolist(),limit='Projection is not an occlusion or discoverability acceptance.')
    summary=dict(source_commit=data['source_commit'],view=data['view'],seed=data['seed'],frames=len(frames),distinct_frames=len({hashlib.sha256((run/f['file']).read_bytes()).hexdigest() for f in frames}),max_gap_ms=float(np.diff(ts).max()*1000),source_fps=(len(ts)-1)/(ts[-1]-ts[0]),
        audio=dict(peak_dbfs=db(max(abs(pcm))),rms_dbfs=db(np.sqrt(np.mean(pcm**2))),clipped_samples=int(sum(abs(pcm)>=32767/32768)),finite=data['float_mix_finite'],discarded=data['dropped_audio_frames'],pre_limiter_peak_dbfs=db(data['pre_limiter_peak']),voice_vs_rain_wind_db_percentiles=np.percentile(levels,[10,50,90]).tolist() if levels else [],active_vocal_samples=len(levels),normalization=False,subjective_listening='Pending user'),gaze=gaze,head_screen_motion=movement,causal_responses=events,horizon=visible,limits=['Natural actors; final ritual tick staged. Prescribed camera/input itinerary, no actor-tracking camera.','30fps container does not prove 30 unique source frames per second.','Crown cropping remains unacceptable in fixed views.','Unity analysis sub-bus; no independently calibrated audio device onset latency.'])
    (OUT/(name+'-measurements.json')).write_text(json.dumps(summary,indent=2)+'\n')
    cells=[]
    for at in [25,35,45,55]:
        f=min(frames,key=lambda f:abs(f['elapsed']-at))
        cells.append((f"{name} {f['elapsed']:.2f}s",run/f['file']))
    sheet(name+'-samples.png',cells)
    if events:
        sheet(name+'-responses.png',[(f"{e['elapsed']:.2f}s head{e['head']} {e['cause']}",run/e['file']) for e in events[:4]])
    with zipfile.ZipFile(OUT/(name+'-trace.zip'),'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        z.write(run/'timing.json','timing.json')
        z.write(QA/(name+'-motion.log'),'engine.log')
    print(json.dumps({k:summary[k] for k in ['view','frames','audio','gaze','head_screen_motion']},indent=2))


if __name__=='__main__':
    for name in sys.argv[1:]: package(name)
    sheet('before-after.png',[(label,QA/folder/file) for file in ['road-390.png','coast-420.png','coast-590.png'] for label,folder in [('V6 '+file,'baseline-views'),('Root candidate '+file,'views-final')]])
