class_name RacerVisual
extends RacerStandIn
## The placeholder racer of Phase 01 on its rig (task 01-placeholder-racer-rig; docs/ARCHITECTURE.md
## section 5, "Racer visual"): the TEMPORARY figure of scenes/characters/placeholder_racer.tscn (08
## section 7: "use temporary models"; MASTER 1A), drawn where the base class draws its box, and
## posed by the clip that `RacerClipSelector` chooses from simulation state. It is not the art of
## Phase 07.
##
## It extends `RacerStandIn`, so every reader of the racer of the race screen keeps its type and
## its read-out (`get_drawn_*`). The box of the base class is hidden while the model is shown; if
## the model cannot be used, the box stays and the reason is logged as an error.
##
## Four colour variants share the mesh, the skin and the animation library of the imported
## scene (09: "reuse rig/animation resources for four racers"). They differ in one material: a
## copy of the imported `accent` material whose albedo colour is the colour of the variant, set
## as the override of the accent surface.
##
## Nothing here writes simulation state (R6). The pose is a function of what is drawn: the
## animation player is in manual process mode, so it never advances by itself, and every frame
## it is set to the clip and the time that the selector gives.
##
## On a rail the model leans (task 03-traversal-feedback; `RacerLean`): a roll of the model node
## about the forward axis at the feet, eased by drawn time and capped, over the clip of the
## selector; no new animation asset.

const MODEL_SCENE_PATH: String = "res://scenes/characters/placeholder_racer.tscn"
const MODEL_NODE_NAME: String = "PlaceholderRacer"
## Paths inside the scene of the model; the imported scene is its child `Model`.
const PLAYER_PATH: NodePath = ^"Model/AnimationPlayer"
const SKELETON_PATH: NodePath = ^"Model/Rig/Skeleton3D"
const MESH_PATH: NodePath = ^"Model/Rig/Skeleton3D/Body"
## The imported material that the colour of a variant replaces.
const ACCENT_MATERIAL_NAME: String = "accent"
## The colours of the four variants, in the order of the racer slots: the athlete colours of
## MASTER section 5 (Blaze, Vex, Bolt, Echo).
const VARIANT_COLORS: PackedStringArray = ["#EF4444", "#A855F7", "#FACC15", "#38BDF8"]

## The scene of the model. Tests set another path before `configure` to see the fallback.
var model_scene_path: String = MODEL_SCENE_PATH

var _model: Node3D = null
var _player: AnimationPlayer = null
var _skeleton: Skeleton3D = null
var _mesh_instance: MeshInstance3D = null
var _accent_surface: int = -1
var _variant: int = 0
var _variant_material: StandardMaterial3D = null
var _selector: RacerClipSelector = RacerClipSelector.new()
var _model_tried: bool = false
var _model_problems: PackedStringArray = PackedStringArray()
var _model_ready: bool = false
## The lean on a rail, the transform of the model as it was loaded, the roll drawn last, and the
## seconds of one tick (for the drawn moment of a frame).
var _lean: RacerLean = RacerLean.new()
var _model_base: Transform3D = Transform3D.IDENTITY
var _drawn_roll: float = 0.0
var _tick_seconds: float = 1.0 / 60.0


## Builds the box of the base class, and once the model; takes the tunables of the race for the
## clip choice and forgets the race before.
func configure(params: MovementParams) -> void:
	super.configure(params)
	if params.tick_seconds > 0.0:
		_tick_seconds = params.tick_seconds
	_lean.reset()
	_apply_roll(0.0)
	if not _model_tried:
		_model_tried = true
		_model_problems = _load_model()
		for problem: String in _model_problems:
			push_error("RacerVisual: %s; the stand-in box is drawn instead" % problem)
	var selector_problems: PackedStringArray = _selector.configure(params, _clip_lengths())
	if _model_problems.is_empty():
		for problem: String in selector_problems:
			push_error("RacerVisual: %s; the stand-in box is drawn instead" % problem)
	_model_ready = _model_problems.is_empty() and selector_problems.is_empty()
	_body.visible = not _model_ready
	if _model != null:
		_model.visible = _model_ready


## Draws the racer between the states of the tick before `current_tick` and of `current_tick`, at
## the interpolation fraction of the driver, and poses the model with the clip of that moment.
func show_racer(course: RaceCourse, previous: RacerState, current: RacerState,
		current_tick: int, fraction: float) -> void:
	show_motion(course, previous.motion, current.motion, fraction)
	pose(previous.motion, current.motion, current_tick, fraction)
	_apply_roll(_lean.update((float(current_tick - 1) + clampf(fraction, 0.0, 1.0))
			* _tick_seconds, previous.motion, current.motion, current.grind))


