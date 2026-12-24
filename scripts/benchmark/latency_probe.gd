class_name LatencyProbe
extends Node
## The latency instrument (scenes/benchmark/latency_probe.tscn; docs/BENCHMARKING.md section 15;
## docs/plans/PHASE_01.md section 4.2, gate criterion G2). A tool of layer T beside the
## benchmark harness, and not part of the debug module (TD-014): it must run in an exported
## release build, where the debug module is not loaded. The boot scene hands over to it with
## `--run=latency`; its arguments are those of `LatencyArgs`.
##
## It starts the application shell with the playable greybox race at the tick rate of its
## argument (on a copy of the tick settings: the data file is not changed) and with the debug
## module off in every build, so that the editor binary and an exported build run the same
## nodes. It sets the frame cap of its argument and switches VSync off. Then, each time the
## racer runs straight and calm, it injects one seeded press of lane_left, lane_right, jump or
## slide with `Input.parse_input_event` (`LatencyInjector`: from a second thread at a seeded
## time, or with `--inject=main` from the main thread) and records for the press the times and
## ticks of `LatencyStats`: injection, arrival in `_input`, the tick whose `InputFrame` carried
## the edge, the tick in which the action started, and the end of drawing
## (`RenderingServer.frame_post_draw`) of the first frame in which the drawn racer differs from
## the frame before the press. The key goes up once that frame is drawn.
##
## `--mode=cost` injects nothing: every rendered frame of the same race times the simulation
## work of `LatencyCost` instead.
##
## The run prints one line that starts with LATENCY_RESULT and quits with exit code 0 once the
## result is complete (and written, with `--out`). A refused argument or a result that cannot be
## written prints LATENCY_ERROR <reason> and quits with exit code 1. Whether the result is a
## valid measurement of its condition is part of the result.

## Emitted once, when the run is over or was refused.
signal run_finished(exit_code: int, report_line: String)

## SETTLE: waiting for a calm racer. SCHEDULED: a press waits for its injection. PENDING: the
## press has arrived and its ticks and its drawn frame are awaited.
enum Phase { IDLE, SETTLE, SCHEDULED, PENDING, DONE }

const SCENE_PATH: String = "res://scenes/benchmark/latency_probe.tscn"
const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const SCHEMA: String = "fourward.latency.result/1"
## The probe processes before the simulation driver (`RaceScreen.DRIVER_PRIORITY`, -10): each
## rendered frame begins here.
const PROBE_PRIORITY: int = -20
## The actions that are pressed, by their name in the input map.
const ACTIONS: Array[StringName] = [&"lane_left", &"lane_right", &"jump", &"slide"]
## The drawn racer must have looked the same for this many frames before a press.
const SETTLE_FRAMES: int = 3
## Frames after the release of a press before the next press may be scheduled.
const RELEASE_FRAMES: int = 2
## A press that has not been drawn this long after it was scheduled is given up.
const SAMPLE_TIMEOUT_USEC: int = 1500000
## No press is scheduled this close to the finish gate or to the time limit.
const END_MARGIN_SECONDS: float = 2.0
## Frames that the ring of frame records keeps.
const FRAME_RING: int = 240
## Presses that are given up may be replaced, up to this share of the requested number.
const EXTRA_ATTEMPTS_SHARE: float = 0.2
const MIN_EXTRA_ATTEMPTS: int = 20
const EXPECTED_VIEWPORT: Vector2i = Vector2i(1920, 1080)
const BUILD_EDITOR: String = "editor"
const BUILD_EXPORT_RELEASE: String = "export_release"
const BUILD_EXPORT_DEBUG: String = "export_debug"
const PHASE_BINS: int = 10
## The frame times of `_process` that are counted one by one, and how many of the most frequent
## the result keeps.
const MAX_DELTA_VALUES: int = 4096
const DELTA_TOP: int = 4

## The arguments to use instead of the command line. Tests set it before the node enters the tree.
var user_args: UserArgs = null
## An embedded node prints nothing, never quits the engine and puts back what it changed.
var embedded: bool = false

