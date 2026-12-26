extends "res://tests/harness/suite.gd"
## The camera feedback of task 02-flow-hud-feedback (TD-052) on the camera model: the widening of
## the field of view in a boost and in an Overdrive, and the shake after a hit, are bounded by
## the data and do not depend on the frame interval within the tolerance of V4 (1/60, 1/165 s and
## the seeded irregular sequence against 1/120 s; docs/plans/PHASE_01.md section 4.3); V2, V5, V7
## hold while they run, at 12 and at 18 m/s; reduced motion and reduced effects take the
## shake away, and reduced motion the widening.
##
## The FLOW states are real: `_schedule` steps an open race of one racer (tests/flow/flow_kit.gd)
## that presses BOOST at 40 FLOW, waits for the cooldown, presses it at 100 FLOW (an Overdrive),
## and so on, and keeps the FLOW state of every tick. The widening that each of those states asks
## for (`FollowCameraModel.fov_offset_of`) is laid over the recorded motion of a window of
## tests/camera/camera_kit.gd from its first state on, and the minor hit of the window `minor`
## shakes the camera. The camera reads the two apart: the motion places it, and the FLOW state
## widens its field of view. The speed of a boost does not enter the camera pose (it stands at a
## fixed distance behind the racer along the route), so the recordings at the base speeds 12 and
## 18 m/s measure the view of a boost at either speed.

const Kit := preload("res://tests/camera/camera_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")

const SCHEDULE: String = "boost_overdrive"
const WINDOWS: Array[String] = [Kit.WINDOW_MOVES, Kit.WINDOW_MINOR]
## The schedule begins with this many seconds without a boost, so that the widening is seen to
## start after the first frame.
const LEAD_SECONDS: float = 0.5
## V2 and V4 as in tests/camera/test_stable_view.gd (the limits of the plan).
const BAND_X_MIN: float = 0.35
const BAND_X_MAX: float = 0.65
const BAND_Y_MIN: float = 0.55
const BAND_Y_MAX: float = 0.85
const AIR_MARGIN: float = 0.1
const PATH_POSITION_M: float = 0.05
const PATH_ANGLE_DEGREES: float = 0.5
## The top of the range of MASTER section 6 for the vertical field of view.
const FOV_MOST_DEGREES: float = 65.0
const TOLERANCE: float = 0.000001

static var _flows: Array[FlowComponent] = []


func get_timeout_msec() -> int:
	return 30000


func test_the_schedule_is_a_real_boost_then_an_overdrive_of_the_data_length() -> void:
	var flows: Array[FlowComponent] = _schedule()
	var flow_config: FlowConfig = FlowKit.config()
	var simulation: SimulationConfig = RaceKit.load_simulation()
	var runs: Array[Vector2i] = _runs_of(flows)
	check(runs.size() >= 2, "boost runs of the schedule: %s" % str(runs))
	if runs.size() < 2:
		return
	# A boost of n ticks drives the movement in the tick of its press and in the n - 1 after it
	# (tests/flow/test_flow_boost.gd); the state after its last tick shows it ended, so n - 1
	# states show it running.
	check_eq(runs[0], Vector2i(BoostState.Kind.BOOST,
			simulation.seconds_to_ticks(flow_config.boost_seconds) - 1), "the first run is a boost")
	check_eq(runs[1], Vector2i(BoostState.Kind.OVERDRIVE,
			simulation.seconds_to_ticks(flow_config.overdrive_seconds) - 1),
			"the second run is an Overdrive")
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), RaceKit.load_course())
	var wanted: Dictionary[int, float] = {
		BoostState.Kind.NONE: 0.0, BoostState.Kind.BOOST: Kit.load_config().boost_fov_degrees,
		BoostState.Kind.OVERDRIVE: Kit.load_config().overdrive_fov_degrees,
	}
	for flow: FlowComponent in flows:
		if not check_eq(model.fov_offset_of(flow), wanted[flow.boost.kind],
				"widening asked for by a state of kind %d" % flow.boost.kind):
			return


