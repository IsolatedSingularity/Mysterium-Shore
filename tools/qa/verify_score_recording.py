"""Match each original performance to the recorded Score bus, including its tail.

Offline QA only. Requires NumPy (available in the bundled workspace Python).
Locates candidates at 1 kHz, then verifies original-rate left-channel waveform
correlation. This is signal verification, not subjective listening.
"""
from pathlib import Path
import json
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[2]


def read_audio(path):
    with wave.open(str(path)) as stream:
        rate, channels, width = stream.getframerate(), stream.getnchannels(), stream.getsampwidth()
        raw = stream.readframes(stream.getnframes())
    if width == 3:
        packed = np.frombuffer(raw, np.uint8).reshape(-1, 3).astype(np.int32)
        samples = packed[:, 0] | packed[:, 1] << 8 | packed[:, 2] << 16
        samples = ((samples ^ 0x800000) - 0x800000) / 8388608.0
    else:
        assert width == 2, f"Unsupported PCM width {width}"
        samples = np.frombuffer(raw, '<i2').astype(np.float64) / 32768.0
    return samples.reshape(-1, channels), rate


def reduced(samples, rate):
    # Integrate bins before decimation so high-frequency material cannot alias
    # into a spurious match. Fractional bins handle both 44.1 and 48 kHz.
    cumulative = np.concatenate(([0.0], np.cumsum(samples[:, 0])))
    edges = np.arange(int(len(samples) / rate * 1000) + 1) * rate / 1000
    return np.diff(np.interp(edges, np.arange(len(cumulative)), cumulative)) / (rate / 1000)


def correlation(a, b):
    a, b = a - a.mean(), b - b.mean()
    return float(np.dot(a, b) / max(1e-15, np.linalg.norm(a) * np.linalg.norm(b)))


def main():
    recording, rate = read_audio(ROOT / 'artifacts/qa/score-isolated.wav')
    bed, bed_rate = read_audio(ROOT / 'artifacts/qa/environment-isolated.wav')
    assert bed_rate == rate
    mix = reduced(recording, rate)
    events=json.loads((ROOT/'artifacts/qa/score-events.json').read_text())['events']
    files={'ocean':'listening-membrane','watch':'counterweight-vault','stairs':'dead-letter-circuit','red_sea':'lacuna-relay'}
    pending={}; segments=[]; finished=set()
    for event in events:
        key=event['context']
        if event['event'] in ['start','resume']: pending[key]=event
        elif event['event'] in ['pause','finish']:
            segments.append((pending.pop(key),event))
            if event['event']=='finish': finished.add(key)
    assert len(segments)==8 and len(finished)==4, 'Missing interruption/resume/EOF'
    report=[]
    for begin,end in segments:
        name=files[begin['context']]
        samples,sr=read_audio(ROOT/f'assets/audio/score/{name}.wav')
        first,last=begin['played_seconds'],end['played_seconds']
        if name=='counterweight-vault' and begin['event']=='start': assert first==6
        count=round((last-first)*rate)
        reference=np.interp((first+np.arange(count)/rate)*sr,np.arange(len(samples)),samples[:,0])
        source=reduced(reference[:,None],rate)
        size=1 << (len(mix)+len(source)-1).bit_length()
        matches=np.fft.irfft(np.fft.rfft(mix,size)*np.conj(np.fft.rfft(source,size)),size)
        # Match the event's actual visit, not an identical later repeat after EOF.
        # Scene startup/record activation can offset the clock by a fraction of
        # a second; a two-second bracket retains that margin without ambiguity.
        low=max(0,round((begin['clock']-2)*1000))
        high=min(len(mix)-len(source)+1,round((begin['clock']+2)*1000))
        assert high>low, 'Event lies outside the recorded mix'
        guess=round((low+int(np.argmax(matches[low:high])))*rate/1000)
        centers=[3*rate,count-3*rate]; offsets=[]
        for center in centers:
            start,stop=center-rate//2,center+rate//2
            candidates=range(max(0,guess-round(rate*.006)),min(len(recording)-count,guess+round(rate*.006))+1)
            offsets.append(max(candidates,key=lambda k:np.dot(recording[k+start:k+stop,0],reference[start:stop])))
        drift=(offsets[1]-offsets[0])/(centers[1]-centers[0])
        base=offsets[0]-drift*centers[0]
        assert abs(drift)*1e6<50, f'Playback drift {drift*1e6}'
        aligned=np.interp(base+np.arange(count)*(1+drift),np.arange(len(recording)),recording[:,0])
        a,b=round(2.2*rate),count-round(2.2*rate)
        corr=correlation(aligned[a:b],reference[a:b])
        late=correlation(aligned[count-5*rate:count-2*rate],reference[count-5*rate:count-2*rate])
        margins=[]; levels=[]
        for k in range(a,b-rate,rate):
            pos=round(base+k*(1+drift)); clip=recording[pos:pos+rate]; bg=bed[pos:pos+rate]
            rms=np.sqrt(np.mean(clip*clip)); env=np.sqrt(np.mean(bg*bg))
            levels.append(rms);margins.append(20*np.log10(max(rms,1e-9)/max(env,1e-9)))
        # Compare the performance's louder half, retaining its intentional quiet passages.
        audible=np.array(margins)[np.array(levels)>=np.median(levels)]
        entry={'track':name,'event':begin['event'],'source_from':first,'source_to':last,'recorded_start_s':base/rate,'correlation':corr,'late_correlation':late,'drift_ppm':drift*1e6,'active_score_over_environment_db':float(np.median(audible))}
        report.append(entry)
        assert corr>.90 and late>.90,entry
        # Approved remaster restores outdoor weather instead of requiring the
        # score to dominate it. Source matching and full-tail checks stay strict.
        if begin['context'] == 'ocean':
            environment_rms = float(np.sqrt(np.mean(bed[round(base+a):round(base+b)]**2)))
            entry['environment_rms_dbfs'] = float(20*np.log10(max(environment_rms,1e-12)))
            assert entry['environment_rms_dbfs'] > -38.0, entry
            assert entry['active_score_over_environment_db'] < 22.0, entry
    master,mr=read_audio(ROOT/'artifacts/qa/coastal-mix.wav')
    peak=float(20*np.log10(np.max(np.abs(master))))
    assert peak<=-1.0,peak
    output={'segments':report,'master_seconds':len(master)/mr,'master_peak_dbfs':peak,'subjective_listening':'Not established by signal analysis'}
    (ROOT/'artifacts/qa/score-waveform-verification.json').write_text(json.dumps(output,indent=2)+'\n')
    print(json.dumps(output,indent=2))
    print('SCORE_WAVEFORM_PASS eight source segments, four preserved late passages, Counterweight six-second entry')

if __name__ == '__main__':
    main()
