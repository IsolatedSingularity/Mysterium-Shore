"""Reproducible maritime motifs and creature foley. Existing recordings stay intact.
Uses bundled NumPy offline; no new runtime package. All point emitters are mono.
"""
from pathlib import Path
import hashlib
import json
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/audio/maritime/polish'
RATE = 44100
RNG = np.random.default_rng(72926)
OUT.mkdir(parents=True, exist_ok=True)
manifest = {'seed': 72926, 'sample_rate': RATE, 'sources': {}, 'outputs': {}}


def source(name, seconds, speed):
    path = ROOT / 'assets/audio/abyss' / name
    manifest['sources'][name] = hashlib.sha256(path.read_bytes()).hexdigest()
    with wave.open(str(path), 'rb') as w:
        raw = w.readframes(w.getnframes())
        channels, rate, width = w.getnchannels(), w.getframerate(), w.getsampwidth()
    if width == 2:
        x = np.frombuffer(raw, '<i2').astype(float) / 32768
    elif width == 3:
        b = np.frombuffer(raw, np.uint8).reshape(-1, 3).astype(np.int32)
        x = (b[:, 0] | b[:, 1] << 8 | b[:, 2] << 16)
        x = ((x ^ 8388608) - 8388608) / 8388608
    else:
        raise ValueError(width)
    x = x.reshape(-1, channels).mean(axis=1)
    return np.interp(np.arange(int(seconds * RATE)) / RATE * rate * speed,
                     np.arange(len(x)), x, right=0)


def band(x, low, high):
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x) * (1 - np.exp(-(f / low) ** 4))
                        * np.exp(-(f / high) ** 4), len(x))


def horn(t, start, duration, root=57):
    u = np.maximum(0, t - start)
    env = np.clip(u / .65, 0, 1) * np.clip((duration - u) / .9, 0, 1)
    phase = 2 * np.pi * (root * u - 1.4 * u * u + .12 * np.sin(u * 5.3))
    # Audible harmonics convey weight on small speakers; sub remains centered.
    return env * (np.sin(phase) * .55 + np.sin(phase * 2.005) * .3
                  + np.sin(phase * 3.013) * .19 + np.sin(phase * 5.01) * .08)


def save(name, x):
    x = band(x, 25, 8000)
    x -= x.mean()
    x *= 10 ** (-3 / 20) / max(np.max(np.abs(x)), 1e-8)
    k = min(4410, len(x) // 10)
    x[:k] *= np.linspace(0, 1, k)
    x[-k:] *= np.linspace(1, 0, k)
    path = OUT / (name + '.wav')
    with wave.open(str(path), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes((x * 32767).astype('<i2').tobytes())
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    energy = abs(np.fft.rfft(x)) ** 2
    manifest['outputs'][path.name] = {
        'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
        'seconds': len(x) / RATE, 'peak_dbfs': float(20 * np.log10(abs(x).max())),
        'rms_dbfs': float(20 * np.log10(np.sqrt(np.mean(x * x)))),
        'energy_30_250_hz': float(energy[(f > 30) & (f < 250)].sum() / energy.sum())}


t = np.arange(9 * RATE) / RATE
grain = band(source('earth_groan.wav', 9, .57), 80, 1000)
motif = horn(t, .1, 2.6) + horn(t, 3.3, 1.8, 64) + horn(t, 5.6, 3.0, 49)
save('watch_horn', motif + np.tanh(grain * 3) * .2)

t = np.arange(27 * RATE) / RATE
pressure = np.clip((t - 2.8) / 20, 0, 1)
grain = band(source('earth_groan.wav', 27, .3), 55, 1400)
water = band(source('water_belches.wav', 27, .5), 90, 2200)
body = np.tanh(grain * 4) * .35 + water * .6
alarms = np.zeros_like(t)
for start, duration, root in [(3, 3, 57), (7, 2, 64), (10, 4, 49),
                               (15, 3, 57), (18, 2.2, 64), (20.5, 6, 45)]:
    alarms += horn(t, start, duration, root)
sub = np.sin(2 * np.pi * (37 * t - .09 * t * t)) * .25
shudder = band(RNG.normal(0, 1, len(t)), 50, 420) * (.3 + pressure)
x = (body + alarms * .8 + sub + shudder) * pressure
# A true quiet acquisition precedes the surge; the tail resolves under black.
x *= np.clip((27 - t) / 1.4, 0, 1)
save('ritual_climax', x)

for name, seconds, speed in [('witness', 8, .69), ('passenger', 12, .82)]:
    t = np.arange(seconds * RATE) / RATE
    breath = band(source('water_belches.wav', seconds, speed), 160, 2400)
    scrape = band(source('earth_groan.wav', seconds, .9), 320, 3100)
    env = (.2 + .8 * (np.sin(t * 1.4 + np.sin(t * .7)) * .5 + .5) ** 3)
    tremor = .7 + .3 * np.sin(t * 2 * np.pi * 13.7 + np.sin(t * 4))
    save(name, (breath * .8 + scrape * .4) * env * tremor)

(OUT / 'provenance.json').write_text(json.dumps(manifest, indent=2) + '\n')
print(json.dumps(manifest['outputs'], indent=2))
