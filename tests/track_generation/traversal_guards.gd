extends SceneTree
## The guard tool of gate criteria G2 and G3 (docs/plans/PHASE_03.md sections 4.2 and 4.3; task
## 03-traversal-validation; docs/TRACK_SEGMENT_GUIDE.md section 10; docs/TESTING_GUIDE.md):
##   tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=<file>
## On the Phase 03 course and on each template alone, at 60 and 120 ticks per second and at 12 and
## 18 m/s (36 configurations), it writes one JSON line per check to `--out`, then a summary line
## with the verdict:
## - `i1_i2_reachability`: the reachability checker (`TraversalChecker`): its problems (rules I1
##   and I2), its rows, start classes and safe paths, and that no path presses more than baseline
##   movement or two contradictory actions in one tick.
## - `i1_replay`: every safe path of the checker replayed in `RaceSimulation`
##   (tests/track_generation/traversal_kit.gd): no hit, no fall, and the end motion of the
##   checker, byte for byte.
## - `i3_i5_i6_rules`: `TraversalRules` (window widths, rail entries, transfers, rail exits,
##   clearances, technical connectors, anchors) and what its facts show.
## - `i4_preview`: the branch previews of rule I4 at 18 m/s, on the course and each template.
## - `c2_c5_course_data`: the validation of the course and of its route graph, the race set up on
##   it, and the gate judge's own reading of the data: every connector joins one stage, the
##   finish gate spans every route that reaches it.
## - `c1_c7_windows`: the placed windows of tests/track_generation/gate_windows.gd (every gate,
##   connector, merge, rail, hit and gap) with `RANDOM_WINDOWS_PER_CONFIG` random placements.
## - `c6_fuzz`: whole races of four racers from the start grid with seeded random inputs, E,
##   Shift and JUMP_CONTEXT included (tests/track_generation/gate_fuzz.gd), judged in every tick:
##   `--sequences` per tick rate on the course (half at each speed; default and gate 2,000) and
##   `--alone` per configuration of each template alone (default 64); every route of each course
##   must be taken, no run may finish without every checkpoint, and the FLOW of each run stays at
##   or below the bound of the distinct opportunities it reached. Fewer than 2,000 course
##   sequences per rate add a failing `c6_count` line.
## `--inject=gate_skip_connector` adds the course with the merge of the shortcut moved 10 m before
## the gate of its last checkpoint (its `c2_c5_course_data` line fails with the named reason);
## `--inject=impossible_row` adds S01 with its overhead row made of five blockers (its
## `i1_i2_reachability` lines fail with the I1 reason); both may be given, comma separated.
## `TRAVERSAL_GUARDS_FAIL` lines and `TRAVERSAL_GUARDS_SUMMARY` are printed. Exit code 0 only if
## every line passes, 1 if one fails, 2 for wrong arguments or a file that cannot be written.

