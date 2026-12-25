extends "res://tests/harness/suite.gd"
## The marked launch (docs/FLOW_SYSTEM.md section 16; docs/TECHNICAL_PLAN.md TD-050; 01 "Perfect
## actions": the rows "Aerial trick" and "Perfect landing" and the paragraph below the table; 01
## "Inputs": the airborne priority of Space; 01 "Acceptance tests" bullet 4): the launch of the
## greybox course as data, the trick window, the landing window and the landing penalty, the
## launch/landing group cap, spam, the priority of a JUMP_CONTEXT press in the air, a lane change
## in the air, the arc, a restore inside a launch and the finish during one. Every race runs at
## 60 and at 120 ticks per second and at 12 and 18 m/s; the windows come from the formulas of 01
## (tests/flow/launch_kit.gd), not from the judge.

const Launch := preload("res://tests/flow/launch_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const TOLERANCE: float = 0.000000001
## The combo at the start of each tier of `FlowConfig.combo_tier_starts`; tier n multiplies by n.
const TIER_COMBOS: PackedInt32Array = [0, 3, 6, 9, 12]
## 01 "Acceptance tests" bullet 4: spam on flat track for 10 s.
const SPAM_SECONDS: float = 10.0
## Where a racer on the fixture course runs on flat track: before the ramp, and beyond the
## landing surface.
const BEFORE_RAMP_S: float = 40.0
const FLAT_S: float = 170.0
## The windows in ticks per rate (nearest tick, at least one): trick, landing, trick offset.
const WINDOW_TICKS_60: Array[int] = [18, 9, 3]
const WINDOW_TICKS_120: Array[int] = [36, 18, 6]
## The variants of the fixture course (`_course_of`).
const FIXTURE: String = "fixture"
const GREYBOX: String = "greybox"
## The trick window starts 0.5 s after the take-off and overlaps the landing window.
const LATE: String = "late"
const LATE_OFFSET_SECONDS: float = 0.5
## A full blocker in the lane of the ramp beyond the landing surface.
const BLOCKER: String = "blocker"
const BLOCKER_ROW_S: float = 162.0
## A full blocker in the flight path, and a low barricade where the racer comes down; the
## landing surface starts beyond both.
const AIR_HIT: String = "air_hit"
const AIR_HIT_ROW_S: float = 112.0
const LANDING_HIT: String = "landing_hit"
const HIT_LANDING_FROM: float = 140.0
## The finish lies in the flight.
const FINISH: String = "finish"
const FINISH_S: float = 110.0

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
## JUMP_CONTEXT spam across the launch: the default run shows it in the guard suite of task
## 02-skill-gate-suites, tests/flow/test_skill_guard_spam.gd (E2 across the marked launch of the
## open fixture course and of the greybox course, at both speeds and rates: JUMP_CONTEXT in every
## tick and at seeded intervals from before the ramp give one trick and one landing at most and
## 25 FLOW at most, JUMP in every tick pays nothing, and JUMP_CONTEXT in every tick from the
## take-off pays one trick and one landing, 25 FLOW).
const LONG_TESTS: PackedStringArray = [
	"test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing",
]

static var _flights: Dictionary[String, Flight] = {}


## A race of one racer of a course variant at a rate and a speed, and its bytes after the tick of
## the take-off.
class Flight extends RefCounted:
	var rate: int = 0
	var speed: float = 0.0
	var course: RaceCourse = null
	var simulation: RaceSimulation = null
	var snapshot: PackedByteArray = PackedByteArray()
	## The launch and the motion after the tick of the take-off, and the windows by the formulas.
	var launch: LaunchState = null
	var motion: MotionState = null
	var windows: Dictionary = {}
	var problem: String = ""

	## Puts the race back to the moment after its take-off.
	func again() -> bool:
		return simulation.restore(snapshot) == OK

	func note() -> String:
		return "%d ticks per second, %s m/s" % [rate, speed]

	func at(key: String) -> int:
		return windows[key]


func get_timeout_msec() -> int:
	return 30000


func test_the_greybox_course_holds_one_marked_launch_with_its_landing_surface() -> void:
	var course: RaceCourse = Launch.greybox()
	check_eq(course.problems(), PackedStringArray(), "problems of the greybox course")
	var launches: Array[LaunchOpportunity] = course.opportunity_set.launches
	if not check_eq(launches.size(), 1, "marked launches of the greybox course"):
		return
	var launch: LaunchOpportunity = launches[0]
	var ramp: LaunchRamp = launch.ramp
	check_eq(launch.trick_id(), Launch.GREYBOX_TRICK, "the stable id of the ramp and its trick")
	check_eq(launch.landing_id, Launch.GREYBOX_LANDING, "the stable id of the landing surface")
	check_eq(launch.group_id, Launch.GREYBOX_GROUP, "the launch/landing reward group")
	check_eq([ramp.route_id, ramp.lanes], [0, PackedInt32Array([0])], "route and lane of the ramp")
	check_eq([ramp.start_s, ramp.lip_s, ramp.lip_height_m, ramp.launch_speed_mps],
			[642.0, 648.0, 0.8, 10.0], "start, lip, lip height and launch speed of the ramp")
	check_eq(launch.landing_lanes, PackedInt32Array([0, 1, 2, 3, 4]), "lanes of the landing")
	check_eq([launch.landing_start_s, launch.landing_end_s], [648.0, 672.0],
			"the stretch of the landing surface")
	check_eq(launch.trick_offset_seconds, 0.05, "the trick window starts 0.05 s after take-off")
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		check(opportunity.id != launch.trick_id() and opportunity.id != launch.landing_id
				and opportunity.group_id != launch.group_id,
				"opportunity %d shares no id and no group with the launch" % opportunity.id)
	var config: FlowConfig = load("res://resources/flow/flow_config.tres") as FlowConfig
	check_eq([config.trick_window_seconds, config.landing_window_seconds],
			[Launch.TRICK_SECONDS, Launch.LANDING_SECONDS], "the windows of 01 in the data")
	for rate: int in Launch.RATES:
		for speed: float in Launch.SPEEDS:
			var flight: Flight = _flight(GREYBOX, rate, speed)
			if not _usable(flight):
				continue
			var note: String = flight.note()
			check_eq(flight.launch.launch_id, Launch.GREYBOX_TRICK, "%s: the launch" % note)
			var ticks: Array[int] = [flight.at("trick_ticks"), flight.at("landing_ticks"),
					flight.at("offset")]
			check_eq(ticks, WINDOW_TICKS_60 if rate == 60 else WINDOW_TICKS_120,
					"%s: windows in ticks" % note)
			check_eq(flight.launch.contact_tick, flight.at("contact"),
					"%s: the judge predicts the contact of the formula" % note)
			var run: Dictionary = _fly(flight, {})
			var landed: float = Launch.after_tick(run, "places", flight.at("contact"))
			check(landed >= launch.landing_start_s and landed <= launch.landing_end_s,
					"%s: the racer comes down at %s m, on the landing surface" % [note, landed])
			check_eq(Kit.events_of(run["events"], RaceEvents.HIT).size(), 0, "%s: hits" % note)
			var penalties: Array[SkillLogEntry] = Launch.records_of(flight.simulation,
					SkillActionValidator.OUTCOME_LANDING_PENALTY)
			check(penalties.size() == 1 and penalties[0].tick == flight.at("contact"),
					"%s: one landing on the eligible surface, in the predicted tick" % note)


func test_a_trick_press_on_the_first_and_the_last_tick_of_its_window_pays_10_at_landing() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		for press: int in [flight.at("trick_first"), flight.at("trick_last")]:
			var note: String = "%s, press %d ticks after take-off" % [flight.note(),
					press - flight.launch.take_off_tick]
			var run: Dictionary = _fly(flight, {press: InputFrame.JUMP_CONTEXT})
			var contact: int = flight.at("contact")
			var tricks: Array[SkillLogEntry] = Launch.records_of(flight.simulation,
					SkillActionValidator.OUTCOME_TRICK)
			if not check_eq(tricks.size(), 1, "%s: trick records" % note):
				continue
			check_eq([tricks[0].reason, tricks[0].base_flow, tricks[0].flow_change],
					[SkillActionValidator.REASON_GRANTED, Launch.TRICK_FLOW, Launch.TRICK_FLOW],
					"%s: the trick pays 10" % note)
			check_eq([tricks[0].tick, tricks[0].start_tick], [contact, press],
					"%s: paid in the landing tick for the press" % note)
			check_eq(_meter_before(run, contact), 0, "%s: no FLOW before the landing" % note)
			check_eq(Launch.after_tick(run, "meters", contact), Launch.TRICK_FLOW,
					"%s: the meter after the landing" % note)
			var granted: Array[RaceEvent] = Launch.tagged(run["events"],
					RaceEvents.PERFECT_ACTION, SkillActionValidator.OUTCOME_TRICK)
			check(granted.size() == 1 and granted[0].tick == contact
					and int(granted[0].magnitude) == Launch.FIXTURE_TRICK,
					"%s: one perfect_action event of the trick at the landing" % note)


func test_a_trick_press_outside_its_window_pays_nothing() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		var cases: Dictionary[int, StringName] = {
			flight.at("trick_first") - 1: SkillActionValidator.OUTCOME_TRICK,
			flight.at("trick_last") + 1: SkillActionValidator.OUTCOME_PERFECT_LANDING,
		}
		for press: int in cases:
			var note: String = "%s, press %d ticks after take-off" % [flight.note(),
					press - flight.launch.take_off_tick]
			var run: Dictionary = _fly(flight, {press: InputFrame.JUMP_CONTEXT})
			check_eq(Launch.paid(flight.simulation), 0, "%s: FLOW paid" % note)
			var missed: Array[SkillLogEntry] = Launch.records_of(flight.simulation, cases[press],
					SkillActionValidator.REASON_OUTSIDE_WINDOW)
			check(missed.size() == 1 and missed[0].tick == press,
					"%s: the press is recorded outside the window" % note)
			var tricks: Array[SkillLogEntry] = Launch.records_of(flight.simulation,
					SkillActionValidator.OUTCOME_TRICK, SkillActionValidator.REASON_NO_PRESS)
			check(tricks.size() == 1 and tricks[0].tick == flight.at("contact"),
					"%s: the landing records the trick without a press" % note)
			var events: Array[RaceEvent] = Launch.tagged(run["events"], RaceEvents.SKILL_MISSED,
					cases[press])
			check(events.size() == 1 and events[0].tick == press,
					"%s: one skill_missed event of the window %s" % [note, cases[press]])


func test_no_trick_is_paid_before_the_landing_or_after_a_hit() -> void:
	for variant: String in [AIR_HIT, LANDING_HIT]:
		for flight: Flight in _flights_of(variant):
			var note: String = "%s, %s" % [variant, flight.note()]
			var run: Dictionary = _fly(flight, {flight.at("trick_first"): InputFrame.JUMP_CONTEXT})
			var hits: Array[RaceEvent] = Kit.events_of(run["events"], RaceEvents.HIT)
			if not check_eq(hits.size(), 1, "%s: the racer is hit" % note):
				continue
			check(hits[0].tick <= flight.at("contact"),
					"%s: the hit comes at or before the landing" % note)
			check_eq(Launch.paid(flight.simulation), 0, "%s: FLOW paid" % note)
			for outcome: StringName in [SkillActionValidator.OUTCOME_TRICK,
					SkillActionValidator.OUTCOME_PERFECT_LANDING]:
				var closed: Array[SkillLogEntry] = Launch.records_of(flight.simulation, outcome)
				check(closed.size() == 1 and closed[0].reason == SkillActionValidator.REASON_HIT
						and closed[0].tick == hits[0].tick,
						"%s: the hit closes the %s unpaid" % [note, outcome])
			check_eq(Launch.tagged(run["events"], RaceEvents.PERFECT_ACTION,
					SkillActionValidator.OUTCOME_TRICK).size(), 0, "%s: trick events" % note)


func test_a_landing_press_in_the_last_ticks_before_contact_pays_15_and_keeps_the_speed() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		var contact: int = flight.at("contact")
		check_eq(flight.at("landing_last") - flight.at("landing_first") + 1,
				Kit.load_simulation(flight.rate).seconds_to_ticks(Launch.LANDING_SECONDS),
				"%s: the landing window is seconds_to_ticks(0.15) ticks" % flight.note())
		for press: int in [flight.at("landing_first"), flight.at("landing_last")]:
			var note: String = "%s, press %d ticks before contact" % [flight.note(),
					contact - press]
			var run: Dictionary = _fly(flight, {press: InputFrame.JUMP_CONTEXT})
			var landings: Array[SkillLogEntry] = Launch.records_of(flight.simulation,
					SkillActionValidator.OUTCOME_PERFECT_LANDING)
			if not check_eq(landings.size(), 1, "%s: landing records" % note):
				continue
			check_eq([landings[0].reason, landings[0].base_flow, landings[0].flow_change],
					[SkillActionValidator.REASON_GRANTED, Launch.LANDING_FLOW, Launch.LANDING_FLOW],
					"%s: the perfect landing pays 15" % note)
			check_eq([landings[0].tick, landings[0].start_tick], [contact, press],
					"%s: paid in the landing tick for the press" % note)
			check_eq(Launch.records_of(flight.simulation,
					SkillActionValidator.OUTCOME_LANDING_PENALTY).size(), 0,
					"%s: no landing penalty" % note)
			check_near(Launch.after_tick(run, "speeds", contact), flight.speed, TOLERANCE,
					"%s: the landing keeps the speed" % note)
			check_eq(Launch.paid(flight.simulation), Launch.LANDING_FLOW, "%s: FLOW paid" % note)
			var granted: Array[RaceEvent] = Launch.tagged(run["events"],
					RaceEvents.PERFECT_ACTION, SkillActionValidator.OUTCOME_PERFECT_LANDING)
			check(granted.size() == 1 and granted[0].tick == contact
					and int(granted[0].magnitude) == Launch.FIXTURE_LANDING,
					"%s: one perfect_action event of the landing" % note)


func test_an_earlier_landing_press_or_none_applies_the_landing_penalty_and_pays_nothing() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		var contact: int = flight.at("contact")
		var cases: Array[Dictionary] = [
			{flight.at("landing_first") - 1: InputFrame.JUMP_CONTEXT}, {},
		]
		for presses: Dictionary in cases:
			var reason: StringName = (SkillActionValidator.REASON_NO_PRESS if presses.is_empty()
					else SkillActionValidator.REASON_OUTSIDE_WINDOW)
			var note: String = "%s, %s" % [flight.note(), reason]
			var run: Dictionary = _fly(flight, presses)
			var penalties: Array[SkillLogEntry] = Launch.records_of(flight.simulation,
					SkillActionValidator.OUTCOME_LANDING_PENALTY, reason)
			check(penalties.size() == 1 and penalties[0].tick == contact
					and penalties[0].flow_change == 0, "%s: one landing penalty" % note)
			check_eq(Launch.paid(flight.simulation), 0, "%s: FLOW paid" % note)
			check_near(Launch.after_tick(run, "speeds", contact),
					flight.speed * Launch.PENALTY_FACTOR, TOLERANCE,
					"%s: the landing keeps 0.85 of the speed" % note)
			var events: Array[RaceEvent] = Launch.tagged(run["events"],
					RaceEvents.LANDING_PENALTY, reason)
			check(events.size() == 1 and events[0].tick == contact
					and int(events[0].magnitude) == Launch.FIXTURE_LANDING,
					"%s: one landing_penalty event" % note)


func test_ordinary_jumps_on_flat_track_have_no_penalty_no_reward_and_one_motion() -> void:
	for rate: int in Launch.RATES:
		for speed: float in Launch.SPEEDS:
			var heights: Array[PackedFloat64Array] = []
			for bit: int in [InputFrame.JUMP, InputFrame.JUMP_CONTEXT]:
				var note: String = "%d ticks per second, %s m/s, bit %d" % [rate, speed, bit]
				var simulation: RaceSimulation = Launch.race_at(rate, speed, Launch.fixture(),
						BEFORE_RAMP_S, Launch.FIXTURE_LANE)
				if not check(simulation != null, "%s: the race is set up" % note):
					continue
				var run: Dictionary = Launch.fly(simulation, {simulation.get_tick(): bit}, 1,
						BEFORE_RAMP_S + speed)
				var modes: PackedInt32Array = run["modes"]
				check(modes[0] == MotionState.Mode.AIRBORNE and modes[modes.size() - 1]
						== MotionState.Mode.GROUNDED, "%s: a jump from ground to ground" % note)
				var slowest: float = INF
				for value: float in run["speeds"]:
					slowest = minf(slowest, value)
				check_near(slowest, speed, TOLERANCE, "%s: no landing penalty" % note)
				check_eq((run["open"] as PackedByteArray).count(1), 0, "%s: no launch" % note)
				check_eq(simulation.get_skill_log().size(), 0, "%s: no record" % note)
				check_eq((run["meters"] as PackedInt32Array)[modes.size() - 1], 0,
						"%s: no FLOW" % note)
				heights.append(run["heights"])
			if heights.size() == 2:
				check_eq(heights[1], heights[0], "%d ticks per second, %s m/s: on the ground"
						% [rate, speed] + " JUMP_CONTEXT starts the normal jump of JUMP")


func test_trick_and_landing_pay_at_most_25_base_and_40_after_the_multiplier_at_every_tier() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		var presses: Dictionary = {
			flight.at("trick_first"): InputFrame.JUMP_CONTEXT,
			flight.at("landing_last"): InputFrame.JUMP_CONTEXT,
		}
		for tier: int in TIER_COMBOS.size():
			var note: String = "%s, combo %d" % [flight.note(), TIER_COMBOS[tier]]
			if not check(flight.again() and Launch.set_combo(flight.simulation,
					TIER_COMBOS[tier], 4 * flight.rate) == OK, "%s: the combo is set" % note):
				continue
			Launch.fly(flight.simulation, presses)
			var multiplier: int = tier + 1
			var paid: int = Launch.paid(flight.simulation)
			check_eq(paid, mini(Launch.LAUNCH_CAP * multiplier, Launch.GROUP_CAP),
					"%s: trick and landing pay the capped group" % note)
			check(paid <= Launch.GROUP_CAP, "%s: at most 40 after the multiplier" % note)
			var base: int = 0
			for entry: SkillLogEntry in Launch.records(flight.simulation):
				if entry.reason == SkillActionValidator.REASON_GRANTED:
					base += entry.base_flow
					check_eq(entry.multiplier, multiplier, "%s: multiplier of the group" % note)
			check(base <= Launch.LAUNCH_CAP, "%s: base FLOW %d, at most 25" % [note, base])


func test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		var note: String = flight.note()
		_fly(flight, {}, InputFrame.JUMP_CONTEXT)
		check_eq(_granted(flight.simulation, SkillActionValidator.OUTCOME_TRICK), 1,
				"%s: tricks paid in the air" % note)
		check_eq(_granted(flight.simulation, SkillActionValidator.OUTCOME_PERFECT_LANDING), 1,
				"%s: landings paid in the air" % note)
		check_eq(Launch.paid(flight.simulation), Launch.LAUNCH_CAP, "%s: FLOW paid" % note)
		# From before the ramp on: on the ground every press is a normal jump.
		var simulation: RaceSimulation = Launch.race_before_ramp(flight.rate, flight.speed,
				Launch.fixture())
		if not check(simulation != null, "%s: the race is set up" % note):
			continue
		Launch.fly(simulation, {}, 1, Launch.FIXTURE_LANDING_END, InputFrame.JUMP_CONTEXT)
		check(_granted(simulation, SkillActionValidator.OUTCOME_TRICK) <= 1
				and _granted(simulation, SkillActionValidator.OUTCOME_PERFECT_LANDING) <= 1
				and Launch.paid(simulation) <= Launch.LAUNCH_CAP,
				"%s: spam from the ground on pays one trick and one landing at most" % note)


func test_jump_and_jump_context_spam_on_flat_track_for_10_s_pays_nothing() -> void:
	for rate: int in Launch.RATES:
		for speed: float in Launch.SPEEDS:
			for bits: int in [InputFrame.JUMP_CONTEXT, InputFrame.JUMP | InputFrame.JUMP_CONTEXT]:
				var note: String = "%d ticks per second, %s m/s, bits %d" % [rate, speed, bits]
				var simulation: RaceSimulation = Launch.race_at(rate, speed, Launch.fixture(),
						FLAT_S, Launch.FIXTURE_LANE)
				if not check(simulation != null, "%s: the race is set up" % note):
					continue
				var events: Array[RaceEvent] = []
				for index: int in roundi(SPAM_SECONDS * float(rate)):
					var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), bits)]
					events.append_array(simulation.step(inputs))
				var state: RaceState = Kit.read_state(simulation)
				check_eq(state.racers[0].flow.meter, 0, "%s: FLOW after 10 s" % note)
				check_eq(Kit.events_of(events, RaceEvents.FLOW_GRANTED).size(), 0,
						"%s: grants" % note)
				check_eq(simulation.get_skill_log().size(), 0, "%s: records" % note)
				check(Kit.events_of(events, RaceEvents.HIT).is_empty()
						and state.racers[0].motion.s > FLAT_S + 0.9 * SPAM_SECONDS * speed,
						"%s: 10 s of jumps on flat track" % note)


