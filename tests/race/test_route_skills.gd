extends "res://tests/harness/suite.gd"
## Skill actions at the connectors of the fixture course of tests/race/route_kit.gd (task
## 03-route-graph; docs/TECHNICAL_PLAN.md TD-057), at 60 and 120 ticks per second and at 12 and
## 18 m/s. The skill opportunities of a course with branches lie on the main route, a clearance
## away from every connector end. A tick that changes the route is judged in the frame of the route
## that the racer is on afterwards: a slide pressed in the tick of a merge matches no opportunity
## that lies where the end of the branch would be on the scale of the main route. And an attempt
## that is still open when its racer takes a fork (a Powerstep dodge waits for its lane change to
## complete) resolves when the lane change completes on the branch, not by the numbers of the
## branch.
##
## The course of this suite is the fixture with two hazards on the main route and one opportunity
## for each: a full blocker in lane 2 before the fork of route 1 (a dodge) and an overhead sign in
## lane 3 at the number of metres at which route 1 ends (a slide).

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

## The blocker: 3.5 m before the fork of route 1 at 24 m, in the lane beside its lane range.
const BLOCKER_S: float = 20.5
const BLOCKER_LANE: int = 2
const DODGE_ID: int = 6
const DODGE_APPROACH_S: float = 2.0
const DODGE_CLEARANCE_S: float = 22.5
## The sign: on the main route one metre beyond the number of metres of the end of route 1 (50 m).
const SIGN_S: float = 51.0
const SIGN_LANE: int = 3
const SLIDE_ID: int = 5
const SLIDE_APPROACH_S: float = 45.0
const SLIDE_CLEARANCE_S: float = 52.5
## A lane change slow enough to be still running at the fork when it began at the last safe tick
## before the blocker (the lane change of the tunables has long completed there).
const SLOW_CHANGE_SECONDS: float = 1.2
## Race time that the racer of the dodge runs before its press.
const LEAD_SECONDS: float = 0.05
## The share of a tick by which the computed meeting with the blocker misses a tick boundary.
const OFFSET: float = 0.5
const E: int = InputFrame.POWERSTEP


func test_the_course_of_this_suite_has_no_problem() -> void:
	var course: RaceCourse = course_with_opportunities()
	check_eq(course.problems(), PackedStringArray(), "problems of the course")
	# An opportunity that reaches to a connector end is refused (the fork of route 1 at 24 m).
	course.opportunity_set.opportunities[0].clearance_s = 23.5
	var found: PackedStringArray = course.problems()
	check_eq(found.size(), 1, "problems of an opportunity that ends 0.5 m before a fork: %s"
			% found)
	if found.size() == 1:
		check_contains(found[0], "opportunity %d lies less than 1.0 m from connector 0"
				% DODGE_ID)


func test_a_slide_pressed_in_the_tick_of_a_merge_is_judged_on_the_route_that_is_joined() -> void:
	var course: RaceCourse = course_with_opportunities()
	var end_s: float = Routes.CONNECTOR_FROM_S[Routes.MERGE_1]
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = race_on(course, rate, speed, 0.0)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var start: PackedByteArray = simulation.snapshot()
			var params: MovementParams = simulation.get_params()
			var step: float = speed * params.tick_seconds
			var from_s: float = end_s - 0.5 * step
			# The ticks after which the rear of a racer from `from_s` is beyond the clearance
			# boundary of the sign, and two more.
			var ticks: int = ceili((SLIDE_CLEARANCE_S + 0.5 * params.racer_length - from_s)
					/ step) + 2
			# On the main route a slide from this number of metres is a perfect slide.
			put(simulation, 0, from_s, SIGN_LANE, speed, 0)
			Routes.step_pressed(simulation, 0, InputFrame.SLIDE)
			var events: Array[RaceEvent] = Kit.step_idle(simulation, ticks)
			var racer: RacerState = Kit.read_state(simulation).racers[0]
			check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 0, "no hit, %s" % note)
			check_eq(reasons_of(simulation, SkillActionValidator.OUTCOME_PERFECT_SLIDE),
					PackedStringArray(["granted"]), "the slide on the main route, %s" % note)
			check(racer.flow.meter > 0, "it is paid: %d FLOW, %s" % [racer.flow.meter, note])
			# From the same number of metres of route 1 the tick of the slide crosses the merge:
			# the racer is at 70 m of the main route then, 19 m beyond the sign.
			simulation.restore(start)
			put(simulation, 1, from_s, 0, speed, 1)
			Routes.step_pressed(simulation, 0, InputFrame.SLIDE)
			racer = Kit.read_state(simulation).racers[0]
			check_eq(racer.motion.route_id, 0, "the racer merged, %s" % note)
			check_eq(racer.motion.lane_to, SIGN_LANE, "on to the lane of the sign, %s" % note)
			check_eq(racer.motion.mode, MotionState.Mode.SLIDING, "it slides, %s" % note)
			check_eq(racer.skills.size(), 0, "the slide is no attempt, %s" % note)
			Kit.step_idle(simulation, ticks)
			racer = Kit.read_state(simulation).racers[0]
			check_eq(reasons_of(simulation, SkillActionValidator.OUTCOME_PERFECT_SLIDE),
					PackedStringArray(), "no record of a perfect slide, %s" % note)
			check_eq(racer.flow.meter, 0, "no FLOW, %s" % note)
			check_eq(racer.skills.size(), 0, "no attempt, %s" % note)


