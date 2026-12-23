extends "res://tests/harness/suite.gd"
## Forward motion of one racer (01 "Baseline movement": "Base forward speed | 12 m/s", "Global
## supported speed cap | 18 m/s", "Forward acceleration is eased"; 01 "Boost and Overdrive":
## speed bonuses "resolve using strongest active speed multiplier" and the effective forward
## speed is capped). Boost logic is Phase 02 work: the tests pass the multiplier in. Every test
## runs at 60 and at 120 ticks per second.

const Fixture := preload("res://tests/movement/movement_fixture.gd")

const SEED: int = 20261223
## Acceptance tolerance of a distance in metres (task 01-sim-core-movement).
const DISTANCE_TOLERANCE_M: float = 0.01
## Numerical tolerance of a comparison of two speeds in metres per second.
const EPSILON_MPS: float = 0.000000001


func test_from_rest_the_speed_rises_to_the_base_speed_without_overshoot() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		fx.place(fx.params.middle_lane(), false)
		var base: float = fx.config.base_speed_mps
		check_eq(fx.state.forward_speed, 0.0, "speed at rest, %s" % fx.label())
		# The acceleration is never below its smallest value, which bounds the time.
		var limit: int = fx.ticks(base / fx.config.min_acceleration_mps2) + 1
		var problems: PackedStringArray = PackedStringArray()
		var previous_speed: float = 0.0
		var previous_gain: float = INF
		var previous_s: float = 0.0
		var reached_at: int = -1
		for index: int in limit:
			fx.step()
			var speed: float = fx.state.forward_speed
			var gain: float = speed - previous_speed
			if speed > base:
				problems.append("tick %d overshoots with %s" % [index, speed])
			if reached_at < 0 and gain <= 0.0:
				problems.append("tick %d does not gain speed" % index)
			if reached_at >= 0 and speed != base:
				problems.append("tick %d leaves the base speed" % index)
			if gain > previous_gain + EPSILON_MPS:
				problems.append("tick %d accelerates harder than the tick before" % index)
			if fx.state.s <= previous_s:
				problems.append("tick %d does not move forward" % index)
			if reached_at < 0 and speed == base:
				reached_at = index
			previous_speed = speed
			previous_gain = gain
			previous_s = fx.state.s
		check_eq(problems, PackedStringArray(), "ticks of the acceleration, %s" % fx.label())
		check(reached_at >= 0, "the base speed is reached exactly, %s" % fx.label())
		check_eq(fx.state.forward_speed, base, "speed at the end, %s" % fx.label())


func test_the_acceleration_follows_the_eased_curve_at_both_rates() -> void:
	var probe_seconds: float = 0.25
	var speeds: PackedFloat64Array = PackedFloat64Array()
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		fx.place(fx.params.middle_lane(), false)
		var base: float = fx.config.base_speed_mps
		var count: int = fx.ticks(probe_seconds)
		var seconds: float = fx.simulation.ticks_to_seconds(count)
		var expected: float = base * (1.0 - exp(-fx.config.acceleration_ease_rate * seconds))
		check((base - expected) * fx.params.ease_fraction > fx.params.min_speed_step,
				"the probe lies in the eased part of the curve, %s" % fx.label())
		fx.run(count)
		check_near(fx.state.forward_speed, expected, EPSILON_MPS,
				"speed after %s s, %s" % [seconds, fx.label()])
		speeds.append(fx.state.forward_speed)
	check_near(speeds[0], speeds[1], EPSILON_MPS, "speed after %s s at the two rates"
			% probe_seconds)


func test_the_distance_from_rest_is_the_same_at_both_rates() -> void:
	var distances: PackedFloat64Array = PackedFloat64Array()
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		fx.place(fx.params.middle_lane(), false)
		fx.run(fx.ticks(3.0))
		check_eq(fx.state.forward_speed, fx.config.base_speed_mps,
				"the base speed is reached in three seconds, %s" % fx.label())
		distances.append(fx.state.s)
	check_near(distances[0], distances[1], DISTANCE_TOLERANCE_M,
			"metres after three seconds from rest at the two rates")


