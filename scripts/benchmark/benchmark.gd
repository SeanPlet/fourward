extends Node3D
## Benchmark entry scene (scenes/benchmark/benchmark.tscn; docs/BENCHMARKING.md).
## It builds the seeded greybox stress corridor, measures a fixed interval and writes one result.
## An engineering instrument: greybox only, no production art, no UI, no gameplay.
##
## User arguments after `--` (names fixed by docs/plans/PHASE_00.md section 7.4):
##   --preset=<name>  --layers=<csv>  --density=<float>  --quality=<high|medium|low>
##   --render-scale=<float>  --seed=<int>  --warmup=<seconds>  --duration=<seconds>
##   --run-kind=<cold|warm>  --label=<text>  --out=<path>.json  --capture=<path>.png
##   --raw-samples
## The scene switches VSync off and sets `Engine.max_fps = 0` itself. It prints exactly one line
## that starts with `BENCH_RESULT` and quits with exit code 0. A wrong argument, or a file that
## cannot be written, prints `BENCH_ERROR <reason>` and quits with exit code 1.

## Emitted once, when the run is over or was refused.
signal run_finished(exit_code: int, report_line: String)

## START: no process frame yet. FIRST_FRAME: the first frame is being drawn. The warm-up and
## the scenario clock begin when the first frame is over (docs/BENCHMARKING.md section 3.1).
enum Phase { IDLE, START, FIRST_FRAME, WARMUP, MEASURE, CAPTURE, DONE }

const SCENE_PATH: String = "res://scenes/benchmark/benchmark.tscn"
const SCENARIO: String = "greybox_corridor"
## The capture shows the scenario at this time, whatever the frame rate of the run was.
const CAPTURE_SCENARIO_SECONDS: float = 6.0
const CAPTURE_SETTLE_FRAMES: int = 3

## The arguments to use instead of the command line. Tests set it before the node enters the tree.
var user_args: UserArgs = null
## An embedded node prints nothing, never quits the engine and puts back what it changed.
## Tests set it before the node enters the tree.
var embedded: bool = false

var _args: BenchArgs = null
var _corridor: BenchCorridor = null
var _recorder: BenchRecorder = null
var _phase: Phase = Phase.IDLE
var _result: Dictionary = {}
var _start_usec: int = 0
var _last_usec: int = 0
var _measure_start_usec: int = 0
var _ready_at_msec: int = 0
var _first_frame_at_msec: int = 0
var _build_msec: float = 0.0
var _started_utc: String = ""
var _quality_record: Dictionary = {}
var _viewport_memory: Dictionary = {}
var _conditions_applied: bool = false
var _previous_max_fps: int = 0
var _previous_vsync: DisplayServer.VSyncMode = DisplayServer.VSYNC_ENABLED
## Races of the corridor seen so far and the scenario time at which the last one began
## (task 01-performance-baseline: the per-race record).
var _races_seen: int = 0
var _race_begun_seconds: float = 0.0


