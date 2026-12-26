extends SceneTree
## Diagnostic of repair 02-phase02-performance-fix1-2 (not a test, not a campaign run): the scenario of
## res://tests/racers/probe_effects_cost.gd (four racers, every FLOW effect at its cap, a rendered run),
## timing one part of the per-frame work of the FLOW effects in each run (`--mode=`):
##   advance - `RacerEffectsModel.advance` alone (the births of the particles),
##   write   - `advance` and `RacerEffectsModel.write_instances` (the instance data),
##   full    - `RacerEffects.show_frame` (both, the hand-over to the multimeshes, the pips).
## Run: tools/dev/capture res://development/autonomy/evidence/02-phase02-performance-fix1-2/probe_parts.gd
##      --disable-vsync -- --mode=<advance|write|full> --label=<x>
## Prints one `PARTS_COST` line.

const EFFECTS_PATH: String = "res://resources/benchmark/stress_racer_effects.tres"
const RACERS: int = 4
const STEP_SECONDS: float = 1.0 / 450.0
const WARMUP_FRAMES: int = 300
const TIMED_FRAMES: int = 3000
const PHASE_FRAMES: int = 1100
const SPEED_MPS: float = 18.0
const LANE_M: float = 1.6

var _effects: Array[RacerEffects] = []
var _flows: Array[FlowComponent] = []
var _motion: MotionState = MotionState.new()
var _camera: Camera3D = Camera3D.new()
var _frame: int = 0
var _spent: PackedInt64Array = PackedInt64Array()
var _label: String = "unnamed"
var _mode: String = "full"
var _tier_colors: Array[Color] = []
var _source_colors: Array[Color] = []


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--label="):
			_label = argument.trim_prefix("--label=")
		elif argument.begins_with("--mode="):
			_mode = argument.trim_prefix("--mode=")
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
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		_tier_colors.append(_effects[0].tier_color(tier + 1))
	for source: int in RacerEffectsModel.TrailSource.size():
		_source_colors.append(_effects[0].source_color(source as RacerEffectsModel.TrailSource))
	_motion.forward_speed = SPEED_MPS
	_motion.lane_from = 1
	_motion.lane_to = 2
	_motion.lane_change_ticks_done = 3


func _process(_delta: float) -> bool:
	var seconds: float = float(_frame) * STEP_SECONDS
	_set_phase(_frame)
	_camera.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 4.5,
			8.0 - SPEED_MPS * seconds)).looking_at(Vector3(0.0, 0.0, -SPEED_MPS * seconds))
	var started: int = Time.get_ticks_usec()
	for slot: int in RACERS:
		var place: Transform3D = _place(slot, seconds)
		if _mode == "full":
			_effects[slot].show_frame(seconds, place, _motion, _flows[slot])
		else:
			var model: RacerEffectsModel = _effects[slot].get_model()
			model.advance(seconds, place, _motion, _flows[slot])
			if _mode == "write":
				model.write_instances(_tier_colors, _source_colors)
	var spent: int = Time.get_ticks_usec() - started
	if _frame >= WARMUP_FRAMES:
		_spent.append(spent)
	_frame += 1
	if _frame >= WARMUP_FRAMES + TIMED_FRAMES:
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


func _report() -> void:
	var sorted: PackedInt64Array = _spent.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in sorted:
		total += value
	var count: int = sorted.size()
	print("PARTS_COST label=%s mode=%s racers=%d frames=%d mean_usec=%.1f median_usec=%d p99_usec=%d"
			% [_label, _mode, RACERS, count, float(total) / float(count), sorted[count >> 1],
			sorted[mini(count - 1, int(ceil(0.99 * float(count))) - 1)]]
			+ " max_usec=%d debug_build=%s" % [sorted[count - 1], str(OS.is_debug_build())])