func test_jump_never_tricks_or_lands() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		var note: String = flight.note()
		var single: Dictionary = {
			flight.at("trick_first"): InputFrame.JUMP,
			flight.at("landing_last"): InputFrame.JUMP,
		}
		for every_tick: int in [0, InputFrame.JUMP]:
			var run: Dictionary = (_fly(flight, single) if every_tick == 0
					else _fly(flight, {}, every_tick))
			var label: String = "%s, %s" % [note, "JUMP in every tick" if every_tick != 0
					else "JUMP in both windows"]
			check_eq(Launch.paid(flight.simulation), 0, "%s: FLOW paid" % label)
			check_eq(_granted(flight.simulation, SkillActionValidator.OUTCOME_TRICK)
					+ _granted(flight.simulation, SkillActionValidator.OUTCOME_PERFECT_LANDING), 0,
					"%s: grants" % label)
			check_eq(Kit.events_of(run["events"], RaceEvents.SKILL_MISSED).size(), 0,
					"%s: JUMP is no press of a window" % label)
			check_eq(Launch.records_of(flight.simulation,
					SkillActionValidator.OUTCOME_LANDING_PENALTY,
					SkillActionValidator.REASON_NO_PRESS).size(), 1,
					"%s: the landing is judged without a press" % label)


func test_a_press_that_both_windows_accept_is_used_for_the_landing_and_only_once() -> void:
	for flight: Flight in _flights_of(LATE):
		var note: String = flight.note()
		var both: int = flight.at("landing_first")
		if not check(both > flight.at("trick_first") and both <= flight.at("trick_last"),
				"%s: the trick window overlaps the landing window" % note):
			continue
		var trick: StringName = SkillActionValidator.OUTCOME_TRICK
		var landing: StringName = SkillActionValidator.OUTCOME_PERFECT_LANDING
		_fly(flight, {both: InputFrame.JUMP_CONTEXT})
		check_eq([_granted(flight.simulation, landing), _granted(flight.simulation, trick)],
				[1, 0], "%s: one press in both windows is the landing alone" % note)
		check_eq(Launch.records_of(flight.simulation, trick,
				SkillActionValidator.REASON_NO_PRESS).size(), 1,
				"%s: the trick had no press" % note)
		check_eq(Launch.paid(flight.simulation), Launch.LANDING_FLOW, "%s: FLOW paid" % note)
		_fly(flight, {both: InputFrame.JUMP_CONTEXT, both + 1: InputFrame.JUMP_CONTEXT})
		var tricks: Array[SkillLogEntry] = Launch.records_of(flight.simulation, trick,
				SkillActionValidator.REASON_GRANTED)
		var landings: Array[SkillLogEntry] = Launch.records_of(flight.simulation, landing,
				SkillActionValidator.REASON_GRANTED)
		check(landings.size() == 1 and landings[0].start_tick == both and tricks.size() == 1
				and tricks[0].start_tick == both + 1,
				"%s: a second press goes to the trick window" % note)
		_fly(flight, {flight.at("trick_first"): InputFrame.JUMP_CONTEXT})
		check_eq([_granted(flight.simulation, trick), _granted(flight.simulation, landing)],
				[1, 0], "%s: a press in the trick window alone is the trick" % note)
	# A taken press does not reach the movement; one that no window takes buffers a jump.
	for flight: Flight in _flights_of(FIXTURE):
		var contact: int = flight.at("contact")
		var taken: Dictionary = _fly(flight, {contact: InputFrame.JUMP_CONTEXT})
		check_eq(Launch.after_tick(taken, "modes", contact), MotionState.Mode.GROUNDED,
				"%s: the landing press starts no jump" % flight.note())
		var untaken: Dictionary = _fly(flight, {contact - 1: InputFrame.JUMP_CONTEXT,
				contact: InputFrame.JUMP_CONTEXT})
		check_eq(Launch.after_tick(untaken, "modes", contact), MotionState.Mode.AIRBORNE,
				"%s: a second press in the used window is a jump press of the movement"
				% flight.note())


