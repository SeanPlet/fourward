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

const RaceKit := preload("res://tests/race/race_kit.gd")
const Pilot := preload("res://tests/race/recording_pilot.gd")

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
const WINDOWS: Array[String] = [WINDOW_MOVES, WINDOW_MINOR, WINDOW_FALL, WINDOW_MAJOR]
const RECOVERY_WINDOWS: Array[String] = [WINDOW_MINOR, WINDOW_FALL, WINDOW_MAJOR]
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
const MARK_MAJOR_PLACED: String = "major_placed"
const MARKS: Array[String] = [
	MARK_SWEEP_START, MARK_SWEEP_END, MARK_JUMP_START, MARK_JUMP_LAND, MARK_LANE_START,
	MARK_LANE_END, MARK_SLIDE_START, MARK_SLIDE_END, MARK_MINOR, MARK_FALL, MARK_MAJOR,
	MARK_MAJOR_PLACED,
]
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
const JUMP_FROM_S: float = 46.5
const LANE_CHANGE_FROM_S: float = 70.0
const SLIDE_FROM_S: float = 86.0
const LEFT_LANE: int = 0
const RIGHT_LANE: int = 4
const SLIDE_LANE: int = 3
## Time around the events of a window, in seconds.
const LEAD_SECONDS: float = 0.5
const SETTLE_SECONDS: float = 0.7
const RECOVERY_LEAD_SECONDS: float = 1.0
const RECOVERY_TAIL_SECONDS: float = 1.5
const FALL_TAIL_SECONDS: float = 2.5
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

static var _recordings: Dictionary[float, Recording] = {}
static var _replays: Dictionary[String, Replay] = {}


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
	## The box around the standing proxies of each row, in the order of the rows.
	var row_s_min: PackedFloat64Array = PackedFloat64Array()
	var row_s_max: PackedFloat64Array = PackedFloat64Array()
	var row_lateral_min: PackedFloat64Array = PackedFloat64Array()
	var row_lateral_max: PackedFloat64Array = PackedFloat64Array()
	var row_top: PackedFloat64Array = PackedFloat64Array()
	## The places in the hazard field of the proxies that move.
	var moving: PackedInt32Array = PackedInt32Array()

	## The time at which the driver draws the state with the given index.
	func drawn_seconds(state_index: int) -> float:
		return float(state_index + 1) * tick_seconds


## The frames of one replay: per frame its time since the first tick of the race, the index
## of the current state, the interpolation fraction, and what the camera model gave.
class Replay extends RefCounted:
	var source: Recording = null
	var times: PackedFloat64Array = PackedFloat64Array()
	var ticks: PackedInt32Array = PackedInt32Array()
	var fractions: PackedFloat64Array = PackedFloat64Array()
	var transforms: Array[Transform3D] = []
	var laterals: PackedFloat64Array = PackedFloat64Array()
	var lifts: PackedFloat64Array = PackedFloat64Array()
	var cuts: PackedByteArray = PackedByteArray()

	func size() -> int:
		return times.size()


static func load_config() -> FollowCameraConfig:
	return load(CONFIG_PATH) as FollowCameraConfig


## The recording of the race at one speed of `SPEEDS`.
static func recording(speed: float) -> Recording:
	if not _recordings.has(speed):
		_recordings[speed] = _record(speed)
	return _recordings[speed]


## The replay of one window of the recording at a speed with one frame sequence.
static func replay(speed: float, window: String, sequence: String,
		reduced_motion: bool = false) -> Replay:
	var key: String = "%s|%s|%s|%s" % [speed, window, sequence, reduced_motion]
	if not _replays.has(key):
		_replays[key] = _replay(recording(speed), window, sequence, reduced_motion)
	return _replays[key]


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
	var corners: PackedVector3Array = PackedVector3Array()
	for ahead: float in [SURFACE_NEAR_M, SURFACE_FAR_M]:
		for lateral: float in [-half_width, half_width]:
			corners.append(course.to_world(0, racer_s + ahead, lateral, 0.0))
	return corners


