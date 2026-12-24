extends "res://tests/harness/suite.gd"
## The clip choice of the racer visual (scripts/racers/racer_clip_selector.gd; task
## 01-placeholder-racer-rig): which of the nine clips, and which time in it, a moment between two
## ticks gets. First the rules on single states that the test builds; then the states of real
## races of recorded scripts, fed tick by tick as the race screen feeds them: a run with lane
## changes, jumps with their fall and landing and a slide, a minor hit, a major hit, and a fall
## with the respawn. Tick counts come from the tunables; the clip lengths from the asset.

const RaceKit := preload("res://tests/race/race_kit.gd")
const Selector := preload("res://scripts/racers/racer_clip_selector.gd")

const ASSET_PATH: String = "res://assets/characters/placeholder_racer.glb"
const TOLERANCE: float = 0.000001
## The rate of the recorded races; the clip choice depends on no tick count of its own.
const RATE: int = 60

var _params: MovementParams = null
var _lengths: Dictionary[StringName, float] = {}
var _selector: RacerClipSelector = null


func set_up() -> void:
	_params = MovementParams.new(RaceKit.load_movement(), RaceKit.load_simulation(RATE))
	_lengths = _asset_lengths()
	_selector = RacerClipSelector.new()
	check_eq(_selector.configure(_params, _lengths), PackedStringArray(), "configure")


func test_a_missing_clip_is_reported() -> void:
	var lengths: Dictionary[StringName, float] = _lengths.duplicate()
	lengths.erase(Selector.LAND)
	lengths[Selector.CRASH] = 0.0
	var problems: PackedStringArray = RacerClipSelector.new().configure(_params, lengths)
	check_eq(problems, PackedStringArray(["the clip land is missing or has no length",
			"the clip crash is missing or has no length"]), "problems")


func test_on_the_ground_the_racer_idles_when_still_and_runs_with_the_distance() -> void:
	var still: MotionState = _motion(MotionState.Mode.GROUNDED, 0.0, 0.0)
	check_eq(_selector.choose(still, still, 10, 1.0), Selector.IDLE, "a racer that stands")
	var idle_time: float = fmod(10.0 * _params.tick_seconds, _lengths[Selector.IDLE])
	check_near(_selector.get_clip_time(), idle_time, TOLERANCE,
			"idle runs on the drawn simulation time")
	var stride: float = _params.base_speed * _lengths[Selector.RUN]
	var before: MotionState = _motion(MotionState.Mode.GROUNDED, 3.0 * stride, _params.base_speed)
	var now: MotionState = _motion(MotionState.Mode.GROUNDED, 3.5 * stride, _params.base_speed)
	check_eq(_selector.choose(before, now, 11, 1.0), Selector.RUN, "a racer at the base speed")
	check_near(_selector.get_clip_time(), 0.5 * _lengths[Selector.RUN], TOLERANCE,
			"half a stride is half the cycle")
	_selector.choose(before, now, 11, 0.5)
	check_near(_selector.get_clip_time(), 0.25 * _lengths[Selector.RUN], TOLERANCE,
			"between the ticks the distance is interpolated")
	var slow: MotionState = _motion(MotionState.Mode.GROUNDED, 3.0 * stride,
			0.5 * Selector.IDLE_SPEED_MPS)
	check_eq(_selector.choose(slow, slow, 12, 1.0), Selector.IDLE, "below the idle speed")


func test_in_the_air_jump_follows_the_rise_and_fall_the_way_down() -> void:
	var rising: MotionState = _motion(MotionState.Mode.AIRBORNE, 50.0, _params.base_speed)
	rising.vertical_speed = 0.5 * _params.jump_speed
	check_eq(_selector.choose(rising, rising, 20, 1.0), Selector.JUMP, "rising")
	check_near(_selector.get_clip_time(), 0.5 * _params.jump_speed / _params.gravity, TOLERANCE,
			"the time of the rise that the vertical speed tells")
	var apex: MotionState = _motion(MotionState.Mode.AIRBORNE, 50.0, _params.base_speed)
	check_eq(_selector.choose(rising, apex, 21, 1.0), Selector.FALL, "at the apex")
	check_near(_selector.get_clip_time(), 0.0, TOLERANCE, "fall starts at the apex")
	var falling: MotionState = _motion(MotionState.Mode.AIRBORNE, 50.0, _params.base_speed)
	falling.vertical_speed = -0.25 * _params.gravity * _lengths[Selector.FALL]
	check_eq(_selector.choose(falling, falling, 22, 1.0), Selector.FALL, "coming down")
	check_near(_selector.get_clip_time(), 0.25 * _lengths[Selector.FALL], TOLERANCE,
			"fall runs on the time since the apex")


