extends RefCounted
## Pair adapter only. Mutable intentions belong to two distinct controller objects.
const Mind = preload("res://src/world/lighthouse_mind.gd")
const STATIC := 0
const RED := 1
const BLACK := 2
const WHITE := 3
var heads := [Mind.new(),Mind.new()]
var states := ["stare","search"]
var previous := ["stare","search"]
var state_age := Vector2.ZERO
var optics := Vector2i(WHITE,WHITE)
var optical_age := Vector2.ZERO
var static_edges := Vector2i.ZERO
var static_release := Vector2(100,100)
var stationary := 0.0
var last_stationary := 0.0
var speed := 0.0
var player_position := Vector3.ZERO
var player_forward := Vector3.FORWARD
var _last_position := Vector3.ZERO
var _observed := false
var attention := [Vector3.ZERO,Vector3.ZERO]
var gaze_error := Vector2.ZERO
var observed := Vector2.ZERO
var turn := Vector2.ZERO
var drive := Vector2.ZERO
var body_yaw := Vector2.ZERO
var body_velocity := Vector2.ZERO
var crown_angles := [Vector2.ZERO,Vector2.ZERO]
var crown_goal := [Vector2.ZERO,Vector2.ZERO]
var locked := false

func _init() -> void: configure(711)
func configure(sequence_seed: int) -> void:
	for h in 2: heads[h].configure(h==0,sequence_seed+7919*h)

func observe(delta: float, position: Vector3, forward: Vector3) -> void:
	if delta<=0: return
	var travel := position-_last_position
	speed=Vector2(travel.x,travel.z).length()/delta if _observed and travel.length()<3 else 0.0
	_last_position=position; _observed=true
	player_position=position; player_forward=forward

func enter(head: int, state: String, duration: float) -> void:
	heads[head].enter(state,duration)

func tick(dt: float, _growth: float, loads: Vector2, _opening_age: float=-1.0) -> void:
	for h in 2:
		var mind=heads[h]
		mind.observed=observed[h]; mind.gaze_error=gaze_error[h]; mind.crown_goal=crown_goal[h]
		mind.tick(dt,speed,player_position,loads[h],locked)
		states[h]=mind.state; previous[h]=mind.previous; state_age[h]=mind.age
		optics[h]=mind.optical; optical_age[h]=mind.optical_age; static_release[h]=mind.static_release; static_edges[h]=mind.static_edges
		attention[h]=mind.remembered_player if mind.attention_kind=="remembered" else player_position
		turn[h]=mind.turn; drive[h]=mind.drive; body_yaw[h]=mind.body_yaw; body_velocity[h]=mind.body_velocity
		crown_angles[h]=mind.crown_angles
	stationary=heads[0].stationary; last_stationary=heads[0].last_stationary

func breathing(head: int, delay: float) -> float: return heads[head].breathing(delay)
static func spring(x: float, v: float, target: float, omega: float, dt: float) -> Vector2: return Mind.spring(x,v,target,omega,dt)
func telemetry() -> Dictionary:
	return {"heads":heads.map(func(h): return h.telemetry()),"states":states.duplicate(),"previous":previous.duplicate(),
		"state_age":[state_age.x,state_age.y],"optics":[optics.x,optics.y],"optical_age":[optical_age.x,optical_age.y],
		"static_edges":[static_edges.x,static_edges.y],"static_release":[static_release.x,static_release.y],
		"stationary":stationary,"last_stationary":last_stationary,"speed":speed,"drive":[drive.x,drive.y],"turn":[turn.x,turn.y],"gaze_error":[gaze_error.x,gaze_error.y]}
