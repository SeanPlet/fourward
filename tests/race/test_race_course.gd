extends "res://tests/harness/suite.gd"
## The greybox course of Phase 01 (docs/plans/PHASE_01.md section 4.4) and the class that holds
## it: its structure, its mapping from track-local to world coordinates through one centreline
## function, and the reasons for which `RaceCourse.problems` refuses a course.
##
## That every hazard of the course leaves a safe option is shown by
## tests/race/test_course_safe_options.gd; the values of the data file are compared with their
## sources by tests/data/test_course_data.gd.

const Kit := preload("res://tests/race/race_kit.gd")

const MAPS_FOLDER: String = "res://resources/maps/"
## The task asks for a route of at least this length, and for a clean run at the base speed
## that lasts 45 to 75 seconds.
const MIN_FINISH_M: float = 600.0
const MIN_CLEAN_SECONDS: float = 45.0
const MAX_CLEAN_SECONDS: float = 75.0
const MIN_STAGES: int = 3
## The simulation scripts that may name the world mapping: the course alone (R4).
const SIMULATION_FOLDERS: PackedStringArray = [
	"res://scripts/core", "res://scripts/movement", "res://scripts/race",
]
const COURSE_SCRIPT: String = "res://scripts/race/race_course.gd"


## A course with another centreline: a quarter turn to the right around the start. A curved
## course of Phase 03 changes this one function and nothing else.
class TurnedCourse:
	extends RaceCourse

	func centerline_transform(_route_id: int, s: float) -> Transform3D:
		return Transform3D(Basis(Vector3.UP, -0.5 * PI), Vector3(s, 0.0, 0.0))


func test_the_greybox_course_is_a_typed_resource_under_resources_maps() -> void:
	check(Kit.COURSE_PATH.begins_with(MAPS_FOLDER), "the course lies under %s" % MAPS_FOLDER)
	var loaded: Resource = load(Kit.COURSE_PATH) as Resource
	if not check_not_null(loaded, "%s loads" % Kit.COURSE_PATH):
		return
	check(loaded is RaceCourse, "the file is a RaceCourse")
	var course: RaceCourse = loaded as RaceCourse
	check_eq(course.course_id, &"greybox_01", "id of the course")
	check_eq(course.problems(), PackedStringArray(), "problems of the course")
	var text: String = FileAccess.get_file_as_string(Kit.COURSE_PATH)
	check_contains(text, "script_class=\"RaceCourse\"", "the file names its class")


func test_the_course_has_five_lanes_one_long_route_stages_a_finish_gate_and_anchors() -> void:
	var course: RaceCourse = Kit.load_course()
	var movement: MovementConfig = Kit.load_movement()
	check_eq(course.lane_count, 5, "lanes")
	check_eq(course.lane_width_m, 2.2, "lane width in metres")
	check_eq(course.lane_count, movement.lane_count, "the lanes of the movement tunables")
	check_eq(course.lane_width_m, movement.lane_width_m, "the lane width of the tunables")
	check(course.finish_s >= MIN_FINISH_M, "the finish gate lies at %s m" % course.finish_s)
	check(course.route_length_m > course.finish_s,
			"the surface goes on behind the finish gate: %s m" % course.route_length_m)
	var clean_seconds: float = course.finish_s / movement.base_speed_mps
	check(clean_seconds >= MIN_CLEAN_SECONDS and clean_seconds <= MAX_CLEAN_SECONDS,
			"a run at the base speed lasts %s s" % clean_seconds)
	check(course.stage_count() >= MIN_STAGES, "stages: %d" % course.stage_count())
	check_eq(course.stage_count(), course.checkpoints.size() + 1, "one stage per gate")
	var previous: float = 0.0
	for stage: int in course.stage_count():
		check(course.gate_s(stage) > previous, "gate %d lies beyond the gate before it" % stage)
		previous = course.gate_s(stage)
	check_eq(course.gate_s(course.stage_count() - 1), course.finish_s,
			"the last stage ends at the finish gate")
	check(course.anchors.size() >= 1, "recovery anchors: %d" % course.anchors.size())
	for anchor: RecoveryAnchor in course.anchors:
		check_eq(anchor.problems(course.lane_count), PackedStringArray(), "problems of an anchor")
		check(anchor.s > 0.0 and anchor.s < course.finish_s, "the anchor at %s m is on the course"
				% anchor.s)
	check_eq(course.start_lanes.size(), RaceState.MAX_RACERS, "start lanes, one per slot")
	var seen: Dictionary[int, bool] = {}
	for lane: int in course.start_lanes:
		check(lane >= 0 and lane < course.lane_count and not seen.has(lane),
				"the start lane %d exists and is used once" % lane)
		seen[lane] = true
	check(course.countdown_seconds > 0.0 and course.time_limit_seconds > clean_seconds,
			"the hard limit of %s s is longer than a clean run" % course.time_limit_seconds)


