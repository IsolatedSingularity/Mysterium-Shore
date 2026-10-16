extends RefCounted
## One double-sided screen-reading surface. Both faces compose after air fog;
## split priorities previously exposed a dark seam during eye/wave crossings.
static func attach(top: ShaderMaterial) -> void:
	top.render_priority=-90
	top.next_pass=null

static func sync(_top: ShaderMaterial, _parameters: Array) -> void:
	pass # Kept for existing water-owner callers; there is no duplicated material.
