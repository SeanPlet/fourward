extends "res://tests/harness/suite.gd"
## Rail entry through the race on the fixture course of tests/race/rail_kit.gd (task
## 03-rail-grinding; docs/TECHNICAL_PLAN.md TD-058; 01 "Rail grinding and parkour": "Snap only
## inside valid entry tolerance and with suitable velocity"), at 60 and 120 ticks per second and at
## 12 and 18 m/s. tests/movement/test_rail_field.gd holds the entry rule at its exact boundary
## values; here a racer is written one tick before a place and stepped: `EPSILON` inside each
## tolerance it snaps, `EPSILON` outside it does not.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")

## The racer of the boundary cases comes down over rail A: it starts its tick 0.9 m up, inside the
## height band of the rail, with 1 m/s downwards.
const START_HEIGHT: float = 0.9
const FALL_SPEED: float = -1.0


func get_timeout_msec() -> int:
	return 20000


func test_the_fixture_course_has_no_problem_at_either_rate_and_speed() -> void:
	check_eq(Rails.build().problems(), PackedStringArray(), "the course of the fixture")
	check_eq(Rails.build(true, 10.0).problems(), PackedStringArray(),
			"with the blocker behind rail A and a rail cap of 10 m/s")
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var race_setup: RaceSetup = Rails.make_setup(rate, speed, Rails.build())
			check_eq(race_setup.problems(), PackedStringArray(),
					"the set-up at %d ticks/s and %s m/s" % [rate, speed])