func test_the_course_holds_every_hazard_type_one_gap_and_one_scheduled_blocker() -> void:
	var course: RaceCourse = Kit.load_course()
	var proxies: Array[CollisionProxy] = course.build_proxies()
	var per_kind: Dictionary[StringName, int] = {}
	var scheduled: Array[CollisionProxy] = []
	var ids: Dictionary[int, bool] = {}
	for proxy: CollisionProxy in proxies:
		per_kind[proxy.kind_tag()] = int(per_kind.get(proxy.kind_tag(), 0)) + 1
		check(not ids.has(proxy.id), "the id %d stands once" % proxy.id)
		ids[proxy.id] = true
		check_eq(proxy.problems(), PackedStringArray(), "problems of proxy %d" % proxy.id)
		if proxy.schedule != null:
			scheduled.append(proxy)
	check(int(per_kind.get(CollisionProxy.TAG_LOW, 0)) >= 4, "low barricades: %d"
			% per_kind.get(CollisionProxy.TAG_LOW, 0))
	check(int(per_kind.get(CollisionProxy.TAG_OVERHEAD, 0)) >= 4, "overhead signs: %d"
			% per_kind.get(CollisionProxy.TAG_OVERHEAD, 0))
	check(int(per_kind.get(CollisionProxy.TAG_BLOCKS, 0)) >= 4, "full blockers: %d"
			% per_kind.get(CollisionProxy.TAG_BLOCKS, 0))
	check_eq(int(per_kind.get(CollisionProxy.TAG_GAP, 0)), 1, "gaps")
	if check_eq(scheduled.size(), 1, "blockers on a schedule"):
		var train: CollisionProxy = scheduled[0]
		check_eq(train.kind_tag(), CollisionProxy.TAG_BLOCKS, "the scheduled proxy is a blocker")
		check(train.is_major(), "its hit is a major impact")
		check(train.schedule.delta_s != 0.0 and train.schedule.travel_seconds > 0.0,
				"it moves along the route on a linear schedule")
	check_eq(proxies.size(), cell_count(course), "one proxy for every cell with a key")
	for rate: int in Kit.RATES:
		var field: HazardField = HazardField.new(proxies, Kit.load_simulation(rate))
		check_eq(field.problems(), PackedStringArray(), "problems of the field at %d ticks/s"
				% rate)
		check_eq(field.size(), proxies.size(), "proxies of the field at %d ticks/s" % rate)


func test_every_row_places_its_cells_in_its_lanes_with_the_documented_ids() -> void:
	var course: RaceCourse = Kit.load_course()
	var proxies: Array[CollisionProxy] = course.build_proxies()
	var by_id: Dictionary[int, CollisionProxy] = {}
	for proxy: CollisionProxy in proxies:
		by_id[proxy.id] = proxy
	check_eq(course.row_s.size(), course.row_cells.size(), "rows and their positions")
	for row: int in course.row_s.size():
		var cells: String = course.row_cells[row]
		check(cells.contains(RaceCourse.FREE_CELL), "row %d at %s m leaves a lane free"
				% [row, course.row_s[row]])
		for lane: int in course.lane_count:
			var id: int = course.proxy_id(row, lane)
			check_eq(id, (row + 1) * RaceCourse.ROW_ID_STEP + lane, "id of row %d, lane %d"
					% [row, lane])
			if cells[lane] == RaceCourse.FREE_CELL:
				check(not by_id.has(id), "the free cell of row %d, lane %d places nothing"
						% [row, lane])
				continue
			if not check(by_id.has(id), "the cell of row %d, lane %d places proxy %d"
					% [row, lane, id]):
				continue
			var proxy: CollisionProxy = by_id[id]
			var shape: CollisionProxy = course.shapes[course.shape_keys.find(cells[lane])]
			check_eq(proxy.kind_tag(), shape.kind_tag(), "kind of proxy %d" % id)
			check_eq(0.5 * (proxy.s_min + proxy.s_max),
					course.row_s[row] + 0.5 * (shape.s_min + shape.s_max),
					"place of proxy %d along the route" % id)
			check_near(0.5 * (proxy.lateral_min + proxy.lateral_max), course.lane_center(lane),
					0.000000001, "proxy %d stands in the centre of lane %d" % [id, lane])
	# The ids that the recovery scenarios and the documents name.
	check_eq(by_id[12].kind_tag(), CollisionProxy.TAG_LOW, "proxy 12 is the first low barricade")
	check(by_id[142].is_gap(), "proxy 142 is the gap")
	check(by_id[202].schedule != null, "proxy 202 is the scheduled blocker")


