extends "res://tests/harness/suite.gd"
## "Each template alone (with lead-in and finish) and the assembled course pass the safe-option
## check of every proxy on every route at 12 and 18 m/s and at 60 and 120 ticks/s" (task
## `03-segment-templates`; 03 "Every template independently playable"; plan section 4.6). The
## check is the one of tests/race/test_course_safe_options.gd, made per route
## (tests/track_generation/segment_kit.gd): for each proxy a racer starts one second before it, in
## its lane and at full speed, and the recording pilot drives it past with its plain settings; no
## run may end in a hit or a fall. Every lane of the marked drop of R04 gets a run of its own, in
## which the racer must take off from the deck and land, with no press.
##
## The speeds and the tick rates are the validation metadata of the templates, which
## tests/track_generation/test_segment_registry.gd compares with the tunables.

const Segments := preload("res://tests/track_generation/segment_kit.gd")

## The proxies of the Phase 03 course, which are those of the eight templates together.
const PROXIES: int = 48
## The lanes of the deck of the marked drop: one launch run each.
const DROP_LANES: int = 3


## About 400 short runs with the pilot.
func get_timeout_msec() -> int:
	return 30000


func test_every_proxy_of_the_course_has_a_safe_option_at_the_base_speed() -> void:
	check_course(12.0)


func test_every_proxy_of_the_course_has_a_safe_option_at_the_speed_cap() -> void:
	check_course(18.0)


func test_every_proxy_of_each_template_alone_has_a_safe_option_at_the_base_speed() -> void:
	check_templates(12.0)


func test_every_proxy_of_each_template_alone_has_a_safe_option_at_the_speed_cap() -> void:
	check_templates(18.0)


func test_every_row_leaves_a_lane_free_and_room_for_two_lane_changes_at_the_cap() -> void:
	var course: RaceCourse = Segments.course().course
	var movement: MovementConfig = Segments.Kit.load_movement()
	var needed: float = (2.0 * movement.lane_change_seconds * movement.speed_cap_mps
			+ movement.racer_length_m)
	var rows: int = 0
	for route_id: int in course.route_count():
		var view: RaceCourse = Segments.view_of(course, route_id)
		var starts: Dictionary[int, float] = {}
		var ends: Dictionary[int, float] = {}
		for proxy: CollisionProxy in view.build_proxies():
			var row: int = proxy.id / RaceCourse.ROW_ID_STEP - 1
			starts[row] = minf(starts.get(row, INF), RaceCourse.reach_start(proxy))
			ends[row] = maxf(ends.get(row, -INF), RaceCourse.reach_end(proxy))
		for row: int in view.row_s.size():
			rows += 1
			check(view.row_cells[row].contains(RaceCourse.FREE_CELL),
					"route %d, row %d leaves a lane free" % [route_id, row])
			if row > 0:
				var room: float = float(starts[row]) - float(ends[row - 1])
				check(room >= needed, "route %d, room between row %d and row %d: %s m of %s m"
						% [route_id, row - 1, row, room, needed])
	check_eq(rows, 26, "rows of the course on its three routes")


## The safe-option runs of the assembled course at `speed`, at both tick rates.
func check_course(speed: float) -> void:
	var assembly: CourseAssembly = Segments.course()
	if not check(assembly.is_valid(), "the course is assembled: %s" % assembly.problems):
		return
	for rate: int in Segments.Kit.RATES:
		var counts: Dictionary[String, int] = {}
		var failures: PackedStringArray = Segments.safe_option_failures(assembly.course, speed,
				rate, counts)
		var note: String = "at %s m/s and %d ticks per second" % [speed, rate]
		for failure: String in failures:
			fail("%s, %s" % [failure, note])
		check_eq(failures.size(), 0, "proxies of the course without a safe option, %s" % note)
		check_eq(counts.get("runs", 0), PROXIES, "runs into the proxies of the course, %s" % note)
		check_eq(counts.get("launch_runs", 0), DROP_LANES, "runs over the marked drop, %s" % note)


## The safe-option runs of every template alone at `speed`, at both tick rates.
func check_templates(speed: float) -> void:
	for rate: int in Segments.Kit.RATES:
		var counts: Dictionary[String, int] = {}
		var note: String = "at %s m/s and %d ticks per second" % [speed, rate]
		for id: StringName in Segments.registry().ids():
			var assembly: CourseAssembly = Segments.alone(id)
			if not check(assembly.is_valid(), "%s alone is assembled: %s"
					% [id, assembly.problems]):
				continue
			var failures: PackedStringArray = Segments.safe_option_failures(assembly.course,
					speed, rate, counts)
			for failure: String in failures:
				fail("%s alone: %s, %s" % [id, failure, note])
			check_eq(failures.size(), 0, "proxies of %s alone without a safe option, %s"
					% [id, note])
		check_eq(counts.get("runs", 0), PROXIES, "runs into the proxies of the eight templates, %s"
				% note)
		check_eq(counts.get("launch_runs", 0), DROP_LANES, "runs over the marked drop of R04, %s"
				% note)