const Traversal := preload("res://tests/track_generation/traversal_kit.gd")
const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Judge := preload("res://tests/track_generation/gate_judge.gd")
const Windows := preload("res://tests/track_generation/gate_windows.gd")
const GateFuzz := preload("res://tests/track_generation/gate_fuzz.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const PASS: String = "pass"
## Seeds of the tool; the default run uses 20261231.
const SEED: int = 20270103
## Rule C6: at least this many sequences per tick rate on the course.
const GATE_SEQUENCES_PER_RATE: int = 2000
const ALONE_SEQUENCES_PER_CONFIG: int = 64
const RANDOM_WINDOWS_PER_CONFIG: int = 32
## Races of one job of the fuzz: jobs run side by side, in waves of `WAVE_JOBS`, each job with a
## race of its own that is set up on the main thread before its wave and dropped after it.
const RACES_PER_JOB: int = 10
const WAVE_JOBS: int = 24
const INJECTIONS: PackedStringArray = ["gate_skip_connector", "impossible_row"]
## Metres before the gate of the last checkpoint at which the injected merge joins route 0.
const INJECTED_MERGE_BEFORE_M: float = 10.0
const IMPOSSIBLE_ROW: String = "BBBBB"
## Problems and failing runs that a line keeps as text.
const KEPT: int = 10
const BASELINE: int = (InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT | InputFrame.JUMP
		| InputFrame.SLIDE)

var _file: FileAccess = null
var _lines: int = 0
var _failed: int = 0
var _by_check: Dictionary = {}
var _failed_checks: Dictionary = {}


func _initialize() -> void:
	var out: String = ""
	var injections: PackedStringArray = PackedStringArray()
	var sequences: int = GATE_SEQUENCES_PER_RATE
	var alone: int = ALONE_SEQUENCES_PER_CONFIG
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			out = argument.trim_prefix("--out=")
		elif argument.begins_with("--inject="):
			for name: String in argument.trim_prefix("--inject=").split(",", false):
				if not INJECTIONS.has(name):
					_usage("unknown injection %s" % name)
					return
				injections.append(name)
		elif argument.begins_with("--sequences="):
			sequences = argument.trim_prefix("--sequences=").to_int()
		elif argument.begins_with("--alone="):
			alone = argument.trim_prefix("--alone=").to_int()
		else:
			_usage("unknown argument %s" % argument)
			return
	if out == "" or sequences < 0 or alone < 0:
		_usage("--out is required; --sequences and --alone take a count")
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	_file = FileAccess.open(out, FileAccess.WRITE)
	if _file == null:
		_usage("cannot write %s: %s" % [out, error_string(FileAccess.get_open_error())])
		return
	var started: int = Time.get_ticks_msec()
	var msec: Dictionary = {}
	var at: int = Time.get_ticks_msec()
	_reachability()
	msec["reachability"] = Time.get_ticks_msec() - at
	at = Time.get_ticks_msec()
	var replayed: Dictionary = _replays()
	msec["replay"] = Time.get_ticks_msec() - at
	at = Time.get_ticks_msec()
	_rules()
	_previews()
	_course_data()
	msec["rules_previews_data"] = Time.get_ticks_msec() - at
	at = Time.get_ticks_msec()
	var placed: int = _windows()
	msec["windows"] = Time.get_ticks_msec() - at
	at = Time.get_ticks_msec()
	var fuzzed: Dictionary = _fuzz(sequences, alone)
	msec["fuzz"] = Time.get_ticks_msec() - at
	for name: String in injections:
		_inject(name)
	var summary: Dictionary = {
		"summary": "traversal_guards", "lines": _lines, "passed": _lines - _failed,
		"failed": _failed, "by_check": _by_check, "failed_checks": _failed_checks,
		"configurations": Traversal.course_names().size() * Kit.RATES.size()
				* Traversal.SPEEDS.size(),
		"replayed_paths": replayed, "window_placements": placed,
		"c6_course_sequences_per_rate": fuzzed["course"],
		"c6_sequences_per_rate": fuzzed["all"], "c6_routes_taken": fuzzed["routes"],
		"inject": injections, "seed": SEED, "msec_by_part": msec,
		"msec": Time.get_ticks_msec() - started, "processors": OS.get_processor_count(),
		"verdict": PASS if _failed == 0 else "fail",
	}
	_file.store_line(JSON.stringify(summary))
	_file.close()
	print("TRAVERSAL_GUARDS_SUMMARY %s" % JSON.stringify(summary))
	quit(0 if _failed == 0 else 1)


func _usage(problem: String) -> void:
	print("TRAVERSAL_GUARDS_ERROR %s; usage: -- --out=<file> [--inject=%s] [--sequences=<n>]"
			% [problem, ",".join(INJECTIONS)] + " [--alone=<n>]")
	quit(2)


## Writes one line with the verdict of its problems; a failing one is also printed.
func _write(line: Dictionary, problems: PackedStringArray) -> void:
	_lines += 1
	var check: String = str(line.get("check", ""))
	_by_check[check] = int(_by_check.get(check, 0)) + 1
	line["problem_count"] = problems.size()
	line["problems"] = problems.slice(0, KEPT)
	line["verdict"] = PASS if problems.is_empty() else "fail: " + problems[0]
	var text: String = JSON.stringify(line)
	_file.store_line(text)
	if not problems.is_empty():
		_failed += 1
		_failed_checks[check] = int(_failed_checks.get(check, 0)) + 1
		print("TRAVERSAL_GUARDS_FAIL %s" % text)


static func _head(check: String, name: String, rate: int, speed: float) -> Dictionary:
	return {"check": check, "course": name, "rate": rate, "speed": speed}


## Rules I1 and I2: the checker of every configuration.
func _reachability() -> void:
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	for name: String in Traversal.course_names():
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				var checker: TraversalChecker = checked[Traversal.config_key(name, rate, speed)]
				_write_reachability(_head("i1_i2_reachability", name, rate, speed), checker)


func _write_reachability(line: Dictionary, checker: TraversalChecker) -> void:
	var problems: PackedStringArray = checker.problems.duplicate()
	var kinds: Dictionary = {}
	var other: int = 0
	var contradictory: int = 0
	var both_actions: int = InputFrame.JUMP | InputFrame.SLIDE
	var both_lanes: int = InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT
	for path: Dictionary in checker.paths:
		var kind: String = str(TraversalChecker.Start.keys()[int(path["start_kind"])])
		kinds[kind] = int(kinds.get(kind, 0)) + 1
		for bits: int in (path["presses"] as PackedInt32Array):
			other += 1 if (bits & ~BASELINE) != 0 else 0
			if (bits & both_actions) == both_actions or (bits & both_lanes) == both_lanes:
				contradictory += 1
	if checker.rows_checked <= 0:
		problems.append("no hazard row was checked")
	if checker.paths.size() != checker.classes_checked:
		problems.append("%d safe paths for %d start classes" % [checker.paths.size(),
				checker.classes_checked])
	if other > 0:
		problems.append("%d ticks of the safe paths press more than baseline movement" % other)
	if contradictory > 0:
		problems.append("%d ticks of the safe paths press two contradictory actions"
				% contradictory)
	line.merge({"rows": checker.rows_checked, "classes": checker.classes_checked,
			"paths": checker.paths.size(), "start_kinds": kinds, "steps": checker.steps(),
			"lateral_bound_ticks": checker.lateral_bound_ticks(),
			"vertical_bound_ticks": checker.vertical_bound_ticks(),
			"slide_bound_ticks": checker.slide_bound_ticks()})
	_write(line, problems)


## Rule I1: every safe path of every configuration replayed in a race, side by side. Returns the
## paths replayed, of the course and of all configurations.
func _replays() -> Dictionary:
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	var heads: Array[Dictionary] = []
	var races: Array[RaceSimulation] = []
	var paths: Array[Array] = []
	var failures: Array[Array] = []
	for name: String in Traversal.course_names():
		var course: RaceCourse = Traversal.course_of(name)
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				heads.append(_head("i1_replay", name, rate, speed))
				races.append(Traversal.replay_race(course, rate, speed))
				paths.append(checked[Traversal.config_key(name, rate, speed)].paths)
				failures.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			if races[index] == null:
				return
			var typed: Array[Dictionary] = []
			typed.assign(paths[index])
			failures[index].append_array(Traversal.replay_failures(races[index], typed)),
			races.size())
	var replayed: Dictionary = {"course": 0, "all": 0}
	for index: int in heads.size():
		var problems: PackedStringArray = PackedStringArray()
		if races[index] == null:
			problems.append("the race of the replay cannot be set up")
		for failure: String in failures[index]:
			problems.append(failure)
		var line: Dictionary = heads[index]
		line["paths"] = paths[index].size()
		line["replayed_without_a_hit"] = paths[index].size() - failures[index].size()
		replayed["all"] = int(replayed["all"]) + paths[index].size()
		if str(line["course"]) == Traversal.COURSE:
			replayed["course"] = int(replayed["course"]) + paths[index].size()
		_write(line, problems)
	return replayed


