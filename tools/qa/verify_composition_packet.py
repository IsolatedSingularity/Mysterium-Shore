"""Bounded evidence integrity, not architectural acceptance."""
import ast, hashlib, json, pathlib, re, subprocess
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
P = ROOT / 'docs/reviews/nihei-composition-20261015'
MAIN = ROOT.parents[1]
digest = lambda b: hashlib.sha256(b).hexdigest()
owners = ['src/world/' + n + '.gd' for n in ['abyss_system', 'descent_route', 'industrial_chasm', 'collector_gallery', 'ritual_breakoff', 'chasm_water_boundary', 'red_sea_state', 'water_interface']]
source = {}
for name in owners:
    current = (ROOT / name).read_bytes()
    base = subprocess.check_output(['git', 'show', 'd2ab015fcf9047a1c5485ebadac3a768d16b2737:' + name], cwd=ROOT)
    # Git may check text out as CRLF. Record raw identity and normalized equality separately.
    normal = lambda b: b.replace(b'\r\n', b'\n')
    source[name] = {'study_sha256': digest(current), 'base_git_blob_sha256': digest(base), 'normalized_matches_base': normal(current) == normal(base), 'root_sha256': digest((MAIN / name).read_bytes()) if (MAIN / name).exists() else None}
assert all(v['normalized_matches_base'] for v in source.values())
release = MAIN / 'artifacts/releases/windows'
receipt = json.loads((release / 'build-manifest.json').read_text())
installed = {'source_commit': receipt['source_commit'], 'runtime': receipt['runtime'], 'exe_sha256': digest((release / 'MysteriumShore.exe').read_bytes()), 'receipt_sha256': digest((release / 'build-manifest.json').read_bytes()), 'root_bat_sha256': digest((MAIN / 'Launch_Mysterium_Shore.bat').read_bytes())}
assert installed['exe_sha256'].upper() == receipt['sha256'].upper()
native = list((P / 'native').rglob('*.png'))
assert len(native) == 72 and all(Image.open(p).size == (480, 270) for p in native)
camera = json.loads((P / 'camera-equivalence.json').read_text())
assert all(v['frames'] == 18 and not v['camera_differences'] for v in camera.values())
preserved = {p.parent.name: json.loads(p.read_text()) for p in (P / 'native').rglob('preservation.json')}
assert all(v['records'] == 1565 and not v['changed'] for v in preserved.values())
links = re.findall(r'(?:src|href)="([^"#]+)"', (P / 'review.html').read_text(encoding='utf-8'))
missing = [x for x in links if not x.startswith(('https:', 'http:')) and not (P / x).is_file()]
assert not missing, missing
for script in (ROOT / 'tools/qa').glob('*composition*.py'):
    ast.parse(script.read_text(encoding='utf-8'))
result = {'runtime_owner_source': source, 'installed': installed, 'native_png_count': len(native), 'native_dimensions': [480, 270], 'still_camera_equivalence': True, 'unchanged_preserved_records_per_runtime': 1565, 'missing_html_local_links': missing, 'python_syntax': 'PASS', 'html_interaction': 'NOT VERIFIED: browser local preview unavailable', 'artistic_status': 'HOLD', 'fit_status': 'HOLD: A and B contain documented conflicts'}
(P / 'packet-integrity.json').write_text(json.dumps(result, indent=2))
print({k: v for k, v in result.items() if k not in ['runtime_owner_source']})
