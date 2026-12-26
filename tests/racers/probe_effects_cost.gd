extends SceneTree
## A rendered probe of the cost of drawing the FLOW effects (KI-071; repair
## 02-phase02-performance-fix1-1), not a test: `RacerEffects.show_frame` of four racers whose
## effects run at their caps (a skid with charge 1, 2 and 3 in turn, a boost, an Overdrive) is timed
## in each frame of a rendered run, on the rendering server of that run, and at fixed frames the
## drawn instances of every multimesh (count, data, bounds) are hashed, so that two versions of
## `RacerEffects` can be compared for their cost and for the same output.
## Run: `tools/dev/capture res://tests/racers/probe_effects_cost.gd --disable-vsync -- --label=x`.
## Prints `EFFECTS_CHECKPOINT` lines and one `EFFECTS_COST` line.

const EFFECTS_PATH: String = "res://resources/benchmark/stress_racer_effects.tres"
const NODES: PackedStringArray = ["SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1",
		"PipsTier2", "PipsTier3", "PipsUnlit", "Trail", "Accent"]
const RACERS: int = 4
## Floats of one instance in the buffer of a multimesh: a transform (12) and a colour (4), and since
## repair 02-phase02-performance-fix1-2 the custom data (4) of the sparks, streaks and bands.
const STRIDE: int = 16
const CUSTOM_FLOATS: int = 4
const STEP_SECONDS: float = 1.0 / 450.0
const WARMUP_FRAMES: int = 300
const TIMED_FRAMES: int = 3000
const PHASE_FRAMES: int = 1100
const CHECK_FRAMES: PackedInt32Array = [400, 1250, 2350, 3290]
const SPEED_MPS: float = 18.0
const LANE_M: float = 1.6

var _effects: Array[RacerEffects] = []
var _flows: Array[FlowComponent] = []
var _motion: MotionState = MotionState.new()
var _camera: Camera3D = Camera3D.new()
var _frame: int = 0
var _spent: PackedInt64Array = PackedInt64Array()
var _label: String = "unnamed"
var _pending: Dictionary = {}


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--label="):
			_label = argument.trim_prefix("--label=")
	var config: RacerEffectsConfig = load(EFFECTS_PATH) as RacerEffectsConfig
	var world: Node3D = Node3D.new()
	root.add_child(world)
	world.add_child(_camera)
	_camera.fov = 62.0
	_camera.current = true
	for slot: int in RACERS:
		var effects: RacerEffects = RacerEffects.new()
		world.add_child(effects)
		effects.configure(config, 20261225 + slot, RacerVisual.variant_color(slot))
		_effects.append(effects)
		_flows.append(FlowComponent.new())
	_motion.forward_speed = SPEED_MPS
	_motion.lane_from = 1
	_motion.lane_to = 2
	_motion.lane_change_ticks_done = 3


func _process(_delta: float) -> bool:
	if _pending.has("frame"):
		_finish_checkpoint()
	var seconds: float = float(_frame) * STEP_SECONDS
	_set_phase(_frame)
	_camera.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 4.5,
			8.0 - SPEED_MPS * seconds)).looking_at(Vector3(0.0, 0.0, -SPEED_MPS * seconds))
	var started: int = Time.get_ticks_usec()
	for slot: int in RACERS:
		_effects[slot].show_frame(seconds, _place(slot, seconds), _motion, _flows[slot])
	var spent: int = Time.get_ticks_usec() - started
	if _frame >= WARMUP_FRAMES:
		_spent.append(spent)
	if CHECK_FRAMES.has(_frame):
		_start_checkpoint()
	_frame += 1
	if _frame >= WARMUP_FRAMES + TIMED_FRAMES and not _pending.has("frame"):
		_report()
		return true
	return false


## Phase 0: a skid of charge 1; phase 1: charge 2 and a boost; phase 2: charge 3 and an Overdrive.
func _set_phase(frame: int) -> void:
	var phase: int = mini(floori(float(frame) / float(PHASE_FRAMES)), 2)
	for flow: FlowComponent in _flows:
		flow.powerstep.chain_count = phase + 1
		flow.powerstep.charge = phase + 1
		flow.powerstep.skid_ticks_left = 10
		flow.boost.kind = [BoostState.Kind.NONE, BoostState.Kind.BOOST,
				BoostState.Kind.OVERDRIVE][phase]


func _place(slot: int, seconds: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3((float(slot) - 1.5) * LANE_M, 0.0,
			-SPEED_MPS * seconds))


## Counts and data of the drawn instances now; their bounds after the next drawn frame, when the
## rendering server has updated them.
func _start_checkpoint() -> void:
	var counts: PackedInt32Array = PackedInt32Array()
	counts.resize(NODES.size())
	var parts: Array = []
	for effects: RacerEffects in _effects:
		for index: int in NODES.size():
			var multimesh: MultiMesh = (effects.get_node(NODES[index]) as MultiMeshInstance3D
					).multimesh
			var drawn: int = multimesh.visible_instance_count
			counts[index] += drawn
			var stride: int = STRIDE + (CUSTOM_FLOATS if multimesh.use_custom_data else 0)
			parts.append([drawn, multimesh.buffer.slice(0, drawn * stride)])
	_pending = {"frame": _frame, "counts": counts, "data": hash(parts)}


func _finish_checkpoint() -> void:
	var bounds: Array = []
	for effects: RacerEffects in _effects:
		for node_name: String in NODES:
			bounds.append((effects.get_node(node_name) as MultiMeshInstance3D).multimesh.get_aabb())
	print("EFFECTS_CHECKPOINT label=%s frame=%d drawn=%s data_hash=%x bounds_hash=%x" % [_label,
			_pending["frame"], str(_pending["counts"]), _pending["data"], hash(str(bounds))])
	_pending = {}


func _report() -> void:
	var sorted: PackedInt64Array = _spent.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in sorted:
		total += value
	var count: int = sorted.size()
	print("EFFECTS_COST label=%s racers=%d frames=%d mean_usec=%.1f median_usec=%d p99_usec=%d"
			% [_label, RACERS, count, float(total) / float(count), sorted[count >> 1],
			sorted[mini(count - 1, int(ceil(0.99 * float(count))) - 1)]]
			+ " max_usec=%d engine=%s debug_build=%s" % [sorted[count - 1],
			Engine.get_version_info()["string"], str(OS.is_debug_build())])
