extends "res://tests/harness/suite.gd"
## The capture fixture of the follow camera (scenes/capture/camera_capture.tscn with
## scripts/capture/camera_capture.gd; docs/TECHNICAL_PLAN.md TD-014 and TD-038;
## docs/VISUAL_REFERENCE_MAP.md section 4), embedded in the headless test run: it plans its
## shots, drives the real race screen with its follow camera to each of them and checks and
## measures what it would draw. A headless run draws nothing, so no image is written and none
## is claimed here: the images are made by the logged commands of docs/TESTING_GUIDE.md
## ("Captures of the follow camera").
##
## The whole headless run of the fixture plays five greybox races on the real screen up to the
## ticks of their shots (`clean_01` twice and the three recovery scripts; the latest shot, k06, at
## tick 2256 of 60 ticks per second) and is a test of the long run (`LONG_TESTS`;
## docs/TESTING_GUIDE.md section 5; task 03-route-visuals-camera moved it, the default run had
## passed 60 s). The default run still shows each camera statement of its shots on the same
## model: tests/camera/test_stable_view.gd (V2 to V5 on the recordings of every move and
## recovery, the one cut at the respawn of a fall), tests/camera/test_follow_camera_model.gd (the
## rest pose, the horizon, the cut rules) and tests/camera/test_camera_avoidance.gd (the camera of
## the real race screen under the gates); this suite checks the refusals of the fixture.

const LONG_TESTS: PackedStringArray = [
	"test_the_fixture_plays_its_races_on_the_real_screen_and_checks_every_frame",
]
const CAPTURE_SCENE_PATH: String = "res://scenes/capture/camera_capture.tscn"
const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const OUT_DIR: String = "res://tests/capture/never_written_camera.tmp"
const CMP_DIR: String = "res://tests/capture/never_written_camera_cmp.tmp"
const FOLDER_PROBLEM: String = "--%s needs a folder inside the project (res://...), got \"%s\""
## Two log paths that the fixture must refuse: one that does not name the project, and one
## that climbs out of a folder. Opened, both would be the file `LOG_NEVER_WRITTEN`.
const LOG_NEVER_WRITTEN: String = "res://tests/capture/never_written_camera.log"
const LOG_NOT_IN_PROJECT: String = "tests/capture/never_written_camera.log"
const LOG_WITH_DOTS: String = "res://tests/capture/../capture/never_written_camera.log"
## The states that the task asks for, by the id of the shot: the four moves, each recovery,
## the jump with the reduced motion flag, and the two contact sheets.
const WANTED_STATES: Dictionary[String, String] = {
	"k01": "running", "k02": "jump-apex", "k03": "slide", "k04": "lane-change",
	"k05": "recovery-minor", "k06": "recovery-major", "k07": "recovery-fall-drop",
	"k08": "recovery-fall-respawn", "k09": "jump-apex-reduced-motion", "k10": "jump",
	"k11": "lane-change", "k12": "recovery-major-hit",
}
## The ticks of the shots at 60 ticks per second, as the captures of
## development/autonomy/evidence/01-follow-camera/CAPTURES.md name them (for a contact sheet
## the tick of its first frame). Fixed ticks: the same script gives the same ticks in every
## run. Another rate has no pinned ticks.
const TICKS_AT_60: Dictionary[String, int] = {
	"k01": 240, "k02": 396, "k03": 695, "k04": 1056, "k05": 403, "k06": 2256, "k07": 1686,
	"k08": 1688, "k09": 396, "k10": 377, "k11": 1051, "k12": 2221,
}
const SINGLE_SHOTS: int = 10
const SHEET_FRAMES: int = 12
const SHEET_STEPS: Dictionary[String, int] = {"k10": 6, "k11": 4}
## Within this distance of its place of rest the camera counts as settled (the value of
## tests/camera/test_stable_view.gd; the plan gives no number).
const SETTLED_M: float = 0.02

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


