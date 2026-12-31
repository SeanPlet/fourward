extends "res://tests/harness/suite.gd"
## Rule 10 of docs/TRACK_SEGMENT_GUIDE.md section 9 on the assembled course: every row leaves a
## lane free, with room for two lane changes at the speed cap before the next row of its route.
##
## Until task 03-traversal-validation this suite also drove the recording pilot into every proxy
## of every route of the course and of each template alone at 12 and 18 m/s and at 60 and 120
## ticks per second, and over every lane of the marked drop (task 03-segment-templates). Rule 18
## of the guide had that check replaced by the reachability checker, which now proves rule I1
## for every row from every state of the reachable set at both speeds and rates and replays every
## safe path of the course in `RaceSimulation`
## (tests/track_generation/test_traversal_reachability.gd); the lanes of the drop deck take off
## without a press and land without a hit in tests/track_generation/test_traversal_rules.gd.

const Segments := preload("res://tests/track_generation/segment_kit.gd")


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
