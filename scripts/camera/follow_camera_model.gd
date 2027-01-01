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
## fall, a route that no connector leads to) is not followed on the way: the camera cuts to its
## place there in one frame. A route change through a connector of the course (a fork, a merge,
## a drop; `RouteConnector`) is no placement: the racer keeps its place in the world, and the
## camera keeps its own. It remembers the last crossings (the trail) and stands
## `distance_behind_m` behind the racer along the way that the racer came, on the route before
## the connector until it has passed the point of the connector itself. The camera goes through
## a connector at the tick boundary at which the pair of states through it becomes the current
## one, in every cut of the time into frames (V4): the place of its lateral spring moves by the
## lateral shift of the lane map, so nothing steps, and its target by the share of that shift
## that it follows, so the target goes on evenly in the coordinates of the new route. It reads
## copies of state and writes none (layer rule R6). World positions come from
## `RaceCourse.centerline_transform` and `RaceCourse.to_world` alone.
##
## Heights and curves (TD-063). The height of the camera refers to the route surface under the
## racer, not under the camera, so a slope, a deck and a drop keep the framing. What the racer
## stands on (a ramp, a rail) is followed rigidly, the support; in the air the support stays at
## the height that the racer left (the floor) while the racer is above it and follows the racer
## below it, and the spring adds a share of the height above the floor. A landing on a support
## above the floor (a rail) moves the spring by the step, so nothing steps. On a course with
## curves the camera looks along the chord from its place to the centreline `look_ahead_m` ahead
## of the racer; after a connector that point moves from the route before to the new route while
## the camera passes the point of the connector. A level straight course is drawn as before.

## A racer whose position along the route is lower than in the frame before by more than this
## was put back; less is rounding.
const BACKWARD_EPSILON_M: float = 0.000001
## Sideways movement below this is rounding, also in a frame without time.
const LATERAL_EPSILON_M: float = 0.000001
## The index of no connector.
const NO_CONNECTOR: int = -1
## The crossings that the trail keeps at most; the camera stands 7 to 9 m behind, so it is
## behind the points of more than two of them only on a course with problems.
const TRAIL_SIZE: int = 4
## How far ahead of the racer the camera looks on a course with curves (TD-063): the chord from
## the camera to the centreline there gives its heading. Measured on the curves of the Phase 03
## course, the U05 S-curve and the F01 swing (V2 and V7, tests/camera/test_route_view.gd).
const LOOK_AHEAD_M: float = 25.0
## The share of the direction to that point in the heading; the rest is the direction from the
## camera to the centreline at the racer.
const LOOK_SHARE: float = 1.0
## A racer in the air this far before the start of a rail in its lane may land on it: the camera
## rises to the rail before the snap (TD-063).
const RAIL_LEAD_M: float = 6.0

## True: the camera makes no motion that the view does not need. It keeps its height in a
## jump and in a slide, keeps its field of view in a boost and does not shake; it still follows
## across the route and what the racer stands on, because the racer must stay in the picture.
var reduced_motion: bool = false
## True: no shake (MASTER 14: "camera shake", "reduced flashes/FX"; task 02-flow-hud-feedback).
var reduced_effects: bool = false
## The look-ahead of the heading on a course with curves, in metres (`LOOK_AHEAD_M`), and the
## share of its direction in the heading; the rest is the direction to the racer (`LOOK_SHARE`).
var look_ahead_m: float = LOOK_AHEAD_M
var look_share: float = LOOK_SHARE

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
## The trail: per crossing of a connector, oldest first, the route and the metres along it of
## the point of the connector on both sides, and the lateral shift of its lane map.
var _trail_from_route: PackedInt32Array = PackedInt32Array()
var _trail_from_s: PackedFloat64Array = PackedFloat64Array()
var _trail_to_route: PackedInt32Array = PackedInt32Array()
var _trail_to_s: PackedFloat64Array = PackedFloat64Array()
var _trail_shift: PackedFloat64Array = PackedFloat64Array()
## The support of the drawn racer: the rigid part of the height of the camera above the surface
## under the racer. The spring `_lift` adds the rest.
var _support: float = 0.0
## The last pair of states (route, metres along, height, mode of each), the floor of each, and the
## support and the height goal of the camera at the end of that pair.
var _pair_known: bool = false
var _key_previous: PackedFloat64Array = PackedFloat64Array()
var _key_current: PackedFloat64Array = PackedFloat64Array()
var _floor_previous: float = 0.0
var _floor_current: float = 0.0
var _support_end: float = 0.0
var _goal_end: float = 0.0
## A copy of the state `current` of the last pair and the widening of the field of view that it
## asked for: a frame that passed over the pair through a connector follows that pair first.
var _last_current: MotionState = MotionState.new()
var _last_fov: float = 0.0
## True if no route of the course has an elevation profile, or heading knots.
var _level: bool = true
var _straight: bool = true


