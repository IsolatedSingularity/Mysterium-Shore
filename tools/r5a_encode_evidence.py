"""Encode renderer captures at their recorded wall-clock timing, using installed FFmpeg."""
import json
import shutil
import subprocess
import sys
from pathlib import Path
root = Path(__file__).resolve().parents[1]
folder = root / ('artifacts/r5a-review/ascent-motion' if '--ascent' in sys.argv else 'artifacts/r5a-review/motion')
rows = json.loads((folder / 'frames.json').read_text())
encoder = shutil.which('ffmpeg')
if not encoder:
    raise SystemExit('Existing FFmpeg not found; no dependency installed')
for clip in sorted({r['clip'] for r in rows}):
    selected = [r for r in rows if r['clip'] == clip]
    lines = []
    for i, row in enumerate(selected):
        duration = ((selected[i+1]['elapsed_ms'] - row['elapsed_ms']) / 1000 if i+1 < len(selected) else .033)
        lines += ["file '" + row['file'] + "'", 'duration ' + str(duration)]
    listing = folder / (clip + '.ffconcat')
    listing.write_text('\n'.join(lines) + '\n')
    subprocess.run([encoder, '-hide_banner', '-loglevel', 'error', '-n', '-f', 'concat', '-safe', '0', '-i', str(listing), '-fps_mode', 'vfr', '-c:v', 'libx264', '-crf', '19', '-pix_fmt', 'yuv420p', str(folder / (clip + '.mp4'))], check=True)
    print(clip, 'frames', len(selected), 'wall_ms', selected[-1]['elapsed_ms']-selected[0]['elapsed_ms'])