func _ready() -> void:
	_ready_at_msec = Time.get_ticks_msec()
	set_process(false)
	if user_args == null:
		user_args = UserArgs.new(OS.get_cmdline_user_args())
	_args = BenchArgs.new(user_args)
	if not _args.is_valid():
		_finish(1, "BENCH_ERROR %s" % "; ".join(_args.problems))
		return
	var preset: BenchPreset = BenchPreset.load_named(_args.preset)
	var profile: BenchQualityProfile = BenchQualityProfile.load_named(_args.quality)
	if preset == null or profile == null:
		_finish(1, "BENCH_ERROR the preset or the quality profile is not a valid resource")
		return
	if _args.switches_given and not preset.is_stress():
		_finish(1, ("BENCH_ERROR --simulation, --hud, --flow-fx and --audio apply to a stress"
				+ " preset only, not to the preset \"%s\" (docs/BENCHMARKING.md section 16.3)")
				% _args.preset)
		return
	if _args.phase02_off_given and not preset.is_stress():
		_finish(1, ("BENCH_ERROR --phase02-off applies to a stress preset only, not to the preset"
				+ " \"%s\" (docs/BENCHMARKING.md section 16.14)") % _args.preset)
		return
	if (_args.part_costs or _args.phase02_toggle_given) and not preset.is_stress():
		_finish(1, ("BENCH_ERROR --part-costs and --phase02-toggle apply to a stress preset only,"
				+ " not to the preset \"%s\" (docs/BENCHMARKING.md section 16.14)") % _args.preset)
		return
	_started_utc = Time.get_datetime_string_from_system(true)
	var viewport: Viewport = get_viewport()
	_previous_max_fps = Engine.max_fps
	_previous_vsync = DisplayServer.window_get_vsync_mode()
	_viewport_memory = BenchQualityProfile.remember(viewport)
	_conditions_applied = true
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var build_start_usec: int = Time.get_ticks_usec()
	if preset.is_stress():
		var stress: BenchStressCorridor = BenchStressCorridor.new()
		stress.simulation_enabled = _args.simulation_on
		stress.hud_enabled = _args.hud_on
		stress.flow_effects_enabled = _args.flow_fx_for(preset.flow_effects)
		stress.audio_enabled = _args.audio_for(preset.audio_cues)
		stress.phase02_off = _args.phase02_off
		stress.part_costs = _args.part_costs
		stress.phase02_toggle = _args.phase02_toggle
		_corridor = stress
	else:
		_corridor = BenchCorridor.new()
	_corridor.name = "corridor"
	add_child(_corridor)
	_corridor.build(preset, _args.layers, _args.density, _args.composition_seed)
	_corridor.set_interval(_args.warmup_seconds, _args.duration_seconds)
	_races_seen = _corridor.races_begun()
	_build_msec = float(Time.get_ticks_usec() - build_start_usec) / 1000.0
	_quality_record = profile.apply(viewport, _corridor.environment, _corridor.sun)
	viewport.scaling_3d_scale = _args.render_scale
	_recorder = BenchRecorder.new()
	_recorder.start(viewport.get_viewport_rid())
	# KI-061: the storage of the measured interval is made here, before the first frame.
	_recorder.reserve(_args.duration_seconds)
	_phase = Phase.START
	set_process(true)


func _process(_delta: float) -> void:
	step_frame(Time.get_ticks_usec())


func _exit_tree() -> void:
	if _recorder != null:
		_recorder.stop()
	if embedded and _conditions_applied:
		Engine.max_fps = _previous_max_fps
		DisplayServer.window_set_vsync_mode(_previous_vsync)
		BenchQualityProfile.restore(get_viewport(), _viewport_memory)


## One process frame of the run at the time `now_usec` (microseconds of a steady clock).
## `_process` calls it with `Time.get_ticks_usec()`; tests call it with times of their own
## instead of waiting for a real benchmark duration.
func step_frame(now_usec: int) -> void:
	match _phase:
		Phase.START:
			_last_usec = now_usec
			_first_frame_at_msec = Time.get_ticks_msec()
			_corridor.advance_to(0.0)
			_phase = Phase.FIRST_FRAME
		Phase.FIRST_FRAME:
			# The first frame is over. It built and compiled what the first view needs, so its
			# time is start-up and belongs to no interval: however long it took, the warm-up
			# that follows has its full length. The scenario clock starts here as well.
			_recorder.note_first_frame(now_usec - _last_usec)
			_start_usec = now_usec
			_last_usec = now_usec
			_phase = Phase.WARMUP
			if _args.warmup_seconds <= 0.0:
				_begin_measure(now_usec)
		Phase.WARMUP:
			_recorder.add_warmup_frame(now_usec - _last_usec)
			_last_usec = now_usec
			var elapsed: float = float(now_usec - _start_usec) / 1000000.0
			_corridor.advance_to(elapsed)
			_watch_races(elapsed, false)
			if elapsed >= _args.warmup_seconds:
				_begin_measure(now_usec)
		Phase.MEASURE:
			_recorder.add_measured_frame(now_usec - _last_usec, now_usec)
			_last_usec = now_usec
			var scenario: float = float(now_usec - _start_usec) / 1000000.0
			_corridor.advance_to(scenario)
			_watch_races(scenario, true)
			var measured: float = float(now_usec - _measure_start_usec) / 1000000.0
			if measured >= _args.duration_seconds:
				_recorder.end_measure(now_usec)
				_corridor.on_measure_end(float(now_usec - _start_usec) / 1000000.0)
				_phase = Phase.CAPTURE
				_complete_run()


