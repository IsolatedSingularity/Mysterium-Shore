extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var terrain=game.get_node("ShoreWorld/Terrain")
	var actual=terrain.get_node("HillMaintenanceSteps")
	var recorder=preload("res://tests/integration/r5a_construction_survey.gd").Recorder.new()
	recorder.build(terrain,game._world.road_center)
	assert(recorder.route==actual.route and recorder.bearings==actual.bearings)
	var flights=[];var max_support:=0.0;var min_corner:=INF
	for f in recorder.flights:
		var run:=Vector2(f.b.x-f.a.x,f.b.z-f.a.z).length()-float(f.start_flat)-float(f.end_flat)
		var rise:=absf(float(f.b.y-f.a.y))
		var boardwalk:=rise/run<0.12
		var count:=maxi(ceili(run/.38),ceili(rise/.19))
		flights.append({"rise":rise,"run":run,"boardwalk":boardwalk,"riser":0.0 if boardwalk else rise/count,"going":0.0 if boardwalk else run/count})
	for b in recorder.bearings:
		max_support=maxf(max_support,b.top-b.ground)
		for dx in [-b.section*.5,b.section*.5]:
			for dz in [-b.section*.5,b.section*.5]:min_corner=minf(min_corner,terrain.ground.height(b.x+dx,b.z+dz)-b.bottom)
	var missing_edges=[]
	for l in recorder.landings:
		for edge in 4:
			for k in 40:
				var t:=(k+.5)/40.0
				var p: Vector3=l.at+Vector3((-.5 if edge==0 else .5)*l.size.x,0,(t-.5)*l.size.y) if edge<2 else l.at+Vector3((t-.5)*l.size.x,0,(-.5 if edge==2 else .5)*l.size.y)
				var guarded:=false;var portal:=false
				for g in recorder.guards:
					if Geometry3D.get_closest_point_to_segment(p,g.a,g.b).distance_to(p)<.3:guarded=true;break
				for span in recorder.spans:
					var closest:=Geometry3D.get_closest_point_to_segment(p,span.a,span.b)
					if absf(closest.y-p.y)<.25 and Vector2(closest.x-p.x,closest.z-p.z).length()<1.42:portal=true;break
				if not guarded and not portal and p.y-terrain.ground.height(p.x,p.z)>.6:missing_edges.append(str(p))
	var result={"flights":flights,"bearing_count":recorder.bearings.size(),"max_exposed_support":max_support,"minimum_corner_embed":min_corner,"unprotected_exposed_edge_samples":missing_edges,"guard_count":recorder.guards.size(),"shelf":str(actual.shelf),"status":"MEASURED, not structural engineering certification"}
	FileAccess.open("res://artifacts/r5a-review/final-survey.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	recorder.free()
	print("CANDIDATE_SURVEY_COMPLETE ",JSON.stringify(result))
	await game._quit_cleanly(0)
