"""Bounded source audit and reproducible road-rain edit. Existing media is read-only."""
from pathlib import Path
import hashlib
import json
import subprocess
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'art_source/r6a-outdoor-audio/1289-original.wav'
EXPECTED = 'e4876e37514c40728637c6caaed6068209c00f77b80557752f237bb02c7bdbef'


def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def decode(p, extra=()):
    return np.frombuffer(subprocess.check_output(
        ['ffmpeg', '-v', 'error', '-i', str(p), *extra, '-f', 'f32le', '-']), dtype='<f4')


def audit(p):
    info = json.loads(subprocess.check_output([
        'ffprobe', '-v', 'error', '-select_streams', 'a:0', '-show_streams', '-of', 'json', str(p)]))['streams'][0]
    x = decode(p).reshape(-1, info['channels'])
    mono = x.mean(axis=1)
    db = lambda v: float(20*np.log10(max(float(v), 1e-12)))
    row = dict(path=p.relative_to(ROOT).as_posix(), sha256=digest(p), codec=info['codec_name'],
               sample_rate=int(info['sample_rate']), channels=info['channels'],
               duration=len(x)/int(info['sample_rate']), sample_peak_dbfs=db(abs(x).max()),
               rms_dbfs=db(np.sqrt(np.mean(x*x))), dc=x.mean(axis=0).tolist(),
               mono_rms_dbfs=db(np.sqrt(np.mean(mono*mono))))
    if x.shape[1] == 2:
        row['stereo_correlation'] = float(np.corrcoef(x.T)[0, 1])
    return row


def main():
    assert digest(SOURCE) == EXPECTED, 'Publisher source bytes changed'
    out = ROOT / 'assets/audio/weather/outdoor/road-detail.wav'
    out.parent.mkdir(parents=True, exist_ok=True)
    # Keep attack detail and dynamics: no EQ, compression, pitch shift or normalization.
    # 32 s from a continuous take, with a 0.4 s wrap overlap at unity gain.
    # Earlier portion contains near-full-scale events and resampling overshoot.
    # Retain the complete original and disclose this selection, do not limit it away.
    x = decode(SOURCE, ['-ss', '48', '-t', '32', '-ar', '44100', '-ac', '1']).copy()
    n = 17640
    ramp = np.linspace(0, 1, n, dtype=np.float32)
    x = np.concatenate([x[-n:]*(1-ramp)+x[:n]*ramp, x[n:-n]])
    assert abs(x).max() < 1
    with wave.open(str(out), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(44100)
        f.writeframes(np.rint(x*32767).astype('<i2').tobytes())
    paths = [ROOT/'assets/audio/weather/rain_field.ogg', ROOT/'assets/audio/ambience/wind.ogg',
             ROOT/'assets/audio/ambience/shore.mp3']
    paths += sorted((ROOT/'art_source/weather_believability').glob('*.mp3'))
    paths += sorted((ROOT/'assets/audio/weather/materials').glob('*.ogg'))
    paths += [SOURCE, out]
    additional=[]
    for name,expected,label,start,seconds in [
        ('1290','412c59465f8b2c1e0d6f5d44b5a38d3b916347d2de2f38f4c2c360cf6788c06c','water-detail',48,16),
        ('0908','e45986e15436ea41af289fb929524df889c1f3204e263fd6b1231d4140b11da1','grass-wind',8,38),
    ]:
        original=SOURCE.parent/(name+'-original.wav')
        assert digest(original)==expected
        # Mono is deliberate for located patches; retain the stereo original.
        data=decode(original,['-ss',str(start),'-t',str(seconds),'-ar','44100','-ac','1']).copy()
        data=np.concatenate([data[-n:]*(1-ramp)+data[:n]*ramp,data[n:-n]])
        assert abs(data).max()<1
        edited=out.parent/(label+'.wav')
        with wave.open(str(edited),'wb') as f:
            f.setnchannels(1);f.setsampwidth(2);f.setframerate(44100)
            f.writeframes(np.rint(data*32767).astype('<i2').tobytes())
        paths += [original,edited]
        additional.append(dict(source=original.relative_to(ROOT).as_posix(),source_sha256=expected,
            output=edited.relative_to(ROOT).as_posix(),output_sha256=digest(edited),start_seconds=start,
            input_seconds=seconds,overlap_seconds=.4,gain_db=0,eq=False,compression=False,pitch_shift=False))
    report = dict(recordings=[audit(p) for p in paths], audition='NOT SUBJECTIVELY AUDITIONED',
                  processing=dict(source_sha256=EXPECTED, output_sha256=digest(out),
                                  start_seconds=48, input_seconds=32, overlap_seconds=.4,
                                  gain_db=0, output='mono 44100 Hz 16-bit PCM WAV',
                                  eq=False, compression=False, pitch_shift=False),
                  additional_processing=additional,
                  limits='Measurements and PCM container do not certify audible quality or source history.')
    (ROOT/'docs/reviews/r6a-outdoor-audio/source-audit.json').write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps(report['recordings'][-2:], indent=2))


if __name__ == '__main__':
    main()
