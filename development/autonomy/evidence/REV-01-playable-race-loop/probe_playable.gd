extends SceneTree
## Reviewer probe (REV-01-playable-race-loop, session 3). The playable race as the project
## starts it without arguments: boot scene -> application shell -> race screen, the driver on
## the frame time of the engine (auto_advance) and the input sampler as the input provider.
## Two keys are injected the way a device sends them (A: lane left, W: jump). Read-only: it
## writes no file. Run from the repository root:
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-playable-race-loop/probe_playable.gd
## It prints REV_PROBE lines and quits with exit code 0 only if both presses moved the racer.

const BOOT_SCENE_PATH: String = "res://scenes/boot/boot.tscn"
const TIME_LIMIT_MSEC: int = 30000
const RUN_UP_TICKS: int = 30
const LANE_WAIT_TICKS: int = 30
const JUMP_WAIT_TICKS: int = 3

var _stage: int = 0
var _frames: int = 0
var _boot: Node = null
var _screen: RaceScreen = null
var _driver: SimulationDriver = null
var _lane_before: int = 0
var _tick_at_press: int = 0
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
			if state.tick - state.start_tick >= RUN_UP_TICKS:
				_press_lane()
		2:
			if _driver.get_current_state().tick >= _tick_at_press + LANE_WAIT_TICKS:
				_check_lane_and_press_jump()
		3:
			if _driver.get_current_state().tick >= _tick_at_press + JUMP_WAIT_TICKS:
				return _check_jump_and_end()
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
			DisplayServer.get_name(), shell.get_context().input_contexts.is_race()])
	_stage = 1


func _press_lane() -> void:
	_lane_before = _motion().lane_to
	_tick_at_press = _driver.get_current_state().tick
	_inject(KEY_A, true)
	_inject(KEY_A, false)
	_stage = 2


func _check_lane_and_press_jump() -> void:
	var motion: MotionState = _motion()
	print("REV_PROBE lane press_after_tick=%d now_tick=%d lane_before=%d lane_now=%d changing=%s"
			% [_tick_at_press, _driver.get_current_state().tick, _lane_before, motion.lane_to,
			motion.is_changing_lane()] + " lateral=%.3f mode=%d" % [motion.lateral, motion.mode])
	if motion.lane_to != _lane_before - 1 or motion.is_changing_lane():
		_problems.append("the lane press did not move the racer one lane to the left")
	_tick_at_press = _driver.get_current_state().tick
	_inject(KEY_W, true)
	_inject(KEY_W, false)
	_stage = 3


func _check_jump_and_end() -> bool:
	var motion: MotionState = _motion()
	print("REV_PROBE jump press_after_tick=%d now_tick=%d mode=%d airborne=%s height=%.3f" % [
			_tick_at_press, _driver.get_current_state().tick, motion.mode,
			motion.mode == MotionState.Mode.AIRBORNE, motion.height])
	if motion.mode != MotionState.Mode.AIRBORNE or motion.height <= 0.0:
		_problems.append("the jump press did not start a jump")
	print("REV_PROBE driver frames=%d ticks=%d max_ticks_in_frame=%d dropped_ticks=%d"
			% [_driver.get_frame_count(), _driver.get_tick_count(), _driver.get_max_frame_ticks(),
			_driver.get_dropped_ticks()] + " probe_frames=%d msec=%d" % [_frames,
			Time.get_ticks_msec()])
	print("REV_PROBE_RESULT problems=%d %s" % [_problems.size(), "; ".join(_problems)])
	quit(0 if _problems.is_empty() else 1)
	return true


func _motion() -> MotionState:
	return _driver.get_current_state().racer_of_slot(_screen.get_racer_slot()).motion


func _inject(code: Key, pressed: bool) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.device = InputEvent.DEVICE_ID_KEYBOARD
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