func test_the_distance_at_constant_speed_is_speed_times_time() -> void:
	for rate: int in Fixture.RATES:
		var count: int = Fixture.new(rate).ticks(10.0)
		# At the base speed.
		var base: Fixture = Fixture.new(rate)
		var seconds: float = base.simulation.ticks_to_seconds(count)
		check_eq(seconds, 10.0, "ten seconds are a whole number of ticks, %s" % base.label())
		base.run(count)
		check_eq(base.state.forward_speed, base.config.base_speed_mps,
				"the speed stays the base speed, %s" % base.label())
		check_near(base.state.s, base.config.base_speed_mps * seconds, DISTANCE_TOLERANCE_M,
				"metres in ten seconds at the base speed, %s" % base.label())
		# At the speed cap.
		var capped: Fixture = Fixture.new(rate)
		var cap: float = capped.config.speed_cap_mps
		capped.state.forward_speed = cap
		capped.multiplier = cap / capped.config.base_speed_mps
		capped.run(count)
		check_eq(capped.state.forward_speed, cap, "the speed stays the cap, %s" % capped.label())
		check_near(capped.state.s, cap * seconds, DISTANCE_TOLERANCE_M,
				"metres in ten seconds at the speed cap, %s" % capped.label())


func test_the_strongest_multiplier_reaches_the_cap_and_never_more() -> void:
	for rate: int in Fixture.RATES:
		for multiplier: float in [1.5, 2.0, 100.0]:
			var fx: Fixture = Fixture.new(rate)
			var cap: float = fx.config.speed_cap_mps
			var note: String = "multiplier %s, %s" % [multiplier, fx.label()]
			fx.multiplier = multiplier
			var highest: float = 0.0
			var previous: float = fx.state.forward_speed
			var falls: int = 0
			for index: int in fx.ticks(4.0):
				fx.step()
				highest = maxf(highest, fx.state.forward_speed)
				falls += 1 if fx.state.forward_speed < previous else 0
				previous = fx.state.forward_speed
			check_eq(highest, cap, "highest speed, %s" % note)
			check_eq(fx.state.forward_speed, cap, "speed at the end, %s" % note)
			check_eq(falls, 0, "ticks in which the speed fell, %s" % note)


func test_random_multipliers_never_exceed_the_cap() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var cap: float = fx.config.speed_cap_mps
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = SEED + rate
		var above_cap: int = 0
		var below_zero: int = 0
		var backwards: int = 0
		var at_cap: int = 0
		var highest: float = 0.0
		var previous_s: float = fx.state.s
		for index: int in fx.ticks(60.0):
			var draw: int = generator.randi_range(0, 99)
			if draw < 6:
				fx.multiplier = generator.randf_range(0.0, 3.0)
			elif draw < 8:
				fx.multiplier = 1.5
			elif draw < 9:
				fx.multiplier = 1000.0
			elif draw < 10:
				fx.multiplier = -2.0
			fx.step(InputFrame.JUMP if draw == 50 else 0)
			var speed: float = fx.state.forward_speed
			highest = maxf(highest, speed)
			above_cap += 1 if speed > cap else 0
			below_zero += 1 if speed < 0.0 else 0
			at_cap += 1 if speed == cap else 0
			backwards += 1 if fx.state.s < previous_s else 0
			previous_s = fx.state.s
		check_eq(above_cap, 0, "ticks above the cap of %s m/s, %s" % [cap, fx.label()])
		check_eq(highest, cap, "highest speed, %s" % fx.label())
		check(at_cap > 0, "ticks at the cap: %d, %s" % [at_cap, fx.label()])
		check_eq(below_zero, 0, "ticks with a negative speed, %s" % fx.label())
		check_eq(backwards, 0, "ticks in which the racer moved back, %s" % fx.label())


