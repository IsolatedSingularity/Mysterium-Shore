"""Original dual-organism voices. Offline NumPy only, no recordings or model voices.

Unequal glottal cycles, subharmonics, formant bands and constricted turbulence.
All deterministic seeds, PCM hashes and unnormalized levels are retained.
"""
from pathlib import Path
import hashlib
import json
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/audio/aftermath'
RATE = 22050


def main():
    receipt = dict(author='Mysterium Shore original synthesis', external_sources=[],
                   license='Repository-owned generated media', sample_rate=RATE,
                   generator='tools/assets/author_hydra_performance.py',
                   generator_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                   technique='Unequal glottal cycles, moving formants, subharmonics, constriction noise and asymmetric vocal phrases',
                   subjective_listening='Pending user acceptance', outputs={})
    for head in range(2):
        for role in range(4):
            seed = 131026 + head * 137 + role * 503
            rng = np.random.default_rng(seed)
            seconds = [12.0, 8.2, 6.1, 4.7][role]
            t = np.arange(round(RATE * seconds)) / RATE
            q = t / seconds
            wander = np.interp(t, np.linspace(0, seconds, 35), rng.uniform(-1, 1, 35))
            # Hunter presses through long low exhalations. Withdrawn breaks and
            # catches in a higher pinched register with a subharmonic underneath.
            base = ([29, 36, 44, 61] if head == 0 else [53, 67, 84, 113])[role]
            arch = np.interp(q, [0, .12, .28, .44, .51, .7, 1], [0, .18, .4, -.12, .6, .15, -.3])
            f0 = base * (1 + .12*wander + arch*(.55 if head else .28))
            phase = 2*np.pi*np.cumsum(f0)/RATE
            f1 = (170 if head == 0 else 320) + 120*arch + 25*wander
            f2 = (640 if head == 0 else 1150) + 250*arch - 80*wander
            f3 = (1500 if head == 0 else 2000) + 180*wander
            voice = np.zeros_like(t)
            for harmonic in range(1, 76):
                hz = harmonic * f0
                bands = (.12 + 2.8*np.exp(-((hz-f1)/90)**2)
                         + 2.5*np.exp(-((hz-f2)/190)**2)
                         + .8*np.exp(-((hz-f3)/250)**2))
                voice += bands / harmonic**1.1 * np.sin(harmonic*phase+.07*harmonic)
            voice *= .65 + .35*np.sin(phase*.5)**2
            voice += .50*np.sin(phase*.5) + .18*np.sin(phase/3)
            freq = np.fft.rfftfreq(len(t), 1/RATE)
            noise = rng.normal(0, 1, len(t))
            friction = np.fft.irfft(np.fft.rfft(noise) *
                        (np.exp(-((freq-850)/550)**2) + .5*np.exp(-((freq-1850)/700)**2)), n=len(t))
            choke = np.interp(q, [0,.15,.27,.32,.38,.51,.57,.65,.85,1],
                              [0,.6,1,.1,.9,.15,1,.3,.8,0])
            voice = np.tanh(voice*(1.5+choke) + friction*(1.0 if head else .65))
            cutoff = (2100 if head else 1600) if role >= 2 else 1100
            voice = np.fft.irfft(np.fft.rfft(voice)/(1+(freq/cutoff)**6), n=len(t))
            if role >= 2:
                envelope = np.interp(q, [0,.025,.12,.25,.36,.42,.61,.76,.9,1],
                                    [0,.7,1,.85,.08,.8,.65,.95,.18,0] if head else
                                    [0,.25,.9,1,.7,.85,1,.55,.12,0])
            else:
                envelope = .35+.65*choke
            envelope *= np.minimum(t/.08, 1)*np.clip((seconds-t)/.22, 0, 1)
            voice -= voice.mean()
            voice *= envelope
            # Source headroom is deliberate; runtime gain/effort provides dynamics.
            voice *= ([.24,.34,.62,.70][role])/max(np.max(abs(voice)), 1e-9)
            pcm = np.rint(voice*32767).astype('<i2')
            path = OUT/f'performance_voice_{head*4+role}.wav'
            with wave.open(str(path), 'wb') as f:
                f.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
                f.writeframes(pcm.tobytes())
            receipt['outputs'][path.name] = dict(personality=['Hunter','Withdrawn'][head],
                role=['strained breath','loaded throat','groan','involuntary cry'][role],
                seed=seed, seconds=seconds, sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                peak_dbfs=float(20*np.log10(max(abs(voice)))),
                rms_dbfs=float(20*np.log10(np.sqrt(np.mean(voice**2)))), finite=bool(np.isfinite(voice).all()))
    (OUT/'performance-voices-provenance.json').write_text(json.dumps(receipt, indent=2)+'\n')
    print('Authored eight original performance voices')


if __name__ == '__main__':
    main()
