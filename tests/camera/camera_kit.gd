extends RefCounted
## Helper of the camera suites (docs/plans/PHASE_01.md section 4.3). Bound by path:
## `preload("res://tests/camera/camera_kit.gd")`.
##
## It records the motion states of one race on the greybox course per speed (12 and 18 m/s,
## set through the base speed of the tunables, at the tick rate of the data): a sweep over all
## five lanes, a jump, one lane change, a slide, a minor hit, a fall and a major hit. Then it
## replays windows of that recording through a `FollowCameraModel` with the frame intervals
## 1/60, 1/120 and 1/165 s and one seeded irregular sequence, with the arithmetic of
## `SimulationDriver.advance`. Recordings and replays are made once and kept (static), because
## every test runs on a fresh suite: the suites only read them.
##
## The racer of a recording is driven by presses that depend on its state alone: first by the
## fixed plan of `_plan_press` (positions along the route that hold at both speeds), then by
## the recording pilot of tests/race, which is blind to the gap and to the scheduled blocker.
##
## A third recording per speed flies the marked launch of the greybox course (TD-050): the
## racer is placed before its ramp and runs without a press over the lip, through the air and
## onto the landing surface (`launch_recording`, window `WINDOW_LAUNCH`, measured by
## tests/camera/test_launch_view.gd).

const RaceKit := preload("res://tests/race/race_kit.gd")
const Pilot := preload("res://tests/race/recording_pilot.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")

const CONFIG_PATH: String = "res://resources/camera/follow_camera_config.tres"
const SPEEDS: Array[float] = [12.0, 18.0]
## Width divided by height of the viewport of the comparison captures (1920x1080, 1280x720).
const ASPECT: float = 16.0 / 9.0
const SEQUENCE_60: String = "1/60 s"
const SEQUENCE_120: String = "1/120 s"
const SEQUENCE_165: String = "1/165 s"
const SEQUENCE_IRREGULAR: String = "irregular"
const SEQUENCES: Array[String] = [SEQUENCE_60, SEQUENCE_120, SEQUENCE_165, SEQUENCE_IRREGULAR]
## The irregular sequence: intervals drawn evenly from this range by a generator with this seed.
const IRREGULAR_SEED: int = 20261224
const IRREGULAR_MIN_SECONDS: float = 1.0 / 240.0
const IRREGULAR_MAX_SECONDS: float = 1.0 / 40.0
const WINDOW_MOVES: String = "moves"
const WINDOW_MINOR: String = "minor"
const WINDOW_FALL: String = "fall"
const WINDOW_MAJOR: String = "major"
## The window of the second recording (`placement_recording`): a crash into a blocker that
## stands still, after which the racer is put into the lane beside it.
const WINDOW_PLACEMENT: String = "placement"
const WINDOWS: Array[String] = [
	WINDOW_MOVES, WINDOW_MINOR, WINDOW_FALL, WINDOW_MAJOR, WINDOW_PLACEMENT,
]
const RECOVERY_WINDOWS: Array[String] = [
	WINDOW_MINOR, WINDOW_FALL, WINDOW_MAJOR, WINDOW_PLACEMENT,
]
## The window of the third recording (`launch_recording`): from the placement before the ramp to
## `LAUNCH_TAIL_SECONDS` after the landing. It is not one of `WINDOWS`.
const WINDOW_LAUNCH: String = "launch"
## The marks of the launch recording: the first state on the ramp, the first in the air beyond
## its lip, the highest one of the flight and the first on the ground again.
const MARK_RAMP: String = "ramp"
const MARK_TAKE_OFF: String = "take_off"
const MARK_APEX: String = "apex"
const MARK_LAUNCH_LAND: String = "launch_land"
const LAUNCH_MARKS: Array[String] = [MARK_RAMP, MARK_TAKE_OFF, MARK_APEX, MARK_LAUNCH_LAND]
const LAUNCH_TAIL_SECONDS: float = 1.0
## The events of a recording: the index of the first state that shows each of them.
const MARK_SWEEP_START: String = "sweep_start"
const MARK_SWEEP_END: String = "sweep_end"
const MARK_JUMP_START: String = "jump_start"
const MARK_JUMP_LAND: String = "jump_land"
const MARK_LANE_START: String = "lane_start"
const MARK_LANE_END: String = "lane_end"
const MARK_SLIDE_START: String = "slide_start"
const MARK_SLIDE_END: String = "slide_end"
const MARK_MINOR: String = "minor"
const MARK_FALL: String = "fall"
const MARK_MAJOR: String = "major"
## The first state in which the racer has stood up after the crash.
const MARK_MAJOR_END: String = "major_end"
const MARKS: Array[String] = [
	MARK_SWEEP_START, MARK_SWEEP_END, MARK_JUMP_START, MARK_JUMP_LAND, MARK_LANE_START,
	MARK_LANE_END, MARK_SLIDE_START, MARK_SLIDE_END, MARK_MINOR, MARK_FALL, MARK_MAJOR,
	MARK_MAJOR_END,
]
const PLACEMENT_MARKS: Array[String] = [MARK_MAJOR, MARK_MAJOR_END]
## The course of the second recording: the lanes and the tunables of the greybox course, no
## hazard but one copy of its scheduled blocker that stands still, in the start lane.
const PLACEMENT_BLOCKER_KEY: String = "T"
const PLACEMENT_ROW_S: float = 60.0
const PLACEMENT_CHECKPOINTS: PackedFloat64Array = [100.0]
const PLACEMENT_FINISH_S: float = 160.0
## V7: a hazard counts while its near face is this far ahead of the racer, and the surface
## from here to there ahead of the racer.
const HAZARD_NEAR_M: float = 2.0
const HAZARD_FAR_M: float = 27.0
const SURFACE_NEAR_M: float = 10.0
const SURFACE_FAR_M: float = 80.0

const SLOT: int = 0
const PILOT_SEED: int = 20261224
const HOME_LANE: int = 2
## The gap of row 300 and the scheduled blocker of row 424: the pilot does not see them.
const GAP_PROXY_ID: int = 142
const MOVING_PROXY_ID: int = 202
## The plan of the first part of a recording, in metres along the route. The stretches hold at
## 12 and at 18 m/s: every lane is free up to row 40 (lane 2 alone has a hazard there), lane 4
## up to row 80, lane 3 from row 60 to row 120, where its low barricade gives the minor hit.
## The jump starts as soon as the sweep is over, the lane change behind the overhead sign that
## row 60 has in lane 3.
const JUMP_FROM_S: float = 30.0
const LANE_CHANGE_FROM_S: float = 61.0
const SLIDE_FROM_S: float = 66.0
const LEFT_LANE: int = 0
const RIGHT_LANE: int = 4
const SLIDE_LANE: int = 3
## Time around the events of a window, in seconds.
const LEAD_SECONDS: float = 0.25
const SETTLE_SECONDS: float = 0.7
const RECOVERY_LEAD_SECONDS: float = 0.5
const RECOVERY_TAIL_SECONDS: float = 1.0
const FALL_TAIL_SECONDS: float = 2.0
## A racer that moves this far sideways within one tick was placed.
const PLACED_M: float = 1.0
## A racer this near to its base speed runs at it.
const SPEED_EPSILON_MPS: float = 0.000001
const STAGE_WAIT_SPEED: int = 0
const STAGE_SWEEP_LEFT: int = 1
const STAGE_SWEEP_RIGHT: int = 2
const STAGE_JUMP: int = 3
const STAGE_LANE: int = 4
const STAGE_SLIDE: int = 5
const STAGE_MINOR: int = 6
const STAGE_PILOT: int = 7

