extends "res://tests/harness/suite.gd"
## Rule I7 of docs/plans/PHASE_03.md section 4.3 and the negative fixture of rule C2 (section 4.2)
## (task 03-traversal-validation): deliberately broken copies of the templates alone and of the
## Phase 03 course, each with one value changed, are refused with their named reasons: an
## unsolvable row (the checker, I1), a sequence that cannot be completed (the checker, I2), a
## window of zero ticks (`TraversalRules`, I3), a rail entry out of jump reach and a transfer that
## needs a lane change faster than 0.16 s (`TraversalRules`, I5), an anchor beyond a gate (the
## validation of the course and `TraversalRules`, I6), a preview shorter than rule I4
## (`BranchPreview`), a neighbour whose entrance does not match the exit before it
## (`TrackAssembler`) and a connector into another stage (`RouteGraph` and the course, C2). Two
## more copies give the checker the start kinds that no row of the data needs, and both are
## solved: a row before the line of the start grid (`Start.GRID`) and an overhead row closer
## behind another than the slide bound (`Start.SLIDING`, at 60 ticks per second and 12 m/s). The
## checker and the rules run at 60 and 120 ticks per second and at 12 and 18 m/s, side by side.

const Traversal := preload("res://tests/track_generation/traversal_kit.gd")
const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

## The I2 fixture: metres between two blocker rows, so that about a metre lies between the line of
## the first and the earliest contact with the second: less than one lane change at any rate and
## speed, and the second row needs one.
const CLOSE_ROWS_M: float = 3.2
## The grid fixture: a low barricade in lane 1, where a racer of the grid starts, this far from
## the start: before the place where the racers of the grid have the base speed.
const GRID_ROW_M: float = 5.0
## The slide fixture at 12 m/s: the room between the line of an overhead row and the earliest
## contact with a second one behind it: more than the lateral bound and a lane change, not less
## than the vertical bound (8.4 m: a jump started before the line has ended) and less than the
## slide bound (9.6 m: a slide and the one that a kept press starts at its end), at both rates.
const SLIDE_ROOM_M: Dictionary[float, float] = {12.0: 9.0}
## Half the length of an overhead sign and of a racer, both ends: what lies between two rows
## besides the room.
const SLIDE_ROW_EXTRA_M: float = 1.0
## The rail of R02 at this height: above the apex of a baseline jump (1.5 m) and the tolerance of
## its entry volume.
const HIGH_RAIL_M: float = 2.5
const ZERO_TICK_WINDOW_SECONDS: float = 0.005
## The second rail of R03 ends this far beyond the window of the transfer.
const SHORT_RAIL_BEYOND_M: float = 0.5


func get_timeout_msec() -> int:
	return 30000


func test_an_unsolvable_row_and_a_sequence_that_cannot_be_completed_are_refused() -> void:
	var source: RaceCourse = Traversal.course_of("S01")
	var first_s: float = source.row_s[0]
	var courses: Array[Array] = []
	for config: Array in _configs():
		# The overhead row of S01 made of five blockers.
		courses.append([_with_rows("S01", {1: "BBBBB"}, {}), config[0], config[1]])
		# A blocker row with lane 2 free and, about a metre behind its line, one with lane 3 free.
		courses.append([_with_rows("S01", {0: "BB.BB"}, {first_s + CLOSE_ROWS_M: "BBB.B"}),
				config[0], config[1]])
	var checkers: Array[TraversalChecker] = _checked(courses)
	for index: int in checkers.size():
		var note: String = "%d ticks/s, %s m/s" % [courses[index][1], courses[index][2]]
		var problems: PackedStringArray = checkers[index].problems
		if index % 2 == 0:
			check(_named(problems, "I1: route 0 row 1 at", "is unsolvable with baseline movement"),
					"the row of five blockers is unsolvable, %s: %s" % [note, problems])
		else:
			check(_named(problems, "I2: route 0 row 1 at",
					"after route 0 row 0, less than the"),
					"the second blocker row cannot be reached in time, %s: %s" % [note, problems])
		check(not _named(problems, "route 0 row 2", ""),
				"the rows behind the broken one are proven, %s: %s" % [note, problems])


