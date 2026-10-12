"""Bounded R2 checks and immutable capture packaging; no full ritual campaign."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import shutil
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / 'artifacts/qa/visual/r2-boundary-20261011'
ENGINE = ROOT / '.tools/godot/Godot_v4.7.1-stable_win64_console.exe'
BASELINE = '938ab18311e022e41d515f27e45b22e002ea0081'


def run(kind, name):
    BASE.mkdir(parents=True, exist_ok=True)
    log = BASE / (name + '.log')
    receipt = BASE / (name + '-receipt.json')
    if log.exists() or receipt.exists():
        raise SystemExit('Refusing evidence overwrite')
    scripts = {'boundary': 'chasm_water_boundary_test', 'startup': 'chasm_water_startup_test',
               'preview': 'chasm_water_preview', 'gpu': 'chasm_water_gpu_test'}
    command = [str(ENGINE), '--path', str(ROOT), '--audio-driver', 'Dummy',
               '--fixed-fps', '60', '--log-file', str(log),
               '--script', f'tests/integration/{scripts[kind]}.gd']
    if kind in ('boundary', 'startup'):
        command.append('--headless')
    if kind == 'preview':
        baseline = subprocess.check_output(['git', 'show', BASELINE + ':shaders/environment/red_tide.gdshader'], cwd=ROOT)
        path = BASE / 'baseline-red_tide.gdshader'
        if path.exists() and path.read_text().strip() != baseline.decode().strip():
            raise SystemExit('Unexpected baseline shader')
        path.write_bytes(baseline)
        command += ['--', '--run=' + name]
    env = os.environ.copy()
    env['SHORE_CAPTURE_COMMIT'] = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    env['SHORE_R2_RESULT'] = 'res://artifacts/qa/visual/r2-boundary-20261011/' + name + '-result.json'
    start = datetime.now(timezone.utc).isoformat()
    result = subprocess.run(command, cwd=ROOT, env=env, capture_output=True, text=True, timeout=300)
    (BASE / (name + '-stdout.txt')).write_text(result.stdout + result.stderr, encoding='utf8')
    receipt.write_text(json.dumps({'command': command, 'source_commit': env['SHORE_CAPTURE_COMMIT'],
        'started_utc': start, 'finished_utc': datetime.now(timezone.utc).isoformat(),
        'tracked_diff': subprocess.check_output(['git', 'diff', 'HEAD', '--name-only'], cwd=ROOT, text=True),
        'exit': result.returncode}, indent=2) + '\n', encoding='utf8')
    print(result.stdout[-5000:], result.stderr[-1000:])
    raise SystemExit(result.returncode)


def package(name):
    from PIL import Image, ImageChops, ImageDraw
    source = BASE / name
    dest = ROOT / 'docs/reviews/r2-chasm-water'
    dest.mkdir(parents=True, exist_ok=False)
    manifest = json.loads((source / 'manifest.json').read_text())
    frames = manifest['frames']
    stills = [r for r in frames if r.get('variant') == 'after']
    sheet = Image.new('RGB', (960, len(stills)*294), 'black')
    draw = ImageDraw.Draw(sheet)
    repeat_checks = []
    pair_counts = {}
    for row, rec in enumerate(stills):
        view = rec['view']
        for col, variant in enumerate(('before', 'after')):
            file = variant + '-' + view + '.png'
            image = Image.open(source / file).convert('RGB')
            repeat = Image.open(source / (variant+'-repeat-'+view+'.png')).convert('RGB')
            repeat_checks.append({'view': view, 'variant': variant,
                'pixel_identical': ImageChops.difference(image, repeat).getbbox() is None})
            shutil.copyfile(source / file,dest / file)
            sheet.paste(image, (col*480, row*294+24))
            draw.text((col*480+5,row*294+6), variant+' / '+view, fill='white')
        pair_counts[view] = sum(p != (0,0,0) for p in ImageChops.difference(
            Image.open(source/('before-'+view+'.png')).convert('RGB'),
            Image.open(source/('after-'+view+'.png')).convert('RGB')).getdata())
    sheet.save(dest / 'before-after.png')
    motion = [Image.open(source / r['file']).convert('RGB') for r in frames if r['variant']=='candidate-motion']
    assert ImageChops.difference(motion[0],motion[-1]).getbbox(), 'Motion evidence is static'
    motion[0].save(dest/'rising-water.webp', save_all=True, append_images=motion[1:],
                   duration=67, loop=0, lossless=True)
    keys = Image.new('RGB',(960,3*294),'black'); painter=ImageDraw.Draw(keys)
    for i, index in enumerate([0,12,24,36,48,60]):
        keys.paste(motion[index],((i%2)*480,(i//2)*294+24))
        painter.text(((i%2)*480+5,(i//2)*294+6),f'Ritual age {17+index/15:.2f} s',fill='white')
    keys.save(dest/'motion-keys.png')
    (dest/'manifest.json').write_bytes((source/'manifest.json').read_bytes())
    (dest/'comparison.json').write_text(json.dumps({'repeat_checks':repeat_checks,'changed_pixels':pair_counts},indent=2)+'\n')
    hashes={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in dest.iterdir() if p.is_file()}
    (dest/'hashes.json').write_text(json.dumps(hashes,indent=2)+'\n')
    print(json.dumps({'repeats_identical':all(r['pixel_identical'] for r in repeat_checks),'changed_pixels':pair_counts}))


if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('kind',choices=['boundary','startup','preview','gpu','package'])
    parser.add_argument('name')
    args=parser.parse_args()
    package(args.name) if args.kind=='package' else run(args.kind,args.name)
