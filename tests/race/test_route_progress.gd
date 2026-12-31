extends "res://tests/harness/suite.gd"
## Progress across the routes of the fixture course of tests/race/route_kit.gd (task
## 03-route-graph; docs/plans/PHASE_03.md section 4.2 rows C1, C2, C4, C5 and C7; TD-005 and
## TD-057), at 60 and 120 ticks per second and at 12 and 18 m/s: the mapped progress rises along
## every route and is shared at forks, merges and gates; a race of four racers over every route is
## judged tick by tick by tests/race/route_tour.gd (the stage of an observer that knows the gates,
## the progress across every route change, the falls, the ranking); a gate counts only for a racer
## of its stage on its route; a fall never puts a racer beyond the gate of its stage; the finish
## gate spans the branch that reaches it; two racers that reach a merge in one tick rank by their
## progress.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")
const Tour := preload("res://tests/race/route_tour.gd")

## Metres between two samples of the mapped progress along a route.
const SAMPLE_M: float = 0.25
## A racer half a step before a position that is a gate of some route: its route, the position,
## its stage, and the events of the tick that moves it over the position.
const GATE_ROUTES: PackedInt32Array = [1, 2, 2, 3, 3, 0, 0, 0, 3]
const GATE_S: PackedFloat64Array = [42.0, 26.0, 26.0, 18.0, 18.0, 42.0, 26.0, 18.0, 18.0]
const GATE_STAGES: PackedInt32Array = [0, 1, 0, 1, 0, 0, 1, 2, 2]
const GATE_EVENTS: PackedStringArray = [
	"checkpoint_passed", "checkpoint_passed", "", "", "", "", "", "", "finished race_ended",
]
## Two racers before the merge of route 1, in steps of a tick: the one on route 1 before its
## end, the one on the main route before the joining point. In the third case the racer on the
## main route passes the other inside the tick: a metre of route 1 is worth 0.75 m there.
const MERGE_BRANCH_STEPS: PackedFloat64Array = [0.5, 0.2, 0.9]
const MERGE_MAIN_STEPS: PackedFloat64Array = [0.25, 0.4, 0.7]
## A place of route 2 beyond its gate, before its gap.
const BEFORE_GAP_2_S: float = 33.0

## The tours of this suite, one per tick rate and speed, each run once (docs/TESTING_GUIDE.md
## section 3: a fixture that several tests only read).
static var _tours: Dictionary[String, Tour] = {}


## Four races of four racers over the whole fixture.
func get_timeout_msec() -> int:
	return 20000


func test_the_mapped_progress_rises_along_every_route_and_is_shared_at_its_anchors() -> void:
	var course: RaceCourse = Routes.build()
	var graph: RouteGraph = RouteGraph.new(course)
	var tracker: RaceProgressTracker = RaceProgressTracker.new(course)
	for route: int in Routes.ROUTE_COUNT:
		var off_the_tables: int = 0
		var not_rising: int = 0
		var previous: float = -INF
		var s: float = 0.0
		while s <= Routes.LENGTHS[route]:
			var progress: float = graph.mapped_progress(route, s)
			if (absf(progress - Routes.reference_progress(route, s)) > Routes.TOLERANCE
					or tracker.mapped_progress(route, s) != progress):
				off_the_tables += 1
			if progress <= previous:
				not_rising += 1
			previous = progress
			s += SAMPLE_M
		check_eq(off_the_tables, 0, "samples of route %d off the tables of the kit" % route)
		check_eq(not_rising, 0, "samples of route %d at which the progress does not rise" % route)
		for stage: int in Routes.STAGES:
			var gate: float = Routes.gate_on(route, stage)
			if gate != Routes.NO_GATE:
				check_eq(graph.mapped_progress(route, gate), Routes.gate_on(0, stage),
						"gate %d of route %d has the progress of the gate" % [stage, route])
	for index: int in Routes.CONNECTOR_COUNT:
		var from_route: int = Routes.CONNECTOR_FROM_ROUTE[index]
		var to_route: int = Routes.CONNECTOR_TO_ROUTE[index]
		check_near(graph.mapped_progress(from_route, Routes.CONNECTOR_FROM_S[index]),
				graph.mapped_progress(to_route, Routes.CONNECTOR_TO_S[index]), Routes.TOLERANCE,
				"one progress on both sides of connector %d" % index)
		# C2: both sides of a connector lie in one stage.
		check_eq(graph.stage_at(from_route, Routes.CONNECTOR_FROM_S[index]),
				graph.stage_at(to_route, Routes.CONNECTOR_TO_S[index]),
				"one stage on both sides of connector %d" % index)
		check_eq(graph.stage_at(to_route, Routes.CONNECTOR_TO_S[index]),
				Routes.reference_stage(to_route, Routes.CONNECTOR_TO_S[index]),
				"the stage by the tables at connector %d" % index)


