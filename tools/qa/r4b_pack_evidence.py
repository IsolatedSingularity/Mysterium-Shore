"""Copy this task's compact evidence into its review packet; originals are retained."""
import array
import hashlib
import json
import math
import pathlib
import shutil
import subprocess

TASK = pathlib.Path(__file__).resolve().parents[2]
RAW = TASK / 'artifacts/qa/r4b'
OUT = TASK / 'docs/reviews/r4-b-atmosphere-20261016'

def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def copy(src, dst):
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.exists():
        if sha(src) != sha(dst):
            raise RuntimeError(f'Refusing to replace different evidence: {dst}')
    else:
        shutil.copy2(src, dst)

for name in ['installed-native-01', 'source-first', 'candidate-first',
             'candidate-warmup-first', 'candidate-cache-disabled']:
    copy(RAW / name / 'profile.json', OUT / 'evidence' / name / 'profile.json')
for name in ['baseline-views-02', 'candidate-views-01', 'candidate-views-02', 'installed-chasm']:
    for p in (RAW / name).glob('*'):
        if p.suffix in ['.json', '.png']:
            copy(p, OUT / 'media' / name / p.name)
for p in RAW.glob('*'):
    if p.is_file() and p.suffix in ['.json', '.log', '.png']:
        copy(p, OUT / 'evidence' / p.name)
copy(TASK / 'artifacts/qa/hydra-v6/duet.json', OUT / 'evidence/hydra-duet.json')

media = {}
lines = ['# R4-B native motion and audio, UNACCEPTED / TECHNICAL HOLD', '',
         'The integrated recordings use the configured production scene. Each has 480x270 video at 30 fps and the actual stereo game mix.',
         'MP4 is a review transcode; FLAC preserves the movie PCM losslessly. Original AVIs remain local.',
         'No subjective listening is claimed. Signal measurements do not certify sound quality or localization.', '',
         '[Intended video](media/intended-integrated.mp4) · [Conservative video](media/conservative-integrated.mp4)', '',
         '[Intended mix](media/intended-integrated-mix.flac) · [Conservative mix](media/conservative-integrated-mix.flac)', '',
         'Both runs use identical chapter starts, targets, FOV 69 and requested weather-clock samples (110 s squall, 5 s lull).',
         'Clocks then advance at 1x. Progression is held at zero and daylight at 0.26 for comparison. Wetness/film are explicitly staged at each chapter.',
         'Shader TIME, particles and evolving water are not pixel deterministic. Walking/swimming use normal controller input, so these trajectories are not exact frame matches.',
         'Fixed movie cadence does not demonstrate real-time smoothness. See PERFORMANCE.md for independent wall-clock measurements.', '',
         '| Chapter | Start (s) | Duration (s) | Input |', '|---|---:|---:|---|']
