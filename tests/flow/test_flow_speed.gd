extends "res://tests/harness/suite.gd"
## The speed sources of 01 "Boost and Overdrive" (docs/FLOW_SYSTEM.md sections 6 and 15; TD-045,
## TD-049): the effective forward speed is the movement speed times the strongest active
## multiplier of a boost, an Overdrive and a Powerstep mini-turbo, times the speed commitment of a
## skid while it applies, capped at the 18 m/s of `MovementConfig`; when the strongest source
## ends, the strongest remaining one applies; a change of the multiplier changes the target
## speed, which the eased acceleration of Phase 01 approaches unchanged, up and down. Every case
## at 60 and at 120 ticks per second.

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
		_check_turbo_and_skid(economy, rate)


## The mini-turbo of each tier (01: x1.08, x1.15, x1.25) beside each boost kind, and the speed
## commitment of a skid (TD-049: x0.97 while 0 < skid ticks <= the commitment ticks): written-out
## values, then the fast path of `speed_multiplier` against the rule for every combination.
func _check_turbo_and_skid(economy: FlowEconomy, rate: int) -> void:
	var commitment: int = economy.commitment_ticks()
	# [boost kind, turbo tier, skid ticks left, expected multiplier]
	var written: Array[Array] = [
		[BoostState.Kind.NONE, 1, 0, 1.08], [BoostState.Kind.NONE, 2, 0, 1.15],
		[BoostState.Kind.NONE, 3, 0, 1.25], [BoostState.Kind.BOOST, 1, 0, 1.2],
		[BoostState.Kind.BOOST, 3, 0, 1.25], [BoostState.Kind.OVERDRIVE, 2, 0, 1.25],
		[BoostState.Kind.NONE, 0, 1, 0.97], [BoostState.Kind.BOOST, 0, commitment, 1.2 * 0.97],
		[BoostState.Kind.NONE, 2, commitment, 1.15 * 0.97],
		[BoostState.Kind.OVERDRIVE, 3, commitment + 1, 1.25],
	]
	var flow: FlowComponent = FlowComponent.new()
	for case: Array in written:
		_set_sources(flow, case[0], case[1], economy)
		flow.powerstep.skid_ticks_left = case[2]
		check_eq(economy.speed_multiplier(flow), case[3], "kind %d, tier %d, skid %d at %d"
				% [case[0], case[1], case[2], rate])
	var mismatches: int = 0
	var combinations: int = 0
	for kind: BoostState.Kind in [BoostState.Kind.NONE, BoostState.Kind.BOOST,
			BoostState.Kind.OVERDRIVE]:
		for tier: int in 4:
			_set_sources(flow, kind, tier, economy)
			for skid: int in [0, 1, commitment, commitment + 1]:
				flow.powerstep.skid_ticks_left = skid
				var rule: float = (FlowEconomy.strongest_multiplier(economy.active_multipliers(
						flow)) * economy.commitment_factor(flow))
				mismatches += 1 if economy.speed_multiplier(flow) != rule else 0
				combinations += 1
	check_eq(combinations, 48, "every combination is tried at %d" % rate)
	check_eq(mismatches, 0, "the fast path equals the rule with a mini-turbo and a skid at %d"
			% rate)


## A boost of `kind` and a mini-turbo of `tier` (none if 0) in `flow`, each with its full ticks.
func _set_sources(flow: FlowComponent, kind: BoostState.Kind, tier: int,
		economy: FlowEconomy) -> void:
	flow.boost.kind = kind
	flow.boost.ticks_left = (economy.boost_ticks() if kind == BoostState.Kind.BOOST
			else economy.overdrive_ticks() if kind == BoostState.Kind.OVERDRIVE else 0)
	flow.powerstep.turbo_tier = tier
	flow.powerstep.turbo_ticks_left = economy.turbo_ticks(tier)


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


## A Gold Step mini-turbo (x1.25) with half its ticks to go beside a fresh boost (x1.2): x1.25,
## then x1.2 once the mini-turbo ends, then x1; a Powerstep mini-turbo (x1.08) beside an Overdrive
## (x1.25) with 20 ticks to go: x1.25, then x1.08 once the Overdrive ends, then x1. Each source
## ends in its last tick with its event, and the speed follows the eased approach in every tick.
func test_a_mini_turbo_beside_a_boost_eases_to_the_strongest_and_then_to_the_one_left() -> void:
	for rate: int in FlowKit.RATES:
		var economy: FlowEconomy = FlowKit.economy(rate)
		var linger: int = FlowKit.Kit.load_simulation(rate).seconds_to_ticks(1.5)
		@warning_ignore("integer_division")
		var half_gold: int = economy.turbo_ticks(3) / 2
		# [boost kind, its ticks, turbo tier, its ticks, the multiplier while both run, the one of
		# the source left, the end of the shorter source, the end of the longer one]
		var cases: Array[Array] = [
			[BoostState.Kind.BOOST, economy.boost_ticks(), 3, half_gold, 1.25, 1.2,
					RaceEvents.MINI_TURBO_ENDED, RaceEvents.BOOST_ENDED],
			[BoostState.Kind.OVERDRIVE, 20, 1, economy.turbo_ticks(1), 1.25, 1.08,
					RaceEvents.OVERDRIVE_ENDED, RaceEvents.MINI_TURBO_ENDED],
		]
		for scale: float in [1.0, 1.4]:
			for case: Array in cases:
				_check_two_sources(rate, scale, case, linger)