## Rules I3, I5 and I6: the rules of every configuration and what their facts show.
func _rules() -> void:
	var ruled: Dictionary[String, TraversalRules] = Traversal.ruled()
	for name: String in Traversal.course_names():
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				var rules: TraversalRules = ruled[Traversal.config_key(name, rate, speed)]
				var problems: PackedStringArray = rules.problems.duplicate()
				var counts: Dictionary = {}
				for fact: Dictionary in rules.facts:
					var kind: String = "%s %s" % [fact["rule"], fact["kind"]]
					counts[kind] = int(counts.get(kind, 0)) + 1
					problems.append_array(_fact_problems(kind, fact))
				var line: Dictionary = _head("i3_i5_i6_rules", name, rate, speed)
				line["facts"] = counts
				_write(line, problems)


## What a fact of the rules shows beyond their problems.
static func _fact_problems(kind: String, fact: Dictionary) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	match kind:
		"I5 entry":
			if not bool(fact.get("reached", false)):
				found.append("%s is not reached by a baseline jump" % fact["name"])
		"I5 transfer":
			var outcomes: PackedStringArray = fact.get("outcomes", PackedStringArray())
			if outcomes != PackedStringArray(["transferred", "transferred", "missed", "missed"]):
				found.append("%s: outcomes %s at the first and last tick inside and beside it"
						% [fact["name"], outcomes])
		"I5 exit":
			if not (str(fact.get("outcome", "")) in ["lands", "falls"]):
				found.append("%s: %s" % [fact["name"], fact.get("outcome", "")])
		"I5 technical":
			if not bool(fact.get("alternative", false)):
				found.append("%s has no baseline alternative" % fact["name"])
	if str(fact["rule"]) == "I3" and fact.has("ticks") and int(fact["ticks"]) < 1:
		found.append("%s is less than one tick wide" % fact["name"])
	return found


