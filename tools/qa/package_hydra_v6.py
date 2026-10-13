"""Package the single V6 candidate, preserving source-clock timing and raw gains."""
from pathlib import Path
import hashlib
import json
import math
import shutil
import subprocess
import wave
import zipfile
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).absolute().parents[2]
QA = ROOT / 'artifacts/qa/hydra-v6'
OUT = ROOT / 'docs/reviews/aftermath-hydra-v6'
V5 = ROOT.parent / 'hydra-v5-worktree'


def sheet(name, cells, columns=2):
    im = Image.new('RGB', (480 * columns, 292 * math.ceil(len(cells) / columns)), '#111820')
    draw = ImageDraw.Draw(im)
    for i, (label, path) in enumerate(cells):
        x, y = i % columns * 480, i // columns * 292
        im.paste(Image.open(path), (x, y + 22))
        draw.text((x + 4, y + 4), label, fill='white')
    im.save(OUT / name)


def summarize(folder, name):
    run = QA / folder
    data = json.loads((run / 'timing.json').read_text())
    frames = data['frames']
    timestamps = np.array([f['elapsed'] for f in frames])
    concat = ['ffconcat version 1.0']
    for i, frame in enumerate(frames):
        duration = timestamps[i + 1] - timestamps[i] if i + 1 < len(frames) else 1 / 30
        concat += ["file '" + (run / frame['file']).as_posix() + "'", 'option framerate 1000', f'duration {duration:.6f}']
    listing = QA / (name + '.ffconcat')
    listing.write_text('\n'.join(concat) + '\n')
    subprocess.run(['ffmpeg', '-v', 'error', '-nostdin', '-y', '-itsoffset', str(timestamps[0]), '-safe', '0', '-f', 'concat', '-i', str(listing), '-i', str(run / 'Master.wav'), '-vf', 'fps=30', '-c:v', 'libx264', '-crf', '18', '-preset', 'fast', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', '-shortest', str(OUT / (name + '.mp4'))], check=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-nostdin', '-y', '-i', str(run / 'Master.wav'), '-c:a', 'flac', str(OUT / (name + '.flac'))], check=True)
    with wave.open(str(run / 'Master.wav')) as wav:
        rate, channels = wav.getframerate(), wav.getnchannels()
        pcm = np.frombuffer(wav.readframes(wav.getnframes()), '<i2').astype(float) / 32768
    living = [f for f in frames if f['motion']['performance_stage'] == 'living']
    actions = [dict(), dict()]
    responses = []
    last = [None, None]
    counts = [0, 0]
    mixed = []
    voice_events = {}
    for f in frames:
        for event in f['vocal_performance'].get('events', []):
            voice_events[(event['time'], event['head'], event['kind'])] = event
    for f in living:
        minds = f['motion']['personas']['heads']
        if 0 in [m['optical'] for m in minds] and 2 in [m['optical'] for m in minds]:
            mixed.append(f['elapsed'])
        for h, mind in enumerate(minds):
            if mind['transitions'] != last[h]:
                actions[h][mind['state']] = actions[h].get(mind['state'], 0) + 1
            if mind['reaction_count'] > counts[h]:
                responses.append({'elapsed': f['elapsed'], 'file': f['file'], 'head': h, 'state': mind['state'], 'cause': mind['decision_cause'], 'reaction_count': mind['reaction_count'], 'senses': mind['senses'], 'other_state': minds[1-h]['state']})
            last[h] = mind['transitions']
            counts[h] = mind['reaction_count']
    selected = []
    for event in responses[:4]:
        selected.append((f"{event['elapsed']:.2f}s h{event['head']} {event['cause']}", run / event['file']))
    if mixed:
        f = min(living, key=lambda f: abs(f['elapsed'] - mixed[0] - 0.7))
        selected.append((f"{f['elapsed']:.2f}s natural mixed optics", run / f['file']))
    if selected:
        sheet(name + '-responses.png', selected)
    distinct = len({hashlib.sha256((run/f['file']).read_bytes()).hexdigest() for f in frames})
    db = lambda x: 20 * math.log10(max(x, 1e-12))
    result = {
        'source_commit': data['source_commit'], 'seed': data['seed'], 'view': data['view'],
        'frames': len(frames), 'distinct_frames': distinct,
        'source_fps': (len(frames)-1)/(timestamps[-1]-timestamps[0]),
        'max_gap_ms': float(np.diff(timestamps).max()*1000),
        'audio': {'rate': rate, 'channels': channels, 'peak_dbfs': db(max(abs(pcm))),
                  'rms_dbfs': db(np.sqrt(np.mean(pcm**2))), 'clipped_samples': int(np.count_nonzero(abs(pcm)>=32767/32768)),
                  'pre_limiter_peak_dbfs': db(data['pre_limiter_peak']), 'finite': data['float_mix_finite'],
                  'dropped_frames': data['dropped_audio_frames'], 'normalization': False, 'subjective_listening': 'Pending user'},
        'actions': actions, 'causal_responses': responses, 'natural_static_black_samples': len(mixed),
        'natural_static_black_first': mixed[0] if mixed else None,
        'voice_events': sorted(voice_events.values(), key=lambda e: e['time']),
        'crossing': data['crossing'], 'final_vocals': frames[-1]['vocal_performance'],
        'clamp_hits': frames[-1]['motion']['clamp_hits'],
        'limits': ['No subjective listening or localization acceptance.',
                   '30 fps container holds frames across measured source gaps; not proof of 30 distinct source frames per second.',
                   'Source timestamps retain real render/audio clock; audio-device onset latency not independently calibrated.',
                   'Causal events require advancing reaction_count; historical decision_cause alone is not an event.',
                   'Final ritual tick staged; coast additionally uses the existing fixed coast feet/bearing after recovery. Actors are not forced.']}
    (OUT / (name + '-measurements.json')).write_text(json.dumps(result, indent=2) + '\n')
    print(name, {k: result[k] for k in ['frames', 'source_fps', 'max_gap_ms', 'actions', 'natural_static_black_first', 'clamp_hits']})
    print('responses', len(responses), 'audio', result['audio'])
    return result


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    results = {name: summarize(folder, name) for folder, name in [('motion-final', 'road-rim-with-audio'), ('coast-final', 'coast-with-audio')]}
    cells = []
    for name in ['road-390', 'coast-420', 'rim-450']:
        cells += [('V5 '+name, V5/'artifacts/qa/hydra-v5/views-delivery'/(name+'.png')),
                  ('V6 '+name, QA/'views-final'/(name+'.png'))]
    sheet('fixed-comparisons.png', cells)
    sheet('visibility-diagnosis.png', [(name, QA/'visibility-diagnostic'/name) for name in ['coast-510.png', 'diagnostic-no-horizon.png']])
    fixed = json.loads((QA/'views-final/manifest.json').read_text())['frames']
    visibility = {}
    for view in ['road', 'coast', 'rim', 'principal', 'distant']:
        fs = [f for f in fixed if f['file'].startswith(view+'-')]
        visibility[view] = {'samples': len(fs), 'both_aabbs_fit': sum(all(c['complete_bounds'] for c in f['crowns']) for f in fs), 'both_vertex_bounds_fit': sum(all(c['complete_vertices'] for c in f['mesh_crowns']) for f in fs)}
    (OUT/'visibility.json').write_text(json.dumps(visibility, indent=2)+'\n')
    for source, target in [('safety-correction/persona-safety.json', 'safety.json'), ('duet.json', 'duet.json'), ('static.json', 'static.json'), ('preservation.json', 'preservation.json')]:
        shutil.copy2(QA/source, OUT/target)
    with zipfile.ZipFile(OUT/'evidence-traces.zip', 'w', zipfile.ZIP_DEFLATED) as archive:
        for folder in ['motion-final', 'coast-final', 'short-01']:
            archive.write(QA/folder/'timing.json', folder+'/timing.json')
        for folder in ['views-01', 'views-correction', 'views-final', 'visibility-diagnostic']:
            for path in (QA/folder).glob('*'):
                if path.suffix in ['.json', '.png']: archive.write(path, str(path.relative_to(QA)))
        for path in QA.glob('*.log'): archive.write(path, path.name)
        for path in [QA/'visibility_diagnostic.gd', ROOT/'artifacts/qa/hydra-v5/agency.json']:
            archive.write(path, path.name)
    print('visibility', visibility)


if __name__ == '__main__':
    main()
