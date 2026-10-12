"""Run the bounded real-renderer immersion evidence without overwriting history."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import zipfile
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / 'artifacts/qa/visual/r2-underwater-20261011'
DEST = ROOT / 'docs/reviews/r2-underwater-immersion'
ENGINE = ROOT / '.tools/godot/Godot_v4.7.1-stable_win64_console.exe'


def run(name, controls=False):
    BASE.mkdir(parents=True, exist_ok=True)
    log = BASE / (name + '.log')
    if log.exists() or (BASE / name).exists():
        raise SystemExit('Refusing overwrite')
    if controls:
        source_dir = BASE/'control-sources'; source_dir.mkdir(exist_ok=True)
        for source in ('shaders/effects/coastal_fog.gdshader', 'shaders/post/postprocess.gdshader'):
            content = subprocess.check_output(['git','show','17271f6:'+source],cwd=ROOT)
            target = source_dir/Path(source).name
            if target.exists():
                assert target.read_bytes() == content, 'Baseline shader changed'
            else:
                target.write_bytes(content)
    script = 'underwater_control_comparison' if controls else 'underwater_immersion_preview'
    command = [str(ENGINE), '--path', str(ROOT), '--audio-driver', 'Dummy',
               '--fixed-fps', '60', '--log-file', str(log), '--script',
               'tests/integration/'+script+'.gd']
    env = os.environ.copy()
    env['SHORE_CAPTURE_COMMIT'] = subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip()
    env['SHORE_FLOOD_OUT'] = 'res://' + (BASE / name).relative_to(ROOT).as_posix()
    hashes = {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
              for folder in ('src', 'shaders') for p in (ROOT / folder).rglob('*') if p.is_file()}
    started = datetime.now(timezone.utc).isoformat()
    result = subprocess.run(command, cwd=ROOT, env=env, capture_output=True, text=True, timeout=240)
    (BASE / (name + '-stdout.txt')).write_text(result.stdout + result.stderr, encoding='utf8')
    (BASE / (name + '-receipt.json')).write_text(json.dumps({'command': command,
        'source_commit': env['SHORE_CAPTURE_COMMIT'], 'source_sha256': hashes,
        'started_utc': started, 'finished_utc': datetime.now(timezone.utc).isoformat(),
        'exit': result.returncode}, indent=2) + '\n')
    print(result.stdout[-1800:], result.stderr[-1000:])
    raise SystemExit(result.returncode)


def package():
    from PIL import Image, ImageDraw, ImageChops
    DEST.mkdir(parents=True, exist_ok=True)
    if any(DEST.iterdir()): raise SystemExit('Refusing overwrite')
    runs = {'baseline': 'baseline-final', 'candidate': 'corrected'}
    manifests = {key: json.loads((BASE / run / 'manifest.json').read_text()) for key, run in runs.items()}
    left, right = (manifests[key]['frames'] for key in runs)
    assert len(left) == len(right) == 597
    matched = []
    for a, b in zip(left, right):
        assert a['file'] == b['file']
        for key in ('camera', 'fov', 'near', 'far', 'ritual_age', 'rise', 'agitation',
                    'ocean_clock', 'disturbance_clock', 'underwater_depth', 'actual_depth',
                    'post_depth', 'post_red', 'eye_y', 'water_y', 'physics_tick'):
            assert a['state'][key] == b['state'][key], (a['file'], key)
        assert b['state']['post_depth'] == b['state']['underwater_depth']
        assert b['state']['post_red'] == float(b['state']['red_water'])
        s = b['state']
        t = min(1., max(0., s['underwater_depth'] / .3))
        expected = t * t * (3 - 2*t) if s['red_water'] else 0.
        assert abs(s['fog_red_immersion'] - expected) < 1e-6
        for label, frame in [('baseline', a), ('candidate', b)]:
            assert hashlib.sha256((BASE / runs[label] / frame['file']).read_bytes()).hexdigest() == frame['sha256']
        matched.append({'file': a['file'], 'camera_and_state_identical': True,
                        'pixels_identical': a['sha256'] == b['sha256']})
    controls = [m for m, f in zip(matched, right) if f['state']['underwater_depth'] == 0 or not f['state']['red_water']]
    # Pixel identity is an observation, not an assumption about GPUParticles.
    # Retain every discrepancy; never turn a differing control into a pass.
    control_differences = []
    for frame in controls:
        if frame['pixels_identical']: continue
        a = Image.open(BASE/runs['baseline']/frame['file']).convert('RGB')
        b = Image.open(BASE/runs['candidate']/frame['file']).convert('RGB')
        diff = ImageChops.difference(a,b)
        control_differences.append({'file':frame['file'],'bounds':diff.getbbox(),
            'changed_pixels':sum(any(pixel) for pixel in diff.getdata()),
            'channel_extrema':diff.getextrema()})
    views = [('float-037.png', 'Above red water'), ('dive-010.png', 'Crossing surface'),
             ('dive-015.png', '0.38 m submerged'), ('dive-040.png', '1.50 m submerged'),
             ('deep-rise-018.png', 'Deep rise, supplemental relocated start'),
             ('surface-059.png', 'Resurfaced by held Space'), ('reset-002.png', 'Reset'),
             ('ocean-dive-040.png', 'Ordinary ocean control')]
    sheet = Image.new('RGB', (960, len(views)*294)); draw = ImageDraw.Draw(sheet)
    selected = []
    for row, (file, title) in enumerate(views):
        item = {'title': title, 'file': file}
        for col, (label, run) in enumerate(runs.items()):
            source = BASE/run/file
            shutil.copy2(source, DEST/(label+'-'+file))
            sheet.paste(Image.open(source), (col*480,row*294+24))
            draw.text((col*480+5,row*294+6),label.upper()+' | '+title,fill='white')
            item[label] = next(f['state'] for f in manifests[label]['frames'] if f['file'] == file)
        selected.append(item)
    sheet.save(DEST/'comparison.png')
    # Short actual simulation sequences, every fourth 60 Hz tick, not tweened stills.
    clips = []
    for title, prefixes in [('dive-resurface-paired', ['dive','surface']), ('deep-rise-paired', ['deep-rise'])]:
        sequences = {}
        for label, run in runs.items():
            frames = [f for f in manifests[label]['frames'] if f['state']['segment'] in prefixes]
            ticks = [f['state']['physics_tick'] for f in frames]
            assert all(b-a == 4 for a,b in zip(ticks,ticks[1:]))
            stage = BASE/(title+'-'+label); stage.mkdir(exist_ok=False)
            for i,f in enumerate(frames): shutil.copy2(BASE/run/f['file'],stage/('%03d.png'%i))
            sequences[label] = stage
        command = [shutil.which('ffmpeg'),'-hide_banner','-loglevel','error','-n']
        for stage in sequences.values(): command += ['-framerate','15','-i',str(stage/'%03d.png')]
        command += ['-filter_complex','[0:v][1:v]hstack=inputs=2[v]','-map','[v]',
                    '-frames:v',str(len(frames)),'-c:v','libx264','-crf','16','-pix_fmt','yuv420p',
                    '-movflags','+faststart',str(DEST/(title+'.mp4'))]
        subprocess.run(command,check=True,capture_output=True)
        clips.append({'file':title+'.mp4','frames':len(frames),'fps':15,'command':command})
    with zipfile.ZipFile(DEST/'runtime-traces.zip','w',compression=zipfile.ZIP_DEFLATED) as archive:
        for label,run in runs.items(): archive.write(BASE/run/'manifest.json',label+'-manifest.json')
    for name in ('baseline-final-receipt.json','candidate-receipt.json','corrected-receipt.json',
                 'baseline-final.log','candidate.log','corrected.log','user-preservation.json'):
        shutil.copy2(BASE/name,DEST/name)
    summary = {'baseline':'17271f6a4b5b3f9b4347c1ac11bb4ba57df7ef99','human_approved':False,
               'matched_frames':len(matched),'control_frames':len(controls),
               'controls_pixel_identical':not control_differences,
               'control_differences':control_differences,'all_rendered_uniforms_match':True,
               'all_raw_hashes_verified':True,'views':selected,'clips':clips}
    (DEST/'review.json').write_text(json.dumps(summary,indent=2)+'\n')
    (DEST/'frame-comparison.json').write_text(json.dumps(matched,indent=2)+'\n')
    print('PACKET_CREATED', DEST, 'identical controls', len(controls)-len(control_differences), '/', len(controls))


if __name__ == '__main__':
    if sys.argv[1] == 'package': package()
    elif sys.argv[1] == 'controls': run(sys.argv[2], controls=True)
    else: run(sys.argv[1])