func test_the_lane_centres_are_the_ones_of_the_movement_tunables() -> void:
	var course: RaceCourse = Kit.load_course()
	var params: MovementParams = MovementParams.new(Kit.load_movement(), Kit.load_simulation())
	for lane: int in course.lane_count:
		check_eq(course.lane_center(lane), params.lane_center(lane), "centre of lane %d" % lane)
	check_eq(course.lane_center(2), 0.0, "the middle lane lies on the centreline")
	check_eq(course.lane_center(0), -4.4, "the left lane")


func test_the_world_mapping_goes_through_the_one_centreline_function() -> void:
	var course: RaceCourse = Kit.load_course()
	# This course is straight and runs along the negative z axis: x to the right, y up.
	check_eq(course.centerline_transform(0, 0.0), Transform3D.IDENTITY, "frame at the start")
	check_eq(course.centerline_transform(0, 250.0).origin, Vector3(0.0, 0.0, -250.0),
			"the centreline after 250 m")
	check_eq(course.to_world(0, 10.0, 2.2, 1.5), Vector3(2.2, 1.5, -10.0),
			"10 m along, 2.2 m to the right, 1.5 m up")
	check_eq(course.to_world(0, 720.0, -4.4, 0.0), Vector3(-4.4, 0.0, -720.0),
			"the left lane at the finish gate")
	# Behind the start line the centreline runs on backwards: the follow camera stands there at
	# the start of a race (repair 03-segment-templates-fix1-1: a mapping that stopped at 0 m put
	# that camera on the start line).
	check_eq(course.centerline_transform(0, -6.5), Transform3D(Basis.IDENTITY,
			Vector3(0.0, 0.0, 6.5)), "the frame 6.5 m behind the start line")
	check_eq(course.to_world(0, -6.5, 2.2, 1.5), Vector3(2.2, 1.5, 6.5),
			"6.5 m behind the start line, 2.2 m to the right, 1.5 m up")
	check_eq(course.plan_at(0, -6.5), PackedFloat64Array([0.0, -6.5, 0.0]),
			"the same place seen from above")
	# A route 0 without knots takes a short way that builds no list: the place of `plan_at`.
	check(course.centerline_s.is_empty(), "this course has no knots")
	for s: float in [-6.5, 0.0, 10.0, 250.0, 720.0]:
		var plan: PackedFloat64Array = course.plan_at(0, s)
		var height: float = CourseRoute.profile_at(course.elevation_s, course.elevation_m, s)
		check_eq(course.centerline_transform(0, s), Transform3D(Basis.IDENTITY,
				Vector3(plan[0], height, -plan[1])), "the short way at %s m" % s)
	# A line with knots: backwards in its first heading, and beyond its last knot in its last.
	var knots_s: PackedFloat64Array = PackedFloat64Array([0.0, 20.0])
	var behind: PackedFloat64Array = CourseRoute.plan_at(knots_s,
			PackedFloat64Array([90.0, 90.0]), -4.0)
	check_near(behind[0], -4.0, 0.000001, "a line that starts to the right: 4 m to the left")
	check_near(behind[1], 0.0, 0.000001, "and no way along")
	check_near(behind[2], 0.5 * PI, 0.000001, "in its first heading")
	var beyond: PackedFloat64Array = CourseRoute.plan_at(knots_s,
			PackedFloat64Array([0.0, 90.0]), 30.0)
	check_near(beyond[0], 40.0 / PI + 10.0, 0.000001, "a quarter turn of 20 m, then 10 m across")
	check_near(beyond[1], 40.0 / PI, 0.000001, "the way along of the quarter turn alone")
	# A course with another centreline moves every mapped point with it.
	var turned: TurnedCourse = TurnedCourse.new()
	var frame: Transform3D = turned.centerline_transform(0, 10.0)
	var mapped: Vector3 = turned.to_world(0, 10.0, 2.2, 1.5)
	check(mapped.is_equal_approx(frame.origin + frame.basis.x * 2.2 + frame.basis.y * 1.5),
			"to_world uses the frame of centerline_transform: %s" % mapped)
	check(mapped.is_equal_approx(Vector3(10.0, 1.5, 2.2)),
			"the turned course runs along x, and its right is z: %s" % mapped)


