extends "res://tests/harness/suite.gd"
## The scripted mode of the race screen (scripts/app/scripted_race_runs.gd; docs/plans/
## PHASE_01.md section 4.1; docs/TECHNICAL_PLAN.md TD-036), run headless on the real shell: one
## recorded script is played in the race screen by tick, judged, and written as one log line.
## The test advances the driver itself, with frames of as many ticks as one frame may step, so
## that a whole race costs a fraction of a second and no wall clock is read.
##
## The rendered half of gate criterion G1 is not claimed here: it is the logged run of
## docs/TESTING_GUIDE.md ("Ten rendered finishes"), which needs a window.

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
## A folder whose name ends with `.tmp` is ignored by the repository; the suite removes it.
const WORK_FOLDER: String = "res://tests/app/work.tmp"
const LOG_PATH: String = "res://tests/app/work.tmp/runs.jsonl"
## What the headless ten-finish tool of task `01-race-simulation` gave for `clean_01`, per tick
## rate: tests/race/test_recorded_scripts.gd pins the same hashes; the finish tick at 60 Hz is
## the one of development/autonomy/evidence/01-race-simulation/finish_runs.jsonl. Re-pinned with
## that suite by task 02-flow-meter-boost (the FLOW fields of the state, TD-047; before:
## 60 "23abd347a94d1d27", 120 "4dc96471fd73d8bd") and by task 02-perfect-dodge-slide (the skill
## attempts of the state, TD-048; before: 60 "1ce34dc4c04bd447", 120 "7dcd4ab95a033868") and by
## task 02-powerstep-chain (the Powerstep state, snapshot version 4, TD-049; before: 60
## "0f51264bfd356718", 120 "2e31baba63749bca") and by task 02-trick-landing (the launch of the
## racer, snapshot version 5, TD-050; before: 60 "4e4a315fb6b0fe1f", 120 "1eeab2c978ad15c5")
## and by task 03-route-graph (the mapped progress of the racer, snapshot version 6, TD-057;
## before: 60 "5bf99f830121033b", 120 "5cfbcbd39b287b6d") and by task 03-rail-grinding (the
## grind of the racer, snapshot version 7, TD-058; before: 60 "5c7db2970edf610a", 120
## "7b22b01bfb47f886"); the finish tick stayed.
const HEADLESS_FINAL_HASH: Dictionary[int, String] = {
	60: "685b725b88fe0df4", 120: "13bd713002bfccac",
}
const HEADLESS_FINISH_TICK: Dictionary[int, int] = {60: 3794}
const RENDERED_KEYS: PackedStringArray = [
	"race_index", "frames", "ticks", "max_ticks_in_frame", "max_ticks_frame_end_tick",
	"dropped_ticks", "frames_drawn", "nodes_at_start", "nodes_at_end", "viewport", "time_scale",
	"display", "driver", "wall_seconds", "audio_driver", "audio_cues", "fork_ticks",
]
## Task 03-route-visuals-camera: the two G1 runs of the Phase 03 course (`--course=phase03`) at the
## tick rate of the data: finish tick, fraction, hash at the finish and digest of every hash sample,
## the pins of tests/track_generation/test_route_runs.gd (`PINS[60]`, task 03-route-runs), and the
## routes that each takes. Both scripts play whole races in the shell: a test of the long run
## (docs/TESTING_GUIDE.md section 5 rule 5). In the default run test_route_runs.gd plays the same
## scripts against the same pins, and `test_the_set_up_of_a_script_is_the_one_of_the_headless_runs`
## shows that the shell sets their races up as the headless runs do.
const PHASE03_PINS: Dictionary[String, Array] = {
	"route_safe": [3594, 0.5373123040162597, "2065c226dd4e67a6", "3e1bee605094b788"],
	"route_technical": [3386, 0.3637355731591779, "7b220ce95c8d8d35", "0d90838da1b35d2a"],
}
const PHASE03_PIN_RATE: int = 60
const LONG_TESTS: PackedStringArray = [
	"test_the_phase03_course_plays_its_two_route_scripts_as_their_headless_runs",
]
const HEADLESS_KEYS: PackedStringArray = [
	"script", "course", "seed", "tick_rate", "base_speed_mps", "start_tick", "finish_tick",
	"finish_fraction", "race_seconds", "checkpoints", "hits", "falls", "recoveries",
	"stalled_ticks", "overlap_ticks", "engine_errors", "hash_samples", "final_hash",
	"samples_hash", "hashes_equal", "problems", "clean",
]

