extends "res://tests/harness/suite.gd"
## Stable view: the criteria V2 to V5 and V7 of docs/plans/PHASE_01.md section 4.3 (gate
## criterion G3), measured on the camera model (`FollowCameraModel`), which the suite steps
## directly. V1 and the limits of V7 over every pose are in test_follow_camera_model.gd, V6 in
## test_camera_avoidance.gd.
##
## tests/camera/camera_kit.gd records one race per speed (12 and 18 m/s) on the greybox course:
## lane changes across all five lanes, a jump, a slide, a minor hit, a fall and a major hit.
## It replays four windows of each recording (`moves`, `minor`, `fall`, `major`) through the
## model with the frame intervals 1/60, 1/120 and 1/165 s and one seeded irregular sequence,
## with the arithmetic of the simulation driver, and measures every frame. The limits below
## are the ones of the plan; a builder may not change them. Where the plan leaves a term
## open, the reading is written here:
## - "the racer's projected position" (V2) is taken at three points: its feet, the centre of
##   its volume and the top of its head. "Grounded" is a frame between two states that run or
##   slide; a racer in the air must keep all eight corners of its volume 10 % of the viewport
##   height away from every edge, in every frame of the jump and not only at the apex.
## - "settles" (V3) is: no further than `Kit.SETTLED_M` (0.02 m) from the final place, from
##   0.5 s after the landing or after the racer arrived in its lane until the next move.
## - "no discontinuity" (V5) is: no frame in which the camera moved backwards, forwards faster
##   than the racer runs, or across and up faster than a lane change (`Kit.StepFacts`). A
##   respawn is one such frame, the cut, after which the camera stands at rest behind the racer.

const Kit := preload("res://tests/camera/camera_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")

## V2: the band of the racer on the ground, as shares of the viewport (y from the top), and the
## margin of a racer in the air as a share of the viewport height.
const BAND_X_MIN: float = 0.35
const BAND_X_MAX: float = 0.65
const BAND_Y_MIN: float = 0.55
const BAND_Y_MAX: float = 0.85
const AIR_MARGIN: float = 0.1
## V3: the share of the racer's height change that the camera may move in a jump, and the
## limits of the overshoot after a landing, of the height change in a slide and of the
## overshoot after a lane change, in metres.
const JUMP_SHARE_LIMIT: float = 0.5
const LANDING_OVERSHOOT_M: float = 0.05
const SLIDE_CHANGE_M: float = 0.1
const LANE_OVERSHOOT_M: float = 0.11
## V4: the largest distance from the path at 1/120 s.
const PATH_POSITION_M: float = 0.05
const PATH_ANGLE_DEGREES: float = 0.5
## Rounding of a length that is computed twice.
const TOLERANCE: float = 0.000001


func get_timeout_msec() -> int:
	return 30000


