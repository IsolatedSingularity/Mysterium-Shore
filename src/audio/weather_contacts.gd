extends RefCounted
## Ambience-owned spatial beds selected by real, exposed rain contacts.
## No process loop, buses or independent weather clock in this helper.
const ROOT := "res://assets/audio/weather/materials/"
var voices: Dictionary={}
var targets: Dictionary={}
var events: Array[Dictionary]=[]
var _last_report: Dictionary={}

func build(director: Node3D) -> void:
	for surface in ["asphalt","metal","wood","water"]:
		var voice: AudioStreamPlayer3D=director._spatial("RainOn"+surface.capitalize(),ROOT+surface+".ogg",Vector3.ZERO,-80.0,3.0,"RainContacts",true)
		voice.max_distance=12.0;voice.max_db=-3.0
		voice.attenuation_filter_cutoff_hz=6500.0;voice.panning_strength=0.65
		voices[surface]=voice

func observe(contacts: Dictionary,clock: float) -> void:
	for surface in contacts:
		if not voices.has(surface): continue # Dedicated sand/gravel samples unresolved.
		var contact: Dictionary=contacts[surface].duplicate()
		contact["expires"]=clock+0.65
		targets[surface]=contact
		if clock-float(_last_report.get(surface,-10.0))>=1.0:
			_last_report[surface]=clock
			events.append({"clock":clock,"surface":surface,"position":str(contact.position),"count":contact.count,"source":ROOT+surface+".ogg","bus":"RainContacts"})
			if events.size()>512: events.pop_front()

func update(delta: float,state: Dictionary,player: Node3D,score_presence: float) -> void:
	if state.is_empty():return
	var clock: float=state.clock
	for surface in voices:
		var voice: AudioStreamPlayer3D=voices[surface]
		var target: Dictionary=targets.get(surface,{})
		var gain: float=-80.0
		if not target.is_empty() and clock<=float(target.expires) and player.camera_water_depth<=0.0:
			# Keep real impact positions, including exterior contacts seen from shelter.
			if voice.volume_db<-65.0: voice.global_position=target.position
			else: voice.global_position=voice.global_position.lerp(target.position,1.0-exp(-delta*5.0))
			var amount: float=clampf(float(target.count)/4.0,0.15,1.0)
			gain=-8.0+linear_to_db(maxf(0.01,float(state.rain_intensity)*amount))-score_presence*3.0
			gain-=(1.0-float(state.rain_exposure))*10.0
		voice.volume_db=lerpf(voice.volume_db,gain,1.0-exp(-delta*6.0))
