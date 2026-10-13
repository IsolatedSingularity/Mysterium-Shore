"""Materialize exact canonical owners for the matched comparison harness."""
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
BASE = '0c1edd9e0bd76395917418bc0344c327e86a06b2'
out = ROOT/'artifacts/qa/aftermath-lighthouse/history'
out.mkdir(parents=True, exist_ok=True)
for source, name in [('src/world/lighthouse_system.gd','baseline_lighthouse.gd'),
                     ('shaders/environment/lighthouse_monolith.gdshader','monolith.gdshader'),
                     ('shaders/effects/lighthouse_beam.gdshader','beam.gdshader')]:
    text = subprocess.check_output(['git','show',BASE+':'+source],cwd=ROOT).decode()
    if name.endswith('.gd'):
        text = text.replace('class_name ShoreLighthouse\n','')
        text = text.replace('res://shaders/environment/lighthouse_monolith.gdshader',
                            'res://artifacts/qa/aftermath-lighthouse/history/monolith.gdshader')
        text = text.replace('res://shaders/effects/lighthouse_beam.gdshader',
                            'res://artifacts/qa/aftermath-lighthouse/history/beam.gdshader')
    target = out/name
    if target.exists() and target.read_text()!=text:
        raise RuntimeError(f'Preserve existing mismatched file: {target}')
    target.write_text(text)
print(BASE)
