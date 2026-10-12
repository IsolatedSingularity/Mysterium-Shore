extends Node3D
## Authored colossal masses, using independent range/height/radius controls.
## Render compression keeps economical static proxies inside stable coordinates.
const COMPRESSION := 0.08
# azimuth, distance, height, foundation radius: metres in the optical authoring space.
# Three near masses interrupt the sky; middle silhouettes overlap; remote heads
# establish depth. No twelve full rigs, uniform rescale, or camera/FOV changes.
const COMPOSITION := [
	Vector4(-2.91,29700,23925,2310), Vector4(-2.73,18860,41400,4370),
	Vector4(-2.67,37800,32200,2170), Vector4(-1.91,12480,40000,4000),
	Vector4(-1.38,29000,43000,4200), Vector4(-1.73,51200,43200,3040),
	Vector4(-0.87,16560,42000,4080), Vector4(0.86,39600,35100,2520),
	Vector4(-0.67,17020,55500,4625), Vector4(0.18,35200,48400,4180),
	Vector4(0.25,46500,42750,2625), Vector4(0.49,28600,48100,3900)]
# Individually paced nuclei, then pointwise consolidation; no three repeating waves.
const EMERGENCE := [Vector2(0.3,6.8),Vector2(2.1,9.2),Vector2(6.4,13.8),
	Vector2(0.9,8.4),Vector2(4.6,12.7),Vector2(8.0,15.0),
	Vector2(3.0,10.6),Vector2(7.2,14.4),Vector2(1.6,9.8),
	Vector2(5.4,13.2),Vector2(9.1,16.0),Vector2(3.7,11.3)]
# Preserve the liked optical ratios while range increases independently per tower.
const BASELINE_RANGES := [18000.0,8200.0,27000.0,3900.0,14500.0,32000.0,6900.0,22000.0,4600.0,16000.0,31000.0,11000.0]
var _anchors: Array[Vector3]=[]
var _towers: Array[MeshInstance3D]=[]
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
		var material := ShaderMaterial.new()
		material.shader=preload("res://shaders/environment/horizon_lighthouse.gdshader")
		material.set_shader_parameter("phase",float(i)*0.67)
		material.set_shader_parameter("height",height)
		material.set_shader_parameter("distance_veil",smoothstep(4000.0,32000.0,BASELINE_RANGES[i])*0.40)
		material.set_shader_parameter("blackening",0.78 if i==4 else 0.0)
		_materials.append(material)
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for shape in [[0.0,0.86,1.0,0.54],[0.86,0.89,0.64,0.64],[0.89,0.97,0.54,0.54],[0.97,1.0,0.58,0.05]]:
			var mesh := CylinderMesh.new()
			mesh.height=(shape[1]-shape[0])*height
			mesh.bottom_radius=shape[2]*spec.w; mesh.top_radius=shape[3]*spec.w
			mesh.radial_segments=24; mesh.rings=1
			st.append_from(mesh,0,Transform3D(Basis.IDENTITY,Vector3(0,(shape[0]+shape[1])*height*0.5,0)))
		var tower := ShoreGeometry.add_static_mesh(self,"DistantTower",st.commit(),material,false)
		tower.position=at*COMPRESSION
		tower.scale=Vector3.ONE*COMPRESSION
		if i==7: tower.rotation.z=deg_to_rad(3.2)
		_towers.append(tower)
		tower.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _process(delta: float) -> void:
	if not revealed: return
	visible=true; age+=delta
	var camera := get_viewport().get_camera_3d()
	for i in _towers.size():
		_towers[i].position=camera.global_position+(_anchors[i]-camera.global_position)*COMPRESSION
	for i in _materials.size():
		_materials[i].set_shader_parameter("reveal",smoothstep(EMERGENCE[i].x,EMERGENCE[i].y,age))