## Rule I4: the previews of the course and of each template alone at the speed cap.
func _previews() -> void:
	var movement: MovementConfig = Kit.load_movement()
	for name: String in Traversal.course_names():
		var assembly: CourseAssembly = (Segments.course() if name == Traversal.COURSE
				else Segments.alone(StringName(name)))
		var line: Dictionary = _head("i4_preview", name, 0, movement.speed_cap_mps)
		line["previews"] = assembly.previews.size()
		line["lane_change_seconds"] = movement.lane_change_seconds
		_write(line, assembly.preview_problems(movement.speed_cap_mps,
				movement.lane_change_seconds))


## Rules C2 and C5 on the data of the course and of each template alone.
func _course_data() -> void:
	for name: String in Traversal.course_names():
		_write_course_data(name, Traversal.course_of(name))


func _write_course_data(name: String, course: RaceCourse) -> void:
	var problems: PackedStringArray = PackedStringArray()
	for problem: String in course.problems():
		problems.append("course: %s" % problem)
	for problem: String in RouteGraph.new(course).problems():
		problems.append("route graph: %s" % problem)
	var params: MovementParams = MovementParams.new(Kit.load_movement(),
			Kit.load_simulation(Kit.RATES[0]))
	var judge: Judge = Judge.new(course, params)
	for problem: String in judge.problems:
		problems.append("gate judge: %s" % problem)
	for index: int in course.connectors.size():
		var connector: RouteConnector = course.connectors[index]
		var from_stage: int = judge.stage_at(connector.from_route, connector.from_s)
		var to_stage: int = judge.stage_at(connector.to_route, connector.to_s)
		if from_stage != to_stage:
			problems.append("gate judge: connector %d joins stage %d to stage %d" % [index,
					from_stage, to_stage])
	var finish: int = judge.stage_count() - 1
	for route: int in range(1, judge.route_count()):
		var length: float = course.routes[route - 1].length_m
		if (judge.progress_of(route, 0.0) < course.finish_s
				and judge.progress_of(route, length) > course.finish_s
				and judge.gate_on(route, finish) == Judge.NO_GATE):
			problems.append("gate judge: route %d reaches the finish without the finish gate"
					% route)
	if Kit.make_race(Segments.setup_on(course, Kit.RATES[0])) == null:
		problems.append("race: the race refuses the course")
	var line: Dictionary = _head("c2_c5_course_data", name, 0, 0.0)
	line.merge({"routes": judge.route_count(), "stages": judge.stage_count(),
			"connectors": course.connectors.size(), "anchors": course.anchors.size()})
	_write(line, problems)


