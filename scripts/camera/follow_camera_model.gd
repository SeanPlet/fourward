class_name FollowCameraModel
extends RefCounted
## The follow camera of MASTER section 6 as a plain object of the presentation layer: no node,
## no physics, no clock. It takes the racer state that a frame draws and the frame interval,
## and gives the camera transform and the field of view. Tests step it directly
## (docs/plans/PHASE_01.md section 4.3, V1 to V7); the node `FollowCamera` owns one.
##
## Along the route the camera is rigid: it stands `distance_behind_m` behind the racer, so the
## racer keeps its height in the picture at every speed. Across the route it follows a share
## of the racer's distance from the centreline through a critically damped spring; a jump
## lifts it by a share of the racer's height and a slide lowers it a little, both through a
## second spring. The springs are advanced by their exact solution (`DampedSpring`), and a
## frame that crosses a tick boundary is advanced in two parts, to the state of that tick
## first, so the path does not depend on how the time is cut into frames.
##
## A racer that was put somewhere (a safe placement after a crash, a recovery anchor after a
## fall, another route) is not followed on the way: the camera cuts to its place there in one
## frame. It reads copies of state and writes none (layer rule R6). World positions come from
## `RaceCourse.centerline_transform` and `RaceCourse.to_world` alone.

## A racer whose position along the route is lower than in the frame before by more than this
## was put back; less is rounding.
const BACKWARD_EPSILON_M: float = 0.000001
## Sideways movement below this is rounding, also in a frame without time.
const LATERAL_EPSILON_M: float = 0.000001

## True: the camera makes no motion that the view does not need. It keeps its height in a
## jump and in a slide, keeps its field of view in a boost and does not shake; it still follows
## across the route, because the racer must stay in the picture.
var reduced_motion: bool = false
## True: no shake (MASTER 14: "camera shake", "reduced flashes/FX"; task 02-flow-hud-feedback).
var reduced_effects: bool = false

var _config: FollowCameraConfig = null
var _course: RaceCourse = null
var _lateral: DampedSpring = DampedSpring.new()
var _lift: DampedSpring = DampedSpring.new()
## The widening of the field of view in degrees (Phase 02: boost and Overdrive).
var _fov: DampedSpring = DampedSpring.new()
## The race tick of the state that showed the last hit, and the moment that the last frame drew,
## in ticks of the race (`NAN`: none). The shake is a function of the time between them.
var _hit_tick: float = NAN
var _drawn_tick: float = NAN
var _tick_seconds: float = 0.0
var _has_view: bool = false
var _cut: bool = false
## Where the racer was drawn in the last frame, in track-local coordinates.
var _route_id: int = 0
var _s: float = 0.0
var _racer_lateral: float = 0.0
var _racer_height: float = 0.0


func _init(config: FollowCameraConfig, course: RaceCourse) -> void:
	_config = config
	_course = course


func get_config() -> FollowCameraConfig:
	return _config


## Forgets the view and the last hit: the next frame is a cut to the rest pose behind the racer.
func reset() -> void:
	_has_view = false
	_hit_tick = NAN


## One rendered frame from the racer states of the last two ticks: `follow_states` with the
## widening of the field of view of their FLOW state (`fov_offset_of`) and the drawn moment,
## `previous_tick` (the tick of `previous`) plus the fraction, for the shake.
func follow_racers(previous: RacerState, current: RacerState, previous_tick: int,
		fraction: float, tick_seconds: float, frame_seconds: float) -> void:
	follow_states(previous.motion, current.motion, fraction, tick_seconds, frame_seconds,
			fov_offset_of(previous.flow), fov_offset_of(current.flow),
			float(previous_tick) + clampf(fraction, 0.0, 1.0))


## The widening of the field of view that a FLOW state asks for: an Overdrive, a boost, or none.
func fov_offset_of(flow: FlowComponent) -> float:
	match flow.boost.kind:
		BoostState.Kind.OVERDRIVE:
			return _config.overdrive_fov_degrees
		BoostState.Kind.BOOST:
			return _config.boost_fov_degrees
	return 0.0


