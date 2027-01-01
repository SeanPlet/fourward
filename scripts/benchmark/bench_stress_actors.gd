class_name BenchStressActors
extends Node3D
## Everything of the stress corridor that moves (docs/BENCHMARKING.md section 16): the race of
## four racers on the real `RaceSimulation`, stepped by a `SimulationDriver` and driven by the
## recorded scripts of `BenchStressRace` (no AI); the rigged racer visuals; the follow camera on
## the local racer; the HUD shell bound to the race; the moving hazard of the course, drawn at
## the race tick (`CourseVisuals.set_race_tick`); and the capped effects. A race that ends
## starts again in place, so any duration is valid; the restarts are counted.
##
## With the simulation switched off, a kinematic stand-in takes its place: every racer runs in
## its start lane at the speed of the race (18 m/s) from the end of the countdown, on the same
## tick clock, and the race starts again when the stand-ins reach the finish. Nothing steps.

const LOCAL_LABEL: String = "local"
## Tolerance of the moving hazard: its visual and its proxy agree within this many metres.
const HAZARD_TOLERANCE_M: float = 0.001
## The FLOW effects of one racer by their part names (`RacerEffects.PART_NAMES`, the node names of
## the layout `PER_SHAPE` of Phase 02), in the order of the record.
const FLOW_EFFECT_NODES: PackedStringArray = [
	"SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1", "PipsTier2", "PipsTier3",
	"PipsUnlit", "Trail", "Accent",
]
## Task 03-phase03-performance (KI-071): the effects are built in the layout `MERGED` of the race
## screen (three multimeshes per racer, "Sparks", "Pips" and "Streaks"), and the record counts the
## nine parts of Phase 02 and the grind sparks of Phase 03 by `RacerEffects.get_drawn_count`.
const EFFECT_PARTS: PackedStringArray = [
	"SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1", "PipsTier2", "PipsTier3",
	"PipsUnlit", "Trail", "Accent", "GrindSparks",
]
## The events of the FLOW record (task 02-phase02-performance), counted per racer slot.
const FLOW_EVENTS: Dictionary = {
	"flow_grants": RaceEvents.FLOW_GRANTED, "perfect_actions": RaceEvents.PERFECT_ACTION,
	"powerstep_qualified": RaceEvents.POWERSTEP_QUALIFIED,
	"mini_turbos": RaceEvents.POWERSTEP_CASHOUT, "boosts": RaceEvents.BOOST_STARTED,
	"overdrives": RaceEvents.OVERDRIVE_STARTED,
}
## The step time of one tick is counted in bins of 1 microsecond up to this many; the last bin
## holds every longer step. Made once: the record does not grow with the run (KI-061).
const STEP_BINS: int = 8192
## The offscreen indicator of a rival points at this height above its feet and stands this share
## of the view inside the edges (as `RaceScreen`).
const MARKER_HEIGHT_M: float = 1.0
const MARKER_INSET: Vector2 = Vector2(0.025, 0.045)
## The nodes of each racer's FLOW effects that a part of `--phase02-off` hides (task
## 02-phase02-performance-fix1-2; `BenchArgs.PHASE02_PARTS`). In the layout `MERGED` (task
## 03-phase03-performance) the sparks share "Sparks" with the grind sparks, and the trail and the
## accent share "Streaks": hiding one of them hides the other (the record names the nodes hidden).
const PHASE02_EFFECT_PARTS: Dictionary = {
	"sparks": ["Sparks"],
	"pips": ["Pips"],
	"trail": ["Streaks"],
	"accent": ["Streaks"],
}
## `--part-costs` (the same task; section 16.14): the parts of `advance_to` that are timed on the
## main thread in each measured frame, in the order in which they run.
const PART_NAMES: PackedStringArray = [
	"simulation", "racers", "anchors", "camera", "fx_place", "flow_effects", "train",
	"hud_state", "hud_advance", "markers", "audio",
]
## The storage of the part costs is made for this many frames per second of the measured
## interval, plus the slack (as `BenchRecorder.reserve`); a frame beyond it is appended and counted.
const PART_FRAME_RATE_BOUND: int = 2000
const PART_RESERVE_SLACK_FRAMES: int = 64
## The share of the frames that the record calls the slowest (by the time from the start of one
## `advance_to` to the start of the next).
const PART_SLOWEST_SHARE: float = 0.01
## `--phase02-toggle`: the toggled parts are drawn in the even blocks of this many measured frames
## and hidden in the odd ones.
const TOGGLE_BLOCK_FRAMES: int = 64

var camera: FollowCamera = null
var racers: Array[RacerVisual] = []
var hud: RaceHud = null
var driver: SimulationDriver = null
var emitters: Array[GPUParticles3D] = []
## Task 02-phase02-performance: the FLOW effects of every racer and the feedback cues. Set before
## `build`.
var flow_effects_enabled: bool = false
var audio_enabled: bool = false
var flow_effects: Array[RacerEffects] = []
var audio: AudioManager = null
## Task 02-phase02-performance-fix1-2: the parts of Phase 02 that are not drawn (`--phase02-off`).
## Set before `build`.
var phase02_off: PackedStringArray = PackedStringArray()
## `--part-costs` and `--phase02-toggle` (the same task). Set before `build`.
var part_costs: bool = false
var phase02_toggle: PackedStringArray = PackedStringArray()
## Task 03-phase03-performance: the visuals of the course (the track layer, or null), whose pieces
## and preview arrows the check of the traversal items looks for in the view. Set before `build`.
var track_visuals: CourseVisuals = null

var _race: BenchStressRace = null
var _slots: PackedInt32Array = PackedInt32Array()
var _course: RaceCourse = null
var _config: SimulationConfig = null
var _simulation_on: bool = true
var _train: CourseVisuals = null
var _track: CorridorTrack = null
var _bus: RaceEventBus = RaceEventBus.new()
var _simulation: RaceSimulation = null
var _setup: RaceSetup = null
var _players: Array[InputScriptPlayer] = []
var _seconds: float = 0.0
var _global_ticks: int = 0
var _races: int = 0
var _hits: int = 0
var _falls: int = 0
var _hash_target: int = -1
var _hash_text: String = ""
var _hash_race_tick: int = -1
var _ticks_after_interval: int = 0
var _token_glow: GPUParticles3D = null
var _streaks: GPUParticles3D = null
## The kinematic stand-in: two states, the length of its race in ticks, its start tick.
var _stand_in_previous: RaceState = RaceState.new()
var _stand_in_current: RaceState = RaceState.new()
var _stand_in_race_ticks: int = 1
## The interpolation fraction of the last drawn moment (the stand-in draws with its own).
var _shown_fraction: float = 1.0
var _fx_record: Dictionary = {}
## One node per racer slot that is drawn where the racer is (as `RacerStandIn.show_motion`
## places a racer); the boot trail and the sparks of that racer hang on it, so the effects layer
## is the same with the racers layer on or off.
var _fx_anchors: Array[Node3D] = []
## The FLOW record: event counts per slot over the run and in race 1.
var _flow_counts: Dictionary = {}
var _flow_counts_race_1: Dictionary = {}
var _flow_meter_max: Dictionary = {}
## Per part of `EFFECT_PARTS`: the instances made for it over all racers at the build (its cap per
## racer, `part_cap`), and the most instances drawn: of all racers together in one frame, and of one
## racer. The instances of the three multimeshes of every racer at the build (task
## 03-phase03-performance).
var _effect_caps_at_build: PackedInt32Array = PackedInt32Array()
var _merged_instances_at_build: int = 0
var _effect_drawn_max: PackedInt32Array = PackedInt32Array()
var _effect_drawn_max_racer: PackedInt32Array = PackedInt32Array()
var _effect_frames: int = 0
## Task 02-phase02-performance-fix1-1 (REV-02-PERF-3): per effect the most instances that the racers
## can show at once, summed over the racers (the instances made, except the lit pips of a tier: a
## charge of N lights N of the three, `RacerEffects._draw_pips`), and the frames of the measured
## interval in which all racers together showed that many.
var _effect_drawable_total: PackedInt32Array = PackedInt32Array()
var _effect_frames_at_cap: PackedInt32Array = PackedInt32Array()
## The feedback cues over the run (the manager counts per race only).
var _audio_problems: PackedStringArray = PackedStringArray()
var _cues_played: int = 0
var _cues_dropped: int = 0
var _cue_counts: Dictionary = {}
var _voices_max: int = 0
## The most voices at once that played no cue of Phase 03 (`BenchTraversalCheck.CUES`; task
## 03-phase03-performance): the voices of the cues of Phase 02 alone.
var _voices_max_without_phase03: int = 0
## The step time of each tick inside the measured interval (`begin_measure`, `end_measure`): from
## the end of the inputs of the tick to its first confirmed event, or to its end if it had none.
var _measuring: bool = false
var _step_started_usec: int = -1
var _step_bins: PackedInt32Array = PackedInt32Array()
var _step_count: int = 0
var _step_sum_usec: int = 0
var _step_max_usec: int = 0
var _measured_frames: int = 0
var _marker_slots: PackedInt32Array = PackedInt32Array()
var _marker_places: Array[OffscreenIndicators.Placement] = []
## `--phase02-off`: whether the camera shows the feedback of Phase 02, and the nodes hidden.
var _camera_feedback: bool = true
var _phase02_hidden: PackedStringArray = PackedStringArray()
## `--part-costs`: the microseconds of each part per measured frame (row = frame, column = part of
## `PART_NAMES`), the time from the start of a frame's `advance_to` to the start of the next (-1
## while unknown), the rows used and appended beyond the reserve, and the frame being timed (-1
## when none is).
var _part_usec: PackedInt32Array = PackedInt32Array()
var _part_interval_usec: PackedInt32Array = PackedInt32Array()
var _part_frames: int = 0
var _part_frames_beyond: int = 0
var _part_reserved_frames: int = 0
var _part_row: int = -1
var _part_mark_usec: int = 0
var _part_last_row: int = -1
var _part_last_start_usec: int = 0
## `--phase02-toggle`: the toggled nodes, their names, whether they are hidden now, and how often
## they were switched.
var _toggle_3d: Array[Node3D] = []
var _toggle_2d: Array[CanvasItem] = []
var _toggle_names: PackedStringArray = PackedStringArray()
var _toggle_hidden: bool = false
var _toggle_switches: int = 0
## The check of the traversal items on a course with rails or branches (null on another course).
var _traversal_check: BenchTraversalCheck = null