func is_finished() -> bool:
	return _phase == Phase.DONE


## The result of the finished run; empty before that and after a refused run.
func get_result() -> Dictionary:
	return _result


func get_corridor() -> BenchCorridor:
	return _corridor


func _begin_measure(now_usec: int) -> void:
	_measure_start_usec = now_usec
	_recorder.begin_measure(now_usec)
	_corridor.on_measure_begin(float(now_usec - _start_usec) / 1000000.0)
	_phase = Phase.MEASURE
	if _races_seen > 0:
		var scenario: float = float(now_usec - _start_usec) / 1000000.0
		_recorder.note_race_start(_races_seen, _race_begun_seconds,
				_race_begun_seconds >= scenario)


## Notes a race that began in this frame (the corridor starts a race again in place when one
## ends); inside the measured interval the recorder segments the frames by race.
func _watch_races(scenario_seconds: float, measuring: bool) -> void:
	var begun: int = _corridor.races_begun()
	if begun <= _races_seen:
		return
	_races_seen = begun
	_race_begun_seconds = scenario_seconds
	if measuring:
		_recorder.note_race_start(begun, scenario_seconds, true)


func _complete_run() -> void:
	var capture: Dictionary = {"requested": false}
	if _args.capture_path != "":
		capture = await _capture()
		if capture.has("error"):
			_finish(1, "BENCH_ERROR capture not saved: %s" % str(capture["error"]))
			return
	_result = _build_result(capture)
	if _args.out_path != "":
		var save_problem: String = BenchResult.save(_result, _args.out_path)
		if save_problem != "":
			_finish(1, "BENCH_ERROR %s" % save_problem)
			return
	_finish(0, BenchResult.headline(_result))


## Saves the viewport with the scenario frozen at `CAPTURE_SCENARIO_SECONDS`. A headless run
## draws nothing and skips the capture; any other failure is returned under the key `error`.
func _capture() -> Dictionary:
	var record: Dictionary = {
		"requested": true,
		"path": BenchArgs.recorded_path(_args.capture_path),
		"scenario_seconds": CAPTURE_SCENARIO_SECONDS,
		"saved": false,
	}
	if BenchContext.is_headless():
		record["note"] = "skipped: a headless run draws nothing"
		return record
	if not DisplayServer.window_can_draw():
		record["error"] = "the window cannot draw (a locked desktop or a minimised window?)"
		return record
	_corridor.freeze_at(CAPTURE_SCENARIO_SECONDS)
	for index: int in CAPTURE_SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		record["error"] = "the viewport returned no image"
		return record
	var folder: String = _args.capture_path.get_base_dir()
	if folder != "" and not DirAccess.dir_exists_absolute(folder):
		DirAccess.make_dir_recursive_absolute(folder)
	var save_error: Error = image.save_png(_args.capture_path)
	if save_error != OK:
		record["error"] = "cannot write %s (%s)" % [record["path"], error_string(save_error)]
		return record
	record["saved"] = true
	record["size"] = [image.get_width(), image.get_height()]
	return record


