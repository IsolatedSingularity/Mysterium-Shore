"""Package fixed renderer pairs and timestamped panorama; no runtime dependencies."""
from pathlib import Path
import json
import math
import re
import subprocess
import zipfile
from PIL import Image, ImageDraw, ImageChops

ROOT = Path(__file__).resolve().parents[2]
QA = ROOT / 'artifacts/qa/r2-skyline'
OUT = ROOT / 'docs/reviews/r2-aftermath-composition'
VIEWS = QA / 'views-04'
PAN = QA / 'pan-02'


def sheet(name, items):
    out = Image.new('RGB', (960, 290*((len(items)+1)//2)))
    draw = ImageDraw.Draw(out)
    for i, (label, path) in enumerate(items):
        im = Image.open(path)
        assert im.size == (480, 270) and im.convert('L').getextrema()[1] > 30
        x, y = i % 2*480, i//2*290
        out.paste(im, (x, y+20))
        draw.text((x+5, y+3), label, fill='white')
    out.save(OUT/name)


def mask(parts):
    out = Image.new('1', (480, 270))
    draw = ImageDraw.Draw(out)
    for part in parts:
        for triangle in part['triangles']:
            draw.polygon([tuple(p) for p in triangle], fill=1)
    return out


def pixels(im):
    return im.convert('L').histogram()[255]


def main():
    OUT.mkdir(exist_ok=True)
    manifest = json.loads((VIEWS/'manifest.json').read_text())
    assert manifest['passed']
    assert all(f['fov'] == 69 for f in manifest['frames'])
    names = ['respawn-gap', 'respawn-cluster', 'road-blackened', 'road-lean',
             'road-east', 'respawn-principal', 'road-horizon']
    sheet('fixed-comparisons.png', [(n+' '+v, VIEWS/(n+'-'+v+'.png'))
          for n in names for v in ['baseline', 'candidate']])
    sheet('reveal-samples.png', [('Reveal age '+str(a)+' s', VIEWS/('emergence-%02d.png'%a))
          for a in [1, 4, 7, 10, 14, 17]])
    sheet('gap-reveal-pairs.png', [(f'Gap reveal {a}s {v}', VIEWS/(f'gap-emergence-{a:02d}-{v}.png'))
          for a in [1, 7, 17] for v in ['baseline', 'candidate']])
    measures = {}
    for n in names:
        pair = [f for f in manifest['frames'] if f['file'].startswith(n+'-')]
        assert len(pair) == 2 and pair[0]['eye'] == pair[1]['eye']
        for v in ['baseline', 'candidate']:
            g = json.loads((VIEWS/(n+'-'+v+'-projection.json')).read_text())
            proxies, principal = mask(g['proxy']), mask(g['principal'])
            overlaps = ImageChops.logical_and(proxies, principal)
            measures[n+'-'+v] = {
                'proxy_screen_percent': round(pixels(proxies)/1296, 3),
                'principal_overlap_percent': round(pixels(overlaps)/1296, 3),
                'proxy_pixels_by_tower': [pixels(mask([p])) for p in g['proxy']],
                'near_plane_excluded_triangles': sum(p['near_clipped_triangles'] for p in g['proxy']),
            }
    old = (OUT/'baseline-horizon.txt').read_text()
    new = (ROOT/'src/world/horizon_lighthouses.gd').read_text()
    specs = lambda s: [tuple(map(float, x.split(','))) for x in re.findall(r'Vector4\(([^)]+)\)', s)]
    before, after = specs(old), specs(new)
    ids = [0, 1, 3, 4, 6, 7, 10, 11]
    controls = []
    for spec, identity in zip(after, ids):
        prior = before[identity]
        assert spec[2:] == prior[2:] and spec[1] > prior[1]
        controls.append({'original_id': identity, 'before': prior, 'after': spec,
                         'width_degrees_before': math.degrees(2*math.atan(prior[3]/prior[1])),
                         'width_degrees_after': math.degrees(2*math.atan(spec[3]/spec[1]))})
    measures['controls'] = controls
    measures['method'] = ('Union of projected mesh triangles clipped to 480x270; geometry-only occupancy, '
                          'not fog/terrain/material visibility. Near-plane crossing triangles excluded. '
                          'Principal includes rendered mesh hierarchy; compare actual frames for composition.')
    (OUT/'measurements.json').write_text(json.dumps(measures, indent=2)+'\n')
    frames = json.loads((PAN/'timing.json').read_text())['frames']
    concat = QA/'panorama.ffconcat'
    lines = ['ffconcat version 1.0']
    for i, frame in enumerate(frames):
        duration = frames[i+1]['elapsed']-frame['elapsed'] if i+1 < len(frames) else 1/15
        lines += ["file '%s'" % (PAN/frame['file']).as_posix(), 'option framerate 1000', f'duration {duration:.6f}']
    concat.write_text('\n'.join(lines)+'\n')
    subprocess.run(['ffmpeg', '-v', 'error', '-nostdin', '-n', '-itsoffset', str(frames[0]['elapsed']),
                    '-safe', '0', '-f', 'concat', '-i', str(concat), '-i', str(PAN/'Master.wav'),
                    '-vf', 'fps=30,scale=960:540:flags=neighbor', '-c:v', 'libx264', '-crf', '20',
                    '-preset', 'fast', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k',
                    '-movflags', '+faststart', '-shortest', str(OUT/'aftermath-reveal-panorama.mp4')], check=True)
    pan_frames = [f for f in frames if f['stage'] == 'aftermath-pan-360']
    selected = [pan_frames[round(i*(len(pan_frames)-1)/7)] for i in range(8)]
    sheet('panorama-keyframes.png', [(f"Pan {i*360/7:.0f} degrees", PAN/f['file']) for i, f in enumerate(selected)])
    with zipfile.ZipFile(OUT/'evidence-traces.zip', 'w', zipfile.ZIP_DEFLATED) as z:
        for directory in [VIEWS, PAN]:
            for p in directory.glob('*.json'): z.write(p, p.relative_to(QA))
        for p in QA.glob('*.log'): z.write(p, p.name)
    print(json.dumps({k: v for k, v in measures.items() if k not in ['controls', 'method']}, indent=2))


if __name__ == '__main__':
    main()