## Builds the actors of the race. `train` is the visual of the moving proxies (or null when the
## train layer is off); `track` holds the tokens (the track layer, or the tokens planned without
## it when only the effects need them; null when neither is built).
func build(race: BenchStressRace, preset: BenchPreset, layers: PackedStringArray,
		simulation_on: bool, hud_on: bool, train: CourseVisuals, track: CorridorTrack,
		camera_far: float) -> void:
	_race = race
	_course = race.course
	_config = race.simulation
	_slots = race.slots()
	_simulation_on = simulation_on
	_train = train
	_track = track
	camera = FollowCamera.new()
	camera.name = "camera"
	camera.configure(load(FollowCamera.CONFIG_PATH) as FollowCameraConfig, _course)
	camera.far = camera_far
	add_child(camera)
	camera.current = true
	driver = SimulationDriver.new()
	driver.name = "driver"
	driver.auto_advance = false
	add_child(driver)
	driver.tick_completed.connect(_on_tick_completed)
	# The step timer listens first, before the HUD and the cues (they connect in `begin_race`).
	_bus.event_confirmed.connect(_on_first_event)
	_step_bins.resize(STEP_BINS)
	if layers.has("racers"):
		for slot: int in _slots:
			var visual: RacerVisual = RacerVisual.new()
			visual.name = "racer_%d" % slot
			add_child(visual)
			visual.set_variant(slot)
			racers.append(visual)
	if layers.has("fx"):
		for slot: int in _slots:
			var anchor: Node3D = Node3D.new()
			anchor.name = "fx_slot_%d" % slot
			add_child(anchor)
			_fx_anchors.append(anchor)
		_build_fx(preset)
	if hud_on:
		var layer: CanvasLayer = CanvasLayer.new()
		layer.name = "hud_layer"
		add_child(layer)
		hud = (load(RaceHud.SCENE_PATH) as PackedScene).instantiate() as RaceHud
		hud.name = "hud"
		layer.add_child(hud)
		hud.configure(_course, _config, HudConfig.load_default(),
				load(HudRoster.PLACEHOLDER_PATH) as HudRoster, _race.flow)
	if flow_effects_enabled:
		_build_flow_effects()
	if audio_enabled:
		audio = AudioManager.new()
		audio.name = "audio"
		add_child(audio)
		_audio_problems = audio.configure(AudioCueSet.load_default(),
				_race.flow if _race.flow != null else FlowConfig.new())
		audio.cue_played.connect(_on_cue_played)
		audio.cue_dropped.connect(_on_cue_dropped)
	apply_phase02_off()
	collect_phase02_toggle()
	if not _course.rails.is_empty() or not _course.routes.is_empty():
		_traversal_check = BenchTraversalCheck.new()
		_traversal_check.configure(_slots, {"track": track_visuals != null,
				"simulation": simulation_on, "racers": not racers.is_empty(),
				"flow_effects": flow_effects_enabled, "hud": hud != null, "audio": audio != null})
	for slot: int in _slots:
		_flow_counts[slot] = _zero_counts()
		_flow_counts_race_1[slot] = _zero_counts()
		_flow_meter_max[slot] = 0
	_start_race()


## The tick at whose end the state hash is taken: ticks since the start of the run, over all
## races (`round((warmup + duration) * ticks_per_second)`).
func set_hash_target(ticks: int) -> void:
	_hash_target = ticks


## Moves everything to this scenario time: the driver steps the ticks that are due (or the
## stand-in follows the tick clock), then racers, camera, train, effects and HUD are drawn.
func advance_to(seconds: float) -> void:
	if _measuring:
		if part_costs:
			_part_start(Time.get_ticks_usec())
		if not (_toggle_3d.is_empty() and _toggle_2d.is_empty()):
			toggle_at(_measured_frames)
	var frame_seconds: float = maxf(seconds - _seconds, 0.0)
	_seconds = seconds
	if _simulation_on:
		if not driver.is_running():
			_start_race()
		driver.advance(frame_seconds)
		_part_mark(0)
		_show(driver.get_previous_state(), driver.get_current_state(),
				driver.get_interpolation_fraction(), frame_seconds)
	else:
		var fraction: float = _stand_in_at(seconds)
		_part_mark(0)
		_show(_stand_in_previous, _stand_in_current, fraction, frame_seconds)
	_part_row = -1


## After the measured interval: steps on, tick by tick, until the hash target is reached when
## the driver fell behind (it drops ticks of long frames); the count is recorded.
func finish_interval() -> void:
	if not _simulation_on or _hash_target < 0:
		return
	var tick_seconds: float = _config.tick_seconds()
	while _global_ticks < _hash_target:
		if not driver.is_running():
			_start_race()
		var before: int = _global_ticks
		driver.advance(tick_seconds)
		_ticks_after_interval += _global_ticks - before
		if _global_ticks == before and driver.is_running():
			break


## Shows the race at this scenario time for a capture, the same in every run: a fresh race is
## stepped (or the stand-in placed) to the tick of that time, and the camera cuts to it.
func freeze_at(seconds: float) -> void:
	var target: int = roundi(seconds * float(_config.ticks_per_second))
	if not _simulation_on:
		_stand_in_at(float(target) * _config.tick_seconds())
		camera.reset()
		_show(_stand_in_previous, _stand_in_current, 1.0, 0.0)
		_freeze_effects()
		return
	var frozen: RaceSimulation = RaceSimulation.new()
	var frozen_setup: RaceSetup = _race.make_setup(0)
	if frozen.setup(frozen_setup) != OK:
		return
	var frozen_bus: RaceEventBus = RaceEventBus.new()
	var players: Array[InputScriptPlayer] = _make_players(frozen)
	if hud != null:
		hud.begin_race(frozen_bus, _race.local_slot, frozen_setup.race_id)
	var previous: RaceState = RaceState.new()
	var current: RaceState = RaceState.new()
	frozen.copy_state_to(current)
	var inputs: Array[InputFrame] = []
	for step: int in mini(target, frozen.get_limit_ticks()):
		inputs.clear()
		for player: InputScriptPlayer in players:
			player.write_frame(frozen.get_tick(), inputs)
		frozen_bus.publish_all(frozen.step(inputs))
		previous.copy_from(current)
		frozen.copy_state_to(current)
		if hud != null:
			hud.advance(_config.tick_seconds())
	camera.reset()
	_show(previous, current, 1.0, 0.0)
	_freeze_effects()