func test_land_follows_a_landing_for_its_length_and_reset_forgets_it() -> void:
	var air: MotionState = _motion(MotionState.Mode.AIRBORNE, 60.0, _params.base_speed)
	air.vertical_speed = -1.0
	var ground: MotionState = _motion(MotionState.Mode.GROUNDED, 60.2, _params.base_speed)
	_selector.choose(air, air, 30, 1.0)
	check_eq(_selector.choose(air, ground, 31, 1.0), Selector.LAND, "the landing tick")
	check_eq(_selector.get_landed_tick(), 31, "the tick of the landing")
	var land_ticks: int = ceili(_lengths[Selector.LAND] / _params.tick_seconds - TOLERANCE)
	for tick: int in range(32, 31 + land_ticks):
		check_eq(_selector.choose(ground, ground, tick, 1.0), Selector.LAND, "tick %d" % tick)
	check_eq(_selector.choose(ground, ground, 31 + land_ticks, 1.0), Selector.RUN,
			"run after the length of land")
	# A frame that skipped ticks: the landing is the first tick seen on the ground.
	_selector.reset()
	check_eq(_selector.get_landed_tick(), RacerClipSelector.NO_TICK, "reset forgets the landing")
	_selector.choose(air, air, 40, 1.0)
	check_eq(_selector.choose(ground, ground, 44, 1.0), Selector.LAND, "landing seen late")
	check_eq(_selector.get_landed_tick(), 43, "the first tick of the pair on the ground")


func test_a_slide_comes_before_a_minor_hit_and_a_stumble_runs_from_the_hit() -> void:
	var sliding: MotionState = _motion(MotionState.Mode.SLIDING, 70.0, _params.base_speed)
	sliding.low_profile = true
	sliding.slide_ticks_left = _params.slide_ticks - 3
	check_eq(_selector.choose(sliding, sliding, 50, 1.0), Selector.SLIDE, "sliding")
	check_near(_selector.get_clip_time(), fmod(3.0 * _params.tick_seconds,
			_lengths[Selector.SLIDE]), TOLERANCE, "slide runs from the start of the slide")
	sliding.recovery = MotionState.Recovery.MINOR
	sliding.recovery_ticks_left = _params.minor_recovery_ticks
	check_eq(_selector.choose(sliding, sliding, 51, 1.0), Selector.SLIDE,
			"a minor hit in a slide keeps the low clip")
	var hit: MotionState = _motion(MotionState.Mode.GROUNDED, 70.0, 0.5 * _params.base_speed)
	hit.recovery = MotionState.Recovery.MINOR
	hit.recovery_ticks_left = _params.minor_recovery_ticks - 4
	check_eq(_selector.choose(hit, hit, 52, 1.0), Selector.STUMBLE, "a minor hit")
	check_near(_selector.get_clip_time(), 4.0 * _params.tick_seconds, TOLERANCE,
			"stumble runs from the hit")


func test_a_crash_ends_with_recover_and_the_wait_after_a_fall_too() -> void:
	var down: MotionState = _motion(MotionState.Mode.RECOVERING, 80.0, 0.0)
	down.recovery = MotionState.Recovery.MAJOR
	down.recovery_ticks_left = _params.major_recovery_ticks
	check_eq(_selector.choose(down, down, 60, 1.0), Selector.CRASH, "the tick of the hit")
	check_near(_selector.get_clip_time(), 0.0, TOLERANCE, "crash starts at the hit")
	down.recovery_ticks_left = 2
	check_eq(_selector.choose(down, down, 61, 1.0), Selector.RECOVER, "near the end")
	check_near(_selector.get_clip_time(), _lengths[Selector.RECOVER] - _params.tick_seconds,
			TOLERANCE, "recover ends with the recovery")
	var waiting: MotionState = _motion(MotionState.Mode.RECOVERING, 20.0, 0.0)
	waiting.recovery = MotionState.Recovery.FALL
	waiting.recovery_ticks_left = _params.fall_recovery_ticks
	check_eq(_selector.choose(waiting, waiting, 70, 1.0), Selector.RECOVER, "the wait")
	check_near(_selector.get_clip_time(), 0.0, TOLERANCE, "held at the first pose")
	waiting.recovery_ticks_left = 1
	_selector.choose(waiting, waiting, 71, 1.0)
	check_near(_selector.get_clip_time(), _lengths[Selector.RECOVER], TOLERANCE,
			"recover ends with the wait")


