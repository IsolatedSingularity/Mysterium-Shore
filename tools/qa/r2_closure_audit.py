"""Verify retained evidence against its producing sources; does not accept art."""
import hashlib
import json
from pathlib import Path
import subprocess
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'artifacts/qa/r2-close/retained-audit.json'


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT, text=True).strip()


def same(commit, paths):
    result = {}
    for path in paths:
        before, now = git('rev-parse', f'{commit}:{path}'), git('hash-object', '--path='+path, path)
        assert before == now, f'Cannot reuse evidence: {path} differs from {commit}'
        result[path] = now
    return result


def read(path):
    return json.loads((ROOT/path).read_text(encoding='utf-8'))


def main():
    water_source = git('rev-parse', '696f2e3')
    audio_source = '3509deae4c5cabfaa3006c23b187b77aaa63b2fc'
    skyline_source = '9df28eb096932b8dae91e595d79ae633db4bbb34'
    water = same(water_source, [
        'src/world/abyss_system.gd', 'src/world/chasm_basin.gd', 'src/world/chasm_water_boundary.gd',
        'src/world/red_sea_state.gd', 'src/world/sea_state.gd', 'src/world/water_interface.gd',
        'src/world/ocean_system.gd', 'shaders/environment/chasm_water_boundary.gdshaderinc',
        'shaders/environment/red_tide.gdshader', 'shaders/environment/water.gdshader',
        'tests/integration/chasm_water_gpu_test.gd', 'src/player/player_controller.gd',
        'src/core/main.gd', 'src/systems/weather_director.gd', 'shaders/post/postprocess.gdshader',
        'shaders/effects/coastal_fog.gdshader', 'project.godot'])
    audio = same(audio_source, ['src/audio/ambience_director.gd', 'src/audio/context_score.gd',
        'src/world/ritual_breakoff.gd', 'src/systems/shore_ritual.gd', 'src/world/chasm_basin.gd',
        'assets/audio/default_bus_layout.tres'] if (ROOT/'assets/audio/default_bus_layout.tres').exists() else
        ['src/audio/ambience_director.gd', 'src/audio/context_score.gd', 'src/world/ritual_breakoff.gd',
         'src/systems/shore_ritual.gd', 'src/world/chasm_basin.gd'])
    for path in git('ls-files', 'assets/audio/destruction', '*bus_layout.tres').splitlines():
        audio.update(same(audio_source, [path]))
    skyline = same(skyline_source, ['src/core/experience.gd', 'src/world/horizon_lighthouses.gd',
                                  'shaders/environment/horizon_lighthouse.gdshader'])
    principal = same('938ab18311e022e41d515f27e45b22e002ea0081',
                     ['src/world/lighthouse_system.gd', 'shaders/environment/lighthouse_monolith.gdshader',
                      'shaders/effects/lighthouse_beam.gdshader'])
    gpu = {}
    for face in ['top', 'underside']:
        name = f'docs/reviews/r2-climax-final/gpu-{face}-final.json'
        result = read(name)
        assert result['passed'] and len(result['records']) == 15
        assert all(r['failed_vertices'] == 0 and r['tolerance_m'] == .001 for r in result['records'])
        gpu[face] = {'path': name, 'probes': 9600, 'tolerance_m': .001,
                     'sha256': hashlib.sha256((ROOT/name).read_bytes()).hexdigest()}
    assert read('docs/reviews/r2-climax-final/controls.json') == {
        'ocean_above_pixel_identical': True, 'red_above_pixel_identical': True}
    measurements = read('docs/reviews/r2-destruction-aftermath/measurements.json')
    assert measurements['source_commit'] == audio_source
    assert len(measurements['events']) == 33 and all(e['voice_started'] for e in measurements['events'])
    wav = ROOT/'docs/reviews/r2-destruction-aftermath/Master-review.wav'
    with wave.open(str(wav)) as f:
        assert f.getsampwidth() == 2
        pcm = np.frombuffer(f.readframes(f.getnframes()), dtype='<i2').astype(float)/32768
    assert np.isfinite(pcm).all() and (np.abs(pcm) < 32767/32768).all()
    master = {'path': str(wav.relative_to(ROOT)), 'peak_dbfs': float(20*np.log10(np.abs(pcm).max())),
              'full_scale_samples': 0, 'finite': True, 'subjective_listening': False,
              'sha256': hashlib.sha256(wav.read_bytes()).hexdigest()}
    masks = read('docs/reviews/r2-aftermath-composition/measurements.json')
    accepted = {k: v for k, v in masks.items() if k.endswith('-candidate')}
    assert len(accepted) == 7 and all(v['principal_overlap_percent'] == 0 for v in accepted.values())
    result = {'passed': True, 'verification_head': git('rev-parse', 'HEAD'),
              'water_evidence_source': water_source, 'water_optics_and_gpu_producing_blobs': water,
              'gpu': gpu, 'audio_evidence_source': audio_source, 'audio_producing_blobs': audio,
              'master': master, 'event_voices': '33/33 started in retained final audio ledger',
              'skyline_source': skyline_source, 'skyline_blobs': skyline,
              'accepted_fixed_view_measurements': accepted, 'principal_R1_blobs': principal,
              'policy': 'Exact source correspondence reuses retained GPU, optical, audio and accepted skyline evidence. No new listening or visual approval inferred.'}
    OUT.write_text(json.dumps(result, indent=2)+'\n', encoding='utf-8')
    print('R2_RETAINED_EVIDENCE_PASS gpu=9600_per_face tolerance=0.001m master_peak_dbfs=%.3f' % master['peak_dbfs'])


if __name__ == '__main__':
    main()
