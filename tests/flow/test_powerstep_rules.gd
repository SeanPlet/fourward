extends "res://tests/harness/suite.gd"
## The input rules and the empty-weave guard of the Powerstep (01 "Inputs": "E only modifies lane
## changes; Shift never starts a Powerstep. Release E to cash out a qualified chain. Normal lane
## switching never requires E"; 01 "Powerstep": "Normal evasive movement remains available while
## holding E", "Merely weaving in clear track never gives charge"; 06: "no empty zigzag
## advantage"; docs/FLOW_SYSTEM.md section 15; TD-049; plan section 4.1 E1 and E5) at 60 and at
## 120 ticks per second: an empty weave with E held over every lane pair, back to back and with
## the queued shift, for 10 s at 12 and at 18 m/s gives no charge, no FLOW and no mini-turbo, and
## covers less distance than running straight; a lane change with E held has the ticks, the path
## and the hits of a normal one; E held without a lane change, Shift alone and a slide with E held
## start no Powerstep; a transition qualifies only while E stays down from the start of its lane
## change up to its qualification (01 "Perfect actions": "Complete qualified transition while
## modifier held"; TD-049 item 3): a tap, a release during or after the lane change, a release in
## the qualifying tick and a release with a press inside one tick give the Powerstep `released`
## and no charge, while the perfect dodge is paid as before.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const PowerstepKit := preload("res://tests/flow/powerstep_kit.gd")

## Plan section 4.1 E1: at least 10 s of race time at 12 and at 18 m/s.
const WEAVE_SECONDS: float = 10.0
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
## The far course: the rows of the fixture course moved beyond the reach of 10 s at 18 m/s, so
## that the validator runs and no opportunity is live; the racer starts at `FAR_START_S`.
const FAR_ROW_S: PackedFloat64Array = [460.0, 520.0, 580.0]
const FAR_START_S: float = 20.0
const RIGHT: int = InputFrame.LANE_RIGHT
const LEFT: int = InputFrame.LANE_LEFT
const E: int = InputFrame.POWERSTEP
## 01 "Perfect actions": a perfect dodge and a Powerstep; TD-049: the challenge window.
const PERFECT_FLOW: int = 15
const POWERSTEP_FLOW: int = 10
const CHALLENGE_SECONDS: float = 0.4
## Every pair of neighbouring lanes of the five, in both directions.
const LANE_PAIRS: Array[Vector2i] = [
	Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 2), Vector2i(2, 1),
	Vector2i(2, 3), Vector2i(3, 2), Vector2i(3, 4), Vector2i(4, 3),
]


func get_timeout_msec() -> int:
	return 120000