func test_the_fixture_plays_its_races_on_the_real_screen_and_checks_every_frame() -> void:
	if DisplayServer.get_name() != "headless":
		skip("needs a headless run: a rendered run would wait on frames and write images")
		return
	if not _start_fixture(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR]):
		return
	# A headless fixture saves nothing and so waits on no frame: it is over when it is added.
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("CAMERA_CAPTURE_RESULT shots=10 sheets=2 comparisons=1"
			+ " frames=34 saved=0 of=13 failed_checks=0 "), "report line: %s" % _report_line)
	check_contains(_report_line, " display=headless ", "report line")
	check_contains(_report_line, " commit=unknown ", "report line")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a headless run writes no image folder")
	check(not DirAccess.dir_exists_absolute(CMP_DIR), "a headless run writes no comparison")
	# The fixture drives the real shell and the real race screen with its follow camera.
	var shell: GameManager = _fixture.call(&"get_shell")
	var screen: RaceScreen = _fixture.call(&"get_race_screen")
	if not check(shell != null and screen != null, "the fixture built shell and screen"):
		return
	check_eq(shell.scene_file_path, SHELL_SCENE_PATH, "scene of the shell")
	check(screen == shell.get_race_screen(), "the screen is the one of the shell")
	check(screen.get_camera().current, "the follow camera of the screen is the current one")
	check(not screen.get_driver().auto_advance, "the fixture advances the race itself")
	check_eq(screen.get_driver().get_dropped_ticks(), 0, "dropped ticks")
	check_eq(screen.get_driver().get_max_frame_ticks(), 1, "one tick per step of the fixture")
	_check_plan(screen.get_simulation_config())
	var records: Array[Dictionary] = _fixture.call(&"get_records")
	if not check_eq(records.size(), SINGLE_SHOTS + 2 * SHEET_FRAMES, "frames that were measured"):
		return
	_check_records(records, screen.get_camera().get_config())
	_check_rules(screen)


func test_wrong_arguments_end_the_fixture_with_exit_code_1() -> void:
	_check_refused([], "%s; %s" % [FOLDER_PROBLEM % ["out-dir", ""],
			FOLDER_PROBLEM % ["cmp-dir", ""]])
	_check_refused(["--out-dir=" + OUT_DIR], FOLDER_PROBLEM % ["cmp-dir", ""])
	_check_refused(["--out-dir=C:/captures", "--cmp-dir=" + CMP_DIR],
			FOLDER_PROBLEM % ["out-dir", "C:/captures"])
	_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=res://a/../b"],
			FOLDER_PROBLEM % ["cmp-dir", "res://a/../b"])
	# A log path that is refused is never opened: the reason stays the one of the argument.
	# Both paths would end in this folder if they were opened, so a fixture that did open
	# them would be seen here and would write nowhere else.
	for refused: String in [LOG_NOT_IN_PROJECT, LOG_WITH_DOTS]:
		_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR, "--log=" + refused],
				"--log needs a file inside the project (res://...), got \"%s\"" % refused)
	check(not FileAccess.file_exists(LOG_NEVER_WRITTEN), "a refused log path is never written")
	_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR, "--bogus"],
			"unknown argument: --bogus")
	_check_refused(["--out-dir=" + OUT_DIR, "--cmp-dir=" + CMP_DIR, "stray"],
			"unexpected argument: stray")
	check(not DirAccess.dir_exists_absolute(OUT_DIR), "a refused fixture writes no folder")
	check(not DirAccess.dir_exists_absolute(CMP_DIR), "a refused fixture writes no folder")


## Every shot that the task asks for has a tick, and at 60 Hz the pinned one.
func _check_plan(config: SimulationConfig) -> void:
	var plan: Array[Dictionary] = _fixture.call(&"get_plan")
	if not check_eq(plan.size(), WANTED_STATES.size(), "shots of the plan"):
		return
	for shot: Dictionary in plan:
		var id: String = shot["id"]
		var tick: int = shot["tick"]
		check_eq(str(shot["state"]), WANTED_STATES.get(id, ""), "state of the shot %s" % id)
		check(tick >= 0, "the race of the script shows the state %s" % shot["state"])
		check_eq(int(shot.get("frames", 1)), SHEET_FRAMES if SHEET_STEPS.has(id) else 1,
				"frames of the shot %s" % id)
		if config.ticks_per_second == 60:
			check_eq(tick, TICKS_AT_60.get(id, -1), "tick of %s (%s) at 60 Hz"
					% [id, shot["state"]])