var _shell: GameManager = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	if _shell != null:
		_shell.free()
		_shell = null
	_remove_work_folder()


func test_one_scripted_race_is_clean_and_equals_the_headless_run_of_its_script() -> void:
	if not _start_shell(["--script-runs=1", "--out=" + LOG_PATH]):
		return
	var runs: ScriptedRaceRuns = _shell.get_scripted_runs()
	var screen: RaceScreen = _shell.get_race_screen()
	if not check(runs != null and screen != null, "the shell runs the scripted mode"):
		return
	check(not screen.offer_restart, "the scripted mode offers no restart button")
	check_eq(runs.get_race_index(), 0, "races before the first frame")
	var config: SimulationConfig = screen.get_simulation_config()
	var driver: SimulationDriver = screen.get_driver()
	driver.auto_advance = false
	var frame_seconds: float = float(config.max_ticks_per_frame) * config.tick_seconds()
	var frame_limit: int = config.seconds_to_ticks(200.0)
	var frames: int = 0
	while not _shell.is_finished() and frames < frame_limit:
		# One rendered frame: the driver, the screen, then the runs (the order of the tree).
		driver.advance(frame_seconds)
		screen.refresh_view()
		runs.step_frame()
		frames += 1
	if not check(_shell.is_finished(), "the runs are over after %d frames" % frames):
		return
	check(runs.is_finished(), "the runs say that they are over")
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("RACE_RUNS_SUMMARY races=1 clean=1 not_clean=0 tick_rate=%d "
			% config.ticks_per_second), "report line: %s" % _report_line)
	check_contains(_report_line, " node_growth=0 ", "report line")
	check_contains(_report_line, " dropped_ticks=0 ", "report line")
	check_contains(_report_line, " time_scale=1.0 ", "report line")
	check(_report_line.ends_with(" out=%s" % LOG_PATH), "end of the report line")
	check_eq(runs.get_race_index(), 1, "races started")
	if not check_eq(runs.get_lines().size(), 1, "log lines"):
		return
	var line: Dictionary = runs.get_lines()[0]
	for key: String in HEADLESS_KEYS:
		check(line.has(key), "the line has the key %s of the headless log" % key)
	for key: String in RENDERED_KEYS:
		check(line.has(key), "the line has the key %s of the rendered run" % key)
	check_eq(line.size(), HEADLESS_KEYS.size() + RENDERED_KEYS.size(), "keys of the line")
	check_eq(line["script"], "clean_01", "script")
	check_eq(line["course"], "greybox_01", "course")
	check_eq(line["clean"], true, "clean; problems: %s" % str(line["problems"]))
	check_eq(line["problems"], [], "problems")
	check_eq(line["hashes_equal"], true, "the second run gives the same state hashes")
	check_eq(line["engine_errors"], 0, "engine errors")
	check_eq(line["hits"] + line["falls"] + line["recoveries"], 0, "hits, falls and recoveries")
	check_eq(line["tick_rate"], config.ticks_per_second, "tick rate")
	check_eq(line["start_tick"], config.seconds_to_ticks(screen.get_course().countdown_seconds),
			"start tick")
	var rate: int = config.ticks_per_second
	if HEADLESS_FINAL_HASH.has(rate):
		check_eq(line["final_hash"], HEADLESS_FINAL_HASH[rate], "final hash at %d Hz" % rate)
	if HEADLESS_FINISH_TICK.has(rate):
		check_eq(line["finish_tick"], HEADLESS_FINISH_TICK[rate], "finish tick at %d Hz" % rate)
	var finish_tick: int = line["finish_tick"]
	var start_tick: int = line["start_tick"]
	var fraction: float = line["finish_fraction"]
	check(fraction >= 0.0 and fraction < 1.0, "finish fraction %s" % fraction)
	check_near(line["race_seconds"], (float(finish_tick - start_tick) + fraction)
			* config.tick_seconds(), 0.000000001, "race time from tick and fraction")
	check_eq(line["race_index"], 1, "race index")
	check_eq(line["ticks"], finish_tick + 1, "ticks stepped: the finish tick is the last one")
	var ticks: int = line["ticks"]
	check_eq(line["frames"], ceili(float(ticks) / float(config.max_ticks_per_frame)),
			"frames that advanced the race")
	check_eq(line["max_ticks_in_frame"], config.max_ticks_per_frame, "most ticks in one frame")
	check_eq(line["max_ticks_frame_end_tick"], config.max_ticks_per_frame,
			"ticks stepped when the first frame with the most ticks was over")
	check_eq(line["dropped_ticks"], 0, "dropped ticks")
	check_eq(line["nodes_at_end"], line["nodes_at_start"], "nodes at the end of the race")
	check_eq(line["time_scale"], 1.0, "time scale")
	check_eq(line["display"], DisplayServer.get_name(), "display server")
	# Task 02-flow-audio-cues: the race ran with the audio of the screen; the clean scripts press
	# neither E nor Shift, earn no FLOW and are hit by nothing, so no cue began.
	check_eq(line["audio_driver"], AudioServer.get_driver_name(), "audio driver")
	check_eq(line["audio_cues"], 0, "feedback cues of a clean script")
	check_eq(line["fork_ticks"], 0, "a course of one route has no fork tick")
	# The file holds the same line.
	var text: String = FileAccess.get_file_as_string(LOG_PATH).strip_edges()
	check_eq(text.count("\n"), 0, "the log file holds one line")
	var parsed: Variant = JSON.parse_string(text)
	if check(typeof(parsed) == TYPE_DICTIONARY, "the line of the file is a JSON object"):
		var from_file: Dictionary = parsed
		check_eq(from_file.get("final_hash"), line["final_hash"], "final hash in the file")
		check_eq(from_file.get("samples_hash"), line["samples_hash"], "samples hash in the file")
		check_eq(from_file.get("clean"), true, "clean in the file")
		check_eq(from_file.size(), line.size(), "keys of the line in the file")