func test_no_other_simulation_script_names_the_world_mapping() -> void:
	# R4: the simulation works in track-local coordinates. World coordinates are derived for
	# the presentation, in the course and nowhere else.
	var read: int = 0
	for folder: String in SIMULATION_FOLDERS:
		for file: String in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			var path: String = folder.path_join(file)
			var source: String = FileAccess.get_file_as_string(path)
			read += 1
			if path == COURSE_SCRIPT:
				check(source.contains("func centerline_transform(")
						and source.contains("func to_world("), "the course holds the mapping")
				continue
			for word: String in ["centerline_transform", "to_world", "Transform3D", "Vector3"]:
				check(not source.contains(word), "%s does not name %s" % [path, word])
	check(read >= 30, "simulation scripts that were read: %d" % read)


func test_reach_is_the_box_widened_by_the_schedule() -> void:
	var course: RaceCourse = Kit.load_course()
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.schedule == null:
			check_eq(RaceCourse.reach_start(proxy), proxy.s_min, "reach of proxy %d" % proxy.id)
			check_eq(RaceCourse.reach_end(proxy), proxy.s_max, "reach of proxy %d" % proxy.id)
		else:
			# The scheduled blocker comes towards the racers and goes back.
			check_eq(RaceCourse.reach_start(proxy), proxy.s_min + proxy.schedule.delta_s,
					"the reach of proxy %d starts where its way ends" % proxy.id)
			check_eq(RaceCourse.reach_end(proxy), proxy.s_max, "and ends where it stands")
		check(RaceCourse.reach_start(proxy) > 0.0
				and RaceCourse.reach_end(proxy) < course.finish_s,
				"proxy %d lies between the start and the finish gate" % proxy.id)


func test_a_gap_needs_an_anchor_with_nothing_between_the_two() -> void:
	# KI-042: a racer that is hit between its anchor and the gap would meet the gap again.
	var without: RaceCourse = Kit.load_course()
	without.anchors = []
	check(has_problem(without.problems(), "the gap 142 has no recovery anchor"),
			"a gap without an anchor: %s" % str(without.problems()))
	var ahead_only: RaceCourse = Kit.load_course()
	ahead_only.anchors = [RecoveryAnchor.create(0, 310.0, 2)]
	check(has_problem(ahead_only.problems(), "the gap 142 has no recovery anchor"),
			"an anchor beyond the gap does not serve it: %s" % str(ahead_only.problems()))
	# The anchor 15 m further back: the low barricades of the row at 280 m stand between.
	var far: RaceCourse = Kit.load_course()
	far.anchors = [RecoveryAnchor.create(0, 275.0, 2)]
	var found: PackedStringArray = far.problems()
	check(has_problem(found, "proxy 131 lies between the gap 142 and its recovery anchor")
			and has_problem(found, "proxy 133 lies between the gap 142"),
			"proxies between a gap and its anchor: %s" % str(found))
	# On another route the anchor does not serve the gap.
	var other_route: RaceCourse = Kit.load_course()
	other_route.anchors = [RecoveryAnchor.create(1, 290.0, 2)]
	check(has_problem(other_route.problems(), "the gap 142 has no recovery anchor"),
			"an anchor of another route: %s" % str(other_route.problems()))