## The effects of a frozen moment: every emitter starts again with its fixed seed, simulated for
## one lifetime where it now stands, and then stands still, so that a capture shows the same
## particles in every run. Called only for a capture, after the measured interval.
func _freeze_effects() -> void:
	for emitter: GPUParticles3D in emitters:
		emitter.preprocess = emitter.lifetime
		emitter.speed_scale = 0.0
		emitter.restart(true)


## The race part of a result: tick rate, ticks, races, hits and the state hash.
func simulation_record() -> Dictionary:
	if not _simulation_on:
		return {
			"enabled": false,
			"stand_in": "kinematic: start lanes at %s m/s from the end of the countdown"
					% _race.movement.base_speed_mps,
			"ticks_per_second": _config.ticks_per_second,
			"stand_in_race_ticks": _stand_in_race_ticks,
		}
	return {
		"enabled": true,
		"ticks_per_second": _config.ticks_per_second,
		"ticks_stepped": _global_ticks,
		"ticks_after_interval": _ticks_after_interval,
		"dropped_ticks_last_race": driver.get_dropped_ticks(),
		"races": _races,
		"restarts": maxi(_races - 1, 0),
		"hits": _hits,
		"falls": _falls,
		"hash_tick": _hash_target,
		"state_hash": _hash_text,
		"state_hash_race_tick": _hash_race_tick,
		"race_seed": _race.race_seed,
		"course_id": String(_course.course_id),
		"speed_mps": _race.movement.base_speed_mps,
		"local_slot": _race.local_slot,
		"scripts": _script_ids(),
		# Added by task 02-phase02-performance: the cost of the race inside the drawn frames.
		"step_usec": step_record(),
	}


## The effects part of a result: the configured amounts and the emitters that were built.
func effects_record() -> Dictionary:
	var record: Dictionary = _fx_record.duplicate(true)
	record["emitters_built"] = emitters.size()
	record["particles_built"] = particle_total()
	return record


## The sum of the amounts of every emitter: fixed for the life of the actors.
func particle_total() -> int:
	var total: int = 0
	for emitter: GPUParticles3D in emitters:
		total += emitter.amount
	return total


## The largest distance between a moving proxy of the race and its visual at the drawn moment;
## -1 without a train.
func hazard_error_m() -> float:
	if _train == null:
		return -1.0
	var state: RaceState = driver.get_current_state() if _simulation_on else _stand_in_current
	var previous: RaceState = driver.get_previous_state() if _simulation_on else (
			_stand_in_previous)
	var fraction: float = driver.get_interpolation_fraction() if _simulation_on else (
			_shown_fraction)
	var field: HazardField = HazardField.new(_course.build_proxies(), _config)
	var proxies: Array[CollisionProxy] = _course.build_proxies()
	var worst: float = 0.0
	for index: int in proxies.size():
		if proxies[index].schedule == null:
			continue
		var node: MeshInstance3D = _train.proxy_node(proxies[index].id)
		var mid: float = 0.0
		for bound: int in [HazardField.S_MIN, HazardField.S_MAX]:
			mid += 0.5 * lerpf(field.bound_at(index, bound, previous.tick - previous.start_tick),
					field.bound_at(index, bound, state.tick - state.start_tick), fraction)
		worst = maxf(worst, absf(-node.position.z - mid))
	return worst


func get_race_state() -> RaceState:
	return driver.get_current_state() if _simulation_on else _stand_in_current


func get_global_ticks() -> int:
	return _global_ticks


## The races begun since the build, counting the race of the build (with the simulation off, the
## races of the stand-in that its tick clock has reached).
func races_begun() -> int:
	return _races


func _start_race() -> void:
	_races += 1
	if not _simulation_on:
		_simulation = RaceSimulation.new()
		_setup = _race.make_setup(0)
		_simulation.setup(_setup)
		_simulation.copy_state_to(_stand_in_previous)
		_simulation.copy_state_to(_stand_in_current)
		var race_seconds: float = _course.finish_s / maxf(_race.movement.base_speed_mps, 0.001)
		_stand_in_race_ticks = (_simulation.get_start_tick()
				+ ceili(race_seconds / _config.tick_seconds()) + 1)
		_configure_racers(_simulation.get_params())
		camera.reset()
		if hud != null:
			hud.begin_race(_bus, _race.local_slot, _setup.race_id)
		_begin_feedback()
		return
	var first_event: int = _bus.last_event_id() + 1 if _races > 1 else 0
	_setup = _race.make_setup(first_event)
	_simulation = RaceSimulation.new()
	var error: Error = _simulation.setup(_setup)
	if error != OK:
		push_error("BenchStressActors: the race cannot be set up (%s)" % error_string(error))
		return
	_players = _make_players(_simulation)
	driver.start(_simulation, _setup.config, _provide_inputs, _bus)
	_configure_racers(_simulation.get_params())
	camera.reset()
	if hud != null:
		hud.begin_race(_bus, _race.local_slot, _setup.race_id)
	_begin_feedback()


## The FLOW effects start again for the new race, seeded by the race and the slot as on the race
## screen, and the cues hear the bus of the race. With the FLOW effects off, the HUD shows no
## callout, no speed line and no flash: its callouts and its overlay do not hear the race (the
## standings and the FLOW panel do), as in a corridor without FLOW.
func _begin_feedback() -> void:
	if hud != null and not flow_effects_enabled:
		for observer: Callable in [hud.get_callout_model().observe_event,
				hud.get_boost_overlay().observe_event]:
			if _bus.event_confirmed.is_connected(observer):
				_bus.event_confirmed.disconnect(observer)
		hud.set_reduced_effects(true)
	for index: int in flow_effects.size():
		flow_effects[index].configure(_race.effects_config(),
				_race.race_seed + _slots[index], RacerVisual.variant_color(_slots[index]))
	if audio != null:
		audio.begin_race(_bus, _race.local_slot, _setup.race_id)


func _make_players(simulation: RaceSimulation) -> Array[InputScriptPlayer]:
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in _race.scripts:
		players.append(InputScriptPlayer.new(recording, _config, simulation.get_start_tick()))
	return players


func _configure_racers(params: MovementParams) -> void:
	for visual: RacerVisual in racers:
		visual.configure(params)


func _provide_inputs(tick: int, inputs: Array[InputFrame]) -> void:
	for player: InputScriptPlayer in _players:
		player.write_frame(tick, inputs)
	# The driver steps the simulation right after this call (SimulationDriver).
	_step_started_usec = Time.get_ticks_usec() if _measuring else -1


## The first confirmed event of a tick ends its step time (the bus publishes after the step).
func _on_first_event(_event: RaceEvent) -> void:
	_end_step()


func _end_step() -> void:
	if _step_started_usec < 0:
		return
	var spent: int = maxi(Time.get_ticks_usec() - _step_started_usec, 0)
	_step_started_usec = -1
	_step_bins[mini(spent, STEP_BINS - 1)] += 1
	_step_count += 1
	_step_sum_usec += spent
	_step_max_usec = maxi(_step_max_usec, spent)


func _on_tick_completed(_tick: int) -> void:
	_end_step()
	_global_ticks += 1
	for event: RaceEvent in driver.get_tick_events():
		if _measuring and _traversal_check != null:
			_traversal_check.observe_event(event)
		if event.type == RaceEvents.HIT:
			_hits += 1
		elif event.type == RaceEvents.FELL:
			_falls += 1
		else:
			_count_flow_event(event)
	if _global_ticks == _hash_target:
		_hash_text = SimHash.to_hex(_simulation.state_hash())
		_hash_race_tick = _simulation.get_tick()


## Puts the stand-in at the tick of this time: every racer in its start lane, `s` growing at the
## race speed after the countdown. Returns the interpolation fraction.
func _stand_in_at(seconds: float) -> float:
	var exact: float = seconds / _config.tick_seconds()
	var clock: int = floori(exact)
	var race_tick: int = posmod(clock, _stand_in_race_ticks)
	@warning_ignore("integer_division")
	var races_begun: int = maxi(clock, 0) / _stand_in_race_ticks + 1
	_races = maxi(_races, races_begun)
	_write_stand_in(_stand_in_previous, maxi(race_tick - 1, 0))
	_write_stand_in(_stand_in_current, race_tick)
	return clampf(exact - float(clock), 0.0, 1.0)