func test_the_set_up_of_a_script_is_the_one_of_the_headless_runs() -> void:
	if not _start_shell([]):
		return
	var context: AppContext = _shell.get_context()
	var speed_before: float = context.movement_config.base_speed_mps
	for number: int in range(1, ScriptedRaceRuns.MAX_RUNS + 1):
		var script_name: String = ScriptedRaceRuns.script_name_of(number)
		check_eq(script_name, "clean_%02d" % number, "name of script %d" % number)
		var path: String = ScriptedRaceRuns.SCRIPT_FOLDER + script_name + ".tres"
		var recording: RaceInputScript = load(path) as RaceInputScript
		if not check_not_null(recording, "%s loads" % path):
			continue
		var race_setup: RaceSetup = ScriptedRaceRuns.setup_for(recording, context)
		check_eq(race_setup.match_id, 1, "%s: match id" % script_name)
		check_eq(race_setup.race_id, 1, "%s: race id" % script_name)
		check_eq(race_setup.race_seed, recording.race_seed, "%s: seed" % script_name)
		check_eq(race_setup.racer_slots, PackedInt32Array([recording.slot]),
				"%s: the slot of the script alone" % script_name)
		check(race_setup.config == context.simulation_config, "%s: tick settings" % script_name)
		check(race_setup.course == context.course, "%s: course" % script_name)
		check(race_setup.movement != context.movement_config,
				"%s: the tunables of the context are copied, not changed" % script_name)
		check_eq(race_setup.movement.base_speed_mps, recording.recorded_speed_mps,
				"%s: recorded base speed" % script_name)
	check_eq(context.movement_config.base_speed_mps, speed_before, "base speed of the context")
	# The scripts of each course, in the order of their races (task 03-route-visuals-camera): the
	# ten clean scripts of the greybox course, and the two G1 runs of the Phase 03 course, recorded
	# on that course with the seed, the slot and the base speed that its set-up takes.
	var greybox: PackedStringArray = ScriptedRaceRuns.script_paths(GameManager.COURSE_GREYBOX)
	check_eq(greybox.size(), ScriptedRaceRuns.MAX_RUNS, "scripts of the greybox course")
	for number: int in greybox.size():
		check_eq(greybox[number], ScriptedRaceRuns.SCRIPT_FOLDER
				+ ScriptedRaceRuns.script_name_of(number + 1) + ".tres",
				"greybox script %d" % number)
	check_eq(ScriptedRaceRuns.script_paths(""), greybox, "a context without a name: the greybox")
	var phase03: PackedStringArray = ScriptedRaceRuns.script_paths(GameManager.COURSE_PHASE03)
	check_eq(phase03, PackedStringArray([
		"res://resources/maps/phase03_scripts/route_safe.tres",
		"res://resources/maps/phase03_scripts/route_technical.tres",
	]), "scripts of the Phase 03 course")
	check_eq(ScriptedRaceRuns.run_limit(GameManager.COURSE_PHASE03), 2, "races on Phase 03")
	check_eq(ScriptedRaceRuns.run_limit(GameManager.COURSE_GREYBOX), 10, "races on the greybox")
	for path: String in phase03:
		var recording: RaceInputScript = load(path) as RaceInputScript
		if not check_not_null(recording, "%s loads" % path):
			continue
		check_eq(recording.course_id, &"metro_phase03",
				"%s: recorded on the Phase 03 course" % path)
		check_eq(recording.problems(), PackedStringArray(), "%s: problems" % path)
		var race_setup: RaceSetup = ScriptedRaceRuns.setup_for(recording, context)
		check_eq(race_setup.race_seed, recording.race_seed, "%s: seed" % path)
		check_eq(race_setup.racer_slots, PackedInt32Array([recording.slot]), "%s: slot" % path)
		check_eq(race_setup.movement.base_speed_mps, recording.recorded_speed_mps,
				"%s: recorded base speed" % path)


