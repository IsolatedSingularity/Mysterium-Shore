"""Compare unnormalized live stems in the same natural coast run."""
from pathlib import Path
import json
import math
import subprocess
import wave
import numpy as np

ROOT=Path(__file__).resolve().parents[2]
RUN=ROOT/'artifacts/qa/hydra-root/audio-stems'
OUT=ROOT/'docs/reviews/hydra-root-performance'
db=lambda x:20*math.log10(max(float(x),1e-12))
report={'window_seconds':[20,48], 'normalization':False,
        'limit':'Stems are before common Environment gain/filter. Master recorder returned null in this diagnostic; retained failure. Use the separately captured natural coast Master mix. No subjective listening or onset-latency certification.', 'stems':{}}
arrays={}
for name in ['VocalAnalysis','StructureAnalysis','Rain','Wind']:
    path=RUN/(name+'.wav')
    with wave.open(str(path)) as w:
        rate=w.getframerate()
        pcm=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,w.getnchannels()).astype(float)/32768
    x=pcm[20*rate:48*rate]; arrays[name]=x
    spectrum=np.fft.rfft(x,axis=0)/len(x); freq=np.fft.rfftfreq(len(x),1/rate)
    bands={}
    for low,high in [(30,120),(120,500),(500,2000),(2000,6000)]:
        power=2*(abs(spectrum[(freq>=low)&(freq<high)])**2).sum(axis=0).mean()
        bands[f'{low}-{high}Hz']=db(math.sqrt(power))
    report['stems'][name]={'rms_dbfs':db(np.sqrt(np.mean(x*x))), 'peak_dbfs':db(max(abs(pcm).flatten())),
                           'clipped_samples':int(np.count_nonzero(abs(pcm)>=32767/32768)), 'bands_rms_dbfs':bands}
voice=report['stems']['VocalAnalysis']['rms_dbfs']
report['vocal_minus_structure_db']=voice-report['stems']['StructureAnalysis']['rms_dbfs']
weather=np.sqrt(sum(np.mean(arrays[name]**2) for name in ['Rain','Wind']))
report['vocal_minus_rain_wind_db']=voice-db(weather)
report['interpretation']='Voice energy is strongly audible relative to weather; balance and masking remain a human listening gate. Unchanged structural bed is measured separately.'
(OUT/'audio-balance.json').write_text(json.dumps(report,indent=2)+'\n')
for name in ['VocalAnalysis','StructureAnalysis']:
    subprocess.run(['ffmpeg','-v','error','-nostdin','-y','-i',str(RUN/(name+'.wav')),'-c:a','flac',str(OUT/(name+'.flac'))],check=True)
print(json.dumps(report,indent=2))
