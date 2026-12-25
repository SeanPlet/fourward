extends "res://tests/harness/suite.gd"
## The speed sources of 01 "Boost and Overdrive" (docs/FLOW_SYSTEM.md section 6; TD-045): the
## effective forward speed is the movement speed times the strongest active multiplier, capped at
## the 18 m/s of `MovementConfig`; when the strongest source ends, the strongest remaining one
## applies; a change of the multiplier changes the target speed, which the eased acceleration of
## Phase 01 approaches unchanged, up and down. Every case at 60 and at 120 ticks per second.

const FlowKit := preload("res://tests/flow/flow_kit.gd")

const SEED: int = 20261225
## Seeded random sequences of grants and BOOST presses per tick rate, and their length.
const SEQUENCES: int = 200
const SEQUENCE_SECONDS: float = 0.5
## The long run: more and longer sequences.
const LONG_SEQUENCES: int = 1000
const LONG_SEQUENCE_SECONDS: float = 2.0
const LONG_TESTS: PackedStringArray = ["test_long_random_sequences_never_exceed_the_cap"]
## The speed scales of the races of the random sequences, from a base of 9.6 m/s to 18 m/s:
## each sequence draws one, so that a boost stays below the cap or meets it.
const SCALES: PackedFloat64Array = [0.8, 0.95, 1.0, 1.1, 1.2, 1.3, 1.4, 1.5]


func get_timeout_msec() -> int:
	return 60000


func test_the_strongest_active_multiplier_applies_and_the_next_one_when_it_ends() -> void:
	check_eq(FlowEconomy.strongest_multiplier(PackedFloat64Array()), 1.0, "no source")
	# A boost, Overdrive and a weaker source such as a mini-turbo tier (task 02-powerstep-chain).
	var active: PackedFloat64Array = PackedFloat64Array([1.08, 1.25, 1.2])
	check_eq(FlowEconomy.strongest_multiplier(active), 1.25, "the strongest of three")
	active.remove_at(1)
	check_eq(FlowEconomy.strongest_multiplier(active), 1.2, "when it ends, the next one")
	active.remove_at(1)
	check_eq(FlowEconomy.strongest_multiplier(active), 1.08, "then the last one")
	active.remove_at(0)
	check_eq(FlowEconomy.strongest_multiplier(active), 1.0, "and then none")
	check_eq(FlowEconomy.strongest_multiplier(PackedFloat64Array([1.2, 1.2])), 1.2,
			"two equal sources never multiply")
	check_eq(FlowEconomy.strongest_multiplier(PackedFloat64Array([0.5])), 1.0,
			"a source below 1 is no bonus")
	check_eq(FlowEconomy.strongest_multiplier(PackedFloat64Array([NAN, 1.1, INF])), 1.1,
			"a value that is not a finite number counts as none")
	for rate: int in FlowKit.RATES:
		var economy: FlowEconomy = FlowKit.economy(rate)
		var flow: FlowComponent = FlowComponent.new()
		var expected: Dictionary[BoostState.Kind, float] = {
			BoostState.Kind.NONE: 1.0, BoostState.Kind.BOOST: 1.2,
			BoostState.Kind.OVERDRIVE: 1.25,
		}
		for kind: BoostState.Kind in expected:
			flow.boost.kind = kind
			check_eq(economy.speed_multiplier(flow), expected[kind], "kind %d at %d" % [kind, rate])
			check_eq(economy.speed_multiplier(flow),
					FlowEconomy.strongest_multiplier(economy.active_multipliers(flow)),
					"the fast path equals the rule, kind %d at %d" % [kind, rate])