func _write_stand_in(state: RaceState, race_tick: int) -> void:
	state.tick = race_tick
	var racing_ticks: int = maxi(race_tick - state.start_tick, 0)
	state.phase = RaceState.Phase.RACING if race_tick >= state.start_tick else (
			RaceState.Phase.COUNTDOWN)
	var speed: float = _race.movement.base_speed_mps
	for racer: RacerState in state.racers:
		var lane: int = _course.start_lanes[racer.slot]
		racer.motion.reset_to_lane(lane, _course.lane_center(lane))
		racer.motion.s = speed * float(racing_ticks) * _config.tick_seconds()
		racer.motion.forward_speed = speed if racing_ticks > 0 else 0.0


func _show(previous: RaceState, current: RaceState, fraction: float,
		frame_seconds: float) -> void:
	_shown_fraction = fraction
	for index: int in racers.size():
		var visual: RacerVisual = racers[index]
		var slot: int = _slots[index]
		var before: RacerState = previous.racer_of_slot(slot)
		var now: RacerState = current.racer_of_slot(slot)
		if before != null and now != null:
			visual.show_racer(_course, before, now, current.tick, fraction)
	_part_mark(1)
	for index: int in _fx_anchors.size():
		var before_fx: RacerState = previous.racer_of_slot(_slots[index])
		var now_fx: RacerState = current.racer_of_slot(_slots[index])
		if before_fx != null and now_fx != null:
			_place_anchor(_fx_anchors[index], before_fx.motion, now_fx.motion, fraction)
	_part_mark(2)
	var local_before: RacerState = previous.racer_of_slot(_race.local_slot)
	var local_now: RacerState = current.racer_of_slot(_race.local_slot)
	if local_before != null and local_now != null:
		if flow_effects_enabled and _camera_feedback:
			# The boost field of view and the shake of task 02-flow-hud-feedback (RaceScreen).
			camera.follow_racers(local_before, local_now, previous.tick, fraction,
					_config.tick_seconds(), frame_seconds)
		else:
			camera.follow_states(local_before.motion, local_now.motion, fraction,
					_config.tick_seconds(), frame_seconds)
		_part_mark(3)
		_place_fx(local_now)
	else:
		_part_mark(3)
	_part_mark(4)
	if not flow_effects.is_empty():
		_show_flow_effects(previous, current, fraction)
	_part_mark(5)
	if _train != null:
		_train.set_race_tick(previous.tick - previous.start_tick,
				current.tick - current.start_tick, fraction)
	_part_mark(6)
	if hud != null:
		hud.show_state(current)
		_part_mark(7)
		hud.advance(frame_seconds)
		_part_mark(8)
		if flow_effects_enabled:
			_show_markers(previous, current, fraction)
	_part_mark(9)
	if audio != null:
		audio.show_state(current)
		audio.advance(frame_seconds)
		var voices: int = audio.get_active_voices()
		_voices_max = maxi(_voices_max, voices)
		if voices > _voices_max_without_phase03:
			_voices_max_without_phase03 = maxi(_voices_max_without_phase03,
					_voices_without_phase03())
	_part_mark(10)
	if _measuring:
		_measured_frames += 1
		if _traversal_check != null:
			_traversal_check.observe_frame(current, racers, camera, hud, audio, track_visuals,
					_race.previews.size())


## Puts an anchor where `RacerStandIn.show_motion` draws a racer between two motions: a racer
## put back along the route is not drawn on the way back.
func _place_anchor(anchor: Node3D, previous: MotionState, current: MotionState,
		fraction: float) -> void:
	var weight: float = clampf(fraction, 0.0, 1.0)
	if current.route_id != previous.route_id or current.s < previous.s:
		weight = 1.0
	var s: float = lerpf(previous.s, current.s, weight)
	var frame: Transform3D = _course.centerline_transform(current.route_id, s)
	anchor.transform = Transform3D(frame.basis, _course.to_world(current.route_id, s,
			lerpf(previous.lateral, current.lateral, weight),
			lerpf(previous.height, current.height, weight)))


func _place_fx(local: RacerState) -> void:
	if _streaks != null:
		_streaks.position = _course.to_world(0, local.motion.s, 0.0, 0.03)
	if _token_glow != null and _track != null:
		var next: float = _track.next_token_s(local.motion.s)
		var index: int = _track.token_s.find(next)
		_token_glow.visible = index >= 0
		if index >= 0:
			_token_glow.position = _track.token_points[index]


func _script_ids() -> PackedStringArray:
	var ids: PackedStringArray = PackedStringArray()
	for recording: RaceInputScript in _race.scripts:
		ids.append(String(recording.script_id))
	return ids


## Four boot trails and four spark emitters on the slot anchors of the racers, the ground
## streaks under the local racer and the glow of the token ahead: fixed amounts, scaled down
## together to the cap.
func _build_fx(preset: BenchPreset) -> void:
	var count: int = _fx_anchors.size()
	var wanted: int = (count * (preset.fx_trail_particles + preset.fx_spark_particles)
			+ preset.fx_streak_particles + preset.fx_token_glow_particles)
	var cap_factor: float = minf(1.0, float(preset.fx_particle_cap) / float(maxi(wanted, 1)))
	var trail_amount: int = maxi(floori(float(preset.fx_trail_particles) * cap_factor), 1)
	var spark_amount: int = maxi(floori(float(preset.fx_spark_particles) * cap_factor), 1)
	var streak_amount: int = maxi(floori(float(preset.fx_streak_particles) * cap_factor), 1)
	var glow_amount: int = maxi(floori(float(preset.fx_token_glow_particles) * cap_factor), 1)
	# A boot trail in the frame of its racer: puffs left behind at the race speed look as a trail
	# in the world does on the straight course, and the picture of a frozen moment does not
	# depend on where the racer was before (captures, `freeze_at`).
	var trail_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	trail_process.direction = Vector3(0.0, 0.03, 1.0)
	trail_process.spread = 3.0
	trail_process.initial_velocity_min = _race.movement.base_speed_mps
	trail_process.initial_velocity_max = _race.movement.base_speed_mps
	trail_process.gravity = Vector3.ZERO
	trail_process.scale_min = 0.6
	trail_process.scale_max = 1.0
	var spark_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	spark_process.direction = Vector3(0.0, 0.6, 1.0)
	spark_process.spread = 35.0
	spark_process.initial_velocity_min = 3.0
	spark_process.initial_velocity_max = 7.0
	spark_process.scale_min = 0.3
	spark_process.scale_max = 0.6
	var streak_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	streak_process.direction = Vector3(0.0, 0.0, 1.0)
	streak_process.spread = 0.0
	streak_process.initial_velocity_min = BenchActors.SPEED_M_PER_S
	streak_process.initial_velocity_max = BenchActors.SPEED_M_PER_S
	streak_process.gravity = Vector3.ZERO
	streak_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	streak_process.emission_box_extents = Vector3(BenchKit.TRACK_HALF_WIDTH_M, 0.0, 20.0)
	var glow_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	glow_process.direction = Vector3(0.0, 1.0, 0.0)
	glow_process.spread = 60.0
	glow_process.initial_velocity_min = 0.3
	glow_process.initial_velocity_max = 0.9
	glow_process.gravity = Vector3.ZERO
	glow_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	glow_process.emission_sphere_radius = 0.5
	var puff: QuadMesh = QuadMesh.new()
	puff.size = Vector2(0.28, 0.28)
	var streak_mesh: PlaneMesh = PlaneMesh.new()
	streak_mesh.size = Vector2(0.08, 2.5)
	var spark_surface: StandardMaterial3D = _particle_material(Color(1.0, 0.8, 0.35, 0.9), true)
	for index: int in count:
		var trail_color: Color = RacerVisual.variant_color(_slots[index])
		trail_color.a = 0.75
		_add_emitter(_fx_anchors[index], "trail", trail_amount, 0.6, trail_process, puff,
				_particle_material(trail_color, true),
				AABB(Vector3(-2.0, -1.0, -2.0), Vector3(4.0, 3.0, 16.0)), Vector3(0.0, 0.15, 0.1),
				index)
		_add_emitter(_fx_anchors[index], "sparks", spark_amount, 0.4, spark_process, puff,
				spark_surface, AABB(Vector3(-2.0, -1.0, -2.0), Vector3(4.0, 4.0, 6.0)),
				Vector3(0.2, 0.05, 0.1), count + index)
	_streaks = _add_emitter(self, "streaks", streak_amount, 1.5, streak_process, streak_mesh,
			_particle_material(Color(1.0, 1.0, 1.0, 0.35), false),
			AABB(Vector3(-6.0, -1.0, -46.0), Vector3(12.0, 2.0, 80.0)), Vector3.ZERO,
			2 * count)
	_token_glow = _add_emitter(self, "token_glow", glow_amount, 1.0, glow_process, puff,
			_particle_material(Color(1.0, 0.85, 0.3, 0.85), true),
			AABB(Vector3(-2.0, -2.0, -2.0), Vector3(4.0, 4.0, 4.0)), Vector3.ZERO, 2 * count + 1)
	_fx_record = {
		"cap": preset.fx_particle_cap,
		"wanted": wanted,
		"cap_factor": snappedf(cap_factor, 0.000001),
		"per_emitter": {
			"trail": trail_amount, "sparks": spark_amount, "streaks": streak_amount,
			"token_glow": glow_amount,
		},
		"emitters_configured": 2 * count + 2,
		"particles_configured": count * (trail_amount + spark_amount) + streak_amount
				+ glow_amount,
		"boot_trails": count,
		"spark_emitters": count,
		"ground_streaks": 1,
		"token_glows": 1,
	}