## A hit of the racer: the race tick of the first state that shows it (the tick of its `hit`
## event plus one). The camera shakes from the moment that the frames draw that state.
func note_hit(state_tick: float) -> void:
	_hit_tick = state_tick


## One rendered frame from the states of the last two ticks, as the simulation driver keeps
## them: `fraction` is its interpolation fraction, `tick_seconds` the length of a tick and
## `frame_seconds` the time since the frame before. The racer is taken between the two states
## as it is drawn. If the step from `previous` to `current` put the racer somewhere (another
## route, back along the route, or sideways faster than `placement_lateral_speed_mps`), the
## camera cuts to its place at `current`. `previous_fov` and `current_fov` are the widening of
## the field of view that each state asks for, taken between them like the racer; `drawn_tick`
## is the drawn moment in race ticks (for the shake; `NAN`: no shake).
func follow_states(previous: MotionState, current: MotionState, fraction: float,
		tick_seconds: float, frame_seconds: float, previous_fov: float = 0.0,
		current_fov: float = 0.0, drawn_tick: float = NAN) -> void:
	_drawn_tick = drawn_tick
	_tick_seconds = tick_seconds
	var weight: float = clampf(fraction, 0.0, 1.0)
	var placed: bool = (current.route_id != previous.route_id or current.s < previous.s
			or absf(current.lateral - previous.lateral)
			> _config.placement_lateral_speed_mps * tick_seconds)
	if placed:
		weight = 1.0
	var into_tick: float = weight * maxf(tick_seconds, 0.0)
	if not placed and _has_view and into_tick > 0.0 and frame_seconds > into_tick:
		# The frame began before this pair of states was the current one: the racer first came
		# to the place of `previous`, in the time before the tick boundary.
		advance(previous.route_id, previous.s, previous.lateral, previous.height,
				1.0 if previous.low_profile else 0.0, false, frame_seconds - into_tick,
				previous_fov)
		var boundary_cut: bool = _cut
		advance(current.route_id, lerpf(previous.s, current.s, weight),
				lerpf(previous.lateral, current.lateral, weight),
				lerpf(previous.height, current.height, weight),
				lerpf(1.0 if previous.low_profile else 0.0,
				1.0 if current.low_profile else 0.0, weight), false, into_tick,
				lerpf(previous_fov, current_fov, weight))
		_cut = _cut or boundary_cut
		return
	advance(current.route_id, lerpf(previous.s, current.s, weight),
			lerpf(previous.lateral, current.lateral, weight),
			lerpf(previous.height, current.height, weight),
			lerpf(1.0 if previous.low_profile else 0.0, 1.0 if current.low_profile else 0.0,
			weight), placed, frame_seconds, lerpf(previous_fov, current_fov, weight))


## One step of the camera to the racer state that the frame draws: route, metres along it,
## metres from its centreline, metres above its surface, and `low_share`, 0 for a standing and
## 1 for a sliding racer. `frame_seconds` is the time in which the racer came there from the
## state of the call before. The camera cuts if `placed` is true, on its first frame, on
## another route, if the racer is further back than before, and if it moved sideways faster
## than `placement_lateral_speed_mps`. In a frame without time the camera keeps its place
## behind the racer and the smoothing does not move. `fov_offset` is the widening of the field
## of view that the drawn state asks for (none with reduced motion).
func advance(route_id: int, s: float, lateral: float, height: float, low_share: float,
		placed: bool, frame_seconds: float, fov_offset: float = 0.0) -> void:
	var seconds: float = 0.0
	if is_finite(frame_seconds) and frame_seconds > 0.0:
		seconds = frame_seconds
	var lateral_target: float = lateral * _config.lateral_follow_share
	var lift_target: float = _lift_target(height, low_share)
	var fov_target: float = 0.0 if reduced_motion else fov_offset
	_cut = (placed or not _has_view or route_id != _route_id or s < _s - BACKWARD_EPSILON_M
			or absf(lateral - _racer_lateral)
			> _config.placement_lateral_speed_mps * seconds + LATERAL_EPSILON_M)
	if _cut:
		_lateral.snap(lateral_target)
		_lift.snap(lift_target)
		_fov.snap(fov_target)
	elif seconds > 0.0:
		_lateral.follow(lateral_target, _config.lateral_rate, seconds)
		_lift.follow(lift_target, _config.vertical_rate, seconds)
		_fov.follow(fov_target, _config.fov_rate, seconds)
	_has_view = true
	_route_id = route_id
	_s = s
	_racer_lateral = lateral
	_racer_height = height


