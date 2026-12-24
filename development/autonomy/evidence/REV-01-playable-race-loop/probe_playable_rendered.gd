extends SceneTree
## Reviewer probe (REV-01-playable-race-loop, session 4). The playable race as the project
## starts it without arguments, in a rendered window: boot scene -> application shell -> race
## screen, the driver on the frame time of the engine (auto_advance) and the input sampler as
## the input provider. Three keys are injected the way a device sends them (A: lane left,
## W: jump, later S: slide). It saves three viewport images into the reviewer's evidence
## folder and changes no project file. Run from the repository root:
##   tools/dev/capture res://development/autonomy/evidence/REV-01-playable-race-loop/probe_playable_rendered.gd --resolution 1920x1080
## It prints REV_PROBE lines and quits with exit code 0 only if every press moved the racer
## and every image was saved.

const BOOT_SCENE_PATH: String = "res://scenes/boot/boot.tscn"
const OUT_FOLDER: String = "res://development/autonomy/evidence/REV-01-playable-race-loop/"
const TIME_LIMIT_MSEC: int = 60000
const RUN_UP_TICKS: int = 30
const LANE_WAIT_TICKS: int = 30
const JUMP_WAIT_TICKS: int = 12
const LAND_WAIT_TICKS: int = 90
const SLIDE_WAIT_TICKS: int = 8

var _stage: int = 0
var _frames: int = 0
var _boot: Node = null
var _screen: RaceScreen = null
var _driver: SimulationDriver = null
var _lane_before: int = 0
var _tick_at_press: int = 0
var _countdown_saved: bool = false
var _problems: PackedStringArray = PackedStringArray()


func _process(_delta: float) -> bool:
	_frames += 1
	if Time.get_ticks_msec() > TIME_LIMIT_MSEC:
		print("REV_PROBE_FAILED time limit at stage %d" % _stage)
		quit(1)
		return true
	match _stage:
		0:
			if _frames >= 3:
				_start()
		1:
			var state: RaceState = _driver.get_current_state()
			if not _countdown_saved and state.tick >= state.start_tick / 2:
				_countdown_saved = true
				_save("probe_unscripted_countdown_1920x1080.png", state.tick)
			if state.tick - state.start_tick >= RUN_UP_TICKS:
				_press_lane()
		2:
			if _tick() >= _tick_at_press + LANE_WAIT_TICKS:
				_check_lane_and_press_jump()
		3:
			if _tick() >= _tick_at_press + JUMP_WAIT_TICKS:
				_check_jump()
		4:
			# One frame later: the frame that was drawn shows the racer in the air.
			_save("probe_unscripted_jump_1920x1080.png", _tick())
			_stage = 5
		5:
			if _tick() >= _tick_at_press + LAND_WAIT_TICKS:
				_press_slide()
		6:
			if _tick() >= _tick_at_press + SLIDE_WAIT_TICKS:
				_check_slide()
		7:
			_save("probe_unscripted_slide_1920x1080.png", _tick())
			return _end()
	return false


func _start() -> void:
	var scene: PackedScene = load(BOOT_SCENE_PATH) as PackedScene
	_boot = scene.instantiate()
	root.add_child(_boot)
	var shell: GameManager = _boot.call(&"get_target") as GameManager
	if shell == null or shell.get_race_screen() == null:
		print("REV_PROBE_FAILED the boot scene did not hand over to the race screen")
		quit(1)
		_stage = 9
		return
	_screen = shell.get_race_screen()
	_driver = _screen.get_driver()
	print("REV_PROBE start target=%s auto_advance=%s running=%s display=%s race_context=%s" % [
			_boot.call(&"get_target_name"), _driver.auto_advance, _driver.is_running(),
			DisplayServer.get_name(), shell.get_context().input_contexts.is_race()]
			+ " root=%dx%d time_scale=%s" % [root.size.x, root.size.y, Engine.time_scale])
	_stage = 1


func _press_lane() -> void:
	_lane_before = _motion().lane_to
	_tick_at_press = _tick()
	_inject(KEY_A, true)
	_inject(KEY_A, false)
	_stage = 2


func _check_lane_and_press_jump() -> void:
	var motion: MotionState = _motion()
	print("REV_PROBE lane press_after_tick=%d now_tick=%d lane_before=%d lane_now=%d changing=%s"
			% [_tick_at_press, _tick(), _lane_before, motion.lane_to,
			motion.is_changing_lane()] + " lateral=%.3f mode=%d" % [motion.lateral, motion.mode])
	if motion.lane_to != _lane_before - 1 or motion.is_changing_lane():
		_problems.append("the lane press did not move the racer one lane to the left")
	_tick_at_press = _tick()
	_inject(KEY_W, true)
	_inject(KEY_W, false)
	_stage = 3


func _check_jump() -> void:
	var motion: MotionState = _motion()
	print("REV_PROBE jump press_after_tick=%d now_tick=%d mode=%d airborne=%s height=%.3f" % [
			_tick_at_press, _tick(), motion.mode, motion.mode == MotionState.Mode.AIRBORNE,
			motion.height])
	if motion.mode != MotionState.Mode.AIRBORNE or motion.height <= 0.0:
		_problems.append("the jump press did not start a jump")
	_stage = 4


func _press_slide() -> void:
	var motion: MotionState = _motion()
	print("REV_PROBE before_slide now_tick=%d mode=%d height=%.3f s=%.2f" % [_tick(),
			motion.mode, motion.height, motion.s])
	_tick_at_press = _tick()
	_inject(KEY_S, true)
	_inject(KEY_S, false)
	_stage = 6


func _check_slide() -> void:
	var motion: MotionState = _motion()
	print("REV_PROBE slide press_after_tick=%d now_tick=%d mode=%d sliding=%s low=%s" % [
			_tick_at_press, _tick(), motion.mode, motion.mode == MotionState.Mode.SLIDING,
			motion.low_profile])
	if motion.mode != MotionState.Mode.SLIDING:
		_problems.append("the slide press did not start a slide")
	_stage = 7


func _end() -> bool:
	print("REV_PROBE driver frames=%d ticks=%d max_ticks_in_frame=%d dropped_ticks=%d"
			% [_driver.get_frame_count(), _driver.get_tick_count(), _driver.get_max_frame_ticks(),
			_driver.get_dropped_ticks()] + " probe_frames=%d msec=%d drawn=%d" % [_frames,
			Time.get_ticks_msec(), Engine.get_frames_drawn()])
	print("REV_PROBE_RESULT problems=%d %s" % [_problems.size(), "; ".join(_problems)])
	quit(0 if _problems.is_empty() else 1)
	return true


func _tick() -> int:
	return _driver.get_current_state().tick


func _motion() -> MotionState:
	return _driver.get_current_state().racer_of_slot(_screen.get_racer_slot()).motion


func _save(file_name: String, tick: int) -> void:
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty():
		_problems.append("no image for %s" % file_name)
		return
	var error: Error = image.save_png(OUT_FOLDER + file_name)
	print("REV_PROBE image %s tick=%d size=%dx%d save=%s" % [file_name, tick, image.get_width(),
			image.get_height(), error_string(error)])
	if error != OK:
		_problems.append("the image %s was not saved" % file_name)


func _inject(code: Key, pressed: bool) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.device = InputEvent.DEVICE_ID_KEYBOARD
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
