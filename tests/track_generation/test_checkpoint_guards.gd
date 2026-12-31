extends "res://tests/harness/suite.gd"
## Rules C1 to C7 of docs/plans/PHASE_03.md section 4.2 (gate criterion G2; task
## 03-traversal-validation) on the Phase 03 course and on each template alone, at 60 and 120 ticks
## per second and at 12 and 18 m/s: the placed windows of tests/track_generation/gate_windows.gd
## (every gate of every route, the same gate one stage behind, a gate of another route, every
## connector and the lanes beside each fork, two racers into every merge and drop in one tick, a hit
## on every route, a fall into every gap, every rail: a gate under it, its end, the jump on to it, a
## hop, every transfer) with the gate judge of tests/track_generation/gate_judge.gd watching every
## racer in every tick, and a small seeded sample of random inputs (C6; the 2,000 sequences per rate
## over whole races are the tool tests/track_generation/traversal_guards.gd). The 36 races run side
## by side, each set up on the main thread and judged here when all are done.

const Traversal := preload("res://tests/track_generation/traversal_kit.gd")
const Judge := preload("res://tests/track_generation/gate_judge.gd")
const Windows := preload("res://tests/track_generation/gate_windows.gd")
const Kit := preload("res://tests/race/race_kit.gd")

## Random placements of the C6 sample per configuration (one window of four racers).
const RANDOM_PER_CONFIG: int = 4
const RANDOM_SEED: int = 20261231

static var _runs: Dictionary[String, Dictionary] = {}


func get_timeout_msec() -> int:
	return 30000


## Every configuration's judge, placements and refusals, by `Traversal.config_key`, run once.
static func runs() -> Dictionary[String, Dictionary]:
	if not _runs.is_empty():
		return _runs
	var all_rules: Dictionary[String, TraversalRules] = Traversal.ruled()
	var keys: PackedStringArray = PackedStringArray()
	var jobs: Array[Dictionary] = []
	var seed_value: int = RANDOM_SEED
	for name: String in Traversal.course_names():
		var course: RaceCourse = Traversal.course_of(name)
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				var key: String = Traversal.config_key(name, rate, speed)
				var simulation: RaceSimulation = Traversal.replay_race(course, rate, speed)
				seed_value += 1
				keys.append(key)
				jobs.append({"course": course, "simulation": simulation, "seed": seed_value,
						"entries": Traversal.rail_entries(all_rules[key])})
	Kit.run_side_by_side(func(index: int) -> void:
			var job: Dictionary = jobs[index]
			var simulation: RaceSimulation = job["simulation"]
			if simulation == null:
				return
			var judge: Judge = Judge.new(job["course"], simulation.get_params())
			var placements: Array[Windows.Placement] = Windows.placements_of(job["course"], judge,
					simulation.get_params(), job["entries"], RANDOM_PER_CONFIG, job["seed"])
			job["refused"] = Windows.run(simulation, judge, placements)
			job["judge"] = judge
			job["placements"] = placements, jobs.size())
	for index: int in keys.size():
		_runs[keys[index]] = jobs[index]
	return _runs


func test_every_gate_connector_rail_and_crash_is_judged_clean_on_every_configuration() -> void:
	var all: Dictionary[String, Dictionary] = runs()
	check_eq(all.size(), 36, "configurations")
	for key: String in all:
		var job: Dictionary = all[key]
		if not check(job.has("judge"), "the race of %s is set up" % key):
			continue
		var judge: Judge = job["judge"]
		check_eq(judge.problems, PackedStringArray(), "the judge reads the course of %s" % key)
		check_eq(job["refused"], PackedStringArray(), "placements refused by the race, %s" % key)
		for violation: String in judge.violations:
			fail("%s: %s" % [key, violation])
		check_eq(judge.violation_count, 0, "violations of C1 to C5 and C7, %s" % key)
		check(judge.counts.get("rankings", 0) > 0, "ticks judged, %s" % key)


