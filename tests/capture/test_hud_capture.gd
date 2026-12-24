extends "res://tests/harness/suite.gd"
## The capture fixture of the race HUD (scenes/capture/hud_capture.tscn with
## scripts/capture/hud_capture.gd; task 01-hud-shell; docs/VISUAL_REFERENCE_MAP.md section 4),
## embedded in the headless test run with two of its shots, to stay cheap: the countdown of a
## race of four and a race of two at 10 s. It drives the real race screen with rivals on
## recorded scripts and checks that the HUD shows the state of each planned tick. A headless
## run draws nothing, so no image is written and none is claimed here: the images are made by
## the logged commands of the evidence of task 01-hud-shell.

const CAPTURE_SCENE_PATH: String = "res://scenes/capture/hud_capture.tscn"
const CAPTURE_SCRIPT_PATH: String = "res://scripts/capture/hud_capture.gd"
const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const OUT_DIR: String = "res://tests/capture/never_written_hud.tmp"
const CMP_DIR: String = "res://tests/capture/never_written_hud_cmp.tmp"
const PAGE_02_PATH: String = ("res://Fourward_Development_Pack_V5_3/references/approved_pitch/"
		+ "page-02.png")
## Every state that the task asks for (01-hud-shell: one, two and four racers, before and
## after a rank swap, a long name, countdown 3 and GO, a hit or a recovery, the finish).
const WANTED_STATES: PackedStringArray = [
	"countdown-3", "go", "one-racer", "two-racers", "four-racers-before-swap",
	"four-racers-after-swap", "long-name", "recovery-major", "finish",
]

var _fixture: Node = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func get_timeout_msec() -> int:
	return 20000


func tear_down() -> void:
	if _fixture != null:
		_fixture.free()
		_fixture = null


func test_two_shots_show_the_state_of_their_tick_on_the_real_screen() -> void:
	if DisplayServer.get_name() != "headless":
		skip("needs a headless run: a rendered run would wait on frames and write images")
		return
	if not _start_fixture(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR,
			"--shots=two-racers,countdown-3"]):
		return
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("HUD_CAPTURE_RESULT shots=2 comparisons=0 saved=0 of=2"
			+ " failed_checks=0 "), "report line: %s" % _report_line)
	check_contains(_report_line, " display=headless ", "report line")
	check_contains(_report_line, " commit=unknown ", "report line")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a headless run writes no image folder")
	check(not DirAccess.dir_exists_absolute(CMP_DIR), "a headless run writes no comparison")
	var shell: GameManager = _fixture.call(&"get_shell")
	var screen: RaceScreen = _fixture.call(&"get_race_screen")
	if not check(shell != null and screen != null, "the fixture built shell and screen"):
		return
	check_eq(shell.scene_file_path, SHELL_SCENE_PATH, "scene of the shell")
	check(screen == shell.get_race_screen(), "the screen is the one of the shell")
	check(screen.get_hud() != null and screen.get_hud().is_inside_tree(), "the HUD of the screen")
	check(not screen.get_driver().auto_advance, "the fixture advances the race itself")
	var records: Array[Dictionary] = _fixture.call(&"get_records")
	if not check_eq(records.size(), 2, "shots that were measured"):
		return
	var config: SimulationConfig = screen.get_simulation_config()
	var countdown: Dictionary = records[0] if records[0]["state"] == "countdown-3" else records[1]
	var duo: Dictionary = records[1] if records[0]["state"] == "countdown-3" else records[0]
	for record: Dictionary in records:
		check(record["check"], "%s: %s" % [record["state"], "; ".join(record["problems"])])
		check_eq(str(record["file"]), "skipped-headless", "file of %s" % record["state"])
		check_eq(str(record["race"]), "RACE 1", "race label of %s" % record["state"])
	# The race of four: ECHO (slot 3) is shown; before the start the ranking is by slot.
	check_eq(int(countdown["tick"]), 0, "the countdown 3 is the first state of the race")
	check_eq(str(countdown["countdown"]), "3", "countdown text")
	check_eq(int(countdown["racers"]), 4, "racers of the race of four")
	check_eq(int(countdown["slot"]), 3, "the local racer of the race of four")
	check_eq(str(countdown["rank"]), "4TH / 4", "rank before the start")
	check_eq(countdown["rows"], PackedInt32Array([0, 1, 2, 3]), "rows before the start")
	check_eq(str(countdown["time"]), "00:00.000", "time before the start")
	check_eq(str(countdown["speed"]), "000", "speed before the start")
	check_eq(str(countdown["end"]), "", "no end panel")
	# The race of two at 10 s: VEX (slot 1) behind BLAZE (slot 0), both at the base speed.
	check_eq(int(duo["race_tick"]), config.seconds_to_ticks(10.0), "the race of two at 10 s")
	check_eq(int(duo["racers"]), 2, "racers of the race of two")
	check_eq(str(duo["rank"]), "2ND / 2", "rank in the race of two")
	check_eq(duo["rows"], PackedInt32Array([0, 1]), "rows of the race of two")
	check_eq(str(duo["time"]), "00:10.000", "time at 10 s")
	check_eq(str(duo["speed"]), "043", "12 m/s is 043 KM/H")
	check_eq(str(duo["countdown"]), "", "no countdown in the race")
	check(float(duo["progress"]) > 0.0 and float(duo["progress"]) < 1.0, "progress %.4f"
			% duo["progress"])
	check(int(duo["smallest_font_size"]) >= 18, "smallest text of the HUD on the 1080 canvas: %d"
			% duo["smallest_font_size"])
	# Every shot of the task has a rule that the fixture knows.
	var states: PackedStringArray = PackedStringArray()
	for shot: Dictionary in (load(CAPTURE_SCRIPT_PATH) as GDScript).get_script_constant_map()[
			"SHOTS"]:
		states.append(shot["state"])
	check_eq(states, WANTED_STATES, "the shots of the fixture")


func test_the_live_race_picture_is_found_on_pitch_page_2() -> void:
	var page: Image = Image.load_from_file(ProjectSettings.globalize_path(PAGE_02_PATH))
	if not check(page != null and not page.is_empty(), "%s loads" % PAGE_02_PATH):
		return
	var script: GDScript = load(CAPTURE_SCRIPT_PATH) as GDScript
	var rect: Rect2i = script.call(&"picture_rect", page, Vector2i(520, 360))
	var aspect: float = float(rect.size.x) / float(maxi(1, rect.size.y))
	check(rect.size.x > 600 and Rect2i(Vector2i.ZERO, page.get_size()).encloses(rect),
			"the picture lies on the page: %s" % str(rect))
	check(absf(aspect - 16.0 / 9.0) <= 0.02, "the picture is 16:9: %s, %.4f" % [str(rect), aspect])


func test_wrong_arguments_end_the_fixture_with_exit_code_1() -> void:
	_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR, "--shots=no-such-shot"],
			"unknown shot: no-such-shot")
	_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=C:/captures"],
			"--cmp-dir needs a folder inside the project (res://...), got \"C:/captures\"")
	_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR, "--bogus"],
			"unknown argument: --bogus")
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
	_fixture.connect(&"run_finished", _on_run_finished)
	scene_tree().root.add_child(_fixture)
	return true


func _check_refused(arguments: PackedStringArray, expected_reason: String) -> void:
	var note: String = "arguments %s" % str(arguments)
	if not _start_fixture(arguments):
		return
	check_eq(_finish_count, 1, "%s: run_finished emissions" % note)
	check_eq(_exit_code, 1, "%s: exit code" % note)
	check_eq(_report_line, "HUD_CAPTURE_FAILED %s" % expected_reason, note)


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