func test_the_recordings_show_every_move_and_every_recovery_at_both_speeds() -> void:
	var apex: float = RaceKit.load_movement().jump_apex_m
	for speed: float in Kit.SPEEDS:
		var source: Kit.Recording = Kit.recording(speed)
		var note: String = "%s m/s" % speed
		if not check_eq(source.problems, PackedStringArray(), "%s: problems" % note):
			continue
		var marks: Dictionary[String, int] = source.marks
		var states: Array[MotionState] = source.states
		var order: PackedInt32Array = PackedInt32Array()
		for mark: String in Kit.MARKS:
			order.append(marks[mark])
		var sorted_order: PackedInt32Array = order.duplicate()
		sorted_order.sort()
		check_eq(order, sorted_order, "%s: the events follow each other" % note)
		check_near(source.params.base_speed, speed, TOLERANCE, "%s: base speed" % note)
		# The moves: at the speed of the recording, without a hit, over all five lanes.
		var lanes: Dictionary[int, bool] = {}
		var slowest: float = INF
		var recoveries: int = 0
		for index: int in range(marks[Kit.MARK_SWEEP_START], marks[Kit.MARK_SLIDE_END] + 1):
			slowest = minf(slowest, states[index].forward_speed)
			if states[index].recovery != MotionState.Recovery.NONE:
				recoveries += 1
			if index <= marks[Kit.MARK_SWEEP_END] and not states[index].is_changing_lane():
				lanes[states[index].lane_to] = true
		check_near(slowest, speed, TOLERANCE, "%s: slowest tick of the moves" % note)
		check_eq(recoveries, 0, "%s: ticks of the moves in a recovery" % note)
		check_eq(lanes.size(), source.params.lane_count, "%s: lanes of the sweep" % note)
		var jump: int = marks[Kit.MARK_JUMP_START]
		var landing: int = marks[Kit.MARK_JUMP_LAND]
		check(states[jump - 1].mode == MotionState.Mode.GROUNDED
				and states[jump].mode == MotionState.Mode.AIRBORNE
				and states[landing].mode == MotionState.Mode.GROUNDED
				and states[landing].height == 0.0, "%s: a jump from the ground to the ground" % note)
		check_near(Kit.motion_facts(speed, Kit.SEQUENCE_120).apex, apex, 0.02,
				"%s: apex of the normal jump" % note)
		var lane_end: MotionState = states[marks[Kit.MARK_LANE_END]]
		check(states[marks[Kit.MARK_LANE_START]].is_changing_lane()
				and not lane_end.is_changing_lane() and absf(lane_end.lateral
				- states[marks[Kit.MARK_LANE_START] - 1].lateral) > 0.9 * source.params.lane_width,
				"%s: one lane change to the next lane" % note)
		check(states[marks[Kit.MARK_SLIDE_START]].low_profile
				and states[marks[Kit.MARK_SLIDE_END] - 1].low_profile
				and not states[marks[Kit.MARK_SLIDE_END]].low_profile, "%s: a slide" % note)
		# The recoveries: a minor hit keeps the place, a fall puts the racer back, a major hit
		# stops it and then puts it into another lane within one tick.
		var minor: int = marks[Kit.MARK_MINOR]
		check(states[minor].forward_speed < states[minor - 1].forward_speed
				and states[minor].s >= states[minor - 1].s
				and absf(states[minor].lateral - states[minor - 1].lateral) < TOLERANCE,
				"%s: the minor hit slows the racer where it is" % note)
		var fall: int = marks[Kit.MARK_FALL]
		check(states[fall].s < states[fall - 1].s - 1.0,
				"%s: the fall puts the racer back along the route" % note)
		var major: int = marks[Kit.MARK_MAJOR]
		check(states[major].forward_speed == 0.0 and states[major].s >= states[major - 1].s,
				"%s: the major hit stops the racer" % note)
		# The blocker of the greybox course that causes a major hit moves on while the racer
		# waits: the racer stands up where it crashed. The second recording has the other
		# case, a blocker that still stands there.
		var stood_up: int = marks[Kit.MARK_MAJOR_END]
		check(absf(states[stood_up].lateral - states[major].lateral) < TOLERANCE
				and absf(states[stood_up].s - states[major].s) < TOLERANCE,
				"%s: the racer stands up where it crashed" % note)
		var placement: Kit.Recording = Kit.placement_recording(speed)
		if check_eq(placement.problems, PackedStringArray(), "%s: placement problems" % note):
			var placed: int = placement.marks[Kit.MARK_MAJOR_END]
			check(Kit.is_placed_sideways(placement, placed) and absf(placement.states[placed].s
					- placement.states[placed - 1].s) < TOLERANCE,
					"%s: the safe placement moves the racer sideways within one tick" % note)
		for window: String in Kit.WINDOWS:
			check(Kit.recording_of(speed, window).windows.has(window),
					"%s: the window %s exists" % [note, window])


