extends "res://tests/harness/suite.gd"
## Rules I1 and I2 of docs/plans/PHASE_03.md section 4.3 (task 03-traversal-validation): on the
## Phase 03 course and on each template alone, at 60 and 120 ticks per second and at 12 and 18 m/s,
## the reachability checker `TraversalChecker` proves for every hazard row of every route a safe
## continuation with baseline movement from every state of the reachable set, and every safe path
## that it reports for the course is replayed in `RaceSimulation` without a hit or a fall and ends
## in the motion that the checker gave, byte for byte. The 36 checks run side by side once per run
## (tests/track_generation/traversal_kit.gd).

const Traversal := preload("res://tests/track_generation/traversal_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

## The hazard rows of each configuration (docs/TRACK_SEGMENT_GUIDE.md section 4).
const ROWS: Dictionary[String, int] = {
	"course": 26, "S01": 2, "U05": 3, "U06": 2, "R02": 5, "R03": 4, "R04": 1, "F01": 7, "F02": 2,
}
## The bits of baseline movement: lane presses, JUMP and SLIDE.
const BASELINE: int = (InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT | InputFrame.JUMP
		| InputFrame.SLIDE)

## The 36 checks side by side, and the replays of the course side by side.
func get_timeout_msec() -> int:
	return 30000


func test_every_row_of_every_configuration_has_a_safe_continuation_from_its_reachable_set() -> void:
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	check_eq(checked.size(), Traversal.course_names().size() * Kit.RATES.size()
			* Traversal.SPEEDS.size(), "configurations checked")
	for name: String in Traversal.course_names():
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				var key: String = Traversal.config_key(name, rate, speed)
				var checker: TraversalChecker = checked[key]
				for problem: String in checker.problems:
					fail("%s: %s" % [key, problem])
				check_eq(checker.problems.size(), 0, "problems of %s" % key)
				check_eq(checker.rows_checked, ROWS[name], "rows checked of %s" % key)
				check_eq(checker.paths.size(), checker.classes_checked,
						"safe paths of %s, one per start class" % key)
				check(checker.classes_checked >= ROWS[name] * 2,
						"start classes of %s: %d" % [key, checker.classes_checked])


func test_the_course_holds_the_rows_of_the_templates_and_every_start_kind_is_exercised() -> void:
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	var alone: int = 0
	for name: String in Traversal.course_names():
		if name != Traversal.COURSE:
			alone += int(ROWS[name])
	check_eq(alone, ROWS[Traversal.COURSE], "rows of the eight templates alone and of the course")
	var everywhere: Dictionary[int, int] = {}
	for key: String in checked:
		var kinds: Dictionary[int, int] = {}
		for path: Dictionary in checked[key].paths:
			var kind: int = path["start_kind"]
			kinds[kind] = int(kinds.get(kind, 0)) + 1
			everywhere[kind] = int(everywhere.get(kind, 0)) + 1
		if not key.begins_with(Traversal.COURSE):
			continue
		# On the course: free racers, racers in the air after a row, on a rail and at an anchor.
		for kind: int in [TraversalChecker.Start.FREE, TraversalChecker.Start.AIRBORNE,
				TraversalChecker.Start.GRIND, TraversalChecker.Start.ANCHOR]:
			check(int(kinds.get(kind, 0)) > 0, "paths from start kind %d on %s: %s"
					% [kind, key, kinds])
	# No row of the data lies before the line of the start grid, and no overhead row follows a
	# row closer than the slide bound: the starts of the grid and of a slide are exercised by the
	# fixtures of tests/track_generation/test_traversal_fixtures.gd.
	for kind: int in [TraversalChecker.Start.FREE, TraversalChecker.Start.AIRBORNE,
			TraversalChecker.Start.GRIND, TraversalChecker.Start.EVENT,
			TraversalChecker.Start.ANCHOR]:
		check(int(everywhere.get(kind, 0)) > 0, "paths from start kind %d in the 36 checks: %s"
				% [kind, everywhere])
	for kind: int in [TraversalChecker.Start.GRID, TraversalChecker.Start.SLIDING]:
		check_eq(int(everywhere.get(kind, 0)), 0, "paths from start kind %d in the 36 checks: %s"
				% [kind, everywhere])


func test_the_bounds_of_actions_started_before_a_line_are_those_of_the_movement() -> void:
	# Rule I2: what a racer started before a line ends within the bound, by the real movement.
	for rate: int in Kit.RATES:
		for speed: float in Traversal.SPEEDS:
			var key: String = Traversal.config_key(Traversal.COURSE, rate, speed)
			var checker: TraversalChecker = Traversal.checked()[key]
			var params: MovementParams = checker.get_probe().params
			check_eq(checker.lateral_bound_ticks(), (1 + params.max_queued_lane_shifts)
					* params.lane_change_ticks, "lateral bound of %s" % key)
			check_eq(checker.vertical_bound_ticks(), params.jump_air_ticks
					+ params.jump_buffer_ticks, "vertical bound of %s" % key)
			check_eq(checker.slide_bound_ticks(), params.slide_ticks + params.slide_buffer_ticks,
					"slide bound of %s" % key)
			var lateral: int = _ticks_until_settled(params, [InputFrame.LANE_LEFT,
					InputFrame.LANE_RIGHT], 0)
			check_eq(lateral, checker.lateral_bound_ticks(),
					"ticks of a lane change and the shift queued behind it, %s" % key)
			# A press of JUMP in the air, `jump_buffer_ticks` before the landing, jumps again on it.
			var rejump: int = _ticks_until_settled(params, [InputFrame.JUMP],
					params.jump_air_ticks - params.jump_buffer_ticks + 1)
			check(rejump <= checker.vertical_bound_ticks(),
					"ticks of a buffered jump after the press, %s: %d" % [key, rejump])
			var reslide: int = _ticks_until_settled(params, [InputFrame.SLIDE],
					params.slide_ticks - params.slide_buffer_ticks + 1)
			check(reslide <= checker.slide_bound_ticks(),
					"ticks of a buffered slide after the press, %s: %d" % [key, reslide])


func test_no_safe_path_presses_anything_but_baseline_movement_or_contradictory_actions() -> void:
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	for key: String in checked:
		var other: int = 0
		var contradictory: int = 0
		for path: Dictionary in checked[key].paths:
			for bits: int in (path["presses"] as PackedInt32Array):
				if (bits & ~BASELINE) != 0:
					other += 1
				var both_actions: int = InputFrame.JUMP | InputFrame.SLIDE
				var both_lanes: int = InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT
				if (bits & both_actions) == both_actions or (bits & both_lanes) == both_lanes:
					contradictory += 1
		check_eq(other, 0, "ticks of the paths of %s with E, Shift, a card or JUMP_CONTEXT" % key)
		check_eq(contradictory, 0, "ticks of the paths of %s with two contradictory presses"
				% key)


func test_every_safe_path_of_the_course_replays_in_the_race_without_a_hit() -> void:
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	var course: RaceCourse = Traversal.course_of(Traversal.COURSE)
	var keys: PackedStringArray = PackedStringArray()
	var races: Array[RaceSimulation] = []
	var paths: Array[Array] = []
	var failures: Array[Array] = []
	for rate: int in Kit.RATES:
		for speed: float in Traversal.SPEEDS:
			var key: String = Traversal.config_key(Traversal.COURSE, rate, speed)
			var simulation: RaceSimulation = Traversal.replay_race(course, rate, speed)
			if not check_not_null(simulation, "the race of the replay of %s" % key):
				return
			keys.append(key)
			races.append(simulation)
			paths.append(checked[key].paths)
			failures.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			var typed: Array[Dictionary] = []
			typed.assign(paths[index])
			failures[index].append_array(Traversal.replay_failures(races[index], typed)),
			races.size())
	var replayed: int = 0
	for index: int in keys.size():
		replayed += paths[index].size()
		for failure: String in failures[index]:
			fail("%s: %s" % [keys[index], failure])
		check_eq(failures[index].size(), 0, "paths of %s that the race does not replay"
				% keys[index])
	var all_paths: int = 0
	for key: String in checked:
		all_paths += checked[key].paths.size() if key.begins_with(Traversal.COURSE) else 0
	check_eq(replayed, all_paths, "every safe path of the course is replayed")
	check(replayed >= ROWS[Traversal.COURSE] * 4 * 2, "safe paths replayed: %d" % replayed)