func _init(config: FollowCameraConfig, course: RaceCourse) -> void:
	_config = config
	_course = course
	_level = course.elevation_s.is_empty() or course.elevation_m.is_empty()
	_straight = course.centerline_s.is_empty() or course.centerline_heading_deg.is_empty()
	for route: CourseRoute in course.routes:
		if route != null:
			_level = _level and (route.elevation_s.is_empty() or route.elevation_m.is_empty())
			_straight = _straight and (route.centerline_s.is_empty()
					or route.centerline_heading_deg.is_empty())


func get_config() -> FollowCameraConfig:
	return _config


## Forgets the view and the last hit: the next frame is a cut to the rest pose behind the racer.
func reset() -> void:
	_has_view = false
	_hit_tick = NAN
	_pair_known = false
	_floor_current = 0.0
	_clear_trail()


## True if the racer stands on something: the route surface, a ramp or a rail.
static func is_supported(motion: MotionState) -> bool:
	return (motion.mode == MotionState.Mode.GROUNDED or motion.mode == MotionState.Mode.SLIDING
			or motion.mode == MotionState.Mode.GRINDING)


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
## as it is drawn. If the step from `previous` to `current` put the racer somewhere (a route that
## no connector leads to, back along the route, or sideways faster than
## `placement_lateral_speed_mps`), the camera cuts to its place at `current`. A step through a
## connector is followed without a cut: `previous` is carried into the coordinates of the new
## route (`_carried`) and the racer taken between the two states as on one route (TD-063). The
## camera follows `previous` on the route before up to the tick boundary and goes through the
## connector there; a frame that passed over that pair of states follows it first.
## `previous_fov` and `current_fov` are the widening of the field of view that each state asks
## for, taken between them like the racer; `drawn_tick` is the drawn moment in race ticks (for
## the shake; `NAN`: no shake).
func follow_states(previous: MotionState, current: MotionState, fraction: float,
		tick_seconds: float, frame_seconds: float, previous_fov: float = 0.0,
		current_fov: float = 0.0, drawn_tick: float = NAN) -> void:
	var weight: float = clampf(fraction, 0.0, 1.0)
	var connector: int = NO_CONNECTOR
	if current.route_id != previous.route_id:
		connector = connector_between(previous.route_id, previous.s, current.route_id, current.s)
	var placed: bool = ((current.route_id != previous.route_id and connector == NO_CONNECTOR)
			or (connector == NO_CONNECTOR and current.s < previous.s)
			or absf(current.lateral - previous.lateral - connector_shift(connector))
			> _config.placement_lateral_speed_mps * tick_seconds)
	if placed:
		weight = 1.0
	var into_tick: float = weight * maxf(tick_seconds, 0.0)
	if not placed and connector == NO_CONNECTOR and _skipped_connector(previous) != NO_CONNECTOR:
		# The frame passed over the pair of states through a connector (it is longer than a tick):
		# that pair is followed first, to its end, so the camera goes through the connector at the
		# same tick boundary as in every other cut of the time into frames (V4).
		var last: MotionState = MotionState.new()
		last.copy_from(_last_current)
		follow_states(last, previous, 1.0, tick_seconds, maxf(frame_seconds - into_tick, 0.0),
				_last_fov, previous_fov, drawn_tick - weight)
		frame_seconds = minf(frame_seconds, into_tick)
	_drawn_tick = drawn_tick
	_tick_seconds = tick_seconds
	# Through a connector the state `previous` is carried into the coordinates of the route of
	# `current` (its lane map and the drop of its surface), so the racer is taken between the two
	# states as on one route and the path does not depend on the frame interval (V4).
	var before: MotionState = (previous if connector == NO_CONNECTOR or placed
			else _carried(previous, connector))
	var carried: float = 0.0 if connector == NO_CONNECTOR else _drop_of(connector)
	# The camera still stands on the route before the connector: it follows `previous` there up to
	# the tick boundary and goes through the connector at it.
	var crossing: bool = (connector != NO_CONNECTOR and not placed and _has_view
			and _route_id == previous.route_id)
	var follows: bool = _read_floors(previous, current, connector)
	_last_current.copy_from(current)
	_last_fov = current_fov
	# The support of the state `previous` as the end of the last pair and as the start of this
	# one differ only after a landing on a support above the floor: the spring takes the step.
	# Across a connector the end of the last pair is carried over by the drop of its surface.
	var start_support: float = _drawn_support(before, current, 0.0)
	var start_goal: float = _drawn_goal(before, current, 0.0)
	var step: float = 0.0
	if follows:
		step = start_support - (_support_end + carried)
		start_support = _support_end + carried
		start_goal = _goal_end + carried
	var support: float = _drawn_support(before, current, weight)
	var goal: float = _drawn_goal(before, current, weight)
	_support_end = _drawn_support(before, current, 1.0)
	_goal_end = _drawn_goal(before, current, 1.0)
	var low_before: float = 1.0 if previous.low_profile else 0.0
	var low_now: float = 1.0 if current.low_profile else 0.0
	if (not placed and _has_view and frame_seconds > into_tick
			and (into_tick > 0.0 or crossing)):
		# The frame began before this pair of states was the current one: the racer first came
		# to the place of `previous`, in the time before the tick boundary. Before a connector
		# that place is on the route before it, where the surface lies `carried` higher.
		var first: MotionState = previous if crossing else before
		var lift: float = carried if crossing else 0.0
		advance(first.route_id, first.s, first.lateral, first.height, low_before, false,
				frame_seconds - into_tick, previous_fov, start_support - lift, start_goal - lift)
		var boundary_cut: bool = _cut
		_rebase(step)
		advance(current.route_id, lerpf(before.s, current.s, weight),
				lerpf(before.lateral, current.lateral, weight),
				lerpf(before.height, current.height, weight), lerpf(low_before, low_now, weight),
				false, into_tick, lerpf(previous_fov, current_fov, weight), support, goal)
		_cut = _cut or boundary_cut
		return
	if not placed and _has_view:
		_rebase(step)
	advance(current.route_id, lerpf(before.s, current.s, weight),
			lerpf(before.lateral, current.lateral, weight),
			lerpf(before.height, current.height, weight), lerpf(low_before, low_now, weight),
			placed, frame_seconds, lerpf(previous_fov, current_fov, weight), support, goal)