var _args: LatencyArgs = null
var _config: SimulationConfig = null
var _data_rate: int = 0
var _shell: GameManager = null
var _screen: RaceScreen = null
var _arrivals: ArrivalRecorder = null
var _injector: LatencyInjector = LatencyInjector.new()
var _cost: LatencyCost = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _keys: Dictionary[StringName, Key] = {}
var _phase: Phase = Phase.IDLE
var _samples: Array[Dictionary] = []
var _active: Dictionary = {}
var _complete: int = 0
var _max_attempts: int = 0
var _stray_arrivals: int = 0
var _frame_index: int = 0
## Ring of the last frames: {frame, process_usec, drawn_usec, fraction, signature}.
var _frames: Array[Dictionary] = []
var _frame_times: PackedInt64Array = PackedInt64Array()
var _ticks_per_frame: Dictionary[int, int] = {}
## Frames drawn while the race ran, and those of them drawn at interpolation fraction 0: such a
## frame shows the state of the tick before the last one (`RacerStandIn.show_motion`).
var _running_frames: int = 0
var _zero_fraction_frames: int = 0
## How often each frame time that the engine passed to `_process` occurred: a value that
## repeats exactly is a frame time that the engine set, not one that a clock measured.
var _delta_counts: Dictionary[float, int] = {}
var _other_deltas: int = 0
var _last_process_usec: int = 0
var _signature: Array = []
var _stable_frames: int = 0
var _release_frame: int = -1000
var _restart_pending: bool = false
var _focus_losses: int = 0
var _started_usec: int = 0
var _started_utc: String = ""
var _previous_max_fps: int = 0
var _previous_vsync: DisplayServer.VSyncMode = DisplayServer.VSYNC_ENABLED
var _conditions_applied: bool = false
var _post_draw_connected: bool = false
var _result: Dictionary = {}


## Receives the presses before every other node: `_input` goes to the nodes in reverse tree
## order, and the input sampler marks the events that it takes as handled.
class ArrivalRecorder extends Node:
	signal arrived(event: InputEventKey, usec: int)

	func _input(event: InputEvent) -> void:
		var key: InputEventKey = event as InputEventKey
		if key != null and key.pressed and key.has_meta(LatencyInjector.SAMPLE_META):
			arrived.emit(key, Time.get_ticks_usec())


func _ready() -> void:
	set_process(false)
	process_priority = PROBE_PRIORITY
	_started_usec = Time.get_ticks_usec()
	_started_utc = Time.get_datetime_string_from_system(true)
	if user_args == null:
		user_args = UserArgs.new(OS.get_cmdline_user_args())
	_args = LatencyArgs.new(user_args)
	if not _args.is_valid():
		_finish(1, "LATENCY_ERROR %s" % "; ".join(_args.problems))
		return
	var data: SimulationConfig = load(GameManager.SIMULATION_CONFIG_PATH) as SimulationConfig
	if data == null:
		_finish(1, "LATENCY_ERROR %s does not load" % GameManager.SIMULATION_CONFIG_PATH)
		return
	_data_rate = data.ticks_per_second
	_config = data.duplicate() as SimulationConfig
	_config.ticks_per_second = _args.effective_tick_rate(_data_rate)
	for action: StringName in ACTIONS:
		var key: Key = physical_key_of(action)
		if key == KEY_NONE:
			_finish(1, "LATENCY_ERROR the action %s has no physical key in the input map" % action)
			return
		_keys[action] = key
	_previous_max_fps = Engine.max_fps
	_previous_vsync = DisplayServer.window_get_vsync_mode()
	_conditions_applied = true
	Engine.max_fps = _args.fps_cap
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var problem: String = _start_shell()
	if problem != "":
		_finish(1, "LATENCY_ERROR %s" % problem)
		return
	_rng.seed = _args.seed_value
	_max_attempts = _args.injections + maxi(MIN_EXTRA_ATTEMPTS,
			ceili(float(_args.injections) * EXTRA_ATTEMPTS_SHARE))
	if _args.mode == LatencyArgs.MODE_COST:
		_cost = LatencyCost.new()
		var context: AppContext = _shell.get_context()
		var cost_problems: PackedStringArray = _cost.configure(_config, context.movement_config,
				context.course)
		if not cost_problems.is_empty():
			_finish(1, "LATENCY_ERROR %s" % "; ".join(cost_problems))
			return
	elif _args.inject_mode == LatencyArgs.INJECT_THREAD:
		var thread_error: Error = _injector.start()
		if thread_error != OK:
			_finish(1, "LATENCY_ERROR the injection thread does not start (%s)"
					% error_string(thread_error))
			return
	RenderingServer.frame_post_draw.connect(_on_frame_post_draw)
	_post_draw_connected = true
	_phase = Phase.SETTLE
	set_process(true)


func _exit_tree() -> void:
	_injector.stop()
	if _post_draw_connected:
		RenderingServer.frame_post_draw.disconnect(_on_frame_post_draw)
		_post_draw_connected = false
	if embedded and _conditions_applied:
		Engine.max_fps = _previous_max_fps
		DisplayServer.window_set_vsync_mode(_previous_vsync)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _phase != Phase.IDLE:
		_focus_losses += 1


