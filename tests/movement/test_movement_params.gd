extends "res://tests/harness/suite.gd"
## `MovementParams`: the tunables of `MovementConfig` converted once for one tick rate
## (docs/TECHNICAL_PLAN.md TD-002 item 5 and TD-007: "the simulation takes an immutable copy of
## the values converted to ticks"). Every test runs at 60 and at 120 ticks per second.

const Fixture := preload("res://tests/movement/movement_fixture.gd")

const EPSILON: float = 0.000000000001


func test_every_duration_is_converted_with_seconds_to_ticks() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var config: MovementConfig = fx.config
		var note: String = fx.label()
		check_eq(fx.params.ticks_per_second, rate, "ticks per second, %s" % note)
		check_eq(fx.params.tick_seconds, fx.simulation.tick_seconds(), "tick length, %s" % note)
		check_eq(fx.params.lane_change_ticks, fx.ticks(config.lane_change_seconds),
				"lane change ticks, %s" % note)
		check_eq(fx.params.slide_ticks, fx.ticks(config.slide_seconds), "slide ticks, %s" % note)
		check_eq(fx.params.jump_buffer_ticks, fx.ticks(config.jump_buffer_seconds),
				"jump buffer ticks, %s" % note)
		check_eq(fx.params.slide_buffer_ticks, fx.ticks(config.slide_buffer_seconds),
				"slide buffer ticks, %s" % note)
		check_eq(fx.params.coyote_ticks, fx.ticks(config.coyote_seconds),
				"coyote ticks, %s" % note)
		check_eq(fx.params.jump_air_ticks, fx.ticks(config.jump_air_seconds),
				"jump air ticks, %s" % note)
		check_eq(fx.params.minor_recovery_ticks, fx.ticks(config.minor_recovery_seconds),
				"minor recovery ticks, %s" % note)
		check_eq(fx.params.major_recovery_ticks, fx.ticks(config.major_recovery_seconds),
				"major recovery ticks, %s" % note)
		check_eq(fx.params.fall_recovery_ticks, fx.ticks(config.fall_recovery_seconds),
				"fall recovery ticks, %s" % note)
		check_eq(fx.params.protection_ticks, fx.ticks(config.recovery_protection_seconds),
				"protection ticks, %s" % note)


func test_the_share_of_speed_kept_after_a_minor_hit_is_taken_and_bounded() -> void:
	for rate: int in Fixture.RATES:
		var note: String = "at %d ticks per second" % rate
		var config: MovementConfig = Fixture.load_movement_config()
		check_eq(Fixture.new(rate, null, config).params.minor_hit_speed_factor,
				config.minor_hit_speed_factor, "the share of the data, %s" % note)
		config.minor_hit_speed_factor = 1.5
		check_eq(Fixture.new(rate, null, config).params.minor_hit_speed_factor, 1.0,
				"a share above 1, %s" % note)
		config.minor_hit_speed_factor = -0.5
		check_eq(Fixture.new(rate, null, config).params.minor_hit_speed_factor, 0.0,
				"a negative share, %s" % note)


func test_the_nearest_lane_of_a_lateral_position() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var note: String = fx.label()
		var count: int = fx.params.lane_count
		var width: float = fx.params.lane_width
		for lane: int in count:
			var center: float = fx.lane_center(lane)
			check_eq(fx.params.nearest_lane(center), lane, "the centre of lane %d, %s"
					% [lane, note])
			check_eq(fx.params.nearest_lane(center - 0.49 * width), lane,
					"just right of the left edge of lane %d, %s" % [lane, note])
			check_eq(fx.params.nearest_lane(center + 0.49 * width), lane,
					"just left of the right edge of lane %d, %s" % [lane, note])
		check_eq(fx.params.nearest_lane(fx.lane_center(0) - 10.0 * width), 0,
				"far beyond the left edge of the route, %s" % note)
		check_eq(fx.params.nearest_lane(fx.lane_center(count - 1) + 10.0 * width), count - 1,
				"far beyond the right edge of the route, %s" % note)
		# Halfway between two lanes: the one on the right. With a lane width of 2 m the halfway
		# points are whole numbers, which a float holds exactly.
		var config: MovementConfig = Fixture.load_movement_config()
		config.lane_width_m = 2.0
		var even: MovementParams = Fixture.new(rate, null, config).params
		for lane: int in count - 1:
			check_eq(even.nearest_lane(even.lane_center(lane) + 1.0), lane + 1,
					"halfway between lane %d and the next, %s" % [lane, note])


