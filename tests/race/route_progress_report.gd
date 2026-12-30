extends SceneTree
## The report of the progress across the routes of the fixture course of tests/race/route_kit.gd
## (task 03-route-graph; docs/plans/PHASE_03.md section 4.2 row C7; docs/TECHNICAL_PLAN.md TD-005
## and TD-057), at 60 and 120 ticks per second and at 12 and 18 m/s: what
## `RouteGraph.mapped_progress` gives along every route and on both sides of every connector, what
## every route change and every fall of the race of tests/race/route_tour.gd did to the progress
## of its racer, and how two racers that reach the merge of route 1 in one tick rank.
##   tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=<file>
## Writes its lines to `<file>` and prints them. `--out` is required: a task that runs the tool
## keeps its own log.
##
## Exit code: 0 if every line holds, 1 if one does not (it is written again behind
## `ROUTE_PROGRESS_FAIL`), 2 if the arguments are wrong or the file cannot be written.
##
## The lines, each `<marker> key=value ...`:
##   ROUTE_PROGRESS_ROUTE      per route: the samples of its progress every 0.25 m, how many of
##                             them do not rise or are off the tables of the kit, the least and
##                             the largest progress per metre, its progress anchors.
##   ROUTE_PROGRESS_CONNECTOR  per connector: the progress and the stage on both of its sides.
##   ROUTE_PROGRESS_CHANGE     per route change of a race: where the racer was and is, its
##                             progress before and after the tick, `gained` (their difference),
##                             `of_movement` (the progress of the movement of the tick: the
##                             metres before the connector at the progress per metre of the
##                             route that was left, the metres beyond it at the one of the route
##                             that was entered) and `one_step` (the most that a tick at the
##                             speed of the race is worth anywhere on the course).
##   ROUTE_PROGRESS_FALL       per fall of a race: the route, the place before and after, the
##                             progress before and after, the stage.
##   ROUTE_PROGRESS_RUN        per race: its racing ticks, `moves` (ticks of single racers along
##                             one route) with the least and the largest progress of one, and
##                             the findings of the judge of the tour by kind.
##   ROUTE_PROGRESS_MERGE      per case of two racers before the merge of route 1 (the cases of
##                             tests/race/test_route_progress.gd): the tick that takes both
##                             over the joining point, with the progress of each and the ranking
##                             before the tick, after it and by the tables of the kit.
##   ROUTE_PROGRESS_SUMMARY    the counts of the lines above and the verdict.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")
const Tour := preload("res://tests/race/route_tour.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const ARG_OUT: String = "out"
const EXIT_HOLDS: int = 0
const EXIT_FAILS: int = 1
const EXIT_USAGE: int = 2
## Metres between two samples of the mapped progress along a route.
const SAMPLE_M: float = 0.25
## Two racers before the merge of route 1, in steps of a tick: the one on route 1 before its end,
## the one on the main route before the joining point. In the third case the racer on the main
## route passes the other inside the tick.
const MERGE_BRANCH_STEPS: PackedFloat64Array = [0.5, 0.2, 0.9]
const MERGE_MAIN_STEPS: PackedFloat64Array = [0.25, 0.4, 0.7]

var _lines: PackedStringArray = PackedStringArray()
var _failed: int = 0


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text(ARG_OUT)
	var problems: PackedStringArray = arguments.problems()
	for unknown: String in arguments.unknown_names(PackedStringArray([ARG_OUT])):
		problems.append("unknown argument: --%s" % unknown)
	if out_path == "":
		problems.append("--out=<file> is required")
	if not problems.is_empty():
		for problem: String in problems:
			print("ROUTE_PROGRESS_ERROR %s" % problem)
		quit(EXIT_USAGE)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(
			out_path.get_base_dir()))
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("ROUTE_PROGRESS_ERROR cannot write %s" % out_path)
		quit(EXIT_USAGE)
		return
	report_routes()
	var runs: int = 0
	var changes: int = 0
	var falls: int = 0
	var merges: int = 0
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var tour: Tour = Tour.new(rate, speed)
			tour.run()
			report_tour(tour)
			runs += 1
			changes += tour.changes.size()
			falls += tour.falls.size()
			merges += report_merges(rate, speed)
	add("ROUTE_PROGRESS_SUMMARY routes=%d connectors=%d runs=%d changes=%d falls=%d merges=%d"
			% [Routes.ROUTE_COUNT, Routes.CONNECTOR_COUNT, runs, changes, falls, merges]
			+ " failed=%d verdict=%s" % [_failed, "pass" if _failed == 0 else "fail"], true)
	for line: String in _lines:
		file.store_line(line)
		print(line)
	file.close()
	quit(EXIT_HOLDS if _failed == 0 else EXIT_FAILS)