## What the fixture measured on the real nodes of the screen at each frame.
func _check_records(records: Array[Dictionary], config: FollowCameraConfig) -> void:
	var by_id: Dictionary[String, Array] = {}
	var failed: PackedStringArray = PackedStringArray()
	var cut_ids: PackedStringArray = PackedStringArray()
	var horizon: float = ViewProjection.horizon_y(config.pitch_down_degrees,
			config.vertical_fov_degrees)
	var worst_horizon: float = 0.0
	for record: Dictionary in records:
		var id: String = record["id"]
		if not by_id.has(id):
			by_id[id] = []
		by_id[id].append(record)
		if not record["check"]:
			failed.append("%s frame %d" % [id, record["frame"]])
		for cut: int in int(record["cuts"]):
			cut_ids.append(id)
		worst_horizon = maxf(worst_horizon, absf(float(record["horizon_y"]) - horizon))
	check_eq(", ".join(failed), "", "frames whose drawn state is not the planned one")
	check_eq(", ".join(cut_ids), "k08", "the camera cuts once: when the fall puts the racer back")
	check(worst_horizon <= 0.0001, "the horizon lies where pitch and field of view put it"
			+ " (%.4f), in every frame; largest difference %.6f" % [horizon, worst_horizon])
	for id: String in WANTED_STATES:
		if not check_eq(by_id.get(id, []).size(), SHEET_FRAMES if SHEET_STEPS.has(id) else 1,
				"frames of %s" % id):
			return
	var running: Dictionary = by_id["k01"][0]
	var apex: Dictionary = by_id["k02"][0]
	var reduced_apex: Dictionary = by_id["k09"][0]
	var drop: Dictionary = by_id["k07"][0]
	var respawn: Dictionary = by_id["k08"][0]
	# At rest behind a running racer the model stands exactly where its data puts it.
	check_eq(float(running["lift"]), 0.0, "lift of the camera behind a running racer")
	check_eq(float(running["share"]), 1.0, "the collision avoidance holds nothing back")
	check(float(running["feet_y"]) >= 0.55 and float(running["feet_y"]) <= 0.85,
			"the feet of a running racer lie in the lower band (V2): %.3f" % running["feet_y"])
	check_eq(int(by_id["k03"][0]["mode"]), int(MotionState.Mode.SLIDING), "mode in the slide")
	check_eq(int(by_id["k05"][0]["recovery"]), int(MotionState.Recovery.MINOR), "k05")
	check_eq(int(by_id["k06"][0]["recovery"]), int(MotionState.Recovery.MAJOR), "k06")
	check_eq(float(by_id["k06"][0]["speed"]), 0.0, "a racer in a major recovery stands")
	# The major hit is shown twice: in its first tick and in the middle of the wait.
	check_eq(int(by_id["k12"][0]["recovery"]), int(MotionState.Recovery.MAJOR), "k12")
	check(int(by_id["k12"][0]["tick"]) < int(by_id["k06"][0]["tick"]), "k12 comes before k06")
	check_eq(float(by_id["k12"][0]["s"]), float(by_id["k06"][0]["s"]),
			"the racer waits where it crashed")
	# The fall: the last frame before the racer is put back, then the frame after the cut.
	check_eq(int(drop["recovery"]), int(MotionState.Recovery.NONE), "recovery before the cut")
	check_eq(int(drop["mode"]), int(MotionState.Mode.AIRBORNE), "the racer falls in k07")
	check_eq(int(respawn["recovery"]), int(MotionState.Recovery.FALL), "recovery in k08")
	check(float(respawn["s"]) < float(drop["s"]), "the fall puts the racer back along the route")
	check_eq(float(respawn["lift"]), 0.0, "after the cut the camera is at rest: lift")
	var after_cut: Rect2 = respawn["racer"]
	var at_rest: Rect2 = running["racer"]
	check(after_cut.position.distance_to(at_rest.position) <= 0.0005
			and after_cut.end.distance_to(at_rest.end) <= 0.0005, ("after the cut the racer"
			+ " stands in the picture where a running racer stands: %s and %s")
			% [after_cut, at_rest])
	# The jump: the camera follows a part of it; with the reduced motion flag none of it.
	check(float(apex["lift"]) > 0.0, "the camera rises with the jump: %.3f m" % apex["lift"])
	check_eq(bool(reduced_apex["reduced"]), true, "k09 is taken with the reduced motion flag")
	check_eq(float(reduced_apex["lift"]), 0.0, "lift with the reduced motion flag")
	check_eq(int(reduced_apex["tick"]), int(apex["tick"]), "k09 shows the tick of k02")
	check_eq(float(reduced_apex["height"]), float(apex["height"]), "and the same jump")
	check((reduced_apex["racer"] as Rect2).position.y < (apex["racer"] as Rect2).position.y,
			"a camera that stays down shows the racer higher in the picture")
	_check_jump_sheet(by_id["k10"])
	_check_lane_sheet(by_id["k11"], config)


func _check_jump_sheet(frames: Array) -> void:
	var top_height: float = 0.0
	var top_lift: float = 0.0
	for index: int in frames.size():
		var record: Dictionary = frames[index]
		check_eq(int(record["frame"]), index, "frames of the jump sheet are in order")
		check_eq(int(record["tick"]), int(frames[0]["tick"]) + index * SHEET_STEPS["k10"],
				"tick of frame %d of the jump sheet" % index)
		top_height = maxf(top_height, float(record["height"]))
		top_lift = maxf(top_lift, float(record["lift"]))
	var last: Dictionary = frames[frames.size() - 1]
	check_eq(float(frames[0]["height"]), 0.0, "the jump sheet starts on the ground")
	check_eq(float(frames[0]["lift"]), 0.0, "and with the camera at rest")
	check(top_height > 1.0, "the jump sheet shows the racer in the air: %.3f m" % top_height)
	check(top_lift > 0.0 and top_lift <= 0.5 * top_height, ("the camera rises by at most half"
			+ " of the jump (V3): %.3f m of %.3f m") % [top_lift, top_height])
	check_eq(float(last["height"]), 0.0, "the jump sheet ends on the ground")
	check(float(last["lift"]) < float(frames[frames.size() - 2]["lift"]),
			"and with the camera on its way down")