## The rendered runs of the Phase 03 course, played headless on the real shell with
## `--course=phase03` (see `PHASE03_PINS`): both races are clean on the route graph and replay to
## the finishes and hashes of the headless G1 runs; the technical run forks twice.
func test_the_phase03_course_plays_its_two_route_scripts_as_their_headless_runs() -> void:
	if not _start_shell(["--course=phase03", "--script-runs=2", "--out=" + LOG_PATH]):
		return
	var runs: ScriptedRaceRuns = _shell.get_scripted_runs()
	var screen: RaceScreen = _shell.get_race_screen()
	if not check(runs != null and screen != null, "the shell runs the scripted mode"):
		return
	var config: SimulationConfig = screen.get_simulation_config()
	var driver: SimulationDriver = screen.get_driver()
	driver.auto_advance = false
	var frame_seconds: float = float(config.max_ticks_per_frame) * config.tick_seconds()
	var frame_limit: int = config.seconds_to_ticks(400.0)
	var frames: int = 0
	while not _shell.is_finished() and frames < frame_limit:
		driver.advance(frame_seconds)
		screen.refresh_view()
		runs.step_frame()
		frames += 1
	if not check(_shell.is_finished(), "the runs are over after %d frames" % frames):
		return
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("RACE_RUNS_SUMMARY races=2 clean=2 not_clean=0 "),
			"report line: %s" % _report_line)
	check_contains(_report_line, " node_growth=0 ", "report line")
	if not check_eq(runs.get_lines().size(), 2, "log lines"):
		return
	var forks: Dictionary[String, int] = {"route_safe": 0, "route_technical": 2}
	for index: int in 2:
		var line: Dictionary = runs.get_lines()[index]
		var script_name: String = ScriptedRaceRuns.PHASE03_SCRIPTS[index]
		check_eq(line["script"], script_name, "script of race %d" % (index + 1))
		check_eq(line["course"], "metro_phase03", "%s: course" % script_name)
		check_eq(line["clean"], true, "%s: clean; problems: %s" % [script_name, line["problems"]])
		check_eq(line["hashes_equal"], true,
				"%s: the second run gives the same hashes" % script_name)
		check_eq(line["fork_ticks"], forks[script_name], "%s: fork ticks" % script_name)
		check_eq(line["stalled_ticks"], forks[script_name],
				"%s: the checker counts the fork ticks alone" % script_name)
		if config.ticks_per_second != PHASE03_PIN_RATE:
			continue
		var pin: Array = PHASE03_PINS[script_name]
		check_eq(line["finish_tick"], pin[0], "%s: finish tick" % script_name)
		check_eq(line["finish_fraction"], pin[1], "%s: finish fraction" % script_name)
		check_eq(line["final_hash"], pin[2], "%s: hash at the finish" % script_name)
		check_eq(line["samples_hash"], pin[3], "%s: digest of the hash samples" % script_name)