func test_the_replays_run_on_the_four_frame_sequences_of_the_plan() -> void:
	var source: Kit.Recording = Kit.recording(Kit.SPEEDS[0])
	if not check_eq(source.problems, PackedStringArray(), "problems of the recording"):
		return
	var tick: float = source.tick_seconds
	var bounds: Vector2i = source.windows[Kit.WINDOW_MOVES]
	var wanted: Dictionary[String, Vector2] = {
		Kit.SEQUENCE_60: Vector2(1.0 / 60.0, 1.0 / 60.0),
		Kit.SEQUENCE_120: Vector2(1.0 / 120.0, 1.0 / 120.0),
		Kit.SEQUENCE_165: Vector2(1.0 / 165.0, 1.0 / 165.0),
		Kit.SEQUENCE_IRREGULAR: Vector2(Kit.IRREGULAR_MIN_SECONDS, Kit.IRREGULAR_MAX_SECONDS),
	}
	check_eq(Kit.SEQUENCES.size(), wanted.size(), "frame sequences")
	for sequence: String in Kit.SEQUENCES:
		var frames: Kit.Replay = Kit.replay(Kit.SPEEDS[0], Kit.WINDOW_MOVES, sequence)
		if not check(frames.size() > 2, "%s: frames" % sequence):
			continue
		var shortest: float = INF
		var longest: float = 0.0
		var wrong: int = 0
		var steps: Dictionary[int, bool] = {}
		for index: int in frames.size():
			# The arithmetic of the driver: the frame draws between the states of the tick
			# that its time has reached and of the tick before, at the fraction that is left.
			var ticks: float = frames.times[index] / tick
			if (frames.ticks[index] != floori(ticks + SimulationDriver.TICK_EPSILON)
					or absf(frames.fractions[index] - (ticks - float(frames.ticks[index])))
					> TOLERANCE):
				wrong += 1
			if index > 0:
				var seconds: float = frames.times[index] - frames.times[index - 1]
				shortest = minf(shortest, seconds)
				longest = maxf(longest, seconds)
				steps[frames.ticks[index] - frames.ticks[index - 1]] = true
		check_eq(wrong, 0, "%s: frames that do not draw the tick of their time" % sequence)
		check(shortest >= wanted[sequence].x - TOLERANCE and longest <= wanted[sequence].y
				+ TOLERANCE, "%s: intervals %s to %s s" % [sequence, shortest, longest])
		check_eq(frames.ticks[0], bounds.x, "%s: tick of the first frame" % sequence)
		check_eq(frames.cuts[0], 1, "%s: the first frame is the cut of a new race" % sequence)
		check(frames.times[frames.size() - 1] <= float(bounds.y) * tick + TOLERANCE
				and frames.times[frames.size() - 1] > float(bounds.y) * tick - wanted[sequence].y
				- TOLERANCE, "%s: the replay ends with the window" % sequence)
		if sequence == Kit.SEQUENCE_IRREGULAR:
			check(longest > 2.0 * shortest, "the irregular intervals differ: %s to %s s"
					% [shortest, longest])
			check(steps.has(0) and steps.has(1) and steps.has(2),
					"irregular frames step no tick, one tick and two ticks: %s" % str(steps.keys()))
	# The irregular sequence is seeded: the same seed gives the same intervals.
	var first: RandomNumberGenerator = RandomNumberGenerator.new()
	var second: RandomNumberGenerator = RandomNumberGenerator.new()
	first.seed = Kit.IRREGULAR_SEED
	second.seed = Kit.IRREGULAR_SEED
	for index: int in 8:
		check_eq(Kit.next_interval(Kit.SEQUENCE_IRREGULAR, first),
				Kit.next_interval(Kit.SEQUENCE_IRREGULAR, second), "seeded interval %d" % index)


func test_v2_the_racer_keeps_its_band_on_the_ground_and_its_margin_in_the_air() -> void:
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var ground_frames: int = 0
			var air_frames: int = 0
			for window: String in Kit.WINDOWS:
				var facts: Kit.ViewFacts = Kit.view_facts(speed, window, sequence)
				ground_frames += facts.ground_frames
				air_frames += facts.air_frames
				_check_band(facts, "%s m/s, %s, window %s" % [speed, sequence, window])
			check(ground_frames > 0 and air_frames > 0, "%s m/s, %s: %d frames on the ground and"
					% [speed, sequence, ground_frames] + " %d in the air were measured" % air_frames)


