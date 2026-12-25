extends "res://tests/harness/suite.gd"
## The rules of the perfect dodge and the perfect slide (01 "Perfect actions" and the paragraph on
## double-dipping of "FLOW economy"; docs/FLOW_SYSTEM.md section 14; TD-048; plan section 4.1 E1
## to E3), on the fixture course of tests/flow/perfect_kit.gd at both tick rates: every reason of
## the skill log, one event per grant, payment on the clearance tick and not before, one reward
## per opportunity in one approach, after a recovery, after a respawn and after a restore with a
## replay, no FLOW from weaving and from action spam on track whose opportunities are out of
## reach, and the rule of TD-048 for the speed: judged once at the start, a running boost
## included; a change after the start does not move the window, and a hit pays nothing.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

## 01 "Perfect actions".
const PERFECT_FLOW: int = 15
## Plan section 4.1: at least 10 s of race time at 12 and at 18 m/s.
const SPAM_SECONDS: float = 10.0
const SPAM_SPEEDS: PackedFloat64Array = [12.0, 18.0]
const SPAM_SEED: int = 20261225
const RIGHT: int = InputFrame.LANE_RIGHT
const LEFT: int = InputFrame.LANE_LEFT

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
## The weave and the spam with no reachable window: the default run shows them in the guard
## suites of task 02-skill-gate-suites, tests/flow/test_skill_guard_weave.gd (E1: the weave with
## and without E, 10 s, both courses, speeds and rates) and tests/flow/test_skill_guard_spam.gd
## (E2: each action in every tick and at seeded intervals on flat track). The restore and the
## replay: tests/flow/test_skill_guard_repeat.gd (E3: the perfect dodge and the perfect slide of
## both courses, at both speeds and rates, restored to the start of their pass, to the tick after
## the press and to the tick after the grant and replayed: the same hash in every tick, the meter
## and the paid keys of one payment, one `granted` record).
const LONG_TESTS: PackedStringArray = [
	"test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing",
	"test_a_restore_and_a_replay_pay_nothing_twice",
]


func get_timeout_msec() -> int:
	return 120000