## The lean on a rail: the model drawn with this roll (radians) about the forward axis at the feet.
func _apply_roll(roll: float) -> void:
	if roll == _drawn_roll:
		return
	_drawn_roll = roll
	if _model != null:
		_model.transform = Transform3D(Basis(Vector3.BACK, roll), Vector3.ZERO) * _model_base


## The roll of the model drawn last (radians; 0 upright) and the lean that gives it.
func get_drawn_roll() -> float:
	return _drawn_roll


func get_lean() -> RacerLean:
	return _lean


## Poses the model only: the clip and its time for the moment between two ticks.
func pose(previous: MotionState, current: MotionState, current_tick: int, fraction: float) -> void:
	var clip: StringName = _selector.choose(previous, current, current_tick, fraction)
	if not _model_ready:
		return
	_player.play(clip)
	_player.seek(_selector.get_clip_time(), true)


## Shows the racer in the colour of a variant: 0 to 3, the slot of the racer (other numbers wrap).
func set_variant(index: int) -> void:
	_variant = posmod(index, VARIANT_COLORS.size())
	_apply_variant()


func get_variant() -> int:
	return _variant


## The colour of a variant.
static func variant_color(index: int) -> Color:
	return Color.html(VARIANT_COLORS[posmod(index, VARIANT_COLORS.size())])


## True while the model is drawn; false while the stand-in box is drawn instead.
func is_model_shown() -> bool:
	return _model_ready


## Why the model could not be used; empty while it is shown.
func get_model_problems() -> PackedStringArray:
	return _model_problems


## The clip and the time in it that are drawn.
func get_drawn_clip() -> StringName:
	return _selector.get_clip()


func get_drawn_clip_time() -> float:
	return _selector.get_clip_time()


func get_selector() -> RacerClipSelector:
	return _selector


## The nodes of the model; null while it is not loaded.
func get_model() -> Node3D:
	return _model


func get_animation_player() -> AnimationPlayer:
	return _player


func get_skeleton() -> Skeleton3D:
	return _skeleton


func get_mesh_instance() -> MeshInstance3D:
	return _mesh_instance


## The surface of the mesh whose material the variant replaces; -1 without a model.
func get_accent_surface() -> int:
	return _accent_surface


## The material of the variant (the override of the accent surface); null without a model.
func get_variant_material() -> StandardMaterial3D:
	return _variant_material


## Loads and adds the model. Returns what is wrong; empty if it can be used.
func _load_model() -> PackedStringArray:
	if not ResourceLoader.exists(model_scene_path):
		return PackedStringArray(["the model scene %s does not exist" % model_scene_path])
	var scene: PackedScene = load(model_scene_path) as PackedScene
	var model: Node3D = scene.instantiate() as Node3D if scene != null else null
	if model == null:
		return PackedStringArray(["%s is not a scene with a 3D root" % model_scene_path])
	model.name = MODEL_NODE_NAME
	add_child(model)
	_model = model
	_model_base = model.transform
	_player = model.get_node_or_null(PLAYER_PATH) as AnimationPlayer
	_skeleton = model.get_node_or_null(SKELETON_PATH) as Skeleton3D
	_mesh_instance = model.get_node_or_null(MESH_PATH) as MeshInstance3D
	var problems: PackedStringArray = PackedStringArray()
	if _player == null:
		problems.append("the model has no AnimationPlayer at %s" % PLAYER_PATH)
	if _skeleton == null:
		problems.append("the model has no Skeleton3D at %s" % SKELETON_PATH)
	if _mesh_instance == null or _mesh_instance.mesh == null:
		problems.append("the model has no mesh at %s" % MESH_PATH)
	else:
		for surface: int in _mesh_instance.mesh.get_surface_count():
			var material: Material = _mesh_instance.mesh.surface_get_material(surface)
			if material != null and material.resource_name == ACCENT_MATERIAL_NAME:
				_accent_surface = surface
		if _accent_surface < 0:
			problems.append("the mesh has no surface with the material %s" % ACCENT_MATERIAL_NAME)
	if _player != null:
		_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_apply_variant()
	return problems


## The length of every clip of the model, by name.
func _clip_lengths() -> Dictionary[StringName, float]:
	var lengths: Dictionary[StringName, float] = {}
	if _player == null:
		return lengths
	for clip: StringName in RacerClipSelector.CLIP_NAMES:
		if _player.has_animation(clip):
			lengths[clip] = _player.get_animation(clip).length
	return lengths


func _apply_variant() -> void:
	if _mesh_instance == null or _accent_surface < 0:
		return
	var source: StandardMaterial3D = (_mesh_instance.mesh.surface_get_material(_accent_surface)
			as StandardMaterial3D)
	if source == null:
		return
	var material: StandardMaterial3D = source.duplicate() as StandardMaterial3D
	material.albedo_color = variant_color(_variant)
	_variant_material = material
	_mesh_instance.set_surface_override_material(_accent_surface, material)