func test_a_row_before_the_grid_line_and_a_close_overhead_row_are_solved() -> void:
	var source: RaceCourse = Traversal.course_of("S01")
	var courses: Array[Array] = []
	var kinds: PackedInt32Array = PackedInt32Array()
	for config: Array in _configs():
		var rate: int = config[0]
		var speed: float = config[1]
		courses.append([_with_rows("S01", {}, {GRID_ROW_M: ".L..."}), rate, speed])
		kinds.append(TraversalChecker.Start.GRID)
		# The slide fixture holds hundreds of start states in a slide (about 0.4 s of checking at
		# 120 ticks per second): for the time of the default run it runs at 60 ticks per second and
		# the base speed alone. The code of these starts does not depend on the rate.
		if speed != Traversal.SPEEDS[0] or rate != Kit.RATES[0]:
			continue
		var cap_travel: float = Kit.load_movement().speed_cap_mps / float(rate)
		var behind: float = SLIDE_ROOM_M[speed] + SLIDE_ROW_EXTRA_M + 2.0 * cap_travel
		courses.append([_with_rows("S01", {}, {source.row_s[1] + behind: ".O.O."}), rate, speed])
		kinds.append(TraversalChecker.Start.SLIDING)
	var checkers: Array[TraversalChecker] = _checked(courses)
	for index: int in checkers.size():
		var checker: TraversalChecker = checkers[index]
		var kind: int = kinds[index]
		var note: String = "start kind %d, %d ticks/s, %s m/s" % [kind, courses[index][1],
				courses[index][2]]
		check_eq(checker.problems, PackedStringArray(), "problems, %s" % note)
		check_eq(checker.paths.size(), checker.classes_checked, "a path per class, %s" % note)
		var count: int = 0
		for path: Dictionary in checker.paths:
			count += 1 if int(path["start_kind"]) == kind else 0
		if kind == TraversalChecker.Start.GRID:
			# One racer of the grid at rest per start lane.
			check_eq(count, 4, "paths from the start grid, %s" % note)
		else:
			check(count > 0, "paths from a slide started before the line, %s: %d" % [note, count])


func test_a_zero_tick_window_an_unreachable_rail_and_a_too_fast_transfer_are_refused() -> void:
	var courses: Array[Array] = []
	for config: Array in _configs():
		var zero: RaceCourse = _copy("R03")
		zero.rail_transfers[0].window_seconds = ZERO_TICK_WINDOW_SECONDS
		courses.append([zero, config[0], config[1], "I3: the window of transfer %d is zero ticks"
				% zero.rail_transfers[0].id + " wide"])
		var high: RaceCourse = _copy("R02")
		var rail: GrindRail = high.rails[0]
		var heights: PackedFloat64Array = PackedFloat64Array()
		for knot: float in rail.height_m:
			heights.append(HIGH_RAIL_M)
		rail.height_m = heights
		courses.append([high, config[0], config[1], "I5: the entry of rail %d at %.2f m is out of"
				% [rail.id, rail.entry_s] + " the reach of a baseline jump"])
		var short: RaceCourse = _copy("R03")
		var transfer: RailTransfer = short.rail_transfers[0]
		var from: GrindRail = short.rail_of(transfer.from_rail_id)
		short.rail_of(transfer.to_rail_id).end_s = (transfer.at_s
				+ transfer.window_length(from.speed_cap_mps) + SHORT_RAIL_BEYOND_M)
		courses.append([short, config[0], config[1], "I5: transfer %d needs a lane change faster"
				% transfer.id + " than"])
	var setups: Array[Array] = []
	var made: Array[Array] = []
	for entry: Array in courses:
		setups.append([entry[0], Kit.load_movement(entry[2]), Kit.load_simulation(entry[1])])
		made.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			var rules: TraversalRules = TraversalRules.new(setups[index][0], setups[index][1],
					setups[index][2])
			rules.check()
			made[index].append(rules.problems), setups.size())
	for index: int in courses.size():
		var problems: PackedStringArray = made[index][0]
		check(_named(problems, String(courses[index][3]), ""), "%s, %d ticks/s, %s m/s: %s"
				% [courses[index][3], courses[index][1], courses[index][2], problems])


func test_an_anchor_beyond_a_gate_is_refused_by_the_course_and_by_rule_i6() -> void:
	var course: RaceCourse = _copy("F02")
	course.anchors.append(RecoveryAnchor.create(0, course.finish_s + 5.0, 2))
	var index: int = course.anchors.size() - 1
	check(_named(course.problems(), "anchor %d must lie between the start and the finish gate"
			% index, ""), "the course refuses the anchor: %s" % course.problems())
	for config: Array in _configs():
		var rules: TraversalRules = TraversalRules.new(course, Kit.load_movement(config[1]),
				Kit.load_simulation(config[0]))
		rules.check()
		check(_named(rules.problems, "I6: the anchor at %.2f m of route 0 lies beyond the gate of"
				% (course.finish_s + 5.0), ""), "rule I6 refuses it, %d ticks/s, %s m/s: %s"
				% [config[0], config[1], rules.problems])


