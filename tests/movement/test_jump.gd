extends "res://tests/harness/suite.gd"
## The jump of one racer (01 "Baseline movement": "Normal jump apex | 1.5 m", "Jump buffer /
## coyote time | 0.10 / 0.08 s"). Every test runs at 60 and at 120 ticks per second and takes
## its tick counts from the tunables. The ground of the coyote tests is the stub profile
## tests/movement/gap_ground.gd.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const GapGround := preload("res://tests/movement/gap_ground.gd")

## Acceptance tolerance of the apex in metres (task 01-sim-core-movement).
const APEX_TOLERANCE_M: float = 0.015
## Numerical tolerance of a comparison of two lengths in metres.
const EPSILON_M: float = 0.000000001
## Where the gap of the stub ground begins, in metres along the route.
const GAP_START_M: float = 6.0
## A gap that the racer cannot cross in any of these tests.
const ENDLESS_GAP_END_M: float = 1000000.0


func test_the_apex_is_the_configured_height_and_the_jump_lands_after_its_air_time() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var air_ticks: int = fx.ticks(fx.config.jump_air_seconds)
		var apex: float = fx.config.jump_apex_m
		var problems: PackedStringArray = PackedStringArray()
		var highest: float = 0.0
		for index: int in air_ticks:
			fx.step(InputFrame.JUMP if index == 0 else 0)
			highest = maxf(highest, fx.state.height)
			if (index == 0) != fx.happened(MovementIntegrator.JUMP_STARTED):
				problems.append("tick %d jump flag is wrong" % index)
			if (index == air_ticks - 1) != fx.happened(MovementIntegrator.LANDED):
				problems.append("tick %d landing flag is wrong" % index)
			if index < air_ticks - 1:
				if fx.state.mode != MotionState.Mode.AIRBORNE or fx.state.height <= 0.0:
					problems.append("tick %d is not in the air" % index)
				# The samples lie on the parabola through the start, the apex and the landing.
				var share: float = float(index + 1) / float(air_ticks)
				var expected: float = 4.0 * apex * share * (1.0 - share)
				if absf(fx.state.height - expected) > EPSILON_M:
					problems.append("tick %d height %s, expected %s" % [index, fx.state.height,
							expected])
		check_eq(problems, PackedStringArray(), "ticks of the jump, %s" % fx.label())
		check_near(highest, apex, APEX_TOLERANCE_M, "apex, %s" % fx.label())
		check(highest <= apex + EPSILON_M, "the apex is not exceeded, %s" % fx.label())
		check_eq(fx.state.height, 0.0, "height after the landing, %s" % fx.label())
		check_eq(fx.state.vertical_speed, 0.0, "vertical speed after, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.GROUNDED, "mode after, %s" % fx.label())
		check_eq(fx.run(air_ticks) & MovementIntegrator.JUMP_STARTED, 0,
				"one press gives one jump, %s" % fx.label())
		check_eq(fx.state.height, 0.0, "the racer stays on the ground, %s" % fx.label())


func test_the_apex_does_not_depend_on_an_odd_number_of_air_ticks() -> void:
	# With an odd number of ticks no sample lies on the apex; the highest sample is
	# apex * (1 - 1 / ticks^2). The tolerance must still hold at both rates.
	for rate: int in Fixture.RATES:
		var config: MovementConfig = Fixture.load_movement_config()
		config.jump_air_seconds += 1.0 / float(rate)
		var fx: Fixture = Fixture.new(rate, null, config)
		var air_ticks: int = fx.ticks(config.jump_air_seconds)
		check_eq(air_ticks % 2, 1, "an odd number of air ticks, %s" % fx.label())
		var highest: float = 0.0
		fx.step(InputFrame.JUMP)
		for index: int in air_ticks - 1:
			highest = maxf(highest, fx.state.height)
			fx.step()
		check(fx.happened(MovementIntegrator.LANDED), "it lands on its last tick, %s" % fx.label())
		check_near(highest, config.jump_apex_m, APEX_TOLERANCE_M, "apex, %s" % fx.label())


func test_jump_and_jump_context_start_the_same_normal_jump() -> void:
	# Phase 01: the contextual priority list of 01 "Inputs" is Phase 02 work.
	for rate: int in Fixture.RATES:
		var plain: Fixture = Fixture.new(rate)
		var context: Fixture = Fixture.new(rate)
		var both: Fixture = Fixture.new(rate)
		var differences: int = 0
		for index: int in plain.ticks(plain.config.jump_air_seconds) + plain.moment():
			plain.step(InputFrame.JUMP if index == 0 else 0)
			context.step(InputFrame.JUMP_CONTEXT if index == 0 else 0)
			both.step(InputFrame.JUMP | InputFrame.JUMP_CONTEXT if index == 0 else 0)
			if index == 0:
				check(context.happened(MovementIntegrator.JUMP_STARTED),
						"JUMP_CONTEXT starts a jump, %s" % plain.label())
			if context.state.to_bytes() != plain.state.to_bytes() or context.events != plain.events:
				differences += 1
			if both.state.to_bytes() != plain.state.to_bytes() or both.events != plain.events:
				differences += 1
		check_eq(differences, 0, "ticks in which the three jumps differ, %s" % plain.label())


func test_a_press_within_the_buffer_before_landing_jumps_on_the_landing_tick() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var air_ticks: int = probe.ticks(probe.config.jump_air_seconds)
		var buffer_ticks: int = probe.ticks(probe.config.jump_buffer_seconds)
		var landing_tick: int = air_ticks - 1
		check(landing_tick - buffer_ticks - 1 > 0, "the window fits in a jump, %s" % probe.label())
		for ticks_before: int in buffer_ticks + 1:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "press %d ticks before the landing, %s" % [ticks_before, fx.label()]
			fx.step(InputFrame.JUMP)
			var seen: int = fx.run_to(landing_tick - ticks_before)
			if ticks_before == 0:
				fx.step(InputFrame.JUMP)
			else:
				seen |= fx.step(InputFrame.JUMP)
				seen |= fx.run_to(landing_tick)
				fx.step()
			check_eq(seen & (MovementIntegrator.JUMP_STARTED | MovementIntegrator.LANDED), 0,
					"nothing happens before the landing tick, %s" % note)
			check(fx.happened(MovementIntegrator.LANDED), "the racer lands, %s" % note)
			check(fx.happened(MovementIntegrator.JUMP_STARTED), "and jumps at once, %s" % note)
			check_eq(fx.state.mode, MotionState.Mode.AIRBORNE, "mode after, %s" % note)
			check_eq(fx.state.height, 0.0, "the jump starts from the ground, %s" % note)
			check_eq(fx.state.jump_buffer_ticks_left, 0, "the press is used up, %s" % note)
			# The second jump is a whole normal jump.
			var highest: float = 0.0
			for index: int in air_ticks:
				fx.step()
				highest = maxf(highest, fx.state.height)
			check_near(highest, fx.config.jump_apex_m, APEX_TOLERANCE_M, "its apex, %s" % note)
			check(fx.happened(MovementIntegrator.LANDED), "its landing, %s" % note)
			check(not fx.happened(MovementIntegrator.JUMP_STARTED), "no third jump, %s" % note)


func test_a_press_earlier_than_the_buffer_does_not_jump() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var air_ticks: int = probe.ticks(probe.config.jump_air_seconds)
		var buffer_ticks: int = probe.ticks(probe.config.jump_buffer_seconds)
		var landing_tick: int = air_ticks - 1
		for ticks_before: int in [buffer_ticks + 1, buffer_ticks + 2, landing_tick - 1]:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "press %d ticks before the landing, %s" % [ticks_before, fx.label()]
			fx.step(InputFrame.JUMP)
			fx.run_to(landing_tick - ticks_before)
			fx.step(InputFrame.JUMP)
			check(not fx.happened(MovementIntegrator.JUMP_STARTED),
					"no second jump in the air, %s" % note)
			fx.run_to(landing_tick)
			fx.step()
			check(fx.happened(MovementIntegrator.LANDED), "the racer lands, %s" % note)
			check(not fx.happened(MovementIntegrator.JUMP_STARTED), "and stays down, %s" % note)
			check_eq(fx.state.mode, MotionState.Mode.GROUNDED, "mode after, %s" % note)
			check_eq(fx.run(buffer_ticks * 3) & MovementIntegrator.JUMP_STARTED, 0,
					"the old press never jumps, %s" % note)


func test_a_press_within_coyote_time_after_the_ground_ends_jumps() -> void:
	for rate: int in Fixture.RATES:
		var edge_tick: int = tick_of_leaving_the_ground(rate)
		var probe: Fixture = Fixture.new(rate)
		var coyote_ticks: int = probe.ticks(probe.config.coyote_seconds)
		for ticks_after: int in range(1, coyote_ticks + 1):
			var fx: Fixture = Fixture.new(rate, GapGround.new(GAP_START_M, ENDLESS_GAP_END_M))
			var note: String = "press %d ticks after the edge, %s" % [ticks_after, fx.label()]
			fx.run_to(edge_tick + 1)
			check(fx.happened(MovementIntegrator.LEFT_GROUND), "the ground ends, %s" % note)
			fx.run_to(edge_tick + ticks_after)
			var height_before: float = fx.state.height
			fx.step(InputFrame.JUMP)
			check(fx.happened(MovementIntegrator.JUMP_STARTED), "the racer jumps, %s" % note)
			check(fx.state.height > height_before, "and rises, %s" % note)
			check_near(fx.state.vertical_speed,
					fx.params.jump_speed - fx.params.gravity_speed_step, EPSILON_M,
					"with the speed of a normal jump, %s" % note)
			check_eq(fx.state.coyote_ticks_left, 0, "coyote time is used up, %s" % note)
			check_eq(fx.run(coyote_ticks * 2) & MovementIntegrator.JUMP_STARTED, 0,
					"one press gives one jump, %s" % note)


func test_a_press_after_coyote_time_does_not_jump() -> void:
	for rate: int in Fixture.RATES:
		var edge_tick: int = tick_of_leaving_the_ground(rate)
		var probe: Fixture = Fixture.new(rate)
		var coyote_ticks: int = probe.ticks(probe.config.coyote_seconds)
		var buffer_ticks: int = probe.ticks(probe.config.jump_buffer_seconds)
		for ticks_after: int in [coyote_ticks + 1, coyote_ticks + 2, coyote_ticks * 3]:
			var fx: Fixture = Fixture.new(rate, GapGround.new(GAP_START_M, ENDLESS_GAP_END_M))
			var note: String = "press %d ticks after the edge, %s" % [ticks_after, fx.label()]
			fx.run_to(edge_tick + ticks_after)
			var height_before: float = fx.state.height
			fx.step(InputFrame.JUMP)
			check(not fx.happened(MovementIntegrator.JUMP_STARTED), "no jump, %s" % note)
			check(fx.state.height < height_before, "the racer keeps falling, %s" % note)
			check_eq(fx.run(buffer_ticks * 3) & MovementIntegrator.JUMP_STARTED, 0,
					"nor later, %s" % note)


func test_the_racer_falls_from_the_edge_and_coyote_time_counts_down() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate, GapGround.new(GAP_START_M, ENDLESS_GAP_END_M))
		var coyote_ticks: int = fx.ticks(fx.config.coyote_seconds)
		var seen: int = fx.run_to(tick_of_leaving_the_ground(rate))
		check_eq(seen & MovementIntegrator.LEFT_GROUND, 0, "ground until the edge, %s" % fx.label())
		check(fx.state.s < GAP_START_M, "the racer is before the gap, %s" % fx.label())
		fx.step()
		check(fx.happened(MovementIntegrator.LEFT_GROUND), "the ground ends, %s" % fx.label())
		check(fx.state.s >= GAP_START_M, "the racer is over the gap, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.AIRBORNE, "mode, %s" % fx.label())
		check_eq(fx.state.height, 0.0, "height in the tick of the edge, %s" % fx.label())
		check_eq(fx.state.coyote_ticks_left, coyote_ticks, "coyote ticks, %s" % fx.label())
		var previous: float = fx.state.height
		var problems: PackedStringArray = PackedStringArray()
		for index: int in coyote_ticks * 2:
			fx.step()
			if fx.state.height >= previous:
				problems.append("tick %d does not fall" % index)
			if fx.state.coyote_ticks_left != maxi(0, coyote_ticks - index - 1):
				problems.append("tick %d coyote %d" % [index, fx.state.coyote_ticks_left])
			if fx.events != 0:
				problems.append("tick %d has events %d" % [index, fx.events])
			previous = fx.state.height
		check_eq(problems, PackedStringArray(), "ticks of the fall, %s" % fx.label())


func test_a_coyote_jump_carries_the_racer_over_a_gap() -> void:
	for rate: int in Fixture.RATES:
		# A gap of three metres: at the base speed a normal jump covers more.
		var gap_end: float = GAP_START_M + 3.0
		var fx: Fixture = Fixture.new(rate, GapGround.new(GAP_START_M, gap_end))
		var air_ticks: int = fx.ticks(fx.config.jump_air_seconds)
		# The press comes in the last tick of coyote time, when the racer has fallen furthest.
		fx.run_to(tick_of_leaving_the_ground(rate) + fx.ticks(fx.config.coyote_seconds))
		check(fx.state.height < 0.0, "the racer has fallen below the edge, %s" % fx.label())
		fx.step(InputFrame.JUMP)
		check(fx.happened(MovementIntegrator.JUMP_STARTED), "the coyote jump, %s" % fx.label())
		var landed_at: int = -1
		for index: int in air_ticks * 2:
			fx.step()
			if fx.happened(MovementIntegrator.LANDED):
				landed_at = index
				break
		check(landed_at >= 0, "the racer lands again, %s" % fx.label())
		check(fx.state.s >= gap_end, "beyond the gap, %s" % fx.label())
		check_eq(fx.state.height, 0.0, "on the surface, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.GROUNDED, "mode, %s" % fx.label())


func test_a_jump_in_the_tick_of_the_edge_is_a_normal_jump() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate, GapGround.new(GAP_START_M, ENDLESS_GAP_END_M))
		fx.run_to(tick_of_leaving_the_ground(rate))
		fx.step(InputFrame.JUMP)
		check(fx.happened(MovementIntegrator.JUMP_STARTED), "the racer jumps, %s" % fx.label())
		check(not fx.happened(MovementIntegrator.LEFT_GROUND),
				"a jumping racer does not run off the ground, %s" % fx.label())
		check_eq(fx.state.coyote_ticks_left, 0, "no coyote time after a jump, %s" % fx.label())


func test_there_is_no_second_jump_in_the_air() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var air_ticks: int = fx.ticks(fx.config.jump_air_seconds)
		var jumps: int = 0
		var with_coyote_time: int = 0
		for index: int in air_ticks * 2:
			# A press in every tick of the rise.
			fx.step(InputFrame.JUMP if index < (air_ticks >> 1) else 0)
			jumps += 1 if fx.happened(MovementIntegrator.JUMP_STARTED) else 0
			with_coyote_time += 1 if fx.state.coyote_ticks_left != 0 else 0
		check_eq(jumps, 1, "jumps from presses during the rise, %s" % fx.label())
		check_eq(with_coyote_time, 0, "ticks with coyote time after a jump, %s" % fx.label())


func test_a_jump_lasts_the_same_time_at_both_rates() -> void:
	var seconds: PackedFloat64Array = PackedFloat64Array()
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		fx.step(InputFrame.JUMP)
		var count: int = 1
		while not fx.happened(MovementIntegrator.LANDED) and count < rate * 5:
			fx.step()
			count += 1
		seconds.append(fx.simulation.ticks_to_seconds(count))
		check_near(seconds[seconds.size() - 1], fx.config.jump_air_seconds,
				0.5 * fx.simulation.tick_seconds(), "air time in seconds, %s" % fx.label())
	check_near(seconds[0], seconds[1], EPSILON_M, "air time at the two rates")


## The tick in which a racer at the base speed runs over the edge of the gap: its step returns
## `LEFT_GROUND`. Found by running, so that no tick count is written into this suite.
func tick_of_leaving_the_ground(rate: int) -> int:
	var fx: Fixture = Fixture.new(rate, GapGround.new(GAP_START_M, ENDLESS_GAP_END_M))
	for index: int in fx.ticks(10.0):
		fx.step()
		if fx.happened(MovementIntegrator.LEFT_GROUND):
			return index
	fail("the racer never left the ground, %s" % fx.label())
	return -1