func test_every_reason_is_in_the_skill_log_and_each_grant_emits_one_event() -> void:
	for rate: int in PerfectKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var course: RaceCourse = PerfectKit.fixture_course()
		var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
		var dodge: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0)
		var simulation: RaceSimulation = dodge["simulation"]
		var last: int = dodge["last"]
		var window: int = dodge["window"]
		var press: int = dodge["press"]
		# Granted; then the same hazard again after a respawn (the racer put back before it).
		var events: Array[RaceEvent] = _run(dodge, {last: press})
		_expect(simulation, events, 0, [SkillActionValidator.REASON_GRANTED], PERFECT_FLOW,
				"a dodge on the last tick of the window, %s" % note)
		check_eq(FlowKit.racer(simulation).flow.combo_count, 1, "the grant is a combo step, %s"
				% note)
		events = _again(dodge, {last: press})
		_expect(simulation, events, 1, [SkillActionValidator.REASON_DUPLICATE], PERFECT_FLOW,
				"the same hazard after a respawn, %s" % note)
		check_eq(FlowKit.racer(simulation).flow.ledger_keys.size(), 1, "one paid key, %s" % note)
		# Outside the window; too late (a hit); too late, then the same hazard after the recovery.
		events = _run(dodge, {last - window: press})
		_expect(simulation, events, 0, [SkillActionValidator.REASON_OUTSIDE_WINDOW], 0,
				"a dodge one tick before the window, %s" % note)
		events = _run(dodge, {last + 1: press})
		_expect(simulation, events, 0, [SkillActionValidator.REASON_HIT], 0,
				"a dodge one tick after the last safe tick, %s" % note)
		check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 1, "it hits, %s" % note)
		PerfectKit.play(simulation, 3 * rate, {})
		events = _again(dodge, {last: press})
		_expect(simulation, events, 1, [SkillActionValidator.REASON_DUPLICATE], 0,
				"the same hazard after the recovery, %s" % note)
		# In the window, then back into the lane of the blocker before the clearance: not cleared,
		# and the hit that follows pays nothing.
		events = _run(dodge, {last: press, last + lane_change: RIGHT if press == LEFT else LEFT})
		_expect(simulation, events, 0, [SkillActionValidator.REASON_NOT_CLEARED], 0,
				"a dodge in the window and back, %s" % note)
		check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 1, "it hits after all, %s" % note)
		# At a full meter: combo progress alone, and still one event.
		var full: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 100)
		events = _run(full, {last: press})
		var records: Array[SkillLogEntry] = _expect(full["simulation"], events, 0,
				[SkillActionValidator.REASON_METER_FULL_COMBO_ONLY], 100,
				"a dodge in the window at a full meter (the meter stays), %s" % note)
		if records.size() == 1:
			check_eq(records[0].combo_after, 1, "the combo steps, %s" % note)
		# The slide: granted; not cleared when a jump ends it before the sign; a hit when the jump
		# meets the sign in its own tick.
		var slide: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.OVERHEAD, 0)
		var slide_last: int = slide["last"]
		var slide_first: int = slide_last - int(slide["window"]) + 1
		events = _run(slide, {slide_last: InputFrame.SLIDE})
		_expect(slide["simulation"], events, 0, [SkillActionValidator.REASON_GRANTED],
				PERFECT_FLOW, "a slide on the last tick of the window, %s" % note)
		events = _run(slide, {slide_first: InputFrame.SLIDE, slide_first + 1: InputFrame.JUMP})
		_expect(slide["simulation"], events, 0, [SkillActionValidator.REASON_NOT_CLEARED], 0,
				"a slide in the window that a jump ends, %s" % note)
		events = _run(slide, {slide_last: InputFrame.SLIDE, slide_last + 1: InputFrame.JUMP})
		_expect(slide["simulation"], events, 0, [SkillActionValidator.REASON_HIT], 0,
				"a slide on the last tick and a jump into the sign, %s" % note)


func test_a_grant_comes_on_the_clearance_tick_and_not_before() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PerfectKit.RATES:
		for opportunity_id: int in [PerfectKit.BLOCKER, PerfectKit.TRAIN, PerfectKit.OVERHEAD]:
			var note: String = "opportunity %d at %d ticks per second" % [opportunity_id, rate]
			var approach: Dictionary = PerfectKit.approach(course, rate, 12.0, opportunity_id, 0)
			var simulation: RaceSimulation = approach["simulation"]
			var first: int = int(approach["last"]) - int(approach["window"]) + 1
			var clearance: int = approach["clearance"]
			check_eq(simulation.restore(approach["placed"]), OK, "restored, %s" % note)
			var early: int = 0
			var on_time: int = 0
			for offset: int in clearance + 3:
				var events: Array[RaceEvent] = PerfectKit.play(simulation, 1,
						{0: approach["press"]} if offset == first else {})
				var paid: bool = (FlowKit.racer(simulation).flow.meter > 0
						or not Kit.events_of(events, RaceEvents.PERFECT_ACTION).is_empty())
				if offset < clearance and paid:
					early += 1
				if offset == clearance and paid:
					on_time += 1
			check_eq(early, 0, "ticks before the clearance tick with FLOW, %s" % note)
			check_eq(on_time, 1, "paid on the clearance tick, %s" % note)
			check_eq(FlowKit.racer(simulation).flow.meter, PERFECT_FLOW, "paid once, %s" % note)


