class_name FollowCamera
extends Camera3D
## The camera node of the race screen: the follow camera of MASTER section 6. It owns the
## camera model (`FollowCameraModel`), which decides where the camera wants to stand, and the
## collision avoidance (`FollowCameraAvoidance`), which keeps it out of tier A geometry. The
## node itself only carries the result into the scene.
##
## Its tunables are data: resources/camera/follow_camera_config.tres (`FollowCameraConfig`).
## The field of view is the vertical one (`KEEP_HEIGHT`), so a wider window shows more to the
## sides and the racer keeps its size.

## The data file of the tunables.
const CONFIG_PATH: String = "res://resources/camera/follow_camera_config.tres"
const NEAR_M: float = 0.1
const FAR_M: float = 1200.0

## False: the camera stands where the model puts it and makes no physics query.
var avoidance_enabled: bool = true
## True: no camera motion that the view does not need (`FollowCameraModel.reduced_motion`).
var reduced_motion: bool = false:
	set(value):
		reduced_motion = value
		if _model != null:
			_model.reduced_motion = value
## True: no shake after a hit (`FollowCameraModel.reduced_effects`).
var reduced_effects: bool = false:
	set(value):
		reduced_effects = value
		if _model != null:
			_model.reduced_effects = value

var _config: FollowCameraConfig = null
var _model: FollowCameraModel = null
var _avoidance: FollowCameraAvoidance = null


func _init() -> void:
	keep_aspect = Camera3D.KEEP_HEIGHT
	near = NEAR_M
	far = FAR_M


## Gives the camera its tunables and the course whose centreline it follows. Called once,
## before the first frame; a second call starts again with a new model.
func configure(config: FollowCameraConfig, course: RaceCourse) -> void:
	_config = config
	_model = FollowCameraModel.new(config, course)
	_model.reduced_motion = reduced_motion
	_model.reduced_effects = reduced_effects
	_avoidance = FollowCameraAvoidance.new(config)
	fov = config.vertical_fov_degrees


func get_config() -> FollowCameraConfig:
	return _config


## The model of this camera; null before `configure`.
func get_model() -> FollowCameraModel:
	return _model


## The collision avoidance of this camera; null before `configure`.
func get_avoidance() -> FollowCameraAvoidance:
	return _avoidance


## The next frame is a cut to the rest pose behind the racer (a new race).
func reset() -> void:
	if _model != null:
		_model.reset()
		_avoidance.reset()


## One rendered frame: the racer between the states of the last two ticks
## (`FollowCameraModel.follow_states`), then the collision avoidance, then the transform and
## the field of view of the node.
func follow_states(previous: MotionState, current: MotionState, fraction: float,
		tick_seconds: float, frame_seconds: float) -> void:
	if _model == null:
		return
	_model.follow_states(previous, current, fraction, tick_seconds, frame_seconds)
	_place(frame_seconds)


## One rendered frame from the racer states of the last two ticks, with the feedback of Phase 02
## (`FollowCameraModel.follow_racers`): the widening of the field of view in a boost or an
## Overdrive and the shake after a hit. `previous_tick` is the race tick of `previous`.
func follow_racers(previous: RacerState, current: RacerState, previous_tick: int,
		fraction: float, tick_seconds: float, frame_seconds: float) -> void:
	if _model == null:
		return
	_model.follow_racers(previous, current, previous_tick, fraction, tick_seconds, frame_seconds)
	_place(frame_seconds)


## A hit of the shown racer, by the race tick of the first state that shows it
## (`FollowCameraModel.note_hit`).
func note_hit(state_tick: int) -> void:
	if _model != null:
		_model.note_hit(float(state_tick))


func _place(frame_seconds: float) -> void:
	var wanted: Transform3D = _model.get_transform()
	var origin: Vector3 = wanted.origin
	fov = _model.get_fov()
	if not is_inside_tree():
		transform = wanted
		return
	if avoidance_enabled:
		var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		if space != null:
			origin = _avoidance.resolve(space, _model.get_focus_point(), wanted.origin,
					frame_seconds, _model.was_cut())
	global_transform = Transform3D(wanted.basis, origin)