func test_an_anchor_must_be_on_the_course_and_clear_of_every_proxy() -> void:
	var inside: RaceCourse = Kit.load_course()
	inside.anchors.append(RecoveryAnchor.create(0, 280.0, 1))
	check(has_problem(inside.problems(), "is not clear of proxy 131"),
			"an anchor inside a low barricade: %s" % str(inside.problems()))
	var close: RaceCourse = Kit.load_course()
	close.anchors.append(RecoveryAnchor.create(0, 279.0, 1))
	check(has_problem(close.problems(), "is not clear of proxy 131"),
			"an anchor 0.8 m before a proxy: %s" % str(close.problems()))
	var beside: RaceCourse = Kit.load_course()
	beside.anchors.append(RecoveryAnchor.create(0, 280.0, 2))
	check_eq(beside.problems(), PackedStringArray(), "an anchor in the free lane of that row")
	var in_the_way: RaceCourse = Kit.load_course()
	in_the_way.anchors.append(RecoveryAnchor.create(0, 410.0, 2))
	check(has_problem(in_the_way.problems(), "is not clear of proxy 202"),
			"an anchor on the way of the scheduled blocker: %s" % str(in_the_way.problems()))
	var beyond: RaceCourse = Kit.load_course()
	beyond.anchors.append(RecoveryAnchor.create(0, beyond.finish_s, 2))
	check(has_problem(beyond.problems(), "must lie between the start and the finish gate"),
			"an anchor on the finish gate: %s" % str(beyond.problems()))
	var no_lane: RaceCourse = Kit.load_course()
	no_lane.anchors.append(RecoveryAnchor.create(0, 50.0, 5))
	check(has_problem(no_lane.problems(), "lane must be 0 to 4"),
			"an anchor in a lane that does not exist: %s" % str(no_lane.problems()))
	var missing: RaceCourse = Kit.load_course()
	missing.anchors.append(null)
	check(has_problem(missing.problems(), "is missing"), "an empty entry: %s"
			% str(missing.problems()))


func test_rows_and_shapes_that_do_not_fit_are_reported() -> void:
	var unknown: RaceCourse = Kit.load_course()
	unknown.row_cells[0] = "..X.."
	check(has_problem(unknown.problems(), "row 0 names the unknown shape 'X'"),
			"an unknown key: %s" % str(unknown.problems()))
	var short: RaceCourse = Kit.load_course()
	short.row_cells[3] = "..O."
	check(has_problem(short.problems(), "row 3 must have one cell for each of the 5 lanes"),
			"a row with four cells: %s" % str(short.problems()))
	var disordered: RaceCourse = Kit.load_course()
	disordered.row_s[5] = disordered.row_s[4]
	check(has_problem(disordered.problems(), "row 5 must lie beyond the row before it"),
			"two rows at one place: %s" % str(disordered.problems()))
	var uneven: RaceCourse = Kit.load_course()
	uneven.row_s.remove_at(uneven.row_s.size() - 1)
	check(has_problem(uneven.problems(), "row_s and row_cells must have the same number"),
			"a row without a position: %s" % str(uneven.problems()))
	var fewer_shapes: RaceCourse = Kit.load_course()
	fewer_shapes.shapes.remove_at(0)
	check(has_problem(fewer_shapes.problems(), "shape_keys and shapes must have the same"),
			"a key without a shape: %s" % str(fewer_shapes.problems()))
	var no_shape: RaceCourse = Kit.load_course()
	no_shape.shapes[1] = null
	check(has_problem(no_shape.problems(), "the shape of the key 'O' is missing"),
			"an empty shape: %s" % str(no_shape.problems()))
	var twice: RaceCourse = Kit.load_course()
	twice.shape_keys[1] = "L"
	check(has_problem(twice.problems(), "must be one character"), "a key that stands twice: %s"
			% str(twice.problems()))
	var free_key: RaceCourse = Kit.load_course()
	free_key.shape_keys[0] = RaceCourse.FREE_CELL
	check(has_problem(free_key.problems(), "must be one character"),
			"the free cell as a key: %s" % str(free_key.problems()))
	var past_finish: RaceCourse = Kit.load_course()
	past_finish.row_s[past_finish.row_s.size() - 1] = past_finish.finish_s - 0.1
	check(has_problem(past_finish.problems(), "must lie between the start and the finish gate"),
			"a proxy that reaches over the finish gate: %s" % str(past_finish.problems()))
	var at_start: RaceCourse = Kit.load_course()
	at_start.row_s[0] = 0.1
	check(has_problem(at_start.problems(), "must lie between the start and the finish gate"),
			"a proxy that reaches behind the start: %s" % str(at_start.problems()))


