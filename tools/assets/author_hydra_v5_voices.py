"""V5 original source/filter throats: per-head beds and effort-gated phrases.
Uses existing offline NumPy, no recordings, dialogue, trained voice or runtime DSP.
"""
from pathlib import Path
import hashlib,json,wave
import numpy as np
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/audio/aftermath'
RATE=22050

def main():
    manifest={'author':'Mysterium Shore original synthesis','external_sources':[],
              'license':'Repository-owned generated media','generator':'tools/assets/author_hydra_v5_voices.py',
              'generator_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'technique':'Subharmonic glottal excitation, moving throat formants, turbulent constriction, low-pass muffling. Runtime effort gates and phrases.',
              'sample_rate':RATE,'subjective_listening':'Requires user listening; no agent listening claim','outputs':{}}
    for head in range(2):
        for role in range(4):
            seed=71150+head*101+role*37
            rng=np.random.default_rng(seed)
            seconds=[13,9,4.8,5.6][role]
            t=np.arange(round(RATE*seconds))/RATE
            knots=np.linspace(0,seconds,round(seconds*4)+1)
            wander=np.interp(t,knots,rng.uniform(-1,1,len(knots)))
            base=([32,43,57,88] if head==0 else [28,38,73,119])[role]
            f0=base*(1+.085*wander+.018*np.sin(t*18.9))
            if role>=2: f0*=1+.22*np.sin(np.pi*t/seconds)**2
            phase=2*np.pi*np.cumsum(f0)/RATE
            # Unequal vocal-fold cycles create low fry underneath broad vowel bands.
            source=np.zeros_like(t)
            formant1=(145 if head==0 else 215)+role*35+55*wander
            formant2=(430 if head==0 else 610)+role*40-90*wander
            for n in range(1,36):
                freq=f0*n
                amp=(.24+2.6*np.exp(-((freq-formant1)/75)**2)+1.3*np.exp(-((freq-formant2)/145)**2))/n**1.28
                source+=amp*np.sin(phase*n+.06*n*n)
            source*=.7+.3*np.sin(phase*.5)
            source+=.42*np.sin(phase*.5)+.12*np.sin(phase*.25)
            freqs=np.fft.rfftfreq(len(t),1/RATE)
            noise=np.fft.irfft(np.fft.rfft(rng.normal(0,1,len(t)))/(1+(freqs/480)**4),n=len(t))
            source=np.tanh(source*1.5+noise*(.7 if head else .3))
            cutoff=(610 if head else 850) if role<3 else (780 if head else 1050)
            source=np.fft.irfft(np.fft.rfft(source)/(1+(freqs/cutoff)**6),n=len(t))
            if role>=2:
                envelope=np.sin(np.pi*np.clip(t/seconds,0,1))**1.6
                if head:
                    # Suppressed broken cry, not another pitch-shifted Hunter.
                    envelope*=.3+.7*(.5+.5*np.sin(t*5.3+.65*np.sin(t*1.7)))**2
                else: envelope*=.76+.24*np.sin(t*1.8)**2
            else: envelope=.8+.2*np.sin(t*(.7 if head else .43))**2
            envelope*=np.minimum(t/.18,1)*np.clip((seconds-t)/.28,0,1)
            source-=source.mean()
            source*=envelope*(.13 if role<2 else .18)/max(np.max(abs(source)),1e-9)
            pcm=np.rint(source*32767).astype('<i2')
            path=OUT/f'v5_voice_{head*4+role}.wav'
            with wave.open(str(path),'wb') as f:
                f.setparams((1,2,RATE,0,'NONE','not compressed'));f.writeframes(pcm.tobytes())
            manifest['outputs'][path.name]={'head':head,'role':['low bed','loaded throat','exertion groan','buried cry'][role],
                'seed':seed,'seconds':seconds,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
                'peak_dbfs':float(20*np.log10(np.max(abs(source)))),'rms_dbfs':float(20*np.log10(np.sqrt(np.mean(source**2)))),
                'finite':bool(np.isfinite(source).all()),'seam_delta':int(pcm[-1])-int(pcm[0])}
    (OUT/'v5-voices-provenance.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print('Generated eight original V5 voice layers')
if __name__=='__main__':main()