## Rules C1 to C5 and C7: the placed windows of every configuration, side by side. Returns the
## placements run.
func _windows() -> int:
	var all_rules: Dictionary[String, TraversalRules] = Traversal.ruled()
	var jobs: Array[Dictionary] = []
	var seed_value: int = SEED
	for name: String in Traversal.course_names():
		var course: RaceCourse = Traversal.course_of(name)
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				seed_value += 1
				jobs.append({"head": _head("c1_c7_windows", name, rate, speed), "course": course,
						"simulation": Traversal.replay_race(course, rate, speed),
						"seed": seed_value, "entries": Traversal.rail_entries(
						all_rules[Traversal.config_key(name, rate, speed)])})
	Kit.run_side_by_side(func(index: int) -> void:
			var job: Dictionary = jobs[index]
			var simulation: RaceSimulation = job["simulation"]
			if simulation == null:
				return
			var judge: Judge = Judge.new(job["course"], simulation.get_params())
			var placements: Array[Windows.Placement] = Windows.placements_of(job["course"],
					judge, simulation.get_params(), job["entries"], RANDOM_WINDOWS_PER_CONFIG,
					job["seed"])
			job["refused"] = Windows.run(simulation, judge, placements)
			job["judge"] = judge
			job["placements"] = placements, jobs.size())
	var placed: int = 0
	for job: Dictionary in jobs:
		var line: Dictionary = job["head"]
		line["seeds"] = [job["seed"]]
		if not job.has("judge"):
			_write(line, PackedStringArray(["the race cannot be set up"]))
			continue
		placed += (job["placements"] as Array).size()
		_write(line, _window_problems(job, line))
	return placed


## What the windows of a configuration break; `line` gets the tallies.
static func _window_problems(job: Dictionary, line: Dictionary) -> PackedStringArray:
	var judge: Judge = job["judge"]
	var course: RaceCourse = job["course"]
	var simulation: RaceSimulation = job["simulation"]
	var problems: PackedStringArray = judge.problems.duplicate()
	problems.append_array(job["refused"])
	problems.append_array(judge.violations)
	if judge.violation_count > judge.violations.size():
		problems.append("%d more violations" % (judge.violation_count - judge.violations.size()))
	for route: int in judge.route_count():
		for stage: int in judge.stage_count():
			if (judge.gate_on(route, stage) != Judge.NO_GATE
					and judge.counts.get("gate %d %d" % [route, stage], 0) == 0):
				problems.append("the gate of stage %d on route %d is not crossed" % [stage, route])
	for index: int in course.connectors.size():
		if judge.counts.get("change %d" % index, 0) == 0:
			problems.append("connector %d is not taken" % index)
	var kinds: Dictionary = {}
	var ties: int = 0
	var rail_gates: int = 0
	var cap: int = simulation.get_flow_config().draft_encounter_cap_flow
	var speed_cap: float = simulation.get_params().speed_cap
	for placement: Windows.Placement in job["placements"]:
		kinds[placement.kind] = int(kinds.get(placement.kind, 0)) + 1
		ties += 1 if placement.kind == "merge_tie" else 0
		rail_gates += 1 if placement.kind == "rail_gate" else 0
		var problem: String = _placement_problem(placement, course, cap, speed_cap)
		if problem != "":
			problems.append("%s: %s" % [placement.name, problem])
	@warning_ignore("integer_division")
	var pairs: int = ties / 2
	if judge.counts.get("merge_ties", 0) < pairs:
		problems.append("merges reached by two racers in one tick: %d of %d"
				% [judge.counts.get("merge_ties", 0), pairs])
	if judge.counts.get("grind_gates", 0) < rail_gates:
		problems.append("gates crossed on a rail: %d of %d" % [judge.counts.get("grind_gates", 0),
				rail_gates])
	var gaps: int = 0
	for proxy: CollisionProxy in course.build_proxies():
		gaps += 1 if proxy.is_gap() else 0
	if int(kinds.get("fall", 0)) != gaps:
		problems.append("falls placed: %d for %d gaps" % [kinds.get("fall", 0), gaps])
	if int(kinds.get("hit", 0)) == 0:
		problems.append("no hit placed")
	if int(kinds.get("rail_entry", 0)) != course.rails.size():
		problems.append("rail entries placed: %d of %d" % [kinds.get("rail_entry", 0),
				course.rails.size()])
	if int(kinds.get("transfer", 0)) != course.rail_transfers.size():
		problems.append("transfers placed: %d of %d" % [kinds.get("transfer", 0),
				course.rail_transfers.size()])
	if judge.counts.get("rankings", 0) == 0:
		problems.append("no tick was judged")
	line.merge({"placements": (job["placements"] as Array).size(), "by_kind": kinds,
			"race_ticks": judge.counts.get("ticks", 0), "violations": judge.violation_count,
			"hits": judge.counts.get("hits", 0), "falls": judge.counts.get("falls", 0),
			"grind_gates": judge.counts.get("grind_gates", 0),
			"merge_ties": judge.counts.get("merge_ties", 0),
			"finishes": judge.counts.get("finishes", 0)})
	return problems


