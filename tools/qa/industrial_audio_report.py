"""Measure rendered original assets and unchanged-mix game capture; no synthesis."""
import json, wave, hashlib
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/reviews/industrial-chasm"
OUT.mkdir(parents=True, exist_ok=True)
files = list((ROOT / "assets/audio/industrial").glob("*.wav"))
files.append(ROOT / "artifacts/qa/industrial-motion/natural.wav")
report = {}
samples = []
for path in files:
    with wave.open(str(path), "rb") as f:
        rate, channels = f.getframerate(), f.getnchannels()
        assert f.getsampwidth() == 2
        pcm = np.frombuffer(f.readframes(f.getnframes()), dtype="<i2").reshape(-1, channels) / 32768.0
    mono = pcm.mean(axis=1)
    spec = abs(np.fft.rfft(mono)) ** 2
    freq = np.fft.rfftfreq(len(mono), 1 / rate)
    report[str(path.relative_to(ROOT))] = {
        "seconds": len(pcm) / rate,
        "peak_dbfs": float(20 * np.log10(max(1e-12, abs(pcm).max()))),
        "rms_dbfs": float(20 * np.log10(max(1e-12, np.sqrt(np.mean(pcm**2))))),
        "band_energy_fraction": {f"{lo}-{hi}Hz": float(spec[(freq >= lo) & (freq < hi)].sum() / max(1e-20, spec.sum()))
                                 for lo, hi in [(25, 80), (80, 250), (250, 2000), (2000, 12000)]},
        "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
    }
    if path.parent.name == "industrial":
        assert rate == 48000 and channels == 1
        samples.extend([pcm, np.zeros((48000, 1))])
joined = np.concatenate(samples)
with wave.open(str(OUT / "isolated-sounds.wav"), "wb") as f:
    f.setparams((1, 2, 48000, 0, "NONE", "not compressed"))
    f.writeframes((joined * 32767).astype("<i2").tobytes())
(OUT / "audio-measurements.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
