extends "res://tests/harness/suite.gd"
## The route connectors and the network that the movement reads (docs/TECHNICAL_PLAN.md TD-057;
## docs/plans/PHASE_03.md section 4.5): which connector a racer crosses, by route, position and
## lane; the lane offset and the lateral shift of a lane map; the checks of a lane map.

const WIDTH: float = 2.2


func test_the_lane_centre_is_the_arithmetic_of_the_movement() -> void:
	for lanes: int in [2, 3, 4, 5]:
		for lane: int in lanes:
			check_eq(RouteNetwork.lane_center(lane, lanes, WIDTH),
					(float(lane) - 0.5 * float(lanes - 1)) * WIDTH, "lane %d of %d" % [lane, lanes])
	check_eq(RouteNetwork.lane_center(0, 5, WIDTH), -4.4, "lane 0 of 5")
	check_eq(RouteNetwork.lane_center(1, 2, WIDTH), 1.1, "lane 1 of 2")


func test_a_fork_takes_its_lanes_at_its_point_and_no_others() -> void:
	var network: RouteNetwork = fork_and_merge()
	check_eq(network.route_count(), 2, "routes")
	check_eq(network.lane_count(0), 5, "lanes of the main route")
	check_eq(network.lane_count(1), 2, "lanes of the branch")
	check_eq(network.lane_count(2), 0, "lanes of a route that does not exist")
	for lane: int in 5:
		var expected: int = 0 if lane >= 3 else RouteNetwork.NONE
		check_eq(network.crossed(0, 99.9, 100.1, lane), expected, "lane %d at the fork" % lane)
	check_eq(network.crossed(0, 99.9, 100.0, 3), 0, "a move that ends on the point crosses it")
	check_eq(network.crossed(0, 100.0, 100.2, 3), RouteNetwork.NONE,
			"a move from the point does not")
	check_eq(network.crossed(0, 99.5, 99.9, 3), RouteNetwork.NONE, "a move before the point")
	check_eq(network.crossed(5, 99.9, 100.1, 3), RouteNetwork.NONE, "a route that does not exist")
	check_eq(network.kind_at(0), RouteConnector.Kind.FORK, "kind")
	check_eq(network.to_route_at(0), 1, "target route")
	check_eq(network.from_s_at(0), 100.0, "point")
	check_eq(network.to_s_at(0), 0.0, "start of the branch")
	check_eq(network.lane_offset_at(0), -3, "lane 3 becomes lane 0")
	check_eq(network.lateral_shift_at(0), -1.1 - 2.2, "lateral shift of the fork")
	check_eq(network.drop_height_at(0), 0.0, "a fork does not drop")
	# A fork of the lanes in the middle takes neither the lanes below them nor the lanes above.
	var middle: Array[RouteConnector] = [
		RouteConnector.create(RouteConnector.Kind.FORK, 0, 100.0, 1, 0.0,
				PackedInt32Array([1, 2]), PackedInt32Array([0, 1])),
	]
	var inner: RouteNetwork = RouteNetwork.new(PackedInt32Array([5, 2]), WIDTH, middle,
			PackedFloat64Array([0.0]))
	for lane: int in 5:
		check_eq(inner.crossed(0, 99.9, 100.1, lane),
				0 if lane == 1 or lane == 2 else RouteNetwork.NONE,
				"lane %d at a fork of the lanes 1 and 2" % lane)


func test_a_merge_takes_every_lane_at_the_end_of_its_route() -> void:
	var network: RouteNetwork = fork_and_merge()
	for lane: int in 2:
		check_eq(network.crossed(1, 49.9, 50.1, lane), 1, "lane %d at the end of the branch" % lane)
	check_eq(network.crossed(0, 49.9, 50.1, 0), RouteNetwork.NONE, "the main route has no merge")
	check_eq(network.kind_at(1), RouteConnector.Kind.DROP, "kind")
	check_eq(network.to_s_at(1), 160.0, "joining point")
	check_eq(network.lane_offset_at(1), 3, "lane 0 becomes lane 3")
	check_eq(network.lateral_shift_at(1), 2.2 + 1.1, "lateral shift back")
	check_eq(network.drop_height_at(1), 4.0, "height of the drop")
	# Every lane moves by the same shift: a racer keeps its place in the world.
	for lane: int in 2:
		check_eq(RouteNetwork.lane_center(lane, 2, WIDTH) + network.lateral_shift_at(1),
				RouteNetwork.lane_center(lane + 3, 5, WIDTH), "lane %d lands on its centre" % lane)


func test_the_lane_map_checks_name_their_reason() -> void:
	var fine: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, 100.0, 1, 0.0,
			PackedInt32Array([3, 4]), PackedInt32Array([0, 1]))
	check_eq(fine.lane_map_problems(5, 2), PackedStringArray(), "a fork of lanes 3 and 4")
	var outside: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, 100.0, 1,
			0.0, PackedInt32Array([4, 5]), PackedInt32Array([1, 2]))
	var found: PackedStringArray = outside.lane_map_problems(5, 2)
	check_eq(found.size(), 2, "both lanes out of range: %s" % [found])
	for problem: String in found:
		check_contains(problem, "out of range", "named reason")
	var gap: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, 100.0, 1, 0.0,
			PackedInt32Array([2, 4]), PackedInt32Array([0, 1]))
	check_eq(gap.lane_map_problems(5, 2), PackedStringArray([
			"the lane map must take consecutive lanes to consecutive lanes"]), "a lane skipped")
	var partial: RouteConnector = RouteConnector.create(RouteConnector.Kind.MERGE, 1, 50.0, 0,
			160.0, PackedInt32Array([0]), PackedInt32Array([3]))
	check_eq(partial.lane_map_problems(2, 5), PackedStringArray([
			"a merge or a drop must map every lane of route 1"]), "a merge of one of two lanes")
	var empty: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, 100.0, 1, 0.0,
			PackedInt32Array(), PackedInt32Array())
	check_eq(empty.lane_map_problems(5, 2).size(), 1, "a map without lanes")


## A 5-lane main route and a 2-lane branch: a fork of lanes 3 and 4 at 100 m, and a drop of 4 m
## from the end of the branch (50 m) on to lanes 3 and 4 of the main route at 160 m.
func fork_and_merge() -> RouteNetwork:
	var connectors: Array[RouteConnector] = [
		RouteConnector.create(RouteConnector.Kind.FORK, 0, 100.0, 1, 0.0,
				PackedInt32Array([3, 4]), PackedInt32Array([0, 1])),
		RouteConnector.create(RouteConnector.Kind.DROP, 1, 50.0, 0, 160.0,
				PackedInt32Array([0, 1]), PackedInt32Array([3, 4])),
	]
	return RouteNetwork.new(PackedInt32Array([5, 2]), WIDTH, connectors,
			PackedFloat64Array([0.0, 4.0]))