for setting in ['intended', 'conservative']:
    folder = RAW / f'media-{setting}-integrated'
    manifest = json.loads((folder / 'manifest.json').read_text())
    for p in folder.iterdir():
        if p.suffix in ['.png', '.json', '.log']:
            copy(p, OUT / 'media' / folder.name / p.name)
    probe = json.loads(subprocess.check_output(['ffprobe', '-v', 'error', '-show_streams', '-show_format', '-of', 'json', str(folder / 'native.avi')]))
    raw = subprocess.check_output(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-i', str(folder / 'native.avi'), '-vn', '-f', 's16le', '-acodec', 'pcm_s16le', '-'])
    samples = array.array('h', raw)
    audio_stream = next(s for s in probe['streams'] if s['codec_type'] == 'audio')
    sample_rate = int(audio_stream['sample_rate'])
    channels = int(audio_stream['channels'])
    def levels(values):
        peak = max(abs(v) for v in values)
        rms = math.sqrt(sum(v*v for v in values) / len(values))
        return {'peak_dbfs': round(20*math.log10(max(peak, 1)/32768), 3),
                'rms_dbfs': round(20*math.log10(max(rms, 1)/32768), 3),
                'full_scale_samples': sum(v in [-32768, 32767] for v in values)}
    chapters = []
    for c in manifest['chapters']:
        start = c['start_frame'] / 30
        duration = len(c['states'])
        begin = round(start * sample_rate) * channels
        end = round((start + duration) * sample_rate) * channels
        states = c['states']
        measured = {'chapter': c['chapter'], 'start_s': start, 'duration_s': duration,
                    'signal': levels(samples[begin:end]),
                    'rain_exposure_range': [min(s['rain_exposure'] for s in states), max(s['rain_exposure'] for s in states)],
                    'rain_range': [min(s['rain_intensity'] for s in states), max(s['rain_intensity'] for s in states)],
                    'wind_range': [min(s['wind_strength'] for s in states), max(s['wind_strength'] for s in states)],
                    'rain_source_db_range': [min(s['rain_source_db'] for s in states), max(s['rain_source_db'] for s in states)],
                    'wind_source_db_range': [min(s['wind_source_db'] for s in states), max(s['wind_source_db'] for s in states)],
                    'start_position': states[0]['position'], 'end_position': states[-1]['position']}
        chapters.append(measured)
        if setting == 'intended':
            lines.append(f"| {c['chapter']} | {start:.2f} | {duration} | {'normal movement' if c['ordinary_input'] else 'fixed camera'} |")
    media[setting] = {'native_sha256': sha(folder / 'native.avi'), 'native_local_path': str(folder / 'native.avi'),
                      'probe': probe, 'signal': levels(samples), 'chapters': chapters}

lines += ['', 'Measured full-mix audio:', '', '| Setting | Peak dBFS | RMS dBFS | Full-scale samples |', '|---|---:|---:|---:|']
for setting, value in media.items():
    s = value['signal']
    lines.append(f"| {setting} | {s['peak_dbfs']:.2f} | {s['rms_dbfs']:.2f} | {s['full_scale_samples']} |")
lines += ['', 'Chapter levels and live source gain/exposure measurements are in media-measurements.json. These include the complete game mix, not isolated weather stems.',
          'The generic-scene recordings under artifacts/qa/r4b/media-intended and media-conservative are invalid for integrated comparison and remain local; they were not silently overwritten.',
          'Static baseline-views-02 and candidate-views-02 use the same seven camera definitions. Their weather setter freezes clock labels without fully settling the profile; use the integrated clips for actual squall/lull evidence.',
          'The first material candidate is retained as candidate-views-01. One tint correction followed. No human acceptance is recorded.',
          'Native end frames and sampled movement frames were inspected. Coast visibility remains limited; the material junction is dark, hill framing is canopy-heavy and these clips do not prove a continuous exposure-to-roof threshold crossing.',
          'No further visual/audio adjustment was made after the technical stop.']
(OUT / 'MEDIA.md').write_text('\n'.join(lines) + '\n', encoding='utf-8', newline='\n')
(OUT / 'media-measurements.json').write_text(json.dumps(media, indent=2) + '\n')

base = '62b8e08a73742c7e4c6c0ff1046d95c30bea3875'
commit = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=TASK).decode().strip()
changed = subprocess.check_output(['git', 'diff', '--name-only', base, 'HEAD'], cwd=TASK).decode().splitlines()
tracked = subprocess.check_output(['git', 'ls-files', 'src', 'shaders', 'scenes', 'assets', 'project.godot', 'export_presets.cfg'], cwd=TASK).decode().splitlines()
hashes = {name: sha(TASK / name) for name in tracked if not name.endswith(('.uid', '.import'))}
proof = {'runtime_commit': commit, 'foundation': base, 'changed_committed_paths': changed,
         'runtime_sha256': hashes, 'unmodified_foundation_files': len([n for n in hashes if n not in changed]),
         'protected_owner_changes': [n for n in changed if n.startswith(('src/player/', 'src/world/lighthouse', 'src/world/hydra', 'src/audio/hydra', 'src/systems/shore_ritual', 'src/core/experience', 'src/world/old_b', 'src/world/chasm_water', 'src/world/red_sea', 'shaders/environment/ocean', 'shaders/environment/red_water'))]}
(OUT / 'source-manifest.json').write_text(json.dumps(proof, indent=2) + '\n')
print(json.dumps({'runtime_commit': commit, 'protected_owner_changes': proof['protected_owner_changes'], 'audio': {k:v['signal'] for k,v in media.items()}}))