func test_an_empty_weave_with_e_held_gives_no_charge_no_flow_and_no_distance() -> void:
	var course: RaceCourse = _far_course()
	var nearest: float = INF
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		nearest = minf(nearest, opportunity.approach_s)
	for rate: int in PowerstepKit.RATES:
		var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
		var round_ticks: int = 8 * lane_change
		# E is up for one tick per round, in the middle of its last lane change: a release.
		@warning_ignore("integer_division")
		var release_phase: int = 7 * lane_change + lane_change / 2
		for speed: float in SPEEDS:
			var note: String = "at %s m/s and %d ticks per second" % [speed, rate]
			var simulation: RaceSimulation = _placed(course, rate, speed)
			var placed: PackedByteArray = simulation.snapshot()
			var ticks: int = roundi(WEAVE_SECONDS * rate)
			var frame: InputFrame = InputFrame.new()
			var inputs: Array[InputFrame] = [frame]
			var racer: RacerState = RacerState.new()
			var pairs: Dictionary[Vector2i, int] = {}
			var tags: Dictionary[StringName, int] = {}
			var releases: int = 0
			var counts: Dictionary[StringName, int] = {
				RaceEvents.POWERSTEP_QUALIFIED: 0, RaceEvents.POWERSTEP_CASHOUT: 0,
				RaceEvents.MINI_TURBO_ENDED: 0, RaceEvents.FLOW_GRANTED: 0,
			}
			for tick: int in ticks:
				var released: bool = tick % round_ticks == release_phase
				releases += 1 if released else 0
				frame.tick = simulation.get_tick()
				frame.pressed = _weave_press(tick, lane_change)
				frame.held = 0 if released else E
				for event: RaceEvent in simulation.step(inputs):
					if event.type == RaceEvents.SKID_STARTED:
						simulation.copy_racer_to(PowerstepKit.SLOT, racer)
						var pair: Vector2i = Vector2i(racer.motion.lane_from, racer.motion.lane_to)
						pairs[pair] = pairs.get(pair, 0) + 1
						tags[event.context_tags[0]] = tags.get(event.context_tags[0], 0) + 1
					elif counts.has(event.type):
						counts[event.type] += 1
			var state: RacerState = FlowKit.racer(simulation)
			check(state.motion.s < nearest, "no approach trigger is reached: %s m, %s"
					% [state.motion.s, note])
			check(state.flow.meter == 0 and state.flow.combo_count == 0
					and state.flow.ledger_keys.is_empty() and state.skills.size() == 0,
					"no FLOW, no combo, no paid key and no attempt, %s" % note)
			var powerstep: PowerstepState = state.flow.powerstep
			check(powerstep.chain_count == 0 and powerstep.charge == 0
					and powerstep.turbo_tier == 0 and powerstep.lockout_ticks_left == 0,
					"no chain, no charge, no mini-turbo and no lockout, %s" % note)
			for type: StringName in counts:
				check_eq(counts[type], 0, "%s events, %s" % [type, note])
			var skids: int = 0
			for pair: Vector2i in pairs:
				skids += pairs[pair]
			var reasons: PackedStringArray = PowerstepKit.reasons(
					PowerstepKit.powerstep_records(simulation))
			check(reasons.size() == skids and reasons.count("no_opportunity") == skids,
					"every skid is recorded without an opportunity: %d of %d, %s"
					% [reasons.count("no_opportunity"), skids, note])
			var released_records: PackedStringArray = PowerstepKit.reasons(FlowKit.records(
					simulation, SkillLog.OUTCOME_CASHOUT))
			check(releases >= 7 and released_records.size() == releases
					and released_records.count("empty_chain") == releases,
					"each of %d releases finds an empty chain: %s, %s"
					% [releases, released_records, note])
			for pair: Vector2i in LANE_PAIRS:
				check(pairs.get(pair, 0) > 0, "skids from lane %d to %d, %s" % [pair.x, pair.y,
						note])
			check(tags.get(&"pressed", 0) > 0 and tags.get(&"queued", 0) > 0,
					"pressed and queued skids: %s, %s" % [tags, note])
			var weave_s: float = state.motion.s
			check_eq(simulation.restore(placed), OK, "restored, %s" % note)
			Kit.step_idle(simulation, ticks)
			var straight_s: float = FlowKit.racer(simulation).motion.s
			check(weave_s < straight_s, "the weave with E held covers less than the straight run: "
					+ "%s m against %s m, %s" % [weave_s, straight_s, note])


func test_a_lane_change_with_e_held_moves_and_meets_hazards_as_a_normal_one() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		for speed: float in SPEEDS:
			var approach: Dictionary = PerfectKit.approach(course, rate, speed,
					PerfectKit.BLOCKER, 0)
			var last: int = approach["last"]
			var press: int = approach["press"]
			var cases: Dictionary[String, Dictionary] = {
				"on the last safe tick": {last: press},
				"one tick late": {last + 1: press},
				"with a queued shift": {last: press, last + 1: press},
			}
			for name: String in cases:
				var note: String = "%s at %s m/s and %d ticks per second" % [name, speed, rate]
				var normal: Dictionary = _trace(approach, cases[name], false)
				var skid: Dictionary = _trace(approach, cases[name], true)
				check_eq(skid["lateral"], normal["lateral"], "the same lateral path, %s" % note)
				check_eq(skid["moving"], normal["moving"], "the same lane change ticks, %s" % note)
				check_eq(skid["hits"], normal["hits"], "the same hits, %s" % note)
				var late: bool = name == "one tick late"
				check_eq(PackedInt64Array(normal["hits"]).size(), 1 if late else 0,
						"a hit only when late, %s" % note)
				check_eq(int(skid["skids"]), cases[name].size(), "each lane change is a skid, %s"
						% note)
				check_eq(int(normal["skids"]), 0, "no skid without E, %s" % note)
				# The forward motion is the same until the last lane change has completed; the
				# commitment of the skid comes after it.
				var moving: PackedByteArray = normal["moving"]
				var done: int = moving.rfind(1)
				var skid_s: PackedFloat64Array = skid["s"]
				var normal_s: PackedFloat64Array = normal["s"]
				check_eq(skid_s.slice(0, done + 1), normal_s.slice(0, done + 1),
						"the same forward motion up to the completion, %s" % note)
				check(skid_s[skid_s.size() - 1] <= normal_s[normal_s.size() - 1],
						"then no gain from the skid, %s" % note)


