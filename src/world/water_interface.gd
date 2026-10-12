extends RefCounted
## One shader source/mesh/height owner, two face-specific passes. The top stays
## opaque so fog still reads its depth. Only the underside reads screen color.
static func attach(top: ShaderMaterial) -> void:
	var underside := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code="#define WATER_UNDERSIDE\n"+top.shader.code
	underside.shader=shader
	underside.render_priority=-110 # Before coastal fog (-100), after opaque depth.
	for uniform in top.shader.get_shader_uniform_list():
		underside.set_shader_parameter(uniform.name,top.get_shader_parameter(uniform.name))
	top.next_pass=underside

static func sync(top: ShaderMaterial, parameters: Array) -> void:
	if top.next_pass==null: return
	for parameter in parameters:
		top.next_pass.set_shader_parameter(parameter,top.get_shader_parameter(parameter))
