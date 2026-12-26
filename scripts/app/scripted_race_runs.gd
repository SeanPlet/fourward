class_name ScriptedRaceRuns
extends Node
## The scripted mode of the race screen: the rendered half of gate criterion G1
## (docs/plans/PHASE_01.md section 4.1; docs/TECHNICAL_PLAN.md TD-036). It plays the recorded
## clean input scripts of the greybox course in the race screen, one race after another in one
## process, by tick: the script decides the `InputFrame` of every tick, and the driver decides
## with the frame time how many ticks a frame steps. Nothing here changes the time scale.
##
## Each race is judged by `CleanFinishChecker`, as the headless tool tests/race/finish_runs.gd
## judges it: the race on the screen is the first run, and a replay of the same set-up and
## inputs, stepped directly after the race has ended, is the second run for the comparison of
## the state hashes. One JSON line per race goes to the log file: the keys of the headless log,
## and what the rendered run adds: `race_index`, `frames` (frames in which the driver advanced
## the race), `ticks`, `max_ticks_in_frame`, `max_ticks_frame_end_tick` (the ticks stepped when
## the first frame with that many ticks was over), `dropped_ticks` (whole ticks that a long
## frame did not step: the race then runs late, its states do not change), `frames_drawn`,
## `nodes_at_start`, `nodes_at_end`, `viewport`, `time_scale`, `display`, `driver` and
## `wall_seconds`; since task 02-flow-audio-cues also `audio_driver` (the audio driver of the
## engine, `AudioServer.get_driver_name`) and `audio_cues` (the feedback cues that the
## `AudioManager` of the screen began in the race).
##
## The set-up of a race equals the one of the headless runs (match 1, race 1, the seed and the
## recorded base speed of the script, its slot alone), so finish tick, fraction and hashes can
## be compared with the headless log line by line.

## Emitted once, after the last race or when a race could not be started.
signal runs_finished(exit_code: int, report_line: String)

enum Stage { IDLE, START, RUNNING, JUDGE, SETTLE, DONE }

const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
const SCRIPT_NAME_FORMAT: String = "clean_%02d"
## The course has ten clean scripts (gate criterion G1: ten consecutive clean finishes).
const MAX_RUNS: int = 10
const MATCH_ID: int = 1
const RACE_ID: int = 1
## Frames between the replay of a race and the start of the next one: the long frame of the
## replay passes while the driver has no running race.
const SETTLE_FRAMES: int = 2
const HEADLESS_DISPLAY: String = "headless"
const EXIT_CLEAN: int = 0
const EXIT_NOT_CLEAN: int = 1

## True: the lines are written to the file and not printed (tests).
var quiet: bool = false

var _screen: RaceScreen = null
var _context: AppContext = null
var _run_count: int = 0
var _out_path: String = ""
var _file: FileAccess = null
var _error_log: EngineErrorLog = null
var _stage: Stage = Stage.IDLE
var _race_index: int = 0
var _recording: RaceInputScript = null
var _script_name: String = ""
var _setup: RaceSetup = null
var _checker: CleanFinishChecker = null
var _race_seconds: float = -1.0
var _settle_left: int = 0
var _clean_count: int = 0
var _seen: Dictionary[String, String] = {}
var _lines: Array[Dictionary] = []
var _nodes_at_start: int = 0
var _nodes_at_end: int = 0
var _drawn_at_start: int = 0
var _drawn_frames: int = 0
var _usec_at_start: int = 0
var _wall_seconds: float = 0.0
var _first_nodes: int = -1
var _most_nodes: int = 0
var _most_frame_ticks: int = 0
var _dropped_ticks: int = 0
## The frame of the race that stepped the most ticks (the first of them), and the number of
## ticks that the race had stepped when that frame was over.
var _longest_frame_ticks: int = 0
var _longest_frame_end_tick: int = 0


func _process(_delta: float) -> void:
	step_frame()


func _exit_tree() -> void:
	_release()


## Starts the runs: `run_count` races, 1 to `MAX_RUNS`, on a race screen that is in the tree,
## with one line per race written to `out_path`. Returns why they cannot start, or "".
func start(screen: RaceScreen, context: AppContext, run_count: int, out_path: String) -> String:
	if _stage != Stage.IDLE:
		return "the scripted runs were started before"
	if screen == null or context == null or screen.get_driver() == null:
		return "the race screen is not ready"
	if run_count < 1 or run_count > MAX_RUNS:
		return "the number of races must be 1 to %d" % MAX_RUNS
	var folder: String = out_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		DirAccess.make_dir_recursive_absolute(folder)
	_file = FileAccess.open(out_path, FileAccess.WRITE)
	if _file == null:
		return "cannot write %s (%s)" % [out_path, error_string(FileAccess.get_open_error())]
	_screen = screen
	_context = context
	_run_count = run_count
	_out_path = out_path
	_error_log = EngineErrorLog.new()
	OS.add_logger(_error_log)
	_screen.race_ended.connect(_on_race_ended)
	_screen.get_driver().tick_completed.connect(_on_tick_completed)
	_stage = Stage.START
	return ""


