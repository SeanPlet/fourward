extends "res://tests/harness/suite.gd"
## The perfect window of the perfect dodge and the perfect slide (01 "Perfect actions" and
## "Acceptance tests" bullet 1; docs/FLOW_SYSTEM.md section 14.3; TD-048). The last safe
## initiation comes from the formula of tests/flow/perfect_kit.gd, not from the code of the
## validator: on a fixture course with a full blocker, the scheduled blocker and an overhead sign,
## at 12 and at 18 m/s and at both tick rates, an action on the first and on the last tick of the
## window is paid 15 base FLOW on the clearance tick, one tick earlier it is safe and
## `outside_window`, one tick later it hits and earns nothing. On the greybox course every
## opportunity at 12, 15 and 18 m/s has its whole window after its approach trigger, the window
## of the validator is the one of the formula, and the movement integrator clears the hazard
## from the edges of the window (every tick of it in the long run) and hits it one tick later.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const COURSE_SPEEDS: PackedFloat64Array = [12.0, 15.0, 18.0]
## 01 "Perfect actions": the window, and the base FLOW of both actions.
const WINDOW_SECONDS: float = 0.20
const PERFECT_FLOW: int = 15
const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
const LONG_TESTS: PackedStringArray = [
	"test_every_tick_of_every_window_of_the_course_clears_its_hazard",
]


func get_timeout_msec() -> int:
	return 120000


func test_hand_computed_windows_of_a_blocker_a_scheduled_blocker_and_an_overhead_sign() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	check_eq(course.problems(), PackedStringArray(), "the fixture course is valid")
	check_eq(course.opportunity_set.opportunities.size(), 3, "three opportunities on the fixture")
	for rate: int in PerfectKit.RATES:
		for speed: float in SPEEDS:
			for opportunity_id: int in [PerfectKit.BLOCKER, PerfectKit.TRAIN, PerfectKit.OVERHEAD]:
				_check_hand_window(course, rate, speed, opportunity_id)


func test_every_window_of_the_course_holds_its_ticks_and_its_edges_clear() -> void:
	_check_course_windows(false)


func test_every_tick_of_every_window_of_the_course_clears_its_hazard() -> void:
	_check_course_windows(true)


