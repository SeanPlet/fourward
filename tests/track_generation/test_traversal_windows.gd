extends "res://tests/harness/suite.gd"
## Rule I3 of docs/plans/PHASE_03.md section 4.3 for the perfect windows (task
## 03-traversal-validation): on the Phase 03 course and on each template alone, at 60 and 120 ticks
## per second and at 12 and 18 m/s, every opportunity of a perfect dodge or slide, from each lane
## of its hazard (a dodge into each target lane beside it), has the window of the validator
## (`SkillActionValidator.window_ticks()`, its data value rounded to ticks and at least one) that
## closes at the last safe initiation of the formula of tests/flow/perfect_kit.gd, opens after its
## approach trigger and where the reachable set of the checker of the same configuration is free
## (`TraversalChecker.free_from`), and the movement clears the hazard from the first and the last
## tick of the window and hits it one tick later. On the course, at each rate and speed, a race
## pays a dodge and a slide started on the first and on the last tick of their window, pays nothing
## for one started a tick before it (safe, `outside_window`), and hits on one started a tick after
## it. The route transitions: on the course and on each template alone with a technical connector,
## at each rate and speed, from each lane of the fork, a race pays a jump that takes off on the
## first tick of the window and on its last (the tick of the crossing, docs/FLOW_SYSTEM.md section
## 20.6), pays nothing for one a tick before it (`outside_window`) or for a crossing on the ground
## (`not_airborne`), and each lands on the branch without a hit. The windows of tricks, landings,
## rail entries and transfers: tests/track_generation/test_traversal_rules.gd,
## tests/track_generation/test_checkpoint_guards.gd and the tool
## tests/track_generation/traversal_guards.gd.

const Traversal := preload("res://tests/track_generation/traversal_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")

const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## 01 "Perfect actions": the base FLOW of a perfect dodge and of a perfect slide.
const PERFECT_FLOW: int = 15
## 01 "Perfect actions": the base FLOW of a perfect route transition (`FlowConfig`).
const TRANSITION_FLOW: int = 20
## The take-offs of a route transition and what each is paid: one tick before the window, its
## first tick, its last tick (the tick of the crossing), and no jump at all.
const TRANSITION_CASES: Dictionary = {
	"early": SkillActionValidator.REASON_OUTSIDE_WINDOW,
	"first": SkillActionValidator.REASON_GRANTED,
	"last": SkillActionValidator.REASON_GRANTED,
	"ground": SkillActionValidator.REASON_NOT_AIRBORNE,
}


func get_timeout_msec() -> int:
	return 30000


func test_every_perfect_window_opens_in_the_reachable_set_and_its_edges_clear() -> void:
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	var jobs: Array[Dictionary] = []
	for name: String in Traversal.course_names():
		var course: RaceCourse = Traversal.course_of(name)
		for rate: int in Kit.RATES:
			var config: SimulationConfig = Kit.load_simulation(rate)
			var params: MovementParams = PerfectKit.params_of(rate)
			for speed: float in Traversal.SPEEDS:
				var key: String = Traversal.config_key(name, rate, speed)
				jobs.append({"key": key, "config": config, "params": params, "speed": speed,
						"checker": checked[key], "found": [],
						"validator": SkillActionValidator.new(course.opportunity_set,
						HazardField.new(course.build_proxies(), config), params,
						FlowKit.economy(rate), config, Kit.RACE_ID),
						"fields": _fields_of(course, config)})
	Kit.run_side_by_side(func(index: int) -> void:
			_check_windows(jobs[index]), jobs.size())
	var windows: int = 0
	var course_windows: int = 0
	for job: Dictionary in jobs:
		var key: String = job["key"]
		check(job["validator"].window_ticks() >= 1, "the window is at least a tick, %s" % key)
		for found: Dictionary in job["found"]:
			windows += 1
			course_windows += 1 if key.begins_with(Traversal.COURSE) else 0
			var note: String = "opportunity %d from lane %d to %d, %s" % [found["id"],
					found["lane"], found["target"], key]
			check_eq(found["last"], found["formula"],
					"the validator closes the window at the last safe initiation, %s" % note)
			check(int(found["first"]) >= 0, "the window (from tick %d) opens after the approach, %s"
					% [found["first"], note])
			check(float(found["open_s"]) >= float(found["free_s"]),
					"the window opens at %.3f m, the set is free from %.3f m (line %.3f m), %s"
					% [found["open_s"], found["free_s"], found["line_s"], note])
			check_eq(found["harmed"], [false, false, true],
					"harmed from the first and last tick of the window and one later, %s" % note)
	# The course: 12 slides and 21 dodges, each in four configurations, and the same again alone.
	check(course_windows >= 33 * 4, "windows of the course: %d" % course_windows)
	check(windows >= 2 * course_windows, "windows of the course and of the templates: %d" % windows)


