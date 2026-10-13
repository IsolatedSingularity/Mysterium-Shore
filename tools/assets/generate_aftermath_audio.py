"""Original synthesis using the project's existing offline NumPy workflow.
No external recordings, learned model, runtime DSP dependency or musical score.
"""
from pathlib import Path
import hashlib
import json
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/audio/aftermath'
RATE = 44100
SECONDS = 12
SEED = 711


def main():
    OUT.mkdir(exist_ok=True)
    rng = np.random.default_rng(SEED)
    t = np.arange(RATE * SECONDS) / RATE
    # Integer cycles over the loop: no splice or sample discontinuity.
    hum = np.zeros_like(t)
    for frequency, gain in [(31, .43), (62, .22), (93, .19), (124, .14),
                            (186, .11), (248, .07), (47+1/6, .07), (95+1/3, .035)]:
        phase = rng.uniform(0, 2*np.pi)
        hum += gain * np.sin(2*np.pi*frequency*t + phase +
                            .3*np.sin(2*np.pi*t/12))
    # Circular colored friction plus narrow resonant modes, broad enough to
    # survive ordinary speakers. Runtime articulation supplies the envelope.
    noise = rng.standard_normal(len(t))
    frequencies = np.fft.rfftfreq(len(t), 1/RATE)
    shape = (frequencies / 180)**2 / (1+(frequencies/180)**2)
    shape *= 1 / (1+(frequencies/2200)**4)
    stress = np.fft.irfft(np.fft.rfft(noise)*shape, n=len(t))
    stress = stress / np.std(stress) * .1
    for f, a in [(137+1/12, .13), (211+1/6, .1), (389+1/3, .055)]:
        stress += a*np.sin(2*np.pi*f*t + 2.8*np.sin(2*np.pi*t/3))
    manifest = {'author': 'Original project procedural synthesis', 'seed': SEED,
                'external_sources': [], 'license': 'Repository-owned generated media; no third-party samples',
                'generator': 'tools/assets/generate_aftermath_audio.py', 'sample_rate': RATE,
                'generator_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                'outputs': {}}
    for name, signal in [('structural_hum.wav', hum), ('structural_stress.wav', stress)]:
        signal -= signal.mean()
        signal *= 10**(-8/20) / np.max(np.abs(signal))
        assert np.isfinite(signal).all() and np.max(np.abs(signal)) < .4
        pcm = np.rint(signal*32767).astype('<i2')
        path = OUT/name
        with wave.open(str(path), 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
            w.writeframes(pcm.tobytes())
        manifest['outputs'][name] = {'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
            'seconds': SECONDS, 'peak_dbfs': float(20*np.log10(np.max(np.abs(pcm.astype(float)))/32768)),
            'rms_dbfs': float(20*np.log10(np.sqrt(np.mean((pcm.astype(float)/32768)**2)))),
            'loop_seam_sample_delta': int(pcm[0])-int(pcm[-1])}
    (OUT/'provenance.json').write_text(json.dumps(manifest, indent=2)+'\n')
    print(json.dumps(manifest['outputs'], indent=2))


if __name__ == '__main__':
    main()