func _check_hand_window(course: RaceCourse, rate: int, speed: float, opportunity_id: int) -> void:
	var note: String = ("opportunity %d at %s m/s and %d ticks per second"
			% [opportunity_id, speed, rate])
	var config: SimulationConfig = Kit.load_simulation(rate)
	var params: MovementParams = PerfectKit.params_of(rate)
	var window: int = config.seconds_to_ticks(WINDOW_SECONDS)
	check_eq(window, rate / 5, "the window is 0.20 s, %s" % note)
	var proxy: CollisionProxy = PerfectKit.proxy_of(course, opportunity_id)
	var opportunity: SkillOpportunity = PerfectKit.opportunity_of(course, opportunity_id)
	var slide: bool = opportunity.action == SkillOpportunity.Action.SLIDE
	var step: float = speed * params.tick_seconds
	var half_length: float = 0.5 * params.racer_length
	var clear: float = 0.0 if slide else PerfectKit.lateral_clear_ticks(proxy, params)
	var tick0: int = PerfectKit.FIRST_TICK
	if proxy.schedule != null:
		tick0 = proxy.schedule.start_tick(config) + PerfectKit.SCHEDULE_LEAD
		check(PerfectKit.near_face(proxy, config, tick0 + 1) < PerfectKit.near_face(proxy, config,
				tick0), "the scheduled blocker comes towards the racer, %s" % note)
	var s0: float = PerfectKit.start_for_entry(proxy, config,
			float(window + 2) + clear + PerfectKit.OFFSET, step, tick0, half_length)
	var last: int = PerfectKit.last_safe(proxy, params, config, opportunity.action, s0, step,
			tick0)
	check_eq(last, window + 2, "the last safe initiation by the formula, %s" % note)
	var clearance: int = PerfectKit.clearance_tick(opportunity.clearance_s, s0, step, half_length)
	var simulation: RaceSimulation = PerfectKit.race(rate, speed, course)
	if simulation == null:
		check(false, "the race is set up, %s" % note)
		return
	check_eq(PerfectKit.place(simulation, course, s0, PerfectKit.MIDDLE_LANE, speed, tick0, 0), OK,
			"the racer is placed, %s" % note)
	var placed: PackedByteArray = simulation.snapshot()
	var origin: int = simulation.get_start_tick() + tick0
	var press: int = PerfectKit.press_of(opportunity, PerfectKit.MIDDLE_LANE)
	var outcome: StringName = SkillActionValidator.OUTCOMES[opportunity.action]
	for start: int in [last - window + 1, last, last - window, last + 1]:
		var case: String = "start %d, last safe %d, %s" % [start, last, note]
		check_eq(simulation.restore(placed), OK, "restored, %s" % case)
		var events: Array[RaceEvent] = PerfectKit.play(simulation, clearance + 3, {start: press})
		var records: Array[SkillLogEntry] = PerfectKit.perfect_records(simulation)
		var perfect: Array[RaceEvent] = Kit.events_of(events, RaceEvents.PERFECT_ACTION)
		var hits: Array[RaceEvent] = Kit.events_of(events, RaceEvents.HIT)
		var meter: int = FlowKit.racer(simulation).flow.meter
		if start > last:
			check_eq(hits.size(), 1, "one tick late hits, %s" % case)
			check_eq(perfect.size(), 0, "no perfect action, %s" % case)
			check_eq(meter, 0, "no FLOW, %s" % case)
			check_eq(_reasons(records), (PackedStringArray() if slide
					else PackedStringArray([SkillActionValidator.REASON_HIT])),
					"the records of the late action, %s" % case)
			continue
		var granted: bool = start > last - window
		check_eq(hits.size(), 0, "the action clears the hazard, %s" % case)
		check_eq(_reasons(records), PackedStringArray([SkillActionValidator.REASON_GRANTED
				if granted else SkillActionValidator.REASON_OUTSIDE_WINDOW]),
				"the record of the action, %s" % case)
		if records.size() != 1:
			continue
		var record: SkillLogEntry = records[0]
		check_eq(record.tick, origin + clearance, "decided on the clearance tick, %s" % case)
		check_eq(record.start_tick, origin + start, "the start of the action, %s" % case)
		check_eq(record.last_safe_tick, origin + last, "the last safe initiation, %s" % case)
		check_eq(record.opportunity_id, opportunity_id, "the opportunity, %s" % case)
		check_eq(record.outcome, outcome, "the kind, %s" % case)
		check_eq(record.base_flow, PERFECT_FLOW, "15 base FLOW, %s" % case)
		check_eq(record.flow_change, PERFECT_FLOW if granted else 0, "FLOW paid, %s" % case)
		check_eq(meter, PERFECT_FLOW if granted else 0, "the meter, %s" % case)
		check_eq(perfect.size(), 1 if granted else 0, "perfect action events, %s" % case)
		if granted and perfect.size() == 1:
			check_eq(perfect[0].tick, record.tick, "the event in the clearance tick, %s" % case)
			check_eq(perfect[0].actor_slot, PerfectKit.SLOT, "the racer of the event, %s" % case)
			check_eq(int(perfect[0].magnitude), opportunity_id, "the id in the event, %s" % case)
			check_eq(perfect[0].context_tags, [outcome], "the kind in the event, %s" % case)