func test_a_racer_on_the_ground_snaps_on_to_the_surface_rail_in_its_entry_volume() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var step: float = speed * simulation.get_params().tick_seconds
			var bound: float = Rails.C_ENTRY - Rails.S_TOLERANCE
			# Two ticks end before the volume, the third half a step inside it.
			check_eq(Rails.put_on_ground(simulation, bound - 2.5 * step, Rails.C_LANE, speed), OK,
					"the racer is written, %s" % note)
			for tick: int in 2:
				var before: Array[RaceEvent] = Rails.step(simulation)
				check(Kit.events_of(before, RaceEvents.GRIND_STARTED).is_empty(),
						"no snap before the volume, tick %d, %s" % [tick, note])
				check_eq(Rails.racer(simulation).grind.rail_id, Rails.NONE,
						"on no rail, tick %d, %s" % [tick, note])
			var tick_of_snap: int = simulation.get_tick()
			var events: Array[RaceEvent] = Rails.step(simulation)
			check_eq(Rails.tagged(events, RaceEvents.GRIND_STARTED, Rails.RAIL_C,
					GrindJudge.TAG_ROUTE).size(), 1, "grind_started with the tag route, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check_eq(racer.motion.mode, MotionState.Mode.GRINDING, "it grinds, %s" % note)
			check_eq(racer.grind.rail_id, Rails.RAIL_C, "on rail C, %s" % note)
			check_eq(racer.grind.entry_tick, tick_of_snap, "since this tick, %s" % note)
			check_near(racer.motion.s, bound + 0.5 * step, Rails.EPSILON,
					"half a step inside the volume, %s" % note)
			check_eq(racer.motion.height, 0.0, "on the surface, %s" % note)


func test_along_the_route_it_snaps_just_inside_each_end_of_the_volume_and_not_outside() -> void:
	var first: float = Rails.A_ENTRY - Rails.S_TOLERANCE
	var last: float = Rails.A_ENTRY + Rails.S_TOLERANCE
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			_drop(simulation, first + Rails.EPSILON, 0.0, START_HEIGHT, speed, true,
					"just inside the first end, %s" % note)
			_drop(simulation, first - Rails.EPSILON, 0.0, START_HEIGHT, speed, false,
					"just before the first end, %s" % note)
			_drop(simulation, last - Rails.EPSILON, 0.0, START_HEIGHT, speed, true,
					"just inside the last end, %s" % note)
			_drop(simulation, last + Rails.EPSILON, 0.0, START_HEIGHT, speed, false,
					"just beyond the last end, %s" % note)


func test_across_the_route_it_snaps_just_inside_the_lateral_tolerance_and_not_outside() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up"):
				continue
			for side: float in [-1.0, 1.0]:
				var note: String = "side %s, %d ticks/s, %s m/s" % [side, rate, speed]
				_drop(simulation, Rails.A_ENTRY, side * (Rails.LATERAL_TOLERANCE - Rails.EPSILON),
						START_HEIGHT, speed, true, "just inside the tolerance, %s" % note)
				_drop(simulation, Rails.A_ENTRY, side * (Rails.LATERAL_TOLERANCE + Rails.EPSILON),
						START_HEIGHT, speed, false, "just outside the tolerance, %s" % note)


func test_in_height_it_snaps_just_inside_the_band_of_the_rail_and_not_outside() -> void:
	var top: float = Rails.RAIL_HEIGHT + Rails.HEIGHT_TOLERANCE
	var bottom: float = Rails.RAIL_HEIGHT - Rails.HEIGHT_TOLERANCE
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# What the air step takes from the height of this racer in one tick.
			var sink: float = params.gravity_height_step - FALL_SPEED * params.tick_seconds
			# The upper bound is tested on the height at the end of the tick.
			_drop(simulation, Rails.A_ENTRY, 0.0, top - Rails.EPSILON + sink, speed, true,
					"it ends the tick just under the top of the band, %s" % note)
			_drop(simulation, Rails.A_ENTRY, 0.0, top + Rails.EPSILON + sink, speed, false,
					"it ends the tick just above the top of the band, %s" % note)
			# The lower bound is tested on the height at the start of the tick.
			_drop(simulation, Rails.A_ENTRY, 0.0, bottom + Rails.EPSILON, speed, true,
					"it starts the tick just above the bottom of the band, %s" % note)
			_drop(simulation, Rails.A_ENTRY, 0.0, bottom - Rails.EPSILON, speed, false,
					"it starts the tick just below the bottom of the band, %s" % note)


func test_it_snaps_at_the_minimum_entry_speed_and_not_just_below_it() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, base speed %s m/s" % [rate, speed]
			# The speed of the racer is scaled so that it runs steadily at the speed of the case.
			for slow: bool in [false, true]:
				var entry_speed: float = Rails.MIN_ENTRY_SPEED - (Rails.EPSILON if slow else 0.0)
				var simulation: RaceSimulation = Rails.make_race(rate, speed, null,
						entry_speed / speed)
				if not check_not_null(simulation, "the race is set up, %s" % note):
					continue
				_drop(simulation, Rails.A_ENTRY, 0.0, START_HEIGHT, entry_speed, not slow,
						"%s, %s" % ["just below the minimum" if slow else "at the minimum", note])
				if not slow:
					check_eq(Rails.racer(simulation).motion.forward_speed, Rails.MIN_ENTRY_SPEED,
							"it grinds at that speed, %s" % note)


func test_a_jump_from_the_ground_comes_down_on_the_rail() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# The tick of a jump in which the racer first is not rising and passes the height band
			# of the rail, by the air step alone.
			var height: float = 0.0
			var vertical: float = params.jump_speed
			var ticks: int = 0
			while ticks < 1000:
				var start: float = height
				height += vertical * params.tick_seconds - params.gravity_height_step
				vertical -= params.gravity_speed_step
				ticks += 1
				if (vertical <= 0.0 and start >= Rails.RAIL_HEIGHT - Rails.HEIGHT_TOLERANCE
						and height <= Rails.RAIL_HEIGHT + Rails.HEIGHT_TOLERANCE):
					break
			var step: float = speed * params.tick_seconds
			# It takes off so that this tick ends over the middle of the entry volume.
			check_eq(Rails.put_on_ground(simulation, Rails.A_ENTRY - float(ticks) * step,
					Rails.A_LANE, speed), OK, "the racer is written, %s" % note)
			var jump_tick: int = simulation.get_tick()
			var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			check_eq(Rails.racer(simulation).motion.mode, MotionState.Mode.AIRBORNE,
					"it jumps, %s" % note)
			for _tick: int in ticks - 2:
				events.append_array(Rails.step(simulation))
			check(Kit.events_of(events, RaceEvents.GRIND_STARTED).is_empty(),
					"no snap in the %d ticks before, %s" % [ticks - 1, note])
			check_eq(Rails.racer(simulation).grind.rail_id, Rails.NONE,
					"on no rail one tick before, %s" % note)
			var snap_tick: int = simulation.get_tick()
			events = Rails.step(simulation)
			check_eq(Rails.tagged(events, RaceEvents.GRIND_STARTED, Rails.RAIL_A,
					GrindJudge.TAG_JUMP).size(), 1, "grind_started with the tag jump, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check_eq(racer.motion.mode, MotionState.Mode.GRINDING, "it grinds, %s" % note)
			check_eq(racer.grind.rail_id, Rails.RAIL_A, "on rail A, %s" % note)
			check_eq(racer.grind.entry_tick, snap_tick, "since the tick of the snap, %s" % note)
			check_eq(racer.grind.jump_tick, jump_tick, "from the jump of that tick, %s" % note)
			check_eq(racer.motion.height, Rails.RAIL_HEIGHT, "at the height of the rail, %s" % note)
			check_eq(racer.motion.vertical_speed, 0.0, "it falls no more, %s" % note)
			check_eq(racer.motion.lateral, Rails.lane_center(0, Rails.A_LANE),
					"on the line of the rail, %s" % note)
			check_near(racer.motion.s, Rails.A_ENTRY, Rails.EPSILON,
					"over the middle of the entry volume, %s" % note)


func test_a_lane_change_on_to_the_surface_rail_snaps_in_its_last_quarter() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var change_ticks: int = simulation.get_params().lane_change_ticks
			# The first tick of the lane change that ends inside the lateral tolerance of the rail.
			var snap_tick: int = 1
			while (Rails.LANE_WIDTH * (1.0 - float(snap_tick) / float(change_ticks))
					> Rails.LATERAL_TOLERANCE):
				snap_tick += 1
			check(snap_tick > 1 and snap_tick < change_ticks,
					"the snap comes inside the lane change (tick %d of %d), %s"
					% [snap_tick, change_ticks, note])
			check_eq(Rails.put_on_ground(simulation, Rails.C_START + 0.5, Rails.C_LANE + 1, speed),
					OK, "the racer is written, %s" % note)
			var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.LANE_LEFT)
			for _tick: int in snap_tick - 2:
				events.append_array(Rails.step(simulation))
			check(Kit.events_of(events, RaceEvents.GRIND_STARTED).is_empty(),
					"no snap in the %d ticks before, %s" % [snap_tick - 1, note])
			var before: RacerState = Rails.racer(simulation)
			check(absf(before.motion.lateral - Rails.lane_center(0, Rails.C_LANE))
					> Rails.LATERAL_TOLERANCE, "it is still outside the tolerance, %s" % note)
			check(before.motion.s >= Rails.C_ENTRY - Rails.S_TOLERANCE
					and before.motion.s <= Rails.C_ENTRY + Rails.S_TOLERANCE,
					"and inside the volume along the route, %s" % note)
			events = Rails.step(simulation)
			check_eq(Rails.tagged(events, RaceEvents.GRIND_STARTED, Rails.RAIL_C,
					GrindJudge.TAG_ROUTE).size(), 1, "grind_started with the tag route, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check_eq(racer.motion.mode, MotionState.Mode.GRINDING, "it grinds, %s" % note)
			check_eq(racer.motion.lateral, Rails.lane_center(0, Rails.C_LANE),
					"on the line of the rail, %s" % note)
			check(not racer.motion.is_changing_lane() and racer.motion.lane_to == Rails.C_LANE,
					"its lane change is over, %s" % note)


func test_it_does_not_snap_rising_sliding_stumbling_below_the_surface_or_moving_away() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var step: float = speed * simulation.get_params().tick_seconds
			# Rising through the band of rail A.
			Rails.put_in_air(simulation, Rails.A_ENTRY - step, Rails.A_LANE, speed, 0.7, 3.0)
			_expect_no_snap(Rails.step(simulation), simulation, "a racer that rises, %s" % note)
			# On the ground under rail A.
			Rails.put_on_ground(simulation, Rails.A_ENTRY - step, Rails.A_LANE, speed)
			_expect_no_snap(Rails.step(simulation), simulation, "under the rail, %s" % note)
			# In the air over rail A, in a lane change to the next lane.
			var state: RaceState = _placed(simulation, Rails.A_ENTRY - step, Rails.A_LANE, speed)
			state.racers[0].motion.mode = MotionState.Mode.AIRBORNE
			state.racers[0].motion.height = START_HEIGHT
			state.racers[0].motion.vertical_speed = FALL_SPEED
			state.racers[0].motion.lane_to = Rails.A_LANE + 1
			check_eq(Kit.write_state(simulation, state), OK, "the racer is written, %s" % note)
			_expect_no_snap(Rails.step(simulation), simulation,
					"a racer that moves to another lane, %s" % note)
			check(absf(Rails.racer(simulation).motion.lateral - Rails.lane_center(0, Rails.A_LANE))
					< Rails.LATERAL_TOLERANCE, "it was inside the tolerance, %s" % note)
			# Falling from below the surface in the volume of rail C; from just above it snaps.
			Rails.put_in_air(simulation, Rails.C_ENTRY - step, Rails.C_LANE, speed,
					-Rails.EPSILON, -2.0)
			_expect_no_snap(Rails.step(simulation), simulation,
					"a racer that started the tick below the surface, %s" % note)
			Rails.put_in_air(simulation, Rails.C_ENTRY - step, Rails.C_LANE, speed, 0.2, -2.0)
			check_eq(Rails.tagged(Rails.step(simulation), RaceEvents.GRIND_STARTED, Rails.RAIL_C,
					GrindJudge.TAG_JUMP).size(), 1, "from 0.2 m above it snaps, %s" % note)
			# A slide and a stumble through the volume of rail C: no snap while each lasts, and
			# the snap in the first tick after it.
			for stumble: bool in [false, true]:
				var what: String = "stumbling" if stumble else "sliding"
				state = _placed(simulation, Rails.C_ENTRY - Rails.S_TOLERANCE, Rails.C_LANE, speed)
				if stumble:
					state.racers[0].motion.recovery = MotionState.Recovery.MINOR
					state.racers[0].motion.recovery_ticks_left = 3
				else:
					state.racers[0].motion.mode = MotionState.Mode.SLIDING
					state.racers[0].motion.low_profile = true
					state.racers[0].motion.slide_ticks_left = 3
				check_eq(Kit.write_state(simulation, state), OK, "%s is written, %s" % [what, note])
				for tick: int in 3:
					_expect_no_snap(Rails.step(simulation), simulation,
							"%s, tick %d, %s" % [what, tick, note])
				check_eq(Rails.tagged(Rails.step(simulation), RaceEvents.GRIND_STARTED,
						Rails.RAIL_C, GrindJudge.TAG_ROUTE).size(), 1,
						"after %s it snaps, %s" % [what, note])


## Writes the racer into the air one tick before `end_s` over rail A, `lateral_offset` beside its
## line, `start_height` up and falling, steps one tick and checks that it snapped, or did not.
func _drop(simulation: RaceSimulation, end_s: float, lateral_offset: float, start_height: float,
		speed: float, snaps: bool, note: String) -> void:
	var step: float = speed * simulation.get_params().tick_seconds
	check_eq(Rails.put_in_air(simulation, end_s - step, Rails.A_LANE, speed, start_height,
			FALL_SPEED, lateral_offset), OK, "the racer is written: %s" % note)
	var tick: int = simulation.get_tick()
	var events: Array[RaceEvent] = Rails.step(simulation)
	var racer: RacerState = Rails.racer(simulation)
	check_near(racer.motion.s, end_s, 0.001 * Rails.EPSILON, "the tick ends there: %s" % note)
	if not snaps:
		_expect_no_snap(events, simulation, note)
		check_eq(racer.motion.mode, MotionState.Mode.AIRBORNE, "it falls on: %s" % note)
		return
	check_eq(Rails.tagged(events, RaceEvents.GRIND_STARTED, Rails.RAIL_A,
			GrindJudge.TAG_JUMP).size(), 1, "grind_started with the tag jump: %s" % note)
	check_eq(racer.motion.mode, MotionState.Mode.GRINDING, "it grinds: %s" % note)
	check_eq(racer.grind.rail_id, Rails.RAIL_A, "on rail A: %s" % note)
	check_eq(racer.grind.entry_tick, tick, "since this tick: %s" % note)
	check_eq(racer.motion.height, Rails.RAIL_HEIGHT, "at the height of the rail: %s" % note)
	check_eq(racer.motion.lateral, Rails.lane_center(0, Rails.A_LANE),
			"on the line of the rail: %s" % note)


func _expect_no_snap(events: Array[RaceEvent], simulation: RaceSimulation, note: String) -> void:
	check(Kit.events_of(events, RaceEvents.GRIND_STARTED).is_empty(),
			"no grind_started: %s" % note)
	var racer: RacerState = Rails.racer(simulation)
	check_eq(racer.grind.rail_id, Rails.NONE, "on no rail: %s" % note)
	check_ne(racer.motion.mode, MotionState.Mode.GRINDING, "it does not grind: %s" % note)


## The state of the race with its racer on the ground of the main route, for a test to change
## before it writes it.
func _placed(simulation: RaceSimulation, s: float, lane: int, speed: float) -> RaceState:
	Rails.put_on_ground(simulation, s, lane, speed)
	return Kit.read_state(simulation)