func test_v4_the_widening_and_the_shake_do_not_depend_on_the_frame_interval() -> void:
	for speed: float in Kit.SPEEDS:
		for window: String in WINDOWS:
			var offsets: PackedFloat64Array = _offsets(speed, window)
			var hit: int = _hit_of(speed, window)
			for sequence: String in Kit.SEQUENCES:
				if sequence == Kit.SEQUENCE_120:
					continue
				var facts: Kit.PathFacts = Kit.feedback_path_facts(speed, window, sequence,
						SCHEDULE, offsets, hit)
				check(facts.frames > 0 and facts.position_m <= PATH_POSITION_M
						and facts.angle_degrees <= PATH_ANGLE_DEGREES
						and facts.fov_degrees <= PATH_ANGLE_DEGREES,
						"%s m/s, window %s, %s against 1/120 s: %.4f m (at %.3f s), %.4f degrees"
						% [speed, window, sequence, facts.position_m, facts.worst_seconds,
						facts.angle_degrees] + " and %.4f degrees of field of view over %d frames"
						% [facts.fov_degrees, facts.frames])


func test_the_widening_and_the_shake_are_bounded_by_the_data() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	for speed: float in Kit.SPEEDS:
		for window: String in WINDOWS:
			var offsets: PackedFloat64Array = _offsets(speed, window)
			var hit: int = _hit_of(speed, window)
			for sequence: String in Kit.SEQUENCES:
				var note: String = "%s m/s, window %s, %s" % [speed, window, sequence]
				var frames: Kit.Replay = Kit.feedback_replay(speed, window, sequence, SCHEDULE,
						offsets, hit)
				var widest: float = 0.0
				var narrowest: float = INF
				var shaken: int = 0
				var strongest: float = 0.0
				var late: int = 0
				for index: int in frames.size():
					var widening: float = frames.fovs[index] - config.vertical_fov_degrees
					widest = maxf(widest, widening)
					narrowest = minf(narrowest, widening)
					var shake: Vector2 = frames.shakes[index]
					strongest = maxf(strongest, maxf(absf(shake.x), absf(shake.y)))
					if shake != Vector2.ZERO:
						shaken += 1
						# The drawn moment of the frame against the state of the hit.
						var drawn: float = (float(frames.ticks[index] - 1)
								+ frames.fractions[index])
						var since: float = (drawn - float(hit)) * frames.source.tick_seconds
						if since <= 0.0 or since >= config.shake_seconds:
							late += 1
				var most: float = config.overdrive_fov_degrees + TOLERANCE
				check(narrowest >= -TOLERANCE and widest <= most
						and config.vertical_fov_degrees + widest <= FOV_MOST_DEGREES + TOLERANCE,
						"%s: the widening runs from %.4f to %.4f degrees"
						% [note, narrowest, widest])
				# The window `minor` (1.5 s) ends before the Overdrive of the schedule begins.
				var reached: float = (config.overdrive_fov_degrees if window == Kit.WINDOW_MOVES
						else config.boost_fov_degrees)
				check(widest >= 0.9 * reached, "%s: the widening reaches %.4f of %.4f degrees"
						% [note, widest, reached])
				check(strongest <= config.shake_amplitude_m + TOLERANCE,
						"%s: the shake reaches %.4f m of %.4f m" % [note, strongest,
						config.shake_amplitude_m])
				check_eq(late, 0, "%s: frames that shake outside the shake after the hit" % note)
				if hit >= 0:
					check(shaken > 0 and strongest >= 0.3 * config.shake_amplitude_m,
							"%s: the hit shakes the camera in %d frames, %.4f m at most"
							% [note, shaken, strongest])
				else:
					check_eq(shaken, 0, "%s: frames that shake without a hit" % note)


