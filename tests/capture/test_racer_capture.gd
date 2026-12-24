extends "res://tests/harness/suite.gd"
## The capture fixture of the placeholder racer (scenes/capture/racer_capture.tscn with
## scripts/capture/racer_capture.gd; task 01-placeholder-racer-rig; docs/VISUAL_REFERENCE_MAP.md
## section 4), embedded in the headless test run: it poses the TEMPORARY racer for every studio
## shot, plays the recorded race to the race shot and checks what it would draw. A headless run
## draws nothing, so no image is written and none is claimed here: the images are made by the
## logged command of docs/TESTING_GUIDE.md ("Captures of the placeholder racer").

const CAPTURE_SCENE_PATH: String = "res://scenes/capture/racer_capture.tscn"
const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const OUT_DIR: String = "res://tests/capture/never_written.tmp"
## The shots that the task asks for, by the name in the file name, in the order of their ids.
const WANTED_STATES: PackedStringArray = [
	"front", "side", "rear", "pose-idle", "pose-run", "pose-jump", "pose-fall", "pose-land",
	"pose-slide", "pose-stumble", "pose-crash", "pose-recover", "variants", "race-rear",
]
## The tick of the race shot at 60 ticks per second with the script `clean_01`: one second after
## the start, when the text "GO" goes. Another rate has no pinned tick.
const RACE_TICK_AT_60: int = 240

var _fixture: Node = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	if _fixture != null:
		_fixture.free()
		_fixture = null


func test_the_fixture_poses_every_shot_and_plays_the_race_to_the_rear_view() -> void:
	if DisplayServer.get_name() != "headless":
		skip("needs a headless run: a rendered run would wait on frames and write images")
		return
	if not _start_fixture(["--out-dir=" + OUT_DIR]):
		return
	# A headless fixture saves nothing and so waits on no frame: it is over when it is added.
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("RACER_CAPTURE_RESULT shots=14 saved=0 failed_checks=0 "),
			"report line: %s" % _report_line)
	check_contains(_report_line, " display=headless ", "report line")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a headless run writes no image folder")
	check_eq(_fixture.call(&"get_model_line"), ("RACER_CAPTURE_MODEL"
			+ " scene=res://scenes/characters/placeholder_racer.tscn surfaces=4 triangles=704"
			+ " materials=4(accent,dark,skin,boot) bones=15 skin_binds=15"
			+ " clips=9(crash,fall,idle,jump,land,recover,run,slide,stumble)"),
			"the counts of the model that the studio draws")
	var results: Array[Dictionary] = _fixture.call(&"get_results")
	if not check_eq(results.size(), WANTED_STATES.size(), "shots taken"):
		return
	var clips: Array[StringName] = []
	for index: int in results.size():
		var result: Dictionary = results[index]
		check_eq(result["state"], WANTED_STATES[index], "state of shot %s" % result["id"])
		check_eq(result["id"], "r%02d" % (index + 1), "id of shot %d" % index)
		check(result["ok"], "the checks of %s held: %s" % [result["id"], result["details"]])
		check_eq(result["file"], "skipped-headless", "file of %s" % result["id"])
		if str(result["state"]).begins_with("pose-"):
			clips.append(result["clip"])
	check_eq(clips, RacerClipSelector.CLIP_NAMES,
			"one key pose per clip, in the order of the clips")
	var variants: Dictionary = results[12]
	check_eq(variants["colors"], PackedStringArray(RacerVisual.VARIANT_COLORS),
			"the four variants in their colours, from the left")
	check(variants["shared"], "the four variants share mesh, skin and animation library")
	# The race shot is drawn by the real shell and its race screen with the rigged racer.
	var race: Dictionary = results[13]
	var shell: GameManager = _fixture.call(&"get_shell")
	var screen: RaceScreen = _fixture.call(&"get_race_screen")
	if not check(shell != null and screen != null, "the fixture built shell and screen"):
		return
	check_eq(shell.scene_file_path, SHELL_SCENE_PATH, "scene of the shell")
	check(screen == shell.get_race_screen(), "the screen is the one of the shell")
	check(not screen.get_driver().auto_advance, "the fixture advances the race itself")
	check_eq(screen.get_driver().get_max_frame_ticks(), 1, "one tick per step of the fixture")
	check(screen.get_racer_visual().is_model_shown(), "the race screen draws the rigged racer")
	check_eq(race["clip"], RacerClipSelector.RUN, "the racer runs in the race shot")
	var tick: int = _fixture.call(&"get_race_tick")
	check_eq(race["tick"], tick, "the race shot is drawn at the tick of the first pass")
	if screen.get_simulation_config().ticks_per_second == 60:
		check_eq(tick, RACE_TICK_AT_60, "tick of the race shot at 60 Hz")
	# The rule of the race shot, tried on the state that the screen holds now.
	var state: RaceState = RaceState.new()
	state.copy_from(screen.get_driver().get_previous_state())
	check_eq(_fixture.call(&"matches_race_shot", state), true, "the drawn state is the shot")
	var motion: MotionState = state.racer_of_slot(screen.get_racer_slot()).motion
	motion.mode = MotionState.Mode.AIRBORNE
	check_eq(_fixture.call(&"matches_race_shot", state), false, "a racer in the air")
	motion.mode = MotionState.Mode.GROUNDED
	state.tick = state.start_tick + 1
	check_eq(_fixture.call(&"matches_race_shot", state), false, "while the text GO is shown")


func test_wrong_arguments_end_the_fixture_with_exit_code_1() -> void:
	_check_refused([], "--out-dir needs a folder inside the project (res://...), got \"\"")
	_check_refused(["--out-dir=C:/captures"],
			"--out-dir needs a folder inside the project (res://...), got \"C:/captures\"")
	_check_refused(["--out-dir=res://a/../b"],
			"--out-dir needs a folder inside the project (res://...), got \"res://a/../b\"")
	_check_refused(["--out-dir=" + OUT_DIR, "--log=C:/run.log"],
			"--log needs a file inside the project (res://...), got \"C:/run.log\"")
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
	check_eq(_report_line, "RACER_CAPTURE_FAILED %s" % expected_reason, note)
	check_eq(_fixture.call(&"is_finished"), true, "%s: the fixture is finished" % note)


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
