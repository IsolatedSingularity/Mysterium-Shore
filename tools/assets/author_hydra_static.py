"""Original deterministic interference, no sampled material or dependencies."""
from pathlib import Path
import array, hashlib, json, math, random, wave

root = Path(__file__).resolve().parents[2]
out = root / 'assets/audio/aftermath/hydra_static.wav'
rate, seconds, seed = 22050, 11, 71104
rng = random.Random(seed)
pcm = array.array('h')
low = crack = 0.0
for i in range(rate * seconds):
    t = i / rate
    noise = rng.uniform(-1, 1)
    low += 0.055 * (noise - low)
    crack = crack * 0.86 + (rng.uniform(-1, 1) if rng.random() < 0.0028 else 0)
    grain = 0.58 + 0.22 * math.sin(t * 39) * math.sin(t * 7.3)
    x = (noise * 0.20 + low * 1.7 + crack * 0.42) * grain
    x += 0.055 * math.sin(t * math.tau * 137) * (0.6 + 0.4 * math.sin(t * 31))
    # Short seam fades, bounded source peak without runtime normalization.
    x *= min(1, i / 110, (rate * seconds - 1 - i) / 110)
    pcm.append(round(max(-0.8, min(0.8, x)) * 32767))
with wave.open(str(out), 'wb') as f:
    f.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
    f.writeframes(pcm.tobytes())
out.with_suffix('.provenance.json').write_text(json.dumps({
    'author': 'Mysterium Shore project, original procedural synthesis',
    'sources': [], 'generator': 'tools/assets/author_hydra_static.py',
    'seed': seed, 'rate': rate, 'seconds': seconds,
    'sha256': hashlib.sha256(out.read_bytes()).hexdigest(),
    'peak_dbfs': 20 * math.log10(max(abs(x) for x in pcm) / 32768),
    'permission': 'User explicitly authorized new original static-specific audio.'
}, indent=2) + '\n')