func test_reduced_motion_and_reduced_effects_take_the_shake_and_the_widening_away() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	for speed: float in Kit.SPEEDS:
		var offsets: PackedFloat64Array = _offsets(speed, Kit.WINDOW_MINOR)
		var hit: int = _hit_of(speed, Kit.WINDOW_MINOR)
		for sequence: String in [Kit.SEQUENCE_60, Kit.SEQUENCE_IRREGULAR]:
			var note: String = "%s m/s, %s" % [speed, sequence]
			var minor: String = Kit.WINDOW_MINOR
			var quiet: Kit.Replay = Kit.feedback_replay(speed, minor, sequence, SCHEDULE,
					offsets, hit, false, true)
			var unhit: Kit.Replay = Kit.feedback_replay(speed, minor, sequence, SCHEDULE,
					offsets, -1)
			var still: Kit.Replay = Kit.feedback_replay(speed, minor, sequence, SCHEDULE,
					offsets, hit, true, false)
			var shaken: int = 0
			var widened: int = 0
			for index: int in quiet.size():
				if quiet.shakes[index] != Vector2.ZERO or still.shakes[index] != Vector2.ZERO:
					shaken += 1
				if still.fovs[index] != config.vertical_fov_degrees:
					widened += 1
			check(quiet.size() > 0 and quiet.size() == still.size(), "%s: frames" % note)
			check_eq(shaken, 0, "%s: frames that shake with reduced effects or reduced motion"
					% note)
			check(quiet.transforms == unhit.transforms and quiet.fovs == unhit.fovs,
					"%s: with reduced effects the camera stands as without the hit" % note)
			check_eq(widened, 0, "%s: frames with a widened view and reduced motion" % note)


## V2, V5 and V7 are measured in the frames of 1/60 s and of the irregular sequence: the camera path
## and the widening of the other two sequences lie within the V4 tolerance of these (the test of
## V4 above), and tests/camera/test_stable_view.gd measures V2, V5 and V7 in all four sequences
## without the feedback.
func test_v2_v5_and_v7_hold_during_boost_and_overdrive_at_12_and_18_mps() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	for speed: float in Kit.SPEEDS:
		for sequence: String in [Kit.SEQUENCE_60, Kit.SEQUENCE_IRREGULAR]:
			var boosted: Dictionary[String, int] = {"ground": 0, "air": 0, "overdrive": 0}
			for window: String in WINDOWS:
				var offsets: PackedFloat64Array = _offsets(speed, window)
				var hit: int = _hit_of(speed, window)
				var note: String = "%s m/s, %s, window %s" % [speed, sequence, window]
				var facts: Kit.ViewFacts = Kit.feedback_view_facts(speed, window, sequence,
						SCHEDULE, offsets, hit)
				_check_band(facts, note)
				check(facts.frames > 0 and facts.racer_outside_frames == 0,
						"%s: racer outside in %d of %d frames (margin %.3f)" % [note,
						facts.racer_outside_frames, facts.frames, facts.racer_margin])
				check(facts.surface_outside_frames == 0 and facts.hazard_outside_frames == 0,
						"%s: surface outside in %d and hazards in %d frames" % [note,
						facts.surface_outside_frames, facts.hazard_outside_frames])
				var frames: Kit.Replay = Kit.feedback_replay(speed, window, sequence, SCHEDULE,
						offsets, hit)
				var between: float = 0.5 * (config.boost_fov_degrees
						+ config.overdrive_fov_degrees)
				for index: int in frames.size():
					var widening: float = frames.fovs[index] - config.vertical_fov_degrees
					if widening < 0.5 * config.boost_fov_degrees:
						continue
					if widening >= between:
						boosted["overdrive"] += 1
					if Kit.is_in_air(frames.source, frames.ticks[index]):
						boosted["air"] += 1
					elif Kit.is_on_ground(frames.source, frames.ticks[index]):
						boosted["ground"] += 1
			check(boosted["ground"] > 0 and boosted["air"] > 0 and boosted["overdrive"] > 0,
					"%s m/s, %s: widened frames measured: %s" % [speed, sequence, str(boosted)])


