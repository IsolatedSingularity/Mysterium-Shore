extends Node3D
## Rigid enclosure, lens rings and luminous components give real parallax.
var glazing: ShaderMaterial
var _sources: Array[MeshInstance3D]=[]
var _materials: Array[ShaderMaterial]=[]
var _rings: Array[ShaderMaterial]=[]

func build(head: Node3D, room: MeshInstance3D, radius: float, bottom: float, height: float) -> void:
	name="LanternInterior"
	head.add_child(self)
	glazing=ShaderMaterial.new()
	glazing.shader=load("res://shaders/environment/lighthouse_glass.gdshader")
	room.set_meta("original_lamp_material",room.material_override)
	for i in 6:
		var lens := TorusMesh.new()
		lens.inner_radius=radius*0.43; lens.outer_radius=radius*0.51
		lens.rings=24; lens.ring_segments=8
		var ring := MeshInstance3D.new()
		var iron := ShaderMaterial.new()
		iron.shader=load("res://shaders/effects/lighthouse_inner_light.gdshader")
		iron.set_shader_parameter("lamp_color",Color("111c24"))
		ring.mesh=lens; ring.material_override=iron
		ring.position=Vector3(0,bottom+height*(0.16+float(i)*0.13),0)
		iron.set_shader_parameter("head_offset",ring.position.y)
		_rings.append(iron)
		add_child(ring)
	for i in 7:
		var node := MeshInstance3D.new()
		var source := SphereMesh.new()
		source.radius=radius*(0.17 if i>0 else 0.29)
		source.height=height*(0.16 if i>0 else 0.65)
		source.radial_segments=12; source.rings=6
		node.mesh=source
		var material := ShaderMaterial.new()
		material.shader=load("res://shaders/effects/lighthouse_inner_light.gdshader")
		material.set_shader_parameter("lamp_color",Color("b8d5ed"))
		node.material_override=material
		var a := float(i)*TAU/6.0
		node.position=Vector3(cos(a)*radius*0.62 if i>0 else 0.0,
			bottom+height*(0.26+float(i%3)*0.21) if i>0 else bottom+height*0.5,
			sin(a)*radius*0.62 if i>0 else 0.0)
		material.set_shader_parameter("head_offset",node.position.y)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node); _sources.append(node); _materials.append(material)
	visible=false

func update_state(motion: RefCounted, head: int) -> void:
	visible=motion.active
	if not visible: return
	glazing.set_shader_parameter("strain",motion.head_strain[head])
	glazing.set_shader_parameter("red_amount",motion.head_red[head])
	for i in _sources.size():
		var phase := fposmod(float(motion.signal_tick+head*41+i*17)*0.618,1.0)
		var energy: float=motion.head_light[head]*(0.30+phase*0.8)
		if motion.head_strain[head]>0.15 and phase<0.23: energy=0.018
		var red: float=motion.head_red[head] if i==head+2 else 0.0
		_materials[i].set_shader_parameter("lamp_color",Color("d9edff").lerp(Color("d91509"),red)*energy)

func set_reveal_height(height: float) -> void:
	glazing.set_shader_parameter("reveal_height",height)
	for material in _materials+_rings: material.set_shader_parameter("reveal_height",height)