func test_on_the_course_a_window_pays_inside_nothing_before_it_and_a_late_action_hits() -> void:
	var course: RaceCourse = Traversal.course_of(Traversal.COURSE)
	var chosen: Array[SkillOpportunity] = []
	for action: SkillOpportunity.Action in [SkillOpportunity.Action.DODGE,
			SkillOpportunity.Action.SLIDE]:
		for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
			if opportunity.action == action:
				chosen.append(opportunity)
				break
	if not check_eq(chosen.size(), 2, "a dodge and a slide of the course"):
		return
	var jobs: Array[Dictionary] = []
	for rate: int in Kit.RATES:
		for speed: float in Traversal.SPEEDS:
			for opportunity: SkillOpportunity in chosen:
				var simulation: RaceSimulation = PerfectKit.race(rate, speed, course)
				if not check_not_null(simulation, "the race at %d ticks/s" % rate):
					return
				jobs.append({"rate": rate, "speed": speed, "opportunity": opportunity,
						"simulation": simulation, "outcomes": [],
						"proxy": PerfectKit.proxy_of(course, opportunity.proxy_ids[0])})
	# Each job places its racer and plays its four starts; the checks come after.
	for job: Dictionary in jobs:
		_place_for_window(job, course)
	Kit.run_side_by_side(func(index: int) -> void:
			_play_starts(jobs[index]), jobs.size())
	for job: Dictionary in jobs:
		var opportunity: SkillOpportunity = job["opportunity"]
		var note: String = "opportunity %d at %s m/s and %d ticks/s" % [opportunity.id,
				job["speed"], job["rate"]]
		check_eq(job["placed_ok"], OK, "the racer is placed, %s" % note)
		var outcomes: Array = job["outcomes"]
		if not check_eq(outcomes.size(), 4, "four starts, %s" % note):
			continue
		for outcome: Dictionary in outcomes:
			var case: String = "start %d (window %d to %d), %s" % [outcome["start"],
					job["first"], job["last"], note]
			match String(outcome["case"]):
				"inside":
					check_eq(outcome["hits"], 0, "no hit, %s" % case)
					check_eq(outcome["reasons"], PackedStringArray([
							SkillActionValidator.REASON_GRANTED]), "granted, %s" % case)
					check_eq(outcome["perfect"], 1, "one perfect action, %s" % case)
					check_eq(outcome["meter"], PERFECT_FLOW, "15 FLOW, %s" % case)
				"early":
					check_eq(outcome["hits"], 0, "a safe action before the window, %s" % case)
					check_eq(outcome["reasons"], PackedStringArray([
							SkillActionValidator.REASON_OUTSIDE_WINDOW]), "outside, %s" % case)
					check_eq(outcome["perfect"], 0, "no perfect action, %s" % case)
					check_eq(outcome["meter"], 0, "no bonus, %s" % case)
				"late":
					check_eq(outcome["hits"], 1, "a late action collides, %s" % case)
					check_eq(outcome["perfect"], 0, "no perfect action, %s" % case)
					check_eq(outcome["meter"], 0, "no FLOW, %s" % case)


