extends Node3D
## Authored colossal masses, using independent range/height/radius controls.
## Render compression keeps economical static proxies inside stable coordinates.
const COMPRESSION := 0.08
# azimuth, distance, height, foundation radius: metres in the optical authoring space.
# Two secondary masses and six distant silhouettes leave an open sector around
# the principal lighthouse. Dimensions are retained, never compensated for range.
const COMPOSITION := [
	Vector4(-2.97,52000,23925,2310), Vector4(2.80,100000,41400,4370),
	Vector4(-2.95,50000,40000,4000), Vector4(-1.83,150000,43000,4200),
	Vector4(1.78,100000,42000,4080), Vector4(0.15,75000,35100,2520),
	Vector4(2.35,115000,42750,2625), Vector4(0.70,65000,48100,3900)]
# Original identities retain grain phase, blackening, lean and reveal intervals.
const AUTHORED_IDS := [0,1,3,4,6,7,10,11]
# Individually paced nuclei, then pointwise consolidation; no three repeating waves.
const EMERGENCE := [Vector2(0.3,6.8),Vector2(2.1,9.2),
	Vector2(0.9,8.4),Vector2(4.6,12.7),Vector2(3.0,10.6),
	Vector2(7.2,14.4),Vector2(9.1,16.0),Vector2(3.7,11.3)]