## V2 on the facts of one replay, as in tests/camera/test_stable_view.gd.
func _check_band(facts: Kit.ViewFacts, note: String) -> void:
	if facts.ground_frames > 0:
		check(facts.ground_x_min >= BAND_X_MIN and facts.ground_x_max <= BAND_X_MAX
				and facts.ground_y_min >= BAND_Y_MIN and facts.ground_y_max <= BAND_Y_MAX,
				"%s: on the ground the racer lies at x %.3f to %.3f and y %.3f to %.3f"
				% [note, facts.ground_x_min, facts.ground_x_max, facts.ground_y_min,
				facts.ground_y_max])
	if facts.air_frames > 0:
		check(facts.air_margin >= AIR_MARGIN, "%s: in the air the racer keeps %.3f of the height"
				% [note, facts.air_margin] + " from the nearest edge")


## The widening asked for by each state of the recording of a window: none before the window,
## then the FLOW states of the schedule from its first state on.
func _offsets(speed: float, window: String) -> PackedFloat64Array:
	var source: Kit.Recording = Kit.recording_of(speed, window)
	var offsets: PackedFloat64Array = PackedFloat64Array()
	if not check(source.windows.has(window), "%s m/s: the window %s" % [speed, window]):
		return offsets
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), source.course)
	var flows: Array[FlowComponent] = _schedule()
	var first: int = source.windows[window].x - 1
	for index: int in source.states.size():
		var step: int = index - first
		offsets.append(model.fov_offset_of(flows[step]) if step >= 0 and step < flows.size()
				else 0.0)
	return offsets


## The state that first shows the hit of a window, or -1.
func _hit_of(speed: float, window: String) -> int:
	if window != Kit.WINDOW_MINOR:
		return -1
	return Kit.recording_of(speed, window).marks[Kit.MARK_MINOR]


## The FLOW state of the racer after every tick of an open race that boosts at 40 FLOW, waits
## for the cooldown, boosts at 100 FLOW (an Overdrive) and so on; made once.
static func _schedule() -> Array[FlowComponent]:
	if not _flows.is_empty():
		return _flows
	var simulation: SimulationConfig = RaceKit.load_simulation()
	var race: RaceSimulation = FlowKit.open_race(simulation.ticks_per_second,
			PackedInt32Array([0]), FlowKit.config())
	var lead: int = simulation.seconds_to_ticks(LEAD_SECONDS)
	var overdrive: bool = false
	# Long enough for the longest window of `WINDOWS` at the slower speed.
	var length: int = 0
	for window: String in WINDOWS:
		var bounds: Vector2i = Kit.recording_of(Kit.SPEEDS[0], window).windows.get(window,
				Vector2i.ZERO)
		length = maxi(length, bounds.y - bounds.x + 2)
	while _flows.size() < length:
		var boost: BoostState = FlowKit.racer(race).flow.boost
		var press: int = 0
		if (_flows.size() >= lead and boost.kind == BoostState.Kind.NONE
				and boost.cooldown_ticks_left == 0):
			FlowKit.set_flow(race, 0, 100 if overdrive else 40, 0)
			overdrive = not overdrive
			press = InputFrame.BOOST
		FlowKit.step_pressed(race, 0, press)
		_flows.append(FlowKit.racer(race).flow)
	return _flows


## The runs of boost kinds of a schedule after its lead: (kind, ticks) for each.
static func _runs_of(flows: Array[FlowComponent]) -> Array[Vector2i]:
	var runs: Array[Vector2i] = []
	var kind: int = BoostState.Kind.NONE
	var count: int = 0
	for flow: FlowComponent in flows:
		if flow.boost.kind == kind:
			count += 1
			continue
		if kind != BoostState.Kind.NONE:
			runs.append(Vector2i(kind, count))
		kind = flow.boost.kind
		count = 1
	return runs
