"""Package bounded Hydra evidence without changing runtime audio levels/timing."""
from pathlib import Path
import argparse
import hashlib
import json
import math
import subprocess
import wave
import zipfile
import numpy as np
from PIL import Image, ImageDraw, ImageChops

ROOT = Path(__file__).resolve().parents[2]
QA = ROOT / 'artifacts/qa/hydra'
OUT = ROOT / 'docs/reviews/aftermath-hydra'
VIEWS = QA / 'views-03'
MOTION = QA / 'motion-03'


def sheet(name, entries, columns):
    canvas = Image.new('RGB', (480*columns, 292*math.ceil(len(entries)/columns)), (15,20,25))
    draw = ImageDraw.Draw(canvas)
    for i, (label, path) in enumerate(entries):
        im = Image.open(path).convert('RGB')
        assert im.size == (480,270)
        x,y = i%columns*480, i//columns*292
        canvas.paste(im,(x,y+22)); draw.text((x+6,y+5),label,fill='white')
    canvas.save(OUT/name)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT/'preview.png').write_bytes((VIEWS/'road-fork-complete.png').read_bytes())
    manifest = json.loads((VIEWS/'manifest.json').read_text())
    timing = json.loads((MOTION/'timing.json').read_text())
    frames = timing['frames']
    preservation = {}
    for view in ['road-fork','coast-fork','rim-fork','preserved-principal']:
        pair = [Image.open(VIEWS/f'{view}-{v}.png').convert('RGB') for v in ['old-pre','new-pre']]
        diff = np.asarray(ImageChops.difference(*pair))
        preservation[view] = {'preclimax_pixel_identical': not bool(np.any(diff)),
                              'changed_pixels': int(np.count_nonzero(np.any(diff,axis=2)))}
        rows = [f for f in manifest['frames'] if f['file'].startswith(view+'-')]
        assert all(f['camera']==rows[0]['camera'] and f['fov']==69 for f in rows)
    sheet('fixed-comparisons.png', [(v+' / '+s,VIEWS/f'{v}-{s}.png')
          for v in ['road-fork','coast-fork','rim-fork']
          for s in ['old-aftermath','before-threshold','complete']],3)
    sheet('growth-stages.png', [(v+' / '+s,VIEWS/f'{v}-{s}.png')
          for v in ['road-fork','coast-fork']
          for s in ['opening','middle','complete','spasm']],4)
    sheet('preservation.png', [('preserved principal / '+s,VIEWS/f'preserved-principal-{s}.png')
          for s in ['old-pre','new-pre','old-aftermath','complete']],2)
    picks = [min(frames,key=lambda f:abs(f['motion']['growth_age']-t)) for t in [0,3.5,8,13,20,26,31,36,40]]
    sheet('motion-keyframes.png', [(f"wall {f['elapsed']:.2f}s / growth {f['motion']['growth_age']:.2f}s",MOTION/f['file']) for f in picks],3)
    lines = ['ffconcat version 1.0']
    for i,f in enumerate(frames):
        dt = frames[i+1]['elapsed']-f['elapsed'] if i+1<len(frames) else 1/30
        lines += [f"file '{(MOTION/f['file']).as_posix()}'",'option framerate 1000',f'duration {dt:.6f}']
    concat = QA/'hydra.ffconcat'; concat.write_text('\n'.join(lines)+'\n')
    # Retain the last 11 seconds of the ordinary approach and complete emergence.
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-itsoffset',str(frames[0]['elapsed']),
        '-safe','0','-f','concat','-i',str(concat),'-i',str(MOTION/'Master.wav'),
        '-ss','18','-t','55','-vf','fps=30',
        '-c:v','libx264','-crf','18','-preset','fast','-pix_fmt','yuv420p',
        '-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',str(OUT/'hydra-walk-growth.mp4')],check=True)
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-i',str(MOTION/'Master.wav'),
        '-ss','18','-t','55','-c:a','flac',str(OUT/'Master-review.flac')],check=True)
    with wave.open(str(MOTION/'Master.wav'),'rb') as w:
        rate,channels = w.getframerate(),w.getnchannels()
        audio = np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
    timestamps = np.array([f['elapsed'] for f in frames]); deltas = np.diff(timestamps)
    unique = len({hashlib.sha256((MOTION/f['file']).read_bytes()).digest() for f in frames})
    complete = [f for f in frames if f['motion']['growth']>=1]
    metrics = {'preclimax':preservation,'safety':json.loads((QA/'safety.json').read_text()),
        'capture':{'frames':len(frames),'distinct_pngs':unique,'actual_fps':(len(frames)-1)/(timestamps[-1]-timestamps[0]),
                   'median_interval_ms':float(np.median(deltas)*1000),'p95_interval_ms':float(np.percentile(deltas,95)*1000),
                   'max_interval_ms':float(max(deltas)*1000),'requested_fps':30,'packaged_fps':30,'clip_wall_interval':[18,73]},
        'audio':{'rate':rate,'channels':channels,'full_seconds':len(audio)/channels/rate,
            'pre_limiter_peak_dbfs':20*math.log10(timing['pre_limiter_peak']),
            'post_limiter_peak_dbfs':float(20*np.log10(np.max(np.abs(audio)))),
            'rms_dbfs':float(20*np.log10(np.sqrt(np.mean(audio**2)))),
            'clipped_samples':int(np.count_nonzero(np.abs(audio)>=32767/32768)),
            'finite':timing['float_mix_finite'],'dropped_frames':timing['dropped_audio_frames'],
            'all_eight_playing_after_growth':all(all(v['playing'] for v in f['voices']) for f in complete),
            'gain_normalization':False,'agent_subjective_listening':False,'user_listening':'PENDING'},
        'crossing':timing['crossing'],'recovered_elapsed':timing['recovered_elapsed']}
    (OUT/'measurements.json').write_text(json.dumps(metrics,indent=2)+'\n')
    with zipfile.ZipFile(OUT/'evidence-traces.zip','w',zipfile.ZIP_DEFLATED) as z:
        for p in [VIEWS/'manifest.json',MOTION/'timing.json',QA/'safety.json']:
            z.write(p,p.relative_to(QA))
        for p in VIEWS.glob('*.png'): z.write(p,p.relative_to(QA))
    provenance = OUT/'provenance.json'
    if provenance.exists():
        data = json.loads(provenance.read_text(encoding='utf-8'))
        data['packet_sha256'] = {p.name:hashlib.sha256(p.read_bytes()).hexdigest()
                                for p in OUT.iterdir() if p.is_file() and p!=provenance}
        provenance.write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(metrics,indent=2))


if __name__=='__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--qa', default='artifacts/qa/hydra')
    parser.add_argument('--out', default='docs/reviews/aftermath-hydra')
    parser.add_argument('--views', default='views-03')
    parser.add_argument('--motion', default='motion-03')
    args = parser.parse_args()
    QA, OUT = ROOT/args.qa, ROOT/args.out
    VIEWS, MOTION = QA/args.views, QA/args.motion
    if OUT.exists():
        raise SystemExit('Refusing to overwrite an existing review packet')
    main()
