"""Master original SuperCollider performances; preserve sub-bass and provenance."""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[2]
import numpy as np
import struct
import wave

out = ROOT / 'assets/audio/maritime/ritual'
out.mkdir(parents=True, exist_ok=True)
report = {'generator': 'tools/assets/ritual_sound_design.scd', 'sample_rate': 48000,
          'synthesis': 'Original offline SuperCollider; no external samples', 'outputs': {}}
for name in ['ritual_climax', 'watch_horn', 'underwater']:
    source = ROOT / 'artifacts/qa/refinement-audio-stems' / (name + '.wav')
    raw = source.read_bytes()
    offset, rate, payload = 12, 48000, None
    while offset + 8 <= len(raw):
        tag, length = struct.unpack_from('<4sI', raw, offset)
        block = raw[offset+8:offset+8+length]
        if tag == b'fmt ':
            fmt, channels, rate = struct.unpack_from('<HHI', block)
            assert fmt == 3 and channels == 1, 'Expected mono float SuperCollider stem'
        elif tag == b'data':
            payload = block
        offset += 8 + length + (length % 2)
    assert payload is not None
    data = np.frombuffer(payload, '<f4').astype(np.float64)
    assert np.isfinite(data).all()
    data -= data.mean()
    if name == 'underwater':
        # Equal-power wrap avoids a click and a conspicuous gap at each loop.
        n = rate * 2
        t = np.linspace(0, np.pi/2, n)
        cross = data[-n:] * np.cos(t) + data[:n] * np.sin(t)
        data = np.concatenate([data[n:-n], cross])
    data *= 10 ** (-3 / 20) / max(np.abs(data).max(), 1e-9)
    path = out / (name + '.wav')
    with wave.open(str(path), 'wb') as target:
        target.setnchannels(1); target.setsampwidth(2); target.setframerate(rate)
        target.writeframes((np.clip(data,-1,1)*32767).astype('<i2').tobytes())
    f = np.fft.rfftfreq(len(data), 1/rate)
    e = np.abs(np.fft.rfft(data)) ** 2
    windows = data[:len(data)//rate*rate].reshape(-1, rate)
    report['outputs'][name] = {
        'seconds': len(data)/rate, 'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
        'peak_dbfs': float(20*np.log10(np.abs(data).max())),
        'rms_per_second_dbfs': (20*np.log10(np.maximum(1e-9,np.sqrt((windows**2).mean(axis=1))))).tolist(),
        'energy_fraction': {f'{lo}-{hi}Hz': float(e[(f>=lo)&(f<hi)].sum()/e.sum())
                            for lo,hi in [(20,35),(35,70),(70,160),(160,1000)]}}
(out / 'provenance.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
print(json.dumps({k:{'seconds':v['seconds'],'energy_fraction':v['energy_fraction']} for k,v in report['outputs'].items()}, indent=2))