func test_a_run_with_lane_changes_jumps_and_a_slide_chooses_by_state() -> void:
	var seen: Dictionary[String, int] = {}
	var wanted: PackedStringArray = ["idle", "run", "lane-change", "jump", "fall", "land", "slide"]
	var trace: Array[Dictionary] = _play("clean_01", func(entry: Dictionary) -> bool:
		seen[entry["kind"]] = int(seen.get(entry["kind"], 0)) + 1
		for kind: String in wanted:
			if not seen.has(kind):
				return false
		return true)
	for kind: String in wanted:
		check(seen.has(kind), "the race showed %s (ticks per kind: %s)" % [kind, seen])
	_check_trace(trace)


func test_the_three_recoveries_choose_by_state() -> void:
	for script_name: String in RaceKit.RECOVERY_SCRIPTS:
		# Stops once the recovery has ended and the racer runs again.
		var ended: Array[bool] = [false]
		var trace: Array[Dictionary] = _play(script_name, func(entry: Dictionary) -> bool:
			var previous: MotionState = entry["previous"]
			var current: MotionState = entry["current"]
			ended[0] = ended[0] or (previous.recovery != MotionState.Recovery.NONE
					and current.recovery == MotionState.Recovery.NONE)
			return ended[0] and entry["clip"] == Selector.RUN)
		check(ended[0], "%s: the recovery ended" % script_name)
		_check_trace(trace)
		var clips: PackedStringArray = PackedStringArray()
		for entry: Dictionary in trace:
			if clips.is_empty() or clips[clips.size() - 1] != String(entry["clip"]):
				clips.append(String(entry["clip"]))
		var order: String = " ".join(clips)
		var steps: Dictionary[String, String] = {
			"recovery_minor": "stumble", "recovery_major": "crash recover",
			"recovery_fall": "fall recover",
		}
		var step: String = steps[script_name]
		check(order.contains(step), "%s shows %s: %s" % [script_name, step, order])
		check(order.find("run") < order.find(step), "%s runs before: %s" % [script_name, order])
		check(order.ends_with("run"), "%s runs again after: %s" % [script_name, order])


## Checks every tick of a trace against the rules, and the times of the one-shots.
func _check_trace(trace: Array[Dictionary]) -> void:
	var land_ticks: int = ceili(_lengths[Selector.LAND] / _params.tick_seconds - TOLERANCE)
	var failures: int = 0
	for entry: Dictionary in trace:
		var expected: StringName = _expected(entry, land_ticks)
		if entry["clip"] != expected and failures < 5:
			failures += 1
			fail("%s tick %d (%s): clip %s, expected %s" % [entry["script"], entry["tick"],
					entry["kind"], entry["clip"], expected])
		var time: float = entry["time"]
		var length: float = _lengths[entry["clip"]]
		check(time >= 0.0 and time <= length + TOLERANCE, "time %s of %s inside its length"
				% [time, entry["clip"]])
		var current: MotionState = entry["current"]
		if (current.recovery == MotionState.Recovery.MAJOR or current.recovery
				== MotionState.Recovery.FALL) and current.recovery_ticks_left == 1:
			check_near(time, _lengths[Selector.RECOVER], TOLERANCE,
					"%s: recover ends with the recovery" % entry["script"])
	check(trace.size() > 0, "the trace has ticks")


