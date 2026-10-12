"""Single-root bounded revision capture using the established evidence runner."""
import sys
import hashlib
import json
import shutil
import subprocess
from pathlib import Path
import r2_intensity_evidence as runner

runner.BASE = runner.ROOT / 'artifacts/qa/visual/r2-motion-revision-20261011'

def package():
    from PIL import Image, ImageDraw
    dest = runner.ROOT / 'docs/reviews/r2-water-motion-revision'
    dest.mkdir(parents=True, exist_ok=False)
    runs = {'baseline': 'baseline', 'candidate': 'final-render'}
    manifests = {label: json.loads((runner.BASE / run / 'manifest.json').read_text())
                 for label, run in runs.items()}
    checks = []
    sheet = Image.new('RGB', (960, 5*294), 'black')
    draw = ImageDraw.Draw(sheet)
    for label, run in runs.items():
        for frame in manifests[label]['frames']:
            path = runner.BASE / run / frame['file']
            assert hashlib.sha256(path.read_bytes()).hexdigest() == frame['sha256']
        shutil.copy2(runner.BASE / run / 'manifest.json', dest / (label+'-manifest.json'))
    for row, (a,b) in enumerate(zip(manifests['baseline']['frames'][:5], manifests['candidate']['frames'][:5])):
        assert a['file'] == b['file']
        delta = max(abs(x-y) for x,y in zip(a['state']['camera'], b['state']['camera']))
        assert delta < 0.00002
        for key in ('fov','near','far','ritual_age','normalized_progress','rise','agitation','ocean_clock','disturbance_clock'):
            assert a['state'][key] == b['state'][key], (a['file'], key)
        checks.append({'view':a['file'], 'camera_max_error':delta, 'state_matched':True,
                       'baseline_underwater_depth':a['state']['underwater_depth'],
                       'candidate_underwater_depth':b['state']['underwater_depth']})
        for col, (label,run) in enumerate(runs.items()):
            path = runner.BASE / run / a['file']
            shutil.copy2(path, dest / (label+'-'+a['file']))
            sheet.paste(Image.open(path),(col*480,row*294+24))
            draw.text((col*480+6,row*294+6),label.upper()+' | '+a['file'],fill='white')
    sheet.save(dest / 'comparison.png')
    keys = Image.new('RGB',(960,6*294),'black'); kd=ImageDraw.Draw(keys)
    clips = []
    for prefix, count, title in [('wave',91,'waves-paired'),('lift',151,'player-rise-paired')]:
        commands = [shutil.which('ffmpeg'),'-hide_banner','-loglevel','error','-n']
        for label,run in runs.items():
            frames=[f for f in manifests[label]['frames'] if f['file'].startswith(prefix+'-')]
            assert len(frames)==count
            ticks=[f['state']['physics_tick'] for f in frames]
            assert all(b-a==4 for a,b in zip(ticks,ticks[1:])), ticks
            commands += ['-framerate','15','-i',str(runner.BASE / run / (prefix+'-%03d.png'))]
        commands += ['-filter_complex','[0:v][1:v]hstack=inputs=2[v]','-map','[v]',
                     '-frames:v',str(count),'-c:v','libx264','-crf','16','-pix_fmt','yuv420p',
                     '-movflags','+faststart',str(dest / (title+'.mp4'))]
        subprocess.run(commands,check=True,capture_output=True)
        clips.append({'file':title+'.mp4','frames':count,'fps':15,'left':'baseline','right':'candidate',
                      'physics_tick_stride':4,'command':commands})
        for index,frame in enumerate([0,(count-1)//2,count-1]):
            row=index+(0 if prefix=='wave' else 3)
            for col,(label,run) in enumerate(runs.items()):
                keys.paste(Image.open(runner.BASE/run/('%s-%03d.png'%(prefix,frame))),(col*480,row*294+24))
                kd.text((col*480+6,row*294+6),'%s %s frame %d'%(label,prefix,frame),fill='white')
    keys.save(dest / 'motion-keys.png')
    for stem in ('baseline','candidate','candidate-render','candidate-boundary','candidate-gpu',
                 'candidate-startup','candidate-contact','final-render','final-boundary','final-gpu',
                 'final-startup','final-contact'):
        for suffix in ('-receipt.json','-result.json','.log'):
            source=runner.BASE/(stem+suffix)
            if source.exists() and not (stem=='candidate' and suffix=='.log'):
                shutil.copy2(source,dest/source.name)
    failure=runner.BASE/'candidate.log'
    (dest/'initial-parser-failure.txt').write_text('\n'.join(failure.read_text().splitlines()[:45])+'\n')
    for name in ('runtime-identity.json','identity-source-check.json','user-files-before.json',
                 'preservation.json','static-checks.txt','first-comparison.png'):
        shutil.copy2(runner.BASE/name,dest/name)
    (dest/'packet-checks.json').write_text(json.dumps({'matched_views':checks,'motion':clips,
        'raw_hashes_verified':True,'wall_seal_passed':json.loads((runner.BASE/'final-boundary-result.json').read_text())['passed'],
        'human_approved':False,'source_note':'Capture receipts identify parent HEAD plus actual source SHA256. preservation.json binds them to the implementation commit.'},indent=2)+'\n')
    runner.seal_packet(dest)
    print('PACKET_CREATED',dest)

if __name__ == '__main__':
    if sys.argv[1]=='package': package()
    else: runner.run(sys.argv[1], sys.argv[2])