## V3: the camera has settled when it is this near to its final place. The plan gives the time
## (`SETTLE_LIMIT_SECONDS`) and no distance: 0.02 m is about two pixels of a picture of 1080
## lines at the distance of the racer.
const SETTLED_M: float = 0.02
const SETTLE_LIMIT_SECONDS: float = 0.5
## What the sum of the frame intervals may miss of a time, in seconds.
const TIME_EPSILON: float = 0.000000001
## A frame this near to a frame of the reference path (in its intervals) is compared with it.
const PATH_EPSILON: float = 0.000001
## What a step of the camera may exceed its limit by: rounding.
const STEP_EPSILON_M: float = 0.000001

static var _recordings: Dictionary[float, Recording] = {}
static var _placements: Dictionary[float, Recording] = {}
static var _launches: Dictionary[float, Recording] = {}
static var _launch_facts: Dictionary[String, LaunchFacts] = {}
static var _replays: Dictionary[String, Replay] = {}
static var _view_facts: Dictionary[String, ViewFacts] = {}
static var _motion_facts: Dictionary[String, MotionFacts] = {}
static var _path_facts: Dictionary[String, PathFacts] = {}
static var _step_facts: Dictionary[String, StepFacts] = {}
static var _feedback_replays: Dictionary[String, Replay] = {}
static var _feedback_views: Dictionary[String, ViewFacts] = {}


## The motion states of one race, and where its events are.
class Recording extends RefCounted:
	var speed: float = 0.0
	var tick_seconds: float = 0.0
	var start_tick: int = 0
	var course: RaceCourse = null
	var params: MovementParams = null
	var field: HazardField = null
	## `states[i]` is the motion of the racer after `i` steps; the driver draws it at the time
	## `(i + 1) * tick_seconds`, one tick late.
	var states: Array[MotionState] = []
	var marks: Dictionary[String, int] = {}
	## Per window: the indices of its first and of its last current state.
	var windows: Dictionary[String, Vector2i] = {}
	var problems: PackedStringArray = PackedStringArray()
	## The box around the standing proxies of each row, in the order of the rows: it holds each
	## of them, from the surface to the top of the highest one.
	var row_s_min: PackedFloat64Array = PackedFloat64Array()
	var row_s_max: PackedFloat64Array = PackedFloat64Array()
	var row_lateral_min: PackedFloat64Array = PackedFloat64Array()
	var row_lateral_max: PackedFloat64Array = PackedFloat64Array()
	var row_top: PackedFloat64Array = PackedFloat64Array()
	## The near face of the proxy of the row that lies furthest along the route.
	var row_near_max: PackedFloat64Array = PackedFloat64Array()
	## The eight corners of the box of each row in the world.
	var row_corners: Array[PackedVector3Array] = []
	## The places in the hazard field of the proxies that move.
	var moving: PackedInt32Array = PackedInt32Array()

	## The time at which the driver draws the state with the given index.
	func drawn_seconds(state_index: int) -> float:
		return float(state_index + 1) * tick_seconds


## The frames of one replay: per frame its time since the first tick of the race, the index
## of the current state, the interpolation fraction, and what the camera model gave.
class Replay extends RefCounted:
	var source: Recording = null
	var config: FollowCameraConfig = null
	var times: PackedFloat64Array = PackedFloat64Array()
	var ticks: PackedInt32Array = PackedInt32Array()
	var fractions: PackedFloat64Array = PackedFloat64Array()
	var transforms: Array[Transform3D] = []
	var fovs: PackedFloat64Array = PackedFloat64Array()
	## Where the camera stands in track-local metres: along the route, from its centreline, and
	## above its rest height.
	var route_s: PackedFloat64Array = PackedFloat64Array()
	var laterals: PackedFloat64Array = PackedFloat64Array()
	var lifts: PackedFloat64Array = PackedFloat64Array()
	var cuts: PackedByteArray = PackedByteArray()
	## The offset of the hit shake in each frame, across and up in metres (task
	## 02-flow-hud-feedback; zero in a replay without feedback).
	var shakes: PackedVector2Array = PackedVector2Array()

	func size() -> int:
		return times.size()


## What one replay shows of the racer, of the surface and of the hazards (V2, V5 and V7). A
## margin is the distance of a point from the nearest edge of the viewport as a share of its
## width or of its height; below zero the point lies outside, and a point that is not in front
## of the camera has the margin -INF.
class ViewFacts extends RefCounted:
	var frames: int = 0
	## Frames with the racer on the ground: the range of the places of its feet, of the centre
	## of its volume and of the top of its head (x share, y share from the top).
	var ground_frames: int = 0
	var ground_x_min: float = INF
	var ground_x_max: float = -INF
	var ground_y_min: float = INF
	var ground_y_max: float = -INF
	## Frames with the racer in the air: the smallest distance of a corner of its box from an
	## edge of the viewport, in heights of the viewport.
	var air_frames: int = 0
	var air_margin: float = INF
	## Every frame: the smallest margin of the corners of the racer box, and the frames in
	## which one of them lay outside.
	var racer_margin: float = INF
	var racer_outside_frames: int = 0
	## The same for the surface from 10 m to 80 m ahead of the racer, across all lanes.
	var surface_margin: float = INF
	var surface_outside_frames: int = 0
	## The same for the hazard boxes 2 m to 27 m ahead of the racer; `hazard_frames` had at
	## least one, `hazard_boxes` counts every box in every frame.
	var hazard_frames: int = 0
	var hazard_boxes: int = 0
	var hazard_margin: float = INF
	var hazard_outside_frames: int = 0
	## The time of the first frame in which something lay outside; -1 if there is none.
	var first_outside_seconds: float = -1.0


## How the camera of one replay of the window `moves` behaves in the jump, in the slide and
## after the lane changes (V3). Lengths in metres.
class MotionFacts extends RefCounted:
	## The largest height of the racer in its jump.
	var apex: float = 0.0
	## The camera from the take-off to the slide: its largest distance from its rest height.
	var jump_rise: float = 0.0
	## After the landing: how far it sank below its rest height, and its largest distance from
	## the rest height from `SETTLE_LIMIT_SECONDS` after the landing to the slide.
	var landing_overshoot: float = 0.0
	var landing_rest: float = 0.0
	var landing_rest_frames: int = 0
	## The largest change of the camera height from the start of the slide to the end.
	var slide_change: float = 0.0
	var slide_frames: int = 0
	## After the single lane change and after the sweep over all lanes: how far the camera went
	## past its final place, and its largest distance from it from `SETTLE_LIMIT_SECONDS` after
	## the racer arrived to the next move.
	var lane_overshoot: float = 0.0
	var lane_rest: float = 0.0
	var lane_rest_frames: int = 0
	var sweep_overshoot: float = 0.0
	var sweep_rest: float = 0.0
	var sweep_rest_frames: int = 0


