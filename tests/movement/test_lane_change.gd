extends "res://tests/harness/suite.gd"
## Lane changes of one racer (01 "Baseline movement": "Lane change | 0.16 s", "lane change
## sweeps physical collision, never teleports", "Permit airborne lane changes, queued adjacent
## shifts with cap", "A lane change has start, target, progress and completion"). Every test
## runs at 60 and at 120 ticks per second and takes its tick counts from the tunables.

const Fixture := preload("res://tests/movement/movement_fixture.gd")

const SEED: int = 20261223
## Numerical tolerance of a comparison of two lengths in metres.
const EPSILON_M: float = 0.000000001


func test_a_lane_change_takes_its_ticks_and_moves_exactly_one_lane_width() -> void:
	for rate: int in Fixture.RATES:
		for direction: int in [-1, 1]:
			var fx: Fixture = Fixture.new(rate)
			var change_ticks: int = fx.ticks(fx.config.lane_change_seconds)
			var note: String = "%s, direction %d" % [fx.label(), direction]
			var start_lane: int = fx.state.lane_from
			var start: float = fx.state.lateral
			var target: float = fx.lane_center(start_lane + direction)
			var problems: PackedStringArray = PackedStringArray()
			var previous: float = start
			for index: int in change_ticks:
				fx.step(press_of(direction) if index == 0 else 0)
				var moved: float = (fx.state.lateral - previous) * float(direction)
				if absf(moved - fx.config.lane_width_m / float(change_ticks)) > EPSILON_M:
					problems.append("tick %d moves %s m" % [index, moved])
				previous = fx.state.lateral
				var completed: bool = fx.happened(MovementIntegrator.LANE_CHANGE_COMPLETED)
				if completed != (index == change_ticks - 1):
					problems.append("tick %d completed=%s" % [index, completed])
				if index < change_ticks - 1:
					if not fx.state.is_changing_lane():
						problems.append("tick %d is not changing" % index)
					if (target - fx.state.lateral) * float(direction) <= 0.0:
						problems.append("tick %d reached or passed the target" % index)
					if fx.state.lane_change_ticks_done != index + 1:
						problems.append("tick %d progress %d" % [index,
								fx.state.lane_change_ticks_done])
				if (index == 0) != fx.happened(MovementIntegrator.LANE_CHANGE_STARTED):
					problems.append("tick %d started flag is wrong" % index)
			check_eq(problems, PackedStringArray(), "ticks of the change, %s" % note)
			check_eq(fx.state.lateral, target, "lateral position after the change, %s" % note)
			check_near(absf(fx.state.lateral - start), fx.config.lane_width_m, EPSILON_M,
					"distance moved, %s" % note)
			check_eq(fx.state.lane_from, start_lane + direction, "lane after, %s" % note)
			check(not fx.state.is_changing_lane(), "no change is running after, %s" % note)
			check_eq(fx.state.lane_change_ticks_done, 0, "progress after, %s" % note)
			fx.run(change_ticks * 2)
			check_eq(fx.state.lateral, target, "the racer stays in its lane, %s" % note)