func test_a_lane_change_started_in_the_trick_window_completes_and_avoids_a_hazard() -> void:
	for flight: Flight in _flights_of(BLOCKER):
		var note: String = flight.note()
		var first: int = flight.at("trick_first")
		var contact: int = flight.at("contact")
		var beyond: float = BLOCKER_ROW_S + 2.0
		var run: Dictionary = _fly(flight, {first: InputFrame.JUMP_CONTEXT
				| InputFrame.LANE_LEFT}, 0, 1, beyond)
		check_eq(_granted(flight.simulation, SkillActionValidator.OUTCOME_TRICK), 1,
				"%s: the trick is paid with the lane change" % note)
		check_eq(Launch.after_tick(run, "lanes", contact), Launch.FIXTURE_LANE - 1,
				"%s: the lane change completed in the air" % note)
		check_eq(Kit.events_of(run["events"], RaceEvents.HIT).size(), 0,
				"%s: the racer passes the blocker in the next lane" % note)
		var control: Dictionary = _fly(flight, {first: InputFrame.JUMP_CONTEXT}, 0, 1, beyond)
		check_eq(Kit.events_of(control["events"], RaceEvents.HIT).size(), 1,
				"%s: without the lane change the blocker hits" % note)


func test_the_launch_arc_is_one_parabola_in_two_runs_and_at_both_rates() -> void:
	for speed: float in Launch.SPEEDS:
		var flight_seconds: PackedFloat64Array = PackedFloat64Array()
		var apexes: PackedFloat64Array = PackedFloat64Array()
		for rate: int in Launch.RATES:
			var flight: Flight = _flight(FIXTURE, rate, speed)
			if not _usable(flight):
				continue
			var note: String = flight.note()
			var params: MovementParams = PerfectKit.params_of(rate)
			var ramp: LaunchRamp = Launch.launch_of(flight.course).ramp
			var first: Dictionary = _fly(flight, {})
			var hash_first: int = flight.simulation.state_hash()
			var second: Dictionary = _fly(flight, {})
			check(first["heights"] == second["heights"] and first["places"] == second["places"]
					and flight.simulation.state_hash() == hash_first,
					"%s: two runs give the same arc and state" % note)
			# Every sample in the air lies on the parabola from the moment of the lip.
			var worst: float = 0.0
			var apex: float = flight.motion.height
			var ticks: PackedInt32Array = first["ticks"]
			for index: int in ticks.size():
				if ticks[index] >= flight.at("contact"):
					break
				var time: float = (float(first["places"][index]) - ramp.lip_s) / speed
				var expected: float = (ramp.lip_height_m + ramp.launch_speed_mps * time
						- 0.5 * params.gravity * time * time)
				worst = maxf(worst, absf(float(first["heights"][index]) - expected))
				apex = maxf(apex, first["heights"][index])
			check(worst <= TOLERANCE, "%s: the samples lie on one parabola (%s m)" % [note, worst])
			flight_seconds.append(float(flight.at("contact") - flight.launch.take_off_tick)
					* params.tick_seconds)
			apexes.append(apex)
		if flight_seconds.size() == 2:
			check(absf(flight_seconds[0] - flight_seconds[1]) <= 1.0 / 60.0 + TOLERANCE,
					"%s m/s: the flight lasts %s s and %s s at the two rates" % [speed,
					flight_seconds[0], flight_seconds[1]])
			check(absf(apexes[0] - apexes[1]) <= 0.01, "%s m/s: apex %s m and %s m"
					% [speed, apexes[0], apexes[1]])


