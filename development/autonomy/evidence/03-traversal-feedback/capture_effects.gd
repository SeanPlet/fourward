extends SceneTree
## Before/after captures of task 03-traversal-feedback (KI-071; not a test): the scenario of
## development/autonomy/evidence/02-phase02-performance-fix1-2/capture_effects.gd (four racers, the
## FLOW effects of the benchmark tunables at their caps: a skid of charge 1, then charge 2 and a
## boost, then charge 3 and an Overdrive), drawn with a fixed step of drawn time per frame, so that a
## frame number is the same moment in every run, with the effects in the layout of `--layout`
## (`per_shape`: the nine multimeshes of Phase 02; `merged`: the three of this task). At the frames
## `CAPTURE_FRAMES` the picture of the viewport is saved as
## `<EV>/captures/phase02_effects_<label>/frame_<n>.png` (read in the next frame, when it is drawn).
## A dark ground lies under the racers so that the flat streaks and bands show.
## Run: tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_effects.gd
##      --resolution 1280x720 -- --label=<name> --layout=<per_shape|merged>
## Prints `EFFECTS_CAPTURE` lines and `EFFECTS_CAPTURE_DONE`.

const EV: String = "res://development/autonomy/evidence/03-traversal-feedback"
const EFFECTS_PATH: String = "res://resources/benchmark/stress_racer_effects.tres"
const RACERS: int = 4
const STEP_SECONDS: float = 1.0 / 450.0
const PHASE_FRAMES: int = 1100
const CAPTURE_FRAMES: PackedInt32Array = [400, 1250, 2350, 3290]
const LAST_FRAME: int = 3291
const SPEED_MPS: float = 18.0
const LANE_M: float = 1.6

var _effects: Array[RacerEffects] = []
var _flows: Array[FlowComponent] = []
var _motion: MotionState = MotionState.new()
var _camera: Camera3D = Camera3D.new()
var _ground: MeshInstance3D = MeshInstance3D.new()
var _frame: int = 0
var _label: String = "unnamed"
var _layout: String = "merged"
var _pending: int = -1
var _saved: int = 0


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--label="):
			_label = argument.trim_prefix("--label=")
		elif argument.begins_with("--layout="):
			_layout = argument.trim_prefix("--layout=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_folder()))
	var config: RacerEffectsConfig = load(EFFECTS_PATH) as RacerEffectsConfig
	var world: Node3D = Node3D.new()
	root.add_child(world)
	world.add_child(_camera)
	_camera.fov = 62.0
	_camera.current = true
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(12.0, 400.0)
	var ground_material: StandardMaterial3D = StandardMaterial3D.new()
	ground_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ground_material.albedo_color = Color(0.08, 0.08, 0.1)
	plane.material = ground_material
	_ground.mesh = plane
	world.add_child(_ground)
	for slot: int in RACERS:
		var effects: RacerEffects = RacerEffects.new()
		effects.layout = (RacerEffects.Layout.PER_SHAPE if _layout == "per_shape"
				else RacerEffects.Layout.MERGED)
		world.add_child(effects)
		effects.configure(config, 20261225 + slot, RacerVisual.variant_color(slot))
		_effects.append(effects)
		_flows.append(FlowComponent.new())
	_motion.forward_speed = SPEED_MPS
	_motion.lane_from = 1
	_motion.lane_to = 2
	_motion.lane_change_ticks_done = 3


func _process(_delta: float) -> bool:
	if _pending >= 0:
		_save(_pending)
		_pending = -1
	if _frame > LAST_FRAME:
		print("EFFECTS_CAPTURE_DONE label=%s layout=%s saved=%d multimeshes_per_racer=%d engine=%s"
				% [_label, _layout, _saved, _effects[0].get_multimesh_nodes().size(),
				Engine.get_version_info()["string"]])
		return true
	var seconds: float = float(_frame) * STEP_SECONDS
	_set_phase(_frame)
	var ahead: float = -SPEED_MPS * seconds
	_camera.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 1.7, ahead + 3.2)).looking_at(
			Vector3(0.0, 0.2, ahead - 1.5))
	_ground.position = Vector3(0.0, 0.0, ahead - 150.0)
	for slot: int in RACERS:
		_effects[slot].show_frame(seconds, _place(slot, seconds), _motion, _flows[slot])
	if CAPTURE_FRAMES.has(_frame):
		_pending = _frame
	_frame += 1
	return false


## Phase 0: a skid of charge 1; phase 1: charge 2 and a boost; phase 2: charge 3 and an Overdrive.
func _set_phase(frame: int) -> void:
	var phase: int = mini(floori(float(frame) / float(PHASE_FRAMES)), 2)
	for flow: FlowComponent in _flows:
		flow.powerstep.chain_count = phase + 1
		flow.powerstep.charge = phase + 1
		flow.powerstep.skid_ticks_left = 10
		flow.boost.kind = BoostState.Kind.NONE
		if phase == 1:
			flow.boost.kind = BoostState.Kind.BOOST
		elif phase == 2:
			flow.boost.kind = BoostState.Kind.OVERDRIVE


func _place(slot: int, seconds: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3((float(slot) - 1.5) * LANE_M, 0.0,
			-SPEED_MPS * seconds))


func _folder() -> String:
	return EV + "/captures/phase02_effects_" + _label


func _save(frame: int) -> void:
	var image: Image = root.get_texture().get_image()
	var path: String = "%s/frame_%d.png" % [_folder(), frame]
	var error: Error = image.save_png(path)
	if error == OK:
		_saved += 1
	var drawn: PackedInt32Array = PackedInt32Array()
	for effects: RacerEffects in _effects:
		for node_name: String in RacerEffects.PART_NAMES:
			drawn.append(effects.get_drawn_count(node_name))
	print("EFFECTS_CAPTURE label=%s layout=%s frame=%d size=%dx%d error=%d path=%s drawn=%s" % [
			_label, _layout, frame, image.get_width(), image.get_height(), error, path, str(drawn)])