func test_a_second_press_during_a_change_runs_directly_after_it() -> void:
	for rate: int in Fixture.RATES:
		var change_ticks: int = Fixture.new(rate).ticks(
				Fixture.load_movement_config().lane_change_seconds)
		for second_press_tick: int in [1, change_ticks >> 1, change_ticks - 1]:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "%s, second press in tick %d" % [fx.label(), second_press_tick]
			var lane: int = fx.state.lane_from
			var problems: PackedStringArray = PackedStringArray()
			var previous: float = fx.state.lateral
			for index: int in change_ticks * 2:
				var pressed: int = 0
				if index == 0 or index == second_press_tick:
					pressed = InputFrame.LANE_RIGHT
				fx.step(pressed)
				if fx.state.lateral <= previous:
					problems.append("tick %d does not move to the right" % index)
				previous = fx.state.lateral
				var completes: bool = index == change_ticks - 1 or index == change_ticks * 2 - 1
				if fx.happened(MovementIntegrator.LANE_CHANGE_COMPLETED) != completes:
					problems.append("tick %d completed flag is wrong" % index)
				var starts: bool = index == 0 or index == change_ticks - 1
				if fx.happened(MovementIntegrator.LANE_CHANGE_STARTED) != starts:
					problems.append("tick %d started flag is wrong" % index)
				if index == change_ticks - 1 and fx.state.lateral != fx.lane_center(lane + 1):
					problems.append("the first change does not end on the lane centre")
			check_eq(problems, PackedStringArray(), "ticks of the two changes, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(lane + 2), "lateral after both, %s" % note)
			check_eq(fx.state.lane_from, lane + 2, "lane after both, %s" % note)
			check_eq(fx.state.queued_shift_count, 0, "queued shifts after both, %s" % note)
			check_eq(fx.run(change_ticks * 3) & MovementIntegrator.LANE_CHANGE_STARTED, 0,
					"no further change starts, %s" % note)


func test_a_queued_press_may_point_back() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var change_ticks: int = fx.ticks(fx.config.lane_change_seconds)
		var lane: int = fx.state.lane_from
		fx.step(InputFrame.LANE_RIGHT)
		fx.step(InputFrame.LANE_LEFT)
		fx.run_to(change_ticks)
		check_eq(fx.state.lateral, fx.lane_center(lane + 1), "after the first, %s" % fx.label())
		check_eq(fx.state.lane_to, lane, "the queued change goes back, %s" % fx.label())
		fx.run_to(change_ticks * 2)
		check_eq(fx.state.lateral, fx.lane_center(lane), "after the second, %s" % fx.label())
		check(not fx.state.is_changing_lane(), "no change is running, %s" % fx.label())


func test_a_third_press_is_dropped() -> void:
	for rate: int in Fixture.RATES:
		for third: int in [InputFrame.LANE_RIGHT, InputFrame.LANE_LEFT]:
			var fx: Fixture = Fixture.new(rate)
			fx.place(0, true)
			var change_ticks: int = fx.ticks(fx.config.lane_change_seconds)
			var note: String = "%s, third press %d" % [fx.label(), third]
			# Three presses in three ticks that follow each other, all inside the first change.
			var presses: PackedInt64Array = PackedInt64Array([InputFrame.LANE_RIGHT,
					InputFrame.LANE_RIGHT, third])
			check(presses.size() < change_ticks, "the presses fall inside one change, %s" % note)
			var started: int = 0
			var completed: int = 0
			for index: int in change_ticks * 5:
				fx.step(presses[index] if index < presses.size() else 0)
				if index == presses.size() - 1:
					check_eq(fx.state.queued_shift_count, 1, "queued after three, %s" % note)
				started += 1 if fx.happened(MovementIntegrator.LANE_CHANGE_STARTED) else 0
				completed += 1 if fx.happened(MovementIntegrator.LANE_CHANGE_COMPLETED) else 0
			check_eq(started, 2, "changes started, %s" % note)
			check_eq(completed, 2, "changes completed, %s" % note)
			check_eq(fx.state.lane_from, 2, "lane at the end, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(2), "lateral at the end, %s" % note)


func test_the_queue_has_room_again_once_its_shift_has_started() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		fx.place(0, true)
		var change_ticks: int = fx.ticks(fx.config.lane_change_seconds)
		fx.step(InputFrame.LANE_RIGHT)
		fx.step(InputFrame.LANE_RIGHT)
		fx.run_to(change_ticks)
		check_eq(fx.state.queued_shift_count, 0, "the queued shift has started, %s" % fx.label())
		fx.step(InputFrame.LANE_RIGHT)
		check_eq(fx.state.queued_shift_count, 1, "a new press is queued, %s" % fx.label())
		fx.run_to(change_ticks * 3)
		check_eq(fx.state.lateral, fx.lane_center(3), "after three changes, %s" % fx.label())
		check(not fx.state.is_changing_lane(), "no change is running, %s" % fx.label())


func test_no_change_goes_beyond_an_outer_lane() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var change_ticks: int = probe.ticks(probe.config.lane_change_seconds)
		var last_lane: int = probe.config.lane_count - 1
		for side: int in [-1, 1]:
			var outer: int = 0 if side < 0 else last_lane
			var note: String = "%s, side %d" % [probe.label(), side]
			# A press outward in the outer lane does nothing.
			var fx: Fixture = Fixture.new(rate)
			fx.place(outer, true)
			fx.step(press_of(side))
			check(not fx.happened(MovementIntegrator.LANE_CHANGE_STARTED),
					"no change starts outward, %s" % note)
			var seen: int = fx.run(change_ticks * 2)
			check_eq(seen & MovementIntegrator.LANE_CHANGE_STARTED, 0, "nor later, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(outer), "lateral unchanged, %s" % note)
			check_eq(fx.state.lane_to, outer, "lane unchanged, %s" % note)
			# The racer is not stuck: a press inward still works.
			fx.step(press_of(-side))
			check(fx.happened(MovementIntegrator.LANE_CHANGE_STARTED),
					"a change inward starts, %s" % note)
			# A queued press that would leave the track is dropped.
			var queued: Fixture = Fixture.new(rate)
			queued.place(outer - side, true)
			var furthest: float = absf(queued.state.lateral)
			queued.step(press_of(side))
			queued.step(press_of(side))
			check_eq(queued.state.queued_shift_count, 0, "nothing is queued outward, %s" % note)
			for index: int in change_ticks * 3:
				queued.step()
				furthest = maxf(furthest, absf(queued.state.lateral))
			check_eq(queued.state.lane_from, outer, "the racer ends in the outer lane, %s" % note)
			check_eq(furthest, absf(queued.lane_center(outer)),
					"largest distance from the centreline, %s" % note)


func test_a_lane_change_started_airborne_completes() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var change_ticks: int = fx.ticks(fx.config.lane_change_seconds)
		var air_ticks: int = fx.ticks(fx.config.jump_air_seconds)
		var press_tick: int = fx.moment()
		check(air_ticks > press_tick + change_ticks,
				"the jump outlasts the change, so the whole change is airborne, %s" % fx.label())
		var lane: int = fx.state.lane_from
		fx.step(InputFrame.JUMP)
		fx.run_to(press_tick)
		check_eq(fx.state.mode, MotionState.Mode.AIRBORNE, "airborne before, %s" % fx.label())
		fx.step(InputFrame.LANE_LEFT)
		check(fx.happened(MovementIntegrator.LANE_CHANGE_STARTED),
				"the change starts in the air, %s" % fx.label())
		var seen: int = fx.run(change_ticks - 2)
		check_eq(seen & MovementIntegrator.LANE_CHANGE_COMPLETED, 0, "not early, %s" % fx.label())
		fx.step()
		check(fx.happened(MovementIntegrator.LANE_CHANGE_COMPLETED),
				"the change completes after its ticks, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.AIRBORNE, "still airborne, %s" % fx.label())
		check_eq(fx.state.lateral, fx.lane_center(lane - 1), "lateral after, %s" % fx.label())
		check_eq(fx.state.lane_from, lane - 1, "lane after, %s" % fx.label())


func test_jump_slide_and_landing_do_not_disturb_a_running_change() -> void:
	for rate: int in Fixture.RATES:
		var plain: Fixture = Fixture.new(rate)
		var change_ticks: int = plain.ticks(plain.config.lane_change_seconds)
		var air_ticks: int = plain.ticks(plain.config.jump_air_seconds)
		# The lateral path of a change on the ground, tick by tick.
		var path: PackedFloat64Array = PackedFloat64Array()
		for index: int in change_ticks:
			plain.step(InputFrame.LANE_RIGHT if index == 0 else 0)
			path.append(plain.state.lateral)
		# The same change with a jump after it has begun.
		var other_after: int = plain.moment()
		check(other_after > 0 and other_after < change_ticks,
				"the other press falls inside the change, %s" % plain.label())
		var jumping: Fixture = Fixture.new(rate)
		check_eq(lateral_path(jumping, 0, change_ticks, other_after, InputFrame.JUMP), path,
				"a jump during the change, %s" % plain.label())
		check_eq(jumping.state.mode, MotionState.Mode.AIRBORNE,
				"the racer is in the air at its end, %s" % plain.label())
		# With a slide after it has begun.
		var sliding: Fixture = Fixture.new(rate)
		check_eq(lateral_path(sliding, 0, change_ticks, other_after, InputFrame.SLIDE), path,
				"a slide during the change, %s" % plain.label())
		check(sliding.state.low_profile, "the slide is still on, %s" % plain.label())
		# With the landing of a jump in the middle of it.
		var landing: Fixture = Fixture.new(rate)
		landing.step(InputFrame.JUMP)
		var press_tick: int = air_ticks - (change_ticks >> 1)
		landing.run_to(press_tick)
		var seen: int = 0
		var landing_path: PackedFloat64Array = PackedFloat64Array()
		for index: int in change_ticks:
			seen |= landing.step(InputFrame.LANE_RIGHT if index == 0 else 0)
			landing_path.append(landing.state.lateral)
		check(seen & MovementIntegrator.LANDED != 0, "the racer lands in it, %s" % plain.label())
		check_eq(landing_path, path, "a landing during the change, %s" % plain.label())


func test_a_press_in_the_tick_after_a_change_starts_the_next_at_once() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var change_ticks: int = fx.ticks(fx.config.lane_change_seconds)
		var lane: int = fx.state.lane_from
		fx.step(InputFrame.LANE_LEFT)
		fx.run_to(change_ticks)
		fx.step(InputFrame.LANE_LEFT)
		check(fx.happened(MovementIntegrator.LANE_CHANGE_STARTED), "it starts, %s" % fx.label())
		check(fx.state.lateral < fx.lane_center(lane - 1), "and moves at once, %s" % fx.label())
		fx.run_to(change_ticks * 2)
		check_eq(fx.state.lateral, fx.lane_center(lane - 2), "two lanes left, %s" % fx.label())


func test_random_presses_never_teleport_or_leave_the_track() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var change_ticks: int = fx.ticks(fx.config.lane_change_seconds)
		var largest_step: float = fx.config.lane_width_m / float(change_ticks) + EPSILON_M
		var left_edge: float = fx.lane_center(0)
		var right_edge: float = fx.lane_center(fx.config.lane_count - 1)
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = SEED + rate
		var problems: PackedStringArray = PackedStringArray()
		var changes: int = 0
		var previous: float = fx.state.lateral
		for index: int in fx.ticks(120.0):
			var draw: int = generator.randi_range(0, 99)
			var pressed: int = 0
			if draw < 12:
				pressed = InputFrame.LANE_LEFT
			elif draw < 24:
				pressed = InputFrame.LANE_RIGHT
			elif draw < 27:
				pressed = InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT
			elif draw < 30:
				pressed = InputFrame.JUMP
			elif draw < 33:
				pressed = InputFrame.SLIDE
			fx.step(pressed)
			changes += 1 if fx.happened(MovementIntegrator.LANE_CHANGE_COMPLETED) else 0
			var state: MotionState = fx.state
			if absf(state.lateral - previous) > largest_step:
				problems.append("tick %d moves %s m" % [index, state.lateral - previous])
			if state.lateral < left_edge or state.lateral > right_edge:
				problems.append("tick %d is off the track at %s" % [index, state.lateral])
			if not fx.params.is_lane(state.lane_from) or not fx.params.is_lane(state.lane_to):
				problems.append("tick %d has a lane that does not exist" % index)
			if absi(state.lane_to - state.lane_from) > 1:
				problems.append("tick %d changes by more than one lane" % index)
			if state.queued_shift_count > fx.config.max_queued_lane_shifts:
				problems.append("tick %d has %d queued" % [index, state.queued_shift_count])
			if not state.is_changing_lane() and state.lateral != fx.lane_center(state.lane_from):
				problems.append("tick %d rests beside its lane centre" % index)
			previous = state.lateral
		check_eq(problems, PackedStringArray(), "problems in two minutes, %s" % fx.label())
		check(changes > 100, "lane changes completed, %s: %d" % [fx.label(), changes])


func press_of(direction: int) -> int:
	return InputFrame.LANE_RIGHT if direction > 0 else InputFrame.LANE_LEFT


## The lateral position after each of `count` ticks of a change to the right that is pressed in
## tick `press_tick`, with `other_press` pressed `other_after` ticks later.
func lateral_path(fx: Fixture, press_tick: int, count: int, other_after: int,
		other_press: int) -> PackedFloat64Array:
	var path: PackedFloat64Array = PackedFloat64Array()
	fx.run_to(press_tick)
	for index: int in count:
		var pressed: int = InputFrame.LANE_RIGHT if index == 0 else 0
		if index == other_after:
			pressed |= other_press
		fx.step(pressed)
		path.append(fx.state.lateral)
	return path