func test_a_restore_inside_the_launch_replays_it_and_pays_it_once() -> void:
	for flight: Flight in _flights_of(FIXTURE):
		var note: String = flight.note()
		var presses: Dictionary = {
			flight.at("trick_first"): InputFrame.JUMP_CONTEXT,
			flight.at("landing_last"): InputFrame.JUMP_CONTEXT,
		}
		if not check(flight.again(), "%s: back to the take-off" % note):
			continue
		var middle_tick: int = flight.at("trick_first") + 2
		while flight.simulation.get_tick() < middle_tick:
			var tick: int = flight.simulation.get_tick()
			var inputs: Array[InputFrame] = [InputFrame.create(tick, presses.get(tick, 0))]
			flight.simulation.step(inputs)
		var middle: PackedByteArray = flight.simulation.snapshot()
		var hashes: PackedInt64Array = _play_hashes(flight.simulation, presses, 80 * flight.rate
				/ 60)
		check_eq(Launch.paid(flight.simulation), Launch.LAUNCH_CAP, "%s: FLOW paid" % note)
		check_eq(flight.simulation.restore(middle), OK, "%s: restore inside the launch" % note)
		check_eq(_play_hashes(flight.simulation, presses, 80 * flight.rate / 60), hashes,
				"%s: the replay gives the same hashes" % note)
		var state: RaceState = Kit.read_state(flight.simulation)
		check_eq(state.racers[0].flow.meter, Launch.LAUNCH_CAP, "%s: paid once" % note)
		check_eq(_granted(flight.simulation, SkillActionValidator.OUTCOME_TRICK)
				+ _granted(flight.simulation, SkillActionValidator.OUTCOME_PERFECT_LANDING), 2,
				"%s: one grant each in the log" % note)
		# A launch that the course does not have, or whose take-off has not happened yet.
		check_eq(flight.simulation.restore(middle), OK, "%s: restore again" % note)
		for broken: int in 2:
			var copy: RaceState = Kit.read_state(flight.simulation)
			if broken == 0:
				copy.racers[0].launch.launch_id = 9999
			else:
				copy.racers[0].launch.take_off_tick = copy.tick
				copy.racers[0].launch.trick_tick = LaunchState.NONE
				copy.racers[0].launch.missed_tick = LaunchState.NONE
			check_eq(Kit.write_state(flight.simulation, copy), ERR_INVALID_DATA,
					"%s: restore refuses broken launch %d" % [note, broken])