func test_every_gate_and_connector_of_every_route_is_crossed_in_its_stage() -> void:
	for key: String in runs():
		var job: Dictionary = runs()[key]
		if not job.has("judge"):
			continue
		var judge: Judge = job["judge"]
		var course: RaceCourse = job["course"]
		for route: int in judge.route_count():
			for stage: int in judge.stage_count():
				if judge.gate_on(route, stage) != Judge.NO_GATE:
					check(judge.counts.get("gate %d %d" % [route, stage], 0) > 0,
							"the gate of stage %d on route %d is crossed, %s" % [stage, route, key])
		for index: int in course.connectors.size():
			check(judge.counts.get("change %d" % index, 0) > 0,
					"connector %d is taken, %s" % [index, key])
		var ties: int = 0
		for placement: Windows.Placement in job["placements"]:
			var note: String = "%s, %s" % [placement.name, key]
			match placement.kind:
				"gate":
					check(placement.finished or placement.checkpoints_at_end == placement.stage + 1,
							"%s: the racer passed it" % note)
				"later_gate", "other_gate":
					check(not placement.finished
							and placement.checkpoints_at_end == placement.stage,
							"%s: the gate changed nothing" % note)
				"outside_fork":
					check_eq(placement.max_s.keys(), [placement.route], "%s: stays on its route"
							% note)
				"merge_tie":
					ties += 1
		check(judge.counts.get("merge_ties", 0) >= ties / 2,
				"merges reached by two racers in one tick: %d of %d, %s"
				% [judge.counts.get("merge_ties", 0), ties / 2, key])


func test_every_hit_fall_and_rail_move_happens_and_keeps_stage_and_keys() -> void:
	for key: String in runs():
		var job: Dictionary = runs()[key]
		if not job.has("judge"):
			continue
		var judge: Judge = job["judge"]
		var course: RaceCourse = job["course"]
		var kinds: Dictionary[String, int] = {}
		var rail_gates: int = 0
		for placement: Windows.Placement in job["placements"]:
			kinds[placement.kind] = kinds.get(placement.kind, 0) + 1
			var note: String = "%s, %s" % [placement.name, key]
			match placement.kind:
				"hit":
					check(placement.saw(RaceEvents.HIT), "%s: hit" % note)
				"fall":
					check(placement.saw(RaceEvents.FELL), "%s: fall" % note)
				"rail_entry":
					check(placement.saw(RaceEvents.GRIND_STARTED), "%s: on the rail" % note)
				"transfer":
					check(placement.saw(RaceEvents.TRANSFER_STARTED), "%s: started" % note)
				"hop":
					check(placement.grind_tags.get(&"hop", 0) > 0, "%s: hopped off" % note)
				"rail_exit":
					check(placement.grind_tags.get(&"completed", 0) > 0, "%s: completed" % note)
				"rail_gate":
					rail_gates += 1
		check(judge.counts.get("grind_gates", 0) >= rail_gates,
				"gates crossed on a rail: %d of %d, %s" % [judge.counts.get("grind_gates", 0),
				rail_gates, key])
		var gaps: int = 0
		for proxy: CollisionProxy in course.build_proxies():
			gaps += 1 if proxy.is_gap() else 0
		check_eq(kinds.get("fall", 0), gaps, "a fall into every gap, %s" % key)
		check(kinds.get("hit", 0) > 0, "hits placed, %s" % key)
		check_eq(kinds.get("rail_entry", 0), course.rails.size(), "rail entries, %s" % key)
		check_eq(kinds.get("transfer", 0), course.rail_transfers.size(), "transfers, %s" % key)


func test_the_finish_gate_spans_every_route_that_reaches_it() -> void:
	for key: String in runs():
		var job: Dictionary = runs()[key]
		if not job.has("judge"):
			continue
		var judge: Judge = job["judge"]
		var course: RaceCourse = job["course"]
		var finish: int = judge.stage_count() - 1
		for route: int in range(1, judge.route_count()):
			var length: float = course.routes[route - 1].length_m
			var reaches: bool = (judge.progress_of(route, 0.0) < course.finish_s
					and judge.progress_of(route, length) > course.finish_s)
			check(not reaches or judge.gate_on(route, finish) != Judge.NO_GATE,
					"route %d, which reaches the finish, has the finish gate, %s" % [route, key])


func test_a_seeded_sample_of_random_inputs_keeps_the_flow_bound_and_every_checkpoint() -> void:
	var sequences: int = 0
	for key: String in runs():
		var job: Dictionary = runs()[key]
		if not job.has("judge"):
			continue
		var course: RaceCourse = job["course"]
		var simulation: RaceSimulation = job["simulation"]
		var cap: int = simulation.get_flow_config().draft_encounter_cap_flow
		for placement: Windows.Placement in job["placements"]:
			if placement.kind != "random":
				continue
			sequences += 1
			var bound: int = Windows.flow_bound(course, placement.max_s, placement.draft_starts,
					cap, simulation.get_params().speed_cap)
			check(placement.flow_granted <= bound, "%s: FLOW %d, bound %d, %s"
					% [placement.name, placement.flow_granted, bound, key])
			check(not placement.finished
					or placement.checkpoints_at_end == course.checkpoints.size(),
					"%s finishes only with every checkpoint, %s" % [placement.name, key])
	check_eq(sequences, 36 * RANDOM_PER_CONFIG, "random sequences of the sample")
