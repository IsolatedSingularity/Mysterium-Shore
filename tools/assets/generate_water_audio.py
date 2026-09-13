"""Original bounded water-creature and retro pickup samples, generated offline."""
from pathlib import Path
import math, random, struct, wave

ROOT=Path(__file__).resolve().parents[2]/'assets/audio'
RATE=22050
def write(name, values):
    with wave.open(str(ROOT/name),'wb') as out:
        out.setparams((1,2,RATE,0,'NONE','not compressed'))
        out.writeframes(b''.join(struct.pack('<h',round(max(-0.95,min(0.95,v))*32767)) for v in values))

def howl():
    rng=random.Random(8173)
    breath=0.0
    for i in range(RATE*8):
        t=i/RATE
        theta=math.tau*(44*t+12*math.sin(math.tau*t/8)/(math.tau/8))
        breath=breath*0.965+rng.uniform(-1,1)*0.035
        voice=math.sin(theta)*0.44+math.sin(theta*2)*0.17+math.sin(theta*3)*0.09
        voice+=math.sin(theta*5+math.sin(t*2.4))*0.055+breath*0.50
        envelope=(0.65+0.35*math.sin(math.pi*t/8)**2)
        edge=min(1,t/0.04,(8-t)/0.04)
        yield voice*envelope*edge

def pickup():
    notes=[659.25,783.99,987.77,1318.51]
    for i in range(int(RATE*1.1)):
        t=i/RATE
        index=min(3,int(t/0.115))
        age=t-index*0.115
        f=notes[index]
        triangle=2/math.pi*math.asin(math.sin(math.tau*f*t))
        envelope=min(1,age/0.005)*math.exp(-age*6)
        yield round(triangle*15)/15*envelope*0.28

write('abyss/water_howl.wav',howl())
write('maritime/signal_pickup.wav',pickup())
print('WATER_AUDIO_GENERATED')
