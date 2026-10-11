extends SceneTree
## Observe existing benchmark flags without changing shipping rendering settings.
var process_ms:Array[float]=[]
var physics_ms:Array[float]=[]
var render_cpu_ms:Array[float]=[]
var render_gpu_ms:Array[float]=[]
var game:Node3D
func _initialize()->void:call_deferred("run")
func run()->void:
	if DisplayServer.get_name()=="headless":quit(2);return
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate();root.add_child(game)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	process_frame.connect(sample)
func sample()->void:
	if not is_instance_valid(game) or not game._performance_enabled or game._performance_warmup>0:return
	process_ms.append(Performance.get_monitor(Performance.TIME_PROCESS)*1000)
	physics_ms.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000)
	render_cpu_ms.append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))
	render_gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
	if process_ms.size()==1440:
		print("ROAD_PROFILE_INDICATORS ",JSON.stringify({"process_ms":stats(process_ms),"physics_ms":stats(physics_ms),"viewport_render_cpu_ms":stats(render_cpu_ms),"viewport_render_gpu_ms":stats(render_gpu_ms),"note":"Monitor snapshots may lag a frame; zero GPU timing means unavailable, not zero GPU work. Wall-clock PERF result remains authoritative."}))
func stats(values:Array[float])->Dictionary:
	var sorted:=values.duplicate();sorted.sort();var total:=0.0
	for value in sorted:total+=value
	return {"samples":values.size(),"average":total/values.size(),"p95":sorted[int(ceil(values.size()*0.95))-1],"max":sorted[-1]}