func _add_emitter(parent: Node3D, kind: String, amount: int, lifetime: float,
		process: ParticleProcessMaterial, mesh: Mesh, surface: Material, bounds: AABB,
		offset: Vector3, emitter_seed: int) -> GPUParticles3D:
	var emitter: GPUParticles3D = GPUParticles3D.new()
	emitter.name = kind
	emitter.amount = amount
	emitter.lifetime = lifetime
	emitter.local_coords = true
	emitter.use_fixed_seed = true
	emitter.seed = emitter_seed + 1
	emitter.process_material = process
	emitter.draw_pass_1 = mesh
	emitter.material_override = surface
	emitter.visibility_aabb = bounds
	emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emitter.position = offset
	parent.add_child(emitter)
	emitters.append(emitter)
	return emitter


## An additive, unshaded material for particles (the same as `BenchKit.particle_material`).
func _particle_material(color: Color, billboard: bool) -> StandardMaterial3D:
	var made: StandardMaterial3D = StandardMaterial3D.new()
	made.albedo_color = color
	made.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	made.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	made.vertex_color_use_as_albedo = true
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	if billboard:
		made.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	return made


## The step times are counted from here (the measured interval begins).
func begin_measure() -> void:
	_step_bins.fill(0)
	_step_count = 0
	_step_sum_usec = 0
	_step_max_usec = 0
	_measured_frames = 0
	_measuring = true
	_part_frames = 0
	_part_frames_beyond = 0
	_part_last_row = -1
	_part_usec.fill(0)
	_part_interval_usec.fill(-1)


func end_measure() -> void:
	_measuring = false
	_step_started_usec = -1
	_part_row = -1
	if _toggle_hidden:
		_set_toggled_hidden(false)


## The FLOW part of a result (task 02-phase02-performance): per racer slot, the events of the FLOW
## economy over the run and in race 1, and the highest meter after a grant.
func flow_record() -> Dictionary:
	var per_racer: Dictionary = {}
	for slot: int in _slots:
		per_racer[str(slot)] = {
			"run": (_flow_counts.get(slot, {}) as Dictionary).duplicate(),
			"race_1": (_flow_counts_race_1.get(slot, {}) as Dictionary).duplicate(),
			"meter_max_after_grant": _flow_meter_max.get(slot, 0),
		}
	var totals: Dictionary = _zero_counts()
	for slot: int in _slots:
		var counts: Dictionary = _flow_counts.get(slot, {})
		for key: String in totals:
			totals[key] = int(totals[key]) + int(counts.get(key, 0))
	return {
		"tunables": "defaults of FlowConfig" if _race.flow == null else _race.flow.resource_path,
		"events": FLOW_EVENTS.duplicate(),
		"per_racer": per_racer,
		"run_totals": totals,
	}


## The FLOW effects part of a result: per effect the instances made for each racer (its cap), their
## sum over the racers at the build and at the end (constant: made once), and the most instances
## drawn in one frame, of all racers together and of one racer.
func flow_effects_record() -> Dictionary:
	if flow_effects.is_empty():
		return {"enabled": flow_effects_enabled, "racers": 0}
	var at_end: PackedInt32Array = _effect_totals()
	var config: RacerEffectsConfig = _race.effects_config()
	var effects: Dictionary = {}
	var merged_at_end: int = merged_instances()
	var constant: bool = merged_at_end == _merged_instances_at_build
	var of_parts: int = 0
	for index: int in EFFECT_PARTS.size():
		var name_of: String = EFFECT_PARTS[index]
		constant = constant and at_end[index] == _effect_caps_at_build[index]
		of_parts += at_end[index]
		effects[name_of] = {
			"cap_per_racer": part_cap(config, name_of),
			"instances_at_build": _effect_caps_at_build[index],
			"instances_at_end": at_end[index],
			"drawn_max_all_racers": _effect_drawn_max[index],
			"drawn_max_one_racer": _effect_drawn_max_racer[index],
			"drawable_per_racer": drawable_per_racer(name_of, part_cap(config, name_of)),
			"drawable_all_racers": _effect_drawable_total[index],
			"at_cap": _effect_drawn_max[index] >= _effect_drawable_total[index],
			"measured_frames_at_cap_all_racers": _effect_frames_at_cap[index],
		}
	var multimeshes: int = flow_effects[0].get_multimesh_nodes().size()
	return {
		"enabled": flow_effects_enabled,
		"config": config.resource_path,
		"racers": flow_effects.size(),
		# Added by task 03-phase03-performance: the layout of the race screen (KI-071). The parts
		# of Phase 02 keep their keys; "GrindSparks" is the part of Phase 03. `instances` counts
		# the instances made (three multimeshes per racer); `instances_of_parts` the caps of the
		# parts, in which the three spark tiers each count the pool that they share.
		"layout": "MERGED",
		"multimeshes_per_racer": multimeshes,
		"nodes": flow_effects.size() * (multimeshes + 1),
		"instances": merged_at_end,
		"instances_at_build": _merged_instances_at_build,
		"instances_of_parts": of_parts,
		"constant": constant,
		"frames_sampled": _effect_frames,
		"effects": effects,
		"camera": "follow_racers (boost field of view and shake)",
		"hud_markers": hud != null,
	}


## What Phase 02 added to the built tree, counted by `BenchCensus` per part and together: the
## feedback nodes of the HUD (in every HUD of the race at this commit; fed only with the FLOW
## effects on), the FLOW effects of the racers and the cue players. They are part of the
## composition record of the run as well; this record names them so that the part of Phase 01
## can be told apart (task 02-phase02-performance).
func phase02_additions_record() -> Dictionary:
	var feedback: Array[Node] = []
	if hud != null:
		feedback = [hud.get_boost_overlay(), hud.get_markers(), hud.get_callouts()]
	var effects: Array[Node] = []
	for node: RacerEffects in flow_effects:
		effects.append(node)
	var cues: Array[Node] = []
	if audio != null:
		cues.append(audio)
	var all: Array[Node] = []
	all.append_array(feedback)
	all.append_array(effects)
	all.append_array(cues)
	var hud_layer: Array[Node] = []
	if hud != null:
		hud_layer.append(hud.get_parent())
	return {
		"hud_feedback": BenchCensus.count_all(feedback),
		# The whole HUD layer (its canvas layer and the HUD): what it holds beyond the HUD layer
		# of Phase 01 is what Phase 02 added to the HUD, the feedback and the FLOW panel.
		"hud_layer": BenchCensus.count_all(hud_layer),
		"flow_effects": BenchCensus.count_all(effects),
		"audio": BenchCensus.count_all(cues),
		"total": BenchCensus.count_all(all),
		"hud_feedback_fed": hud != null and flow_effects_enabled,
		"parts": "hud_feedback: hud/BoostOverlay, hud/Markers, hud/Frame/Callouts; flow_effects:"
				+ " flow_fx_<slot>; audio: the AudioManager and its voices",
	}


## The feedback cues part of a result, over the whole run.
func audio_record() -> Dictionary:
	if audio == null:
		return {"enabled": audio_enabled}
	return {
		"enabled": true,
		"driver": AudioManager.get_audio_driver(),
		"voice_cap": audio.get_voice_cap(),
		"configure_problems": Array(_audio_problems),
		"cues_played": _cues_played,
		"cues_dropped": _cues_dropped,
		"voices_max": _voices_max,
		"voices_max_without_phase03_cues": _voices_max_without_phase03,
		"cues_by_id": _cue_counts.duplicate(),
		"local_slot": _race.local_slot,
	}