func test_an_open_powerstep_dodge_resolves_on_the_branch_when_its_lane_change_completes() -> void:
	var course: RaceCourse = course_with_opportunities()
	var blocker: CollisionProxy = null
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.id == course.proxy_id(0, BLOCKER_LANE):
			blocker = proxy
	if not check_not_null(blocker, "the blocker of the course"):
		return
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = race_on(course, rate, speed, SLOW_CHANGE_SECONDS)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			var step: float = speed * params.tick_seconds
			var change_ticks: int = params.lane_change_ticks
			var lead: int = maxi(1, roundi(LEAD_SECONDS / params.tick_seconds))
			# The ticks that the lane change needs to carry the racer out of the lateral reach of
			# the blocker, and the place from which the front of the racer meets its near face
			# that long, and `lead` ticks and a part of a tick, later: the press after `lead`
			# ticks is the last safe one.
			var clear: float = ((0.5 * (blocker.lateral_max - blocker.lateral_min)
					+ 0.5 * params.racer_width) / params.lane_width * float(change_ticks))
			var from_s: float = (blocker.s_min - 0.5 * params.racer_length
					- step * (float(lead) + OFFSET + clear))
			check(from_s > DODGE_APPROACH_S, "the racer starts beyond the approach, %s" % note)
			put(simulation, 0, from_s, BLOCKER_LANE, speed, 0)
			var events: Array[RaceEvent] = []
			for index: int in lead:
				events.append_array(step_held(simulation, 0))
			events.append_array(step_held(simulation, InputFrame.LANE_RIGHT))
			var fork_tick: int = -1
			# Up to the tick before the lane change completes.
			for index: int in change_ticks - 2:
				events.append_array(step_held(simulation, 0))
				if fork_tick < 0 and Routes.racer_of(simulation, 0).motion.route_id == 1:
					fork_tick = simulation.get_tick() - 1
			var racer: RacerState = Kit.read_state(simulation).racers[0]
			check(fork_tick >= 0, "the racer took the fork of route 1, %s" % note)
			check_eq(racer.motion.route_id, 1, "it is on route 1, %s" % note)
			check(racer.motion.is_changing_lane(), "its lane change still runs, %s" % note)
			check_eq(racer.skills.resolved, PackedByteArray([0]), "one open attempt, %s" % note)
			check_eq(records_of(simulation).size(), 0, "no record yet, %s" % note)
			var done_tick: int = simulation.get_tick()
			events.append_array(step_held(simulation, 0))
			racer = Kit.read_state(simulation).racers[0]
			check(not racer.motion.is_changing_lane(), "the lane change completed, %s" % note)
			check_eq(racer.motion.lane_to, 0, "in lane 0 of route 1, %s" % note)
			check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 0, "no hit, %s" % note)
			check_eq(racer.skills.resolved, PackedByteArray([1]), "the attempt resolved, %s" % note)
			var texts: PackedStringArray = PackedStringArray()
			for entry: SkillLogEntry in records_of(simulation):
				texts.append("%s %s %d" % [entry.outcome, entry.reason, entry.tick - done_tick])
			# The dodge first, then the Powerstep in its reward group, both in the tick in which
			# the lane change completed.
			check_eq(texts, PackedStringArray(["perfect_dodge granted 0", "powerstep shared 0"]),
					"the records of the attempt, %s" % note)
			check(racer.flow.meter > 0, "the dodge is paid: %d FLOW, %s" % [racer.flow.meter, note])
			check_eq(racer.flow.powerstep.charge, 1, "one qualified transition, %s" % note)


