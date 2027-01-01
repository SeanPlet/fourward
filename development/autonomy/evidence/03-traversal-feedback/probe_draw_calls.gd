extends SceneTree
## Editor-binary smoke run of the stress corridor for the draw calls of the FLOW effects (task
## 03-traversal-feedback; KI-071). NOT a gate measurement (task 03-phase03-performance measures on
## exported builds). Builds the stress corridor of the preset `stress_flow` as scripts/benchmark/
## benchmark.gd does (layers of `BenchArgs.LAYERS`, density 1, seed 20261222), with the FLOW
## effects of the harness off (the harness fetches the nine node names of the layout PER_SHAPE),
## and adds one `RacerEffects` per racer in the layout of `--layout` (`per_shape`: the nine
## multimeshes of Phase 02; `merged`: the three of this task; `none`: no effects), fed each frame as
## `BenchStressActors._show_flow_effects` feeds its own, with the FLOW states of the Phase 02 capture
## scenario forced on every racer (phase 0: a skid of charge 1; 1: charge 2 and a boost; 2: charge 3
## and an Overdrive; `PHASE_FRAMES` frames each, in turn), so that every effect runs at its cap.
## Fixed scenario time per frame (1/60 s). After `WARMUP_FRAMES` it reads
## `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME` (the monitor of the benchmark recorder) in each of
## `MEASURED_FRAMES` frames. The effect draw calls are a layout minus `none`.
## Run: tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/probe_draw_calls.gd
##      --resolution 1920x1080 -- --layout=<per_shape|merged|none>
## Prints `DRAW_CALLS` lines (one per phase and one for all frames) and `DRAW_CALLS_DONE`.

const PRESET: String = "stress_flow"
const DENSITY: float = 1.0
const SEED: int = 20261222
const FRAME_SECONDS: float = 1.0 / 60.0
const WARMUP_FRAMES: int = 120
const PHASE_FRAMES: int = 120
const MEASURED_FRAMES: int = 720

var _corridor: BenchStressCorridor = null
var _effects: Array[RacerEffects] = []
var _layout: String = "merged"
var _frame: int = 0
var _calls: Array[PackedInt64Array] = [PackedInt64Array(), PackedInt64Array(),
		PackedInt64Array()]
var _drawn_most: int = 0


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--layout="):
			_layout = argument.trim_prefix("--layout=")


## Built in the first frame, when the root is in the tree (the HUD of the corridor needs `_ready`).
func _build() -> void:
	var preset: BenchPreset = BenchPreset.load_named(PRESET)
	_corridor = BenchStressCorridor.new()
	_corridor.name = "corridor"
	_corridor.flow_effects_enabled = false
	root.add_child(_corridor)
	_corridor.build(preset, BenchArgs.LAYERS, DENSITY, SEED)
	var race: BenchStressRace = _corridor.race
	if _layout != "none":
		var state: RaceState = _corridor.stress_actors.driver.get_current_state()
		for racer: RacerState in state.racers:
			var effects: RacerEffects = RacerEffects.new()
			effects.name = "probe_fx_%d" % racer.slot
			effects.layout = (RacerEffects.Layout.PER_SHAPE if _layout == "per_shape"
					else RacerEffects.Layout.MERGED)
			_corridor.add_child(effects)
			effects.configure(race.effects_config(), race.race_seed + racer.slot,
					RacerVisual.variant_color(racer.slot))
			_effects.append(effects)


func _process(_delta: float) -> bool:
	if _corridor == null:
		_build()
		return false
	_corridor.advance_to(float(_frame) * FRAME_SECONDS)
	var phase: int = posmod(floori(float(_frame) / float(PHASE_FRAMES)), 3)
	_feed(phase)
	var counted: int = _frame - WARMUP_FRAMES
	if counted >= 1 and counted <= MEASURED_FRAMES:
		# The monitor of the frame drawn before this one (the one that the last call fed).
		var previous_phase: int = posmod(floori(float(_frame - 1) / float(PHASE_FRAMES)), 3)
		_calls[previous_phase].append(int(Performance.get_monitor(
				Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	_frame += 1
	if counted > MEASURED_FRAMES:
		_report()
		return true
	return false


## The effects of every racer at the drawn moment of the driver, with the forced FLOW of `phase`.
func _feed(phase: int) -> void:
	if _effects.is_empty():
		return
	var driver: SimulationDriver = _corridor.stress_actors.driver
	var previous: RaceState = driver.get_previous_state()
	var current: RaceState = driver.get_current_state()
	var fraction: float = clampf(driver.get_interpolation_fraction(), 0.0, 1.0)
	var course: RaceCourse = _corridor.race.course
	var drawn_seconds: float = ((float(previous.tick - previous.start_tick) + fraction)
			* _corridor.race.simulation.tick_seconds())
	var drawn: int = 0
	for index: int in _effects.size():
		var before: RacerState = previous.racers[index]
		var now: RacerState = current.racers[index]
		var flow: FlowComponent = FlowComponent.new()
		flow.powerstep.chain_count = phase + 1
		flow.powerstep.charge = phase + 1
		flow.powerstep.skid_ticks_left = 10
		flow.boost.kind = [BoostState.Kind.NONE, BoostState.Kind.BOOST,
				BoostState.Kind.OVERDRIVE][phase]
		var motion: MotionState = now.motion
		var s: float = motion.s
		var lateral: float = motion.lateral
		if before.motion.route_id == motion.route_id and motion.s >= before.motion.s:
			s = lerpf(before.motion.s, motion.s, fraction)
			lateral = lerpf(before.motion.lateral, motion.lateral, fraction)
		var frame: Transform3D = course.centerline_transform(motion.route_id, s)
		var place: Transform3D = Transform3D(frame.basis, course.to_world(motion.route_id, s,
				lateral, motion.height))
		_effects[index].show_frame(drawn_seconds, place, motion, flow)
		for part: String in RacerEffects.PART_NAMES:
			drawn += _effects[index].get_drawn_count(part)
	_drawn_most = maxi(_drawn_most, drawn)


func _report() -> void:
	var all: PackedInt64Array = PackedInt64Array()
	for phase: int in _calls.size():
		all.append_array(_calls[phase])
		print("DRAW_CALLS layout=%s phase=%d %s" % [_layout, phase, _stats(_calls[phase])])
	print("DRAW_CALLS layout=%s phase=all %s" % [_layout, _stats(all)])
	print(("DRAW_CALLS_DONE layout=%s racers=%d multimeshes_per_racer=%d drawn_instances_most=%d"
			+ " engine=%s debug_build=%s renderer=%s") % [_layout, _effects.size(),
			_effects[0].get_multimesh_nodes().size() if not _effects.is_empty() else 0,
			_drawn_most, Engine.get_version_info()["string"], str(OS.is_debug_build()),
			RenderingServer.get_video_adapter_name()])


static func _stats(values: PackedInt64Array) -> String:
	if values.is_empty():
		return "frames=0"
	var sorted: PackedInt64Array = values.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in sorted:
		total += value
	return "frames=%d mean=%.2f min=%d median=%d max=%d" % [sorted.size(),
			float(total) / float(sorted.size()), sorted[0], sorted[sorted.size() >> 1],
			sorted[sorted.size() - 1]]
