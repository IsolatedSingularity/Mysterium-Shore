"""Deterministic third-relic response: existing authored stone/water sources plus sub modes.
Run with the bundled offline Python (NumPy); no runtime dependency. Originals unchanged.
"""
from pathlib import Path
import wave, hashlib, json
import numpy as np
ROOT=Path(__file__).resolve().parents[2]
RATE=48000
SECONDS=14
n=RATE*SECONDS
t=np.arange(n)/RATE

def read(name):
    p=ROOT/'assets/audio/abyss'/name
    with wave.open(str(p),'rb') as w:
        width=w.getsampwidth(); channels=w.getnchannels(); rate=w.getframerate(); raw=w.readframes(w.getnframes())
    if width==2: x=np.frombuffer(raw,'<i2').astype(float)/32768
    elif width==3:
        b=np.frombuffer(raw,np.uint8).reshape(-1,3).astype(np.int32)
        x=(b[:,0]|b[:,1]<<8|b[:,2]<<16); x=((x^8388608)-8388608)/8388608
    else: raise ValueError(width)
    return x.reshape(-1,channels).mean(axis=1),rate,hashlib.sha256(p.read_bytes()).hexdigest()

def pitched(name,speed):
    x,rate,sha=read(name)
    y=np.interp(t*rate*speed,np.arange(len(x)),x,right=0)
    return y/max(1e-6,np.max(np.abs(y))),sha

def band(x,low,high):
    f=np.fft.rfftfreq(n,1/RATE)
    mask=(1-np.exp(-(f/low)**4))*np.exp(-(f/high)**4)
    return np.fft.irfft(np.fft.rfft(x)*mask,n)

stone,sha1=pitched('earth_groan.wav',0.38)
water,sha2=pitched('water_belches.wav',0.52)
# Three irregular exhalations; coherent mono sub survives speaker/headphone downmix.
env=(1-np.exp(-t*2.0))*np.minimum(1,(SECONDS-t)/3.5)
breath=0.45+0.55*(0.5+0.5*np.sin(t*1.18+np.sin(t*.49)))**2
phase=2*np.pi*(35*t-0.27*t*t+0.12*np.sin(t*1.3))
sub=(np.sin(phase)+0.28*np.sin(phase*2.003)+0.16*np.sin(phase*3.01))*breath
body=band(stone,28,460)*1.8+band(water,65,1200)*0.5
body=np.tanh(body*2.2)*0.37
mono=(sub*0.55+body)*env
# Late cavity responses retain the source's grain, without widening the sub band.
wet=band(body,120,800)
left=mono.copy();right=mono.copy()
for delay,gain in [(0.31,.20),(0.73,.14),(1.19,.09)]:
    for channel,extra in [(left,0),(right,.047)]:
        k=int((delay+extra)*RATE); channel[k:]+=wet[:-k]*gain*env[k:]
y=np.stack([left,right],axis=1)
y-=y.mean(axis=0);y*=10**(-2/20)/np.max(np.abs(y))
y[:2400]*=np.linspace(0,1,2400)[:,None]; y[-4800:]*=np.linspace(1,0,4800)[:,None]
out=ROOT/'assets/audio/abyss/relic_response.wav'
with wave.open(str(out),'wb') as w:
    w.setnchannels(2);w.setsampwidth(2);w.setframerate(RATE);w.writeframes((y*32767).astype('<i2').tobytes())
f=np.fft.rfftfreq(n,1/RATE);energy=np.abs(np.fft.rfft(y.mean(axis=1)))**2
report={'sources':{'earth_groan.wav':sha1,'water_belches.wav':sha2},'seconds':SECONDS,'peak_db':20*np.log10(np.abs(y).max()),'energy_25_120_hz':float(energy[(f>=25)&(f<=120)].sum()/energy.sum())}
(ROOT/'assets/audio/abyss/relic_response.json').write_text(json.dumps(report,indent=2)+'\n')
print(report)