## The fixture course with a full blocker and an overhead sign on the main route and one
## opportunity for each.
func course_with_opportunities() -> RaceCourse:
	var course: RaceCourse = Routes.build()
	course.row_s = PackedFloat64Array([BLOCKER_S, SIGN_S, Routes.MAIN_GAP_S])
	course.row_cells = PackedStringArray(["..B..", "...O.", "..G.."])
	var dodge: SkillOpportunity = SkillOpportunity.new()
	dodge.id = DODGE_ID
	dodge.action = SkillOpportunity.Action.DODGE
	dodge.approach_s = DODGE_APPROACH_S
	dodge.clearance_s = DODGE_CLEARANCE_S
	dodge.lanes = PackedInt32Array([BLOCKER_LANE])
	dodge.target_lanes = PackedInt32Array([BLOCKER_LANE - 1, BLOCKER_LANE + 1])
	dodge.proxy_ids = PackedInt32Array([course.proxy_id(0, BLOCKER_LANE)])
	dodge.group_id = DODGE_ID
	var slide: SkillOpportunity = SkillOpportunity.new()
	slide.id = SLIDE_ID
	slide.action = SkillOpportunity.Action.SLIDE
	slide.approach_s = SLIDE_APPROACH_S
	slide.clearance_s = SLIDE_CLEARANCE_S
	slide.lanes = PackedInt32Array([SIGN_LANE])
	slide.proxy_ids = PackedInt32Array([course.proxy_id(1, SIGN_LANE)])
	slide.group_id = SLIDE_ID
	var opportunity_set: SkillOpportunitySet = SkillOpportunitySet.new()
	opportunity_set.course_id = course.course_id
	var opportunities: Array[SkillOpportunity] = [dodge, slide]
	opportunity_set.opportunities = opportunities
	course.opportunity_set = opportunity_set
	return course


## A race of slot 0 on `course` after its countdown and its first racing tick, or null; with
## `lane_change_seconds` above 0 a lane change takes that long.
func race_on(course: RaceCourse, rate: int, speed: float,
		lane_change_seconds: float) -> RaceSimulation:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]), speed)
	race_setup.course = course
	if lane_change_seconds > 0.0:
		race_setup.movement.lane_change_seconds = lane_change_seconds
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if simulation == null:
		fail("problems of the set-up: %s" % race_setup.problems())
		return null
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	return simulation


## Writes the racer of slot 0 on to a route (`Routes.place`).
func put(simulation: RaceSimulation, route: int, s: float, lane: int, speed: float,
		stage: int) -> void:
	var state: RaceState = Kit.read_state(simulation)
	Routes.place(state.racers[0], route, s, lane, speed, stage)
	if Kit.write_state(simulation, state) != OK:
		fail("the state of route %d at %s m is not taken" % [route, s])


## One tick with E held and the given bits pressed.
func step_held(simulation: RaceSimulation, pressed: int) -> Array[RaceEvent]:
	var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), pressed, E)]
	return simulation.step(inputs)


## The records of the skill log that name an opportunity of this suite, in their order.
func records_of(simulation: RaceSimulation) -> Array[SkillLogEntry]:
	var found: Array[SkillLogEntry] = []
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.opportunity_id == DODGE_ID or entry.opportunity_id == SLIDE_ID:
			found.append(entry)
	return found


## The reasons of the records of one outcome, in their order.
func reasons_of(simulation: RaceSimulation, outcome: StringName) -> PackedStringArray:
	var reasons: PackedStringArray = PackedStringArray()
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.outcome == outcome:
			reasons.append(String(entry.reason))
	return reasons