## How the camera of one replay of the window `launch` follows the flight (V3). Lengths in
## metres above the route surface.
class LaunchFacts extends RefCounted:
	## The height of the racer at the apex of its flight.
	var apex: float = 0.0
	## The largest distance of the camera from its rest height, over the whole window: on the
	## ramp, in the air and after the landing.
	var rise: float = 0.0
	## After the landing: how far the camera sank below its rest height, and its largest distance
	## from it from `SETTLE_LIMIT_SECONDS` after the landing to the end of the window.
	var landing_overshoot: float = 0.0
	var landing_rest: float = 0.0
	var landing_rest_frames: int = 0
	## Frames that draw the state of the apex.
	var apex_frames: int = 0


## How far the camera path of one replay lies from the path of the replay at 1/120 s, sampled
## at the times of its own frames (V4).
class PathFacts extends RefCounted:
	var frames: int = 0
	var position_m: float = 0.0
	var angle_degrees: float = 0.0
	## The largest difference of the field of view, in degrees.
	var fov_degrees: float = 0.0
	## The time of the frame with the largest distance.
	var worst_seconds: float = -1.0


## Where the camera path of one replay is not continuous (V5). A frame is a step frame if the
## camera moved further since the frame before than a racer can move in that time: backwards,
## forwards faster than the speed of the recording, or across and up faster than a lane change.
class StepFacts extends RefCounted:
	## Frames after the first that the model called a cut.
	var cut_frames: int = 0
	var first_cut: int = -1
	var last_cut: int = -1
	var step_frames: int = 0
	var first_step: int = -1
	## The fastest move of the camera in a frame that is no step frame, in metres per second.
	var forward_mps: float = 0.0
	var side_mps: float = 0.0
	## In the first cut frame: how far the camera stands from its rest place behind the racer.
	var cut_rest_error_m: float = 0.0


static func load_config() -> FollowCameraConfig:
	return load(CONFIG_PATH) as FollowCameraConfig


## The recording of the race on the greybox course at one speed of `SPEEDS`.
static func recording(speed: float) -> Recording:
	if not _recordings.has(speed):
		_recordings[speed] = _record(speed)
	return _recordings[speed]


## The second recording at one speed: a racer that runs without a press into a blocker that
## stands still, waits, and is put into the lane beside it (the safe placement). The blocker
## of the greybox course that causes a major hit moves, and has moved on when the racer stands
## up: there the racer keeps its lane.
static func placement_recording(speed: float) -> Recording:
	if not _placements.has(speed):
		_placements[speed] = _record_placement(speed)
	return _placements[speed]


## The third recording at one speed: the flight over the marked launch of the greybox course.
static func launch_recording(speed: float) -> Recording:
	if not _launches.has(speed):
		_launches[speed] = _record_launch(speed)
	return _launches[speed]


## The recording that a window belongs to.
static func recording_of(speed: float, window: String) -> Recording:
	if window == WINDOW_LAUNCH:
		return launch_recording(speed)
	return placement_recording(speed) if window == WINDOW_PLACEMENT else recording(speed)


## How the camera follows the flight of the window `launch`.
static func launch_facts(speed: float, sequence: String) -> LaunchFacts:
	var key: String = "%s|%s" % [speed, sequence]
	if not _launch_facts.has(key):
		_launch_facts[key] = _measure_launch(replay(speed, WINDOW_LAUNCH, sequence))
	return _launch_facts[key]


## The replay of one window of a recording at a speed with one frame sequence.
static func replay(speed: float, window: String, sequence: String,
		reduced_motion: bool = false) -> Replay:
	var key: String = "%s|%s|%s|%s" % [speed, window, sequence, reduced_motion]
	if not _replays.has(key):
		_replays[key] = _replay(recording_of(speed, window), window, sequence, reduced_motion)
	return _replays[key]


## The replay of one window with the feedback of task 02-flow-hud-feedback (TD-052):
## `offsets[i]` is the widening of the field of view that the FLOW state of the racer in state
## `i` asks for (`FollowCameraModel.fov_offset_of`), and `hit_index` the state that first shows a
## hit, from which the camera shakes (-1: none). `schedule` names the offsets for the cache.
static func feedback_replay(speed: float, window: String, sequence: String, schedule: String,
		offsets: PackedFloat64Array, hit_index: int, reduced_motion: bool = false,
		reduced_effects: bool = false) -> Replay:
	var key: String = "%s|%s|%s|%s|%d|%s|%s" % [speed, window, sequence, schedule, hit_index,
			reduced_motion, reduced_effects]
	if not _feedback_replays.has(key):
		_feedback_replays[key] = _replay(recording_of(speed, window), window, sequence,
				reduced_motion, offsets, hit_index, reduced_effects)
	return _feedback_replays[key]


## What a replay with feedback shows of the racer, the surface and the hazards (V2, V5, V7).
static func feedback_view_facts(speed: float, window: String, sequence: String,
		schedule: String, offsets: PackedFloat64Array, hit_index: int) -> ViewFacts:
	var key: String = "%s|%s|%s|%s|%d" % [speed, window, sequence, schedule, hit_index]
	if not _feedback_views.has(key):
		_feedback_views[key] = _measure_view(feedback_replay(speed, window, sequence, schedule,
				offsets, hit_index))
	return _feedback_views[key]


## How far the camera path and the field of view of a replay with feedback lie from those of the
## same replay at 1/120 s (V4).
static func feedback_path_facts(speed: float, window: String, sequence: String,
		schedule: String, offsets: PackedFloat64Array, hit_index: int) -> PathFacts:
	return _measure_path(feedback_replay(speed, window, sequence, schedule, offsets, hit_index),
			feedback_replay(speed, window, SEQUENCE_120, schedule, offsets, hit_index))


## True if the step to the state with the given index put the racer into another lane.
static func is_placed_sideways(source: Recording, index: int) -> bool:
	return absf(source.states[index].lateral - source.states[index - 1].lateral) > PLACED_M


## Where the stand-in draws the racer in a frame: metres along the route, metres from the
## centreline, metres above the surface, and the height of its box. It mirrors
## `RacerStandIn.show_motion`.
static func drawn_racer(source: Recording, tick: int, fraction: float) -> PackedFloat64Array:
	var previous: MotionState = source.states[tick - 1]
	var current: MotionState = source.states[tick]
	var weight: float = clampf(fraction, 0.0, 1.0)
	if current.route_id != previous.route_id or current.s < previous.s:
		weight = 1.0
	var low: bool = current.low_profile if weight >= 0.5 else previous.low_profile
	return PackedFloat64Array([lerpf(previous.s, current.s, weight),
			lerpf(previous.lateral, current.lateral, weight),
			lerpf(previous.height, current.height, weight), source.params.body_height(low)])


## True if both states of a frame have the racer running or sliding on the ground.
static func is_on_ground(source: Recording, tick: int) -> bool:
	return _runs(source.states[tick - 1]) and _runs(source.states[tick])


## True if one of the two states of a frame has the racer in the air.
static func is_in_air(source: Recording, tick: int) -> bool:
	return (source.states[tick - 1].mode == MotionState.Mode.AIRBORNE
			or source.states[tick].mode == MotionState.Mode.AIRBORNE)


## The eight corners of a box that is given in track-local metres of route 0.
static func box_corners(course: RaceCourse, s0: float, s1: float, lateral0: float,
		lateral1: float, height0: float, height1: float) -> PackedVector3Array:
	var corners: PackedVector3Array = PackedVector3Array()
	for s: float in [s0, s1]:
		for lateral: float in [lateral0, lateral1]:
			corners.append(course.to_world(0, s, lateral, height0))
			corners.append(course.to_world(0, s, lateral, height1))
	return corners