func _check_lane_sheet(frames: Array, config: FollowCameraConfig) -> void:
	var first: Dictionary = frames[0]
	var last: Dictionary = frames[frames.size() - 1]
	var target: float = float(last["lateral"]) * config.lateral_follow_share
	var before: float = absf(float(first["camera_lateral"]) - target)
	var ordered: bool = true
	for index: int in frames.size():
		var record: Dictionary = frames[index]
		check_eq(int(record["tick"]), int(first["tick"]) + index * SHEET_STEPS["k11"],
				"tick of frame %d of the lane change sheet" % index)
		var left: float = absf(float(record["camera_lateral"]) - target)
		ordered = ordered and left <= before + 0.000001
		before = left
	check(not is_equal_approx(float(first["lateral"]), float(last["lateral"])),
			"the lane change sheet shows a lane change")
	check(ordered, "the camera only ever comes nearer to its new place (no overshoot)")
	check(before <= SETTLED_M, "the camera has settled in the last frame, %.2f s after the first:"
			% (float(int(last["race_tick"]) - int(first["race_tick"])) / 60.0)
			+ " %.4f m left" % before)


## The rules that find the ticks, tried on made-up motions (on the same fixture: a second
## one would play every race again).
func _check_rules(screen: RaceScreen) -> void:
	var params: MovementParams = screen.get_simulation().get_params()
	var go_ticks: int = screen.get_simulation_config().seconds_to_ticks(
			screen.get_hud().get_config().go_seconds)
	var motion: MotionState = MotionState.new()
	motion.reset_to_lane(2, 0.0)
	motion.forward_speed = params.base_speed
	var running: Dictionary = {"pass": 0, "rule": &"running"}
	var apex: Dictionary = {"pass": 0, "rule": &"jump-apex"}
	var fall: Dictionary = {"pass": 0, "rule": &"recovery",
			"recovery": MotionState.Recovery.FALL}
	check_eq(_shows(running, motion, go_ticks), true, "running at the base speed")
	check_eq(_shows(running, motion, go_ticks - 1), false, "the text GO is still shown")
	motion.forward_speed = 0.5 * params.base_speed
	check_eq(_shows(running, motion, go_ticks), false, "a racer that still speeds up")
	motion.forward_speed = params.base_speed
	motion.lane_to = 3
	check_eq(_shows(running, motion, go_ticks), false, "a racer that changes lane")
	check_eq(_shows({"pass": 0, "rule": &"changing-lane"}, motion, 0), true, "changing lane")
	check_eq(_shows({"pass": 0, "rule": &"lane-change"}, motion, 0), false, "its first half")
	motion.lane_change_ticks_done = params.lane_change_ticks
	check_eq(_shows({"pass": 0, "rule": &"lane-change"}, motion, 0), true, "its second half")
	motion.mode = MotionState.Mode.AIRBORNE
	motion.vertical_speed = 1.0
	check_eq(_shows(apex, motion, 0), false, "a racer on the way up")
	check_eq(_shows({"pass": 0, "rule": &"airborne"}, motion, 0), true, "a racer in the air")
	motion.vertical_speed = -1.0
	check_eq(_shows(apex, motion, 0), true, "a racer past the top of a jump")
	motion.mode = MotionState.Mode.SLIDING
	motion.slide_ticks_left = params.slide_ticks
	check_eq(_shows({"pass": 0, "rule": &"slide"}, motion, 0), false, "a slide that starts")
	motion.slide_ticks_left = 0
	check_eq(_shows({"pass": 0, "rule": &"slide"}, motion, 0), true, "a slide that is half over")
	check_eq(_shows(fall, motion, 0), false, "no recovery")
	motion.recovery = MotionState.Recovery.FALL
	check_eq(_shows(fall, motion, 0), true, "the recovery of a fall")
	check_eq(_shows({"pass": 0, "rule": &"no-such-rule"}, motion, 0), false, "an unknown rule")


func _shows(shot: Dictionary, motion: MotionState, race_tick: int) -> bool:
	return _fixture.call(&"shows", shot, motion, race_tick)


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
	check_eq(_report_line, "CAMERA_CAPTURE_FAILED %s" % expected_reason, note)
	check_eq(_fixture.call(&"is_finished"), true, "%s: the fixture is finished" % note)


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
