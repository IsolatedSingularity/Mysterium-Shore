"""Summarize retained measurements and independently verify protected files.

Read-only outside this task's evidence directory. Never traverses the protected
Horror-Audio authoring copy. Does not regenerate or replace startup evidence.
"""
import hashlib
import json
import math
import pathlib
import subprocess

TASK = pathlib.Path(__file__).resolve().parents[2]
ROOT = TASK.parent.parent
OUT = TASK / 'docs/reviews/r4-b-atmosphere-20261016'
RAW = TASK / 'artifacts/qa/r4b'

def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()

def git(*args, cwd=ROOT):
    return subprocess.check_output(['git', *args], cwd=cwd).decode().strip()

def quantile(values, q):
    values = sorted(values)
    return round(values[max(0, math.ceil(q * len(values)) - 1)], 4)

summary = {}
for name in ['installed-native-01', 'source-first', 'candidate-first',
             'candidate-warmup-first', 'candidate-cache-disabled']:
    path = RAW / name / 'profile.json'
    data = json.loads(path.read_text())
    groups = []
    for repeat in sorted({r[0] for r in data['frames']}):
        for section in dict.fromkeys(r[1] for r in data['frames']):
            rows = [r for r in data['frames'] if r[0] == repeat and r[1] == section]
            group = {'pass': repeat, 'section': section, 'frames': len(rows)}
            for key, col in [('wall_ms', 3), ('process_ms', 4), ('physics_ms', 5),
                             ('render_cpu_ms', 6), ('render_gpu_ms', 7), ('draws', 8)]:
                values = [r[col] for r in rows]
                group[key] = {label: quantile(values, q) for label, q in
                              [('p50', .50), ('p95', .95), ('p99', .99), ('max', 1)]}
            group['over_16_67_ms'] = sum(r[3] > 16.67 for r in rows)
            group['over_33_33_ms'] = sum(r[3] > 33.33 for r in rows)
            groups.append(group)
    summary[name] = {'raw_sha256': sha(path), 'info': data['info'], 'groups': groups,
                     'largest_frames': sorted(data['frames'], key=lambda r: r[3], reverse=True)[:20]}
(OUT / 'performance-summary.json').write_text(json.dumps(summary, indent=2) + '\n')
lines = ['# R4-B measured traversal', '',
         'Milliseconds, nearest-rank percentiles. Pass 0 = first traversal in that process; pass 1 = repeat.',
         'Normal controller input; explicit relocation between sections. No encoding during measurements.',
         'Driver cache retained throughout. Only candidate-cache-disabled disables Godot disk shader cache.',
         'This is not a clean-driver-cache experiment. CPU/GPU monitor samples are asynchronous and do not sum to wall time.', '',
         '| Run/pass/section | frames | median | p95 | p99 | max | >16.67 | >33.33 | draw p50 | CPU/GPU render p50 |',
         '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
for name, data in summary.items():
    for g in data['groups']:
        w = g['wall_ms']
        lines.append(f"| {name}/{g['pass']}/{g['section']} | {g['frames']} | {w['p50']:.2f} | {w['p95']:.2f} | {w['p99']:.2f} | {w['max']:.2f} | {g['over_16_67_ms']} | {g['over_33_33_ms']} | {g['draws']['p50']:.0f} | {g['render_cpu_ms']['p50']:.2f}/{g['render_gpu_ms']['p50']:.2f} |")
(OUT / 'PERFORMANCE.md').write_text('\n'.join(lines) + '\n', encoding='utf-8', newline='\n')

startup = json.loads((OUT / 'startup-audit.json').read_text())
receipt = ROOT / 'artifacts/storage-cleanup-20261016'
protected = json.loads((receipt / 'protected-after.json').read_text())
hashes = {name: sha(ROOT / name) if (ROOT / name).is_file() else None for name in protected}
archive_rows = []
for row in json.loads((receipt / 'logs.json').read_text()):
    p = pathlib.Path(row['archive'])
    actual = sha(p)
    archive_rows.append({'path': str(p), 'expected': row['archive_sha256'], 'actual': actual,
                         'matches': actual == row['archive_sha256']})
installed = {name: sha(ROOT / name) for name in startup['installed_hashes']}
root_status = git('status', '--porcelain=v1')
preservation = {'root_head': git('rev-parse', 'HEAD'), 'root_branch': git('branch', '--show-current'),
                'root_status': root_status,
                'root_status_equal_start': root_status == startup['root_status'].strip(),
                'root_head_equal_start': git('rev-parse', 'HEAD') == startup['root_head'],
                'protected_checked': len(hashes),
                'protected_mismatches': [n for n in protected if protected[n] != hashes[n]],
                'protected_hashes': hashes, 'archives': archive_rows,
                'installed_hashes': installed,
                'installed_hashes_equal_start': installed == startup['installed_hashes'],
                'limits': 'Archive compressed hashes verified; decompression not repeated. No inspection or operation on remaining nested Horror Audio material. Cleanup removal totals remain receipt-derived, not a new disk census.'}
(OUT / 'preservation-final.json').write_text(json.dumps(preservation, indent=2) + '\n')
print(json.dumps({k: preservation[k] for k in ['protected_checked', 'protected_mismatches',
                 'root_head_equal_start', 'root_status_equal_start', 'installed_hashes_equal_start']}))