func test_v3_the_camera_damps_the_jump_and_the_slide_and_settles_after_a_lane_change() -> void:
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var facts: Kit.MotionFacts = Kit.motion_facts(speed, sequence)
			var note: String = "%s m/s, %s" % [speed, sequence]
			check(facts.jump_rise > 0.0 and facts.jump_rise <= JUMP_SHARE_LIMIT * facts.apex,
					"%s: the camera moves %.4f m in a jump of %.4f m, at most half is allowed"
					% [note, facts.jump_rise, facts.apex])
			check(facts.landing_overshoot <= LANDING_OVERSHOOT_M,
					"%s: overshoot after the landing %.4f m" % [note, facts.landing_overshoot])
			check(facts.landing_rest_frames > 0 and facts.landing_rest <= Kit.SETTLED_M,
					"%s: %.4f m from the rest height 0.5 s after the landing (%d frames)"
					% [note, facts.landing_rest, facts.landing_rest_frames])
			check(facts.slide_frames > 0 and facts.slide_change <= SLIDE_CHANGE_M,
					"%s: the slide changes the camera height by %.4f m" % [note, facts.slide_change])
			check(facts.lane_overshoot <= LANE_OVERSHOOT_M and facts.sweep_overshoot
					<= LANE_OVERSHOOT_M, "%s: overshoot after a lane change %.4f m, after the sweep"
					% [note, facts.lane_overshoot] + " %.4f m" % facts.sweep_overshoot)
			check(facts.lane_rest_frames > 0 and facts.lane_rest <= Kit.SETTLED_M,
					"%s: %.4f m from the final place 0.5 s after a lane change (%d frames)"
					% [note, facts.lane_rest, facts.lane_rest_frames])
			check(facts.sweep_rest_frames > 0 and facts.sweep_rest <= Kit.SETTLED_M,
					"%s: %.4f m from the final place 0.5 s after the sweep (%d frames)"
					% [note, facts.sweep_rest, facts.sweep_rest_frames])


func test_v4_the_camera_path_does_not_depend_on_the_frame_interval() -> void:
	for speed: float in Kit.SPEEDS:
		for window: String in Kit.WINDOWS:
			for sequence: String in Kit.SEQUENCES:
				if sequence == Kit.SEQUENCE_120:
					continue
				var facts: Kit.PathFacts = Kit.path_facts(speed, window, sequence)
				check(facts.frames > 0 and facts.position_m <= PATH_POSITION_M
						and facts.angle_degrees <= PATH_ANGLE_DEGREES,
						"%s m/s, window %s, %s against 1/120 s: %.4f m (at %.3f s) and %.4f degrees"
						% [speed, window, sequence, facts.position_m, facts.worst_seconds,
						facts.angle_degrees] + " over %d frames" % facts.frames)


func test_v5_a_minor_recovery_is_continuous_and_a_respawn_is_one_cut() -> void:
	var placements: Dictionary[String, String] = {
		Kit.WINDOW_FALL: Kit.MARK_FALL,
		Kit.WINDOW_PLACEMENT: Kit.MARK_MAJOR_END,
	}
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			# The moves, the minor hit, and the crash after which the racer keeps its place.
			for window: String in [Kit.WINDOW_MOVES, Kit.WINDOW_MINOR, Kit.WINDOW_MAJOR]:
				var smooth: Kit.StepFacts = Kit.step_facts(speed, window, sequence)
				check(smooth.cut_frames == 0 and smooth.step_frames == 0,
						"%s m/s, %s, window %s: %d cuts and %d steps of the camera (first at frame %d)"
						% [speed, sequence, window, smooth.cut_frames, smooth.step_frames,
						smooth.first_step])
			for window: String in placements:
				var note: String = "%s m/s, %s, window %s" % [speed, sequence, window]
				var facts: Kit.StepFacts = Kit.step_facts(speed, window, sequence,
						placements[window])
				var frames: Kit.Replay = Kit.replay(speed, window, sequence)
				if not check(facts.step_frames == 1 and facts.first_cut > 0
						and facts.first_step == facts.first_cut,
						"%s: the camera steps once (%d, frame %d), in its first cut (frame %d)"
						% [note, facts.step_frames, facts.first_step, facts.first_cut]):
					continue
				var placed_tick: int = frames.source.marks[placements[window]]
				var cut_tick: int = frames.ticks[facts.first_cut]
				check(cut_tick >= placed_tick and frames.ticks[facts.first_cut - 1] < placed_tick,
						"%s: the cut is the first frame that draws the placement (tick %d of %d)"
						% [note, cut_tick, placed_tick])
				# Every later frame of the same tick still draws the placement: the model calls
				# it a cut again, and the camera stands where the first one put it.
				check(facts.last_cut - facts.first_cut + 1 == facts.cut_frames
						and frames.ticks[facts.last_cut] == cut_tick,
						"%s: the %d cut frames draw one tick" % [note, facts.cut_frames])
				check(facts.cut_rest_error_m <= TOLERANCE,
						"%s: the cut puts the camera %.6f m from its rest place"
						% [note, facts.cut_rest_error_m])