## The voices that play now a cue that is not one of Phase 03 (`BenchTraversalCheck.CUES`).
func _voices_without_phase03() -> int:
	var count: int = 0
	for voice: int in audio.get_voice_cap():
		if audio.is_voice_active(voice) and not BenchTraversalCheck.CUES.has(
				String(audio.get_voice_cue(voice))):
			count += 1
	return count


## True on a course with rails or branches: the result then holds `phase03_check` and the
## whole `phase03_additions` (task 03-phase03-performance; the records of Phase 01 and 02 keep
## their keys).
func is_traversal() -> bool:
	return _traversal_check != null


## The check of the traversal items over the measured interval (`BenchTraversalCheck.record`).
func phase03_check_record() -> Dictionary:
	if _traversal_check == null:
		return {}
	var flow: Dictionary = flow_effects_record()
	return _traversal_check.record(flow.get("effects", {}), _race.local_slot)


## What Phase 03 adds to the built tree below `root` (the corridor), counted by `BenchCensus`: the
## pieces of the traversal items (the batches of `BenchTraversalCheck.TRAVERSAL_BATCHES`), the
## camera colliders of the solid pieces of those batches and of every route but 0 (the deck, the
## gates and the supports of a branch), the arrows of the previews (`CourseVisuals` of the track
## layer), the draft indicator of the HUD, and the grind sparks made for the racers (the instances
## of the part `GrindSparks`, held in the multimesh "Sparks" of each racer); `total` counts them.
## `scene_new` counts the meshes and materials of `root` that only those nodes use. Beside it, not
## in `total`: the other batches drawn as pieces and the colliders of their solid pieces on route 0
## (they take the place of the boxes and gate colliders that `CourseVisuals` makes for a course
## without pieces), and the whole collider body. The lean, the traversal callouts and the traversal
## cues add no node. On a course without rails or branches only the draft indicator (in the HUD of
## every race) and the grind sparks (made in the "Sparks" multimesh of every FLOW race) are there.
func phase03_additions_record(root: Node) -> Dictionary:
	var draft: Array[Node] = []
	if hud != null:
		draft.append(hud.get_draft_indicator())
	var grind_cap: int = 0
	if not flow_effects.is_empty():
		grind_cap = part_cap(_race.effects_config(), RacerEffects.GRIND_PART)
	if _traversal_check == null:
		return {
			"hud_draft_indicator": BenchCensus.count_all(draft),
			"grind_spark_instances": flow_effects.size() * grind_cap,
			"total": BenchCensus.count_all(draft),
			"parts": "a course without rails or branches: hud_draft_indicator:"
					+ " RaceHud.get_draft_indicator(); grind_spark_instances: GrindSparks of every"
					+ " racer (made in its Sparks multimesh); total: the census of the indicator",
		}
	var pieces: Array[Node] = []
	var route_0: Array[Node] = []
	var arrows: Array[Node] = []
	var colliders: Array[Node] = []
	var own_colliders: Array[Node] = []
	var route_0_colliders: Array[Node] = []
	var solid_pieces: int = 0
	var shapes: Array[Node] = []
	if track_visuals != null and track_visuals.route_pieces() != null:
		var route_pieces: RoutePieces = track_visuals.route_pieces()
		var body: StaticBody3D = track_visuals.collider_body()
		if body != null:
			colliders.append(body)
			shapes = body.get_children()
		# `CourseVisuals._commit_pieces` adds one collider per solid piece, batch after batch.
		for batch: StringName in route_pieces.batches():
			var traversal: bool = BenchTraversalCheck.TRAVERSAL_BATCHES.has(batch)
			var node: MeshInstance3D = track_visuals.piece_node(batch)
			if node != null and traversal:
				pieces.append(node)
			elif node != null:
				route_0.append(node)
			for piece: PackedFloat64Array in route_pieces.pieces_of(batch):
				if piece[RoutePieces.SOLID] <= 0.5:
					continue
				var own: bool = traversal or int(piece[RoutePieces.ROUTE]) != 0
				if solid_pieces < shapes.size() and own:
					own_colliders.append(shapes[solid_pieces])
				elif solid_pieces < shapes.size():
					route_0_colliders.append(shapes[solid_pieces])
				solid_pieces += 1
		for preview: int in _race.previews.size():
			for lane: int in _course.lane_count:
				var arrow: MeshInstance3D = track_visuals.arrow_node(preview, lane)
				if arrow != null:
					arrows.append(arrow)
	var all: Array[Node] = []
	for part: Array[Node] in [pieces, arrows, draft, own_colliders]:
		all.append_array(part)
	var whole: Dictionary = BenchCensus.count(root)
	var without: Dictionary = BenchCensus.count_all([root], all)
	return {
		"route_pieces": BenchCensus.count_all(pieces),
		"traversal_colliders": BenchCensus.count_all(own_colliders),
		"preview_arrows": BenchCensus.count_all(arrows),
		"hud_draft_indicator": BenchCensus.count_all(draft),
		"grind_spark_instances": flow_effects.size() * grind_cap,
		"total": BenchCensus.count_all(all),
		"scene_new": {
			"distinct_meshes": int(whole["distinct_meshes"]) - int(without["distinct_meshes"]),
			"distinct_materials": (int(whole["distinct_materials"])
					- int(without["distinct_materials"])),
		},
		"route_0_pieces": BenchCensus.count_all(route_0),
		"route_0_colliders": BenchCensus.count_all(route_0_colliders),
		"camera_colliders": BenchCensus.count_all(colliders),
		"colliders_matched": solid_pieces == shapes.size(),
		"parts": "route_pieces: the batches of the traversal items of CourseVisuals;"
				+ " traversal_colliders: the camera colliders of their solid pieces and of the"
				+ " solid pieces of every route but 0; preview_arrows: preview_<i>_<lane>;"
				+ " hud_draft_indicator: RaceHud.get_draft_indicator(); grind_spark_instances:"
				+ " GrindSparks of every racer (in its Sparks multimesh); total: the census of"
				+ " those nodes; scene_new: meshes and materials of the corridor that only they"
				+ " use. Not in total: route_0_pieces and route_0_colliders (the other batches"
				+ " and their solid pieces on route 0, in place of the boxes and gate colliders of"
				+ " a course without pieces) and camera_colliders (the whole TierAColliders body)",
	}


## `--phase02-off` (task 02-phase02-performance-fix1-2; docs/BENCHMARKING.md section 16.14): what
## the diagnostic asked for and what it did. Only in a result of a run that gave it.
func phase02_off_record() -> Dictionary:
	return {
		"parts": Array(phase02_off),
		"camera_feedback": _camera_feedback,
		"nodes_hidden": Array(_phase02_hidden),
		"note": "the hidden parts are still simulated and their instances still handed over;"
				+ " only their drawing is off (camera_feedback: follow_states instead of"
				+ " follow_racers)",
	}


## Hides the parts of Phase 02 that `phase02_off` names (`build` calls it once): the FLOW effect
## nodes of every racer, and the FLOW panel, the callouts, the boost overlay and the markers of the
## HUD; `camera_feedback` makes the camera follow without the boost field of view and the shake.
func apply_phase02_off() -> void:
	_camera_feedback = not phase02_off.has("camera_feedback")
	for part: String in PHASE02_EFFECT_PARTS:
		if not phase02_off.has(part):
			continue
		for effects: RacerEffects in flow_effects:
			for node_name: String in PHASE02_EFFECT_PARTS[part]:
				var holder: Node3D = effects.get_node_or_null(node_name) as Node3D
				if holder != null and holder.visible:
					holder.visible = false
					_phase02_hidden.append("%s/%s" % [effects.name, node_name])
	if hud == null:
		return
	var controls: Dictionary = {
		"flow_panel": hud.get_flow_panel(), "callouts": hud.get_callouts(),
		"boost_overlay": hud.get_boost_overlay(), "markers": hud.get_markers(),
	}
	for part: String in controls:
		if phase02_off.has(part):
			var control: Control = controls[part] as Control
			control.visible = false
			_phase02_hidden.append("hud/%s" % control.name)