func test_repeated_lane_changes_and_slides_in_one_approach_pay_at_most_once() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PerfectKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var params: MovementParams = PerfectKit.params_of(rate)
		var dodge: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0)
		var simulation: RaceSimulation = dodge["simulation"]
		var first: int = int(dodge["last"]) - int(dodge["window"]) + 1
		var clearance: int = dodge["clearance"]
		# Right in the window, right again (queued, and once more from lane 4 back to lane 3 after
		# the clearance): one attempt, one grant.
		var events: Array[RaceEvent] = _run(dodge, {first: RIGHT, first + 1: RIGHT,
				clearance + 1: LEFT}, clearance + 2 * params.lane_change_ticks)
		_expect(simulation, events, 0, [SkillActionValidator.REASON_GRANTED], PERFECT_FLOW,
				"lane changes in one approach, %s" % note)
		# A slide in the window with the slide pressed in every tick until after the clearance.
		var slide: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.OVERHEAD, 0)
		var presses: Dictionary[int, int] = {}
		for offset: int in range(int(slide["last"]) - int(slide["window"]) + 1,
				int(slide["clearance"]) + 3):
			presses[offset] = InputFrame.SLIDE
		events = _run(slide, presses)
		_expect(slide["simulation"], events, 0, [SkillActionValidator.REASON_GRANTED],
				PERFECT_FLOW, "slides pressed in every tick, %s" % note)
		# An early slide that ends before the sign, then a slide in the window: the first action
		# is the attempt; it is not cleared, the second is a duplicate, and nothing is paid.
		var overhead: SkillOpportunity = slide["opportunity"]
		var step: float = slide["step"]
		var slide_simulation: RaceSimulation = slide["simulation"]
		var s_early: float = overhead.approach_s + PerfectKit.OFFSET * step
		check_eq(slide_simulation.restore(slide["placed"]), OK,
				"a race without attempts, %s" % note)
		check_eq(PerfectKit.place(slide_simulation, course, s_early, PerfectKit.MIDDLE_LANE, 12.0,
				PerfectKit.FIRST_TICK, 0), OK, "placed at the approach trigger, %s" % note)
		var proxy: CollisionProxy = PerfectKit.proxy_of(course, PerfectKit.OVERHEAD)
		var config: SimulationConfig = Kit.load_simulation(rate)
		var last: int = PerfectKit.last_safe(proxy, params, config, overhead.action, s_early, step,
				PerfectKit.FIRST_TICK)
		check(last - int(slide["window"]) + 1 > params.slide_ticks,
				"the window begins after the end of the early slide, %s" % note)
		events = PerfectKit.play(slide_simulation, last + 20, {0: InputFrame.SLIDE,
				last: InputFrame.SLIDE})
		_expect(slide_simulation, events, 0, [SkillActionValidator.REASON_NOT_CLEARED,
				SkillActionValidator.REASON_DUPLICATE], 0,
				"an early slide and one in the window, %s" % note)
		check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 0, "the second slide clears, %s"
				% note)


func test_a_restore_and_a_replay_pay_nothing_twice() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PerfectKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var dodge: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0)
		var simulation: RaceSimulation = dodge["simulation"]
		var last: int = dodge["last"]
		var press: int = dodge["press"]
		var count: int = int(dodge["clearance"]) + 3
		check_eq(simulation.restore(dodge["placed"]), OK, "restored, %s" % note)
		var snapshots: Array[PackedByteArray] = []
		var hashes: PackedInt64Array = PackedInt64Array()
		for offset: int in count:
			snapshots.append(simulation.snapshot())
			PerfectKit.play(simulation, 1, {0: press} if offset == last else {})
			hashes.append(simulation.state_hash())
		var paid: PackedInt64Array = FlowKit.racer(simulation).flow.ledger_keys
		check_eq(paid.size(), 1, "one key paid, %s" % note)
		# Before the action, inside the attempt, on the clearance tick and after it.
		for from: int in [0, last, last + 2, count - 3, count - 2]:
			check_eq(simulation.restore(snapshots[from]), OK, "restore to %d, %s" % [from, note])
			var differences: int = 0
			for offset: int in range(from, count):
				PerfectKit.play(simulation, 1, {0: press} if offset == last else {})
				differences += 1 if simulation.state_hash() != hashes[offset] else 0
			check_eq(differences, 0, "hashes that differ after a restore to %d, %s" % [from, note])
			check_eq(FlowKit.racer(simulation).flow.meter, PERFECT_FLOW, "paid once, %s" % note)
			check_eq(FlowKit.racer(simulation).flow.ledger_keys, paid, "the same ledger, %s" % note)
			var granted: int = 0
			for record: SkillLogEntry in PerfectKit.perfect_records(simulation):
				granted += 1 if record.reason == SkillActionValidator.REASON_GRANTED else 0
			check_eq(granted, 1, "one grant in the skill log after a restore to %d, %s"
					% [from, note])