## The eight corners of the box of the racer as `drawn_racer` gives it.
static func racer_corners(source: Recording, drawn: PackedFloat64Array) -> PackedVector3Array:
	var half_length: float = 0.5 * source.params.racer_length
	var half_width: float = 0.5 * source.params.racer_width
	return box_corners(source.course, drawn[0] - half_length, drawn[0] + half_length,
			drawn[1] - half_width, drawn[1] + half_width, drawn[2], drawn[2] + drawn[3])


## The four corners of the surface from `SURFACE_NEAR_M` to `SURFACE_FAR_M` ahead of a racer
## at `racer_s`, across all lanes. The surface is flat, so every point of it lies between them.
static func surface_corners(course: RaceCourse, racer_s: float) -> PackedVector3Array:
	var half_width: float = 0.5 * float(course.lane_count) * course.lane_width_m
	return PackedVector3Array([
		course.to_world(0, racer_s + SURFACE_NEAR_M, -half_width, 0.0),
		course.to_world(0, racer_s + SURFACE_NEAR_M, half_width, 0.0),
		course.to_world(0, racer_s + SURFACE_FAR_M, -half_width, 0.0),
		course.to_world(0, racer_s + SURFACE_FAR_M, half_width, 0.0),
	])


## The corners of the box of every moving proxy whose near face lies `HAZARD_NEAR_M` to
## `HAZARD_FAR_M` ahead of a racer at `racer_s`, at the moment of a frame: eight per proxy.
static func moving_corners(source: Recording, racer_s: float, tick: int,
		fraction: float) -> PackedVector3Array:
	var corners: PackedVector3Array = PackedVector3Array()
	var weight: float = clampf(fraction, 0.0, 1.0)
	var race_tick: int = tick - source.start_tick
	for index: int in source.moving:
		var ahead: float = lerpf(source.field.bound_at(index, HazardField.S_MIN, race_tick - 1),
				source.field.bound_at(index, HazardField.S_MIN, race_tick), weight) - racer_s
		if ahead < HAZARD_NEAR_M or ahead > HAZARD_FAR_M:
			continue
		var box: PackedFloat64Array = PackedFloat64Array()
		for bound: int in HazardField.BOUND_COUNT:
			box.append(lerpf(source.field.bound_at(index, bound, race_tick - 1),
					source.field.bound_at(index, bound, race_tick), weight))
		corners.append_array(box_corners(source.course, box[HazardField.S_MIN],
				box[HazardField.S_MAX], box[HazardField.LATERAL_MIN],
				box[HazardField.LATERAL_MAX], box[HazardField.HEIGHT_MIN],
				box[HazardField.HEIGHT_MAX]))
	return corners


## The smallest distances of the given points from the edges of the viewport: (from the left
## or right edge as a share of the width, from the top or bottom edge as a share of the
## height). Below zero a point lies outside; (-INF, -INF) if one is not in front of the camera.
static func edge_margins(view: Transform3D, tan_half_fov: float,
		points: PackedVector3Array) -> Vector2:
	return ViewProjection.edge_margins(ViewProjection.place_bounds(view, tan_half_fov, ASPECT,
			points))


## The box of the racer and three points on its axis (feet, centre, top of the head), in the
## coordinates of the racer as the stand-in draws it: x to the right, y up, z against the
## direction of travel, the origin at its feet.
static func racer_box(source: Recording, body_height: float) -> PackedVector3Array:
	var half_width: float = 0.5 * source.params.racer_width
	var half_length: float = 0.5 * source.params.racer_length
	var corners: PackedVector3Array = PackedVector3Array()
	for x: float in [-half_width, half_width]:
		for z: float in [-half_length, half_length]:
			corners.append(Vector3(x, 0.0, z))
			corners.append(Vector3(x, body_height, z))
	return corners


static func racer_axis(body_height: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.5 * body_height, 0.0),
			Vector3(0.0, body_height, 0.0)])


## What the replay of one window shows of the racer, the surface and the hazards.
static func view_facts(speed: float, window: String, sequence: String,
		reduced_motion: bool = false) -> ViewFacts:
	var key: String = "%s|%s|%s|%s" % [speed, window, sequence, reduced_motion]
	if not _view_facts.has(key):
		_view_facts[key] = _measure_view(replay(speed, window, sequence, reduced_motion))
	return _view_facts[key]


## How the camera behaves in the jump, the slide and the lane changes of the window `moves`.
static func motion_facts(speed: float, sequence: String) -> MotionFacts:
	var key: String = "%s|%s" % [speed, sequence]
	if not _motion_facts.has(key):
		_motion_facts[key] = _measure_motion(replay(speed, WINDOW_MOVES, sequence))
	return _motion_facts[key]


## How far the camera path of a replay lies from the path at 1/120 s.
static func path_facts(speed: float, window: String, sequence: String) -> PathFacts:
	var key: String = "%s|%s|%s" % [speed, window, sequence]
	if not _path_facts.has(key):
		_path_facts[key] = _measure_path(replay(speed, window, sequence),
				replay(speed, window, SEQUENCE_120))
	return _path_facts[key]


## Where the camera path of a replay is not continuous. `mark` names the state that shows the
## placement of the window (`MARK_FALL`, `MARK_MAJOR_PLACED`); "" for a window without one.
static func step_facts(speed: float, window: String, sequence: String,
		mark: String = "") -> StepFacts:
	var key: String = "%s|%s|%s" % [speed, window, sequence]
	if not _step_facts.has(key):
		_step_facts[key] = _measure_steps(replay(speed, window, sequence), mark)
	return _step_facts[key]


## The fastest sideways movement of a racer: one lane in the time of a lane change.
static func lane_change_speed(source: Recording) -> float:
	return (source.params.lane_width
			/ (float(source.params.lane_change_ticks) * source.tick_seconds))


