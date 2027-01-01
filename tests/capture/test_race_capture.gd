extends "res://tests/harness/suite.gd"
## The capture fixture of the greybox race (scenes/capture/race_capture.tscn with
## scripts/capture/race_capture.gd; docs/TECHNICAL_PLAN.md TD-014; docs/VISUAL_REFERENCE_MAP.md
## section 4), embedded in the headless test run: it plans its shots, drives the real race
## screen to each of them and checks the state that it would draw. A headless run draws
## nothing, so no image is written and none is claimed here: the images are made by the logged
## command of docs/TESTING_GUIDE.md ("Captures of the greybox race").
##
## The whole headless run of the fixture plays the race of `clean_01` to its end (3795 ticks) on the
## real screen and is a test of the long run (`LONG_TESTS`; docs/TESTING_GUIDE.md section 5; task
## 03-route-visuals-camera moved it, the default run had passed 60 s). The default run still shows
## the statement: tests/app/test_scripted_race_runs.gd plays `clean_01` on the real race screen to a
## clean finish equal to its headless run, tests/race/test_recorded_scripts.gd pins its finish and
## hashes, and this suite checks the refusals of the fixture.

const LONG_TESTS: PackedStringArray = [
	"test_the_fixture_plays_one_script_on_the_real_screen_and_checks_every_shot",
]
const CAPTURE_SCENE_PATH: String = "res://scenes/capture/race_capture.tscn"
const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const OUT_DIR: String = "res://tests/capture/never_written.tmp"
## The states that the task asks for, by the name in the file name.
const WANTED_STATES: PackedStringArray = [
	"countdown", "running", "jump", "slide", "lane-change", "hazard-low-barricade",
	"hazard-overhead-sign", "hazard-full-blocker", "hazard-gap", "hazard-scheduled-blocker",
	"finish", "collision-display",
]
## The ticks of the shots at 60 ticks per second with the script `clean_01`, as the captures of
## development/autonomy/evidence/01-playable-race-loop/CAPTURES.md name them. Fixed ticks: the
## same script gives the same ticks in every run. Another rate has no pinned ticks.
const TICKS_AT_60: Dictionary[String, int] = {
	"g01": 90, "g02": 235, "g06": 334, "g03": 396, "g12": 396, "g07": 434, "g08": 533,
	"g04": 695, "g05": 1056, "g09": 1623, "g10": 2192, "g11": 3795,
}

var _fixture: Node = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	if _fixture != null:
		_fixture.free()
		_fixture = null


