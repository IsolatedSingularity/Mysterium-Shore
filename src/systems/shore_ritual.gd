extends Node

## One owner for acquisition cues, descent pressure, climax and its cancellation.
var age := -1.0
var phase := "idle"
var completed := false
var _aftermath_pending := false
var recovery_count := 0
var _game: Node3D
var _player: ShorePlayer
var _lighthouse: ShoreLighthouse
var _basin: Node3D
var _horn: AudioStreamPlayer3D
var _noticed := false
var _clock := 0.0
var _ambience: MysteriumAmbience
var _depth_warned := false
var _breakoff: Node3D
const HYDRA_THRESHOLD_Z := 75.0
const HYDRA_BIRTH_DELAY := 3.8
var _hydra_visible_age := 0.0
var _hydra_recovered := false
var _hydra_last_position := Vector3.ZERO
var _hydra_tracking := false
var _hydra_forward_metres := 0.0

func configure(game: Node3D) -> void:
	name="ShoreRitual"
	_game=game
	_player=game.get_node("Player")
	_ambience=game.get_node("Ambience")
	_lighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	_basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	_basin.awakened.connect(_begin)
	_breakoff=game.get_node("ShoreWorld/Abyss/RitualBreakoff")
	_horn=AudioStreamPlayer3D.new()
	_horn.name="LighthouseWarning"
	_horn.stream=ShoreResourceCatalog.get_resource("res://assets/audio/maritime/ritual/watch_horn.wav")
	_horn.bus="Ritual"
	_horn.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
	_horn.panning_strength=0.45
	_horn.volume_db=-3.0
	_horn.attenuation_filter_cutoff_hz=12000
	add_child(_horn)

func _begin() -> void:
	if age>=0.0 or completed: return
	age=0.0
	phase="silence"
	_horn.stop()
	_ambience.set_ritual_mix(0.0)

func _physics_process(delta: float) -> void:
	_clock+=delta
	if phase=="recovery": return
	var depth := smoothstep(45.0,112.0,-_player.position.y)
	var pressure := depth*0.30
	var from_crown := (_lighthouse._curve_point(ShoreLighthouse.CROWN_T)-_player.global_position).normalized()
	_horn.global_position=_player.global_position+from_crown*35.0
	if age<0.0:
		_update_hydra_progress(delta)
		if not completed and _lighthouse.acquisition>0.9 and not _noticed and _ambience.request_warning("acquisition"):
			_noticed=true
			_horn.play()
		if not completed and depth>0.65 and not _depth_warned and not _horn.playing and _ambience.request_warning("descent"):
			_depth_warned=true
			_horn.volume_db=-2.0
			_horn.play()
		_player.ritual_shake=depth*0.11 if _horn.playing else 0.0
	else:
		age+=delta
		phase="silence" if age<ShoreExperience.WATER_RISE_START_SECONDS else ("flood" if age<ShoreExperience.LIFT_START_SECONDS else ("lift" if age<ShoreExperience.OVERWHELM_START_SECONDS else "overwhelm"))
		var surge := smoothstep(ShoreExperience.FLOOD_START_SECONDS,ShoreExperience.FLOOD_END_SECONDS,age)
		pressure=lerpf(0.3,1.0,surge)
		ShoreRedSeaState.rise=ShoreExperience.flood_fraction(age)*ShoreExperience.FLOOD_RISE_METRES
		ShoreRedSeaState.rise_velocity=ShoreExperience.flood_velocity(age)
		ShoreRedSeaState.agitation=surge
		var authored_age := age/ShoreExperience.RITUAL_TIME_SCALE
		_player.ritual_shake=surge*(0.55+0.45*pow(0.5+0.5*sin(authored_age*4.1),2))
		# Accelerating carrier, only applied when the body actually meets water.
		var onset := smoothstep(ShoreExperience.WATER_RISE_START_SECONDS,ShoreExperience.WATER_RISE_START_SECONDS+ShoreExperience.WATER_CARRIER_RESPONSE_SECONDS,age)
		_player.forced_upflow=onset*minf(6.2,ShoreRedSeaState.rise_velocity+2.4)
		_ambience.set_ritual_mix(age)
		_breakoff.update_contact(age,_lighthouse,delta)
		if age>=ShoreExperience.RITUAL_SECONDS and recovery_count==0:
			phase="recovery"
			recovery_count+=1
			completed=true
			_aftermath_pending=true
			_lighthouse.persistent_red=true
			_game._on_abyss_fall(_player)

	_lighthouse.finale_pressure=pressure

func reset_effects() -> void:
	# Shortcuts never restart the visible birth or once-only growth.
	_hydra_tracking=false
	_hydra_forward_metres=0.0
	age=-1.0
	phase="aftermath" if completed else "idle"
	_horn.stop()
	_noticed=completed
	_player.ritual_shake=0.0
	_player.forced_upflow=0.0
	_lighthouse.finale_pressure=0.0
	ShoreRedSeaState.rise=0.0
	ShoreRedSeaState.rise_velocity=0.0
	ShoreRedSeaState.agitation=0.0
	_basin.reset_after_respawn()
	_breakoff.reset()
	_ambience.set_ritual_mix(-1.0)
	_depth_warned=completed

# Called by the recovery coordinator only when gameplay is visible. Debug keys
# consume a pending opening without replaying it, but keep completed identity.
func reveal_aftermath(natural_recovery: bool) -> void:
	if not completed: return
	if natural_recovery: _hydra_recovered=true
	_lighthouse.aftermath_motion.begin(_lighthouse.aftermath_seed,natural_recovery and _aftermath_pending)
	_aftermath_pending=false

func developer_complete_at_spawn() -> void:
	# Development snapshot of completed, visible recovery. No ritual/birth playback.
	completed=true
	recovery_count=1
	_lighthouse.persistent_red=true
	reset_effects()
	reveal_aftermath(false)
	_hydra_recovered=true
	_hydra_visible_age=HYDRA_BIRTH_DELAY
	var motion=_lighthouse.aftermath_motion
	motion.age=38.0
	motion.growth_seconds=_lighthouse.hydra_growth_seconds
	motion.growth_age=34.0
	motion.growth=1.0
	motion.performance_stage="living"
	_lighthouse._aftermath.revealed=true
	_lighthouse._aftermath.age=38.0
	_player.reset_to_spawn()

func _update_hydra_progress(delta: float) -> void:
	if not completed or not _hydra_recovered or not _lighthouse.aftermath_motion.active or _game._is_respawning:
		_hydra_tracking=false
		return
	if _lighthouse.aftermath_motion.growth_age>=0.0: return
	# Visible recovery, spasm, held attention, then birth. No input or location gate.
	_hydra_visible_age+=maxf(delta,0.0)
	if _hydra_visible_age>=HYDRA_BIRTH_DELAY:
		_lighthouse.aftermath_motion.begin_growth(_lighthouse.hydra_growth_seconds)
