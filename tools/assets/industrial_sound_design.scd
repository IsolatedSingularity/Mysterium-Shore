// Original NRT pressure/structure gestures, not continuous drones.
// sclang -D tools/assets/industrial_sound_design.scd <absolute project root>
(
var root=thisProcess.argv[0], output=root+/+"assets/audio/industrial";
var options=ServerOptions.new.numOutputBusChannels_(1).numInputBusChannels_(0).memSize_(131072);
var defs,render;
File.mkdir(output);
defs=[
 SynthDef(\pressure, { |seed=419,dur=9|
  var env,rate,excitation,body,sub,metal,signal;
  RandSeed.ir(1,seed);
  env=EnvGen.kr(Env([0,0.8,1,0.3,0],[0.4,2.0,2.8,3.8],[-3,2,-2,-5]),doneAction:2);
  rate=LFNoise2.kr(0.7).range(27,39);
  excitation=LPF.ar(PinkNoise.ar(0.35),700)*(0.6+LFNoise2.kr(7).range(0,0.4));
  body=Mix(Ringz.ar(excitation,[58,91,137,203,317],[0.7,0.5,0.32,0.18,0.12],[0.18,0.13,0.1,0.07,0.03]));
  sub=LPF.ar(VarSaw.ar(rate*[1,1.009],0,0.25).sum,170)*0.13;
  metal=BPF.ar(PinkNoise.ar(0.1),LFNoise2.kr(2).range(420,1100),0.2);
  signal=HPF.ar(LeakDC.ar((body+sub+metal).tanh),22)*env*0.52;
  Out.ar(0,signal);
 }),
 SynthDef(\settle, { |seed=811|
  var env,hit,body,scrape,signal;
  RandSeed.ir(1,seed);
  env=EnvGen.kr(Env.linen(0.01,1.2,6.5),doneAction:2);
  hit=Decay2.ar(Impulse.ar(0)+DelayN.ar(Impulse.ar(0),1,0.47)*0.28,0.006,0.08)*PinkNoise.ar(0.4);
  body=Mix(Ringz.ar(hit,[31,47,73,113,179,281,607],[4.2,3.4,2.8,2.1,1.6,0.9,0.3],[0.6,0.5,0.4,0.3,0.23,0.12,0.04]));
  scrape=BPF.ar(BrownNoise.ar(0.15),LFNoise2.kr(4).range(170,950),0.32)*EnvGen.kr(Env([0,1,0],[0.2,1.4]));
  signal=HPF.ar(LeakDC.ar((body+scrape).tanh),23)*env*0.55;
  Out.ar(0,signal);
 }),
 SynthDef(\drain, { |seed=32|
  var env,water,drop,signal;
  RandSeed.ir(1,seed);
  env=EnvGen.kr(Env([0,1,0.35,0],[0.07,1.8,3.1],[-2,-2,-4]),doneAction:2);
  water=RLPF.ar(BrownNoise.ar(0.35),LFNoise2.kr(3).range(180,900),0.4);
  drop=Ringz.ar(Dust2.ar(13)*0.07,LFNoise2.kr(8).range(280,1400),0.06);
  signal=HPF.ar(LeakDC.ar((water+drop).tanh),45)*env*0.45;
  Out.ar(0,signal);
 })];
render={ |name,duration,done|
 var messages=defs.collect { |def| [0.0,[\d_recv,def.asBytes]] },score;
 messages=messages.add([0.02,[\s_new,name.asSymbol,1000,0,0]]);
 score=Score(messages);
 score.recordNRT(oscFilePath:root+/+"artifacts/qa/"++name++".osc",outputFilePath:output+/+(name++".wav"),sampleRate:48000,headerFormat:"WAV",sampleFormat:"int16",options:options,duration:duration,action:done);
};
render.("pressure",10,{render.("settle",9,{render.("drain",6,{"INDUSTRIAL_NRT_COMPLETE".postln;0.exit;});});});
)
