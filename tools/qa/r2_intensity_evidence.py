"""Bounded flood preview runner. Never overwrite a run or accepted packet."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / 'artifacts/qa/visual/r2-intensity-20261011'
ENGINE = ROOT / '.tools/godot/Godot_v4.7.1-stable_win64_console.exe'

def run(kind, name):
    BASE.mkdir(parents=True, exist_ok=True)
    log = BASE / (name + '.log')
    if log.exists():
        raise SystemExit('Refusing overwrite')
    scripts = {'preview': 'flood_intensity_preview', 'boundary': 'chasm_water_boundary_test',
               'gpu': 'chasm_water_gpu_test', 'startup': 'chasm_water_startup_test'}
    command = [str(ENGINE), '--path', str(ROOT), '--audio-driver', 'Dummy', '--fixed-fps', '60',
               '--log-file', str(log), '--script', 'tests/integration/' + scripts[kind] + '.gd']
    if kind in ('boundary', 'startup'):
        command.append('--headless')
    env = os.environ.copy()
    env['SHORE_CAPTURE_COMMIT'] = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    env['SHORE_FLOOD_OUT'] = 'res://artifacts/qa/visual/r2-intensity-20261011/' + name
    env['SHORE_R2_RESULT'] = 'res://artifacts/qa/visual/r2-intensity-20261011/' + name + '-result.json'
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

if __name__ == '__main__':
    run(*sys.argv[1:])