func test_jump_speed_and_gravity_follow_from_apex_and_air_time() -> void:
	for rate: int in Fixture.RATES:
		var params: MovementParams = Fixture.new(rate).params
		var config: MovementConfig = Fixture.load_movement_config()
		var note: String = "at %d ticks per second" % rate
		var air_seconds: float = float(params.jump_air_ticks) * params.tick_seconds
		# A body thrown up with speed v under gravity g rises v^2 / 2g and is back after 2v / g.
		check_near(params.jump_speed * params.jump_speed / (2.0 * params.gravity),
				config.jump_apex_m, EPSILON, "apex of the parabola, %s" % note)
		check_near(2.0 * params.jump_speed / params.gravity, air_seconds, EPSILON,
				"air time of the parabola, %s" % note)
		check_near(params.gravity_speed_step, params.gravity * params.tick_seconds, EPSILON,
				"speed that gravity takes per tick, %s" % note)
		check_near(params.gravity_height_step,
				0.5 * params.gravity * params.tick_seconds * params.tick_seconds, EPSILON,
				"height that gravity takes per tick, %s" % note)
		check(params.gravity > 0.0 and params.jump_speed > 0.0, "both are positive, %s" % note)


func test_speed_values_are_taken_and_converted() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var config: MovementConfig = fx.config
		var note: String = fx.label()
		check_eq(fx.params.base_speed, config.base_speed_mps, "base speed, %s" % note)
		check_eq(fx.params.speed_cap, config.speed_cap_mps, "speed cap, %s" % note)
		check_near(fx.params.ease_fraction,
				1.0 - exp(-config.acceleration_ease_rate / float(rate)), EPSILON,
				"share of the speed gap closed per tick, %s" % note)
		check_near(fx.params.min_speed_step, config.min_acceleration_mps2 / float(rate), EPSILON,
				"smallest speed step, %s" % note)
		check(fx.params.ease_fraction > 0.0 and fx.params.ease_fraction < 1.0,
				"the share is between 0 and 1, %s" % note)


func test_lane_centres_are_one_lane_width_apart_and_symmetric() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var count: int = fx.config.lane_count
		var note: String = fx.label()
		check_eq(fx.params.lane_count, count, "lane count, %s" % note)
		check_eq(fx.params.lane_width, fx.config.lane_width_m, "lane width, %s" % note)
		for lane: int in count - 1:
			check_near(fx.lane_center(lane + 1) - fx.lane_center(lane), fx.config.lane_width_m,
					EPSILON, "from lane %d to the next, %s" % [lane, note])
		for lane: int in count:
			check_eq(fx.lane_center(lane), -fx.lane_center(count - 1 - lane),
					"lane %d mirrors its opposite, %s" % [lane, note])
		check(fx.lane_center(0) < 0.0, "lane 0 is on the left, %s" % note)
		check(fx.lane_center(count - 1) > 0.0, "the last lane is on the right, %s" % note)
		check_eq(fx.lane_center(fx.params.middle_lane()), 0.0, "the middle lane, %s" % note)
		check(not fx.params.is_lane(-1), "lane -1 does not exist, %s" % note)
		check(fx.params.is_lane(0), "lane 0 exists, %s" % note)
		check(fx.params.is_lane(count - 1), "the last lane exists, %s" % note)
		check(not fx.params.is_lane(count), "no lane beyond the last, %s" % note)


func test_the_middle_lane_of_other_lane_counts() -> void:
	var expected: Dictionary[int, int] = {1: 0, 2: 0, 3: 1, 4: 1, 5: 2, 6: 2, 7: 3}
	for rate: int in Fixture.RATES:
		for count: int in expected:
			var config: MovementConfig = Fixture.load_movement_config()
			config.lane_count = count
			var params: MovementParams = Fixture.new(rate, null, config).params
			var note: String = "%d lanes at %d ticks per second" % [count, rate]
			check_eq(params.middle_lane(), expected[count], "middle lane of %s" % note)
			check_near(params.lane_center(0) + params.lane_center(count - 1), 0.0, EPSILON,
					"the outer lanes are symmetric, %s" % note)


func test_the_racer_volume_is_taken_from_the_data() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var note: String = fx.label()
		check_eq(fx.params.racer_width, fx.config.racer_width_m, "width, %s" % note)
		check_eq(fx.params.racer_length, fx.config.racer_length_m, "length, %s" % note)
		check_eq(fx.params.standing_height, fx.config.standing_height_m,
				"standing height, %s" % note)
		check_eq(fx.params.sliding_height, fx.config.sliding_height_m,
				"sliding height, %s" % note)
		check_eq(fx.params.body_height(false), fx.config.standing_height_m,
				"height while standing, %s" % note)
		check_eq(fx.params.body_height(true), fx.config.sliding_height_m,
				"height in low profile, %s" % note)