func test_the_race_speed_eases_to_base_times_scale_times_the_multiplier_under_the_cap() -> void:
	for rate: int in FlowKit.RATES:
		var simulation_config: SimulationConfig = FlowKit.Kit.load_simulation(rate)
		for scale: float in [1.0, 1.4]:
			for meter: int in [40, 100]:
				var overdrive: bool = meter == 100
				var multiplier: float = 1.25 if overdrive else 1.2
				var duration: int = simulation_config.seconds_to_ticks(1.8 if overdrive else 1.5)
				var note: String = "scale %s, %s at %d ticks per second" % [scale,
						"Overdrive" if overdrive else "boost", rate]
				var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]),
						null, PackedFloat64Array([scale]))
				var params: MovementParams = simulation.get_params()
				FlowKit.Kit.step_idle(simulation, simulation_config.seconds_to_ticks(2.0))
				FlowKit.set_flow(simulation, 0, meter, 0)
				var expected: float = FlowKit.racer(simulation).motion.forward_speed
				check_eq(expected, minf(params.base_speed * scale, params.speed_cap),
						"the run-up reaches the scaled base speed, %s" % note)
				var mismatches: int = 0
				var highest: float = 0.0
				for index: int in duration + simulation_config.seconds_to_ticks(1.5):
					var boosted: float = scale * (multiplier if index < duration else 1.0)
					expected = _eased(expected, minf(params.base_speed * boosted,
							params.speed_cap), params)
					FlowKit.step_pressed(simulation, 0, InputFrame.BOOST if index == 0 else 0)
					var speed: float = FlowKit.racer(simulation).motion.forward_speed
					mismatches += 1 if speed != expected else 0
					highest = maxf(highest, speed)
				check_eq(mismatches, 0, "ticks off the eased approach, %s" % note)
				check_eq(highest, minf(params.base_speed * (scale * multiplier), params.speed_cap),
						"the boost reaches its target, never above 18 m/s, %s" % note)
				check(highest <= params.speed_cap, "at most the cap, %s" % note)
				check_eq(FlowKit.racer(simulation).motion.forward_speed,
						minf(params.base_speed * scale, params.speed_cap),
						"back to the scaled base speed after the end, %s" % note)


func test_random_sequences_at_60_ticks_per_second_never_exceed_the_cap() -> void:
	_check_random_sequences(60, SEQUENCES, SEQUENCE_SECONDS)


func test_random_sequences_at_120_ticks_per_second_never_exceed_the_cap() -> void:
	_check_random_sequences(120, SEQUENCES, SEQUENCE_SECONDS)


## The long run (`LONG_TESTS`): more and longer sequences at both rates.
func test_long_random_sequences_never_exceed_the_cap() -> void:
	for rate: int in FlowKit.RATES:
		_check_random_sequences(rate, LONG_SEQUENCES, LONG_SEQUENCE_SECONDS)


## `count` sequences at one rate, each from its own seed and with one racer: a race of a drawn
## speed scale, a random start (speed, FLOW, combo and boost, put in through a restore), then a
## random BOOST press and a random grant in some ticks. In every tick the racer stays at or below
## the cap and its meter inside 0 to 100.
func _check_random_sequences(rate: int, count: int, seconds: float) -> void:
	var note: String = "%d sequences at %d ticks per second" % [count, rate]
	var races: Array[RaceSimulation] = []
	var starts: Array[RaceState] = []
	for scale: float in SCALES:
		var race: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]), null,
				PackedFloat64Array([scale]))
		races.append(race)
		starts.append(FlowKit.Kit.read_state(race))
	var params: MovementParams = races[0].get_params()
	var economy: FlowEconomy = FlowKit.economy(rate)
	var ticks: int = FlowKit.Kit.load_simulation(rate).seconds_to_ticks(seconds)
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = [null]
	var above_cap: int = 0
	var at_cap: int = 0
	var meter_outside: int = 0
	var counts: Dictionary[StringName, int] = {
		RaceEvents.BOOST_STARTED: 0, RaceEvents.OVERDRIVE_STARTED: 0, RaceEvents.FLOW_GRANTED: 0,
	}
	for sequence: int in count:
		generator.seed = SEED + 1000003 * rate + sequence
		var pick: int = generator.randi_range(0, SCALES.size() - 1)
		var simulation: RaceSimulation = races[pick]
		var state: RaceState = RaceState.new()
		state.copy_from(starts[pick])
		_randomise(state.racers[0], generator, params, economy)
		if FlowKit.Kit.write_state(simulation, state) != OK:
			fail("the random start of sequence %d is refused, %s" % [sequence, note])
			return
		for index: int in ticks:
			var draw: int = generator.randi_range(0, 19)
			inputs[0] = InputFrame.create(simulation.get_tick(),
					InputFrame.BOOST if draw < 2 else 0)
			if draw >= 15:
				simulation.submit_skill_event(0, _random_grant(0, generator))
			for event: RaceEvent in simulation.step(inputs):
				if counts.has(event.type):
					counts[event.type] += 1
			simulation.copy_state_to(view)
			var racer: RacerState = view.racers[0]
			var speed: float = racer.motion.forward_speed
			above_cap += 1 if speed > params.speed_cap else 0
			at_cap += 1 if speed == params.speed_cap else 0
			meter_outside += 1 if racer.flow.meter < 0 or racer.flow.meter > 100 else 0
	check_eq(above_cap, 0, "ticks above 18 m/s, %s" % note)
	check_eq(meter_outside, 0, "ticks with the meter outside 0 to 100, %s" % note)
	check(at_cap > 0, "ticks at the cap: %d, %s" % [at_cap, note])
	for type: StringName in counts:
		check(counts[type] > 0, "%s events: %d, %s" % [type, counts[type], note])