## One case of the test above: a race of one racer at its steady speed with the two sources put
## in through a restore, stepped without input until `linger` ticks after the longer source.
func _check_two_sources(rate: int, scale: float, case: Array, linger: int) -> void:
	var kind: BoostState.Kind = case[0]
	var boost_ticks: int = case[1]
	var tier: int = case[2]
	var turbo_ticks: int = case[3]
	var note: String = "scale %s, %s and tier %d at %d ticks per second" % [scale,
			"Overdrive" if kind == BoostState.Kind.OVERDRIVE else "boost", tier, rate]
	var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]), null,
			PackedFloat64Array([scale]))
	var params: MovementParams = simulation.get_params()
	var steady: float = minf(params.base_speed * scale, params.speed_cap)
	var state: RaceState = FlowKit.Kit.read_state(simulation)
	var flow: FlowComponent = state.racers[0].flow
	state.racers[0].motion.forward_speed = steady
	flow.boost.kind = kind
	flow.boost.ticks_left = boost_ticks
	flow.powerstep.turbo_tier = tier
	flow.powerstep.turbo_ticks_left = turbo_ticks
	if FlowKit.Kit.write_state(simulation, state) != OK:
		fail("the two sources are refused, %s" % note)
		return
	var shorter: int = mini(boost_ticks, turbo_ticks)
	var longer: int = maxi(boost_ticks, turbo_ticks)
	var end_types: Array[StringName] = [case[6], case[7]]
	# Each end event of the two sources as "type@index of the tick".
	var ends: PackedStringArray = PackedStringArray()
	var expected: float = steady
	var mismatches: int = 0
	var highest: float = 0.0
	var view: RacerState = RacerState.new()
	for index: int in longer + linger:
		var factor: float = case[4] if index < shorter else (case[5] if index < longer else 1.0)
		expected = _eased(expected, minf(params.base_speed * (scale * factor), params.speed_cap),
				params)
		for event: RaceEvent in FlowKit.step_pressed(simulation, 0, 0):
			if end_types.has(event.type):
				ends.append("%s@%d" % [event.type, index])
		simulation.copy_racer_to(0, view)
		mismatches += 1 if view.motion.forward_speed != expected else 0
		highest = maxf(highest, view.motion.forward_speed)
	check_eq(mismatches, 0, "ticks off the eased approach, %s" % note)
	check(highest <= params.speed_cap, "at most the cap, %s" % note)
	check_eq(ends, PackedStringArray(["%s@%d" % [case[6], shorter - 1],
			"%s@%d" % [case[7], longer - 1]]),
			"each source ends once, in its last tick, the shorter first, %s" % note)
	check_eq(view.motion.forward_speed, steady, "back to the steady speed, %s" % note)
	check(not view.flow.boost.is_active() and view.flow.powerstep.turbo_tier == 0,
			"no source is left, %s" % note)


func test_random_sequences_at_60_ticks_per_second_never_exceed_the_cap() -> void:
	_check_random_sequences(60, SEQUENCES, SEQUENCE_SECONDS)


func test_random_sequences_at_120_ticks_per_second_never_exceed_the_cap() -> void:
	_check_random_sequences(120, SEQUENCES, SEQUENCE_SECONDS)


## The long run (`LONG_TESTS`): more and longer sequences at both rates.
func test_long_random_sequences_never_exceed_the_cap() -> void:
	for rate: int in FlowKit.RATES:
		_check_random_sequences(rate, LONG_SEQUENCES, LONG_SEQUENCE_SECONDS)


## `count` sequences at one rate, each from its own seed and with one racer: a race of a drawn
## speed scale, a random start (speed, FLOW, combo, boost, mini-turbo, lockout and skid, put in
## through a restore), then a random BOOST press and a random grant in some ticks. In every tick
## the racer stays at or below the cap and its meter inside 0 to 100.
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
	# One racer and one input frame filled in every tick (task 03-test-time-budget): the race
	# reads the frame in its step and keeps none, and the racer of slot 0 is all that is checked.
	var racer: RacerState = RacerState.new()
	var frame: InputFrame = InputFrame.new()
	var inputs: Array[InputFrame] = [frame]
	var above_cap: int = 0
	var at_cap: int = 0
	var meter_outside: int = 0
	var counts: Dictionary[StringName, int] = {
		RaceEvents.BOOST_STARTED: 0, RaceEvents.OVERDRIVE_STARTED: 0, RaceEvents.FLOW_GRANTED: 0,
		RaceEvents.MINI_TURBO_ENDED: 0,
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
			frame.tick = simulation.get_tick()
			frame.pressed = InputFrame.BOOST if draw < 2 else 0
			if draw >= 15:
				simulation.submit_skill_event(0, _random_grant(0, generator))
			for event: RaceEvent in simulation.step(inputs):
				if counts.has(event.type):
					counts[event.type] += 1
			simulation.copy_racer_to(0, racer)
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
## grace, no boost, a boost, an Overdrive or a cooldown, part of the way through, and a mini-turbo
## of tier 1 to 3 part of the way through or none, a lockout only without one, and a skid in its
## lane change or its speed commitment or none (TD-049).
func _randomise(racer: RacerState, generator: RandomNumberGenerator, params: MovementParams,
		economy: FlowEconomy) -> void:
	var powerstep: PowerstepState = racer.flow.powerstep
	var tier: int = generator.randi_range(0, 3)
	powerstep.turbo_tier = tier
	powerstep.turbo_ticks_left = (generator.randi_range(1, economy.turbo_ticks(tier)) if tier > 0
			else 0)
	powerstep.lockout_ticks_left = (generator.randi_range(0, economy.lockout_ticks()) if tier == 0
			else 0)
	powerstep.skid_ticks_left = generator.randi_range(0, params.lane_change_ticks
			+ economy.commitment_ticks())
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
