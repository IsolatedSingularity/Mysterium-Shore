extends SceneTree
## Focused physical-source fixture. No full-game art/performance claim.
class Listener extends CharacterBody3D:
	var camera_water_depth := 0.0
class Director extends Node3D:
	func _stream(path: String,looping: bool) -> AudioStream:
		var stream: AudioStream=load(path).duplicate()
		if stream is AudioStreamWAV: stream.loop_mode=AudioStreamWAV.LOOP_FORWARD if looping else AudioStreamWAV.LOOP_DISABLED
		if stream is AudioStreamOggVorbis: stream.loop=looping
		return stream
var failures: Array[String]=[]
var field = preload("res://src/audio/outdoor_rain_patches.gd").new()
var player: Listener
var state := {"clock":100.0,"rain_velocity":Vector3(0,-27,0),"rain_intensity":0.9,"rain_exposure":1.0}

func _initialize() -> void: run.call_deferred()
func check(ok: bool,label: String) -> void:
	if not ok: failures.append(label);push_error(label)
func box(parent: Node3D,at: Vector3,size: Vector3,surface: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position=at
	body.set_meta("footstep_surface",surface)
	var shape := CollisionShape3D.new()
	var geometry := BoxShape3D.new()
	geometry.size=size;shape.shape=geometry
	body.add_child(shape);parent.add_child(body)
	return body
func advance(seconds: float) -> void:
	for i in roundi(seconds*60.0):
		await physics_frame
		state.clock+=1.0/60.0
		field.physics_update(1.0/60.0,state,player)
		field.update(1.0/60.0,state,player,0.0)
func positions() -> Dictionary:
	var result: Dictionary={}
	for slot in field.slots:
		if slot.key!="": result[slot.key]=slot.voice.global_position
	return result
func run() -> void:
	var game := Node3D.new();root.add_child(game)
	var world := Node3D.new();world.name="ShoreWorld";game.add_child(world)
	box(world,Vector3(0,-0.25,0),Vector3(80,0.5,80),"asphalt")
	var car := box(world,Vector3(2,1,0),Vector3(2,2,4),"metal")
	player=Listener.new();game.add_child(player);player.position=Vector3(0,1,0)
	var director := Director.new();game.add_child(director)
	AudioServer.add_bus();AudioServer.set_bus_name(AudioServer.bus_count-1,"RainContacts")
	field.build(director)
	await advance(3.0)
	var before := positions()
	check(before.size()>2,"fixture discovered road and car")
	for i in 4:
		player.rotation.y+=PI/2
		await advance(0.5)
	var after := positions()
	for key in before:
		check(after.has(key) and before[key].distance_to(after[key])<0.00001,"yaw displaced stationary patch "+key)
	var car_slot: Dictionary={}
	for slot in field.slots:
		if slot.key!="" and slot.surface=="metal": car_slot=slot;break
	check(not car_slot.is_empty(),"car metadata selected metal")
	if not car_slot.is_empty():
		var old: Vector3=car_slot.voice.global_position
		car.position.x+=1.0
		await advance(0.2)
		check(car_slot.voice.global_position.distance_to(old+Vector3.RIGHT)<0.00001,"moving collider carries patch")
		state.rain_exposure=0.0
		await advance(1.0)
		check(car_slot.gain>0.01,"listener shelter preserves exposed car rain")
		box(world,Vector3(3,5,0),Vector3(4,0.2,6),"roof")
		await advance(2.0)
		check(not car_slot.exposed and car_slot.gain<0.01,"cover above impacted car suppresses its rain")
	player.camera_water_depth=1.0
	await advance(4.0)
	for slot in field.slots: check(float(slot.gain)<0.0001,"underwater fades patch")
	player.camera_water_depth=0.0
	await advance(1.0)
	var recovered := false
	for slot in field.slots:
		if slot.gain>0.01: recovered=true
	check(recovered,"emerge restores exposed patches")
	player.position=Vector3(100,1,0)
	state.clock=0.0
	await advance(4.0)
	for slot in field.slots: check(slot.key=="","walk away releases old voices after fade")
	player.position=Vector3(0,1,0)
	await advance(3.0)
	var returned := positions()
	var original_road_returned := false
	for key in before:
		if str(key).begins_with("cell:") and returned.has(key):original_road_returned=true
	check(original_road_returned,"weather clock reset does not lock out original road sites")
	check(field.max_queries<=4,"query budget")
	check(field.slots.size()==12,"voice budget")
	var result := {"failures":failures,"telemetry":field.telemetry(),"limits":"Synthetic collision fixture, not subjective localization or whole-game performance."}
	var out := "res://artifacts/r6a-outdoor-audio/patch-contract.json"
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("R6A_PATCH_CONTRACT_","PASS" if failures.is_empty() else "FAIL",failures)
	for slot in field.slots: slot.voice.stop();slot.voice.stream=null
	# AudioServer retires stopped playback on its next mixer block.
	await create_timer(0.25).timeout
	game.queue_free();await process_frame
	quit(0 if failures.is_empty() else 2)