## One rendered frame of the runs. `_process` calls it; a test that advances the driver itself
## calls it after `RaceScreen.refresh_view`.
func step_frame() -> void:
	match _stage:
		Stage.START:
			_start_next_race()
		Stage.RUNNING:
			var driver: SimulationDriver = _screen.get_driver()
			if driver.get_last_frame_ticks() > _longest_frame_ticks:
				_longest_frame_ticks = driver.get_last_frame_ticks()
				_longest_frame_end_tick = driver.get_current_state().tick
		Stage.JUDGE:
			_judge_race()
		Stage.SETTLE:
			_settle_left -= 1
			if _settle_left <= 0:
				if _race_index < _run_count:
					_stage = Stage.START
				else:
					_finish()


func is_finished() -> bool:
	return _stage == Stage.DONE


## The races that were started so far.
func get_race_index() -> int:
	return _race_index


## The log lines of the races that were judged so far, as they were written.
func get_lines() -> Array[Dictionary]:
	return _lines


## The name of the recorded script of a race, counted from 1.
static func script_name_of(race_number: int) -> String:
	return SCRIPT_NAME_FORMAT % race_number


## The set-up of the race of one recorded script with the data of a context: the one of the
## headless runs (match 1, race 1, the seed, the slot and the recorded base speed of the script).
static func setup_for(recording: RaceInputScript, context: AppContext) -> RaceSetup:
	var movement: MovementConfig = context.movement_config.duplicate() as MovementConfig
	movement.base_speed_mps = recording.recorded_speed_mps
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = MATCH_ID
	race_setup.race_id = RACE_ID
	race_setup.race_seed = recording.race_seed
	race_setup.config = context.simulation_config
	race_setup.movement = movement
	race_setup.course = context.course
	race_setup.flow = context.flow_config
	race_setup.racer_slots = PackedInt32Array([recording.slot])
	return race_setup


func _start_next_race() -> void:
	_race_index += 1
	_script_name = script_name_of(_race_index)
	_recording = load(SCRIPT_FOLDER + _script_name + ".tres") as RaceInputScript
	if _recording == null:
		_fail("the recorded script %s does not load" % _script_name)
		return
	_setup = setup_for(_recording, _context)
	_checker = CleanFinishChecker.new(_setup, _recording.slot)
	_race_seconds = -1.0
	_longest_frame_ticks = 0
	_longest_frame_end_tick = 0
	var error: Error = _screen.start_race(_setup, _recording)
	if error != OK:
		_fail("the race of %s cannot be set up (%s)" % [_script_name, error_string(error)])
		return
	_nodes_at_start = get_tree().get_node_count()
	if _first_nodes < 0:
		_first_nodes = _nodes_at_start
	_drawn_at_start = Engine.get_frames_drawn()
	_usec_at_start = Time.get_ticks_usec()
	_stage = Stage.RUNNING


func _on_tick_completed(_tick: int) -> void:
	if _stage != Stage.RUNNING:
		return
	var driver: SimulationDriver = _screen.get_driver()
	var events: Array[RaceEvent] = driver.get_tick_events()
	_checker.observe(driver.get_simulation(), events)
	for event: RaceEvent in events:
		if event.type == RaceEvents.FINISHED and event.actor_slot == _recording.slot:
			_race_seconds = event.magnitude


func _on_race_ended(_race_number: int) -> void:
	if _stage != Stage.RUNNING:
		return
	_wall_seconds = float(Time.get_ticks_usec() - _usec_at_start) / 1000000.0
	_drawn_frames = Engine.get_frames_drawn() - _drawn_at_start
	_nodes_at_end = get_tree().get_node_count()
	_most_nodes = maxi(_most_nodes, _nodes_at_end)
	_stage = Stage.JUDGE