## `--phase02-toggle` (task 02-phase02-performance-fix1-2; section 16.14): the nodes of the named
## parts, found as `apply_phase02_off` finds them (`build` calls it once, after that).
func collect_phase02_toggle() -> void:
	_toggle_3d.clear()
	_toggle_2d.clear()
	_toggle_names.clear()
	for part: String in PHASE02_EFFECT_PARTS:
		if not phase02_toggle.has(part):
			continue
		for effects: RacerEffects in flow_effects:
			for node_name: String in PHASE02_EFFECT_PARTS[part]:
				var holder: Node3D = effects.get_node_or_null(node_name) as Node3D
				if holder != null and not _toggle_3d.has(holder):
					_toggle_3d.append(holder)
					_toggle_names.append("%s/%s" % [effects.name, node_name])
	if hud == null:
		return
	var controls: Dictionary = {
		"flow_panel": hud.get_flow_panel(), "callouts": hud.get_callouts(),
		"boost_overlay": hud.get_boost_overlay(), "markers": hud.get_markers(),
	}
	for part: String in controls:
		if phase02_toggle.has(part):
			var control: Control = controls[part] as Control
			_toggle_2d.append(control)
			_toggle_names.append("hud/%s" % control.name)


## The toggled parts in measured frame `frame` (from 0): drawn in the even blocks of
## `TOGGLE_BLOCK_FRAMES` frames, hidden in the odd ones (`advance_to` calls it in each measured
## frame).
func toggle_at(frame: int) -> void:
	@warning_ignore("integer_division")
	var hidden: bool = (frame / TOGGLE_BLOCK_FRAMES) % 2 == 1
	if hidden != _toggle_hidden:
		_set_toggled_hidden(hidden)


func _set_toggled_hidden(hidden: bool) -> void:
	_toggle_hidden = hidden
	_toggle_switches += 1
	for node: Node3D in _toggle_3d:
		node.visible = not hidden
	for item: CanvasItem in _toggle_2d:
		item.visible = not hidden


## Whether the toggled parts are hidden now.
func is_toggled_hidden() -> bool:
	return _toggle_hidden


func phase02_toggle_record() -> Dictionary:
	return {
		"parts": Array(phase02_toggle),
		"block_frames": TOGGLE_BLOCK_FRAMES,
		"nodes": Array(_toggle_names),
		"switches": _toggle_switches,
		"rule": ("measured frame k (from 0; the sample k of raw_samples is taken at its start) is"
				+ " drawn with the parts hidden when floor(k / block_frames) is odd; they are drawn"
				+ " again after the measured interval"),
	}


## `--part-costs`: makes the storage for a measured interval of `duration_seconds` (the corridor
## calls it from `set_interval`, before the first frame).
func reserve_part_costs(duration_seconds: float) -> void:
	_part_reserved_frames = (ceili(maxf(duration_seconds, 0.0) * float(PART_FRAME_RATE_BOUND))
			+ PART_RESERVE_SLACK_FRAMES)
	_part_usec.resize(_part_reserved_frames * PART_NAMES.size())
	_part_usec.fill(0)
	_part_interval_usec.resize(_part_reserved_frames)
	_part_interval_usec.fill(-1)


## The start of a timed frame: the frame before it ends here.
func _part_start(now_usec: int) -> void:
	if _part_last_row >= 0:
		_part_interval_usec[_part_last_row] = now_usec - _part_last_start_usec
	if _part_frames >= _part_interval_usec.size():
		_part_frames_beyond += 1
		_part_interval_usec.append(-1)
		_part_usec.resize(_part_usec.size() + PART_NAMES.size())
	_part_row = _part_frames
	_part_frames += 1
	_part_last_row = _part_row
	_part_last_start_usec = now_usec
	_part_mark_usec = now_usec


## The time since the last mark belongs to part `part` of the frame being timed.
func _part_mark(part: int) -> void:
	if _part_row < 0:
		return
	var now_usec: int = Time.get_ticks_usec()
	_part_usec[_part_row * PART_NAMES.size() + part] += now_usec - _part_mark_usec
	_part_mark_usec = now_usec


## The part costs of the measured interval (microseconds per frame): for each part, for the sum of
## the parts, for the whole frame (from the start of one `advance_to` to the start of the next) and
## for the rest of the frame (the whole minus the parts: the engine, the rendering and the wait for
## the GPU, the physics, the other nodes), the mean, nearest-rank p50 and p99, the maximum and the
## mean over the slowest frames.
func part_costs_record() -> Dictionary:
	var count: int = PART_NAMES.size()
	var known: PackedInt32Array = PackedInt32Array()
	for row: int in _part_frames:
		if _part_interval_usec[row] >= 0:
			known.append(row)
	var order: Array = Array(known)
	order.sort_custom(func(a: int, b: int) -> bool:
		return _part_interval_usec[a] > _part_interval_usec[b])
	var slowest: PackedInt32Array = PackedInt32Array(order.slice(0,
			ceili(PART_SLOWEST_SHARE * float(known.size()))))
	var parts: Dictionary = {}
	var sums: PackedInt32Array = PackedInt32Array()
	sums.resize(_part_frames)
	for part: int in count:
		var values: PackedInt32Array = PackedInt32Array()
		values.resize(_part_frames)
		for row: int in _part_frames:
			values[row] = _part_usec[row * count + part]
			sums[row] += values[row]
		parts[PART_NAMES[part]] = _cost_summary(values, slowest)
	var intervals: PackedInt32Array = PackedInt32Array()
	var rest: PackedInt32Array = PackedInt32Array()
	for row: int in known:
		intervals.append(_part_interval_usec[row])
		rest.append(_part_interval_usec[row] - sums[row])
	return {
		"frames": _part_frames,
		"frames_with_interval": known.size(),
		"reserved_frames": _part_reserved_frames,
		"frames_beyond_reserve": _part_frames_beyond,
		"slowest_share": PART_SLOWEST_SHARE,
		"slowest_frames": slowest.size(),
		"parts": parts,
		"sum_of_parts": _cost_summary(sums, slowest),
		"frame": _summary_of_known(intervals, known, slowest),
		"rest_of_frame": _summary_of_known(rest, known, slowest),
		"method": ("Time.get_ticks_usec() at the start of advance_to and after each part"
				+ " (BenchStressActors.PART_NAMES; `simulation` holds the ticks stepped and"
				+ " their events); the slowest frames are the slowest share of the frames by the"
				+ " time from the start of one advance_to to the start of the next"),
	}


## Mean, nearest-rank p50 and p99, maximum and the mean over the rows `slowest`.
static func _cost_summary(values: PackedInt32Array, slowest: PackedInt32Array) -> Dictionary:
	var sorted: PackedInt32Array = values.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in values:
		total += value
	var slow_total: int = 0
	for row: int in slowest:
		slow_total += values[row]
	var slow_mean: float = float(slow_total) / float(maxi(slowest.size(), 1))
	return {
		"mean_usec": snappedf(float(total) / float(maxi(values.size(), 1)), 0.001),
		"p50_usec": _rank(sorted, 0.50),
		"p99_usec": _rank(sorted, 0.99),
		"max_usec": sorted[sorted.size() - 1] if not sorted.is_empty() else -1,
		"mean_in_slowest_usec": snappedf(slow_mean, 0.001),
	}


## `_cost_summary` of values that exist for the rows `rows` only (`values[i]` belongs to `rows[i]`).
static func _summary_of_known(values: PackedInt32Array, rows: PackedInt32Array,
		slowest: PackedInt32Array) -> Dictionary:
	var position: Dictionary = {}
	for index: int in rows.size():
		position[rows[index]] = index
	var slow_positions: PackedInt32Array = PackedInt32Array()
	for row: int in slowest:
		slow_positions.append(int(position[row]))
	return _cost_summary(values, slow_positions)


static func _rank(sorted: PackedInt32Array, share: float) -> int:
	if sorted.is_empty():
		return -1
	return sorted[clampi(ceili(share * float(sorted.size())) - 1, 0, sorted.size() - 1)]


## The step times of the measured interval: per tick (microseconds, nearest-rank percentiles of the
## bins of 1 microsecond) and per drawn frame.
func step_record() -> Dictionary:
	var record: Dictionary = {
		"ticks": _step_count, "frames": _measured_frames, "sum_usec": _step_sum_usec,
		"max_usec": _step_max_usec, "bin_usec": 1, "bins": STEP_BINS,
		"over_last_bin": _step_bins[STEP_BINS - 1],
		"method": "from the end of the inputs of a tick to its first confirmed event, or to its"
				+ " end without one (BenchStressActors)",
	}
	record["mean_usec"] = snappedf(float(_step_sum_usec) / float(maxi(_step_count, 1)), 0.001)
	record["mean_per_frame_usec"] = snappedf(float(_step_sum_usec)
			/ float(maxi(_measured_frames, 1)), 0.001)
	for percent: int in [50, 95, 99]:
		record["p%d_usec" % percent] = _step_percentile(float(percent) / 100.0)
	return record