static func _measure_view(frames: Replay) -> ViewFacts:
	var facts: ViewFacts = ViewFacts.new()
	var source: Recording = frames.source
	var course: RaceCourse = source.course
	facts.frames = frames.size()
	# The box and the axis of the racer in its own coordinates, per height of its body.
	var boxes_by_height: Dictionary[float, PackedVector3Array] = {}
	var axes_by_height: Dictionary[float, PackedVector3Array] = {}
	for low: bool in [false, true]:
		var body_height: float = source.params.body_height(low)
		boxes_by_height[body_height] = racer_box(source, body_height)
		axes_by_height[body_height] = racer_axis(body_height)
	for index: int in frames.size():
		var tick: int = frames.ticks[index]
		var view: Transform3D = ViewProjection.view_of(frames.transforms[index])
		var tan_half_fov: float = ViewProjection.tan_half(frames.fovs[index])
		var drawn: PackedFloat64Array = drawn_racer(source, tick, frames.fractions[index])
		# The racer as the stand-in draws it: a box in the centreline frame at its place.
		var racer_view: Transform3D = view * Transform3D(
				course.centerline_transform(0, drawn[0]).basis,
				course.to_world(0, drawn[0], drawn[1], drawn[2]))
		var racer: Vector2 = edge_margins(racer_view, tan_half_fov, boxes_by_height[drawn[3]])
		facts.racer_margin = minf(facts.racer_margin, minf(racer.x, racer.y))
		var outside: bool = racer.x < 0.0 or racer.y < 0.0
		if outside:
			facts.racer_outside_frames += 1
		if is_in_air(source, tick):
			facts.air_frames += 1
			facts.air_margin = minf(facts.air_margin, minf(racer.x * ASPECT, racer.y))
		elif is_on_ground(source, tick):
			facts.ground_frames += 1
			var axis: Rect2 = ViewProjection.place_bounds(racer_view, tan_half_fov, ASPECT,
					axes_by_height[drawn[3]])
			facts.ground_x_min = minf(facts.ground_x_min, axis.position.x)
			facts.ground_x_max = maxf(facts.ground_x_max, axis.end.x)
			facts.ground_y_min = minf(facts.ground_y_min, axis.position.y)
			facts.ground_y_max = maxf(facts.ground_y_max, axis.end.y)
		var surface: Vector2 = edge_margins(view, tan_half_fov,
				surface_corners(course, drawn[0]))
		facts.surface_margin = minf(facts.surface_margin, minf(surface.x, surface.y))
		if surface.x < 0.0 or surface.y < 0.0:
			facts.surface_outside_frames += 1
			outside = true
		# A row counts while one of its proxies has its near face 2 m to 27 m ahead.
		var boxes: int = 0
		var hazard: float = INF
		var row: int = source.row_near_max.bsearch(drawn[0] + HAZARD_NEAR_M)
		while row < source.row_s_min.size() and source.row_s_min[row] <= drawn[0] + HAZARD_FAR_M:
			var margins: Vector2 = edge_margins(view, tan_half_fov, source.row_corners[row])
			hazard = minf(hazard, minf(margins.x, margins.y))
			boxes += 1
			row += 1
		var moving: PackedVector3Array = moving_corners(source, drawn[0], tick,
				frames.fractions[index])
		if not moving.is_empty():
			var margins: Vector2 = edge_margins(view, tan_half_fov, moving)
			hazard = minf(hazard, minf(margins.x, margins.y))
			boxes += moving.size() >> 3
		if boxes > 0:
			facts.hazard_frames += 1
			facts.hazard_boxes += boxes
			facts.hazard_margin = minf(facts.hazard_margin, hazard)
			if hazard < 0.0:
				facts.hazard_outside_frames += 1
				outside = true
		if outside and facts.first_outside_seconds < 0.0:
			facts.first_outside_seconds = frames.times[index]
	return facts


static func _measure_motion(frames: Replay) -> MotionFacts:
	var facts: MotionFacts = MotionFacts.new()
	var source: Recording = frames.source
	if frames.size() == 0:
		return facts
	var marks: Dictionary[String, int] = source.marks
	var share: float = frames.config.lateral_follow_share
	for index: int in range(marks[MARK_JUMP_START], marks[MARK_JUMP_LAND] + 1):
		facts.apex = maxf(facts.apex, source.states[index].height)
	# The camera target starts to move with the last state before an event, and the racer has
	# arrived when the first state after it is drawn.
	var takeoff: float = source.drawn_seconds(marks[MARK_JUMP_START] - 1) - TIME_EPSILON
	var landing: float = source.drawn_seconds(marks[MARK_JUMP_LAND]) - TIME_EPSILON
	var slide: float = source.drawn_seconds(marks[MARK_SLIDE_START] - 1) + TIME_EPSILON
	var lane_start: float = source.drawn_seconds(marks[MARK_LANE_START] - 1) + TIME_EPSILON
	var lane_end: float = source.drawn_seconds(marks[MARK_LANE_END]) - TIME_EPSILON
	var sweep_end: float = source.drawn_seconds(marks[MARK_SWEEP_END]) - TIME_EPSILON
	var lane_final: float = source.states[marks[MARK_LANE_END]].lateral * share
	var lane_way: float = signf(source.states[marks[MARK_LANE_END]].lateral
			- source.states[marks[MARK_LANE_START] - 1].lateral)
	var sweep_final: float = source.states[marks[MARK_SWEEP_END]].lateral * share
	var sweep_way: float = signf(source.states[marks[MARK_SWEEP_END]].lateral
			- source.states[marks[MARK_SWEEP_END] - 1].lateral)
	var lift_before_slide: float = 0.0
	for index: int in frames.size():
		var time: float = frames.times[index]
		var lift: float = frames.lifts[index]
		var lateral: float = frames.laterals[index]
		if time <= slide:
			lift_before_slide = lift
			if time >= takeoff:
				facts.jump_rise = maxf(facts.jump_rise, absf(lift))
			if time >= landing:
				facts.landing_overshoot = maxf(facts.landing_overshoot, -lift)
			if time >= landing + SETTLE_LIMIT_SECONDS:
				facts.landing_rest = maxf(facts.landing_rest, absf(lift))
				facts.landing_rest_frames += 1
		else:
			facts.slide_change = maxf(facts.slide_change, absf(lift - lift_before_slide))
			facts.slide_frames += 1
		if time >= sweep_end and time <= lane_start:
			facts.sweep_overshoot = maxf(facts.sweep_overshoot,
					(lateral - sweep_final) * sweep_way)
			if time >= sweep_end + SETTLE_LIMIT_SECONDS:
				facts.sweep_rest = maxf(facts.sweep_rest, absf(lateral - sweep_final))
				facts.sweep_rest_frames += 1
		if time >= lane_end:
			facts.lane_overshoot = maxf(facts.lane_overshoot, (lateral - lane_final) * lane_way)
			if time >= lane_end + SETTLE_LIMIT_SECONDS:
				facts.lane_rest = maxf(facts.lane_rest, absf(lateral - lane_final))
				facts.lane_rest_frames += 1
	return facts


static func _measure_launch(frames: Replay) -> LaunchFacts:
	var facts: LaunchFacts = LaunchFacts.new()
	var source: Recording = frames.source
	if frames.size() == 0:
		return facts
	var apex: int = source.marks[MARK_APEX]
	facts.apex = source.states[apex].height
	# The racer has arrived on the ground when the first state after the flight is drawn.
	var landing: float = source.drawn_seconds(source.marks[MARK_LAUNCH_LAND]) - TIME_EPSILON
	for index: int in frames.size():
		var time: float = frames.times[index]
		var lift: float = frames.lifts[index]
		facts.rise = maxf(facts.rise, absf(lift))
		# A frame of tick `apex` or `apex + 1` draws the racer within one tick of the apex.
		if frames.ticks[index] == apex or frames.ticks[index] == apex + 1:
			facts.apex_frames += 1
		if time >= landing:
			facts.landing_overshoot = maxf(facts.landing_overshoot, -lift)
		if time >= landing + SETTLE_LIMIT_SECONDS:
			facts.landing_rest = maxf(facts.landing_rest, absf(lift))
			facts.landing_rest_frames += 1
	return facts


