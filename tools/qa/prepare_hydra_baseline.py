"""Materialize the preserved 3c163b7 candidate for exact matched renderer views."""
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
BASE = '3c163b7a935d153cb37a7b93909ed72229f169aa'
OUT = ROOT/'artifacts/qa/hydra/history'
OUT.mkdir(parents=True, exist_ok=True)
mapping = {
    'src/world/lighthouse_system.gd': 'baseline_lighthouse.gd',
    'src/world/lighthouse_aftermath.gd': 'baseline_motion.gd',
    'shaders/environment/lighthouse_monolith.gdshader': 'baseline_monolith.gdshader',
}
for source, name in mapping.items():
    text = subprocess.check_output(['git', 'show', BASE+':'+source], cwd=ROOT).decode()
    if name == 'baseline_lighthouse.gd':
        text = text.replace('class_name ShoreLighthouse\n', '')
        for old, new in mapping.items():
            if old != source:
                text = text.replace('res://'+old, 'res://artifacts/qa/hydra/history/'+new)
    path = OUT/name
    if path.exists() and path.read_text() != text:
        raise RuntimeError(f'Preserve mismatched history file: {path}')
    path.write_text(text)
print(BASE)