## What one placement of the windows breaks; an empty text if nothing.
static func _placement_problem(placement: Windows.Placement, course: RaceCourse, cap: int,
		speed_cap: float) -> String:
	match placement.kind:
		"gate":
			if not (placement.finished or placement.checkpoints_at_end == placement.stage + 1):
				return "the racer did not pass the gate of its stage"
		"later_gate", "other_gate":
			if placement.finished or placement.checkpoints_at_end != placement.stage:
				return "a gate that is not its own changed the stage"
		"outside_fork":
			if placement.max_s.keys() != [placement.route]:
				return "the racer left its route beside the fork"
		"hit":
			if not placement.saw(RaceEvents.HIT):
				return "no hit"
		"fall":
			if not placement.saw(RaceEvents.FELL):
				return "no fall"
		"rail_entry":
			if not placement.saw(RaceEvents.GRIND_STARTED):
				return "not on the rail"
		"transfer":
			if not placement.saw(RaceEvents.TRANSFER_STARTED):
				return "the transfer did not start"
		"hop":
			if placement.grind_tags.get(&"hop", 0) == 0:
				return "no hop off the rail"
		"rail_exit":
			if placement.grind_tags.get(&"completed", 0) == 0:
				return "the grind did not complete"
		"random":
			var bound: int = Windows.flow_bound(course, placement.max_s, placement.draft_starts,
					cap, speed_cap)
			if placement.flow_granted > bound:
				return "FLOW %d over the bound %d" % [placement.flow_granted, bound]
			if placement.finished and placement.checkpoints_at_end != course.checkpoints.size():
				return "finished without every checkpoint"
	return ""