func test_e_held_without_a_lane_change_shift_alone_and_a_slide_start_no_powerstep() -> void:
	var far: RaceCourse = _far_course()
	var fixture: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var ticks: int = rate
		# E held for a second with a jump, a lane change in the air and a slide, then released;
		# the same presses without E end in the same state.
		var simulation: RaceSimulation = _placed(far, rate, 12.0)
		var placed: PackedByteArray = simulation.snapshot()
		@warning_ignore("integer_division")
		var presses: Dictionary = {5: InputFrame.JUMP, 10: RIGHT, ticks / 2 + 10: InputFrame.SLIDE}
		var events: Array[RaceEvent] = PowerstepKit.play(simulation, ticks + 2, presses, ticks)
		var held_hash: int = simulation.state_hash()
		check_eq(Kit.events_of(events, RaceEvents.SKID_STARTED).size(), 0,
				"no skid without a lane change on the ground, %s" % note)
		check_eq(PowerstepKit.reasons(PowerstepKit.powerstep_records(simulation)),
				PackedStringArray(["airborne"]), "a lane change in the air is no skid, %s" % note)
		check_eq(PowerstepKit.reasons(FlowKit.records(simulation, SkillLog.OUTCOME_CASHOUT)),
				PackedStringArray(["empty_chain"]), "the release finds no chain, %s" % note)
		check_eq(simulation.restore(placed), OK, "restored, %s" % note)
		PowerstepKit.play(simulation, ticks + 2, presses, 0)
		check_eq(simulation.state_hash(), held_hash, "E held changed nothing, %s" % note)
		# Shift alone, and with lane changes, without E: a boost and no skid.
		check_eq(simulation.restore(placed), OK, "restored, %s" % note)
		check_eq(FlowKit.set_flow(simulation, 0, 40, 0), OK, "40 FLOW, %s" % note)
		@warning_ignore("integer_division")
		var shifts: Dictionary = {0: InputFrame.BOOST, 10: RIGHT | InputFrame.BOOST,
				ticks / 2: LEFT, ticks / 2 + 1: InputFrame.BOOST}
		events = PowerstepKit.play(simulation, ticks, shifts, 0)
		check_eq(Kit.events_of(events, RaceEvents.BOOST_STARTED).size(), 1, "a boost, %s" % note)
		check_eq(Kit.events_of(events, RaceEvents.SKID_STARTED).size(), 0, "no skid, %s" % note)
		check_eq(PowerstepKit.powerstep_records(simulation).size(), 0,
				"Shift starts no Powerstep, %s" % note)
		# A slide with E held under the overhead sign: a perfect slide and no Powerstep.
		var slide: Dictionary = PerfectKit.approach(fixture, rate, 12.0, PerfectKit.OVERHEAD, 0)
		var slide_simulation: RaceSimulation = slide["simulation"]
		var count: int = int(slide["clearance"]) + 3
		check_eq(slide_simulation.restore(slide["placed"]), OK, "restored, %s" % note)
		events = PowerstepKit.play(slide_simulation, count, {int(slide["last"]): InputFrame.SLIDE},
				count)
		check_eq(PowerstepKit.reasons(PerfectKit.perfect_records(slide_simulation)),
				PackedStringArray(["granted"]), "a perfect slide with E held, %s" % note)
		check_eq(PowerstepKit.powerstep_records(slide_simulation).size()
				+ Kit.events_of(events, RaceEvents.SKID_STARTED).size(), 0,
				"E does not modify a slide, %s" % note)
		check_eq(FlowKit.racer(slide_simulation).flow.powerstep.charge, 0, "no charge, %s" % note)