func test_a_finish_during_the_flight_closes_the_launch_unpaid() -> void:
	for flight: Flight in _flights_of(FINISH):
		var note: String = flight.note()
		_fly(flight, {flight.at("trick_first"): InputFrame.JUMP_CONTEXT})
		check_eq(Launch.paid(flight.simulation), 0, "%s: FLOW paid" % note)
		for outcome: StringName in [SkillActionValidator.OUTCOME_TRICK,
				SkillActionValidator.OUTCOME_PERFECT_LANDING]:
			check_eq(Launch.records_of(flight.simulation, outcome, SkillLog.REASON_FINISHED).size(),
					1, "%s: the finish closes the %s" % [note, outcome])


func test_the_launch_state_round_trips_and_refuses_what_the_judge_cannot_reach() -> void:
	var open: LaunchState = _launch_state([501, 100, 140, 104, 135, 120])
	var bytes: PackedByteArray = _bytes_of(open)
	check_eq(bytes.size(), LaunchState.BYTES, "the bytes of a launch")
	var back: LaunchState = LaunchState.new()
	check(back.read_from(CanonicalReader.new(bytes)) and _bytes_of(back) == bytes,
			"an open launch round-trips")
	check(LaunchState.new().read_from(CanonicalReader.new(_bytes_of(LaunchState.new()))),
			"no launch round-trips")
	var unreachable: Dictionary[String, Array] = {
		"a field below NONE": [501, 100, -2, -1, -1, -1],
		"a tick without a launch": [-1, -1, 140, -1, -1, -1],
		"a launch without a take-off": [501, -1, 140, -1, -1, -1],
		"a contact at the take-off": [501, 100, 100, -1, -1, -1],
		"a press at the take-off": [501, 100, 140, 100, -1, -1],
		"a press after the contact": [501, 100, 140, 141, -1, -1],
		"a landing press without a contact": [501, 100, -1, -1, 130, -1],
		"one press taken twice": [501, 100, 140, 130, 130, -1],
	}
	for problem: String in unreachable:
		var copy: LaunchState = LaunchState.new()
		check(not copy.read_from(CanonicalReader.new(_bytes_of(_launch_state(
				unreachable[problem])))), "%s is refused" % problem)
	check(not LaunchState.new().read_from(CanonicalReader.new(bytes.slice(0, bytes.size() - 1))),
			"bytes that end early are refused")