## The ticks from the first press of `bits` (one per tick, from a free racer in the middle lane at
## the base speed, after `before` ticks of a jump or a slide that the first press of `bits` also
## started if `before` > 0) until the racer is on the ground with nothing running.
func _ticks_until_settled(params: MovementParams, bits: Array, before: int) -> int:
	var integrator: MovementIntegrator = MovementIntegrator.new(params)
	var state: MotionState = MotionState.new()
	state.reset_to_lane(params.middle_lane(), params.lane_center(params.middle_lane()))
	state.forward_speed = params.base_speed
	var input: InputFrame = InputFrame.new()
	var tick: int = 0
	# Before: the action of the first press runs `before` ticks.
	if before > 0:
		input.pressed = int(bits[0])
		integrator.step(state, input, 1.0, null)
		tick += 1
		input.pressed = 0
		while tick < before:
			input.tick = tick
			integrator.step(state, input, 1.0, null)
			tick += 1
	var first: int = tick
	for index: int in bits.size():
		input.tick = tick
		input.pressed = int(bits[index])
		integrator.step(state, input, 1.0, null)
		tick += 1
	input.pressed = 0
	while (state.is_changing_lane() or state.queued_shift_count > 0
			or state.mode != MotionState.Mode.GROUNDED or state.jump_buffer_ticks_left > 0
			or state.slide_buffer_ticks_left > 0) and tick - first < 4 * params.ticks_per_second:
		input.tick = tick
		integrator.step(state, input, 1.0, null)
		tick += 1
	return tick - first
