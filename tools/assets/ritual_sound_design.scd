// Original offline modular performances. No live audio device is opened.
// sclang -D tools/assets/ritual_sound_design.scd <absolute project root>
(
var root=thisProcess.argv[0], output=root+/+"artifacts/qa/refinement-audio-stems";
var options=ServerOptions.new.numOutputBusChannels_(1).numInputBusChannels_(0).memSize_(131072);
var defs, render;
File.mkdir(output);
defs=[
    SynthDef(\tectonic, { |dur=35,amp=0.46|
        var env, sub, body, modes, movement, signal;
        RandSeed.ir(1,7292026);
        env=EnvGen.kr(Env([0,0.24,0.5,0.7,1,0],[3,7,8,11,6],[-2,1,1,2,-4]),doneAction:2);
        movement=SinOsc.kr(0.071).range(0.55,1.0);
        sub=SinOsc.ar(26.5+SinOsc.kr(0.037,0,1.7),SinOsc.ar(0.21,0,0.5),0.55);
        sub=sub+SinOsc.ar(35.7+LFNoise2.kr(0.09,1.2),0,0.32);
        body=SinOsc.ar(52.9+SinOsc.kr(0.061,0,1.9),SinOsc.ar(13.2,0,0.4),0.2);
        body=body+SinOsc.ar(79.4+LFNoise2.kr(0.14,2),0,0.09);
        modes=RLPF.ar(BrownNoise.ar(0.2),LFNoise2.kr(0.13).range(90,180),0.25);
        signal=LeakDC.ar((sub*movement+body+modes).tanh)*env*amp;
        Out.ar(0,signal);
    }),
    SynthDef(\long808, { |freq=31,dur=12,amp=0.22|
        var env, pitch, signal;
        env=EnvGen.kr(Env([0,1,0.62,0],[0.08,dur*0.45,dur*0.55-0.08],[-2,-2,-5]),doneAction:2);
        pitch=freq*EnvGen.kr(Env([1.65,1.02,0.87],[0.38,dur-0.38],[-5,-2]));
        signal=SinOsc.ar(pitch,0,0.72)+SinOsc.ar(pitch*2.002,0,0.14)+SinOsc.ar(pitch*3.01,0,0.055);
        Out.ar(0,LeakDC.ar((signal*1.25).tanh)*env*amp);
    }),
    SynthDef(\answer, { |freq=41,dur=18,amp=0.3,seed=4|
        var env, pitch, carrier, breath, signal;
        RandSeed.ir(1,seed);
        env=EnvGen.kr(Env([0,0.48,0.82,1,0.4,0],[1.7,dur*0.22,dur*0.26,dur*0.22,dur*0.3-1.7],[-3,2,-2,-1,-4]),doneAction:2);
        pitch=freq*EnvGen.kr(Env([1.15,0.82,1.06,0.73],[dur*0.23,dur*0.33,dur*0.44],[-2,2,-3]));
        pitch=pitch*(1+SinOsc.kr(0.29,0,0.012));
        carrier=SinOsc.ar(pitch,SinOsc.ar(pitch*1.003,0,1.1),0.48);
        carrier=carrier+Formant.ar(pitch,pitch*2.76,pitch*1.5,0.18);
        breath=RLPF.ar(PinkNoise.ar(0.09),LFNoise2.kr(0.4).range(100,360),0.35);
        signal=LPF.ar((carrier+breath).tanh,1800)*env*amp;
        Out.ar(0,LeakDC.ar(signal)+CombC.ar(signal,0.4,0.193,2.8)*0.14);
    }),
    SynthDef(\submerged, { |dur=28|
        var env, fluid, bubbles, signal;
        RandSeed.ir(1,781);
        env=EnvGen.kr(Env.linen(0.05,dur-0.1,0.05),doneAction:2);
        fluid=RLPF.ar(BrownNoise.ar(0.2),LFNoise2.kr(0.45).range(95,270),0.5);
        bubbles=Ringz.ar(Dust2.ar(11)*0.028,LFNoise2.kr(4).range(90,750),0.07);
        signal=LeakDC.ar(LPF.ar(fluid+bubbles,1800));
        Out.ar(0,signal*env*0.48);
    })
];
render={ |name,duration,events,done|
    var messages=defs.collect { |def| [0.0,[\d_recv,def.asBytes]] }, score;
    events.do { |event,i| messages=messages.add([event[0],[\s_new,event[1],1000+i,0,0]++event.copyRange(2,event.size-1)]) };
    score=Score(messages.sort { |a,b| a[0]<b[0] });
    score.recordNRT(oscFilePath:output+/+(name++".osc"),outputFilePath:output+/+(name++".wav"),sampleRate:48000,headerFormat:"WAV",sampleFormat:"float",options:options,duration:duration,action:done);
};
render.("ritual_climax",42,[
    [4.0,\tectonic],
    [4.1,\long808,\freq,32,\dur,15,\amp,0.22],
    [7.5,\answer,\freq,43,\dur,22,\amp,0.22],
    [15.0,\long808,\freq,27.5,\dur,17,\amp,0.28],
    [23.0,\answer,\freq,36.4,\dur,17,\amp,0.29,\seed,11],
    [29.0,\long808,\freq,30.1,\dur,12,\amp,0.29]
],{
render.("watch_horn",22,[[0.1,\answer,\freq,39,\dur,20,\amp,0.55],[0.6,\long808,\freq,29,\dur,20,\amp,0.22]],{
render.("underwater",28,[[0.01,\submerged]],{
    "RITUAL_NRT_COMPLETE".postln; 0.exit;
});});});
)