func test_a_later_change_of_the_data_does_not_reach_the_values_of_a_race() -> void:
	for rate: int in Fixture.RATES:
		var config: MovementConfig = Fixture.load_movement_config()
		var simulation: SimulationConfig = Fixture.load_simulation_config()
		simulation.ticks_per_second = rate
		var note: String = "built at %d ticks per second" % rate
		var params: MovementParams = MovementParams.new(config, simulation)
		var base_speed: float = params.base_speed
		var change_ticks: int = params.lane_change_ticks
		var tick_seconds: float = params.tick_seconds
		config.base_speed_mps *= 2.0
		config.lane_change_seconds *= 3.0
		simulation.ticks_per_second *= 2
		check_eq(params.base_speed, base_speed, "base speed after the data changed, %s" % note)
		check_eq(params.lane_change_ticks, change_ticks,
				"lane change ticks after the data changed, %s" % note)
		check_eq(params.tick_seconds, tick_seconds,
				"tick length after the rate changed, %s" % note)
		check_eq(params.ticks_per_second, rate, "the rate it was built for, %s" % note)
		check_eq(simulation.ticks_per_second, rate * 2, "the rate of the data after, %s" % note)


func test_the_integrator_gives_back_the_values_it_was_built_with() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		check(fx.integrator.get_params() == fx.params,
				"get_params is the object given to the constructor, %s" % fx.label())
		check_eq(fx.integrator.get_params().ticks_per_second, rate,
				"rate of the integrator, %s" % fx.label())
		var other: MovementIntegrator = MovementIntegrator.new(Fixture.new(rate).params)
		check(other.get_params() != fx.params, "each integrator keeps its own, %s" % fx.label())


func test_the_cap_of_queued_shifts_is_bounded_by_what_the_state_can_hold() -> void:
	for rate: int in Fixture.RATES:
		var note: String = "at %d ticks per second" % rate
		var config: MovementConfig = Fixture.load_movement_config()
		config.max_queued_lane_shifts = MovementConfig.QUEUED_LANE_SHIFTS_LIMIT + 5
		check_eq(Fixture.new(rate, null, config).params.max_queued_lane_shifts,
				MovementConfig.QUEUED_LANE_SHIFTS_LIMIT, "a cap above the limit, %s" % note)
		config.max_queued_lane_shifts = -1
		check_eq(Fixture.new(rate, null, config).params.max_queued_lane_shifts, 0,
				"a negative cap, %s" % note)
		config.max_queued_lane_shifts = 0
		var fx: Fixture = Fixture.new(rate, null, config)
		# Two presses in two ticks: the first starts a change, the second has no place to wait.
		fx.step(InputFrame.LANE_RIGHT)
		fx.step(InputFrame.LANE_RIGHT)
		check(fx.state.is_changing_lane(), "the first press starts a change, %s" % note)
		check_eq(fx.state.queued_shift_count, 0, "with a cap of 0 nothing is queued, %s" % note)
		var change_ticks: int = fx.ticks(config.lane_change_seconds)
		fx.run_to(change_ticks * 3)
		check_eq(fx.state.lane_from, fx.params.middle_lane() + 1,
				"the racer moves one lane and no further, %s" % note)


func test_a_larger_cap_queues_that_many_shifts_in_their_order() -> void:
	for rate: int in Fixture.RATES:
		var config: MovementConfig = Fixture.load_movement_config()
		config.max_queued_lane_shifts = 3
		var fx: Fixture = Fixture.new(rate, null, config)
		fx.place(0, true)
		var change_ticks: int = fx.ticks(config.lane_change_seconds)
		# Right starts; right, left, right are queued; a fifth press is dropped.
		for pressed: int in [InputFrame.LANE_RIGHT, InputFrame.LANE_RIGHT, InputFrame.LANE_LEFT,
				InputFrame.LANE_RIGHT, InputFrame.LANE_RIGHT]:
			fx.step(pressed)
		check_eq(fx.state.queued_shift_count, 3, "queued shifts, %s" % fx.label())
		var lanes: PackedInt64Array = PackedInt64Array()
		for index: int in 5:
			fx.run_to(change_ticks * (index + 1))
			lanes.append(fx.state.lane_from)
		check_eq(lanes, PackedInt64Array([1, 2, 1, 2, 2]), "lane after each change, %s"
				% fx.label())
		check_eq(fx.state.lateral, fx.lane_center(2), "lateral at the end, %s" % fx.label())