func _process(delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	_frame_index += 1
	_count_delta(delta)
	if _last_process_usec > 0:
		_frame_times.append(now - _last_process_usec)
	_last_process_usec = now
	_frames.append({"frame": _frame_index, "process_usec": now, "drawn_usec": -1,
			"fraction": 0.0, "signature": []})
	if _frames.size() > FRAME_RING:
		_frames.pop_front()
	if _phase == Phase.DONE:
		return
	if float(now - _started_usec) > _args.max_seconds * 1000000.0:
		_end_run("the run was not done after --max-seconds=%s"
				% BenchResult.number_text(_args.max_seconds))
		return
	if _args.mode == LatencyArgs.MODE_COST:
		if _screen.get_driver().is_running():
			_cost.time_frame()
		if _cost.get_timed_frames() >= _args.cost_frames:
			_end_run("")
		return
	match _phase:
		Phase.SETTLE:
			if _complete >= _args.injections or _samples.size() >= _max_attempts:
				if _frame_index - _release_frame > RELEASE_FRAMES + 2:
					_end_run("")
			elif _is_calm_moment():
				_schedule_press()
		Phase.SCHEDULED, Phase.PENDING:
			if (_phase == Phase.SCHEDULED and _args.inject_mode == LatencyArgs.INJECT_MAIN
					and not _active.has("injected_main")
					and _frame_index >= int(_active["inject_frame"])):
				_active["injected_main"] = true
				LatencyInjector.inject_now(_active_event())
			if now - int(_active["scheduled_usec"]) > SAMPLE_TIMEOUT_USEC:
				_note(_active, "given up after %s ms: %s" % [
						BenchResult.number_text(float(SAMPLE_TIMEOUT_USEC) / 1000.0),
						_missing(_active)])
				_close_sample()


## True once the run is over (or was refused).
func is_finished() -> bool:
	return _phase == Phase.DONE


## The result of the finished run; empty before that and after a refused run.
func get_result() -> Dictionary:
	return _result


## The shell that runs the race, or null before it is started.
func get_shell() -> GameManager:
	return _shell


## The first physical key of an action in the input map, or KEY_NONE.
static func physical_key_of(action: StringName) -> Key:
	if not InputMap.has_action(action):
		return KEY_NONE
	for event: InputEvent in InputMap.action_get_events(action):
		var key: InputEventKey = event as InputEventKey
		if key != null and key.physical_keycode != KEY_NONE:
			return key.physical_keycode
	return KEY_NONE


## "editor" in the editor binary, else "export_release" or "export_debug".
static func build_type() -> String:
	if OS.has_feature("editor"):
		return BUILD_EDITOR
	return BUILD_EXPORT_DEBUG if OS.is_debug_build() else BUILD_EXPORT_RELEASE


## True if the step from `before` to `after` started the action: a lane change (its target,
## its start lane or the lateral position moved), a jump (the racer left the ground upwards)
## or a slide (the racer went into the slide).
static func action_started(action: String, before: MotionState, after: MotionState) -> bool:
	match action:
		"lane_left", "lane_right":
			return (after.lane_to != before.lane_to or after.lane_from != before.lane_from
					or after.lateral != before.lateral)
		"jump":
			return (after.mode == MotionState.Mode.AIRBORNE
					and before.mode != MotionState.Mode.AIRBORNE and after.vertical_speed > 0.0)
		"slide":
			return (after.mode == MotionState.Mode.SLIDING
					and before.mode != MotionState.Mode.SLIDING)
	return false


## True for a racer that runs straight on the ground: no lane change, no jump, no slide, no
## recovery, and no press kept for later.
static func is_calm(motion: MotionState) -> bool:
	return (motion.mode == MotionState.Mode.GROUNDED and not motion.is_changing_lane()
			and motion.recovery == MotionState.Recovery.NONE and motion.recovery_ticks_left == 0
			and motion.queued_shift_count == 0 and motion.jump_buffer_ticks_left == 0
			and motion.slide_buffer_ticks_left == 0 and motion.slide_ticks_left == 0
			and motion.coyote_ticks_left == 0)


func _start_shell() -> String:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	if scene == null or not scene.can_instantiate():
		return "%s does not load" % SHELL_SCENE_PATH
	_shell = scene.instantiate() as GameManager
	if _shell == null:
		return "%s is not the application shell" % SHELL_SCENE_PATH
	_shell.name = "Shell"
	_shell.user_args = UserArgs.new()
	_shell.embedded = true
	_shell.debug_build_check = func() -> bool: return false
	_shell.simulation_config_override = _config
	add_child(_shell)
	if _shell.is_finished():
		return "the shell did not start the race (%s)" % _shell.get_exit_code()
	_screen = _shell.get_race_screen()
	if _screen == null or _screen.get_driver() == null:
		return "the shell shows no race screen"
	_arrivals = ArrivalRecorder.new()
	_arrivals.name = "Arrivals"
	# Last in the tree: it sees each press before the input sampler.
	add_child(_arrivals)
	_arrivals.arrived.connect(_on_arrival)
	_screen.get_driver().tick_completed.connect(_on_tick_completed)
	_screen.race_ended.connect(_on_race_ended)
	return ""


## The racer runs straight and calm, its drawn image has settled, and the race has time left.
func _is_calm_moment() -> bool:
	if _restart_pending or _screen.is_race_over():
		return false
	if _frame_index - _release_frame < RELEASE_FRAMES:
		return false
	if _stable_frames < SETTLE_FRAMES or _signature.size() < 3:
		return false
	if StringName(_signature[2]) != RacerClipSelector.RUN:
		return false
	var driver: SimulationDriver = _screen.get_driver()
	var simulation: RaceSimulation = driver.get_simulation()
	var current: RaceState = driver.get_current_state()
	if simulation == null or current.phase != RaceState.Phase.RACING:
		return false
	var racing_ticks: int = current.tick - current.start_tick
	if float(racing_ticks) < _args.warmup_seconds * float(_config.ticks_per_second):
		return false
	if simulation.get_limit_ticks() - racing_ticks < _config.seconds_to_ticks(END_MARGIN_SECONDS):
		return false
	var slot: int = _screen.get_racer_slot()
	var racer: RacerState = current.racer_of_slot(slot)
	var before: RacerState = driver.get_previous_state().racer_of_slot(slot)
	if racer == null or before == null or racer.finished:
		return false
	if not (is_calm(racer.motion) and is_calm(before.motion)):
		return false
	if racer.motion.lane_from != before.motion.lane_from:
		return false
	var params: MovementParams = simulation.get_params()
	if _screen.get_course().finish_s - racer.motion.s < params.speed_cap * END_MARGIN_SECONDS:
		return false
	for action: StringName in ACTIONS:
		if _screen.get_sampler().pending_presses(action) > 0:
			return false
	return true


func _schedule_press() -> void:
	var simulation: RaceSimulation = _screen.get_driver().get_simulation()
	var motion: MotionState = _screen.get_driver().get_current_state().racer_of_slot(
			_screen.get_racer_slot()).motion
	var allowed: Array[StringName] = []
	for action: StringName in ACTIONS:
		if action == &"lane_left" and motion.lane_from <= 0:
			continue
		if action == &"lane_right" and motion.lane_from >= simulation.get_params().lane_count - 1:
			continue
		allowed.append(action)
	var action: StringName = allowed[_rng.randi_range(0, allowed.size() - 1)]
	var span_usec: int = _delay_span_usec()
	var delay_usec: int = _rng.randi_range(0, span_usec - 1)
	var now: int = Time.get_ticks_usec()
	_active = {
		"index": _samples.size(), "action": String(action),
		"bit": RaceInputSampler.FRAME_ACTIONS[action], "race": _screen.get_race_number(),
		"lane_before": motion.lane_from, "delay_usec": delay_usec, "scheduled_usec": now,
		"scheduled_tick": simulation.get_tick(),
		"inject_usec": -1, "receive_usec": -1, "receive_frame": -1, "next_tick": -1,
		"edge_tick": -1, "edge_step_usec": -1, "edge_frame": -1, "start_tick": -1,
		"start_frame": -1, "drawn_frame": -1, "drawn_usec": -1, "allowance_usec": 0,
		"edges": 0, "frame_phase": -1.0, "tick_phase": -1.0, "notes": [],
	}
	var event: InputEventKey = _key_event(action, true)
	event.set_meta(LatencyInjector.SAMPLE_META, int(_active["index"]))
	_active["event"] = event
	_phase = Phase.SCHEDULED
	if _args.inject_mode == LatencyArgs.INJECT_THREAD:
		_injector.schedule(event, now + delay_usec)
		return
	# From the main thread a press can only be injected in a frame: the delay picks the frame.
	var frame_usec: int = maxi(1, _frame_usec())
	@warning_ignore("integer_division")
	var frames: int = delay_usec / frame_usec
	_active["inject_frame"] = _frame_index + 1 + frames


func _active_event() -> InputEventKey:
	return _active.get("event") as InputEventKey


func _key_event(action: StringName, pressed: bool) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = _keys[action]
	event.pressed = pressed
	return event


## Twice the longer of the tick and the frame interval: the seeded delays spread the presses
## over the phase of both.
func _delay_span_usec() -> int:
	var tick_usec: int = roundi(1000000.0 / float(_config.ticks_per_second))
	return 2 * maxi(tick_usec, _args.cap_interval_usec())


## The frame interval of the condition: the cap, or for an uncapped run the median measured
## interval so far.
func _frame_usec() -> int:
	if _args.fps_cap > 0:
		return _args.cap_interval_usec()
	if _frame_times.is_empty():
		return 1000
	var sorted: PackedInt64Array = _frame_times.duplicate()
	sorted.sort()
	return sorted[BenchStats.nearest_rank_index(sorted.size(), 500)]


func _on_arrival(event: InputEventKey, usec: int) -> void:
	if _active.is_empty() or int(event.get_meta(LatencyInjector.SAMPLE_META, -1)) != int(
			_active["index"]):
		_stray_arrivals += 1
		return
	if int(_active["receive_usec"]) != LatencyStats.NOT_OBSERVED:
		_note(_active, "the press arrived twice")
		return
	var inject_usec: int = int(event.get_meta(LatencyInjector.INJECT_META, -1))
	_active["inject_usec"] = inject_usec
	_active["receive_usec"] = usec
	_active["receive_frame"] = _frame_index + 1
	var simulation: RaceSimulation = _screen.get_driver().get_simulation()
	_active["next_tick"] = simulation.get_tick() if simulation != null else -1
	_active["before"] = _signature_before(inject_usec)
	if (_active["before"] as Array).is_empty():
		_note(_active, "no frame was drawn before the injection")
	_phase = Phase.PENDING


func _on_tick_completed(tick: int) -> void:
	var sample: Dictionary = {}
	if _phase == Phase.PENDING:
		sample = _active
	elif _phase == Phase.SETTLE and not _samples.is_empty():
		# A press that reaches a second frame after it was drawn would be a doubled press.
		sample = _samples[_samples.size() - 1]
	if sample.is_empty():
		return
	var driver: SimulationDriver = _screen.get_driver()
	var slot: int = _screen.get_racer_slot()
	var inputs: Array[InputFrame] = driver.get_tick_inputs()
	var frame: InputFrame = inputs[slot] if slot < inputs.size() else null
	if frame != null and frame.tick == tick and (frame.pressed & int(sample["bit"])) != 0:
		sample["edges"] = int(sample["edges"]) + 1
		if int(sample["edge_tick"]) == LatencyStats.NOT_OBSERVED:
			sample["edge_tick"] = tick
			sample["edge_step_usec"] = Time.get_ticks_usec()
			sample["edge_frame"] = _frame_index
			# The racer as the edge tick found it: 01 starts no action in a recovery, no slide
			# off the ground and no jump in the air after the coyote time.
			var at_edge: MotionState = driver.get_previous_state().racer_of_slot(slot).motion
			sample["mode_at_edge"] = MotionState.Mode.keys()[at_edge.mode]
			sample["recovery_at_edge"] = MotionState.Recovery.keys()[at_edge.recovery]
			if not is_calm(at_edge):
				_note(sample, "the racer was not calm when the edge tick began (%s, recovery %s)"
						% [sample["mode_at_edge"], sample["recovery_at_edge"]])
	if _phase != Phase.PENDING or int(sample["start_tick"]) != LatencyStats.NOT_OBSERVED:
		return
	var before: MotionState = driver.get_previous_state().racer_of_slot(slot).motion
	var after: MotionState = driver.get_current_state().racer_of_slot(slot).motion
	if after.recovery != MotionState.Recovery.NONE and before.recovery == MotionState.Recovery.NONE:
		_note(sample, "a hit or a fall in tick %d" % tick)
	if action_started(String(sample["action"]), before, after):
		sample["start_tick"] = tick
		sample["start_frame"] = _frame_index


func _on_frame_post_draw() -> void:
	var now: int = Time.get_ticks_usec()
	var signature: Array = _drawn_signature()
	_stable_frames = _stable_frames + 1 if signature == _signature else 0
	_signature = signature
	var driver: SimulationDriver = _screen.get_driver()
	if not _frames.is_empty():
		var record: Dictionary = _frames[_frames.size() - 1]
		if int(record["drawn_usec"]) == -1:
			record["drawn_usec"] = now
			record["fraction"] = driver.get_interpolation_fraction()
			record["signature"] = signature
			var ticks: int = driver.get_last_frame_ticks()
			_ticks_per_frame[ticks] = _ticks_per_frame.get(ticks, 0) + 1
			if driver.is_running():
				_running_frames += 1
				_zero_fraction_frames += 1 if float(record["fraction"]) == 0.0 else 0
	if _phase != Phase.PENDING:
		return
	var before: Array = _active.get("before", [])
	if before.is_empty():
		return
	if int(_active["start_tick"]) == LatencyStats.NOT_OBSERVED:
		if signature != before and not _active.has("changed_early"):
			_active["changed_early"] = true
			_note(_active, "the drawn racer changed before the action started")
		return
	if signature != before:
		_active["drawn_frame"] = _frame_index
		_active["drawn_usec"] = now
		_close_sample()


## What the drawn racer shows of the actions: its lateral position, its height, its clip and
## its low profile. Its run forward is not part of it.
func _drawn_signature() -> Array:
	var racer: RacerVisual = _screen.get_racer_visual()
	return [racer.get_drawn_lateral(), racer.get_drawn_height(), racer.get_drawn_clip(),
			racer.is_drawn_low()]


## The signature of the last frame whose drawing ended before `usec`; empty if none.
func _signature_before(usec: int) -> Array:
	for index: int in range(_frames.size() - 1, -1, -1):
		var record: Dictionary = _frames[index]
		var drawn: int = record["drawn_usec"]
		if drawn != -1 and drawn <= usec:
			return record["signature"]
	return []


## Frame and tick phase of an injection, from the frames around it: the share of the frame
## interval (between two process starts) that had passed, and the position between two ticks
## in the clock of the driver. -1 where the frames are no longer in the ring.
func _phases_of(usec: int) -> PackedFloat64Array:
	var phases: PackedFloat64Array = PackedFloat64Array([-1.0, -1.0])
	for index: int in range(_frames.size() - 2, -1, -1):
		var record: Dictionary = _frames[index]
		var begin: int = record["process_usec"]
		if begin > usec:
			continue
		var next_begin: int = int(_frames[index + 1]["process_usec"])
		if next_begin <= begin:
			return phases
		phases[0] = snappedf(clampf(float(usec - begin) / float(next_begin - begin), 0.0, 0.999),
				0.001)
		var tick_usec: float = 1000000.0 / float(_config.ticks_per_second)
		phases[1] = snappedf(fposmod(float(record["fraction"]) + float(usec - begin) / tick_usec,
				1.0), 0.001)
		return phases
	return phases


## Ends the press that is running: the key goes up, the sample is kept.
func _close_sample() -> void:
	var action: StringName = StringName(_active["action"])
	if int(_active["inject_usec"]) != LatencyStats.NOT_OBSERVED:
		var phases: PackedFloat64Array = _phases_of(int(_active["inject_usec"]))
		_active["frame_phase"] = phases[0]
		_active["tick_phase"] = phases[1]
		LatencyInjector.inject_now(_key_event(action, false))
	elif _args.inject_mode == LatencyArgs.INJECT_THREAD:
		# The thread may still inject the press; the release follows it, and the key ends up.
		_injector.schedule(_key_event(action, false), 0)
	elif _active.has("injected_main"):
		LatencyInjector.inject_now(_key_event(action, false))
	# A lane change shows only through the interpolated lateral position: drawn at fraction 0,
	# the frame of its first tick still shows the lateral of the tick before.
	_active["start_fraction"] = _fraction_of_frame(int(_active["start_frame"]))
	_active["drawn_fraction"] = _fraction_of_frame(int(_active["drawn_frame"]))
	_active.erase("event")
	_active.erase("before")
	_active.erase("changed_early")
	_active.erase("injected_main")
	_release_frame = _frame_index
	_samples.append(_active)
	if LatencyStats.is_complete(_active):
		_complete += 1
	_active = {}
	_phase = Phase.SETTLE


func _count_delta(delta: float) -> void:
	if _delta_counts.has(delta):
		_delta_counts[delta] += 1
	elif _delta_counts.size() < MAX_DELTA_VALUES:
		_delta_counts[delta] = 1
	else:
		_other_deltas += 1


## The `DELTA_TOP` most frequent frame times of `_process`, as [seconds (full precision text),
## microseconds, frames], with the number of distinct values.
func _delta_record() -> Dictionary:
	var values: Array = _delta_counts.keys()
	values.sort_custom(func(a: float, b: float) -> bool:
			return _delta_counts[a] > _delta_counts[b])
	var top: Array = []
	for index: int in mini(DELTA_TOP, values.size()):
		var value: float = values[index]
		top.append(["%.17f" % value, snappedf(value * 1000000.0, 0.001), _delta_counts[value]])
	var frames: int = _other_deltas
	for count: int in _delta_counts.values():
		frames += count
	return {
		"frames": frames, "distinct": _delta_counts.size(),
		"beyond_distinct_limit": _other_deltas, "most_frequent": top,
	}


## The interpolation fraction with which a frame of the ring was drawn; -1 if it is not there.
func _fraction_of_frame(frame: int) -> float:
	for index: int in range(_frames.size() - 1, -1, -1):
		var record: Dictionary = _frames[index]
		if int(record["frame"]) == frame:
			return float(record["fraction"]) if int(record["drawn_usec"]) != -1 else -1.0
	return -1.0


func _note(sample: Dictionary, text: String) -> void:
	(sample["notes"] as Array).append(text)


static func _missing(sample: Dictionary) -> String:
	if int(sample["inject_usec"]) == LatencyStats.NOT_OBSERVED:
		return "the press never arrived"
	if int(sample["edge_tick"]) == LatencyStats.NOT_OBSERVED:
		return "no InputFrame carried the edge"
	if int(sample["start_tick"]) == LatencyStats.NOT_OBSERVED:
		return "the action did not start"
	return "the drawn racer did not change"


func _on_race_ended(_race_number: int) -> void:
	if _phase == Phase.DONE:
		return
	_restart_pending = true
	_restart_race.call_deferred()


func _restart_race() -> void:
	_restart_pending = false
	if _phase == Phase.DONE:
		return
	if _phase == Phase.SCHEDULED or _phase == Phase.PENDING:
		_note(_active, "the race ended")
		_close_sample()
	var error: Error = _screen.start_local_race()
	if error != OK:
		_end_run("the next race cannot be set up (%s)" % error_string(error))


func _end_run(problem: String) -> void:
	if _phase == Phase.DONE:
		return
	_phase = Phase.DONE
	set_process(false)
	_injector.stop()
	_result = _build_result(problem)
	if _args.out_path != "":
		var save_problem: String = BenchResult.save(_result, _args.out_path)
		if save_problem != "":
			_finish(1, "LATENCY_ERROR %s" % save_problem)
			return
	_finish(0, headline(_result))


func _build_result(problem: String) -> Dictionary:
	var root: Window = get_tree().root
	var context: Dictionary = BenchContext.collect(root)
	context["user_args"] = Array(_args.recorded)
	context["label"] = _args.label
	var reasons: PackedStringArray = PackedStringArray()
	if problem != "":
		reasons.append(problem)
	if BenchContext.is_headless():
		reasons.append("a headless run draws nothing")
	if root.size != EXPECTED_VIEWPORT:
		reasons.append("the viewport is %dx%d; the conditions need %dx%d" % [root.size.x,
				root.size.y, EXPECTED_VIEWPORT.x, EXPECTED_VIEWPORT.y])
	if DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED:
		reasons.append("VSync is %s, not disabled"
				% BenchContext.vsync_name(DisplayServer.window_get_vsync_mode()))
	if Engine.max_fps != _args.fps_cap:
		reasons.append("the frame cap is %d, not %d" % [Engine.max_fps, _args.fps_cap])
	if _focus_losses > 0:
		reasons.append("the window lost the focus %d times" % _focus_losses)
	var racer: RacerVisual = _screen.get_racer_visual() if _screen != null else null
	var result: Dictionary = {
		"schema": SCHEMA,
		"valid_measurement": false,
		"invalid_reasons": [],
		"condition": {
			"build": build_type(),
			"mode": _args.mode,
			"tick_rate": _config.ticks_per_second,
			"data_tick_rate": _data_rate,
			"fps_cap": _args.fps_cap,
			"viewport": [root.size.x, root.size.y],
			"vsync": BenchContext.vsync_name(DisplayServer.window_get_vsync_mode()),
			"inject": _args.inject_mode,
			"seed": _args.seed_value,
			"injections": _args.injections,
			"cost_frames": _args.cost_frames,
		},
		"run": {
			"started_utc": _started_utc,
			"scene": SCENE_PATH,
			"seconds": snappedf(float(Time.get_ticks_usec() - _started_usec) / 1000000.0, 0.001),
			"races": _screen.get_race_number() if _screen != null else 0,
			"debug_module": "not loaded: the instrument runs the same nodes in every build",
			"racer_model_shown": racer != null and racer.is_model_shown(),
			"focus_losses": _focus_losses,
			"out": "" if _args.out_path == "" else BenchArgs.recorded_path(_args.out_path),
		},
		"frames": _frame_record(),
		"context": context,
	}
	if _args.mode == LatencyArgs.MODE_COST:
		var cost: Dictionary = _cost.record(_config.ticks_per_second)
		result["cost"] = cost
		if _cost.get_timed_frames() < _args.cost_frames:
			reasons.append("%d of %d frames timed" % [_cost.get_timed_frames(), _args.cost_frames])
		if _cost.get_wrong_replays() > 0:
			reasons.append("%d replays did not end in the state of the race"
					% _cost.get_wrong_replays())
	else:
		_add_latency_record(result, reasons)
	result["valid_measurement"] = reasons.is_empty()
	result["invalid_reasons"] = Array(reasons)
	return result


func _add_latency_record(result: Dictionary, reasons: PackedStringArray) -> void:
	var allowance_usec: int = 0
	var allowance_note: String = ("none: the presses were injected from a thread at seeded times"
			+ " and are spread over the frame phase")
	if _args.inject_mode == LatencyArgs.INJECT_MAIN:
		allowance_usec = _args.cap_interval_usec() if _args.fps_cap > 0 else _longest_frame()
		allowance_note = ("the full frame interval of the condition (plan section 4.2): the"
				+ " presses were injected from the main thread and cannot be spread over the"
				+ " frame phase")
	for sample: Dictionary in _samples:
		sample["allowance_usec"] = allowance_usec
	var complete: int = 0
	var lost: int = 0
	var doubled: int = 0
	var frame_bins: PackedInt32Array = PackedInt32Array()
	var tick_bins: PackedInt32Array = PackedInt32Array()
	frame_bins.resize(PHASE_BINS)
	tick_bins.resize(PHASE_BINS)
	frame_bins.fill(0)
	tick_bins.fill(0)
	var actions: Dictionary[String, int] = {}
	for sample: Dictionary in _samples:
		actions[String(sample["action"])] = actions.get(String(sample["action"]), 0) + 1
		if LatencyStats.is_complete(sample):
			complete += 1
		if int(sample["inject_usec"]) != LatencyStats.NOT_OBSERVED:
			lost += 1 if int(sample["edges"]) == 0 else 0
			doubled += 1 if int(sample["edges"]) > 1 else 0
		var frame_phase: float = sample["frame_phase"]
		var tick_phase: float = sample["tick_phase"]
		if frame_phase >= 0.0:
			frame_bins[clampi(floori(frame_phase * PHASE_BINS), 0, PHASE_BINS - 1)] += 1
		if tick_phase >= 0.0:
			tick_bins[clampi(floori(tick_phase * PHASE_BINS), 0, PHASE_BINS - 1)] += 1
	if complete < _args.injections:
		reasons.append("%d of %d presses are complete" % [complete, _args.injections])
	if _args.injections < LatencyArgs.CONDITION_MINIMUM:
		reasons.append("fewer than %d presses: not a condition of plan section 4.2"
				% LatencyArgs.CONDITION_MINIMUM)
	var breakdown: Dictionary = LatencyStats.breakdown(_samples)
	var exceptions: Array[Dictionary] = LatencyStats.l2_exceptions(_samples)
	for exception: Dictionary in exceptions:
		exception["notes"] = _samples[int(exception["index"])]["notes"]
	var verdict_on: Dictionary = breakdown["total_with_allowance"]
	result["allowance"] = {"usec": allowance_usec, "note": allowance_note}
	result["breakdown_ms"] = breakdown
	result["l1"] = {
		"presses_injected": _samples.size() - _count_not_injected(), "lost": lost,
		"doubled": doubled, "stray_arrivals": _stray_arrivals,
	}
	result["l2"] = {
		"presses": _samples.size(), "kept": _samples.size() - exceptions.size(),
		"exceptions": exceptions,
	}
	result["l3"] = {
		"target_ms": LatencyStats.L3_TARGET_MS,
		"statistic": "p99 of total_with_allowance",
		"p99_ms": verdict_on["p99"],
		"meets": LatencyStats.meets_l3(verdict_on),
		"binding": build_type() == BUILD_EXPORT_RELEASE and _args.fps_cap == 120,
	}
	result["presses"] = {
		"requested": _args.injections, "attempted": _samples.size(), "complete": complete,
		"by_action": actions,
	}
	result["phase_coverage"] = {
		"frame_phase_tenths": Array(frame_bins), "tick_phase_tenths": Array(tick_bins),
	}
	result["samples"] = _samples


func _count_not_injected() -> int:
	var count: int = 0
	for sample: Dictionary in _samples:
		count += 1 if int(sample["inject_usec"]) == LatencyStats.NOT_OBSERVED else 0
	return count


func _longest_frame() -> int:
	var longest: int = 0
	for value: int in _frame_times:
		longest = maxi(longest, value)
	return longest


func _frame_record() -> Dictionary:
	var ticks: Dictionary = {}
	for count: int in _ticks_per_frame:
		ticks[str(count)] = _ticks_per_frame[count]
	var driver: SimulationDriver = _screen.get_driver() if _screen != null else null
	return {
		"frame_times_ms": BenchStats.summarize_frame_times(_frame_times),
		"ticks_per_frame": ticks,
		"dropped_ticks_last_race": driver.get_dropped_ticks() if driver != null else 0,
		"race_frames_drawn": _running_frames,
		"race_frames_at_fraction_zero": _zero_fraction_frames,
		"process_delta": _delta_record(),
	}


## The one line that the run prints.
static func headline(result: Dictionary) -> String:
	var condition: Dictionary = result.get("condition", {})
	var line: String = "LATENCY_RESULT valid=%s build=%s mode=%s tick_rate=%s fps_cap=%s" % [
			str(result.get("valid_measurement", false)).to_lower(), condition.get("build", "?"),
			condition.get("mode", "?"), str(condition.get("tick_rate", "?")),
			str(condition.get("fps_cap", "?"))]
	if result.has("cost"):
		var cost: Dictionary = result["cost"]
		var step: Dictionary = cost["step_usec"]
		var replay: Dictionary = cost["restore_and_replay_usec"]
		line += (" frames=%s step_us_median=%s step_us_p99=%s replay_us_median=%s"
				+ " replay_us_p99=%s wrong_replays=%s") % [str(step["samples"]),
				str(step["median"]), str(step["p99"]), str(replay["median"]), str(replay["p99"]),
				str(cost["wrong_replays"])]
	elif result.has("breakdown_ms"):
		var total: Dictionary = result["breakdown_ms"]["total_with_allowance"]
		var l3: Dictionary = result["l3"]
		line += (" presses=%s p50_ms=%s p95_ms=%s p99_ms=%s max_ms=%s l2_exceptions=%d"
				+ " l3=%s%s") % [str(total["samples"]), str(total["median"]), str(total["p95"]),
				str(total["p99"]), str(total["max"]),
				(result["l2"]["exceptions"] as Array).size(),
				"pass" if l3["meets"] else "fail", "" if l3["binding"] else "(recorded)"]
	var reasons: Array = result.get("invalid_reasons", [])
	if not reasons.is_empty():
		line += " invalid=\"%s\"" % "; ".join(PackedStringArray(reasons))
	return line


func _finish(exit_code: int, report_line: String) -> void:
	_phase = Phase.DONE
	set_process(false)
	_injector.stop()
	if not embedded:
		print(report_line)
	run_finished.emit(exit_code, report_line)
	if not embedded:
		get_tree().quit(exit_code)
