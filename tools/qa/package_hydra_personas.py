"""Source-clock packaging for the v3 gameplay review; never normalize audio."""
from pathlib import Path
import argparse,hashlib,json,math,subprocess,wave,zipfile
import numpy as np
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[2]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--qa',default='artifacts/qa/hydra-v3')
parser.add_argument('--out',default='docs/reviews/aftermath-hydra-v3')
parser.add_argument('--automatic-birth',action='store_true')
args=parser.parse_args()
QA=ROOT/args.qa
OUT=ROOT/args.out
MOTION=QA/'motion-01'
def main():
    OUT.mkdir(parents=True,exist_ok=True)
    timing=json.loads((MOTION/'timing.json').read_text()); frames=timing['frames']
    timestamps=np.array([f['elapsed'] for f in frames]); intervals=np.diff(timestamps)
    distinct=len({hashlib.sha256((MOTION/f['file']).read_bytes()).digest() for f in frames})
    concat=['ffconcat version 1.0']
    for i,f in enumerate(frames):
        dt=frames[i+1]['elapsed']-f['elapsed'] if i+1<len(frames) else 1/30
        concat += ["file '"+(MOTION/f['file']).as_posix()+"'",'option framerate 1000',f'duration {dt:.6f}']
    path=QA/'motion.ffconcat'; path.write_text('\n'.join(concat)+'\n')
    clips=[('stationary-conflict',56,24),('walking-free-look',80,30),('recovery-growth',18,40)]
    if args.automatic_birth: clips=[('stationary-conflict',14,20),('walking-free-look',80,30),('recovery-growth',0,18)]
    for name,start,duration in clips:
        output=OUT/(name+'.mp4')
        if output.exists(): raise RuntimeError('Refusing to overwrite '+str(output))
        subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-itsoffset',str(frames[0]['elapsed']),'-safe','0','-f','concat','-i',str(path),'-i',str(MOTION/'Master.wav'),'-ss',str(start),'-t',str(duration),'-vf','fps=30','-c:v','libx264','-crf','18','-preset','fast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',str(output)],check=True)
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-i',str(MOTION/'Master.wav'),'-ss','0' if args.automatic_birth else '55','-t','110' if args.automatic_birth else '55','-c:a','flac',str(OUT/'Master-review.flac')],check=True)
    with wave.open(str(MOTION/'Master.wav'),'rb') as w:
        rate,channels=w.getframerate(),w.getnchannels()
        pcm=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
    selected=[]
    for state,h in [('stalk',0),('withdraw',1),('pull',0),('rebound',0),('stalk',1)]:
        eligible=[f for f in frames if f['motion']['growth']==1 and f['motion']['personas']['states'][h]==state and (h!=1 or state!='stalk' or f['motion']['personas']['dominant']==1)]
        if eligible: selected.append((state+' head '+str(h),eligible[len(eligible)//2]))
    canvas=Image.new('RGB',(1440,584),(16,20,25)); draw=ImageDraw.Draw(canvas)
    for i,(label,f) in enumerate(selected):
        canvas.paste(Image.open(MOTION/f['file']),(i%3*480,i//3*292+22))
        draw.text((i%3*480+5,i//3*292+5),f"{label} wall {f['elapsed']:.2f}s",fill='white')
    canvas.save(OUT/'gameplay-states.png')
    complete=[f for f in frames if f['motion']['growth']==1]
    stationary_start,stationary_duration=clips[0][1:]
    stationary=[f for f in frames if stationary_start<=f['elapsed']<=stationary_start+stationary_duration]
    player=np.array([f['player'] for f in stationary])
    metrics={'source_commit':timing['source_commit'],'capture':{'frames':len(frames),'distinct':distinct,'actual_fps':(len(frames)-1)/(timestamps[-1]-timestamps[0]),'median_ms':float(np.median(intervals)*1000),'p95_ms':float(np.percentile(intervals,95)*1000),'max_ms':float(intervals.max()*1000),'saved_failures':timing['png_save_failures'],'clips':clips,'distinct_source_fps_by_clip':{name: (len([f for f in frames if start<=f['elapsed']<start+duration])-1)/(max(f['elapsed'] for f in frames if start<=f['elapsed']<start+duration)-min(f['elapsed'] for f in frames if start<=f['elapsed']<start+duration)) for name,start,duration in clips}},
        'stationary':{'seconds':stationary[-1]['elapsed']-stationary[0]['elapsed'],'max_player_displacement':float(np.max(np.linalg.norm(player-player[0],axis=1))),'both_heads_complete':all(f['motion']['growth']==1 for f in stationary),'role_reversal':any(f['motion']['personas']['dominant']==1 for f in stationary),'pull_and_rebound':all(any(s in f['motion']['personas']['states'] for f in stationary) for s in ['pull','rebound'])},
        'audio':{'rate':rate,'channels':channels,'seconds':len(pcm)/channels/rate,'peak_dbfs':float(20*np.log10(np.max(np.abs(pcm)))),'pre_limiter_peak_dbfs':20*math.log10(timing['pre_limiter_peak']),'rms_dbfs':float(20*np.log10(np.sqrt(np.mean(pcm**2)))),'clipped_samples':int(np.count_nonzero(np.abs(pcm)>=32767/32768)),'finite':timing['float_mix_finite'],'dropped_frames':timing['dropped_audio_frames'],'eight_playing':all(all(v['playing'] for v in f['voices']) for f in complete),'normalization':False,'subjective_listening':'PENDING user; no agent listening claimed'},'crossing':timing['crossing'],'safety':json.loads((QA/'persona-safety.json').read_text()),'static':json.loads((QA/'static.json').read_text()),'preclimax_pixels':json.loads((QA/'preservation.json').read_text())}
    (OUT/'measurements.json').write_text(json.dumps(metrics,indent=2)+'\n')
    with zipfile.ZipFile(OUT/'evidence-traces.zip','w',zipfile.ZIP_DEFLATED) as z:
        for p in [MOTION/'timing.json',QA/'persona-safety.json',QA/'safety.json',QA/'persona-stationary-trace.json',QA/'static.json',QA/'python-tests.log']:
            z.write(p,p.relative_to(QA))
        for folder in ['views-01','views-02','v2-views']:
            for p in (QA/folder).glob('*'):
                if p.suffix in ['.png','.json']: z.write(p,p.relative_to(QA))
        if (QA/'inherited-evidence.json').exists(): z.write(QA/'inherited-evidence.json','inherited-evidence.json')
    print(json.dumps(metrics,indent=2))
if __name__=='__main__': main()
