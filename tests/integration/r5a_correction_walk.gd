extends "res://tests/integration/r5a_candidate_route.gd"
var recording:=false
var readback_pending:=false
var reached_top:=false
var started:=0
var next_frame:=0
var frames:Array=[]
var motion_out:="res://artifacts/r5a-correction/walk/"
func _initialize() -> void:
	OUT="res://artifacts/r5a-correction/route/"
	DirAccess.make_dir_recursive_absolute(motion_out+"walk")
	process_frame.connect(record_frame)
	super._initialize()
func capture(label:String,target:Vector3) -> void:
	if label=="trail-entry":
		started=Time.get_ticks_msec();next_frame=started;recording=true
	if label=="hill-witness":reached_top=true
	await super.capture(label,target)
func walk(target:Vector2) -> void:
	await super.walk(target)
	if recording and (failed or (reached_top and target.is_equal_approx(Vector2(game._world.road_center(62),62)))):
		recording=false
		while readback_pending:await process_frame
		FileAccess.open(motion_out+"frames.json",FileAccess.WRITE).store_string(JSON.stringify(frames,"  "))
		print("CONTINUOUS_WALK_RECORDED frames=",frames.size()," completed=",not failed," wall_ms=",Time.get_ticks_msec()-started)
func record_frame() -> void:
	if not recording or readback_pending or Time.get_ticks_msec()<next_frame:return
	readback_pending=true
	await RenderingServer.frame_post_draw
	var now:=Time.get_ticks_msec();var file:="walk/%05d.png"%frames.size()
	root.get_texture().get_image().save_png(motion_out+file)
	frames.append({"file":file,"clip":"walk","elapsed_ms":now-started,"position":str(player.position)})
	next_frame=now+100;readback_pending=false
