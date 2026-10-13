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


def generate_voices():
    """Eight original source/filter murmurs, with no words or sampled voices.

    Glottal harmonic excitation, wandering resonances, aspiration and a steep
    low-pass obstruction. Each source has its own irregular breath/phrase shape.
    Runtime supplies head-specific strain and light envelopes, not this script.
    """
    rate, seconds = 22050, 19
    t = np.arange(rate * seconds) / rate
    manifest = {'author': 'Original project procedural synthesis', 'seed': SEED,
                'external_sources': [], 'license': 'Repository-owned generated media',
                'generator': 'tools/assets/generate_aftermath_audio.py --hydra',
                'generator_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                'technique': 'Glottal harmonics, time-varying formants, aspiration, muffling; no linguistic model',
                'sample_rate': rate, 'outputs': {}}
    fundamentals = [34, 47, 65, 91, 29, 42, 59, 83]
    for voice, base in enumerate(fundamentals):
        role = voice % 4
        rng = np.random.default_rng(SEED + 47 * voice)
        knots = np.linspace(0, seconds, 53)
        wander = np.interp(t, knots, rng.uniform(-1, 1, len(knots)))
        f0 = base * (1 + .11 * wander + .022 * np.sin(t * (19+role) + voice))
        phase = np.cumsum(f0) / rate * (2 * np.pi)
        f1 = 170 + role * 63 + wander * 80
        f2 = 490 + role * 130 - wander * 140
        signal = np.zeros_like(t)
        for harmonic in range(1, 31):
            frequency = harmonic * f0
            resonances = (.16 + 1.9 * np.exp(-((frequency-f1)/115)**2)
                          + .8 * np.exp(-((frequency-f2)/210)**2))
            signal += np.sin(phase * harmonic + harmonic * .13) * resonances / harmonic**1.35
        noise = rng.standard_normal(len(t))
        frequencies = np.fft.rfftfreq(len(t), 1/rate)
        aspiration = np.fft.irfft(np.fft.rfft(noise) / (1 + (frequencies/700)**4), n=len(t))
        # Subharmonic vocal fry and turbulent throat constriction, not notes.
        signal *= .70 + .30*np.sin(phase*.5 + .65*np.sin(t*3.1))
        signal += .42*np.sin(phase*.5) + aspiration * (.18 + role*.15)
        signal = np.tanh(signal*1.7)
        envelope = np.zeros_like(t)
        cursor = rng.uniform(.05, .9)
        while cursor < seconds-1:
            duration = rng.uniform(1.4, 3.8) if role>=2 else rng.uniform(2.8, 5.0)
            q = np.clip((t-cursor)/duration, 0, 1)
            envelope += np.sin(np.pi*q)**2 * rng.uniform(.35, 1.0)
            cursor += duration * rng.uniform(.65, 1.45) + rng.uniform(.10, .8)
        signal *= (.42 + envelope*.45) if role<2 else envelope
        # Fabric-like spectral obstruction is baked into every source.
        signal = np.fft.irfft(np.fft.rfft(signal)/(1+(frequencies/(620+role*135))**6), n=len(t))
        signal *= np.minimum(t/.12, 1) * np.clip((seconds-t)/.18, 0, 1)
        signal -= signal.mean()
        signal *= 10**(-14/20)/np.max(np.abs(signal))
        assert np.isfinite(signal).all()
        pcm = np.rint(signal*32767).astype('<i2')
        name = f'murmur_{voice}.wav'
        path = OUT/name
        with wave.open(str(path), 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
            w.writeframes(pcm.tobytes())
        manifest['outputs'][name] = {'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
            'head': voice//4, 'role': ['buried drone','throat drone','guttural roar','obstructed strained call'][role],
            'fundamental_hz': base, 'seconds': seconds,
            'peak_dbfs': float(20*np.log10(np.max(np.abs(pcm.astype(float)))/32768)),
            'rms_dbfs': float(20*np.log10(np.sqrt(np.mean((pcm.astype(float)/32768)**2)))),
            'finite': True, 'loop_seam_sample_delta': int(pcm[0])-int(pcm[-1])}
    (OUT/'voices-provenance.json').write_text(json.dumps(manifest, indent=2)+'\n')
    print(json.dumps(manifest['outputs'], indent=2))


if __name__ == '__main__':
    import sys
    if '--hydra' in sys.argv:
        generate_voices()
    else:
        main()