## One step of the camera to the racer state that the frame draws: route, metres along it,
## metres from its centreline, metres above its surface, and `low_share`, 0 for a standing and
## 1 for a sliding racer. `frame_seconds` is the time in which the racer came there from the
## state of the call before. The camera cuts if `placed` is true, on its first frame, on
## another route that no connector leads to from the place before, if the racer is further back
## than before, and if it moved sideways faster than `placement_lateral_speed_mps`; a route
## change through a connector is measured in the coordinates of the new route (`connector_between`).
## In a frame without time the camera keeps its place behind the racer and the smoothing does
## not move. `fov_offset` is the widening of the field of view that the drawn state asks for
## (none with reduced motion). `support` is the rigid part of the height of the camera above the
## surface under the racer and `goal` the height that it goes to (`NAN`: a share of `height`,
## for a racer that stands on nothing and left the surface); `follow_states` gives both.
func advance(route_id: int, s: float, lateral: float, height: float, low_share: float,
		placed: bool, frame_seconds: float, fov_offset: float = 0.0, support: float = 0.0,
		goal: float = NAN) -> void:
	var seconds: float = 0.0
	if is_finite(frame_seconds) and frame_seconds > 0.0:
		seconds = frame_seconds
	if _has_view and not placed and route_id != _route_id:
		var crossing: int = connector_between(_route_id, _s, route_id, s)
		if crossing != NO_CONNECTOR:
			_cross(crossing)
	var lateral_target: float = lateral * _config.lateral_follow_share
	var lift_target: float = (_lift_target(height, low_share) if is_nan(goal) else goal) - support
	_support = support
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
	# After a cut the camera stands behind the new place; once it has passed the point of the
	# last crossing, it stands on the route of the racer and the trail is over.
	if _cut or (not _trail_to_s.is_empty()
			and get_camera_s() >= _trail_to_s[_trail_to_s.size() - 1]):
		_clear_trail()


## True if the last frame was a cut: the camera took its rest pose without smoothing.
func was_cut() -> bool:
	return _cut


