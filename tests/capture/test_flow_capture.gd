extends "res://tests/harness/suite.gd"
## The capture fixture of the FLOW feedback (scenes/capture/flow_capture.tscn with
## scripts/capture/flow_capture.gd; task 02-flow-hud-feedback; docs/VISUAL_REFERENCE_MAP.md
## sections 3.3 and 4). The default run checks what is cheap: the shots cover every state that the
## task asks for (C05, C06, C07, each callout, reduced effects on and off), every sheet compares a
## shot with one of the approved pictures, every catalogue id has its known differences, and wrong
## arguments end the fixture with exit code 1. The whole headless run of the fixture (five races,
## the longest to race second 50) is a test of the long run (`LONG_TESTS`; docs/TESTING_GUIDE.md
## section 5). A headless run draws nothing, so no image is written and none is claimed here: the
## images are made by the logged commands of the evidence of task 02-flow-hud-feedback.

const FlowCapture := preload("res://scripts/capture/flow_capture.gd")

const CAPTURE_SCENE_PATH: String = "res://scenes/capture/flow_capture.tscn"
const OUT_DIR: String = "res://tests/capture/never_written_flow.tmp"
const CMP_DIR: String = "res://tests/capture/never_written_flow_cmp.tmp"
const LONG_TESTS: PackedStringArray = ["test_the_whole_fixture_shows_every_state_headless"]
## The states of the task: C05 (empty, below 40, READY, a running boost), each callout, C06 (the
## tiers 1 and 2 and the Gold Step), C07 (Overdrive ready and running), reduced effects on and off.
const WANTED_STATES: PackedStringArray = [
	"flow-empty", "flow-below-40", "flow-ready", "boost-active", "callout-perfect-dodge",
	"callout-perfect-slide", "callout-trick", "callout-clean-landing", "powerstep-tier-1",
	"powerstep-tier-2", "gold-step", "gold-step-reduced", "overdrive-ready", "overdrive-active",
	"overdrive-active-reduced",
]
## The approved pictures of the live race (VISUAL_REFERENCE_MAP section 2): 17_live_race.png
## and the pitch pages 2, 6 and 7.
const WANTED_REFERENCES: PackedStringArray = ["17_live_race.png", "page-02.png", "page-06.png",
		"page-07.png"]
## How long the long test waits for the end of the fixture.
const LONG_WAIT_MSEC: int = 240000
## How many frames a refused fixture may take to end.
const REFUSAL_FRAMES: int = 10

var _fixture: Node = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func get_timeout_msec() -> int:
	return LONG_WAIT_MSEC + 10000


func tear_down() -> void:
	if _fixture != null:
		_fixture.free()
		_fixture = null


func test_the_shots_cover_every_state_of_the_task() -> void:
	var states: PackedStringArray = PackedStringArray()
	var kinds: Dictionary[int, bool] = {}
	var catalogues: Dictionary[String, bool] = {}
	for shot: Dictionary in FlowCapture.FLOW_SHOTS:
		check(not states.has(shot["state"]), "one shot of %s" % shot["state"])
		states.append(shot["state"])
		catalogues[shot["catalogue"]] = true
		if shot.has("kind"):
			kinds[int(shot["kind"])] = true
	for state: String in WANTED_STATES:
		check(states.has(state), "a shot of %s" % state)
	# The callouts of the confirmed skill events; the Gold Step callout comes with the charge of 3.
	for kind: int in [HudCalloutModel.Kind.PERFECT_DODGE, HudCalloutModel.Kind.PERFECT_SLIDE,
			HudCalloutModel.Kind.TRICK, HudCalloutModel.Kind.CLEAN_LANDING]:
		check(kinds.has(kind), "a callout shot of kind %d" % kind)
	check(catalogues.size() == 3 and catalogues.has("c05") and catalogues.has("c06")
			and catalogues.has("c07"), "catalogue ids of the shots: %s" % str(catalogues.keys()))
	var references: PackedStringArray = PackedStringArray()
	for comparison: Dictionary in FlowCapture.FLOW_COMPARISONS:
		references.append(comparison["file"])
		check(states.has(comparison["state"]), "the sheet of %s compares a shot"
				% comparison["file"])
	for file: String in WANTED_REFERENCES:
		check(references.has(file), "a sheet beside %s" % file)
	for catalogue: String in ["c05", "c06", "c07"]:
		var lines: PackedStringArray = FlowCapture.differences_of(catalogue)
		for common: String in FlowCapture.COMMON_DIFFERENCES:
			check(lines.has(common), "%s lists: %s" % [catalogue, common])
		check(lines.size() > FlowCapture.COMMON_DIFFERENCES.size(),
				"%s has differences of its own" % catalogue)


func test_wrong_arguments_end_the_fixture_with_exit_code_1() -> void:
	await _check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR, "--shots=no-such-shot"],
			"unknown shot: no-such-shot")
	await _check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR, "--bogus"],
			"unknown argument: --bogus")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a refused fixture writes no folder")


## The long run: the whole fixture, headless, plans and plays its five races and checks every
## shot on the real race screen (the FLOW panel, the callouts, the effects and their caps, the
## layout and the reduced effects).
func test_the_whole_fixture_shows_every_state_headless() -> void:
	if DisplayServer.get_name() != "headless":
		skip("needs a headless run: a rendered run would wait on frames and write images")
		return
	if not _start_fixture(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR]):
		return
	var deadline: int = Time.get_ticks_msec() + LONG_WAIT_MSEC
	while _finish_count == 0 and Time.get_ticks_msec() < deadline:
		await wait_frames(1)
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("FLOW_CAPTURE_RESULT shots=15 comparisons=6 saved=0 of=21"
			+ " failed_checks=0 "), "report line: %s" % _report_line)
	check_contains(_report_line, " display=headless ", "report line")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a headless run writes no image folder")
	check(not DirAccess.dir_exists_absolute(CMP_DIR), "a headless run writes no comparison")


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
	var frames: int = 0
	while _finish_count == 0 and frames < REFUSAL_FRAMES:
		await wait_frames(1)
		frames += 1
	check_eq(_finish_count, 1, "%s: run_finished emissions" % note)
	check_eq(_exit_code, 1, "%s: exit code" % note)
	check_eq(_report_line, "%s %s" % [FlowCapture.FLOW_FAILED, expected_reason], note)


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