## Every opportunity of the greybox course at 12, 15 and 18 m/s and both rates, for a racer that
## stands in a lane of the hazard just after the approach trigger at the racing tick at which a
## racer at that speed from the start would be there; a dodge into each of its target lanes.
func _check_course_windows(every_tick: bool) -> void:
	var course: RaceCourse = Kit.load_course()
	var found: int = 0
	var pairs: int = 0
	for rate: int in PerfectKit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		var params: MovementParams = PerfectKit.params_of(rate)
		var window: int = config.seconds_to_ticks(WINDOW_SECONDS)
		var validator: SkillActionValidator = SkillActionValidator.new(course.opportunity_set,
				HazardField.new(course.build_proxies(), config), params, FlowKit.economy(rate),
				config, Kit.RACE_ID)
		check_eq(validator.window_ticks(), window, "the window of the validator at %d" % rate)
		check_eq(validator.opportunity_count(), 41, "the opportunities of the course at %d" % rate)
		var proxies: Array[CollisionProxy] = course.build_proxies()
		for index: int in validator.opportunity_count():
			var opportunity: SkillOpportunity = validator.opportunity_at(index)
			var own: Array[CollisionProxy] = []
			for proxy: CollisionProxy in proxies:
				if opportunity.proxy_ids.has(proxy.id):
					own.append(proxy)
			check_eq(own.size(), opportunity.proxy_ids.size(), "proxies of %d" % opportunity.id)
			if own.is_empty():
				continue
			# The first proxy of the opportunity, and a field of its proxies alone.
			own.sort_custom(func(first: CollisionProxy, second: CollisionProxy) -> bool:
				return (opportunity.proxy_ids.find(first.id)
						< opportunity.proxy_ids.find(second.id)))
			var field: HazardField = HazardField.new(own, config)
			for pair: Vector2i in PerfectKit.lane_pairs(opportunity):
				pairs += 1
				found += _check_pair(own[0], field, config, params, window, validator,
						opportunity, pair, every_tick)
	check(pairs > 41 * 2, "a dodge with two directions is checked in both: %d pairs" % pairs)
	check_eq(found, pairs * COURSE_SPEEDS.size(), "windows checked")


## One opportunity from the lane `pair.x` into the lane `pair.y` (a slide: its own lane) at every
## speed of `COURSE_SPEEDS`: `proxy` is its first proxy, `field` holds its proxies alone. Returns
## the windows checked.
func _check_pair(proxy: CollisionProxy, field: HazardField, config: SimulationConfig,
		params: MovementParams, window: int, validator: SkillActionValidator,
		opportunity: SkillOpportunity, pair: Vector2i, every_tick: bool) -> int:
	var rate: int = config.ticks_per_second
	var lane: int = pair.x
	var target: int = pair.y
	var found: int = 0
	for speed: float in COURSE_SPEEDS:
		var note: String = ("opportunity %d from lane %d to %d at %s m/s and %d ticks per second"
				% [opportunity.id, lane, target, speed, rate])
		var step: float = speed * params.tick_seconds
		var s0: float = opportunity.approach_s + PerfectKit.OFFSET * step
		var tick0: int = floori(s0 / step)
		var last: int = validator.last_safe_offset(opportunity.id, tick0, s0, speed, lane, target,
				100000)
		check_eq(last, PerfectKit.last_safe(proxy, params, config, opportunity.action, s0, step,
				tick0), "the validator gives the window of the formula, %s" % note)
		check(last - window + 1 >= 0,
				"the window (last safe %d) lies after the approach, %s" % [last, note])
		found += 1
		var starts: Array[int] = [last - window + 1, last, last + 1]
		if every_tick:
			starts.assign(range(last - window + 1, last + 2))
		var lead: int = maxi(0, last - window - 1)
		for start: int in starts:
			var bits: int = PerfectKit.sweep(opportunity, field, params, s0 + step * lead, lane,
					speed, tick0 + lead, start - lead, target)
			check_eq((bits & HARM) != 0, start > last, "harmed when started %d ticks after "
					% start + "the approach (last safe %d), %s" % [last, note])
	return found


func _reasons(records: Array[SkillLogEntry]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for record: SkillLogEntry in records:
		found.append(String(record.reason))
	return found