func test_every_route_transition_pays_inside_its_window_and_nothing_outside_it() -> void:
	var jobs: Array[Dictionary] = []
	for name: String in Traversal.course_names():
		var course: RaceCourse = Traversal.course_of(name)
		for connector: RouteConnector in course.connectors:
			if not connector.technical:
				continue
			for rate: int in Kit.RATES:
				for speed: float in Traversal.SPEEDS:
					var note: String = "transition %d, %s" % [connector.transition_id,
							Traversal.config_key(name, rate, speed)]
					var simulation: RaceSimulation = Rails.make_race(rate, speed, course)
					if (not check_not_null(simulation, "the race, %s" % note)
							or not check_eq(connector.from_route, 0, "from route 0, %s" % note)):
						return
					var params: MovementParams = simulation.get_params()
					var window: int = Kit.load_simulation(rate).seconds_to_ticks(
							connector.transition_window_seconds)
					var job: Dictionary = {"note": note, "simulation": simulation,
							"connector": connector, "window": window, "crossing": window + 1,
							"air": Rails.air_ticks(params, 0.0, params.jump_speed), "placed": {},
							"outcomes": []}
					for lane: int in connector.from_lanes:
						check_eq(_place_before_fork(job, course, lane, speed), OK,
								"the racer is placed in lane %d, %s" % [lane, note])
					jobs.append(job)
	# The course and U06 alone, in four configurations each.
	check_eq(jobs.size(), 2 * 4, "technical connectors checked")
	Kit.run_side_by_side(func(index: int) -> void:
			_take_off_around(jobs[index]), jobs.size())
	for job: Dictionary in jobs:
		var connector: RouteConnector = job["connector"]
		var outcomes: Array = job["outcomes"]
		check_eq(outcomes.size(), connector.from_lanes.size() * TRANSITION_CASES.size(),
				"every take-off played, %s" % job["note"])
		for outcome: Dictionary in outcomes:
			var case: String = "%s take-off from lane %d (window %d ticks), %s" % [outcome["case"],
					outcome["lane"], job["window"], job["note"]]
			check_eq(outcome["harm"], 0, "no hit and no fall, %s" % case)
			check(outcome["route"] == connector.to_route and bool(outcome["grounded"]),
					"it lands on the branch, %s" % case)
			var reason: StringName = TRANSITION_CASES[outcome["case"]]
			check_eq(outcome["reasons"], PackedStringArray([reason]),
					"the record of the transition, %s" % case)
			var paid: bool = reason == SkillActionValidator.REASON_GRANTED
			check_eq(outcome["meter"], TRANSITION_FLOW if paid else 0, "its FLOW, %s" % case)


## Puts the racer of a route-transition job in `lane` of the fork, `crossing` ticks and half a
## tick of travel before it, at `speed` and in the stage of that position, and keeps the snapshot
## by lane.
static func _place_before_fork(job: Dictionary, course: RaceCourse, lane: int,
		speed: float) -> Error:
	var simulation: RaceSimulation = job["simulation"]
	var connector: RouteConnector = job["connector"]
	var step: float = speed * simulation.get_params().tick_seconds
	var s0: float = connector.from_s - (float(job["crossing"]) + 0.5) * step
	var state: RaceState = Kit.read_state(simulation)
	var racer: RacerState = state.racers[0]
	racer.motion.reset_to_lane(lane, course.lane_center_on(connector.from_route, lane))
	racer.motion.route_id = connector.from_route
	racer.motion.s = s0
	racer.motion.forward_speed = speed
	racer.grind.clear()
	racer.launch.clear()
	var stage: int = 0
	for gate: float in course.checkpoints:
		if gate <= s0:
			stage += 1
	racer.stage_index = stage
	racer.checkpoints_passed = stage
	racer.stage_entry_tick = state.tick - 1
	racer.mapped_progress = s0
	var result: Error = Kit.write_state(simulation, state)
	(job["placed"] as Dictionary)[lane] = simulation.snapshot()
	return result