## The flights of a variant at both rates and speeds that could be set up.
func _flights_of(variant: String) -> Array[Flight]:
	var found: Array[Flight] = []
	for rate: int in Launch.RATES:
		for speed: float in Launch.SPEEDS:
			var flight: Flight = _flight(variant, rate, speed)
			if _usable(flight):
				found.append(flight)
	return found


## True if the flight took off; fails the test otherwise.
func _usable(flight: Flight) -> bool:
	return check_eq(flight.problem, "", "flight at %s" % flight.note())


## Runs a flight again from its take-off (`Launch.fly`).
func _fly(flight: Flight, presses: Dictionary, every_tick: int = 0, after: int = 1,
		until_s: float = -INF) -> Dictionary:
	if not flight.again():
		fail("%s: the take-off cannot be restored" % flight.note())
		return {}
	return Launch.fly(flight.simulation, presses, after, until_s, every_tick)


static func _flight(variant: String, rate: int, speed: float) -> Flight:
	var key: String = "%s|%d|%s" % [variant, rate, speed]
	if _flights.has(key):
		return _flights[key]
	var flight: Flight = Flight.new()
	flight.rate = rate
	flight.speed = speed
	_flights[key] = flight
	flight.course = _course_of(variant, rate, speed)
	if flight.course == null:
		flight.problem = "no course"
		return flight
	flight.simulation = Launch.race_before_ramp(rate, speed, flight.course)
	if flight.simulation == null:
		flight.problem = "the race cannot be set up"
		return flight
	flight.launch = Launch.step_to_take_off(flight.simulation, 3 * rate)
	if not flight.launch.is_open():
		flight.problem = "no take-off"
		return flight
	flight.motion = Launch.motion_now(flight.simulation)
	flight.snapshot = flight.simulation.snapshot()
	flight.windows = Launch.windows(rate, flight.launch.take_off_tick,
			Launch.launch_of(flight.course), flight.motion)
	return flight