func test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing() -> void:
	# E1 and E2 of plan section 4.1: the fixture course with its opportunities moved beyond the
	# reach of 10 s, so that the validator runs and no window can be reached.
	var course: RaceCourse = PerfectKit.fixture_course()
	course.row_s = PackedFloat64Array([460.0, 520.0, 580.0])
	course.opportunity_set = PerfectKit.opportunity_set_of(course)
	var nearest: float = INF
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		nearest = minf(nearest, opportunity.approach_s)
	for rate: int in PerfectKit.RATES:
		var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
		for speed: float in SPAM_SPEEDS:
			for scenario: String in ["weave", "slide spam", "seeded spam"]:
				var note: String = "%s at %s m/s and %d ticks per second" % [scenario, speed, rate]
				var simulation: RaceSimulation = PerfectKit.race(rate, speed, course)
				var random: RandomNumberGenerator = RandomNumberGenerator.new()
				random.seed = SPAM_SEED + rate
				var ticks: int = roundi(SPAM_SECONDS * rate)
				var lane_presses: int = 0
				for tick: int in ticks:
					var pressed: int = 0
					var held: int = 0
					if scenario == "weave":
						pressed = _weave_press(tick, lane_change)
						held = InputFrame.POWERSTEP if (tick / (8 * lane_change)) % 2 == 1 else 0
					elif scenario == "slide spam":
						pressed = InputFrame.SLIDE
					elif random.randf() < 0.5:
						pressed = random.randi() & InputFrame.ALL_ACTIONS
						held = random.randi() & InputFrame.POWERSTEP
					lane_presses += 1 if (pressed & (LEFT | RIGHT)) != 0 else 0
					var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(),
							pressed, held)]
					simulation.step(inputs)
				var racer: RacerState = FlowKit.racer(simulation)
				check(racer.motion.s < nearest, "no approach trigger is reached: %s m, %s"
						% [racer.motion.s, note])
				check_eq(racer.flow.meter, 0, "no FLOW, %s" % note)
				check_eq(racer.flow.combo_count, 0, "no combo, %s" % note)
				check_eq(racer.flow.ledger_keys.size(), 0, "no paid key, %s" % note)
				check_eq(racer.skills.size(), 0, "no skill attempt, %s" % note)
				check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_GRANTED).size(), 0,
						"no grant, %s" % note)
				check_eq(PerfectKit.perfect_records(simulation).size(), 0,
						"no record of the validator, %s" % note)
				if scenario == "weave":
					check(lane_presses >= 8, "lane changes pressed: %d, %s" % [lane_presses, note])


func test_a_speed_change_after_the_start_neither_moves_the_window_nor_pays_a_hit() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PerfectKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var dodge: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0)
		var simulation: RaceSimulation = dodge["simulation"]
		var last: int = dodge["last"]
		var first: int = last - int(dodge["window"]) + 1
		var origin: int = dodge["origin"]
		# Faster after a start on the last tick: judged in the window, then the racer reaches the
		# blocker before it has left the lane: a hit, nothing paid.
		var events: Array[RaceEvent] = _with_speed_after(dodge, last, 18.0)
		var records: Array[SkillLogEntry] = _expect(simulation, events, 0,
				[SkillActionValidator.REASON_HIT], 0, "faster after the start, %s" % note)
		check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 1, "it hits, %s" % note)
		if records.size() == 1:
			check_eq(records[0].last_safe_tick, origin + last, "judged at the start, %s" % note)
		# Slower after a start on the first tick: still in the window, paid at the clearance.
		events = _with_speed_after(dodge, first, 6.0)
		records = _expect(simulation, events, 0, [SkillActionValidator.REASON_GRANTED],
				PERFECT_FLOW, "slower after the start, %s" % note)
		if records.size() == 1:
			check_eq(records[0].last_safe_tick, origin + last, "the window stays, %s" % note)