func test_runs_that_cannot_start_say_why() -> void:
	if not _start_shell([]):
		return
	var screen: RaceScreen = _shell.get_race_screen()
	var context: AppContext = _shell.get_context()
	var runs: ScriptedRaceRuns = ScriptedRaceRuns.new()
	runs.quiet = true
	# In the tree, so that the node lets go of its file and its logger when it is freed.
	_shell.add_child(runs)
	check_eq(runs.start(null, context, 1, LOG_PATH), "the race screen is not ready", "no screen")
	check_eq(runs.start(screen, null, 1, LOG_PATH), "the race screen is not ready", "no context")
	check_eq(runs.start(screen, context, 0, LOG_PATH), "the number of races must be 1 to 10",
			"no race")
	check_eq(runs.start(screen, context, ScriptedRaceRuns.MAX_RUNS + 1, LOG_PATH),
			"the number of races must be 1 to 10", "more races than scripts")
	check(not FileAccess.file_exists(LOG_PATH), "a refused start writes no file")
	check(not runs.is_finished(), "runs that never started are not finished")
	runs.step_frame()
	check_eq(runs.get_race_index(), 0, "a frame of runs that never started starts no race")
	check_eq(runs.start(screen, context, 1, LOG_PATH), "", "a start that is accepted")
	check_eq(runs.start(screen, context, 1, LOG_PATH), "the scripted runs were started before",
			"a second start")
	runs.free()


func test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal() -> void:
	# "The engine logs no error" of a clean finish rests on this log (plan section 4.1).
	var error_log: EngineErrorLog = EngineErrorLog.new()
	OS.add_logger(error_log)
	check_eq(error_log.drain_errors(), PackedStringArray(), "nothing was logged yet")
	push_error("probe error of the error log test")
	OS.remove_logger(error_log)
	var seen_by_harness: PackedStringArray = take_engine_errors()
	check_eq(seen_by_harness.size(), 1, "the harness saw the probe error and nothing else")
	var errors: PackedStringArray = error_log.drain_errors()
	if check_eq(errors.size(), 1, "errors that the log collected"):
		check_contains(errors[0], "probe error of the error log test", "the text of the error")
	check_eq(error_log.drain_errors(), PackedStringArray(), "a drained error is forgotten")
	push_error("probe error after the log was removed")
	take_engine_errors()
	check_eq(error_log.drain_errors(), PackedStringArray(), "a removed log collects nothing")


func _start_shell(arguments: PackedStringArray) -> bool:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	if not check_not_null(scene, "%s loads as a PackedScene" % SHELL_SCENE_PATH):
		return false
	_shell = scene.instantiate() as GameManager
	_shell.user_args = UserArgs.new(arguments)
	_shell.embedded = true
	_shell.debug_build_check = func() -> bool: return false
	_shell.run_finished.connect(_on_run_finished)
	scene_tree().root.add_child(_shell)
	return not _shell.is_finished() or check(false, "the shell was refused: %s" % _report_line)


func _remove_work_folder() -> void:
	if not DirAccess.dir_exists_absolute(WORK_FOLDER):
		return
	for file: String in DirAccess.get_files_at(WORK_FOLDER):
		DirAccess.remove_absolute(WORK_FOLDER.path_join(file))
	DirAccess.remove_absolute(WORK_FOLDER)


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