## A random but valid start for one racer: speed 0 to the cap, FLOW 0 to 100, a combo with its
## grace, and no boost, a boost, an Overdrive or a cooldown, part of the way through.
func _randomise(racer: RacerState, generator: RandomNumberGenerator, params: MovementParams,
		economy: FlowEconomy) -> void:
	racer.motion.forward_speed = generator.randf_range(0.0, params.speed_cap)
	var flow: FlowComponent = racer.flow
	flow.meter = generator.randi_range(0, 100)
	flow.combo_count = generator.randi_range(0, 14)
	flow.grace_ticks_left = (generator.randi_range(1, economy.grace_ticks())
			if flow.combo_count > 0 else 0)
	var draw: int = generator.randi_range(0, 3)
	flow.boost.kind = BoostState.Kind.NONE
	flow.boost.ticks_left = 0
	flow.boost.cooldown_ticks_left = 0
	if draw == 1:
		flow.boost.kind = BoostState.Kind.BOOST
		flow.boost.ticks_left = generator.randi_range(1, economy.boost_ticks())
	elif draw == 2:
		flow.boost.kind = BoostState.Kind.OVERDRIVE
		flow.boost.ticks_left = generator.randi_range(1, economy.overdrive_ticks())
	elif draw == 3:
		flow.boost.cooldown_ticks_left = generator.randi_range(1, economy.cooldown_ticks())


## A random grant: one of a few opportunities, so that some keys repeat; pairs of opportunities
## share a group; hazard and launch groups, passive grants, bases from 1 to 30.
func _random_grant(slot: int, generator: RandomNumberGenerator) -> SkillEvent:
	var opportunity: int = generator.randi_range(0, 59)
	var base: int = generator.randi_range(1, 30)
	if generator.randi_range(0, 7) == 0:
		return FlowKit.passive(slot, opportunity, base)
	@warning_ignore("integer_division")
	var group: int = opportunity / 2
	if group % 3 == 0:
		return FlowKit.launch(slot, opportunity, base, group)
	return FlowKit.hazard(slot, opportunity, base, group)


## One tick of the eased approach of `MovementIntegrator` (TD-028) towards `target`.
func _eased(old_speed: float, target: float, params: MovementParams) -> float:
	var old: float = clampf(old_speed, 0.0, params.speed_cap)
	var gap: float = target - old
	var change: float = maxf(absf(gap) * params.ease_fraction, params.min_speed_step)
	if gap > 0.0:
		return minf(old + change, target)
	if gap < 0.0:
		return maxf(old - change, target)
	return target
