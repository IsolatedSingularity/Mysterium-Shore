extends Node3D
## A dozen cheap silhouettes. No collision, shadow maps, beams or animation rigs.
var revealed := false
var age := 0.0
var _materials: Array[ShaderMaterial] = []
func _ready() -> void:
	name="AftermathHorizon"
	visible=false
	for i in ShoreExperience.AFTERMATH_TOWERS:
		var angle := lerpf(-2.8,0.25,float(i)/11.0)
		var distance_m := 1600.0+float((i*7)%5)*620.0
		var height := 430.0+float((i*3)%7)*115.0
		var at := Vector3(sin(angle)*distance_m,-8.0,cos(angle)*distance_m)
		var material := ShaderMaterial.new()
		material.shader=preload("res://shaders/environment/horizon_lighthouse.gdshader")
		material.set_shader_parameter("phase",float(i)*0.67)
		material.set_shader_parameter("height",height)
		_materials.append(material)
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for spec in [[0.0,0.86,0.075,0.027],[0.86,0.89,0.042,0.042],[0.89,0.97,0.032,0.032],[0.97,1.0,0.037,0.004]]:
			var mesh := CylinderMesh.new()
			mesh.height=(spec[1]-spec[0])*height
			mesh.bottom_radius=spec[2]*height; mesh.top_radius=spec[3]*height
			mesh.radial_segments=10; mesh.rings=1
			st.append_from(mesh,0,Transform3D(Basis.IDENTITY,Vector3(0,(spec[0]+spec[1])*height*0.5,0)))
		var tower := ShoreGeometry.add_static_mesh(self,"DistantTower",st.commit(),material,false)
		tower.position=at
		tower.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _process(delta: float) -> void:
	if not revealed: return
	visible=true; age+=delta
	for i in _materials.size():
		_materials[i].set_shader_parameter("reveal",smoothstep(2.0+float(i)*0.6,15.0+float(i)*0.6,age))