## Keeps a line of the report; one that does not hold is kept again behind the fail marker.
func add(line: String, holds: bool) -> void:
	_lines.append(line)
	if not holds:
		_failed += 1
		_lines.append("ROUTE_PROGRESS_FAIL %s" % line)


## The mapped progress of the graph along every route and on both sides of every connector.
func report_routes() -> void:
	var course: RaceCourse = Routes.build()
	for problem: String in course.problems():
		add("ROUTE_PROGRESS_COURSE_PROBLEM %s" % problem, false)
	var graph: RouteGraph = RouteGraph.new(course)
	for route: int in Routes.ROUTE_COUNT:
		var samples: int = floori(Routes.LENGTHS[route] / SAMPLE_M) + 1
		var not_rising: int = 0
		var off_tables: int = 0
		var least: float = INF
		var largest: float = -INF
		var previous: float = 0.0
		for index: int in samples:
			var s: float = SAMPLE_M * float(index)
			var progress: float = graph.mapped_progress(route, s)
			if absf(progress - Routes.reference_progress(route, s)) > Routes.TOLERANCE:
				off_tables += 1
			if index > 0:
				not_rising += 1 if progress <= previous else 0
				least = minf(least, (progress - previous) / SAMPLE_M)
				largest = maxf(largest, (progress - previous) / SAMPLE_M)
			previous = progress
		var knots_s: PackedFloat64Array = graph.progress_knots_s(route)
		var knots_p: PackedFloat64Array = graph.progress_knots_p(route)
		var anchors: PackedStringArray = PackedStringArray()
		for index: int in knots_s.size():
			anchors.append("%s->%s" % [knots_s[index], knots_p[index]])
		add(("ROUTE_PROGRESS_ROUTE route=%d lanes=%d length_m=%s samples=%d not_rising=%d"
				+ " off_tables=%d least_progress_per_m=%s largest_progress_per_m=%s anchors=%s")
				% [route, graph.lane_count(route), graph.length(route), samples, not_rising,
				off_tables, least, largest, ",".join(anchors)],
				not_rising == 0 and off_tables == 0)
	for index: int in Routes.CONNECTOR_COUNT:
		var from_route: int = Routes.CONNECTOR_FROM_ROUTE[index]
		var to_route: int = Routes.CONNECTOR_TO_ROUTE[index]
		var from_s: float = Routes.CONNECTOR_FROM_S[index]
		var to_s: float = Routes.CONNECTOR_TO_S[index]
		var progress_from: float = graph.mapped_progress(from_route, from_s)
		var progress_to: float = graph.mapped_progress(to_route, to_s)
		var stage_from: int = graph.stage_at(from_route, from_s)
		var stage_to: int = graph.stage_at(to_route, to_s)
		add(("ROUTE_PROGRESS_CONNECTOR connector=%d kind=%s from_route=%d from_s=%s to_route=%d"
				+ " to_s=%s progress_from=%s progress_to=%s difference=%s stage_from=%d"
				+ " stage_to=%d") % [index, Routes.CONNECTOR_NAMES[index], from_route, from_s,
				to_route, to_s, progress_from, progress_to, progress_to - progress_from,
				stage_from, stage_to],
				absf(progress_to - progress_from) <= Routes.TOLERANCE and stage_from == stage_to)


