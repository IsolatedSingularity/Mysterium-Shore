// Original SuperCollider instruments and scored performances for Mysterium Shore.
// Run sclang -D this-file.scd <absolute workspace path>. No audio device is opened.
(
var root = thisProcess.argv[0];
var output = root +/+ "artifacts/qa/audio-stems";
var server = Server(\shoreNRT, options: ServerOptions.new.numOutputBusChannels_(2).numInputBusChannels_(0).memSize_(131072));
var definitions, render;
File.mkdir(output);
definitions = [
    // Wet, nonverbal throats: unstable glottal excitation through three moving
    // formants. Slow pressure, sharp internal catches, then a long chest decay.
    SynthDef(\leviathan, { |out=0, freq=36, dur=8, amp=0.55, seed=1, pan=0|
        var breath, pitch, gate, throat, body, bubbles, signal, form;
        RandSeed.ir(1,seed);
        gate=EnvGen.kr(Env([0,0.55,1,0.38,0],[dur*0.16,dur*0.22,dur*0.16,dur*0.46],[-3,2,-3,-5]),doneAction:2);
        pitch=freq*EnvGen.kr(Env([1.36,0.83,1.07,0.69],[dur*0.24,dur*0.28,dur*0.48],[-3,2,-4]));
        pitch=pitch*(1+LFNoise2.kr(2.8,0.035));
        breath=LPF.ar(PinkNoise.ar(0.35),460)*LFNoise2.kr(5.7).range(0.2,1);
        form=EnvGen.kr(Env([420,115,260,85],[dur*0.2,dur*0.3,dur*0.5],[-4,2,-3]));
        throat=Formant.ar(pitch,form,form*0.58,0.24)
          +Formant.ar(pitch*1.009,form*2.7,form*0.7,0.10);
        throat=RLPF.ar(throat+breath,LFNoise2.kr(0.7).range(220,750),0.36);
        body=SinOsc.ar(pitch,0,0.33)+SinOsc.ar(pitch*2.01,0,0.08);
        bubbles=Ringz.ar(Dust2.ar(10)*0.006,TRand.ar(72,240,Dust.ar(2)),0.12);
        signal=LeakDC.ar((throat*1.6+body+bubbles).tanh)*gate*amp;
        signal=Pan2.ar(signal,pan)+FreeVerb2.ar(signal,DelayC.ar(signal,0.1,0.037),0.23,0.9,0.65)*0.22;
        Out.ar(out,Limiter.ar(signal,0.82));
    }),
    // Continuous water pressure with slow irregular swells. The sub is backed
    // by audible chest harmonics; it survives on small playback systems.
    SynthDef(\pressure, { |out=0,dur=48,amp=0.17|
        var envelope=EnvGen.kr(Env.linen(2,dur-4,2),doneAction:2);
        var current=LFNoise2.kr(0.13).range(0.6,1.0);
        var sub=SinOsc.ar(31.3+LFNoise2.kr(0.08,1.2))*0.45;
        var air=RLPF.ar(BrownNoise.ar(0.8),LFNoise2.kr(0.2).range(95,220),0.5);
        var ribs=SinOsc.ar([63.1,94.4],0,[0.1,0.06]).sum;
        Out.ar(out,Pan2.ar(LeakDC.ar(sub+air+ribs)*current*envelope*amp));
    }),
    // Inharmonic steel modes excited by a bow scraping in fits and starts.
    SynthDef(\steel, { |out=0,freq=54,dur=14,amp=0.22,pan=0,seed=12|
        var excitation, modes, envelope, signal;
        RandSeed.ir(1,seed);
        envelope=EnvGen.kr(Env([0,0.7,0.4,1,0],[dur*0.18,dur*0.16,dur*0.22,dur*0.44],[-3,2,-3,-5]),doneAction:2);
        excitation=BPF.ar(PinkNoise.ar(0.12),LFNoise2.kr(0.3).range(300,1200),0.4)*LFNoise2.kr(6).range(0.05,0.9);
        modes=DynKlank.ar(`[[1,2.73,4.11,5.43,7.07]*freq,[1,0.45,0.26,0.15,0.08],[3,2.1,1.5,0.9,0.7]],excitation);
        signal=HPF.ar(modes,35).tanh*envelope*amp;
        Out.ar(out,Pan2.ar(signal,pan)+FreeVerb2.ar(signal,DelayC.ar(signal,0.2,0.083),0.55,0.94,0.48)*0.35);
    }),
    SynthDef(\relic, { |out=0,freq=180,dur=2.6,amp=0.3,glass=0|
        var strike=PinkNoise.ar(0.2)*EnvGen.kr(Env.perc(0.001,0.015));
        var modes=DynKlank.ar(`[[1,2.32,4.25,6.79]*freq,[1,0.35,0.18,0.06],[1.4,0.85,0.4,0.2]],strike);
        var tone=SinOsc.ar(freq*1.5,0,0.06)*EnvGen.kr(Env.perc(0.08,1.8))*glass;
        var env=EnvGen.kr(Env.linen(0.001,dur-0.2,0.199),doneAction:2);
        var sig=(modes+tone).tanh*amp*env;
        Out.ar(out,Pan2.ar(sig)+FreeVerb2.ar(sig,sig,0.2,0.7,0.5)*0.2);
    })
];
render={ |name,duration,events,done|
    var messages=definitions.collect { |def| [0.0,[\d_recv,def.asBytes]] };
    var score;
    events.do { |event,i| messages=messages.add([event[0],[\s_new,event[1],1000+i,0,0]++event.copyRange(2,event.size-1)]) };
    score=Score(messages.sort { |a,b| a[0]<b[0] });
    score.recordNRT(oscFilePath:output+/+(name++".osc"), outputFilePath:output+/+(name++".wav"),sampleRate:44100,headerFormat:"WAV",sampleFormat:"int16",options:server.options,duration:duration,action:done);
};
render.("water",52,[
    [0.02,\pressure,\dur,52,\amp,0.23],
    [0.5,\leviathan,\freq,34,\dur,9,\seed,31,\pan,-0.15],
    [12.2,\leviathan,\freq,29,\dur,11,\seed,81,\amp,0.47,\pan,0.12],
    [27.5,\leviathan,\freq,42,\dur,7.5,\seed,211,\amp,0.4,\pan,-0.22],
    [37.3,\leviathan,\freq,32,\dur,12,\seed,421,\amp,0.59,\pan,0.16]
],{
render.("watch",28,[
    [0.02,\pressure,\dur,28,\amp,0.14],
    [0.3,\leviathan,\freq,27,\dur,15,\seed,96,\amp,0.56],
    [8,\steel,\freq,39,\dur,18,\amp,0.13,\pan,-0.2]
],{
render.("chasm",64,[
    [0.1,\steel,\freq,55,\dur,20,\seed,7,\pan,-0.6],
    [11,\steel,\freq,41.2,\dur,18,\seed,98,\amp,0.15,\pan,0.5],
    [26,\steel,\freq,58.3,\dur,23,\seed,312,\amp,0.19,\pan,0.25],
    [43,\steel,\freq,36.7,\dur,19,\seed,653,\amp,0.21,\pan,-0.4],
    [4.1,\relic,\freq,107,\dur,4,\amp,0.14],
    [21.7,\relic,\freq,113.4,\dur,4,\amp,0.10],
    [49.3,\relic,\freq,80,\dur,5,\amp,0.13]
],{
render.("anchor",3.2,[[0.02,\relic,\freq,146.8,\dur,3,\amp,0.6]],{
render.("lens",3.2,[[0.02,\relic,\freq,587.3,\dur,3,\amp,0.55,\glass,1]],{
    "SHORE_SUPERCOLLIDER_RENDER_COMPLETE".postln; 0.exit;
});});});});});
)