func test_a_race_over_every_route_passes_every_gate_in_order_on_the_route_of_the_racer() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var tour: Tour = tour_of(rate, speed)
			if not check(tour.is_set_up and tour.ended, "the race ran to its end, %s" % note):
				continue
			report(tour.stage_mismatches, "ticks whose stage is not the one of the gates", note)
			# Slot 0 finishes on the main route, the others on route 3.
			check_eq(tour.finish_routes, PackedInt32Array([0, 3, 3, 3]),
					"the route on which each slot crossed the finish gate, %s" % note)
			for slot: int in Tour.SLOTS:
				var passed: PackedFloat64Array = PackedFloat64Array()
				var finishes: int = 0
				for event: RaceEvent in tour.events:
					if event.actor_slot != slot:
						continue
					if event.type == RaceEvents.CHECKPOINT_PASSED:
						check_eq(finishes, 0, "no checkpoint after the finish, %s" % note)
						passed.append(event.magnitude)
					elif event.type == RaceEvents.FINISHED:
						finishes += 1
				check_eq(passed, PackedFloat64Array([1.0, 2.0]),
						"checkpoints of slot %d in order, %s" % [slot, note])
				check_eq(finishes, 1, "one finish of slot %d, %s" % [slot, note])


func test_the_progress_of_a_race_is_continuous_across_every_route_change() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var tour: Tour = tour_of(rate, speed)
			if not check(tour.is_set_up and tour.ended, "the race ran to its end, %s" % note):
				continue
			report(tour.progress_violations, "ticks whose progress fell or jumped", note)
			report(tour.connector_violations, "route changes that changed a stage", note)
			report(tour.ranking_mismatches, "ticks whose ranking is not the one of TD-005", note)
			# Slot 1 and slot 3: fork, drop, fork. Slot 2: fork, merge, fork, drop, fork.
			check_eq(tour.changes.size(), 11, "route changes of the race, %s" % note)
			var taken: Dictionary[int, int] = {}
			var largest: float = 0.0
			for change: Dictionary in tour.changes:
				var connector: int = change["connector"]
				var gained: float = change["gained"]
				taken[connector] = int(taken.get(connector, 0)) + 1
				largest = maxf(largest, gained)
			check_eq(taken, {0: 1, 1: 1, 2: 3, 3: 3, 4: 3} as Dictionary[int, int],
					"how often each connector was taken, %s" % note)
			check(largest <= Routes.MAX_SLOPE * speed / float(rate) + Routes.TOLERANCE,
					"the largest progress of a route change, %s m, is at most one step, %s"
					% [largest, note])
			# The order had something to follow: the race shows four rankings at each rate and
			# speed (first measured run of the suite); three are asked for.
			check(tour.rankings.size() >= 3, "different rankings in the race: %d, %s"
					% [tour.rankings.size(), note])