## Rule C6: whole random races on every configuration, side by side. Returns the sequences per
## rate on the course ("course") and on all configurations ("all"), and the routes taken.
func _fuzz(course_sequences: int, alone_sequences: int) -> Dictionary:
	var jobs: Array[Dictionary] = []
	var lines: Dictionary = {}
	var number: int = 0
	# The course at 120 ticks per second first: its jobs are the longest.
	var rates: Array[int] = [Kit.RATES[1], Kit.RATES[0]]
	for name: String in Traversal.course_names():
		var course: RaceCourse = Traversal.course_of(name)
		for rate: int in rates:
			for speed: float in Traversal.SPEEDS:
				number += 1
				@warning_ignore("integer_division")
				var count: int = (course_sequences / Traversal.SPEEDS.size()
						if name == Traversal.COURSE else alone_sequences)
				var key: String = Traversal.config_key(name, rate, speed)
				var first_seed: int = SEED + 1000000 * number
				var line: Dictionary = _head("c6_fuzz", name, rate, speed)
				line.merge({"seeds": [first_seed, first_seed + count - 1], "requested": count,
						"sequences": 0, "races": 0, "race_ticks": 0, "racer_ticks": 0,
						"presses": 0, "finishes": 0, "hits": 0, "falls": 0, "route_changes": 0,
						"routes_taken": {}, "flow_granted": 0, "flow_most": 0, "draft_starts": 0,
						"violations": 0, "failed_runs": 0})
				lines[key] = {"line": line, "problems": PackedStringArray(), "course": course}
				for first: int in range(0, count, RACES_PER_JOB * GateFuzz.SLOTS):
					var seeds: PackedInt64Array = PackedInt64Array()
					for index: int in range(first, mini(count, first
							+ RACES_PER_JOB * GateFuzz.SLOTS)):
						seeds.append(first_seed + index)
					jobs.append({"key": key, "course": course, "seeds": seeds, "rate": rate,
							"speed": speed})
	for first: int in range(0, jobs.size(), WAVE_JOBS):
		var wave: Array[Dictionary] = []
		wave.assign(jobs.slice(first, first + WAVE_JOBS))
		for job: Dictionary in wave:
			job["simulation"] = Traversal.replay_race(job["course"], job["rate"], job["speed"])
		Kit.run_side_by_side(func(index: int) -> void:
				var job: Dictionary = wave[index]
				var simulation: RaceSimulation = job["simulation"]
				if simulation == null:
					return
				var judge: Judge = Judge.new(job["course"], simulation.get_params())
				job["sequences"] = GateFuzz.run_races(simulation, judge, job["seeds"])
				job["judge"] = judge, wave.size())
		for job: Dictionary in wave:
			_add_fuzz_job(lines[job["key"]], job)
			for field: String in ["simulation", "judge", "sequences"]:
				job.erase(field)
	var per_rate: Dictionary = {"course": {}, "all": {}, "routes": {}}
	for key: String in lines:
		var entry: Dictionary = lines[key]
		var line: Dictionary = entry["line"]
		var problems: PackedStringArray = entry["problems"]
		var course: RaceCourse = entry["course"]
		var taken: Dictionary = line["routes_taken"]
		for route: int in course.route_count():
			if int(taken.get(str(route), 0)) == 0:
				problems.append("route %d is taken by no sequence" % route)
		if int(line["sequences"]) != int(line["requested"]):
			problems.append("%d sequences run of %d" % [line["sequences"], line["requested"]])
		var rate: String = str(line["rate"])
		var all: Dictionary = per_rate["all"]
		all[rate] = int(all.get(rate, 0)) + int(line["sequences"])
		if str(line["course"]) == Traversal.COURSE:
			var on_course: Dictionary = per_rate["course"]
			on_course[rate] = int(on_course.get(rate, 0)) + int(line["sequences"])
			var routes: Dictionary = per_rate["routes"]
			for route: String in taken:
				var name: String = "%s route %s" % [rate, route]
				routes[name] = int(routes.get(name, 0)) + int(taken[route])
		_write(line, problems)
	for rate: int in Kit.RATES:
		var made: int = int((per_rate["course"] as Dictionary).get(str(rate), 0))
		if made < GATE_SEQUENCES_PER_RATE:
			_write(_head("c6_count", Traversal.COURSE, rate, 0.0), PackedStringArray([
					"%d sequences on the course at %d ticks/s, fewer than %d"
					% [made, rate, GATE_SEQUENCES_PER_RATE]]))
	return per_rate


