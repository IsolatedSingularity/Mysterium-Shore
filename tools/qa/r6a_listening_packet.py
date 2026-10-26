"""Package real-time capture timestamps and PCM; no fixed-fps simulation."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import sys
import numpy as np
from r6a_audio_sources import audit

ROOT = Path(__file__).resolve().parents[2]
SCRATCH = ROOT/'artifacts/r6a-outdoor-audio'
OUT = ROOT/'docs/reviews/r6a-outdoor-audio'


def run(args):
    subprocess.run(['ffmpeg','-y','-v','error',*args], check=True)


def loudness(path, excerpt=False):
    trim='atrim=start=4:end=20,asetpts=PTS-STARTPTS,' if excerpt else ''
    p = subprocess.run(['ffmpeg','-hide_banner','-i',str(path),
        '-af',trim+'loudnorm=I=-23:TP=-1:LRA=11:print_format=json','-f','null','-'],
        capture_output=True, text=True, check=True)
    block = re.findall(r'\{\s*"input_i".*?\}', p.stderr, re.S)[-1]
    return {k:v for k,v in json.loads(block).items() if k.startswith('input_')}


def main():
    labels=sys.argv[1:] or ['baseline','candidate']
    final=any(label.startswith('final-roadside') for label in labels)
    report={'takes':{},'limits':[
        'No agent headphone audition. Owner preferred initial comparison with reservations; final review pending.',
        'AudioEffectRecord is post-effects but pre-bus-fader; Master fader is 0 dB.',
        'RainContacts, Rain and Wind are diagnostic pre-Environment stems.',
        'Video uses frame timestamp durations; first readback is held until next capture.',
        'MP4 audio is AAC preview; MKV and FLAC retain lossless post-master PCM.',
        'PNG readback affects frame time; these are capture costs, not gameplay benchmarks.',
        'Native panning is not HRTF; output latency is not audio-thread CPU time.']}
    compare={}
    for label in labels:
        take=SCRATCH/label
        trace=json.loads((take/'capture.json').read_text())
        frames=trace['frames']
        duration=trace.get('duration',32.0)
        lines=['ffconcat version 1.0']
        for i,frame in enumerate(frames):
            frame_duration=(frames[i+1]['time'] if i+1<len(frames) else duration)-(frame['time'] if i else 0)
            lines += [f"file '{frame['path']}'",f'duration {max(.001,frame_duration):.6f}']
        lines += [f"file '{frames[-1]['path']}'"]
        concat=take/'frames.ffconcat';concat.write_text('\n'.join(lines)+'\n')
        video=OUT/(label+'.mp4')
        run(['-f','concat','-safe','0','-i',str(concat),'-i',str(take/'Master.wav'),
             '-map','0:v','-map','1:a','-c:v','libx264','-crf','18','-preset','fast',
             '-pix_fmt','yuv420p','-fps_mode','vfr','-c:a','aac','-b:a','192k',
             '-t',str(duration),'-movflags','+faststart',str(video)])
        run(['-i',str(video),'-i',str(take/'Master.wav'),'-map','0:v','-map','1:a',
             '-c:v','copy','-c:a','flac','-t',str(duration),str(OUT/(label+'-lossless-audio.mkv'))])
        measured={}
        for bus in ['Master','RainContacts','Rain','Wind']:
            path=take/(bus+'.wav')
            measured[bus]=dict(signal=audit(path),loudness=loudness(path))
            # Small durable listening files; raw recorders remain in scratch.
            run(['-i',str(path),'-c:a','flac',str(OUT/(label+'-'+bus+'.flac'))])
        if label in ['baseline','candidate'] or label.startswith('final-roadside'):compare[label]=loudness(take/'Master.wav',True)
        dt=np.asarray(trace['frame_ms'])
        entry=dict(buses=measured,driver=trace['driver'],mix_rate=trace['mix_rate'],
                   fov=trace['fov'],viewport=trace['viewport'],startup_ms=trace['startup']['duration_ms'],
                   capture_frame_p50_p95_p99_max_ms=np.percentile(dt,[50,95,99,100]).tolist(),
                   first_video_capture_seconds=frames[0]['time'])
        if label!='baseline':
            samples=trace['samples']
            rotation=[s for s in samples if 11<=s['time']<=19]
            sites={}
            for s in rotation:
                for p in s['patches']['patches']:
                    sites.setdefault(p['key'],[]).append(p['position'])
            drift={k:float(np.max(np.linalg.norm(np.asarray(v)-v[0],axis=1))) for k,v in sites.items() if len(v)>1}
            entry['yaw_patch_max_displacement_m']=max(drift.values(),default=None)
            entry['yaw_patches_observed']=len(drift)
            entry['max_active_patches']=max(s['patches']['active'] for s in samples)
            entry['max_queries_per_tick']=max(s['patches']['max_queries'] for s in samples)
            entry['patch_update_usec_p50_p95_max']=np.percentile([s['patches']['physics_usec'] for s in samples],[50,95,100]).tolist()
            entry['materials_observed']=sorted({p['surface'] for s in samples for p in s['patches']['patches']})
            entry['max_foliage_voices']=max(len(s.get('foliage',{}).get('voices',[])) for s in samples)
            if label=='expanded':
                entry['sections']={part:dict(materials=sorted({p['surface'] for s in samples if s['section']==part for p in s['patches']['patches']}),
                    rain_exposure_min_max=[min(s['weather']['rain_exposure'] for s in samples if s['section']==part),max(s['weather']['rain_exposure'] for s in samples if s['section']==part)],
                    wind_exposure_min_max=[min(s['weather']['wind_exposure'] for s in samples if s['section']==part),max(s['weather']['wind_exposure'] for s in samples if s['section']==part)]) for part in ['shore','boat','forest']}
        report['takes'][label]=entry
    if final:compare['baseline']=loudness(SCRATCH/'baseline/Master.wav',True)
    target=min((float(x['input_i']) for x in compare.values()),default=None)
    for label in compare:
        gain=target-float(compare[label]['input_i'])
        suffix='-sync-matched.wav' if 'final-roadside-sync' in labels else ('-final-matched.wav' if final else '-matched-v2.wav')
        out=OUT/(label+suffix)
        run(['-ss','4','-i',str(SCRATCH/label/'Master.wav'),'-t','16',
             '-af',f'volume={gain}dB','-c:a','pcm_s16le',str(out)])
        compare[label]['applied_static_gain_db']=gain
        compare[label]['result']=loudness(out)
    report['comparison']=dict(window_seconds=[4,20],target_lufs=target,takes=compare,
                              limits='Integrated loudness matched by attenuation only; perception remains a listening judgment.')
    report['files']={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in OUT.iterdir()
                     if p.suffix in ['.wav','.flac','.mkv','.mp4']}
    report_name='final-sync-measurements.json' if 'final-roadside-sync' in labels else ('final-measurements.json' if final else (labels[0]+'-measurements.json' if len(labels)==1 else 'measurements.json'))
    (OUT/report_name).write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:{n:v for n,v in d.items() if n!='buses'} for k,d in report['takes'].items()},indent=2))


if __name__=='__main__':
    main()
