"""Bounded flood preview runner. Never overwrite a run or accepted packet."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import shutil
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / 'artifacts/qa/visual/r2-intensity-20261011'
ENGINE = ROOT / '.tools/godot/Godot_v4.7.1-stable_win64_console.exe'

def run(kind, name):
    BASE.mkdir(parents=True, exist_ok=True)
    log = BASE / (name + '.log')
    if log.exists():
        raise SystemExit('Refusing overwrite')
    scripts = {'preview': 'flood_intensity_preview', 'finale': 'flood_intensity_preview', 'stills': 'flood_intensity_preview', 'boundary': 'chasm_water_boundary_test',
               'gpu': 'chasm_water_gpu_test', 'startup': 'chasm_water_startup_test', 'motion-revision': 'water_motion_revision_preview', 'contact': 'water_motion_contact_probe'}
    command = [str(ENGINE), '--path', str(ROOT), '--audio-driver', 'Dummy', '--fixed-fps', '60',
               '--log-file', str(log), '--script', 'tests/integration/' + scripts[kind] + '.gd']
    if kind in ('boundary', 'startup', 'contact'):
        command.append('--headless')
    env = os.environ.copy()
    env['SHORE_CAPTURE_COMMIT'] = os.environ.get('SHORE_REFERENCE_COMMIT') or subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    if kind == 'finale': env['SHORE_FINALE_ONLY'] = '1'
    if kind == 'stills': env['SHORE_STILLS_ONLY'] = '1'
    env['SHORE_FLOOD_OUT'] = 'res://' + BASE.relative_to(ROOT).as_posix() + '/' + name
    env['SHORE_R2_RESULT'] = env['SHORE_FLOOD_OUT'] + '-result.json'
    hashes = {str(p.relative_to(ROOT)).replace('\\', '/'): hashlib.sha256(p.read_bytes()).hexdigest()
              for folder in ('src', 'shaders') for p in (ROOT / folder).rglob('*') if p.is_file()}
    started = datetime.now(timezone.utc).isoformat()
    result = subprocess.run(command, cwd=ROOT, env=env, capture_output=True, text=True, timeout=240)
    (BASE / (name + '-stdout.txt')).write_text(result.stdout + result.stderr, encoding='utf8')
    (BASE / (name + '-receipt.json')).write_text(json.dumps({'command': command,
        'source_commit': env['SHORE_CAPTURE_COMMIT'], 'source_sha256': hashes,
        'tracked_diff': subprocess.check_output(['git', 'diff', 'HEAD', '--name-only'], cwd=ROOT, text=True),
        'started_utc': started, 'finished_utc': datetime.now(timezone.utc).isoformat(),
        'exit': result.returncode}, indent=2)+'\n', encoding='utf8')
    print(result.stdout[-1800:], result.stderr[-1000:])
    raise SystemExit(result.returncode)

def package(name):
    from PIL import Image, ImageDraw, ImageChops
    source = BASE / name
    baseline = BASE / 'baseline'
    dest = ROOT / 'docs/reviews/r2-flood-intensity'
    dest.mkdir(parents=True, exist_ok=False)
    manifests = {label: json.loads((folder / 'manifest.json').read_text())
                 for label, folder in [('baseline', baseline), ('candidate', source)]}
    refreshed = BASE / 'baseline-stills'
    if refreshed.exists():
        fresh = json.loads((refreshed / 'manifest.json').read_text())
        manifests['baseline']['frames'][:12] = fresh['frames']
        manifests['baseline']['matched_stills_source'] = 'baseline-stills-manifest.json; corrected idle response_age=-1, actual baseline runtime'
        shutil.copy2(refreshed / 'manifest.json', dest / 'baseline-stills-manifest.json')
    checks = []
    for label, folder in [('baseline', baseline), ('candidate', source)]:
        for frame in manifests[label]['frames']:
            frame_folder = refreshed if label == 'baseline' and (refreshed / frame['file']).exists() else folder
            assert hashlib.sha256((frame_folder / frame['file']).read_bytes()).hexdigest() == frame['sha256']
            if not frame['file'].startswith(('wave-', 'lift-', 'crossing-')):
                shutil.copy2(frame_folder / frame['file'], dest / (label+'-'+frame['file']))
        (dest / (label+'-manifest.json')).write_text(json.dumps(manifests[label], indent=2)+'\n')
    for a, b in zip(manifests['baseline']['frames'][:12], manifests['candidate']['frames'][:12]):
        assert a['file'] == b['file']
        err = max(abs(x-y) for x, y in zip(a['state']['camera'], b['state']['camera']))
        checks.append({'view': a['file'], 'camera_max_error': err,
                       'baseline_age': a['state']['ritual_age'], 'candidate_age': b['state']['ritual_age'],
                       'baseline_rise': a['state']['rise'], 'candidate_rise': b['state']['rise'],
                       'normalized_progress_error': abs(a['state']['normalized_progress']-b['state']['normalized_progress'])})
        assert err < 0.00002 and a['state']['fov'] == b['state']['fov']
    rows = [('01-rest-chamber.png', 'Resting chamber'), ('02-route-rise-06.png', 'Early rise / same 6 m'),
            ('02-route-rise-12.png', 'Middle rise / same 12 m'), ('07-near-surge.png', 'Near surface / same progress'),
            ('05-shallow.png', 'Shallow immersion'), ('06-deep.png', 'Deep immersion'),
            ('08-finale.png', 'Late lighthouse / same progress'), ('recovery.png', 'Recovery after 42 s / 37 s')]
    for label, folder in [('baseline', baseline), ('candidate', source)]:
        last = [f for f in manifests[label]['frames'] if f['file'].startswith('lift-')][-1]['file']
        shutil.copy2(folder / last, dest / (label+'-recovery.png'))
    sheet = Image.new('RGB', (960, len(rows)*294), 'black')
    draw = ImageDraw.Draw(sheet)
    for row, (file, title) in enumerate(rows):
        for col, label in enumerate(('baseline', 'candidate')):
            sheet.paste(Image.open(dest / (label+'-'+file)), (col*480, row*294+24))
            draw.text((col*480+6, row*294+6), label.upper()+' | '+title, fill='white')
    sheet.save(dest / 'comparison.png')
    ffmpeg = shutil.which('ffmpeg')
    if not ffmpeg:
        raise SystemExit('ffmpeg unavailable')
    motion_checks = []
    for prefix, start, count, title in [('wave', 0, 61, 'waves'), ('lift', 90, 180, 'player-lift'),
                                       ('crossing', 45, 106, 'surface-crossing'), ('lift', 0, 600, 'ritual-complete')]:
        command = [ffmpeg, '-hide_banner', '-loglevel', 'error', '-n', '-framerate', '15',
                   '-start_number', str(start), '-i', str(source / (prefix+'-%03d.png')),
                   '-frames:v', str(count), '-c:v', 'libx264', '-crf', '16', '-pix_fmt', 'yuv420p',
                   '-movflags', '+faststart', str(dest / (title+'.mp4'))]
        subprocess.run(command, check=True, capture_output=True)
        motion_checks.append({'file': title+'.mp4', 'raw_prefix': prefix, 'start_frame': start,
                              'frames': count, 'fps': 15, 'command': command})
    # Lossless native wave animation plus a small keyframe sheet for inspection.
    frames = [Image.open(source / ('wave-%03d.png' % i)).convert('RGB') for i in range(61)]
    frames[0].save(dest / 'waves.webp', save_all=True, append_images=frames[1:], duration=67, loop=0, lossless=True)
    decoded = Image.open(dest / 'waves.webp')
    assert decoded.n_frames == len(frames)
    for i, raw in enumerate(frames):
        decoded.seek(i)
        assert ImageChops.difference(decoded.convert('RGB'), raw).getbbox() is None
    keys = Image.new('RGB', (960, 3*294), 'black')
    kd = ImageDraw.Draw(keys)
    for row, prefix in enumerate(('wave', 'lift', 'crossing')):
        selected = (0, 60) if prefix == 'wave' else ((90, 270) if prefix == 'lift' else (45, 150))
        for col, index in enumerate(selected):
            keys.paste(Image.open(source / ('%s-%03d.png' % (prefix, index))), (col*480, row*294+24))
            kd.text((col*480+6, row*294+6), '%s frame %s' % (prefix, index), fill='white')
    keys.save(dest / 'motion-keys.png')
    for stem in ['candidate-boundary', 'final-boundary', 'final-gpu', 'final-startup', 'baseline', 'baseline-stills', 'candidate-first', name]:
        for suffix in ['.log', '-receipt.json', '-result.json']:
            p = BASE / (stem+suffix)
            if p.exists(): shutil.copy2(p, dest / p.name)
    for file in ('static-checks.txt', 'python-checks.txt', 'preservation.json'):
        if (BASE / file).exists(): shutil.copy2(BASE / file, dest / file)
    (dest / 'packet-checks.json').write_text(json.dumps({'matched_views': checks, 'motion': motion_checks,
        'wave_webp_lossless': True, 'raw_hashes_verified': True, 'wall_seal_passed': False,
        'human_approved': False}, indent=2)+'\n')
    seal_packet(dest)
    print('PACKET_CREATED', dest, 'bytes=', sum(p.stat().st_size for p in dest.iterdir()))

def seal_packet(dest):
    # Match the repository's text=auto LF blobs, leaving all media byte-exact.
    for p in dest.iterdir():
        if p.suffix in ('.json', '.txt', '.log', '.md'):
            p.write_bytes(p.read_bytes().replace(b'\r\n', b'\n'))
    hashes = {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in dest.iterdir()
              if p.is_file() and p.name != 'hashes.json'}
    (dest / 'hashes.json').write_bytes((json.dumps(hashes, indent=2)+'\n').encode())

def baseline_reference(kind):
    # Serial reference-only capture in the one project root. Exact byte rollback
    # in finally; no branch switch, reset, second checkout or runtime ownership.
    revision = '9c3e5b18ea97680ceca56b88c04ecb5fdf44615b'
    paths = subprocess.check_output(['git', 'diff', revision, '--name-only', '--', 'src', 'shaders'], text=True).splitlines()
    backup = {p: (ROOT / p).read_bytes() for p in paths}
    try:
        for p in paths:
            (ROOT / p).write_bytes(subprocess.check_output(['git', 'show', revision+':'+p]))
        os.environ['SHORE_REFERENCE_COMMIT'] = revision
        run(kind, 'baseline-'+kind)
    finally:
        for p, data in backup.items():
            (ROOT / p).write_bytes(data)
        os.environ.pop('SHORE_REFERENCE_COMMIT', None)

if __name__ == '__main__':
    if sys.argv[1] == 'package': package(sys.argv[2])
    elif sys.argv[1] in ('baseline-finale', 'baseline-stills'): baseline_reference(sys.argv[1].removeprefix('baseline-'))
    else: run(*sys.argv[1:])
