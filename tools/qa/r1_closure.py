"""Run existing R1 checks serially with isolated, provenance-recorded outputs."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
ENGINE = ROOT / '.tools/godot/Godot_v4.7.1-stable_win64_console.exe'
RUN = ROOT / 'artifacts/qa/r1-close-20261011'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def run(name, script, graphical=False, args=(), performance=False):
    out = RUN / name
    out.mkdir(parents=True, exist_ok=False)
    start = datetime.now(timezone.utc).isoformat()
    command = [str(ENGINE), '--path', str(ROOT), '--audio-driver', 'Dummy',
               '--log-file', str(out / 'engine.log')]
    if not graphical:
        command += ['--headless']
    if not performance:
        command += ['--fixed-fps', '60']
    else:
        command += ['--fullscreen', '--resolution', '1920x1080']
    provenance = {}
    if script:
        original = (ROOT / script).read_bytes()
        source = original.decode('utf-8').replace('\r\n', '\n')
        prefix = 'res://' + out.relative_to(ROOT).as_posix() + '/output/'
        isolated = source.replace('res://artifacts/qa/', prefix)
        # Only output/history paths differ; assertions, views and runtime settings do not.
        assert isolated.replace(prefix, 'res://artifacts/qa/') == source
        test_path = out / Path(script).name
        test_path.write_text(isolated, encoding='utf-8', newline='\n')
        for folder in ['r1-seventh/history', 'r1-heavy-taper/history', 'r1-repair/history', 'r1-sixth']:
            (out / 'output' / folder).mkdir(parents=True, exist_ok=True)
        for folder, commit in [('r1-seventh', '94af7e8'), ('r1-heavy-taper', 'a8f221f'), ('r1-repair', '5e5f032')]:
            data = subprocess.check_output(['git', 'show', commit + ':src/world/lighthouse_system.gd'], cwd=ROOT)
            baseline = data.decode('utf-8').replace('class_name ShoreLighthouse', '')
            (out / 'output' / folder / 'history/baseline_lighthouse.gd').write_text(baseline, encoding='utf-8')
        provenance = {'original': script, 'original_sha256': sha(original),
                      'executed_sha256': sha(test_path.read_bytes()), 'rewrite': 'Only res://artifacts/qa/ prefix',
                      'isolated_prefix': prefix, 'historical_baselines': {'rest': '94af7e8', 'heavy': 'a8f221f', 'repair': '5e5f032'}}
        command += ['-s', str(test_path)]
    if args:
        command += ['--', *args]
    env = os.environ.copy()
    env['SHORE_CAPTURE_COMMIT'] = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    with (out / 'stdout.log').open('w', encoding='utf-8') as log:
        try:
            result = subprocess.run(command, cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT, timeout=600)
            code = result.returncode
        except subprocess.TimeoutExpired:
            code = 'timeout'
    receipt = {'name': name, 'started_at': start, 'ended_at': datetime.now(timezone.utc).isoformat(),
               'source_commit': env['SHORE_CAPTURE_COMMIT'],
               'tracked_dirty': bool(subprocess.check_output(['git', 'diff', 'HEAD', '--name-only'], cwd=ROOT).strip()),
               'lighthouse_source_sha256': sha((ROOT / 'src/world/lighthouse_system.gd').read_bytes()),
               'command': command, 'exit': code, 'provenance': provenance}
    (out / 'run.json').write_text(json.dumps(receipt, indent=2) + '\n', encoding='utf-8')
    lines = (out / 'stdout.log').read_text(encoding='utf-8').splitlines()
    signals = [line for line in lines if any(x in line for x in ['PASS', 'FAIL', 'ERROR:', 'PERF_'])]
    print(json.dumps({'name': name, 'exit': code, 'signals': signals[-12:]}, ensure_ascii=False), flush=True)


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('name')
    p.add_argument('--script')
    p.add_argument('--graphical', action='store_true')
    p.add_argument('--performance', action='store_true')
    p.add_argument('args', nargs='*')
    a = p.parse_args()
    run(a.name, a.script, a.graphical, a.args, a.performance)