## The index of the connector of the course that takes a racer from `from_s` on `from_route` to
## `to_s` on `to_route`: its point lies at or after `from_s`, and `from_s` carried over to the
## target route lies at or before `to_s`. `NO_CONNECTOR` if none does.
func connector_between(from_route: int, from_s: float, to_route: int, to_s: float) -> int:
	for index: int in _course.connectors.size():
		var connector: RouteConnector = _course.connectors[index]
		if (connector != null and connector.from_route == from_route
				and connector.to_route == to_route and not connector.from_lanes.is_empty()
				and not connector.to_lanes.is_empty()
				and from_s <= connector.from_s + BACKWARD_EPSILON_M
				and connector.to_s + (from_s - connector.from_s) <= to_s + BACKWARD_EPSILON_M):
			return index
	return NO_CONNECTOR


## What the lane map of a connector adds to the lateral position of a racer that it takes (the
## arithmetic of `RouteNetwork`); 0 for `NO_CONNECTOR`.
func connector_shift(index: int) -> float:
	if index == NO_CONNECTOR:
		return 0.0
	var connector: RouteConnector = _course.connectors[index]
	return (_course.lane_center_on(connector.to_route, connector.to_lanes[0])
			- _course.lane_center_on(connector.from_route, connector.from_lanes[0]))


## Where the camera stands along the way that the racer came: the route, metres along it and
## metres from its centreline. Without a crossing behind it, the route of the racer,
## `get_camera_s` and `get_camera_lateral`; behind the point of a crossing, the route before it.
func get_camera_place() -> PackedFloat64Array:
	var route_id: int = _route_id
	var camera_s: float = get_camera_s()
	var lateral: float = get_camera_lateral()
	var index: int = _trail_to_route.size() - 1
	while index >= 0 and route_id == _trail_to_route[index] and camera_s < _trail_to_s[index]:
		camera_s = _trail_from_s[index] - (_trail_to_s[index] - camera_s)
		lateral -= _trail_shift[index]
		route_id = _trail_from_route[index]
		index -= 1
	return PackedFloat64Array([route_id, camera_s, lateral])