## The route changes and the falls of one race over every route, and what its judge found.
func report_tour(tour: Tour) -> void:
	var head: String = "rate=%d speed=%s" % [tour.rate, tour.speed]
	var one_step: float = Routes.MAX_SLOPE * tour.speed / float(tour.rate)
	for change: Dictionary in tour.changes:
		var gained: float = change["gained"]
		var of_movement: float = change["of_movement"]
		add(("ROUTE_PROGRESS_CHANGE %s tick=%d slot=%d connector=%d kind=%s from_route=%d"
				+ " from_s=%s to_route=%d to_s=%s progress_before=%s progress=%s gained=%s"
				+ " of_movement=%s one_step=%s") % [head, change["tick"], change["slot"],
				change["connector"], change["kind"], change["from_route"], change["from_s"],
				change["to_route"], change["to_s"], change["progress_before"],
				change["progress"], gained, of_movement, one_step],
				gained >= 0.0 and absf(gained - of_movement) <= Routes.TOLERANCE
				and gained <= one_step + Routes.TOLERANCE)
	for fall: Dictionary in tour.falls:
		var progress_before: float = fall["progress_before"]
		var progress: float = fall["progress"]
		add(("ROUTE_PROGRESS_FALL %s tick=%d slot=%d route=%d from_s=%s to_s=%s"
				+ " progress_before=%s progress=%s stage=%d") % [head, fall["tick"], fall["slot"],
				fall["route"], fall["from_s"], fall["to_s"], progress_before, progress,
				fall["stage"]], progress <= progress_before)
	add(("ROUTE_PROGRESS_RUN %s set_up=%s ended=%s racing_ticks=%d moves=%d least_gain=%s"
			+ " largest_gain=%s changes=%d falls=%d stage_mismatches=%d progress_violations=%d"
			+ " connector_violations=%d recovery_violations=%d ranking_mismatches=%d rankings=%d"
			+ " finish_routes=%s") % [head, tour.is_set_up, tour.ended, tour.racing_ticks,
			tour.moves, tour.least_gain, tour.largest_gain, tour.changes.size(),
			tour.falls.size(), tour.stage_mismatches.size(), tour.progress_violations.size(),
			tour.connector_violations.size(), tour.recovery_violations.size(),
			tour.ranking_mismatches.size(), tour.rankings.size(), tour.finish_routes],
			tour.is_set_up and tour.ended and tour.violations().is_empty()
			and tour.least_gain >= 0.0)
	for finding: String in tour.violations():
		add("ROUTE_PROGRESS_FINDING %s %s" % [head, finding], false)


## Two racers that reach the merge of route 1 in one tick, one on each route, in each of the
## cases and with each slot on the branch. Returns the number of lines.
func report_merges(rate: int, speed: float) -> int:
	var simulation: RaceSimulation = Routes.make_race(rate, speed, PackedInt32Array([0, 1]))
	if simulation == null:
		add("ROUTE_PROGRESS_MERGE rate=%d speed=%s set_up=false" % [rate, speed], false)
		return 1
	var start: PackedByteArray = simulation.snapshot()
	var end_s: float = Routes.CONNECTOR_FROM_S[Routes.MERGE_1]
	var joining_s: float = Routes.CONNECTOR_TO_S[Routes.MERGE_1]
	var step: float = speed / float(rate)
	var lines: int = 0
	for index: int in MERGE_BRANCH_STEPS.size():
		for branch_slot: int in 2:
			simulation.restore(start)
			var state: RaceState = Kit.read_state(simulation)
			var branch_s: float = end_s - MERGE_BRANCH_STEPS[index] * step
			var main_s: float = joining_s - MERGE_MAIN_STEPS[index] * step
			Routes.place(state.racers[branch_slot], 1, branch_s, 0, speed, 1)
			Routes.place(state.racers[1 - branch_slot], 0, main_s, 2, speed, 1)
			var before: PackedInt32Array = Routes.expected_ranking(state)
			var branch_before: float = Routes.reference_progress(1, branch_s)
			var taken: Error = Kit.write_state(simulation, state)
			var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
			state = Kit.read_state(simulation)
			var branch: RacerState = state.racers[branch_slot]
			var main: RacerState = state.racers[1 - branch_slot]
			var by_tables: PackedInt32Array = Routes.expected_ranking(state)
			# The progress of the movement of the racer on route 1: the metres to its end at the
			# progress per metre of its last piece, the rest of the step on the main route.
			var worth: float = (Routes.reference_slope(1, branch_s) * (end_s - branch_s)
					+ (step - (end_s - branch_s)))
			var branch_gained: float = branch.mapped_progress - branch_before
			var main_gained: float = main.mapped_progress - main_s
			add(("ROUTE_PROGRESS_MERGE rate=%d speed=%s case=%d branch_slot=%d branch_from_s=%s"
					+ " branch_route=%d branch_s=%s branch_progress_before=%s branch_progress=%s"
					+ " branch_gained=%s branch_of_movement=%s main_from_s=%s main_s=%s"
					+ " main_gained=%s step=%s ranking_before=%s ranking=%s by_tables=%s"
					+ " lead_changed=%s events=%d") % [rate, speed, index, branch_slot, branch_s,
					branch.motion.route_id, branch.motion.s, branch_before, branch.mapped_progress,
					branch_gained, worth, main_s, main.motion.s, main_gained, step, before,
					state.ranking, by_tables, before[0] != state.ranking[0], events.size()],
					taken == OK and events.is_empty() and branch.motion.route_id == 0
					and absf(branch_gained - worth) <= Routes.TOLERANCE
					and absf(main_gained - step) <= Routes.TOLERANCE
					and state.ranking == by_tables
					and (before[0] != state.ranking[0]) == (index == 2))
			lines += 1
	return lines
