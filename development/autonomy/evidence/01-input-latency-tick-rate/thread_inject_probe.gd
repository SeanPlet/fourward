extends SceneTree
## Evidence script of task 01-input-latency-tick-rate (COMMANDS.md section 2). The offline API
## reference has no descriptions (KI-025), so this run shows what the pinned engine does:
##   A. presses injected with `Input.parse_input_event` from a second thread at seeded times;
##   B. presses injected from the main thread inside `_process`.
## For each press it records when the event reached `_input`, on which thread, in which frame,
## and where in the frame interval the injection fell. Rendered run (the window's display server
## flushes the buffered events); it writes nothing.
## tools/dev/godot -s res://development/autonomy/evidence/01-input-latency-tick-rate/thread_inject_probe.gd --resolution 1920x1080

const PRESSES: int = 60
const MAIN_PRESSES: int = 10
const SEED: int = 20261224
const START_FRAME: int = 60
const FPS_CAP: int = 120


class Receiver extends Node:
	var arrivals: Dictionary[int, Dictionary] = {}
	var duplicates: int = 0

	func _input(event: InputEvent) -> void:
		var key: InputEventKey = event as InputEventKey
		if key == null or not key.pressed or not key.has_meta(&"probe_id"):
			return
		var id: int = key.get_meta(&"probe_id")
		if arrivals.has(id):
			duplicates += 1
			return
		arrivals[id] = {
			"usec": Time.get_ticks_usec(), "frame": Engine.get_process_frames(),
			"main": OS.get_thread_caller_id() == OS.get_main_thread_id(),
		}


var _receiver: Receiver = null
var _thread: Thread = null
var _mutex: Mutex = Mutex.new()
var _injected: Dictionary[int, int] = {}
var _frame_starts: Dictionary[int, int] = {}
var _main_sent: int = 0
var _done: bool = false


func _initialize() -> void:
	Engine.max_fps = FPS_CAP
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_receiver = Receiver.new()
	root.add_child(_receiver)


func _process(_delta: float) -> bool:
	var frame: int = Engine.get_process_frames()
	_frame_starts[frame] = Time.get_ticks_usec()
	if frame == START_FRAME:
		_thread = Thread.new()
		_thread.start(_inject_loop)
	if _thread != null and not _thread.is_alive() and _main_sent < MAIN_PRESSES:
		if frame % 7 == 0:
			_send(PRESSES + _main_sent)
			_main_sent += 1
	if _main_sent >= MAIN_PRESSES and not _done and _receiver.arrivals.size() >= PRESSES + MAIN_PRESSES:
		_done = true
	if _done or frame > START_FRAME + 4000:
		if _thread != null:
			_thread.wait_to_finish()
		_report()
		return true
	return false


func _inject_loop() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	for index: int in PRESSES:
		OS.delay_usec(rng.randi_range(3000, 21000))
		_send(index)
		OS.delay_usec(rng.randi_range(1000, 4000))
		var release: InputEventKey = InputEventKey.new()
		release.physical_keycode = KEY_A
		release.pressed = false
		Input.parse_input_event(release)


func _send(id: int) -> void:
	var press: InputEventKey = InputEventKey.new()
	press.physical_keycode = KEY_A
	press.pressed = true
	press.set_meta(&"probe_id", id)
	var at: int = Time.get_ticks_usec()
	Input.parse_input_event(press)
	_mutex.lock()
	_injected[id] = at
	_mutex.unlock()


## The frame whose `_process` began last at or before `usec`, or -1.
func _frame_at(usec: int) -> int:
	var found: int = -1
	for frame: int in _frame_starts:
		if _frame_starts[frame] <= usec and frame > found:
			found = frame
	return found


func _report() -> void:
	print("THREAD_INJECT_PROBE use_accumulated_input=%s agile_flushing=%s fps_cap=%d" % [
			str(Input.use_accumulated_input),
			str(ProjectSettings.get_setting("input_devices/buffering/agile_event_flushing", "?")),
			Engine.max_fps])
	for part: Array in [["thread", 0, PRESSES], ["main", PRESSES, PRESSES + MAIN_PRESSES]]:
		var received: int = 0
		var on_main: int = 0
		var waits: PackedInt64Array = PackedInt64Array()
		var frames_later: PackedInt64Array = PackedInt64Array()
		var before_next_process: int = 0
		var phase_bins: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
		for id: int in range(int(part[1]), int(part[2])):
			if not _receiver.arrivals.has(id) or not _injected.has(id):
				continue
			received += 1
			var arrival: Dictionary = _receiver.arrivals[id]
			if arrival["main"]:
				on_main += 1
			var inject_usec: int = _injected[id]
			waits.append(int(arrival["usec"]) - inject_usec)
			var inject_frame: int = _frame_at(inject_usec)
			# The first process that began after the arrival handles the event.
			var handling_frame: int = _frame_at(int(arrival["usec"])) + 1
			frames_later.append(handling_frame - inject_frame)
			if _frame_starts.has(handling_frame) and _frame_starts[handling_frame] >= int(arrival["usec"]):
				before_next_process += 1
			if _frame_starts.has(inject_frame) and _frame_starts.has(inject_frame + 1):
				var interval: int = _frame_starts[inject_frame + 1] - _frame_starts[inject_frame]
				var share: float = float(inject_usec - _frame_starts[inject_frame]) / float(interval)
				phase_bins[clampi(int(share * 10.0), 0, 9)] += 1
		waits.sort()
		frames_later.sort()
		print(("PART %s injected=%d received=%d duplicates=%d on_main_thread=%d"
				+ " wait_us_min=%d wait_us_median=%d wait_us_max=%d frames_later_min=%d"
				+ " frames_later_max=%d arrived_before_handling_process=%d phase_tenths=%s") % [
				part[0], int(part[2]) - int(part[1]), received, _receiver.duplicates, on_main,
				waits[0] if waits.size() > 0 else -1,
				waits[waits.size() / 2] if waits.size() > 0 else -1,
				waits[waits.size() - 1] if waits.size() > 0 else -1,
				frames_later[0] if frames_later.size() > 0 else -1,
				frames_later[frames_later.size() - 1] if frames_later.size() > 0 else -1,
				before_next_process, str(Array(phase_bins))])
