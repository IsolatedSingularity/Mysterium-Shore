extends RefCounted

static func make_stream() -> AudioStreamWAV:
	var rate := 22050
	var frames := rate*2
	var pcm := PackedByteArray()
	pcm.resize(frames*2)
	var phase := 0.0
	for i in frames:
		var t := float(i)/rate
		var cycle := fposmod(t,0.5)
		var frequency := lerpf(740.0,1280.0,smoothstep(0.0,0.32,cycle))
		phase += TAU*frequency/rate
		var gate := smoothstep(0.0,0.018,cycle)*(1.0-smoothstep(0.35,0.43,cycle))
		var envelope := minf(1.0,float(i)/220.0)*minf(1.0,float(frames-i)/220.0)
		var sample := (sin(phase)+sin(phase*3.0)*0.22)*gate*envelope*0.36
		pcm.encode_s16(i*2,int(sample*32767.0))
	var stream := AudioStreamWAV.new()
	stream.mix_rate = rate
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.data = pcm
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	return stream