func test_a_transition_qualifies_only_while_e_stays_down_up_to_its_qualification() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var challenge: int = Kit.load_simulation(rate).seconds_to_ticks(CHALLENGE_SECONDS)
		var approach: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0,
				challenge)
		var simulation: RaceSimulation = approach["simulation"]
		var placed: PackedByteArray = approach["placed"]
		var last: int = approach["last"]
		var press: int = approach["press"]
		# One tick before the perfect window: inside the challenge window.
		var early: int = last - int(approach["window"])
		var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
		@warning_ignore("integer_division")
		var middle: int = last + lane_change / 2
		var count: int = int(approach["clearance"]) + 3
		# The racer in the other lane beside the blocker: two presses into the target lane, the
		# second one queued, make the dodge whose first move is the last safe initiation.
		check_eq(simulation.restore(placed), OK, "restored, %s" % note)
		check_eq(PerfectKit.place(simulation, course, approach["s0"],
				PerfectKit.MIDDLE_LANE + (1 if press == LEFT else -1), 12.0,
				int(approach["tick0"]), 0), OK, "placed beside the blocker, %s" % note)
		var beside: PackedByteArray = simulation.snapshot()
		var queued: Dictionary = {last - lane_change: press, last - lane_change + 1: press}
		# The references with E held throughout; each qualifies in the tick that resolves its dodge.
		var perfect: int = _qualified_offset(simulation, placed, {last: press}, count)
		var outside: int = _qualified_offset(simulation, placed, {early: press}, count)
		var after_queue: int = _qualified_offset(simulation, beside, queued, count)
		if not check(perfect > last + lane_change - 1 and outside > early + lane_change - 1
				and after_queue > last + lane_change - 1,
				"each reference qualifies after its lane change completed: %d, %d, %d, %s"
				% [perfect, outside, after_queue, note]):
			continue
		var cases: Array[Dictionary] = [
			{"name": "E held through a perfect dodge", "placed": placed, "presses": {last: press},
				"until": count, "powerstep": ["shared"], "dodge": "granted", "resolved": perfect,
				"meter": PERFECT_FLOW, "charge": 1},
			{"name": "a tap of E in the tick of the lane change", "placed": placed,
				"presses": {last: press}, "from": last, "until": last + 1,
				"powerstep": ["released"], "released": last + 1, "dodge": "granted",
				"resolved": perfect,
				"meter": PERFECT_FLOW, "charge": 0},
			{"name": "E released while the lane change runs", "placed": placed,
				"presses": {last: press}, "until": middle, "powerstep": ["released"],
				"released": middle, "dodge": "granted", "resolved": perfect,
				"meter": PERFECT_FLOW, "charge": 0},
			{"name": "E released after the lane change, a tick before the qualification",
				"placed": placed, "presses": {last: press}, "until": perfect - 1,
				"powerstep": ["released"], "released": perfect - 1, "dodge": "granted",
				"resolved": perfect, "meter": PERFECT_FLOW, "charge": 0},
			{"name": "E released in the tick of the qualification", "placed": placed,
				"presses": {last: press}, "until": perfect, "powerstep": ["released"],
				"released": perfect, "dodge": "granted", "resolved": perfect,
				"meter": PERFECT_FLOW, "charge": 0},
			{"name": "E released and pressed again inside one tick of the lane change",
				"placed": placed, "presses": {last: press, last + 2: E}, "until": count,
				"powerstep": ["released"], "released": last + 2, "dodge": "granted",
				"resolved": perfect, "meter": PERFECT_FLOW, "charge": 0},
			{"name": "E released and pressed again in the tick that starts the lane change",
				"placed": placed, "presses": {last: press | E}, "until": count,
				"powerstep": ["shared"], "dodge": "granted", "resolved": perfect,
				"meter": PERFECT_FLOW, "charge": 1},
			{"name": "E held through a queued perfect dodge", "placed": beside, "presses": queued,
				"until": count, "powerstep": ["no_opportunity", "shared"], "dodge": "granted",
				"resolved": after_queue, "meter": PERFECT_FLOW, "charge": 1},
			{"name": "E released in the first move of a queued dodge", "placed": beside,
				"presses": queued, "until": last, "powerstep": ["no_opportunity", "released"],
				"released": last, "dodge": "granted", "resolved": after_queue,
				"meter": PERFECT_FLOW, "charge": 0},
			{"name": "E held through a dodge outside the perfect window", "placed": placed,
				"presses": {early: press}, "until": count, "powerstep": ["granted"],
				"dodge": "outside_window", "resolved": outside, "meter": POWERSTEP_FLOW,
				"charge": 1},
			{"name": "a tap of E in the tick of a dodge outside the perfect window",
				"placed": placed, "presses": {early: press}, "from": early, "until": early + 1,
				"powerstep": ["released"], "released": early + 1, "dodge": "outside_window",
				"resolved": outside, "meter": 0, "charge": 0},
			{"name": "E released in the qualifying tick of a dodge outside the perfect window",
				"placed": placed, "presses": {early: press}, "until": outside,
				"powerstep": ["released"], "released": outside, "dodge": "outside_window",
				"resolved": outside, "meter": 0, "charge": 0},
		]
		for entry: Dictionary in cases:
			_check_hold(simulation, entry, count, "%s %s" % [entry["name"], note])
		_check_replay_after_release(simulation, placed, {last: press}, middle, count, note)


