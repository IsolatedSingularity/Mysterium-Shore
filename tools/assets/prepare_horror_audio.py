"""Master SuperCollider renders and field footsteps; no replacement synthesis.

Run after horror_sound_design.scd. Offline helpers live under .tools/audio/python.
"""
from pathlib import Path
import sys, json
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'.tools/audio/python'))
import numpy as np
import soundfile as sf

OUT=ROOT/'assets/audio'
def master(data,rate,loop=False):
    data=data.astype(np.float64)
    data-=data.mean(axis=0)
    if loop:
        count=int(rate*3)
        f=np.linspace(0,1,count)[:,None] if data.ndim==2 else np.linspace(0,1,count)
        cross=data[-count:]*(1-f)+data[:count]*f
        data=np.concatenate((data[count:-count],cross))
    else:
        count=min(int(rate*.008),len(data)//4)
        f=np.linspace(0,1,count)
        if data.ndim==2: f=f[:,None]
        data[:count]*=f; data[-count:]*=f[::-1]
    peak=np.abs(data).max()
    if peak>0: data*=min(8.0,0.71/peak)
    return data

report={}
for source,target,loop in [
    ('water','abyss/water_belches.wav',True),
    ('watch','abyss/lighthouse_pressure.wav',True),
    ('chasm','abyss/metallic_chasm.wav',True),
    ('anchor','maritime/anchor_pickup.wav',False),
    ('lens','maritime/lens_pickup.wav',False),
]:
    data,rate=sf.read(ROOT/'artifacts/qa/audio-stems'/f'{source}.wav')
    data=master(data,rate,loop)
    sf.write(OUT/target,data,rate,subtype='PCM_16')
    report[target]={'seconds':len(data)/rate,'peak_db':float(20*np.log10(np.abs(data).max()+1e-10)),
                    'rms_db':float(20*np.log10(np.sqrt(np.mean(data**2))+1e-10)),
                    'seam_delta':float(np.max(np.abs(data[0]-data[-1])))}

for material,source in [('asphalt','boots'),('gravel','gravel'),('metal','metal'),('water','water'),('grass','grass'),('wood','wood')]:
    src=ROOT/'.tools/audio/footstep-sources/footsteps'/source
    files=sorted(p for p in src.iterdir() if p.suffix.lower() in ['.wav','.ogg'])[:4]
    dest=OUT/'footsteps'/material
    dest.mkdir(parents=True,exist_ok=True)
    for index,p in enumerate(files):
        data,rate=sf.read(p)
        if data.ndim>1: data=data.mean(axis=1)
        data=master(data,rate)
        sf.write(dest/f'{index}.wav',data,rate,subtype='PCM_16')
    (dest/'SOURCE.txt').write_text((src/'license.txt').read_text()+'\nMastered by congusbongus (OpenGameArt footsteps pack). Trim/fade and level normalization for Mysterium Shore.\n',encoding='utf-8')
    report[material]={'variations':len(files)}
(ROOT/'artifacts/qa/audio-mastering.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
