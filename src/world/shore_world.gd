class_name MysteriumWorld
extends Node3D

## Runtime composition root for the coastal environment. Geometry, ocean,
## reusable props, abyss presentation, and the lighthouse are isolated systems
## so agents can change one domain without reopening a thousand-line generator.

signal abyss_fall(body: Node3D)

const TerrainScript := preload("res://src/world/terrain_builder.gd")
const OceanScript := preload("res://src/world/ocean_system.gd")
const PropFieldScript := preload("res://src/world/prop_field.gd")
const AbyssScript := preload("res://src/world/abyss_system.gd")
const LighthouseScript := preload("res://src/world/lighthouse_system.gd")

const ROAD_END_Z := 142.0
var _terrain: ShoreTerrain
var _ocean: ShoreOcean
var _props: ShorePropField
var _abyss: ShoreAbyss
var _lighthouse: ShoreLighthouse


func _ready() -> void:
	var road_curve := Callable(self, "road_center")
	_terrain = TerrainScript.new()
	add_child(_terrain)
	_terrain.build(road_curve)
	_ocean = OceanScript.new()
	add_child(_ocean)
	_ocean.build(road_curve)
	_props = PropFieldScript.new()
	add_child(_props)
	_props.build(road_curve)
	_abyss = AbyssScript.new()
	add_child(_abyss)
	_abyss.player_fell.connect(func(body: Node3D): abyss_fall.emit(body))
	_abyss.build(road_curve)
	_lighthouse = LighthouseScript.new()
	add_child(_lighthouse)
	_lighthouse.build()


func road_center(z: float) -> float:
	return sin(z * 0.031) * 4.3 + sin(z * 0.078 + 0.6) * 1.15


func update_weather(wind_strength: float, wind_direction: Vector2, rain_intensity: float) -> void:
	if _ocean != null:
		_ocean.update_weather(wind_strength, wind_direction, rain_intensity)
	if _props != null:
		_props.update_weather(wind_strength, wind_direction)
	if _abyss != null:
		_abyss.update_weather(wind_strength, wind_direction)


func update_chasm_influence(influence: float) -> void:
	if _props != null:
		_props.update_chasm_influence(influence)
	if _abyss != null:
		_abyss.update_chasm_influence(influence)
	if _lighthouse != null:
		_lighthouse.update_chasm_influence(influence)


func update_daylight(daylight: float) -> void:
	if _abyss != null:
		_abyss.update_daylight(daylight)


func update_abyss_watch(influence: float, watcher_position: Vector3) -> void:
	if _props != null:
		_props.update_abyss_watch(influence, watcher_position)
	if _lighthouse != null:
		_lighthouse.update_abyss_watch(influence, watcher_position)


func get_lighthouse_target() -> Vector3:
	if _lighthouse != null:
		return _lighthouse.get_landmark_target()
	return ShoreLighthouse.ISLAND_POSITION + Vector3(0.0, ShoreLighthouse.TOWER_HEIGHT * 0.53, 0.0)


func get_resource_cache_stats() -> Dictionary:
	return ShoreResourceCatalog.cache_stats()