## Restores `placed`, plays `count` ticks with E held throughout and the presses, and returns the
## offset of the first `powerstep_qualified` event, or -1.
func _qualified_offset(simulation: RaceSimulation, placed: PackedByteArray, presses: Dictionary,
		count: int) -> int:
	check_eq(simulation.restore(placed), OK, "the reference is restored")
	var origin: int = simulation.get_tick()
	for event: RaceEvent in PowerstepKit.play(simulation, count, presses, count):
		if event.type == RaceEvents.POWERSTEP_QUALIFIED:
			return event.tick - origin
	return -1


## One case of the hold rule: E held from offset `from` (0 if absent) up to `until`. The
## Powerstep records, a `released` record in the tick of the release paying and charging nothing,
## the dodge resolved and paid in the tick of its reference, the FLOW, the combo, the groups, the
## paid keys and the charge; then a tap of E cashes out exactly what was charged.
func _check_hold(simulation: RaceSimulation, entry: Dictionary, count: int, note: String) -> void:
	if not check_eq(simulation.restore(entry["placed"]), OK, "restored, %s" % note):
		return
	var origin: int = simulation.get_tick()
	var events: Array[RaceEvent] = PowerstepKit.play(simulation, count, entry["presses"],
			int(entry["until"]), int(entry.get("from", 0)))
	var records: Array[SkillLogEntry] = PowerstepKit.powerstep_records(simulation)
	check_eq(PowerstepKit.reasons(records), PackedStringArray(entry["powerstep"]),
			"the Powerstep records, %s" % note)
	for record: SkillLogEntry in records:
		if record.reason == SkillActionValidator.REASON_RELEASED:
			check(record.tick == origin + int(entry["released"]) and record.flow_change == 0
					and record.tier == 0 and record.opportunity_id == PerfectKit.BLOCKER,
					"released in tick %d of the release, paying and charging nothing, %s"
					% [record.tick - origin, note])
	var dodges: Array[SkillLogEntry] = PerfectKit.perfect_records(simulation)
	if check_eq(PowerstepKit.reasons(dodges), PackedStringArray([entry["dodge"]]),
			"the dodge, %s" % note):
		check_eq(dodges[0].tick - origin, int(entry["resolved"]),
				"the dodge resolves in the tick of its reference, %s" % note)
	var flow: FlowComponent = FlowKit.racer(simulation).flow
	var meter: int = entry["meter"]
	var charge: int = entry["charge"]
	check_eq(flow.meter, meter, "the FLOW paid, %s" % note)
	check_eq(flow.combo_count, 1 if meter > 0 else 0, "the combo, %s" % note)
	check_eq(flow.groups.size(), 1 if meter > 0 else 0, "the reward groups, %s" % note)
	check_eq(flow.ledger_keys.size(), (1 if entry["dodge"] == "granted" else 0) + charge,
			"the paid keys: the dodge and a qualified Powerstep, %s" % note)
	check(flow.powerstep.charge == charge and flow.powerstep.chain_count == charge,
			"charge %d, %s" % [flow.powerstep.charge, note])
	check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_QUALIFIED).size(), charge,
			"qualified transitions, %s" % note)
	# A tap of E: down for one tick, then up.
	var tap: Array[RaceEvent] = PowerstepKit.play(simulation, 2, {}, 1)
	check_eq(Kit.events_of(tap, RaceEvents.POWERSTEP_CASHOUT).size(), charge,
			"a later tap cashes out only a charged chain, %s" % note)
	var cashouts: Array[SkillLogEntry] = FlowKit.records(simulation, SkillLog.OUTCOME_CASHOUT)
	check(not cashouts.is_empty() and cashouts[cashouts.size() - 1].reason
			== (SkillLog.REASON_MINI_TURBO if charge > 0 else SkillLog.REASON_EMPTY_CHAIN),
			"the record of the tap, %s" % note)