static func _measure_path(frames: Replay, reference: Replay) -> PathFacts:
	var facts: PathFacts = PathFacts.new()
	if frames.size() == 0 or reference.size() < 2:
		return facts
	var start: float = reference.times[0]
	var rate: float = 1.0 / next_interval(SEQUENCE_120, null)
	var last: int = reference.size() - 1
	for index: int in frames.size():
		var steps: float = (frames.times[index] - start) * rate
		var before: int = clampi(floori(steps + PATH_EPSILON), 0, last)
		var weight: float = steps - float(before)
		var wanted: Transform3D = reference.transforms[before]
		var wanted_fov: float = reference.fovs[before]
		if weight > PATH_EPSILON:
			# Between two frames of the reference. Across the frame in which the reference
			# cut, the path before the cut is continued instead.
			var cut_ahead: bool = (before == last
					or (reference.cuts[before + 1] == 1 and reference.cuts[before] == 0))
			if not cut_ahead:
				wanted = wanted.interpolate_with(reference.transforms[before + 1], weight)
				wanted_fov = lerpf(wanted_fov, reference.fovs[before + 1], weight)
			elif before > 0:
				wanted.origin += (wanted.origin - reference.transforms[before - 1].origin) * weight
		facts.fov_degrees = maxf(facts.fov_degrees, absf(frames.fovs[index] - wanted_fov))
		var found: Transform3D = frames.transforms[index]
		var distance: float = found.origin.distance_to(wanted.origin)
		var angle: float = rad_to_deg(found.basis.get_rotation_quaternion().angle_to(
				wanted.basis.get_rotation_quaternion()))
		facts.frames += 1
		facts.angle_degrees = maxf(facts.angle_degrees, angle)
		if distance > facts.position_m or facts.worst_seconds < 0.0:
			facts.position_m = distance
			facts.worst_seconds = frames.times[index]
	return facts


static func _measure_steps(frames: Replay, mark: String) -> StepFacts:
	var facts: StepFacts = StepFacts.new()
	var source: Recording = frames.source
	var side_limit: float = lane_change_speed(source)
	for index: int in range(1, frames.size()):
		var seconds: float = frames.times[index] - frames.times[index - 1]
		var forward: float = frames.route_s[index] - frames.route_s[index - 1]
		var side: float = Vector2(frames.laterals[index] - frames.laterals[index - 1],
				frames.lifts[index] - frames.lifts[index - 1]).length()
		if frames.cuts[index] == 1:
			facts.cut_frames += 1
			facts.last_cut = index
			if facts.first_cut < 0:
				facts.first_cut = index
				if source.marks.has(mark):
					var placed: MotionState = source.states[source.marks[mark]]
					facts.cut_rest_error_m = maxf(absf(frames.lifts[index]), absf(
							frames.laterals[index]
							- placed.lateral * frames.config.lateral_follow_share))
		if (forward < -STEP_EPSILON_M or forward > source.speed * seconds + STEP_EPSILON_M
				or side > side_limit * seconds + STEP_EPSILON_M):
			facts.step_frames += 1
			if facts.first_step < 0:
				facts.first_step = index
		else:
			facts.forward_mps = maxf(facts.forward_mps, forward / seconds)
			facts.side_mps = maxf(facts.side_mps, side / seconds)
	return facts


## The interval of the next frame of a sequence.
static func next_interval(sequence: String, generator: RandomNumberGenerator) -> float:
	match sequence:
		SEQUENCE_60:
			return 1.0 / 60.0
		SEQUENCE_120:
			return 1.0 / 120.0
		SEQUENCE_165:
			return 1.0 / 165.0
	return generator.randf_range(IRREGULAR_MIN_SECONDS, IRREGULAR_MAX_SECONDS)


static func _runs(motion: MotionState) -> bool:
	return (motion.mode == MotionState.Mode.GROUNDED
			or motion.mode == MotionState.Mode.SLIDING)


static func _copy(motion: MotionState) -> MotionState:
	var copy: MotionState = MotionState.new()
	copy.copy_from(motion)
	return copy


static func _record(speed: float) -> Recording:
	var record: Recording = Recording.new()
	var race_setup: RaceSetup = RaceKit.make_setup(0, PackedInt32Array([SLOT]), speed)
	var simulation: RaceSimulation = _begin(record, race_setup, speed)
	if simulation == null:
		return record
	var pilot: Pilot = Pilot.new(race_setup.course, record.params, PILOT_SEED)
	pilot.home_lane = HOME_LANE
	pilot.ignored = PackedInt32Array([GAP_PROXY_ID, MOVING_PROXY_ID])
	_run(record, simulation, race_setup.config, pilot)
	for mark: String in MARKS:
		if not record.marks.has(mark):
			record.problems.append("the race at %s m/s never shows the event %s" % [speed, mark])
	if record.problems.is_empty():
		_set_windows(record, race_setup.config)
	return record


static func _record_placement(speed: float) -> Recording:
	var record: Recording = Recording.new()
	var race_setup: RaceSetup = RaceKit.make_setup(0, PackedInt32Array([SLOT]), speed)
	var course: RaceCourse = RaceKit.load_open_course(PLACEMENT_CHECKPOINTS, PLACEMENT_FINISH_S)
	var key: int = course.shape_keys.find(PLACEMENT_BLOCKER_KEY)
	if key < 0 or SLOT >= course.start_lanes.size():
		record.problems.append("the greybox course has no shape %s" % PLACEMENT_BLOCKER_KEY)
		return record
	var blocker: CollisionProxy = course.shapes[key].duplicate() as CollisionProxy
	blocker.schedule = null
	course.shapes[key] = blocker
	var cells: String = ""
	for lane: int in course.lane_count:
		cells += (PLACEMENT_BLOCKER_KEY if lane == course.start_lanes[SLOT]
				else RaceCourse.FREE_CELL)
	course.row_s = PackedFloat64Array([PLACEMENT_ROW_S])
	course.row_cells = PackedStringArray([cells])
	race_setup.course = course
	var simulation: RaceSimulation = _begin(record, race_setup, speed)
	if simulation == null:
		return record
	_run(record, simulation, race_setup.config, null)
	for mark: String in PLACEMENT_MARKS:
		if not record.marks.has(mark):
			record.problems.append("the placement race at %s m/s never shows the event %s"
					% [speed, mark])
	if record.problems.is_empty():
		if not is_placed_sideways(record, record.marks[MARK_MAJOR_END]):
			record.problems.append("the placement race at %s m/s keeps the racer in its lane"
					% speed)
		_set_window(record, WINDOW_PLACEMENT, record.marks[MARK_MAJOR]
				- race_setup.config.seconds_to_ticks(RECOVERY_LEAD_SECONDS),
				record.marks[MARK_MAJOR_END]
				+ race_setup.config.seconds_to_ticks(RECOVERY_TAIL_SECONDS))
	return record