static func _course_of(variant: String, rate: int, speed: float) -> RaceCourse:
	match variant:
		FIXTURE:
			return Launch.fixture()
		GREYBOX:
			return Launch.greybox()
		LATE:
			return Launch.fixture(LATE_OFFSET_SECONDS)
		BLOCKER:
			return Launch.fixture(0.05, Launch.FIXTURE_LIP, PackedFloat64Array([BLOCKER_ROW_S]),
					PackedStringArray(["..B.."]))
		AIR_HIT:
			return Launch.fixture(0.05, HIT_LANDING_FROM, PackedFloat64Array([AIR_HIT_ROW_S]),
					PackedStringArray(["..B.."]))
		LANDING_HIT:
			# A low barricade centred where the racer comes down on the plain fixture.
			var plain: Flight = _flight(FIXTURE, rate, speed)
			if plain.problem != "" or not plain.again():
				return null
			var run: Dictionary = Launch.fly(plain.simulation, {})
			var landed: Variant = Launch.after_tick(run, "places", plain.at("contact"))
			if landed == null:
				return null
			return Launch.fixture(0.05, HIT_LANDING_FROM, PackedFloat64Array([landed]),
					PackedStringArray(["..L.."]))
		FINISH:
			return Launch.fixture(0.05, Launch.FIXTURE_LIP, PackedFloat64Array(),
					PackedStringArray(), FINISH_S)
	return null