func test_a_fall_in_a_race_puts_the_racer_back_on_its_route_behind_its_progress() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var tour: Tour = tour_of(rate, speed)
			if not check(tour.is_set_up and tour.ended, "the race ran to its end, %s" % note):
				continue
			report(tour.recovery_violations, "falls that broke a rule of C4", note)
			# Slot 2 falls into the gap of route 1, slot 3 into the gap of route 2.
			if not check_eq(tour.falls.size(), 2, "falls of the race, %s" % note):
				continue
			var anchors: Dictionary[int, float] = {}
			for fall: Dictionary in tour.falls:
				var route: int = fall["route"]
				var to_s: float = fall["to_s"]
				anchors[route] = to_s
			check_eq(anchors, {1: Routes.ANCHOR_1_S, 2: Routes.ANCHOR_2_LATE_S}
					as Dictionary[int, float], "the anchor of each fall by its route, %s" % note)
			check_eq(Kit.events_of(tour.events, RaceEvents.HIT).size(), 1,
					"the hit of slot 2 on the low barricade of route 1, %s" % note)


func test_a_gate_counts_only_for_a_racer_of_its_stage_on_its_route() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var simulation: RaceSimulation = Routes.make_race(rate, speed, PackedInt32Array([0]))
			if not check_not_null(simulation, "the race is set up"):
				continue
			var start: PackedByteArray = simulation.snapshot()
			var step: float = speed / float(rate)
			for index: int in GATE_ROUTES.size():
				var route: int = GATE_ROUTES[index]
				var stage: int = GATE_STAGES[index]
				var note: String = ("stage %d over %s m of route %d, %d ticks/s, %s m/s"
						% [stage, GATE_S[index], route, rate, speed])
				simulation.restore(start)
				var state: RaceState = Kit.read_state(simulation)
				Routes.place(state.racers[0], route, GATE_S[index] - 0.5 * step, 0, speed, stage)
				check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
				var tick: int = simulation.get_tick()
				var types: PackedStringArray = PackedStringArray()
				for event: RaceEvent in Kit.step_idle(simulation, 1):
					types.append(String(event.type))
				var racer: RacerState = Routes.racer_of(simulation, 0)
				check_eq(" ".join(types), GATE_EVENTS[index], "events of the tick, %s" % note)
				check_near(racer.motion.s, GATE_S[index] + 0.5 * step, Routes.TOLERANCE,
						"the racer is over the position, %s" % note)
				if GATE_EVENTS[index] == "":
					check_eq(racer.stage_index, stage, "the stage stays, %s" % note)
					check_eq(racer.checkpoints_passed, stage, "the checkpoints stay, %s" % note)
					check(not racer.finished, "not finished, %s" % note)
				elif GATE_EVENTS[index] == "checkpoint_passed":
					check_eq(racer.stage_index, stage + 1, "the next stage, %s" % note)
					check_eq(racer.checkpoints_passed, stage + 1, "one more checkpoint, %s" % note)
					check_eq(racer.stage_entry_tick, tick, "entered in this tick, %s" % note)
				else:
					check(racer.finished, "finished, %s" % note)
					check_eq(racer.finish_tick, tick, "finish tick, %s" % note)
					check_near(racer.finish_fraction, 0.5, 0.000001,
							"after half the tick, %s" % note)
					check_eq(racer.stage_progress, 1.0, "the whole stage, %s" % note)