## The launch recording: a race of one racer at `speed` that a restore puts `LaunchKit.LEAD_M`
## before the ramp of the greybox course, in the lane of the ramp, at the tick rate of the data.
## It runs without a press over the lip and onto the landing surface, until
## `LAUNCH_TAIL_SECONDS` after the landing.
static func _record_launch(speed: float) -> Recording:
	var record: Recording = Recording.new()
	record.speed = speed
	var course: RaceCourse = LaunchKit.greybox()
	var simulation: RaceSimulation = LaunchKit.race_before_ramp(0, speed, course)
	if simulation == null:
		record.problems.append("the launch race at %s m/s cannot be set up" % speed)
		return record
	var config: SimulationConfig = RaceKit.load_simulation()
	record.tick_seconds = config.tick_seconds()
	# The first state is the placement at racing tick `LaunchKit.PLACE_TICK`: the racing tick of a
	# state is its index plus that tick (`moving_corners` subtracts `start_tick`).
	record.start_tick = -LaunchKit.PLACE_TICK
	record.course = course
	record.params = simulation.get_params()
	var proxies: Array[CollisionProxy] = course.build_proxies()
	record.field = HazardField.new(proxies, config)
	_read_rows(record, proxies)
	var ramp: LaunchRamp = LaunchKit.launch_of(course).ramp
	var view: RaceState = RaceState.new()
	var no_inputs: Array[InputFrame] = []
	simulation.copy_state_to(view)
	record.states.append(_copy(view.racer_of_slot(SLOT).motion))
	var tail: int = config.seconds_to_ticks(LAUNCH_TAIL_SECONDS)
	var marks: Dictionary[String, int] = record.marks
	for step: int in config.seconds_to_ticks(LaunchKit.LIMIT_SECONDS):
		simulation.step(no_inputs)
		simulation.copy_state_to(view)
		var now: MotionState = _copy(view.racer_of_slot(SLOT).motion)
		record.states.append(now)
		var index: int = record.states.size() - 1
		if now.recovery != MotionState.Recovery.NONE:
			record.problems.append("the launch race at %s m/s has a recovery at %s m"
					% [speed, now.s])
			break
		if not marks.has(MARK_RAMP) and now.s >= ramp.start_s:
			marks[MARK_RAMP] = index
		if not marks.has(MARK_TAKE_OFF) and now.mode == MotionState.Mode.AIRBORNE:
			marks[MARK_TAKE_OFF] = index
			marks[MARK_APEX] = index
		if marks.has(MARK_TAKE_OFF) and not marks.has(MARK_LAUNCH_LAND):
			if now.mode != MotionState.Mode.AIRBORNE:
				marks[MARK_LAUNCH_LAND] = index
			elif now.height > record.states[marks[MARK_APEX]].height:
				marks[MARK_APEX] = index
		if marks.has(MARK_LAUNCH_LAND) and index >= marks[MARK_LAUNCH_LAND] + tail:
			break
	for mark: String in LAUNCH_MARKS:
		if not marks.has(mark):
			record.problems.append("the launch race at %s m/s never shows the event %s"
					% [speed, mark])
	if record.problems.is_empty():
		_set_window(record, WINDOW_LAUNCH, 1, marks[MARK_LAUNCH_LAND] + tail)
	return record


## Sets a recording up for a race. Returns the race, or null with a problem in the recording.
static func _begin(record: Recording, race_setup: RaceSetup, speed: float) -> RaceSimulation:
	record.speed = speed
	var simulation: RaceSimulation = RaceKit.make_race(race_setup)
	if simulation == null:
		record.problems.append("the race at %s m/s cannot be set up" % speed)
		return null
	record.tick_seconds = race_setup.config.tick_seconds()
	record.start_tick = simulation.get_start_tick()
	record.course = race_setup.course
	record.params = simulation.get_params()
	var proxies: Array[CollisionProxy] = race_setup.course.build_proxies()
	record.field = HazardField.new(proxies, race_setup.config)
	_read_rows(record, proxies)
	return simulation


## Steps the race of a recording until `RECOVERY_TAIL_SECONDS` after the racer has stood up
## from its crash, and keeps the motion after every step. With a pilot the presses are the
## ones of the fixed plan and then of the pilot; without one nothing is pressed.
static func _run(record: Recording, simulation: RaceSimulation, config: SimulationConfig,
		pilot: Pilot) -> void:
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	inputs.resize(SLOT + 1)
	simulation.copy_state_to(view)
	record.states.append(_copy(view.racer_of_slot(SLOT).motion))
	var stage: Array[int] = [STAGE_WAIT_SPEED]
	var tail: int = config.seconds_to_ticks(RECOVERY_TAIL_SECONDS)
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while view.phase != RaceState.Phase.ENDED and view.tick < last_tick:
		var motion: MotionState = view.racer_of_slot(SLOT).motion
		var bits: int = 0
		if pilot != null and view.tick >= view.start_tick:
			bits = (pilot.decide(motion) if stage[0] == STAGE_PILOT
					else _plan_press(record, motion, stage))
		inputs[SLOT] = InputFrame.create(view.tick, bits, 0)
		simulation.step(inputs)
		simulation.copy_state_to(view)
		record.states.append(_copy(view.racer_of_slot(SLOT).motion))
		_note_events(record)
		if (record.marks.has(MARK_MAJOR_END)
				and record.states.size() - 1 >= record.marks[MARK_MAJOR_END] + tail + 1):
			break


## The press of the fixed plan for the tick that comes; `stage` is its one-element memory.
static func _plan_press(record: Recording, motion: MotionState, stage: Array[int]) -> int:
	var next_index: int = record.states.size()
	if (stage[0] == STAGE_WAIT_SPEED
			and motion.forward_speed >= record.params.base_speed - SPEED_EPSILON_MPS):
		stage[0] = STAGE_SWEEP_LEFT
		record.marks[MARK_SWEEP_START] = next_index
	if stage[0] == STAGE_SWEEP_LEFT:
		if _has_arrived(motion, LEFT_LANE):
			stage[0] = STAGE_SWEEP_RIGHT
		else:
			return _toward(record.params, motion, LEFT_LANE)
	if stage[0] == STAGE_SWEEP_RIGHT:
		if _has_arrived(motion, RIGHT_LANE):
			stage[0] = STAGE_JUMP
			record.marks[MARK_SWEEP_END] = next_index - 1
		else:
			return _toward(record.params, motion, RIGHT_LANE)
	if stage[0] == STAGE_JUMP and motion.s >= JUMP_FROM_S:
		stage[0] = STAGE_LANE
		record.marks[MARK_JUMP_START] = next_index
		return InputFrame.JUMP
	if stage[0] == STAGE_LANE and motion.s >= LANE_CHANGE_FROM_S:
		if _has_arrived(motion, SLIDE_LANE):
			stage[0] = STAGE_SLIDE
			record.marks[MARK_LANE_END] = next_index - 1
		else:
			if not record.marks.has(MARK_LANE_START):
				record.marks[MARK_LANE_START] = next_index
			return _toward(record.params, motion, SLIDE_LANE)
	if stage[0] == STAGE_SLIDE and motion.s >= SLIDE_FROM_S:
		stage[0] = STAGE_MINOR
		record.marks[MARK_SLIDE_START] = next_index
		return InputFrame.SLIDE
	if (stage[0] == STAGE_MINOR and record.marks.has(MARK_MINOR)
			and motion.recovery == MotionState.Recovery.NONE):
		stage[0] = STAGE_PILOT
	return 0


## The events that the newest state shows for the first time.
static func _note_events(record: Recording) -> void:
	var index: int = record.states.size() - 1
	var now: MotionState = record.states[index]
	if (record.marks.has(MARK_JUMP_START) and not record.marks.has(MARK_JUMP_LAND)
			and index > record.marks[MARK_JUMP_START]
			and now.mode != MotionState.Mode.AIRBORNE):
		record.marks[MARK_JUMP_LAND] = index
	if (record.marks.has(MARK_SLIDE_START) and not record.marks.has(MARK_SLIDE_END)
			and index > record.marks[MARK_SLIDE_START] and not now.low_profile):
		record.marks[MARK_SLIDE_END] = index
	if not record.marks.has(MARK_MINOR) and now.recovery == MotionState.Recovery.MINOR:
		record.marks[MARK_MINOR] = index
	if not record.marks.has(MARK_FALL) and now.recovery == MotionState.Recovery.FALL:
		record.marks[MARK_FALL] = index
	if not record.marks.has(MARK_MAJOR) and now.recovery == MotionState.Recovery.MAJOR:
		record.marks[MARK_MAJOR] = index
	if (record.marks.has(MARK_MAJOR) and not record.marks.has(MARK_MAJOR_END)
			and index > record.marks[MARK_MAJOR]
			and now.recovery == MotionState.Recovery.NONE):
		record.marks[MARK_MAJOR_END] = index


