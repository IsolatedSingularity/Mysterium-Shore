"""Retain a bounded, reviewable actual-renderer packet and synchronized mix."""
from pathlib import Path
import hashlib
import json
import math
import subprocess
import wave
import zipfile
import numpy as np
from PIL import Image, ImageDraw, ImageChops

ROOT = Path(__file__).resolve().parents[2]
QA = ROOT/'artifacts/qa/aftermath-lighthouse'
OUT = ROOT/'docs/reviews/aftermath-lighthouse'


def sheet(name, entries, columns=2):
    canvas = Image.new('RGB', (480*columns, 290*math.ceil(len(entries)/columns)))
    draw = ImageDraw.Draw(canvas)
    for i, (label, path) in enumerate(entries):
        frame = Image.open(path).convert('RGB')
        assert frame.size == (480, 270)
        x, y = i % columns*480, i//columns*290
        canvas.paste(frame, (x, y+20))
        draw.text((x+5, y+3), label, fill='white')
    canvas.save(OUT/name)


def main():
    OUT.mkdir(exist_ok=True)
    views = QA/'views-final'
    motion = QA/'motion-01'
    manifest = json.loads((views/'manifest.json').read_text())
    names = ['respawn-principal', 'coast', 'rim', 'respawn-upper', 'skyline-gap']
    preservation = {}
    for name in names:
        old, new = [Image.open(views/f'{name}-{v}.png').convert('RGB') for v in ['pre','candidate-pre']]
        difference = ImageChops.difference(old,new)
        preservation[name] = {'preclimax_pixel_identical': difference.getbbox() is None,
                              'changed_pixels': int(np.count_nonzero(np.any(np.asarray(difference)!=0,axis=2))),
                              'difference_bounds': difference.getbbox()}
        pair = [r for r in manifest['frames'] if r['file'] in [f'{name}-accepted.png',f'{name}-candidate.png']]
        assert pair[0]['camera'] == pair[1]['camera'] and all(r['fov']==69 for r in pair)
    sheet('fixed-comparisons.png', [(n+' '+v, views/f'{n}-{v}.png') for n in names for v in ['accepted','candidate']])
    sheet('color-and-static.png', [(n+' '+v, views/f'{n}-{v}.png') for n in ['respawn-upper','skyline-gap'] for v in ['candidate-pre','candidate','spasm']],3)
    timing = json.loads((motion/'timing.json').read_text())
    frames = timing['frames']
    selected = [min(frames,key=lambda f:abs(f['event']['age']-age)) for age in [.3,.7,1.3,2.5,4,7,12,22.5,23,24,30,43]]
    sheet('motion-keyframes.png', [(f"t={f['elapsed']:.2f}s event {f['event']['event_id']} strain {f['event']['strain']:.2f}",motion/f['file']) for f in selected],3)
    lines = ['ffconcat version 1.0']
    for i, frame in enumerate(frames):
        duration = frames[i+1]['elapsed']-frame['elapsed'] if i+1<len(frames) else 1/15
        lines += [f"file '{(motion/frame['file']).as_posix()}'", 'option framerate 1000', f'duration {duration:.6f}']
    concat = QA/'motion.ffconcat'; concat.write_text('\n'.join(lines)+'\n')
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-itsoffset',str(frames[0]['elapsed']),
                    '-safe','0','-f','concat','-i',str(concat),'-i',str(motion/'Master.wav'),
                    '-vf','fps=30,scale=960:540:flags=neighbor','-c:v','libx264','-crf','19',
                    '-preset','fast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',
                    '-shortest',str(OUT/'aftermath-motion.mp4')],check=True)
    # Lossless listening fallback, preserving the runtime amplitude.
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-i',str(motion/'Master.wav'),
                    '-c:a','flac',str(OUT/'Master-review.flac')],check=True)
    with wave.open(str(motion/'Master.wav'),'rb') as w:
        rate=w.getframerate(); channels=w.getnchannels()
        x=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
    audio={'sample_rate':rate,'channels':channels,'seconds':len(x)/channels/rate,
           'post_limiter_peak_dbfs':float(20*np.log10(np.max(np.abs(x)))),
           'pre_limiter_peak_dbfs':20*math.log10(timing['pre_limiter_peak']),
           'finite':timing['float_mix_finite'],'dropped_frames':timing['dropped_audio_frames'],
           'clipped_samples':int(np.count_nonzero(np.abs(x)>=32767/32768)),
           'agent_subjective_listening':False,'user_listening':'PENDING'}
    envelope=[]
    for label,lo,hi in [('opening',0,7),('quiet',9,19),('later',22,30)]:
        rows=[f for f in frames if lo<=f['event']['age']<hi and f['event']['active']]
        envelope.append({'window':label,'max_strain':max(f['event']['strain'] for f in rows),
                         'max_hum_db':max(f['hum_db'] for f in rows),
                         'max_static':max(f['event']['static'] for f in rows)})
    (OUT/'measurements.json').write_text(json.dumps({'audio':audio,'preclimax':preservation,'coupled_windows':envelope},indent=2)+'\n')
    with zipfile.ZipFile(OUT/'evidence-traces.zip','w',zipfile.ZIP_DEFLATED) as z:
        for p in [views/'manifest.json',motion/'timing.json',QA/'safety.json',*QA.glob('*.log')]:
            z.write(p,p.relative_to(QA))
        for p in views.glob('*.png'): z.write(p,p.relative_to(QA))
    print(json.dumps({'audio':audio,'preclimax':preservation,'coupled_windows':envelope},indent=2))


if __name__=='__main__': main()