## The camera in the world: behind and above the racer along the way it came (`get_camera_place`),
## looking along the route and pitched down. Before the first frame it stands at the start of
## the route.
func get_transform() -> Transform3D:
	var origin: Vector3 = Vector3.ZERO
	var heading: Basis = Basis.IDENTITY
	if _straight:
		var place: PackedFloat64Array = get_camera_place()
		var camera_route: int = int(place[0])
		var camera_s: float = place[1]
		var frame: Transform3D = _course.centerline_transform(camera_route, camera_s)
		origin = _course.to_world(camera_route, camera_s, place[2], get_camera_height())
		if not _level:
			# The height refers to the surface under the racer, not under the camera.
			origin.y += _course.centerline_transform(_route_id, _s).origin.y - frame.origin.y
		heading = frame.basis
	else:
		# On a course with curves the camera stands behind the racer along its own heading, at
		# its lateral place relative to the racer, so a curve keeps the framing of a straight.
		var racer: Transform3D = _course.centerline_transform(_route_id, _s)
		heading = _look_basis(racer)
		origin = (racer.origin + racer.basis.x * _racer_lateral
				+ heading.z * _config.distance_behind_m
				+ heading.x * (get_camera_lateral() - _racer_lateral)
				+ Vector3.UP * get_camera_height())
	# The camera looks against its own z axis, which is the direction of travel of the frame.
	var pitched: Basis = heading * Basis(Vector3.RIGHT,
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
	return _config.height_above_m + get_lift()


## How far the camera stands above (positive) or below its rest height over the surface under
## the racer: the support and the spring.
func get_lift() -> float:
	return _support + _lift.position


## The rigid part of `get_lift`: what the racer stands on, or the floor that it left.
func get_support() -> float:
	return _support


## The racer went through connector `index` since the last frame: its place before is carried
## over to the target route, the place of the lateral spring moves by the shift of the lane map
## (so the camera keeps its place in the world) and its target by the share of that shift that
## the camera follows (so the target of the racer there is where it was, in the coordinates of
## the new route), and the crossing joins the trail.
func _cross(index: int) -> void:
	var connector: RouteConnector = _course.connectors[index]
	var shift: float = connector_shift(index)
	_s = connector.to_s + (_s - connector.from_s)
	_racer_lateral += shift
	_lateral.position += shift
	_lateral.target += shift * _config.lateral_follow_share
	_route_id = connector.to_route
	if _trail_to_route.size() >= TRAIL_SIZE:
		_trail_from_route.remove_at(0)
		_trail_from_s.remove_at(0)
		_trail_to_route.remove_at(0)
		_trail_to_s.remove_at(0)
		_trail_shift.remove_at(0)
	_trail_from_route.append(connector.from_route)
	_trail_from_s.append(connector.from_s)
	_trail_to_route.append(connector.to_route)
	_trail_to_s.append(connector.to_s)
	_trail_shift.append(shift)


## The connector through which the racer went from the state `current` of the last pair to
## `previous`, if the last frame drew that pair on the route before (a frame passed over the pair
## of states through the connector); `NO_CONNECTOR` if not.
func _skipped_connector(previous: MotionState) -> int:
	if (not _has_view or not _pair_known or _last_current.route_id == previous.route_id
			or _route_id != _last_current.route_id):
		return NO_CONNECTOR
	return connector_between(_last_current.route_id, _last_current.s, previous.route_id,
			previous.s)


func _clear_trail() -> void:
	_trail_from_route.clear()
	_trail_from_s.clear()
	_trail_to_route.clear()
	_trail_to_s.clear()
	_trail_shift.clear()


## The height that the camera goes to for a racer at `height` metres above the surface.
func _lift_target(height: float, low_share: float) -> float:
	if reduced_motion:
		return 0.0
	return (maxf(height, 0.0) * _config.jump_follow_share
			- _config.slide_drop_m * clampf(low_share, 0.0, 1.0))


## Reads the floors of a pair of states: the height of what a state stands on, or for a state in
## the air the floor of the state before it (moved by the drop of a connector). Returns true if
## the pair follows the pair of the last frame (its `previous` is that `current`).
func _read_floors(previous: MotionState, current: MotionState, connector: int) -> bool:
	var key_previous: PackedFloat64Array = _key_of(previous)
	var key_current: PackedFloat64Array = _key_of(current)
	if _pair_known and key_previous == _key_previous and key_current == _key_current:
		return false
	var follows: bool = _pair_known and key_previous == _key_current
	var floor_previous: float = _floor_current
	if is_supported(previous):
		floor_previous = maxf(previous.height, 0.0)
	# Both floors are kept in the coordinates of the route of `current`.
	if connector != NO_CONNECTOR:
		floor_previous += _drop_of(connector)
	var floor_current: float = floor_previous
	if is_supported(current):
		floor_current = maxf(current.height, 0.0)
	_pair_known = true
	_key_previous = key_previous
	_key_current = key_current
	_floor_previous = floor_previous
	_floor_current = floor_current
	return follows


## How far the surface at the point of connector `index` lies above the surface after it: the
## height of the route before over the route after (0 where the routes meet on one level).
func _drop_of(index: int) -> float:
	var connector: RouteConnector = _course.connectors[index]
	return (_course.centerline_transform(connector.from_route, connector.from_s).origin.y
			- _course.centerline_transform(connector.to_route, connector.to_s).origin.y)


## A copy of a state before connector `index` in the coordinates of the route after it: metres
## along and across carried over by the lane map, the height above the surface by the drop.
func _carried(motion: MotionState, index: int) -> MotionState:
	var connector: RouteConnector = _course.connectors[index]
	var carried: MotionState = MotionState.new()
	carried.copy_from(motion)
	carried.route_id = connector.to_route
	carried.s = connector.to_s + (motion.s - connector.from_s)
	carried.lateral = motion.lateral + connector_shift(index)
	carried.height = motion.height + _drop_of(index)
	return carried


static func _key_of(motion: MotionState) -> PackedFloat64Array:
	return PackedFloat64Array([motion.route_id, motion.s, motion.height, motion.mode])


## The floor of the drawn racer between the states of the pair. In a landing it stays the floor
## of the flight until the next pair.
func _drawn_floor(previous: MotionState, current: MotionState, weight: float) -> float:
	if not is_supported(previous) and is_supported(current):
		return _floor_previous
	return lerpf(_floor_previous, _floor_current, weight)


## The support of the drawn racer: its height while both states stand on something, else the
## floor while the racer is above it and the racer itself below it.
func _drawn_support(previous: MotionState, current: MotionState, weight: float) -> float:
	var height: float = maxf(lerpf(previous.height, current.height, weight), 0.0)
	if is_supported(previous) and is_supported(current):
		return height
	return minf(_drawn_floor(previous, current, weight), height)


## The height that the camera goes to above its rest height for the drawn racer: the support
## and a slide, or in the air the larger of the support and `jump_follow_share` of the height.
func _drawn_goal(previous: MotionState, current: MotionState, weight: float) -> float:
	if reduced_motion:
		return _drawn_support(previous, current, weight)
	var height: float = maxf(lerpf(previous.height, current.height, weight), 0.0)
	var drop: float = _config.slide_drop_m * clampf(lerpf(
			1.0 if previous.low_profile else 0.0, 1.0 if current.low_profile else 0.0, weight),
			0.0, 1.0)
	if is_supported(previous) and is_supported(current):
		return height - drop
	var goal: float = maxf(height * _config.jump_follow_share,
			minf(_drawn_floor(previous, current, weight), height))
	if not _course.rails.is_empty():
		goal = maxf(goal, _rail_below(current.route_id,
				lerpf(previous.s, current.s, weight) if previous.route_id == current.route_id
				else current.s, lerpf(previous.lateral, current.lateral, weight)
				if previous.route_id == current.route_id else current.lateral, height))
	return goal - drop


## The top of a rail that a racer in the air at this place can land on: in the lane of the rail,
## from `RAIL_LEAD_M` before its start to its end, and not further below the rail than its
## entry tolerance. 0 if there is none. The camera rises to it before the snap (TD-063).
func _rail_below(route_id: int, s: float, lateral: float, height: float) -> float:
	var top: float = 0.0
	for rail: GrindRail in _course.rails:
		if (rail == null or rail.route_id != route_id or s < rail.start_s - RAIL_LEAD_M
				or s > rail.end_s or absf(lateral - _course.lane_center_on(route_id, rail.lane))
				> 0.5 * _course.lane_width_m):
			continue
		var rail_top: float = rail.height_at(clampf(s, rail.start_s, rail.end_s))
		if height + rail.entry_height_tolerance_m >= rail_top:
			top = maxf(top, rail_top)
	return top


## The support stepped by `step` at a tick boundary: the spring takes the step, so the camera
## keeps its place.
func _rebase(step: float) -> void:
	if step == 0.0:
		return
	_lift.position -= step
	_lift.target -= step
	_support += step


## The heading of the camera on a course with curves: `look_share` of the chord from the
## centreline at the racer (`racer`) to the centreline `look_ahead_m` ahead of it, continued over
## the merge at the end of a branch, and the rest the heading of the route at the racer. While
## the camera stands behind the point of the newest crossing, the point ahead moves from the
## route before the connector to the new route.
func _look_basis(racer: Transform3D) -> Basis:
	var start: Vector3 = racer.origin
	var ahead: Vector3 = _route_point(_route_id, _s + look_ahead_m)
	var newest: int = _trail_to_route.size() - 1
	if newest >= 0:
		var along: float = _s - _trail_to_s[newest]
		var blend: float = clampf(along / maxf(_config.distance_behind_m, LATERAL_EPSILON_M),
				0.0, 1.0)
		if blend < 1.0:
			# Both ends of the chord go from the route before the connector to the new one, so the
			# heading does not step where the centrelines of the two routes lie apart.
			var old_s: float = _trail_from_s[newest] + along
			start = _route_point(_trail_from_route[newest], old_s).lerp(start, blend)
			ahead = _route_point(_trail_from_route[newest], old_s + look_ahead_m).lerp(ahead, blend)
	var chord: Vector2 = Vector2(ahead.x - start.x, ahead.z - start.z)
	if chord.is_zero_approx():
		return racer.basis
	var way: Vector2 = (Vector2(-racer.basis.z.x, -racer.basis.z.z) * (1.0 - look_share)
			+ chord.normalized() * look_share)
	return Basis(Vector3.UP, -atan2(way.x, -way.y))


## The centreline of a route at `s` in the world. Beyond the end of a branch it goes on along the
## route that the connector at its end leads to, at the place of the branch centreline on that
## route (the lateral shift of the lane map), so the point does not jump where it passes the end.
func _route_point(route_id: int, s: float) -> Vector3:
	if route_id > 0 and route_id <= _course.routes.size() and _course.routes[route_id - 1] != null:
		if s > _course.routes[route_id - 1].length_m:
			for index: int in _course.connectors.size():
				var connector: RouteConnector = _course.connectors[index]
				if (connector != null and connector.kind != RouteConnector.Kind.FORK
						and connector.from_route == route_id and not connector.from_lanes.is_empty()
						and not connector.to_lanes.is_empty()):
					return _course.to_world(connector.to_route,
							connector.to_s + (s - connector.from_s), connector_shift(index), 0.0)
	return _course.centerline_transform(route_id, s).origin