func test_the_fixture_plays_one_script_on_the_real_screen_and_checks_every_shot() -> void:
	if DisplayServer.get_name() != "headless":
		skip("needs a headless run: a rendered run would wait on frames and write images")
		return
	if not _start_fixture(["--out-dir=" + OUT_DIR]):
		return
	# A headless fixture saves nothing and so waits on no frame: it is over when it is added.
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("RACE_CAPTURE_RESULT shots=12 saved=0 failed_checks=0 "),
			"report line: %s" % _report_line)
	check_contains(_report_line, " display=headless ", "report line")
	check_contains(_report_line, " script=clean_01 ", "report line")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a headless run writes no image folder")
	# The fixture drives the real shell and the real race screen.
	var shell: GameManager = _fixture.call(&"get_shell")
	var screen: RaceScreen = _fixture.call(&"get_race_screen")
	if not check(shell != null and screen != null, "the fixture built shell and screen"):
		return
	check_eq(shell.scene_file_path, SHELL_SCENE_PATH, "scene of the shell")
	check(screen == shell.get_race_screen(), "the screen is the one of the shell")
	check(not screen.get_driver().auto_advance, "the fixture advances the race itself")
	check_eq(screen.get_driver().get_dropped_ticks(), 0, "dropped ticks")
	check_eq(screen.get_driver().get_max_frame_ticks(), 1, "one tick per step of the fixture")
	check(not screen.get_driver().is_running(), "the race was played to its end")
	var plan: Array[Dictionary] = _fixture.call(&"get_plan")
	if not check_eq(plan.size(), WANTED_STATES.size(), "shots of the plan"):
		return
	var config: SimulationConfig = screen.get_simulation_config()
	var states: PackedStringArray = PackedStringArray()
	var last_tick: int = -1
	for shot: Dictionary in plan:
		var tick: int = shot["tick"]
		states.append(str(shot["state"]))
		check(tick >= 0, "the race of the script shows the state %s" % shot["state"])
		check(tick >= last_tick, "the shots are taken in the order of their ticks")
		last_tick = tick
		if config.ticks_per_second == 60:
			check_eq(tick, TICKS_AT_60.get(str(shot["id"]), -1), "tick of %s (%s) at 60 Hz"
					% [shot["id"], shot["state"]])
	for state: String in WANTED_STATES:
		check(states.has(state), "the plan has a shot of the state %s" % state)
	check_eq(last_tick, screen.get_driver().get_current_state().tick,
			"the last shot is the last state of the race")
	# The rules that find the ticks, tried on states of this race (the same fixture: a second
	# one would play the race of the script twice more).
	var slot: int = screen.get_racer_slot()
	var state: RaceState = RaceState.new()
	state.copy_from(screen.get_driver().get_current_state())
	var finish: Dictionary = {"rule": &"finish"}
	var countdown: Dictionary = {"rule": &"countdown"}
	var jump: Dictionary = {"rule": &"jump"}
	check_eq(_fixture.call(&"matches", finish, state), true, "the last state is the finish")
	check_eq(_fixture.call(&"matches", countdown, state), false, "the finish is no countdown")
	state.phase = RaceState.Phase.COUNTDOWN
	state.tick = state.start_tick - 1
	check_eq(_fixture.call(&"matches", countdown, state), true, "the end of the countdown")
	state.tick = 0
	check_eq(_fixture.call(&"matches", countdown, state), false, "the first tick is too early")
	state.phase = RaceState.Phase.RACING
	state.tick = state.start_tick + 10
	var motion: MotionState = state.racer_of_slot(slot).motion
	motion.mode = MotionState.Mode.AIRBORNE
	motion.vertical_speed = 1.0
	check_eq(_fixture.call(&"matches", jump, state), false, "a racer on the way up")
	motion.vertical_speed = -1.0
	check_eq(_fixture.call(&"matches", jump, state), true, "a racer past the top of a jump")
	motion.mode = MotionState.Mode.GROUNDED
	check_eq(_fixture.call(&"matches", jump, state), false, "a racer on the ground")
	check_eq(_fixture.call(&"matches", {"rule": &"no-such-rule"}, state), false, "an unknown rule")


func test_wrong_arguments_end_the_fixture_with_exit_code_1() -> void:
	_check_refused([], "--out-dir needs a folder inside the project (res://...), got \"\"")
	_check_refused(["--out-dir=C:/captures"],
			"--out-dir needs a folder inside the project (res://...), got \"C:/captures\"")
	_check_refused(["--out-dir=res://a/../b"],
			"--out-dir needs a folder inside the project (res://...), got \"res://a/../b\"")
	_check_refused(["--out-dir=" + OUT_DIR, "--script=no_such_script"],
			"--script: no recorded script no_such_script")
	_check_refused(["--out-dir=" + OUT_DIR, "--bogus"], "unknown argument: --bogus")
	_check_refused(["--out-dir=" + OUT_DIR, "stray"], "unexpected argument: stray")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a refused fixture writes no folder")


func _start_fixture(arguments: PackedStringArray) -> bool:
	tear_down()
	_finish_count = 0
	_exit_code = -1
	_report_line = ""
	var scene: PackedScene = load(CAPTURE_SCENE_PATH) as PackedScene
	if not check_not_null(scene, "%s loads as a PackedScene" % CAPTURE_SCENE_PATH):
		return false
	_fixture = scene.instantiate()
	_fixture.set(&"user_args", UserArgs.new(arguments))
	_fixture.set(&"embedded", true)
	if not check(_fixture.has_signal(&"run_finished"), "the fixture has the signal run_finished"):
		return false
	_fixture.connect(&"run_finished", _on_run_finished)
	scene_tree().root.add_child(_fixture)
	return true


func _check_refused(arguments: PackedStringArray, expected_reason: String) -> void:
	var note: String = "arguments %s" % str(arguments)
	if not _start_fixture(arguments):
		return
	check_eq(_finish_count, 1, "%s: run_finished emissions" % note)
	check_eq(_exit_code, 1, "%s: exit code" % note)
	check_eq(_report_line, "RACE_CAPTURE_FAILED %s" % expected_reason, note)
	check_eq(_fixture.call(&"is_finished"), true, "%s: the fixture is finished" % note)


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