## The corners of every hazard box whose near face lies `HAZARD_NEAR_M` to `HAZARD_FAR_M`
## ahead of a racer at `racer_s`, at the moment of a frame: eight per row of standing proxies
## (the box around the row, which holds each of its proxies) and eight per moving proxy.
static func hazard_corners(source: Recording, racer_s: float, tick: int,
		fraction: float) -> PackedVector3Array:
	var corners: PackedVector3Array = PackedVector3Array()
	var row: int = source.row_s_min.bsearch(racer_s + HAZARD_NEAR_M)
	while row < source.row_s_min.size() and source.row_s_min[row] <= racer_s + HAZARD_FAR_M:
		corners.append_array(box_corners(source.course, source.row_s_min[row],
				source.row_s_max[row], source.row_lateral_min[row], source.row_lateral_max[row],
				0.0, source.row_top[row]))
		row += 1
	var weight: float = clampf(fraction, 0.0, 1.0)
	var race_tick: int = tick - source.start_tick
	for index: int in source.moving:
		var box: PackedFloat64Array = PackedFloat64Array()
		for bound: int in HazardField.BOUND_COUNT:
			box.append(lerpf(source.field.bound_at(index, bound, race_tick - 1),
					source.field.bound_at(index, bound, race_tick), weight))
		var ahead: float = box[HazardField.S_MIN] - racer_s
		if ahead >= HAZARD_NEAR_M and ahead <= HAZARD_FAR_M:
			corners.append_array(box_corners(source.course, box[HazardField.S_MIN],
					box[HazardField.S_MAX], box[HazardField.LATERAL_MIN],
					box[HazardField.LATERAL_MAX], box[HazardField.HEIGHT_MIN],
					box[HazardField.HEIGHT_MAX]))
	return corners


## The index of the first point that does not lie inside the viewport with the given margins
## (shares of the width and of the height), or -1 if every point does.
static func first_outside(view: Transform3D, tan_half_fov: float, points: PackedVector3Array,
		margin_x: float = 0.0, margin_y: float = 0.0) -> int:
	for index: int in points.size():
		if not ViewProjection.is_inside(ViewProjection.place(view, tan_half_fov, ASPECT,
				points[index]), margin_x, margin_y):
			return index
	return -1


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
	record.speed = speed
	var race_setup: RaceSetup = RaceKit.make_setup(0, PackedInt32Array([SLOT]), speed)
	var simulation: RaceSimulation = RaceKit.make_race(race_setup)
	if simulation == null:
		record.problems.append("the race at %s m/s cannot be set up" % speed)
		return record
	record.tick_seconds = race_setup.config.tick_seconds()
	record.start_tick = simulation.get_start_tick()
	record.course = race_setup.course
	record.params = simulation.get_params()
	var proxies: Array[CollisionProxy] = race_setup.course.build_proxies()
	record.field = HazardField.new(proxies, race_setup.config)
	_read_rows(record, proxies)
	var pilot: Pilot = Pilot.new(race_setup.course, record.params, PILOT_SEED)
	pilot.home_lane = HOME_LANE
	pilot.ignored = PackedInt32Array([GAP_PROXY_ID, MOVING_PROXY_ID])
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	inputs.resize(SLOT + 1)
	simulation.copy_state_to(view)
	record.states.append(_copy(view.racer_of_slot(SLOT).motion))
	var stage: Array[int] = [STAGE_WAIT_SPEED]
	var tail: int = race_setup.config.seconds_to_ticks(RECOVERY_TAIL_SECONDS)
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while view.phase != RaceState.Phase.ENDED and view.tick < last_tick:
		var motion: MotionState = view.racer_of_slot(SLOT).motion
		var bits: int = 0
		if view.tick >= view.start_tick:
			bits = (pilot.decide(motion) if stage[0] == STAGE_PILOT
					else _plan_press(record, motion, stage))
		inputs[SLOT] = InputFrame.create(view.tick, bits, 0)
		simulation.step(inputs)
		simulation.copy_state_to(view)
		record.states.append(_copy(view.racer_of_slot(SLOT).motion))
		_note_events(record)
		if (record.marks.has(MARK_MAJOR_PLACED)
				and record.states.size() - 1 >= record.marks[MARK_MAJOR_PLACED] + tail + 1):
			break
	for mark: String in MARKS:
		if not record.marks.has(mark):
			record.problems.append("the race at %s m/s never shows the event %s" % [speed, mark])
	if record.problems.is_empty():
		_set_windows(record, race_setup.config)
	return record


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
	var before: MotionState = record.states[index - 1]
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
	if (record.marks.has(MARK_MAJOR) and not record.marks.has(MARK_MAJOR_PLACED)
			and index > record.marks[MARK_MAJOR]
			and absf(now.lateral - before.lateral) > PLACED_M):
		record.marks[MARK_MAJOR_PLACED] = index