## True if the last frame was a cut: the camera took its rest pose without smoothing.
func was_cut() -> bool:
	return _cut


## The camera in the world: behind and above the racer, looking along the route and pitched
## down. Before the first frame it stands at the start of the route.
func get_transform() -> Transform3D:
	var camera_s: float = get_camera_s()
	var frame: Transform3D = _course.centerline_transform(_route_id, camera_s)
	var origin: Vector3 = _course.to_world(_route_id, camera_s, get_camera_lateral(),
			get_camera_height())
	# The camera looks against its own z axis, which is the direction of travel of the frame.
	var pitched: Basis = frame.basis * Basis(Vector3.RIGHT,
			-deg_to_rad(_config.pitch_down_degrees))
	var shake: Vector2 = get_shake_offset()
	return Transform3D(pitched, origin + pitched.x * shake.x + pitched.y * shake.y)


## The vertical field of view in degrees: the data value, widened while a boost or an Overdrive
## runs (through its spring).
func get_fov() -> float:
	return _config.vertical_fov_degrees + _fov.position


## The widening of the field of view in degrees.
func get_fov_offset() -> float:
	return _fov.position


## The offset of the shake across (x) and up (y) in metres, in the axes of the camera: zero
## without a hit, before it is drawn, after `shake_seconds`, and with reduced motion or reduced
## effects. A function of the drawn time since the hit alone: `shake_amplitude_m` times
## (1 - t / T)^2, times a sine of each frequency, so it starts and ends at zero.
func get_shake_offset() -> Vector2:
	if reduced_motion or reduced_effects or is_nan(_hit_tick) or is_nan(_drawn_tick):
		return Vector2.ZERO
	var since: float = (_drawn_tick - _hit_tick) * _tick_seconds
	if since <= 0.0 or since >= _config.shake_seconds:
		return Vector2.ZERO
	var envelope: float = _config.shake_amplitude_m * pow(1.0 - since / _config.shake_seconds,
			2.0)
	return Vector2(sin(TAU * _config.shake_frequency_hz * since),
			sin(TAU * _config.shake_vertical_frequency_hz * since)) * envelope


## The point that the camera keeps in sight: `focus_height_m` above the feet of the racer as
## it was drawn. The collision avoidance shortens the line from here to the camera.
func get_focus_point() -> Vector3:
	return _course.to_world(_route_id, _s, _racer_lateral,
			maxf(_racer_height, 0.0) + _config.focus_height_m)


## Where the camera stands in track-local coordinates: the route, metres along it, metres from
## its centreline, and metres above its surface.
func get_route_id() -> int:
	return _route_id


func get_camera_s() -> float:
	return _s - _config.distance_behind_m


func get_camera_lateral() -> float:
	return _lateral.position


func get_camera_height() -> float:
	return _config.height_above_m + _lift.position


## How far the camera stands above (positive) or below its rest height.
func get_lift() -> float:
	return _lift.position


## The height that the camera goes to for a racer at `height` metres above the surface.
func _lift_target(height: float, low_share: float) -> float:
	if reduced_motion:
		return 0.0
	return (maxf(height, 0.0) * _config.jump_follow_share
			- _config.slide_drop_m * clampf(low_share, 0.0, 1.0))