func test_a_short_preview_and_a_neighbour_that_does_not_fit_are_refused_by_name() -> void:
	var movement: MovementConfig = Kit.load_movement()
	for assembly: CourseAssembly in [Segments.course(), Segments.alone(&"U06")]:
		var preview: BranchPreview = assembly.previews[0].duplicate() as BranchPreview
		var fork: RouteConnector = assembly.course.connectors[preview.connector]
		preview.marker_s = fork.from_s - 2.0
		var problems: PackedStringArray = preview.problems(fork,
				assembly.course.lane_count_on(fork.from_route), movement.speed_cap_mps,
				movement.lane_change_seconds)
		check(_named(problems, "the preview is too short", ""),
				"a marker 2 m before the fork of %s: %s" % [assembly.course.course_id, problems])
	var narrow: TrackSegmentDefinition = Segments.copy_with_track(
			Segments.registry().find(&"R02"), 1)
	narrow.tracks[1].lane_count = 2
	var problems: PackedStringArray = TrackAssembler.neighbour_problems(
			Segments.registry().find(&"U06"), narrow)
	check(_named(problems, "lane count mismatch on the route 'elevated'", ""),
			"R02 with an elevated piece of two lanes after U06: %s" % problems)


func test_a_merge_into_another_stage_is_refused_by_the_graph_and_the_course() -> void:
	var course: RaceCourse = _copy(Traversal.COURSE)
	var merge: int = -1
	for index: int in course.connectors.size():
		var connector: RouteConnector = course.connectors[index]
		if connector.kind == RouteConnector.Kind.MERGE and connector.from_route == 2:
			merge = index
	if not check(merge >= 0, "the merge of the shortcut"):
		return
	# The shortcut has the gate of the last checkpoint; joined to the main route before that gate,
	# it would put a racer that passed it back in front of it.
	course.connectors[merge].to_s = course.checkpoints[2] - 10.0
	var reason: String = "connector %d leads into another stage" % merge
	check(_named(RouteGraph.new(course).problems(), reason, ""), "the graph: %s"
			% RouteGraph.new(course).problems())
	check(_named(course.problems(), reason, ""), "the course: %s" % course.problems())


## The four configurations, each [rate, speed].
static func _configs() -> Array[Array]:
	var found: Array[Array] = []
	for rate: int in Kit.RATES:
		for speed: float in Traversal.SPEEDS:
			found.append([rate, speed])
	return found


## A copy of the course of a configuration name that a fixture may change throughout.
static func _copy(name: String) -> RaceCourse:
	return Traversal.course_of(name).duplicate_deep(Resource.DEEP_DUPLICATE_ALL) as RaceCourse


## A copy of the course of `name` whose rows of route 0 have the cells of `replaced` (row index:
## cells) and the rows of `added` (position: cells) besides their own.
static func _with_rows(name: String, replaced: Dictionary, added: Dictionary) -> RaceCourse:
	var course: RaceCourse = _copy(name)
	var rows: Dictionary = {}
	for index: int in course.row_s.size():
		rows[course.row_s[index]] = replaced.get(index, course.row_cells[index])
	for at: float in added:
		rows[at] = added[at]
	var positions: Array = rows.keys()
	positions.sort()
	var cells: PackedStringArray = PackedStringArray()
	for at: float in positions:
		cells.append(rows[at])
	course.row_s = PackedFloat64Array(positions)
	course.row_cells = cells
	return course


## Checks each entry [course, rate, speed] of `courses` with the tunables of its configuration,
## side by side. Returns the checkers in the order of the entries.
static func _checked(courses: Array[Array]) -> Array[TraversalChecker]:
	var setups: Array[Array] = []
	var made: Array[Array] = []
	for entry: Array in courses:
		setups.append([entry[0], Kit.load_movement(entry[2]), Kit.load_simulation(entry[1])])
		made.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			var checker: TraversalChecker = TraversalChecker.new(setups[index][0],
					setups[index][1], setups[index][2])
			checker.check()
			made[index].append(checker), setups.size())
	var found: Array[TraversalChecker] = []
	for entry: Array in made:
		found.append(entry[0])
	return found


## True if one of `problems` holds `part` and, if it is not empty, `also`.
static func _named(problems: PackedStringArray, part: String, also: String) -> bool:
	for problem: String in problems:
		if problem.contains(part) and (also.is_empty() or problem.contains(also)):
			return true
	return false
