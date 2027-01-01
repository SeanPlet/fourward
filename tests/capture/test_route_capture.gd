extends "res://tests/harness/suite.gd"
## The capture fixture of the Phase 03 course (scenes/capture/route_capture.tscn with
## scripts/capture/route_capture.gd; task 03-route-visuals-camera; docs/VISUAL_REFERENCE_MAP.md
## section 4), embedded in the headless test run: it builds the real shell with `--course=phase03`,
## plans its shots on the committed scripts of task 03-route-runs and on the placement before the
## standing major blocker, drives the real race screen to each of them and checks the state that it
## would draw. A headless run draws nothing, so no image is written and none is claimed here: the
## images are made by the logged commands of development/autonomy/evidence/03-route-visuals-camera/.
##
## The headless run plays three races on the real screen (about 6000 ticks) and is a test of the
## long run (`LONG_TESTS`; docs/TESTING_GUIDE.md section 5): the default run has less than one
## second of room (KI-066). The default run checks the refusals of the fixture, which build no
## shell.

const LONG_TESTS: PackedStringArray = [
	"test_the_fixture_plays_the_phase03_races_on_the_real_screen_and_checks_every_shot",
]
const CAPTURE_SCENE_PATH: String = "res://scenes/capture/route_capture.tscn"
const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const OUT_DIR: String = "res://tests/capture/never_written.tmp"
## The states that the task asks for, by the name in the file name (the route display of F3 too).
const WANTED_STATES: PackedStringArray = [
	"route-split", "elevated-branch", "rail-grind", "rail-transfer", "drop", "risky-shortcut",
	"route-display", "s-curve", "major-hit", "placement",
]

var _fixture: Node = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	if _fixture != null:
		_fixture.free()
		_fixture = null


func test_the_fixture_plays_the_phase03_races_on_the_real_screen_and_checks_every_shot() -> void:
	if DisplayServer.get_name() != "headless":
		skip("needs a headless run: a rendered run would wait on frames and write images")
		return
	if not _start_fixture(["--out-dir=" + OUT_DIR, "--cmp-dir=" + OUT_DIR]):
		return
	# A headless fixture saves nothing and so waits on no frame: it is over when it is added.
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("ROUTE_CAPTURE_RESULT shots=10 comparisons=2 saved=0 of=12"
			+ " failed_checks=0 "), "report line: %s" % _report_line)
	check_contains(_report_line, " display=headless ", "report line")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a headless run writes no folder")
	var shell: GameManager = _fixture.call(&"get_shell")
	var screen: RaceScreen = _fixture.call(&"get_race_screen")
	if not check(shell != null and screen != null, "the fixture built shell and screen"):
		return
	check_eq(shell.scene_file_path, SHELL_SCENE_PATH, "scene of the shell")
	check_eq(shell.get_context().course_name, ScriptedRaceRuns.PHASE03_COURSE_NAME,
			"the shell plays the Phase 03 course")
	check(not screen.get_driver().auto_advance, "the fixture advances the race itself")
	check_eq(screen.get_driver().get_dropped_ticks(), 0, "dropped ticks")
	var plan: Array[Dictionary] = _fixture.call(&"get_plan")
	var records: Array[Dictionary] = _fixture.call(&"get_records")
	if not check_eq(plan.size(), WANTED_STATES.size(), "shots of the plan"):
		return
	check_eq(records.size(), plan.size(), "a record per shot")
	var states: PackedStringArray = PackedStringArray()
	for record: Dictionary in records:
		states.append(str(record["state"]))
		check(record["check"], "the drawn state of %s %s holds: %s" % [record["id"],
				record["state"], str(record)])
		check_eq(record["file"], "skipped-headless", "%s: no file in a headless run"
				% record["id"])
		# Each shot is taken inside the ticks of its rule, with no hazard box before the racer.
		check_eq(record["hidden_by"], -1, "%s: no hazard hides the racer" % record["id"])
		check(0 <= int(record["first_tick"]) and int(record["first_tick"]) <= int(record["tick"])
				and int(record["tick"]) <= int(record["last_tick"]),
				"%s: the shot lies in the ticks of its rule: %s" % [record["id"], str(record)])
	for state: String in WANTED_STATES:
		check(states.has(state), "the plan has a shot of the state %s" % state)
	# What the shots show, on the routes of the data.
	var by_id: Dictionary[String, Dictionary] = {}
	for record: Dictionary in records:
		by_id[str(record["id"])] = record
	check_eq([by_id["p01"]["route"], by_id["p02"]["route"], by_id["p06"]["route"],
			by_id["p08"]["route"]], [0, 1, 2, 0], "split, elevated branch, shortcut, S-curve")
	check_eq(by_id["p03"]["mode"], MotionState.Mode.GRINDING, "the grind shot is on a rail")
	check(int(by_id["p02"]["route"]) == 1 and float(by_id["p02"]["height"]) == 0.0,
			"the elevated shot stands on the deck")
	check_eq([by_id["p09"]["recovery"], by_id["p10"]["recovery"]],
			[MotionState.Recovery.MAJOR, MotionState.Recovery.NONE], "the hit and the placement")
	check_eq([by_id["p09"]["cuts"], by_id["p10"]["cuts"]], [0, 1],
			"the camera cuts once, on the way to the placement")
	check_eq(by_id["p07"]["collision"], true, "the route display is on in its shot")
	# The rules refuse a state of the countdown.
	var state: RaceState = RaceState.new()
	state.copy_from(screen.get_driver().get_current_state())
	state.phase = RaceState.Phase.COUNTDOWN
	for shot: Dictionary in plan:
		check_eq(_fixture.call(&"shows", shot, state), false, "%s in the countdown" % shot["id"])


func test_wrong_arguments_end_the_fixture_with_exit_code_1() -> void:
	_check_refused([], "--out-dir needs a folder inside the project (res://...), got \"\"")
	_check_refused(["--out-dir=C:/captures"],
			"--out-dir needs a folder inside the project (res://...), got \"C:/captures\"")
	_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=res://a/../b"],
			"--cmp-dir needs a folder inside the project (res://...), got \"res://a/../b\"")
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
	check_eq(_report_line, "ROUTE_CAPTURE_FAILED %s" % expected_reason, note)
	check_eq(_fixture.call(&"is_finished"), true, "%s: the fixture is finished" % note)


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