func test_a_fall_on_a_branch_never_puts_a_racer_beyond_the_gate_of_its_stage() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed, PackedInt32Array([0]))
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var start: PackedByteArray = simulation.snapshot()
			# Beyond gate 1 of route 2 (26 m) without having crossed it, in stage 1: the anchor
			# at 32 m lies beyond the gate of that stage, so the fall leads to the one at 6 m.
			# A racer that crossed the gate, in stage 2, is put at 32 m.
			for stage: int in [1, 2]:
				simulation.restore(start)
				var state: RaceState = Kit.read_state(simulation)
				Routes.place(state.racers[0], 2, BEFORE_GAP_2_S, 0, speed, stage)
				check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
				var events: Array[RaceEvent] = []
				while events.is_empty() and simulation.get_tick() < 2 * rate:
					events = Kit.step_idle(simulation, 1)
				var racer: RacerState = Routes.racer_of(simulation, 0)
				if check_eq(events.size(), 1, "one event of stage %d, %s" % [stage, note]):
					check_eq(events[0].type, RaceEvents.FELL, "a fall, %s" % note)
				check_eq(racer.motion.route_id, 2, "on route 2, %s" % note)
				check_eq(racer.motion.s, Routes.ANCHOR_2_EARLY_S if stage == 1
						else Routes.ANCHOR_2_LATE_S, "the anchor of stage %d, %s" % [stage, note])
				check_eq(racer.stage_index, stage, "the stage stays, %s" % note)
				check(racer.motion.s <= Routes.gate_on(2, 1) or stage == 2,
						"a racer of stage 1 lies at or behind its gate, %s" % note)
			# The racer of stage 1 then passes its gate, once.
			simulation.restore(start)
			var behind: RaceState = Kit.read_state(simulation)
			Routes.place(behind.racers[0], 2, BEFORE_GAP_2_S, 0, speed, 1)
			check_eq(Kit.write_state(simulation, behind), OK, "the state is taken, %s" % note)
			var types: PackedStringArray = PackedStringArray()
			var last: RacerState = Routes.racer_of(simulation, 0)
			while last.motion.route_id == 2 and simulation.get_tick() < 12 * rate:
				for event: RaceEvent in Kit.step_idle(simulation, 1):
					types.append(String(event.type))
				simulation.copy_racer_to(0, last)
			check_eq(types, PackedStringArray(["fell", "recovered", "checkpoint_passed"]),
					"events up to the drop, %s" % note)
			check_eq(last.stage_index, 2, "stage after the drop, %s" % note)


func test_the_finish_gate_spans_the_branch_that_reaches_it() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var simulation: RaceSimulation = Routes.make_race(rate, speed,
					PackedInt32Array([0, 1]))
			if not check_not_null(simulation, "the race is set up"):
				continue
			var start: PackedByteArray = simulation.snapshot()
			var step: float = speed / float(rate)
			# Slot 0 on route 3 and slot 1 on the main route cross the finish gate in one tick:
			# the smaller share of the tick finishes first, whatever the route.
			for branch_share: float in [0.25, 0.75]:
				var note: String = ("route 3 after %s of the tick, %d ticks/s, %s m/s"
						% [branch_share, rate, speed])
				simulation.restore(start)
				var state: RaceState = Kit.read_state(simulation)
				Routes.place(state.racers[0], 3, Routes.gate_on(3, 2) - branch_share * step, 0,
						speed, 2)
				Routes.place(state.racers[1], 0, Routes.FINISH_S - (1.0 - branch_share) * step, 3,
						speed, 2)
				check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
				var tick: int = simulation.get_tick()
				var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
				var finished: Array[RaceEvent] = Kit.events_of(events, RaceEvents.FINISHED)
				var first: int = 0 if branch_share < 0.5 else 1
				if check_eq(finished.size(), 2, "both finish in the tick, %s" % note):
					check_eq(finished[0].actor_slot, first, "the first finisher, %s" % note)
					check_eq(finished[0].place_after, 1, "its place, %s" % note)
					check_eq(finished[1].place_after, 2, "the place of the other, %s" % note)
				state = Kit.read_state(simulation)
				check_eq(state.ranking, PackedInt32Array([first, 1 - first]), "ranking, %s" % note)
				check_eq(state.racers[0].finish_tick, tick, "finish tick on route 3, %s" % note)
				check_near(state.racers[0].finish_fraction, branch_share, 0.000001,
						"share of the tick on route 3, %s" % note)
				check_near(state.racers[1].finish_fraction, 1.0 - branch_share, 0.000001,
						"share of the tick on the main route, %s" % note)
				check_eq(state.racers[0].motion.route_id, 3, "finished on route 3, %s" % note)


