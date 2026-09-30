class_name ShoreChasmProgression
extends Node

const APPROACH_START_Z := 42.0
const FULL_EFFECT_Z := 139.0

var _player: Node3D
var _world: Node3D
var _ambience: Node3D
var _weather: ShoreWeatherDirector
var _post_material: ShaderMaterial
var _influence := 0.0


func configure(player: Node3D, world: Node3D, ambience: Node3D, weather: ShoreWeatherDirector, post_material: ShaderMaterial) -> void:
	_player = player
	_world = world
	_ambience = ambience
	_weather = weather
	_post_material = post_material
	name = "ChasmProgression"


func _process(delta: float) -> void:
	if _player == null:
		return
	var target := smoothstep(APPROACH_START_Z, FULL_EFFECT_Z, _player.global_position.z)
	if Vector2(_player.position.x,_player.position.z-196.0).length()<112.0:
		target=maxf(target,smoothstep(6.0,25.0,-_player.position.y))
	var response := 1.0 - exp(-delta * (0.72 if target > _influence else 0.46))
	_influence = lerpf(_influence, target, response)
	_distribute_influence()


func force_influence_for_qa(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)
	_distribute_influence()


func _distribute_influence() -> void:
	if _weather != null:
		_weather.set_chasm_influence(_influence)
	if _world != null and _world.has_method("update_chasm_influence"):
		_world.update_chasm_influence(_influence)
	if _world != null and _world.has_method("update_abyss_watch"):
		_world.update_abyss_watch(_influence, (_player.get_node("FirstPersonCamera") as Node3D).global_position)
	if _ambience != null and _ambience.has_method("update_chasm_influence"):
		_ambience.update_chasm_influence(_influence)
	if _player.has_method("set_abyss_influence"):
		_player.set_abyss_influence(_influence)
	if _post_material != null:
		_post_material.set_shader_parameter("abyss_influence", _influence)


func get_influence() -> float:
	return _influence


static func influence_for_z(z: float) -> float:
	return smoothstep(APPROACH_START_Z, FULL_EFFECT_Z, z)