## The largest meter after the steps before race tick `tick`.
static func _meter_before(run: Dictionary, tick: int) -> int:
	var most: int = 0
	var ticks: PackedInt32Array = run["ticks"]
	for index: int in ticks.size():
		if ticks[index] < tick:
			most = maxi(most, run["meters"][index])
	return most


## The records of `outcome` that paid (`granted`).
static func _granted(simulation: RaceSimulation, outcome: StringName) -> int:
	return Launch.records_of(simulation, outcome, SkillActionValidator.REASON_GRANTED).size()


static func _play_hashes(simulation: RaceSimulation, presses: Dictionary,
		count: int) -> PackedInt64Array:
	var hashes: PackedInt64Array = PackedInt64Array()
	for index: int in count:
		var tick: int = simulation.get_tick()
		var inputs: Array[InputFrame] = [InputFrame.create(tick, presses.get(tick, 0))]
		simulation.step(inputs)
		hashes.append(simulation.state_hash())
	return hashes


static func _launch_state(values: Array) -> LaunchState:
	var launch: LaunchState = LaunchState.new()
	launch.launch_id = values[0]
	launch.take_off_tick = values[1]
	launch.contact_tick = values[2]
	launch.trick_tick = values[3]
	launch.landing_tick = values[4]
	launch.missed_tick = values[5]
	return launch


static func _bytes_of(launch: LaunchState) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	launch.write_to(writer)
	return writer.to_bytes()