var _anchors: Array[Vector3]=[]
var _towers: Array[MeshInstance3D]=[]
var _angles: Array[Vector2]=[]
var _velocities: Array[Vector2]=[]
var _motion_clock := 0.0
var _minds: Array=[]
var _held_targets: Array[Vector2]=[]
var _modes: Array[int]=[]
var _segments: Array=[]
var _segment_angles: Array=[]
var _segment_velocities: Array=[]
var _segment_holds: Array=[]
var _last_eye := Vector3.ZERO
var _player_speed := 0.0
var _remainder := 0.0
var revealed := false
var age := 0.0
var _materials: Array[ShaderMaterial] = []
func _ready() -> void:
	name="AftermathHorizon"
	visible=false
	for i in ShoreExperience.AFTERMATH_TOWERS:
		var spec: Vector4=COMPOSITION[i]
		var height := spec.z
		var at := Vector3(sin(spec.x)*spec.y,-80.0,cos(spec.x)*spec.y)
		_anchors.append(at)
		var mind=preload("res://src/world/lighthouse_mind.gd").new()
		mind.sparse=true; mind.configure(i%3==0,711+i*12037)
		_minds.append(mind); _held_targets.append(Vector2.ZERO); _modes.append(3)
		var material := ShaderMaterial.new()
		material.shader=preload("res://shaders/environment/horizon_lighthouse.gdshader")
		material.set_shader_parameter("phase",float(AUTHORED_IDS[i])*0.67)
		material.set_shader_parameter("height",height)
		material.set_shader_parameter("distance_veil",smoothstep(50000.0,150000.0,spec.y)*0.40)
		material.set_shader_parameter("blackening",0.78 if AUTHORED_IDS[i]==4 else 0.0)
		_materials.append(material)
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Rooted first quarter; three rigid masonry drums and a rigid lantern.
		# Paint/reveal coordinates remain in the original authored tower space.
		for shape in [[0.0,0.215,1.0,0.885]]:
			var mesh := CylinderMesh.new()
			mesh.height=(shape[1]-shape[0])*height
			mesh.bottom_radius=shape[2]*spec.w; mesh.top_radius=shape[3]*spec.w
			mesh.radial_segments=24; mesh.rings=1
			st.append_from(mesh,0,Transform3D(Basis.IDENTITY,Vector3(0,(shape[0]+shape[1])*height*0.5,0)))
		var tower := ShoreGeometry.add_static_mesh(self,"DistantTower",st.commit(),material,false)
		tower.position=at*COMPRESSION
		tower.scale=Vector3.ONE*COMPRESSION
		if AUTHORED_IDS[i]==7: tower.rotation.z=deg_to_rad(3.2)
		_angles.append(Vector2.ZERO); _velocities.append(Vector2.ZERO)
		_towers.append(tower)
		tower.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sections: Array=[]
		var cursor: Node3D=tower
		for j in 4:
			var part := MeshInstance3D.new()
			var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			var start: float=(j+1)*0.215
			var shapes: Array=[[start,start+0.215,1.0-0.115*(j+1),1.0-0.115*(j+2)]] if j<3 else [[0.86,0.89,0.64,0.64],[0.89,0.97,0.54,0.54],[0.97,1.0,0.58,0.05]]
			for shape in shapes:
				var mesh := CylinderMesh.new()
				mesh.height=(shape[1]-shape[0])*height
				mesh.bottom_radius=shape[2]*spec.w; mesh.top_radius=shape[3]*spec.w
				mesh.radial_segments=24; mesh.rings=1
				surface.append_from(mesh,0,Transform3D(Basis.IDENTITY,Vector3(0,((shape[0]+shape[1])*0.5-start)*height,0)))
			part.mesh=surface.commit(); part.name="RigidSection%d"%j
			var section_material: ShaderMaterial=material.duplicate()
			section_material.set_shader_parameter("section_origin",start*height)
			part.material_override=section_material
			cursor.add_child(part); part.position.y=0.215*height
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# Rounded masonry housing covers the moving cut without stretching it.
			if j<3:
				var socket := MeshInstance3D.new(); var sphere := SphereMesh.new()
				sphere.radius=(1.0-0.115*(j+1))*spec.w; sphere.height=sphere.radius*1.35
				sphere.radial_segments=24; sphere.rings=8
				socket.mesh=sphere; socket.material_override=section_material
				part.add_child(socket)
			sections.append(part); cursor=part
		_segments.append(sections)
		_segment_angles.append([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
		_segment_velocities.append([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
		_segment_holds.append([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
func _process(delta: float) -> void:
	if not revealed: return
	visible=true; age+=delta
	var camera := get_viewport().get_camera_3d()
	var travel := camera.global_position-_last_eye
	_player_speed=Vector2(travel.x,travel.z).length()/maxf(delta,0.0001) if travel.length()<3 else 0.0
	_last_eye=camera.global_position
	_remainder+=maxf(delta,0)
	while _remainder>=1.0/120.0-0.0000001:
		_remainder-=1.0/120.0; _motion_clock+=1.0/120.0
		for i in _towers.size():
			if _motion_clock<EMERGENCE[i].y: continue
			var mind=_minds[i]
			mind.observed=(-camera.global_basis.z).dot((_towers[i].global_position-camera.global_position).normalized())
			mind.tick(1.0/120.0,_player_speed,camera.global_position,0.0,false)
			var total := Vector2.ZERO
			for j in 4:
				var motor: Vector2=mind.trajectory(j,3)
				var target := motor*deg_to_rad(12.0 if j<3 else 7.0)
				if i%2==1: target.y=-target.y
				if mind.optical==mind.BLACK:
					if _modes[i]!=mind.BLACK: _segment_holds[i][j]=_segment_angles[i][j]
					target=_segment_holds[i][j]
				for axis in 2:
					var v= mind.spring(_segment_angles[i][j][axis],_segment_velocities[i][j][axis],target[axis],1.1+i*0.09+j*0.25,1.0/120.0)
					_segment_angles[i][j][axis]=v.x; _segment_velocities[i][j][axis]=v.y
				var angle: Vector2=_segment_angles[i][j]
				_segments[i][j].basis=Basis(Vector3.UP,angle.y*0.45)*Basis(Vector3.RIGHT,angle.x)*Basis(Vector3.FORWARD,angle.y)
				total+=angle
			_angles[i]=total
			_modes[i]=mind.optical
			_materials[i].set_shader_parameter("head_mode",mind.optical)
			_materials[i].set_shader_parameter("head_clock",mind.age)
			for segment in _segments[i]:
				segment.material_override.set_shader_parameter("head_mode",mind.optical)
				segment.material_override.set_shader_parameter("head_clock",mind.age)
	for i in _towers.size():
		_towers[i].position=camera.global_position+(_anchors[i]-camera.global_position)*COMPRESSION
	for i in _materials.size():
		_materials[i].set_shader_parameter("reveal",smoothstep(EMERGENCE[i].x,EMERGENCE[i].y,age))
		for segment in _segments[i]: segment.material_override.set_shader_parameter("reveal",smoothstep(EMERGENCE[i].x,EMERGENCE[i].y,age))

func telemetry() -> Array:
	return _minds.map(func(m): return m.telemetry())