## The second run of the race that has just ended, and its line of the log.
func _judge_race() -> void:
	var repeat: CleanFinishChecker = _replay(setup_for(_recording, _context), _recording)
	var engine_errors: PackedStringArray = _error_log.drain_errors()
	var driver: SimulationDriver = _screen.get_driver()
	var summary: Dictionary[String, Variant] = _checker.summary()
	var problems: PackedStringArray = _checker.verdict(repeat, engine_errors.size())
	for problem: String in repeat.problems():
		problems.append("second run: %s" % problem)
	for problem: String in _recording.problems():
		problems.append("script: %s" % problem)
	var writer: CanonicalWriter = CanonicalWriter.new()
	for sample: int in _checker.get_hashes():
		writer.write_s64(sample)
	var samples_hash: String = SimHash.to_hex(SimHash.hash_bytes(writer.to_bytes()))
	if _seen.has(samples_hash):
		problems.append("the same race as %s" % _seen[samples_hash])
	_seen[samples_hash] = _script_name
	if Engine.time_scale != 1.0:
		problems.append("the time scale is %s, not 1" % Engine.time_scale)
	var display: String = DisplayServer.get_name()
	if display != HEADLESS_DISPLAY and _drawn_frames <= 0:
		problems.append("no frame was drawn (a locked desktop or a minimised window?)")
	for error: String in engine_errors:
		_say("RACE_RUNS_ENGINE_ERROR %s: %s" % [_script_name, error])
	var root_size: Vector2i = get_tree().root.size
	_most_frame_ticks = maxi(_most_frame_ticks, driver.get_max_frame_ticks())
	_dropped_ticks += driver.get_dropped_ticks()
	var line: Dictionary[String, Variant] = {
		"script": _script_name,
		"course": String(_setup.course.course_id),
		"seed": _recording.race_seed,
		"tick_rate": _setup.config.ticks_per_second,
		"base_speed_mps": _setup.movement.base_speed_mps,
		"start_tick": driver.get_current_state().start_tick,
		"finish_tick": summary["finish_tick"],
		"finish_fraction": summary["finish_fraction"],
		"race_seconds": _race_seconds,
		"checkpoints": summary["checkpoints"],
		"hits": summary["hits"],
		"falls": summary["falls"],
		"recoveries": summary["recoveries"],
		"stalled_ticks": summary["stalled_ticks"],
		"overlap_ticks": summary["overlap_ticks"],
		"engine_errors": engine_errors.size(),
		"hash_samples": summary["hash_samples"],
		"final_hash": summary["final_hash"],
		"samples_hash": samples_hash,
		"hashes_equal": (not _checker.get_hashes().is_empty()
				and _checker.get_hashes() == repeat.get_hashes()),
		"problems": Array(problems),
		"clean": problems.is_empty(),
		"race_index": _race_index,
		"frames": driver.get_frame_count(),
		"ticks": driver.get_tick_count(),
		"max_ticks_in_frame": driver.get_max_frame_ticks(),
		"max_ticks_frame_end_tick": _longest_frame_end_tick,
		"dropped_ticks": driver.get_dropped_ticks(),
		"frames_drawn": _drawn_frames,
		"nodes_at_start": _nodes_at_start,
		"nodes_at_end": _nodes_at_end,
		"viewport": "%dx%d" % [root_size.x, root_size.y],
		"time_scale": Engine.time_scale,
		"display": display,
		"driver": RenderingServer.get_current_rendering_driver_name(),
		"wall_seconds": _wall_seconds,
		"audio_driver": AudioManager.get_audio_driver(),
		"audio_cues": _screen.get_audio().get_played_count(),
	}
	var text: String = JSON.stringify(line, "", false, true)
	_file.store_line(text)
	_file.flush()
	_lines.append(line)
	_say("RACE_RUN %s" % text)
	if problems.is_empty():
		_clean_count += 1
	_settle_left = SETTLE_FRAMES
	_stage = Stage.SETTLE


## Steps a race of the given set-up to its end with the inputs of the script, without the
## screen, and returns the checker that watched it.
func _replay(race_setup: RaceSetup, recording: RaceInputScript) -> CleanFinishChecker:
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		return checker
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var ended: bool = false
	while not ended and simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		checker.observe(simulation, events)
		for event: RaceEvent in events:
			ended = ended or event.type == RaceEvents.RACE_ENDED
	return checker


func _finish() -> void:
	var node_growth: int = maxi(0, _most_nodes - _first_nodes)
	var all_clean: bool = _clean_count == _run_count and node_growth == 0
	var report: String = ("RACE_RUNS_SUMMARY races=%d clean=%d not_clean=%d tick_rate=%d"
			+ " nodes_first=%d nodes_most=%d node_growth=%d max_ticks_in_frame=%d"
			+ " dropped_ticks=%d time_scale=%s display=%s out=%s") % [
			_run_count, _clean_count, _run_count - _clean_count,
			_context.simulation_config.ticks_per_second, _first_nodes, _most_nodes,
			node_growth, _most_frame_ticks, _dropped_ticks, Engine.time_scale,
			DisplayServer.get_name(), _out_path]
	_end(EXIT_CLEAN if all_clean else EXIT_NOT_CLEAN, report)


func _fail(reason: String) -> void:
	_end(EXIT_NOT_CLEAN, "RACE_RUNS_FAILED %s" % reason)


func _end(exit_code: int, report: String) -> void:
	_stage = Stage.DONE
	_release()
	runs_finished.emit(exit_code, report)


func _release() -> void:
	if _file != null:
		_file.close()
		_file = null
	if _error_log != null:
		OS.remove_logger(_error_log)
		_error_log = null


func _say(text: String) -> void:
	if not quiet:
		print(text)