static func _set_windows(record: Recording, simulation: SimulationConfig) -> void:
	var marks: Dictionary[String, int] = record.marks
	_set_window(record, WINDOW_MOVES,
			marks[MARK_SWEEP_START] - simulation.seconds_to_ticks(LEAD_SECONDS),
			marks[MARK_SLIDE_END] + simulation.seconds_to_ticks(SETTLE_SECONDS))
	var lead: int = simulation.seconds_to_ticks(RECOVERY_LEAD_SECONDS)
	var tail: int = simulation.seconds_to_ticks(RECOVERY_TAIL_SECONDS)
	_set_window(record, WINDOW_MINOR, marks[MARK_MINOR] - lead, marks[MARK_MINOR] + tail)
	_set_window(record, WINDOW_FALL, marks[MARK_FALL] - lead,
			marks[MARK_FALL] + simulation.seconds_to_ticks(FALL_TAIL_SECONDS))
	_set_window(record, WINDOW_MAJOR, marks[MARK_MAJOR] - lead, marks[MARK_MAJOR_END] + tail)


## One window: the indices of its first and of its last current state.
static func _set_window(record: Recording, window: String, first: int, last: int) -> void:
	record.windows[window] = Vector2i(first, last)
	if first < 1 or last >= record.states.size() or first >= last:
		record.problems.append("the window %s (%d to %d) does not lie inside the %d states"
				% [window, first, last, record.states.size()])


## The box around the standing proxies of each row, and the proxies that move.
static func _read_rows(record: Recording, proxies: Array[CollisionProxy]) -> void:
	var rows: Dictionary[int, int] = {}
	for index: int in proxies.size():
		var proxy: CollisionProxy = proxies[index]
		if proxy.schedule != null:
			record.moving.append(index)
			continue
		var row: int = floori(float(proxy.id) / float(RaceCourse.ROW_ID_STEP))
		if not rows.has(row):
			rows[row] = record.row_s_min.size()
			record.row_s_min.append(proxy.s_min)
			record.row_s_max.append(proxy.s_max)
			record.row_lateral_min.append(proxy.lateral_min)
			record.row_lateral_max.append(proxy.lateral_max)
			record.row_top.append(proxy.height_max)
			record.row_near_max.append(proxy.s_min)
			continue
		var place: int = rows[row]
		record.row_s_min[place] = minf(record.row_s_min[place], proxy.s_min)
		record.row_s_max[place] = maxf(record.row_s_max[place], proxy.s_max)
		record.row_lateral_min[place] = minf(record.row_lateral_min[place], proxy.lateral_min)
		record.row_lateral_max[place] = maxf(record.row_lateral_max[place], proxy.lateral_max)
		record.row_top[place] = maxf(record.row_top[place], proxy.height_max)
		record.row_near_max[place] = maxf(record.row_near_max[place], proxy.s_min)
	for place: int in record.row_s_min.size():
		record.row_corners.append(box_corners(record.course, record.row_s_min[place],
				record.row_s_max[place], record.row_lateral_min[place],
				record.row_lateral_max[place], 0.0, record.row_top[place]))
		# The rows are searched by their near faces, which must therefore lie in order.
		if place > 0 and (record.row_s_min[place] < record.row_s_min[place - 1]
				or record.row_near_max[place] < record.row_near_max[place - 1]):
			record.problems.append("the hazard rows do not lie in order at row %d" % place)


## The lane press that takes the racer towards a lane: one while it runs in its lane, and one
## more while it changes, as long as the movement keeps a press.
static func _toward(params: MovementParams, motion: MotionState, goal: int) -> int:
	var heading: int = motion.lane_to
	for shift: int in motion.queued_shift_count:
		heading += 1 if ((motion.queued_shift_bits >> shift) & 1) == 1 else -1
	if heading == goal:
		return 0
	if motion.is_changing_lane() and motion.queued_shift_count >= params.max_queued_lane_shifts:
		return 0
	return InputFrame.LANE_RIGHT if goal > heading else InputFrame.LANE_LEFT


static func _has_arrived(motion: MotionState, goal: int) -> bool:
	return (not motion.is_changing_lane() and motion.lane_to == goal
			and motion.queued_shift_count == 0)


static func _replay(source: Recording, window: String, sequence: String,
		reduced_motion: bool, offsets: PackedFloat64Array = PackedFloat64Array(),
		hit_index: int = -1, reduced_effects: bool = false) -> Replay:
	var frames: Replay = Replay.new()
	frames.source = source
	frames.config = load_config()
	if not source.windows.has(window):
		return frames
	var model: FollowCameraModel = FollowCameraModel.new(frames.config, source.course)
	model.reduced_motion = reduced_motion
	model.reduced_effects = reduced_effects
	if hit_index >= 0:
		model.note_hit(float(hit_index))
	var bounds: Vector2i = source.windows[window]
	var tick_seconds: float = source.tick_seconds
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = IRREGULAR_SEED
	# The arithmetic of `SimulationDriver.advance`: the accumulator, the whole ticks that are
	# due, and what is left as the interpolation fraction.
	var accumulator: float = 0.0
	var tick: int = bounds.x
	var time: float = float(tick) * tick_seconds
	var end_time: float = float(bounds.y) * tick_seconds
	_take_frame(frames, model, tick, 0.0, time, 0.0, offsets)
	while true:
		var delta: float = next_interval(sequence, generator)
		if time + delta > end_time + 0.000000001:
			break
		accumulator += delta
		var due: int = floori(accumulator / tick_seconds + SimulationDriver.TICK_EPSILON)
		accumulator = maxf(0.0, accumulator - float(due) * tick_seconds)
		tick += due
		time += delta
		_take_frame(frames, model, tick, clampf(accumulator / tick_seconds, 0.0, 1.0), time,
				delta, offsets)
	return frames


## One frame of a replay. With `offsets` (one per state) the frame also takes the widening of
## the field of view of its two states and the drawn moment for the shake, as
## `FollowCameraModel.follow_racers` hands them over (`previous_tick` + fraction).
static func _take_frame(frames: Replay, model: FollowCameraModel, tick: int, fraction: float,
		time: float, delta: float, offsets: PackedFloat64Array) -> void:
	var source: Recording = frames.source
	if offsets.is_empty():
		model.follow_states(source.states[tick - 1], source.states[tick], fraction,
				source.tick_seconds, delta)
	else:
		model.follow_states(source.states[tick - 1], source.states[tick], fraction,
				source.tick_seconds, delta, offsets[tick - 1], offsets[tick],
				float(tick - 1) + clampf(fraction, 0.0, 1.0))
	frames.shakes.append(model.get_shake_offset())
	frames.times.append(time)
	frames.ticks.append(tick)
	frames.fractions.append(fraction)
	frames.transforms.append(model.get_transform())
	frames.fovs.append(model.get_fov())
	frames.route_s.append(model.get_camera_s())
	frames.laterals.append(model.get_camera_lateral())
	frames.lifts.append(model.get_lift())
	frames.cuts.append(1 if model.was_cut() else 0)
