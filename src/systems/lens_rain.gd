extends Node

var material: ShaderMaterial
var _rng := RandomNumberGenerator.new()
var _drops: PackedVector4Array = []
var _ages: PackedFloat32Array = []
var _lifetimes: PackedFloat32Array = []
var _speeds: PackedFloat32Array = []
var _arrival := 0.0
var _cursor := 0
var _weather: Node
var _player: Node3D

func configure(target: ShaderMaterial) -> void:
	material = target
	_rng.seed = 92137
	for i in 16:
		_drops.append(Vector4.ZERO)
		_ages.append(0.0)
		_lifetimes.append(1.0)
		_speeds.append(0.0)
		_ages[i] = 10.0

func _spawn(i: int) -> void:
	_drops[i] = Vector4(_rng.randf_range(0.04,0.96),_rng.randf_range(0.03,0.8),_rng.randf_range(0.003,0.006),0.0)
	_ages[i] = 0.0
	_lifetimes[i] = _rng.randf_range(0.8,2.6)
	_speeds[i] = _rng.randf_range(0.02,0.10)

func _process(delta: float) -> void:
	if material == null: return
	if _player==null: _player=get_parent().get_node_or_null("Player")
	if _weather==null: _weather=get_parent().get_node_or_null("WeatherDirector")
	if _weather==null or _player==null: return
	var state: Dictionary=_weather.get_state()
	var exposure: float=state.rain_exposure
	var submerged: bool=_player.camera_water_depth>0.0
	var direction: Vector2=state.wind_direction
	var eye: Camera3D=_player.get_node("FirstPersonCamera")
	var lateral := eye.global_basis.x.dot(Vector3(direction.x,0,direction.y))*float(state.wind_strength)
	var incoming: Vector3=-state.rain_velocity.normalized()
	var facing := maxf(0.0,(-eye.global_basis.z).dot(incoming))
	var arrival_exposure := exposure*lerpf(0.20,1.0,facing)
	var slope := lateral*(0.35+float(state.gust)*0.65)
	material.set_shader_parameter("drop_slant",slope)
	_arrival-=delta
	if _arrival<=0.0:
		_arrival=_rng.randf_range(0.45,1.2)/maxf(0.12,float(state.rain_intensity)*(1.0+float(state.gust)*0.6))
		if not submerged and _rng.randf()<arrival_exposure:
			_spawn(_cursor)
			_cursor=(_cursor+1)%16
	for i in 16:
		_ages[i] += delta
		if exposure<0.2: _ages[i]+=delta*2.0
		var drop := _drops[i]
		if submerged or _ages[i]>_lifetimes[i] or drop.y>1.06:
			drop.w=0.0
			_drops[i]=drop
			continue
		var slide := smoothstep(0.5,2.0,_ages[i])
		drop.y += delta*_speeds[i]*slide
		drop.x += slope*delta*_speeds[i]*slide/1.77778
		drop.w = smoothstep(0.0,0.15,_ages[i])*(1.0-smoothstep(_lifetimes[i]-0.5,_lifetimes[i],_ages[i]))
		_drops[i] = drop
	material.set_shader_parameter("drops",_drops)