## A snapshot taken after a release and before the clearance holds the attempt without its
## Powerstep: a restore and a replay give the same state and one `released` record, and nothing
## qualifies.
func _check_replay_after_release(simulation: RaceSimulation, placed: PackedByteArray,
		presses: Dictionary, release: int, count: int, note: String) -> void:
	check_eq(simulation.restore(placed), OK, "restored for the replay, %s" % note)
	PowerstepKit.play(simulation, release + 1, presses, release)
	var after_release: PackedByteArray = simulation.snapshot()
	PowerstepKit.play(simulation, count - release - 1, {}, 0)
	var final_hash: int = simulation.state_hash()
	check_eq(simulation.restore(after_release), OK, "restored after the release, %s" % note)
	var events: Array[RaceEvent] = PowerstepKit.play(simulation, count - release - 1, {}, 0)
	check_eq(simulation.state_hash(), final_hash, "the replay gives the same state, %s" % note)
	check_eq(PowerstepKit.reasons(PowerstepKit.powerstep_records(simulation)),
			PackedStringArray(["released"]), "one released record after the replay, %s" % note)
	check(Kit.events_of(events, RaceEvents.POWERSTEP_QUALIFIED).is_empty()
			and FlowKit.racer(simulation).flow.powerstep.charge == 0
			and FlowKit.racer(simulation).flow.meter == PERFECT_FLOW,
			"the replay qualifies nothing and pays the perfect dodge once, %s" % note)


## The fixture course with its opportunities beyond the reach of 10 s at 18 m/s.
func _far_course() -> RaceCourse:
	var course: RaceCourse = PerfectKit.fixture_course()
	course.row_s = FAR_ROW_S.duplicate()
	course.opportunity_set = PerfectKit.opportunity_set_of(course)
	return course


## A race on `course` whose racer runs at the steady speed `speed` in the middle lane from
## `FAR_START_S`, without FLOW.
func _placed(course: RaceCourse, rate: int, speed: float) -> RaceSimulation:
	var simulation: RaceSimulation = PerfectKit.race(rate, speed, course)
	check_eq(PerfectKit.place(simulation, course, FAR_START_S, PerfectKit.MIDDLE_LANE, speed,
			PerfectKit.FIRST_TICK, 0), OK, "placed at %s m/s" % speed)
	return simulation


## Restores the placed race of an approach and plays the clearance tick, two lane changes and
## three ticks more with the presses, E held if `held`. Returns, per tick, the lateral place,
## whether a lane change runs and the place along the route, and the ticks of the hits and the
## number of skids.
func _trace(approach: Dictionary, presses: Dictionary, held: bool) -> Dictionary:
	var simulation: RaceSimulation = approach["simulation"]
	check_eq(simulation.restore(approach["placed"]), OK, "the placed race is restored")
	var lane_change: int = simulation.get_params().lane_change_ticks
	var lateral: PackedFloat64Array = PackedFloat64Array()
	var along: PackedFloat64Array = PackedFloat64Array()
	var moving: PackedByteArray = PackedByteArray()
	var hits: PackedInt64Array = PackedInt64Array()
	var skids: int = 0
	var frame: InputFrame = InputFrame.new()
	var inputs: Array[InputFrame] = [frame]
	var racer: RacerState = RacerState.new()
	for offset: int in int(approach["clearance"]) + 2 * lane_change + 3:
		frame.tick = simulation.get_tick()
		frame.pressed = presses.get(offset, 0)
		frame.held = E if held else 0
		for event: RaceEvent in simulation.step(inputs):
			if event.type == RaceEvents.HIT:
				hits.append(event.tick)
			elif event.type == RaceEvents.SKID_STARTED:
				skids += 1
		simulation.copy_racer_to(PowerstepKit.SLOT, racer)
		lateral.append(racer.motion.lateral)
		along.append(racer.motion.s)
		moving.append(1 if racer.motion.is_changing_lane() else 0)
	return {"lateral": lateral, "s": along, "moving": moving, "hits": hits, "skids": skids}


## Lane presses that change between every pair of neighbouring lanes, back to back as each lane
## change completes, and every second round with a queued shift right behind the first press (the
## pattern of tests/flow/test_perfect_rules.gd).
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
