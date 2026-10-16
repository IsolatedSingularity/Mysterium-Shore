extends Node3D
## Fixed, terrain-derived contacts. The shared ocean clock drives spray and sound.
var ocean: ShoreOcean
var contacts: Array[Dictionary] = []
var _spray: Array[GPUParticles3D] = []
var _previous: Array[float] = []
var _cooldown: Array[float] = []
var impact_count := 0
func configure(owner_ocean: ShoreOcean) -> void:
	ocean=owner_ocean
	name="CoastalContacts"
	var ground: ShoreGroundSurface=ocean.get_parent().get_node("Terrain").ground
	for z in [-58.0,-34.0,-10.0,14.0,38.0,62.0,86.0,110.0]:
		var road: float=ocean._road_curve.call(z)
		var low := road-50.0
		var high := road-14.0
		for step in 14:
			var x := (low+high)*0.5
			if ground.height(x,z)<ShoreSeaState.LEVEL-0.08: low=x
			else: high=x
		var at := Vector3((low+high)*0.5,0,z)
		at.y=ground.height(at.x,z)
		# Terrain's bedding ribs define the exposed rock face. No invented rocks.
		var slope := absf(ground.height(at.x+0.7,z)-ground.height(at.x-0.7,z))/1.4
		var rock := smoothstep(0.13,0.25,slope)
		contacts.append({"position":at,"rock":rock,"strength":0.0,"impact":false})
		_previous.append(ocean.surface_height(at)); _cooldown.append(0.0)
		var spray := GPUParticles3D.new()
		spray.name="ContactSpray%d"%_spray.size()
		spray.emitting=false; spray.one_shot=true; spray.explosiveness=0.92
		spray.amount=18; spray.lifetime=0.75; spray.fixed_fps=30
		spray.use_fixed_seed=true; spray.seed=711+_spray.size()
		spray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mesh := QuadMesh.new(); mesh.size=Vector2(0.10,0.18)
		var material := StandardMaterial3D.new()
		material.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
		material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color=Color(0.60,0.70,0.72,0.65)
		material.vertex_color_use_as_albedo=true
		material.roughness=0.85
		mesh.material=material; spray.draw_pass_1=mesh
		var process := ParticleProcessMaterial.new()
		process.direction=Vector3(0.25,1,0); process.spread=42
		process.gravity=Vector3(0,-9.81,0)
		process.initial_velocity_min=1.8+rock*0.8; process.initial_velocity_max=2.5+rock*1.7
		process.scale_min=0.35; process.scale_max=1.2
		process.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		process.emission_box_extents=Vector3(0.18,0.04,1.1)
		var ramp := Gradient.new()
		ramp.set_color(0,Color(1,1,1,0.7)); ramp.set_color(1,Color(1,1,1,0))
		var texture := GradientTexture1D.new(); texture.gradient=ramp
		process.color_ramp=texture; spray.process_material=process
		add_child(spray); spray.position=at+Vector3.UP*0.08
		_spray.append(spray)
func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	for i in contacts.size():
		var c: Dictionary=contacts[i]
		var at: Vector3=c.position
		var height := ocean.surface_height(at)
		var speed := (height-_previous[i])/maxf(delta,0.00001)
		_previous[i]=height; _cooldown[i]=maxf(0,_cooldown[i]-delta)
		c.strength=clampf((height-at.y+0.2)*0.8+maxf(0,speed)*0.5,0,1)
		c.impact=false
		if camera==null or camera.global_position.distance_to(at)>65: continue
		if height>at.y+0.08 and speed>0.15 and _cooldown[i]<=0:
			_spray[i].position.y=height+0.04
			_spray[i].amount_ratio=lerpf(0.22,1.0,float(c.rock))
			_spray[i].restart(); _cooldown[i]=2.3
			c.impact=true; impact_count+=1