func test_an_action_during_a_boost_is_judged_at_its_boosted_speed() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	var flow_config: FlowConfig = FlowKit.config()
	for rate: int in PerfectKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var config: SimulationConfig = Kit.load_simulation(rate)
		var params: MovementParams = PerfectKit.params_of(rate)
		var boosted: float = params.base_speed * flow_config.boost_multiplier
		var proxy: CollisionProxy = PerfectKit.proxy_of(course, PerfectKit.BLOCKER)
		var opportunity: SkillOpportunity = PerfectKit.opportunity_of(course, PerfectKit.BLOCKER)
		var simulation: RaceSimulation = PerfectKit.race(rate, 12.0, course)
		# Placed at the boosted speed, about 0.5 s before the blocker, and BOOST pressed.
		var s_boost: float = proxy.s_min - 0.5 * params.racer_length - 0.5 * boosted
		check_eq(PerfectKit.place(simulation, course, s_boost, PerfectKit.MIDDLE_LANE, boosted,
				PerfectKit.FIRST_TICK, flow_config.boost_threshold_flow), OK, "placed, %s" % note)
		var started: Array[RaceEvent] = PerfectKit.play(simulation, 1, {0: InputFrame.BOOST})
		check_eq(Kit.events_of(started, RaceEvents.BOOST_STARTED).size(), 1, "a boost, %s" % note)
		var motion: MotionState = FlowKit.racer(simulation).motion
		check_eq(motion.forward_speed, boosted, "running at the boosted speed, %s" % note)
		var racing_tick: int = simulation.get_tick() - simulation.get_start_tick()
		var step: float = motion.forward_speed * params.tick_seconds
		var last: int = PerfectKit.last_safe(proxy, params, config, opportunity.action, motion.s,
				step, racing_tick)
		var unboosted: int = PerfectKit.last_safe(proxy, params, config, opportunity.action,
				motion.s, params.base_speed * params.tick_seconds, racing_tick)
		check(last >= 0 and last < unboosted, "the boost brings the window closer: %d, not %d, %s"
				% [last, unboosted, note])
		var clearance: int = PerfectKit.clearance_tick(opportunity.clearance_s, motion.s, step,
				0.5 * params.racer_length)
		check(clearance < config.seconds_to_ticks(flow_config.boost_seconds) - 1,
				"the boost lasts until the clearance, %s" % note)
		var events: Array[RaceEvent] = PerfectKit.play(simulation, clearance + 3,
				{last: PerfectKit.press_of(opportunity, PerfectKit.MIDDLE_LANE)})
		var records: Array[SkillLogEntry] = _expect(simulation, events, 0,
				[SkillActionValidator.REASON_GRANTED], PERFECT_FLOW,
				"a dodge on the last tick of the boosted window, %s" % note)
		if records.size() == 1:
			check_eq(records[0].last_safe_tick, simulation.get_start_tick() + racing_tick + last,
					"the last safe initiation at the boosted speed, %s" % note)


## Restores the placed race of an approach and plays `count` ticks (the clearance tick and three
## more if 0) with the presses. Returns the events.
func _run(approach: Dictionary, presses: Dictionary, count: int = 0) -> Array[RaceEvent]:
	var simulation: RaceSimulation = approach["simulation"]
	check_eq(simulation.restore(approach["placed"]), OK, "the placed race is restored")
	return PerfectKit.play(simulation, count if count > 0 else int(approach["clearance"]) + 3,
			presses)