## Plays the take-offs of a route-transition job from each placed lane (`TRANSITION_CASES`), up to
## a few ticks after the latest landing. No check here: the outcomes are judged on the main thread.
static func _take_off_around(job: Dictionary) -> void:
	var simulation: RaceSimulation = job["simulation"]
	var connector: RouteConnector = job["connector"]
	var window: int = job["window"]
	var crossing: int = job["crossing"]
	var presses: Dictionary[String, int] = {"early": crossing - window,
			"first": crossing - window + 1, "last": crossing, "ground": -1}
	var count: int = crossing + int(job["air"]) + 3
	var placed: Dictionary = job["placed"]
	for lane: int in placed:
		for case: String in TRANSITION_CASES:
			if simulation.restore(placed[lane]) != OK:
				return
			var press: Dictionary = {}
			if presses[case] >= 0:
				press[presses[case]] = InputFrame.JUMP_CONTEXT
			var events: Array[RaceEvent] = PerfectKit.play(simulation, count, press)
			var reasons: PackedStringArray = PackedStringArray()
			for record: SkillLogEntry in Rails.records(simulation,
					SkillActionValidator.OUTCOME_ROUTE_TRANSITION, connector.transition_id):
				reasons.append(String(record.reason))
			var racer: RacerState = Rails.racer(simulation)
			(job["outcomes"] as Array).append({"case": case, "lane": lane, "reasons": reasons,
					"harm": Kit.events_of(events, RaceEvents.HIT).size()
					+ Kit.events_of(events, RaceEvents.FELL).size(),
					"route": racer.motion.route_id,
					"grounded": racer.motion.mode == MotionState.Mode.GROUNDED,
					"meter": racer.flow.meter})


## Per opportunity id, a field of its proxies alone and its first proxy (in the order of its ids).
static func _fields_of(course: RaceCourse, config: SimulationConfig) -> Dictionary:
	var fields: Dictionary = {}
	var proxies: Array[CollisionProxy] = course.build_proxies()
	if course.opportunity_set == null:
		return fields
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		var own: Array[CollisionProxy] = []
		for proxy_id: int in opportunity.proxy_ids:
			for proxy: CollisionProxy in proxies:
				if proxy.id == proxy_id:
					own.append(proxy)
		if not own.is_empty():
			fields[opportunity.id] = [HazardField.new(own, config), own[0]]
	return fields


## The windows of one configuration: for every opportunity and lane pair, the last safe initiation
## of the validator and of the formula, where the window opens and where the reachable set is free,
## and whether the movement is harmed from its first and last tick and one tick later.
static func _check_windows(job: Dictionary) -> void:
	var validator: SkillActionValidator = job["validator"]
	var params: MovementParams = job["params"]
	var config: SimulationConfig = job["config"]
	var checker: TraversalChecker = job["checker"]
	var speed: float = job["speed"]
	var window: int = validator.window_ticks()
	var step: float = speed * params.tick_seconds
	var reach: float = 0.5 * params.racer_length + params.speed_cap * params.tick_seconds
	for index: int in validator.opportunity_count():
		var opportunity: SkillOpportunity = validator.opportunity_at(index)
		if not (job["fields"] as Dictionary).has(opportunity.id):
			continue
		var field: HazardField = job["fields"][opportunity.id][0]
		var proxy: CollisionProxy = job["fields"][opportunity.id][1]
		var free_s: float = checker.free_from(opportunity.route_id,
				RaceCourse.reach_start(proxy) - reach)
		# Where the line of the last row before it lies: the free starts begin the lateral bound
		# beyond it.
		var line_s: float = (free_s - float(checker.lateral_bound_ticks())
				* checker.get_probe().travel())
		for pair: Vector2i in PerfectKit.lane_pairs(opportunity):
			var s0: float = opportunity.approach_s + PerfectKit.OFFSET * step
			var tick0: int = floori(s0 / step)
			var last: int = validator.last_safe_offset(opportunity.id, tick0, s0, speed, pair.x,
					pair.y, 100000)
			var first: int = last - window + 1
			var lead: int = maxi(0, first - 2)
			var harmed: Array = []
			for start: int in [first, last, last + 1]:
				var bits: int = PerfectKit.sweep(opportunity, field, params, s0 + step * lead,
						pair.x, speed, tick0 + lead, start - lead, pair.y)
				harmed.append((bits & HARM) != 0)
			(job["found"] as Array).append({"id": opportunity.id, "lane": pair.x,
					"target": pair.y, "last": last, "first": first, "harmed": harmed,
					"formula": PerfectKit.last_safe(proxy, params, config, opportunity.action, s0,
					step, tick0), "open_s": s0 + step * first, "free_s": free_s,
					"line_s": line_s})