## The clip that the rules of the selector name for a tick of a trace (drawn at fraction 1).
func _expected(entry: Dictionary, land_ticks: int) -> StringName:
	var current: MotionState = entry["current"]
	if current.recovery == MotionState.Recovery.MAJOR:
		var remaining: float = float(current.recovery_ticks_left - 1) * _params.tick_seconds
		return Selector.CRASH if remaining > _lengths[Selector.RECOVER] else Selector.RECOVER
	if current.recovery == MotionState.Recovery.FALL:
		return Selector.RECOVER
	if current.mode == MotionState.Mode.SLIDING:
		return Selector.SLIDE
	if current.recovery == MotionState.Recovery.MINOR:
		return Selector.STUMBLE
	if current.mode == MotionState.Mode.AIRBORNE:
		return Selector.JUMP if current.vertical_speed > 0.0 else Selector.FALL
	if entry["since_landing"] >= 0 and entry["since_landing"] < land_ticks:
		return Selector.LAND
	if current.forward_speed < Selector.IDLE_SPEED_MPS:
		return Selector.IDLE
	return Selector.RUN


## Steps the race of a recorded script and feeds the selector with each pair of states, as the
## race screen does at fraction 1. Stops one tick after `stop` held for an entry, or at the end.
## One entry per tick: script, tick, previous, current, clip, time, kind, since_landing.
func _play(script_name: String, stop: Callable) -> Array[Dictionary]:
	var recording: RaceInputScript = RaceKit.load_recording(script_name)
	var race_setup: RaceSetup = RaceKit.setup_for(recording, RATE)
	var simulation: RaceSimulation = RaceKit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var selector: RacerClipSelector = RacerClipSelector.new()
	selector.configure(simulation.get_params(), _lengths)
	var inputs: Array[InputFrame] = []
	var state: RaceState = RaceState.new()
	simulation.copy_state_to(state)
	var previous: MotionState = MotionState.new()
	previous.copy_from(state.racer_of_slot(recording.slot).motion)
	var since_landing: int = -1
	var trace: Array[Dictionary] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var stopping: bool = false
	while simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		simulation.copy_state_to(state)
		var current: MotionState = MotionState.new()
		current.copy_from(state.racer_of_slot(recording.slot).motion)
		if (previous.mode == MotionState.Mode.AIRBORNE
				and current.mode == MotionState.Mode.GROUNDED):
			since_landing = 0
		elif since_landing >= 0:
			since_landing += 1
		var clip: StringName = selector.choose(previous, current, state.tick, 1.0)
		var kind: String = "land" if since_landing == 0 else _kind(current, state)
		var entry: Dictionary = {"script": script_name, "tick": state.tick, "previous": previous,
				"current": current, "clip": clip, "time": selector.get_clip_time(),
				"kind": kind, "since_landing": since_landing}
		trace.append(entry)
		previous = current
		if stopping or state.phase == RaceState.Phase.ENDED:
			break
		stopping = stop.call(entry)
	return trace


## What a tick shows, for the coverage of a race.
func _kind(motion: MotionState, state: RaceState) -> String:
	if state.phase == RaceState.Phase.COUNTDOWN:
		return "idle"
	if motion.mode == MotionState.Mode.SLIDING:
		return "slide"
	if motion.mode == MotionState.Mode.AIRBORNE:
		return "jump" if motion.vertical_speed > 0.0 else "fall"
	if motion.recovery != MotionState.Recovery.NONE:
		return "recovery"
	if motion.is_changing_lane():
		return "lane-change"
	return "run" if motion.forward_speed >= Selector.IDLE_SPEED_MPS else "idle"


func _motion(mode: MotionState.Mode, s: float, speed: float) -> MotionState:
	var motion: MotionState = MotionState.new()
	motion.mode = mode
	motion.s = s
	motion.forward_speed = speed
	return motion


func _asset_lengths() -> Dictionary[StringName, float]:
	var lengths: Dictionary[StringName, float] = {}
	var scene: PackedScene = load(ASSET_PATH) as PackedScene
	if scene == null:
		return lengths
	var root: Node = scene.instantiate()
	var player: AnimationPlayer = root.get_node_or_null(^"AnimationPlayer") as AnimationPlayer
	if player != null:
		for clip: StringName in player.get_animation_list():
			lengths[clip] = player.get_animation(clip).length
	root.free()
	return lengths