func test_gates_lanes_and_durations_that_cannot_run_a_race_are_reported() -> void:
	var close: RaceCourse = Kit.load_course()
	close.checkpoints = PackedFloat64Array([190.0, 190.5, 550.0])
	check(has_problem(close.problems(), "gate 1 must lie at least"),
			"two gates half a metre apart: %s" % str(close.problems()))
	var disordered: RaceCourse = Kit.load_course()
	disordered.checkpoints = PackedFloat64Array([370.0, 190.0, 550.0])
	check(has_problem(disordered.problems(), "gate 1 must lie at least"),
			"checkpoints out of order: %s" % str(disordered.problems()))
	var beyond_finish: RaceCourse = Kit.load_course()
	beyond_finish.checkpoints = PackedFloat64Array([190.0, 370.0, 720.0])
	check(has_problem(beyond_finish.problems(), "gate 3 must lie at least"),
			"a checkpoint on the finish gate: %s" % str(beyond_finish.problems()))
	var short_route: RaceCourse = Kit.load_course()
	short_route.route_length_m = short_route.finish_s - 1.0
	check(has_problem(short_route.problems(), "route_length_m must not be below finish_s"),
			"a finish gate beyond the surface: %s" % str(short_route.problems()))
	var no_start: RaceCourse = Kit.load_course()
	no_start.start_lanes = PackedInt32Array()
	check(has_problem(no_start.problems(), "start_lanes must name a lane"),
			"no start lane: %s" % str(no_start.problems()))
	var bad_start: RaceCourse = Kit.load_course()
	bad_start.start_lanes = PackedInt32Array([2, 5])
	check(has_problem(bad_start.problems(), "the start lane 5 does not exist"),
			"a start lane that does not exist: %s" % str(bad_start.problems()))
	var no_lanes: RaceCourse = Kit.load_course()
	no_lanes.lane_count = 0
	check_eq(no_lanes.problems(), PackedStringArray(["lane_count must be at least 1"]),
			"a course without lanes is reported alone")
	var durations: RaceCourse = Kit.load_course()
	durations.countdown_seconds = 0.0
	durations.time_limit_seconds = -1.0
	durations.lane_width_m = 0.0
	var found: PackedStringArray = durations.problems()
	check(has_problem(found, "countdown_seconds must be positive")
			and has_problem(found, "time_limit_seconds must be positive")
			and has_problem(found, "lane_width_m must be positive"),
			"durations and a lane width that are not positive: %s" % str(found))
	var not_finite: RaceCourse = Kit.load_course()
	not_finite.finish_s = NAN
	not_finite.checkpoints[1] = INF
	not_finite.row_s[2] = NAN
	check_eq(not_finite.problems(), PackedStringArray(["finish_s must be a finite number",
			"every checkpoint must be a finite number",
			"every row position must be a finite number"]),
			"values that are not finite numbers are reported alone")


func test_a_copy_of_the_course_for_a_test_leaves_the_data_file_as_it_is() -> void:
	# The suites change copies of the course. A change that reached the cached resource of the
	# data file would reach every later race of the test run.
	var copy: RaceCourse = Kit.load_course()
	copy.row_cells[0] = "BBBBB"
	copy.row_s[0] = 1.0
	copy.checkpoints[0] = 5.0
	copy.start_lanes[0] = 4
	copy.shape_keys[0] = "Z"
	copy.shapes.clear()
	copy.anchors.clear()
	copy.finish_s = 10.0
	var data: RaceCourse = load(Kit.COURSE_PATH) as RaceCourse
	check_eq(data.row_cells[0], "..L..", "first row of the data")
	check_eq(data.row_s[0], 40.0, "position of the first row of the data")
	check_eq(data.checkpoints[0], 190.0, "first checkpoint of the data")
	check_eq(data.start_lanes[0], 2, "start lane of slot 0 of the data")
	check_eq(data.shape_keys[0], "L", "first key of the data")
	check_eq(data.shapes.size(), 5, "shapes of the data")
	check_eq(data.anchors.size(), 4, "anchors of the data")
	check_eq(data.finish_s, 720.0, "finish gate of the data")
	check_eq(data.problems(), PackedStringArray(), "problems of the data")
	var open: RaceCourse = Kit.load_open_course(PackedFloat64Array([50.0, 100.0]), 150.0)
	check_eq(open.problems(), PackedStringArray(), "problems of an open course of the kit")
	check_eq(open.build_proxies().size(), 0, "proxies of an open course")
	check_eq(data.row_s.size(), 32, "rows of the data after an open course was made")


## True if one of the problems contains the text.
func has_problem(problems: PackedStringArray, fragment: String) -> bool:
	for problem: String in problems:
		if problem.contains(fragment):
			return true
	return false


## The cells of the course that hold a key.
func cell_count(course: RaceCourse) -> int:
	var count: int = 0
	for cells: String in course.row_cells:
		count += cells.length() - cells.count(RaceCourse.FREE_CELL)
	return count