static func _set_windows(record: Recording, simulation: SimulationConfig) -> void:
	var marks: Dictionary[String, int] = record.marks
	record.windows[WINDOW_MOVES] = Vector2i(
			marks[MARK_SWEEP_START] - simulation.seconds_to_ticks(LEAD_SECONDS),
			marks[MARK_SLIDE_END] + simulation.seconds_to_ticks(SETTLE_SECONDS))
	var lead: int = simulation.seconds_to_ticks(RECOVERY_LEAD_SECONDS)
	var tail: int = simulation.seconds_to_ticks(RECOVERY_TAIL_SECONDS)
	record.windows[WINDOW_MINOR] = Vector2i(marks[MARK_MINOR] - lead, marks[MARK_MINOR] + tail)
	record.windows[WINDOW_FALL] = Vector2i(marks[MARK_FALL] - lead,
			marks[MARK_FALL] + simulation.seconds_to_ticks(FALL_TAIL_SECONDS))
	record.windows[WINDOW_MAJOR] = Vector2i(marks[MARK_MAJOR] - lead,
			marks[MARK_MAJOR_PLACED] + tail)
	for window: String in record.windows:
		var bounds: Vector2i = record.windows[window]
		if bounds.x < 1 or bounds.y >= record.states.size() or bounds.x >= bounds.y:
			record.problems.append("the window %s (%s) does not lie inside the %d states"
					% [window, bounds, record.states.size()])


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
			continue
		var place: int = rows[row]
		record.row_s_min[place] = minf(record.row_s_min[place], proxy.s_min)
		record.row_s_max[place] = maxf(record.row_s_max[place], proxy.s_max)
		record.row_lateral_min[place] = minf(record.row_lateral_min[place], proxy.lateral_min)
		record.row_lateral_max[place] = maxf(record.row_lateral_max[place], proxy.lateral_max)
		record.row_top[place] = maxf(record.row_top[place], proxy.height_max)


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
		reduced_motion: bool) -> Replay:
	var frames: Replay = Replay.new()
	frames.source = source
	if not source.windows.has(window):
		return frames
	var model: FollowCameraModel = FollowCameraModel.new(load_config(), source.course)
	model.reduced_motion = reduced_motion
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
	_take_frame(frames, model, tick, 0.0, time, 0.0)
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
				delta)
	return frames


static func _take_frame(frames: Replay, model: FollowCameraModel, tick: int, fraction: float,
		time: float, delta: float) -> void:
	var source: Recording = frames.source
	model.follow_states(source.states[tick - 1], source.states[tick], fraction,
			source.tick_seconds, delta)
	frames.times.append(time)
	frames.ticks.append(tick)
	frames.fractions.append(fraction)
	frames.transforms.append(model.get_transform())
	frames.laterals.append(model.get_camera_lateral())
	frames.lifts.append(model.get_lift())
	frames.cuts.append(1 if model.was_cut() else 0)