## Puts the racer of an approach back to its place, later in the race, with its FLOW and its skill
## attempts, and plays the presses (a respawn before the hazard).
func _again(approach: Dictionary, presses: Dictionary) -> Array[RaceEvent]:
	var simulation: RaceSimulation = approach["simulation"]
	var racing_tick: int = simulation.get_tick() - simulation.get_start_tick() + 1
	check_eq(PerfectKit.place(simulation, approach["course"], approach["s0"],
			PerfectKit.MIDDLE_LANE, approach["speed"], racing_tick), OK, "the racer is put back")
	return PerfectKit.play(simulation, int(approach["clearance"]) + 3, presses)


## Plays an approach with its press on `start`, then changes the forward speed of the racer to
## `speed` after the first tick of the action.
func _with_speed_after(approach: Dictionary, start: int, speed: float) -> Array[RaceEvent]:
	var simulation: RaceSimulation = approach["simulation"]
	var events: Array[RaceEvent] = _run(approach, {start: approach["press"]}, start + 1)
	var state: RaceState = Kit.read_state(simulation)
	state.racers[0].motion.forward_speed = speed
	check_eq(Kit.write_state(simulation, state), OK, "the speed is changed")
	events.append_array(PerfectKit.play(simulation, 2 * int(approach["clearance"]), {}))
	return events


## Checks the records of the validator from `from` on: their reasons, that each grant (paid or at
## a full meter) has one `perfect_action` event in its tick with the opportunity and the kind and
## a `flow_granted` event in the same tick with the FLOW that it paid, that no other event of the
## first type exists, and the meter. Returns the records checked.
func _expect(simulation: RaceSimulation, events: Array[RaceEvent], from: int,
		reasons: Array[StringName], meter: int, note: String) -> Array[SkillLogEntry]:
	var records: Array[SkillLogEntry] = PerfectKit.perfect_records(simulation)
	records = records.slice(from)
	var found: PackedStringArray = PackedStringArray()
	var grants: int = 0
	var perfect: Array[RaceEvent] = Kit.events_of(events, RaceEvents.PERFECT_ACTION)
	var granted: Array[RaceEvent] = Kit.events_of(events, RaceEvents.FLOW_GRANTED)
	for record: SkillLogEntry in records:
		found.append(String(record.reason))
		var grant: bool = (record.reason == SkillActionValidator.REASON_GRANTED
				or record.reason == SkillActionValidator.REASON_METER_FULL_COMBO_ONLY)
		check_eq(record.flow_change, PERFECT_FLOW if record.reason
				== SkillActionValidator.REASON_GRANTED else 0, "FLOW of the record, %s" % note)
		if not grant:
			continue
		grants += 1
		var matching: int = 0
		for event: RaceEvent in perfect:
			if (event.tick == record.tick and int(event.magnitude) == record.opportunity_id
					and event.context_tags == [record.outcome]):
				matching += 1
		check_eq(matching, 1, "one event of the grant, %s" % note)
		var paid: int = 0
		for event: RaceEvent in granted:
			if event.tick == record.tick and int(event.magnitude) == record.flow_change:
				paid += 1
		check(paid >= 1, "a flow_granted event of %d in the tick of the grant, %s"
				% [record.flow_change, note])
	check_eq(found, PackedStringArray(reasons), "the reasons, %s" % note)
	check_eq(perfect.size(), grants, "perfect action events, %s" % note)
	check_eq(FlowKit.racer(simulation).flow.meter, meter, "the meter, %s" % note)
	return records


## Lane presses that change between every pair of neighbouring lanes, back to back as each lane
## change completes, and every second round with a queued shift right behind the first press.
func _weave_press(tick: int, lane_change: int) -> int:
	var cycle: Array[int] = [RIGHT, RIGHT, LEFT, LEFT, LEFT, LEFT, RIGHT, RIGHT]
	var round_ticks: int = cycle.size() * lane_change
	var phase: int = tick % lane_change
	var direction: int = cycle[(tick / lane_change) % cycle.size()]
	if phase == 0:
		return direction
	if phase == 1 and (tick / round_ticks) % 2 == 1:
		return direction
	return 0
