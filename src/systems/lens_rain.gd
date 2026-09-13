extends Node

var material: ShaderMaterial
var _rng := RandomNumberGenerator.new()
var _drops: PackedVector4Array = []
var _ages: PackedFloat32Array = []
var _lifetimes: PackedFloat32Array = []
var _speeds: PackedFloat32Array = []

func configure(target: ShaderMaterial) -> void:
	material = target
	_rng.seed = 92137
	for i in 16:
		_drops.append(Vector4.ZERO)
		_ages.append(0.0)
		_lifetimes.append(1.0)
		_speeds.append(0.0)
		_spawn(i)
		_ages[i] = _rng.randf_range(0.0,_lifetimes[i])

func _spawn(i: int) -> void:
	_drops[i] = Vector4(_rng.randf_range(0.03,0.97),_rng.randf_range(-0.1,0.75),_rng.randf_range(0.003,0.009),0.0)
	_ages[i] = 0.0
	_lifetimes[i] = _rng.randf_range(2.5,7.0)
	_speeds[i] = _rng.randf_range(0.014,0.065)

func _process(delta: float) -> void:
	if material == null: return
	var player := get_parent().get_node_or_null("Player") as Node3D
	var exposure := 1.0-smoothstep(4.0,24.0,-player.position.y) if player != null else 1.0
	for i in 16:
		_ages[i] += delta
		if _ages[i]>_lifetimes[i] or _drops[i].y>1.06: _spawn(i)
		var drop := _drops[i]
		var slide := smoothstep(0.5,2.0,_ages[i])
		drop.y += delta*_speeds[i]*slide
		drop.x += sin(_ages[i]*2.0+float(i))*delta*0.0015*slide
		drop.w = smoothstep(0.0,0.25,_ages[i])*(1.0-smoothstep(_lifetimes[i]-0.8,_lifetimes[i],_ages[i]))*exposure
		_drops[i] = drop
	material.set_shader_parameter("drops",_drops)