func test_a_weaker_multiplier_eases_the_speed_down_without_undershoot() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var target: float = fx.config.base_speed_mps * 0.5
		fx.multiplier = 0.5
		var problems: PackedStringArray = PackedStringArray()
		var previous: float = fx.state.forward_speed
		var first_loss: float = 0.0
		for index: int in fx.ticks(4.0):
			fx.step()
			var speed: float = fx.state.forward_speed
			if speed < target:
				problems.append("tick %d undershoots with %s" % [index, speed])
			if speed > previous:
				problems.append("tick %d gains speed" % index)
			if index == 0:
				first_loss = previous - speed
			previous = speed
		check_eq(problems, PackedStringArray(), "ticks of the slow-down, %s" % fx.label())
		check_eq(fx.state.forward_speed, target, "speed at the end, %s" % fx.label())
		check(first_loss > 0.0 and first_loss < fx.config.base_speed_mps - target,
				"the first tick loses a part of the difference, %s" % fx.label())


func test_a_negative_multiplier_stops_the_racer_and_never_moves_it_back() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		fx.multiplier = -3.0
		var backwards: int = 0
		var previous_s: float = fx.state.s
		for index: int in fx.ticks(6.0):
			fx.step()
			backwards += 1 if fx.state.s < previous_s else 0
			previous_s = fx.state.s
		check_eq(fx.state.forward_speed, 0.0, "speed at the end, %s" % fx.label())
		check_eq(backwards, 0, "ticks in which the racer moved back, %s" % fx.label())
		var rest_s: float = fx.state.s
		fx.run(fx.moment())
		check_eq(fx.state.s, rest_s, "a racer at rest stays where it is, %s" % fx.label())


func test_a_multiplier_that_is_not_a_number_counts_as_zero() -> void:
	# A defect of a caller must not reach the position of the racer: NAN is treated like a
	# negative value, and an infinite multiplier like any other value above the cap.
	for rate: int in Fixture.RATES:
		var broken: Fixture = Fixture.new(rate)
		var stopping: Fixture = Fixture.new(rate)
		broken.multiplier = NAN
		stopping.multiplier = 0.0
		var differences: int = 0
		for index: int in broken.ticks(6.0):
			broken.step()
			stopping.step()
			if broken.state.to_bytes() != stopping.state.to_bytes():
				differences += 1
		check_eq(differences, 0, "ticks in which NAN differs from 0.0, %s" % broken.label())
		check_eq(broken.state.forward_speed, 0.0, "speed at the end, %s" % broken.label())
		check(is_finite(broken.state.s), "the position stays a number, %s" % broken.label())
		var endless: Fixture = Fixture.new(rate)
		endless.multiplier = INF
		endless.run(endless.ticks(4.0))
		check_eq(endless.state.forward_speed, endless.config.speed_cap_mps,
				"an infinite multiplier gives the speed cap, %s" % endless.label())
		check(is_finite(endless.state.s), "and a position that is a number, %s" % endless.label())
		var negative: Fixture = Fixture.new(rate)
		negative.multiplier = -INF
		negative.run(negative.ticks(6.0))
		check_eq(negative.state.forward_speed, 0.0,
				"minus infinity stops the racer, %s" % negative.label())


func test_jump_slide_and_lane_change_do_not_change_the_forward_motion() -> void:
	for rate: int in Fixture.RATES:
		var acting: Fixture = Fixture.new(rate)
		var idle: Fixture = Fixture.new(rate)
		acting.place(acting.params.middle_lane(), false)
		idle.place(idle.params.middle_lane(), false)
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = SEED + 7 * rate
		var actions: PackedInt64Array = PackedInt64Array([InputFrame.LANE_LEFT,
				InputFrame.LANE_RIGHT, InputFrame.JUMP, InputFrame.SLIDE])
		var differences: int = 0
		var acted: int = 0
		for index: int in acting.ticks(20.0):
			var pressed: int = 0
			if generator.randi_range(0, 9) == 0:
				pressed = actions[generator.randi_range(0, actions.size() - 1)]
			acted |= acting.step(pressed)
			idle.step()
			if (acting.state.s != idle.state.s
					or acting.state.forward_speed != idle.state.forward_speed):
				differences += 1
		check_eq(differences, 0, "ticks in which an action changed s or speed, %s" % idle.label())
		var all_kinds: int = (MovementIntegrator.JUMP_STARTED | MovementIntegrator.SLIDE_STARTED
				| MovementIntegrator.LANE_CHANGE_STARTED)
		check_eq(acted & all_kinds, all_kinds, "every kind of action happened, %s" % idle.label())