func test_two_racers_that_reach_a_merge_in_one_tick_rank_by_their_progress() -> void:
	var end_s: float = Routes.CONNECTOR_FROM_S[Routes.MERGE_1]
	var joining_s: float = Routes.CONNECTOR_TO_S[Routes.MERGE_1]
	# Progress per metre of the last piece of route 1.
	var worth: float = Routes.reference_slope(1, end_s - 0.5)
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var simulation: RaceSimulation = Routes.make_race(rate, speed,
					PackedInt32Array([0, 1]))
			if not check_not_null(simulation, "the race is set up"):
				continue
			var start: PackedByteArray = simulation.snapshot()
			var step: float = speed / float(rate)
			for index: int in MERGE_BRANCH_STEPS.size():
				for branch_slot: int in 2:
					var note: String = "case %d, slot %d on route 1, %d ticks/s, %s m/s" % [
							index, branch_slot, rate, speed]
					var before_end: float = MERGE_BRANCH_STEPS[index] * step
					var before_point: float = MERGE_MAIN_STEPS[index] * step
					simulation.restore(start)
					var state: RaceState = Kit.read_state(simulation)
					Routes.place(state.racers[branch_slot], 1, end_s - before_end, 0, speed, 1)
					Routes.place(state.racers[1 - branch_slot], 0, joining_s - before_point, 2,
							speed, 1)
					var ahead_before: int = Routes.expected_ranking(state)[0]
					check_eq(Kit.write_state(simulation, state), OK,
							"the state is taken, %s" % note)
					var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
					state = Kit.read_state(simulation)
					var branch: RacerState = state.racers[branch_slot]
					var main: RacerState = state.racers[1 - branch_slot]
					check_eq(events.size(), 0, "no event, %s" % note)
					check_eq(branch.motion.route_id, 0, "the racer of route 1 merged, %s" % note)
					# Each progress rose by the progress of its movement, and by no more.
					check_near(branch.mapped_progress - (joining_s - worth * before_end),
							worth * before_end + (step - before_end), Routes.TOLERANCE,
							"progress of the tick across the merge, %s" % note)
					check_near(main.mapped_progress - (joining_s - before_point), step,
							Routes.TOLERANCE, "progress of the tick on the main route, %s" % note)
					# The order after the tick is the order of TD-005 by the tables.
					check_eq(state.ranking, Routes.expected_ranking(state), "ranking, %s" % note)
					var branch_leads: bool = MERGE_BRANCH_STEPS[index] < MERGE_MAIN_STEPS[index]
					check_eq(state.ranking[0], branch_slot if branch_leads else 1 - branch_slot,
							"the racer that is further along leads, %s" % note)
					# Only in the third case the lead changes: by the movement of that tick.
					check_eq(ahead_before != state.ranking[0], index == 2,
							"the lead changed inside the tick, %s" % note)


## The tour of one tick rate and speed. At the first use of any of them the tours of every rate
## and speed are set up here and their races stepped side by side (`Kit.run_side_by_side`; task
## 03-traversal-validation: the time of the default run): a tour keeps its whole state in its
## own objects, so each race is the one that it is alone, and the tests judge them after that.
func tour_of(rate: int, speed: float) -> Tour:
	if _tours.is_empty():
		var tours: Array[Tour] = []
		for each_rate: int in Kit.RATES:
			for each_speed: float in Routes.SPEEDS:
				var tour: Tour = Tour.new(each_rate, each_speed)
				tour.prepare()
				tours.append(tour)
		Kit.run_side_by_side(func(index: int) -> void: tours[index].step_to_end(), tours.size())
		for tour: Tour in tours:
			_tours["%d/%s" % [tour.rate, tour.speed]] = tour
	return _tours["%d/%s" % [rate, speed]]


## Fails for the first three findings of a list and checks that it is empty.
func report(findings: PackedStringArray, what: String, note: String) -> void:
	for finding: String in findings.slice(0, 3):
		fail("%s, %s" % [finding, note])
	check_eq(findings.size(), 0, "%s, %s" % [what, note])