## Adds one job of the fuzz to the line of its configuration.
static func _add_fuzz_job(entry: Dictionary, job: Dictionary) -> void:
	var line: Dictionary = entry["line"]
	var problems: PackedStringArray = entry["problems"]
	var course: RaceCourse = entry["course"]
	if not job.has("judge"):
		problems.append("the race cannot be set up")
		return
	var judge: Judge = job["judge"]
	var simulation: RaceSimulation = job["simulation"]
	var cap: int = simulation.get_flow_config().draft_encounter_cap_flow
	var speed_cap: float = simulation.get_params().speed_cap
	for problem: String in judge.problems:
		if not problems.has(problem):
			problems.append(problem)
	problems.append_array(judge.violations)
	line["violations"] = int(line["violations"]) + judge.violation_count
	line["race_ticks"] = int(line["race_ticks"]) + int(judge.counts.get("ticks", 0))
	var sequences: Array = job["sequences"]
	@warning_ignore("integer_division")
	var races: int = (sequences.size() + GateFuzz.SLOTS - 1) / GateFuzz.SLOTS
	line["races"] = int(line["races"]) + races
	if sequences.size() != (job["seeds"] as PackedInt64Array).size():
		problems.append("the race refused its own state after %d sequences" % sequences.size())
	var taken: Dictionary = line["routes_taken"]
	for sequence: GateFuzz.Sequence in sequences:
		line["sequences"] = int(line["sequences"]) + 1
		line["racer_ticks"] = int(line["racer_ticks"]) + sequence.ticks
		line["presses"] = int(line["presses"]) + sequence.presses
		line["finishes"] = int(line["finishes"]) + (1 if sequence.finished else 0)
		line["hits"] = int(line["hits"]) + sequence.hits
		line["falls"] = int(line["falls"]) + sequence.falls
		line["route_changes"] = int(line["route_changes"]) + sequence.route_changes
		line["draft_starts"] = int(line["draft_starts"]) + sequence.draft_starts
		line["flow_granted"] = int(line["flow_granted"]) + sequence.flow_granted
		line["flow_most"] = maxi(int(line["flow_most"]), sequence.flow_granted)
		for route: int in sequence.max_s:
			taken[str(route)] = int(taken.get(str(route), 0)) + 1
		var found: PackedStringArray = GateFuzz.problems_of(sequence, course, cap, speed_cap)
		if not found.is_empty():
			line["failed_runs"] = int(line["failed_runs"]) + 1
			problems.append("seed %d: %s" % [sequence.seed_value, ", ".join(found)])


## The injected defects: each line names it and fails.
func _inject(name: String) -> void:
	if name == "gate_skip_connector":
		var course: RaceCourse = (Traversal.course_of(Traversal.COURSE)
				.duplicate_deep(Resource.DEEP_DUPLICATE_ALL) as RaceCourse)
		var merge: int = -1
		for index: int in course.connectors.size():
			var connector: RouteConnector = course.connectors[index]
			if connector.kind == RouteConnector.Kind.MERGE and connector.from_route == 2:
				merge = index
		if merge < 0:
			_write(_head("c2_c5_course_data", "course+" + name, 0, 0.0),
					PackedStringArray(["the course has no merge of the shortcut to move"]))
			return
		var last: float = course.checkpoints[course.checkpoints.size() - 1]
		course.connectors[merge].to_s = last - INJECTED_MERGE_BEFORE_M
		_write_course_data("course+" + name, course)
		return
	var source: RaceCourse = Traversal.course_of("S01")
	var broken: RaceCourse = source.duplicate_deep(Resource.DEEP_DUPLICATE_ALL) as RaceCourse
	var cells: PackedStringArray = broken.row_cells.duplicate()
	cells[1] = IMPOSSIBLE_ROW
	broken.row_cells = cells
	var heads: Array[Dictionary] = []
	var setups: Array[Array] = []
	var made: Array[Array] = []
	for rate: int in Kit.RATES:
		for speed: float in Traversal.SPEEDS:
			heads.append(_head("i1_i2_reachability", "S01+" + name, rate, speed))
			setups.append([Kit.load_movement(speed), Kit.load_simulation(rate)])
			made.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			var checker: TraversalChecker = TraversalChecker.new(broken, setups[index][0],
					setups[index][1])
			checker.check()
			made[index].append(checker), setups.size())
	for index: int in heads.size():
		_write_reachability(heads[index], made[index][0])
