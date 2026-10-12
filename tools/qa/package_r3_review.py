"""Package unchanged renderer pixels and timestamped silent motion for R3 review."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

from PIL import Image, ImageDraw


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('baseline', 'candidate', 'motion', 'out'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=False)
    for label, source in [('baseline', args.baseline), ('candidate', args.candidate)]:
        dest = args.out / label
        dest.mkdir()
        for path in source.glob('*.png'):
            shutil.copy2(path, dest / path.name)
        shutil.copy2(source / 'manifest.json', dest / 'manifest.json')
    names = ['01-rim', '02-upper', '03-landing', '04-lower', '05-basin', '06-upward']
    overview = Image.new('RGB', (960, 900), '#11151a')
    draw = ImageDraw.Draw(overview)
    for i, name in enumerate(names):
        x, y = (i % 2) * 480, (i // 2) * 300
        draw.text((x + 8, y + 7), name + ' | R3 candidate', fill='white')
        overview.paste(Image.open(args.candidate / (name + '.png')), (x, y + 30))
    overview.save(args.out / 'candidate-overview.png')
    for page in range(2):
        sheet = Image.new('RGB', (960, 900), '#11151a')
        draw = ImageDraw.Draw(sheet)
        for row, name in enumerate(names[page * 3:page * 3 + 3]):
            for col, source in enumerate([args.baseline, args.candidate]):
                label = 'R2 baseline' if col == 0 else 'R3 candidate'
                draw.text((col * 480 + 8, row * 300 + 7), name + ' | ' + label, fill='white')
                sheet.paste(Image.open(source / (name + '.png')), (col * 480, row * 300 + 30))
        sheet.save(args.out / f'comparison-{page + 1}.png')
    before = json.loads((args.baseline / 'manifest.json').read_text())
    after = json.loads((args.candidate / 'manifest.json').read_text())
    assert [(f['file'], f['eye'], f['fov']) for f in before['frames']] == [
        (f['file'], f['eye'], f['fov']) for f in after['frames']]
    assert (args.candidate / '02-upper.png').read_bytes() == (args.candidate / '02-upper-repeat.png').read_bytes()
    motion = json.loads((args.motion / 'manifest.json').read_text())
    assert motion['passed'] and after['passed']
    frames = motion['frames']
    concat = args.motion / 'review-concat.txt'
    lines = []
    for index, frame in enumerate(frames):
        path = (args.motion / frame['file']).resolve().as_posix()
        assert "'" not in path
        duration = 1 / 15
        if index + 1 < len(frames) and frames[index + 1]['stage'] == frame['stage']:
            duration = (frames[index + 1]['physics_tick'] - frame['physics_tick']) / 60
        lines.extend([f"file '{path}'", f'duration {duration:.8f}'])
    lines.append(lines[-2])
    concat.write_text('\n'.join(lines) + '\n')
    subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-f', 'concat',
                    '-safe', '0', '-i', str(concat), '-vf', 'scale=960:540:flags=neighbor',
                    '-c:v', 'libx264', '-crf', '19', '-pix_fmt', 'yuv420p', '-fps_mode',
                    'vfr', '-an', str(args.out / 'descent-return.mp4')], check=True)
    (args.out / 'motion-manifest.json').write_text(json.dumps(motion, indent=2) + '\n')
    print(f'R3_PACKET_PASS matched_views={len(after["frames"])} motion_frames={len(frames)}')


if __name__ == '__main__':
    main()