## Puts the racer of a sample job where the last safe initiation lies the window and two ticks
## ahead (as tests/flow/test_perfect_windows.gd does on its fixture).
static func _place_for_window(job: Dictionary, course: RaceCourse) -> void:
	var rate: int = job["rate"]
	var speed: float = job["speed"]
	var opportunity: SkillOpportunity = job["opportunity"]
	var proxy: CollisionProxy = job["proxy"]
	var config: SimulationConfig = Kit.load_simulation(rate)
	var params: MovementParams = PerfectKit.params_of(rate)
	var window: int = config.seconds_to_ticks(PerfectKit.WINDOW_SECONDS)
	var step: float = speed * params.tick_seconds
	var half_length: float = 0.5 * params.racer_length
	var pair: Vector2i = PerfectKit.lane_pairs(opportunity)[0]
	var clear: float = (0.0 if opportunity.action == SkillOpportunity.Action.SLIDE
			else PerfectKit.lateral_clear_ticks(proxy, params))
	var tick0: int = PerfectKit.FIRST_TICK
	var s0: float = PerfectKit.start_for_entry(proxy, config, float(window + 2) + clear
			+ PerfectKit.OFFSET, step, tick0, half_length)
	var simulation: RaceSimulation = job["simulation"]
	job["placed_ok"] = PerfectKit.place(simulation, course, s0, pair.x, speed, tick0, 0)
	job["placed"] = simulation.snapshot()
	job["last"] = PerfectKit.last_safe(proxy, params, config, opportunity.action, s0, step, tick0)
	job["first"] = int(job["last"]) - window + 1
	job["clearance"] = PerfectKit.clearance_tick(opportunity.clearance_s, s0, step, half_length)
	job["press"] = PerfectKit.press_of(opportunity, pair.x, pair.y)


## Plays the four starts of a sample job: the first and the last tick of the window, one tick
## before and one after it. No check here: the outcomes are judged on the main thread.
static func _play_starts(job: Dictionary) -> void:
	var simulation: RaceSimulation = job["simulation"]
	var first: int = job["first"]
	var last: int = job["last"]
	var cases: Dictionary = {first: "inside", last: "inside", first - 1: "early", last + 1: "late"}
	for start: int in [first, last, first - 1, last + 1]:
		if simulation.restore(job["placed"]) != OK:
			return
		var events: Array[RaceEvent] = PerfectKit.play(simulation, int(job["clearance"]) + 3,
				{start: job["press"]})
		var reasons: PackedStringArray = PackedStringArray()
		for record: SkillLogEntry in PerfectKit.perfect_records(simulation):
			reasons.append(String(record.reason))
		var state: RaceState = RaceState.new()
		simulation.copy_state_to(state)
		(job["outcomes"] as Array).append({"start": start, "case": cases[start],
				"hits": Kit.events_of(events, RaceEvents.HIT).size(),
				"perfect": Kit.events_of(events, RaceEvents.PERFECT_ACTION).size(),
				"reasons": reasons, "meter": state.racers[0].flow.meter})