func _step_percentile(share: float) -> int:
	if _step_count <= 0:
		return -1
	var rank: int = maxi(ceili(share * float(_step_count)), 1)
	var seen: int = 0
	for bin: int in STEP_BINS:
		seen += _step_bins[bin]
		if seen >= rank:
			return bin
	return STEP_BINS - 1


func _zero_counts() -> Dictionary:
	var counts: Dictionary = {}
	for key: String in FLOW_EVENTS:
		counts[key] = 0
	return counts


func _count_flow_event(event: RaceEvent) -> void:
	for key: String in FLOW_EVENTS:
		if event.type != FLOW_EVENTS[key]:
			continue
		var counts: Dictionary = _flow_counts.get(event.actor_slot, {})
		if counts.is_empty():
			return
		counts[key] = int(counts[key]) + 1
		if _races == 1:
			var first: Dictionary = _flow_counts_race_1[event.actor_slot]
			first[key] = int(first[key]) + 1
		if key == "flow_grants":
			var racer: RacerState = driver.get_current_state().racer_of_slot(event.actor_slot)
			if racer != null:
				_flow_meter_max[event.actor_slot] = maxi(int(_flow_meter_max[event.actor_slot]),
						int(racer.flow.meter))
		return


func _on_cue_played(cue_id: StringName, tier: int, _voice: int) -> void:
	if _measuring and _traversal_check != null:
		_traversal_check.observe_cue(cue_id)
	_cues_played += 1
	var key: String = "%s/%d" % [cue_id, tier]
	_cue_counts[key] = int(_cue_counts.get(key, 0)) + 1


func _on_cue_dropped(_cue_id: StringName, _tier: int) -> void:
	_cues_dropped += 1


## One `RacerEffects` per racer slot in the layout `MERGED` of the race screen (task
## 03-phase03-performance, KI-071), made once: its three multimeshes hold the caps of its parts.
func _build_flow_effects() -> void:
	var config: RacerEffectsConfig = _race.effects_config()
	for slot: int in _slots:
		var effects: RacerEffects = RacerEffects.new()
		effects.name = "flow_fx_%d" % slot
		effects.layout = RacerEffects.Layout.MERGED
		add_child(effects)
		effects.configure(config, _race.race_seed + slot, RacerVisual.variant_color(slot))
		flow_effects.append(effects)
	_effect_caps_at_build = _effect_totals()
	_merged_instances_at_build = merged_instances()
	_effect_drawn_max.resize(EFFECT_PARTS.size())
	_effect_drawn_max_racer.resize(EFFECT_PARTS.size())
	_effect_drawable_total.resize(EFFECT_PARTS.size())
	_effect_frames_at_cap.resize(EFFECT_PARTS.size())
	for index: int in EFFECT_PARTS.size():
		_effect_drawable_total[index] = flow_effects.size() * drawable_per_racer(
				EFFECT_PARTS[index], part_cap(config, EFFECT_PARTS[index]))


## The instances that the effects of one racer hold for a part of `EFFECT_PARTS`: the spark pool of
## the tiers (`spark_cap`, shared by the three tiers: each tier can fill it), the three pips, the
## streaks of the trail, the bands of an Overdrive and the grind sparks; -1 for another name.
static func part_cap(config: RacerEffectsConfig, part: String) -> int:
	if RacerEffects.SPARK_NAMES.has(part):
		return config.spark_cap
	if RacerEffects.PIP_NAMES.has(part) or part == "PipsUnlit":
		return RacerEffectsConfig.PIP_COUNT
	if part == "Trail":
		return config.trail_cap
	if part == "Accent":
		return config.accent_cap
	if part == RacerEffects.GRIND_PART:
		return config.grind_spark_cap
	return -1


## The instances of the multimeshes of the effects of every racer (three per racer).
func merged_instances() -> int:
	var total: int = 0
	for effects: RacerEffects in flow_effects:
		for holder: MultiMeshInstance3D in effects.get_multimesh_nodes():
			total += holder.multimesh.instance_count
	return total


## The most instances of an effect (by node name) that one racer can show at once, of `cap` made:
## all of them, except for the lit pips of tier N, of which a charge of N shows N
## (`RacerEffects._draw_pips`).
static func drawable_per_racer(node_name: String, cap: int) -> int:
	var tier: int = RacerEffects.PIP_NAMES.find(node_name)
	return mini(cap, tier + 1) if tier >= 0 else cap


## The instances made per part of `EFFECT_PARTS`, summed over the racers (`part_cap` of the
## tunables of each racer's effects; the layout `MERGED` holds them in three multimeshes).
func _effect_totals() -> PackedInt32Array:
	var totals: PackedInt32Array = PackedInt32Array()
	totals.resize(EFFECT_PARTS.size())
	var config: RacerEffectsConfig = _race.effects_config()
	for index: int in EFFECT_PARTS.size():
		totals[index] = flow_effects.size() * part_cap(config, EFFECT_PARTS[index])
	return totals


## The FLOW effects of every racer at the drawn moment (as `RaceScreen.refresh_view`), then the
## most instances drawn per effect.
func _show_flow_effects(previous: RaceState, current: RaceState, fraction: float) -> void:
	var drawn_seconds: float = ((float(previous.tick - previous.start_tick) + fraction)
			* _config.tick_seconds())
	var sums: PackedInt32Array = PackedInt32Array()
	sums.resize(EFFECT_PARTS.size())
	for index: int in flow_effects.size():
		var before: RacerState = previous.racer_of_slot(_slots[index])
		var now: RacerState = current.racer_of_slot(_slots[index])
		if before == null or now == null:
			continue
		flow_effects[index].show_frame(drawn_seconds, _racer_place(before.motion, now.motion,
				fraction), now.motion, now.flow)
		for effect: int in EFFECT_PARTS.size():
			var count: int = flow_effects[index].get_drawn_count(EFFECT_PARTS[effect])
			sums[effect] += count
			if count > _effect_drawn_max_racer[effect]:
				_effect_drawn_max_racer[effect] = count
	for effect: int in sums.size():
		if sums[effect] > _effect_drawn_max[effect]:
			_effect_drawn_max[effect] = sums[effect]
		if _measuring and sums[effect] >= _effect_drawable_total[effect]:
			_effect_frames_at_cap[effect] += 1
	_effect_frames += 1


## Where a racer is drawn between two motions (as `_place_anchor`): the frame of the centre line
## at the place of the racer.
func _racer_place(previous: MotionState, current: MotionState, fraction: float) -> Transform3D:
	var weight: float = clampf(fraction, 0.0, 1.0)
	if current.route_id != previous.route_id or current.s < previous.s:
		weight = 1.0
	var s: float = lerpf(previous.s, current.s, weight)
	var frame: Transform3D = _course.centerline_transform(current.route_id, s)
	return Transform3D(frame.basis, _course.to_world(current.route_id, s,
			lerpf(previous.lateral, current.lateral, weight),
			lerpf(previous.height, current.height, weight)))


## The offscreen indicators of the three rivals of the local racer (as `RaceScreen._show_markers`).
func _show_markers(previous: RaceState, current: RaceState, fraction: float) -> void:
	_marker_slots.clear()
	_marker_places.clear()
	var view: Vector2 = get_viewport().get_visible_rect().size
	if view.y <= 0.0:
		return
	var weight: float = clampf(fraction, 0.0, 1.0)
	for racer: RacerState in current.racers:
		if racer.slot == _race.local_slot:
			continue
		var before: RacerState = previous.racer_of_slot(racer.slot)
		var motion: MotionState = racer.motion
		var place: Vector3 = _course.to_world(motion.route_id, motion.s, motion.lateral,
				maxf(motion.height, 0.0) + MARKER_HEIGHT_M)
		if before != null and before.motion.route_id == motion.route_id:
			place = place.lerp(_course.to_world(motion.route_id, before.motion.s,
					before.motion.lateral, maxf(before.motion.height, 0.0) + MARKER_HEIGHT_M),
					1.0 - weight)
		_marker_slots.append(racer.slot)
		_marker_places.append(OffscreenIndicators.locate(camera.global_transform, camera.fov,
				view.x / view.y, place, MARKER_INSET))
	hud.show_markers(_marker_slots, _marker_places)