func _build_result(capture: Dictionary) -> Dictionary:
	var viewport: Viewport = get_viewport()
	var root: Window = get_tree().root
	var reasons: PackedStringArray = _recorder.invalid_reasons()
	var metrics: Dictionary = _recorder.metrics(_args.raw_samples)
	var composition: Dictionary = _corridor.composition_record()
	var result: Dictionary = {
		"schema": BenchResult.SCHEMA,
		"valid_render_measurement": reasons.is_empty(),
		"invalid_reasons": Array(reasons),
		"run": {
			"started_utc": _started_utc,
			"scenario": _corridor.scenario_name(),
			"scene": SCENE_PATH,
			"warmup_seconds": _args.warmup_seconds,
			"duration_seconds": _args.duration_seconds,
			"out": "" if _args.out_path == "" else BenchArgs.recorded_path(_args.out_path),
			"capture": capture,
		},
	}
	result.merge(metrics)
	# Additions of task 01-stress-corridor (docs/BENCHMARKING.md section 16.5).
	result["growth"] = _recorder.growth_record()
	result["memory"]["process_probe"] = BenchMemoryProbe.collect()
	result.merge(_corridor.extra_record())
	# Addition of task 01-performance-baseline (docs/BENCHMARKING.md section 16.11).
	var races: Dictionary = _recorder.races_record()
	if not races.is_empty():
		result["races"] = races
	# Addition of task 02-phase02-performance (KI-061).
	result["recorder_storage"] = _recorder.storage_record()
	result["colliders"] = {
		"collision_shapes": composition["collision_shapes"],
		"physics_bodies": composition["physics_bodies"],
		"active_objects_max": BenchResult.lookup(metrics, "physics.active_objects.max"),
		"collision_pairs_max": BenchResult.lookup(metrics, "physics.collision_pairs.max"),
	}
	var startup: Dictionary = {
		"time_to_scene_ready_ms": _ready_at_msec,
		"composition_build_ms": snappedf(_build_msec, 0.001),
		"first_frame_at_ms": _first_frame_at_msec,
	}
	startup.merge(_recorder.startup_record())
	result["startup"] = startup
	result["composition"] = composition
	var context: Dictionary = BenchContext.collect(root)
	context["render_3d_size"] = [
		roundi(float(root.size.x) * viewport.scaling_3d_scale),
		roundi(float(root.size.y) * viewport.scaling_3d_scale),
	]
	context["window_focus"] = _recorder.window_focus_record()
	context["quality"] = _quality_record
	context["render_scale"] = {
		"requested": _args.render_scale, "applied": viewport.scaling_3d_scale,
	}
	context["preset"] = _args.preset
	context["layers"] = Array(_args.layers)
	context["density"] = _args.density
	context["seed"] = _args.composition_seed
	context["run_kind"] = _args.run_kind
	context["label"] = _args.label
	context["user_args"] = Array(_args.recorded)
	var stress: bool = _corridor is BenchStressCorridor
	context["simulation"] = ("on" if _args.simulation_on else "off") if stress else "not_built"
	context["hud"] = ("on" if _args.hud_on else "off") if stress else "not_built"
	# Added by task 02-phase02-performance (docs/BENCHMARKING.md section 16.13).
	if stress:
		var stress_corridor: BenchStressCorridor = _corridor as BenchStressCorridor
		context["flow_fx"] = "on" if stress_corridor.flow_effects_enabled else "off"
		context["audio"] = "on" if stress_corridor.audio_enabled else "off"
	else:
		context["flow_fx"] = "not_built"
		context["audio"] = "not_built"
	# Added by task 02-phase02-performance-fix1-2 (section 16.14), only when a diagnostic was given.
	if _args.phase02_off_given:
		context["phase02_off"] = Array(_args.phase02_off)
	if _args.part_costs:
		context["part_costs"] = true
	if _args.phase02_toggle_given:
		context["phase02_toggle"] = Array(_args.phase02_toggle)
	result["context"] = context
	result["network"] = {
		"status": BenchResult.NOT_APPLICABLE_BEFORE_NETWORKING,
		"send_rate_bytes_per_second": null,
		"receive_rate_bytes_per_second": null,
	}
	return result


func _finish(exit_code: int, report_line: String) -> void:
	_phase = Phase.DONE
	set_process(false)
	if not embedded:
		print(report_line)
	run_finished.emit(exit_code, report_line)
	if not embedded:
		get_tree().quit(exit_code)
