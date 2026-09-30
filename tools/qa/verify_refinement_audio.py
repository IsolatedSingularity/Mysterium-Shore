"""Measure the recorded in-game polish mix and opposing listener headings.

Run after polish_audio_test.gd with the bundled NumPy runtime. This establishes
headroom, dynamic separation and stereo direction, not subjective sound quality.
"""
from pathlib import Path
import json
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[2] / 'artifacts/qa/refinement'


def read(name):
    with wave.open(str(ROOT / name)) as stream:
        assert stream.getsampwidth() == 2 and stream.getnchannels() == 2
        rate = stream.getframerate()
        audio = np.frombuffer(stream.readframes(stream.getnframes()), '<i2')
    return audio.reshape(-1, 2).astype(float) / 32768, rate


def rms_db(audio):
    return 20 * np.log10(np.sqrt(np.mean(audio ** 2, axis=0)) + 1e-12)


def main():
    pan, rate = read('passenger-panning.wav')
    ears = [rms_db(pan[round(a * rate):round(b * rate)])
            for a, b in [(0.5, 2.5), (3.5, 5.5)]]
    assert ears[0][0] - ears[0][1] > 3, 'Expected passenger on left'
    assert ears[1][1] - ears[1][0] > 3, 'Expected passenger on right after turning'
    mix, rate = read('climax-mix.wav')
    peak = float(np.max(np.abs(mix)))
    assert len(mix) / rate > 61 and 0.01 < peak < 0.892, 'Incomplete/silent/clipped mix'
    quiet = float(np.mean(rms_db(mix[round(16 * rate):round(17.5 * rate)])))
    loud = float(np.mean(rms_db(mix[round(35 * rate):round(52 * rate)])))
    assert loud > quiet + 6, 'Climax lacks measured dynamic contrast'
    report = {'seconds': len(mix) / rate, 'peak_dbfs': 20 * np.log10(peak),
              'quiet_rms_dbfs': quiet, 'climax_rms_dbfs': loud,
              'passenger_lr_dbfs': [a.tolist() for a in ears],
              'subjective_listening': 'Not established by signal analysis'}
    body=mix[round(25*rate):round(54*rate)].mean(axis=1)
    f=np.fft.rfftfreq(len(body),1/rate)
    energy=np.abs(np.fft.rfft(body))**2
    bands={f'{lo}-{hi}Hz':float(energy[(f>=lo)&(f<hi)].sum()/energy.sum())
           for lo,hi in [(20,35),(35,70),(70,160),(160,1000)]}
    assert bands['20-35Hz']>0.25, 'Deepest bass absent from the actual mix'
    assert bands['35-70Hz']>0.10 and bands['70-160Hz']>0.03, 'Missing bass body layers'
    report['climax_spectral_energy']=bands
    (ROOT / 'audio-verification.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report, indent=2))
    print('REFINEMENT_AUDIO_SIGNAL_PASS headroom, dynamic contrast and listener-relative stereo')


if __name__ == '__main__':
    main()