func test_v5_the_racer_stays_inside_the_viewport_in_every_frame() -> void:
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			for window: String in Kit.WINDOWS:
				var facts: Kit.ViewFacts = Kit.view_facts(speed, window, sequence)
				check(facts.frames > 0 and facts.racer_outside_frames == 0,
						"%s m/s, %s, window %s: the racer is outside in %d of %d frames (margin %.3f)"
						% [speed, sequence, window, facts.racer_outside_frames, facts.frames,
						facts.racer_margin])


func test_v7_the_surface_and_the_hazards_ahead_stay_inside_the_viewport() -> void:
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var hazard_frames: int = 0
			for window: String in Kit.WINDOWS:
				var facts: Kit.ViewFacts = Kit.view_facts(speed, window, sequence)
				hazard_frames += facts.hazard_frames
				_check_look_ahead(facts, "%s m/s, %s, window %s" % [speed, sequence, window])
			check(hazard_frames > 0, "%s m/s, %s: frames with a hazard ahead" % [speed, sequence])


func test_reduced_motion_keeps_the_camera_height_and_v2_and_v7_still_hold() -> void:
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var note: String = "reduced motion, %s m/s, %s" % [speed, sequence]
			var frames: Kit.Replay = Kit.replay(speed, Kit.WINDOW_MOVES, sequence, true)
			var normal: Kit.Replay = Kit.replay(speed, Kit.WINDOW_MOVES, sequence)
			var highest: float = 0.0
			for lift: float in frames.lifts:
				highest = maxf(highest, absf(lift))
			check(frames.size() > 0 and highest == 0.0,
					"%s: the camera leaves its height by %s m" % [note, highest])
			check(Kit.motion_facts(speed, sequence).jump_rise > 0.1,
					"%s: without the flag the camera does follow the jump" % note)
			# What the view needs stays: the camera follows across the route as before.
			check(frames.laterals == normal.laterals and frames.route_s == normal.route_s,
					"%s: the camera follows along and across the route as without the flag" % note)
			var facts: Kit.ViewFacts = Kit.view_facts(speed, Kit.WINDOW_MOVES, sequence, true)
			check(facts.ground_frames > 0 and facts.air_frames > 0 and facts.hazard_frames > 0,
					"%s: frames on the ground, in the air and with a hazard ahead" % note)
			_check_band(facts, note)
			_check_look_ahead(facts, note)
			check_eq(facts.racer_outside_frames, 0, "%s: frames with the racer outside" % note)


## V2 on the facts of one replay.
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


## V7 on the facts of one replay.
func _check_look_ahead(facts: Kit.ViewFacts, note: String) -> void:
	check(facts.frames > 0 and facts.surface_outside_frames == 0,
			"%s: the surface 10 to 80 m ahead is outside in %d of %d frames (margin %.3f)"
			% [note, facts.surface_outside_frames, facts.frames, facts.surface_margin])
	check(facts.hazard_outside_frames == 0,
			"%s: a hazard 2 to 27 m ahead is outside in %d of %d frames (margin %.3f)"
			% [note, facts.hazard_outside_frames, facts.hazard_frames, facts.hazard_margin])
