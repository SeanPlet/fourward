extends "res://tests/harness/suite.gd"
## `HazardField` (docs/ARCHITECTURE.md section 4.14; docs/TECHNICAL_PLAN.md TD-031): the
## proxies of a course prepared for one tick rate. The suite checks the box of a proxy at a
## tick, the moment at which a moving racer volume meets a moving box on hand-made cases, the
## three queries of the integrator, and that the queries, which visit only the proxies near the
## racer, give the answers of a search through all proxies.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

const SEED: int = 20261223
const EPSILON: float = 0.000000000001
## The racer volume of the hand-made cases: 0.5 m long and wide, 1.75 m high. These numbers
## and the places of the cases are sums of powers of two, which a float holds exactly, so a
## case in which two faces only touch is exactly that.
const HALF: float = 0.25
const TALL: float = 1.75
const LOW: float = 0.75
const BLOCKS: StringName = CollisionProxy.TAG_BLOCKS
const GAP: StringName = CollisionProxy.TAG_GAP
const MAJOR: StringName = CollisionProxy.TAG_MAJOR


func get_timeout_msec() -> int:
	return 20000


func test_a_field_keeps_the_proxies_in_their_order() -> void:
	var simulation: SimulationConfig = Fixture.load_simulation_config()
	var proxies: Array[CollisionProxy] = [
		Kit.box(11, [BLOCKS], [50.0, 51.0, -1.0, 1.0, 0.0, 3.0]),
		Kit.box(4, [CollisionProxy.TAG_LOW, MAJOR], [10.0, 10.4, -1.0, 1.0, 0.0, 0.6]),
		Kit.box(30, [GAP], [20.0, 25.0, -1.1, 1.1, 0.0, 0.0]),
		Kit.box(8, [CollisionProxy.TAG_OVERHEAD], [5.0, 5.4, -1.0, 1.0, 1.0, 3.0]),
	]
	var field: HazardField = HazardField.new(proxies, simulation)
	check_eq(field.problems(), PackedStringArray(), "problems of the field")
	check_eq(field.size(), 4, "proxies")
	var ids: PackedInt64Array = PackedInt64Array()
	var kinds: Array[StringName] = []
	var gaps: Array[bool] = []
	var majors: Array[bool] = []
	for index: int in field.size():
		ids.append(field.id_at(index))
		kinds.append(field.kind_tag_at(index))
		gaps.append(field.is_gap(index))
		majors.append(field.is_major(index))
		check_eq(field.index_of(field.id_at(index)), index, "index of the id at %d" % index)
		check_eq(field.box_at(index, 0), Kit.own_box(proxies[index], simulation, 0),
				"box of the proxy at %d" % index)
	check_eq(ids, PackedInt64Array([11, 4, 30, 8]), "ids in the order of the list")
	check_eq(kinds, [BLOCKS, CollisionProxy.TAG_LOW, GAP, CollisionProxy.TAG_OVERHEAD] as Array[
			StringName], "kinds")
	check_eq(gaps, [false, false, true, false] as Array[bool], "gaps")
	check_eq(majors, [false, true, false, false] as Array[bool], "major proxies")
	check_eq(field.index_of(99), HazardField.NONE, "index of an id that no proxy has")
	check_eq(HazardField.NONE, -1, "NONE")
	check_eq(HazardField.new([], simulation).size(), 0, "proxies of an empty field")


func test_a_field_reports_the_problems_of_its_proxies() -> void:
	var simulation: SimulationConfig = Fixture.load_simulation_config()
	var twin: CollisionProxy = Kit.box(5, [BLOCKS], [1.0, 2.0, -1.0, 1.0, 0.0, 3.0])
	var broken: CollisionProxy = Kit.box(6, [BLOCKS, MAJOR], [9.0, 8.0, -1.0, 1.0, 0.0, 3.0])
	var proxies: Array[CollisionProxy] = [twin, null, twin.placed(5, 30.0, 0.0), broken]
	var field: HazardField = HazardField.new(proxies, simulation)
	check_eq(field.problems(), PackedStringArray([
		"entry 1 of the list is empty",
		"the id 5 stands twice",
		"proxy 6: s_min must be below s_max",
	]), "problems of a list with an empty entry, a repeated id and a broken proxy")
	check_eq(field.size(), 3, "proxies that the field holds")
	check_eq(field.index_of(5), 0, "a repeated id names the first proxy that has it")
	var listed: PackedStringArray = field.problems()
	listed.append("changed by the caller")
	check_eq(field.problems().size(), 3, "the problems are handed out as a copy")


func test_the_box_of_a_scheduled_proxy_follows_its_schedule() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var proxy: CollisionProxy = Kit.box(1, [BLOCKS], [40.0, 41.0, -1.0, 1.0, 0.0, 3.0])
		proxy.schedule = Kit.schedule(0.5, 2.0, [-24.0, 2.0, 0.5], true)
		var still: CollisionProxy = Kit.box(2, [BLOCKS], [40.0, 41.0, -1.0, 1.0, 0.0, 3.0])
		var field: HazardField = HazardField.new([proxy, still], fx.simulation)
		var first: int = fx.ticks(0.5)
		var way: int = fx.ticks(2.0)
		var note: String = fx.label()
		var authored: PackedFloat64Array = PackedFloat64Array([40.0, 41.0, -1.0, 1.0, 0.0, 3.0])
		check_eq(field.box_at(0, 0), authored, "the box at tick 0, %s" % note)
		check_eq(field.box_at(0, first), authored, "the box at its start tick, %s" % note)
		check_eq(field.box_at(0, first + way), PackedFloat64Array([16.0, 17.0, 1.0, 3.0, 0.5, 3.5]),
				"the box at the far end of its way, %s" % note)
		check_eq(field.box_at(0, first + 2 * way), authored, "the box when it is back, %s" % note)
		check_eq(field.shift_at(0, first + way / 2), float(way / 2) / float(way),
				"the share in the middle of the way, %s" % note)
		check_eq(field.shift_at(1, first + way), 0.0, "the share of a resting proxy, %s" % note)
		var wrong: int = 0
		for tick: int in fx.ticks(11.0):
			if field.box_at(0, tick) != Kit.own_box(proxy, fx.simulation, tick):
				wrong += 1
			if field.box_at(1, tick) != authored:
				wrong += 1
			for bound: int in HazardField.BOUND_COUNT:
				if field.bound_at(0, bound, tick) != field.box_at(0, tick)[bound]:
					wrong += 1
		check_eq(wrong, 0, "ticks whose box is not the box of the schedule, %s" % note)
	check_eq([HazardField.S_MIN, HazardField.S_MAX, HazardField.LATERAL_MIN,
			HazardField.LATERAL_MAX, HazardField.HEIGHT_MIN, HazardField.HEIGHT_MAX,
			HazardField.BOUND_COUNT], [0, 1, 2, 3, 4, 5, 6], "the places of the bounds")


func test_a_field_does_not_follow_later_changes_of_its_proxies() -> void:
	var simulation: SimulationConfig = Fixture.load_simulation_config()
	var proxy: CollisionProxy = Kit.box(1, [BLOCKS], [40.0, 41.0, -1.0, 1.0, 0.0, 3.0])
	proxy.schedule = Kit.schedule(0.0, 1.0, [-6.0, 0.0, 0.0], false)
	var field: HazardField = HazardField.new([proxy], simulation)
	var way: int = simulation.seconds_to_ticks(1.0)
	var before: PackedFloat64Array = field.box_at(0, way)
	proxy.s_min = 0.0
	proxy.tags = [GAP]
	proxy.schedule.delta_s = 50.0
	simulation.ticks_per_second *= 2
	check_eq(field.box_at(0, way), before, "the box after proxy, schedule and rate were changed")
	check(not field.is_gap(0), "the kind after the tags were changed")


func test_the_moment_at_which_a_racer_runs_into_a_resting_box() -> void:
	var field: HazardField = _field_of([Kit.box(1, [BLOCKS], [10.0, 11.0, -1.0, 1.0, 0.0, 3.0])])
	# The front of the racer is at 9.75 and moves 0.5 m: it reaches the box after half the tick.
	check_eq(_entry(field, [9.5, 0.0, 0.0], [10.0, 0.0, 0.0]), 0.5, "head-on")
	check_eq(_entry(field, [9.5, 0.0, 0.0], [9.75, 0.0, 0.0]), HazardField.NO_ENTRY,
			"the racer stops exactly at the box: touching is no hit")
	check_eq(_entry(field, [9.5, 0.0, 0.0], [9.625, 0.0, 0.0]), HazardField.NO_ENTRY,
			"the racer stops short of the box")
	check_eq(_entry(field, [9.75, 0.0, 0.0], [9.75, 0.0, 0.0]), HazardField.NO_ENTRY,
			"the racer rests against the box")
	check_eq(_entry(field, [9.75, 0.0, 0.0], [10.0, 0.0, 0.0]), 0.0,
			"the racer starts against the box and moves into it")
	check_eq(_entry(field, [10.5, 0.0, 0.0], [10.5, 0.0, 0.0]), 0.0, "the racer rests inside it")
	check_eq(_entry(field, [10.5, 0.0, 0.0], [12.5, 0.0, 0.0]), 0.0,
			"the racer starts inside it and leaves")
	check_eq(_entry(field, [11.25, 0.0, 0.0], [12.0, 0.0, 0.0]), HazardField.NO_ENTRY,
			"the racer starts against the far side and moves away")
	check_near(_entry(field, [8.0, 0.0, 0.0], [14.0, 0.0, 0.0]), 1.75 / 6.0, EPSILON,
			"the racer passes the whole box in one tick")
	check_eq(_entry(field, [9.5, 1.25, 0.0], [12.0, 1.25, 0.0]), HazardField.NO_ENTRY,
			"the racer passes with its side against the side of the box")
	check_eq(_entry(field, [9.5, 1.125, 0.0], [10.5, 1.125, 0.0]), 0.25,
			"the racer passes with a little of its width inside the range of the box")
	check_eq(_entry(field, [9.5, 0.0, 3.0], [12.0, 0.0, 3.0]), HazardField.NO_ENTRY,
			"the racer passes with its feet at the height of the top of the box")
	check_eq(_entry(field, [9.5, 0.0, -1.75], [12.0, 0.0, -1.75]), HazardField.NO_ENTRY,
			"the racer passes with its head at the height of the underside of the box")


func test_the_moment_at_which_a_racer_meets_a_box_from_the_side_and_from_above() -> void:
	var field: HazardField = _field_of([Kit.box(1, [BLOCKS], [10.0, 20.0, 1.25, 3.25, 0.0, 0.5])])
	# The right side of the racer is at 0.25 and moves 2 m: 1 m of that is free.
	check_eq(_entry(field, [15.0, 0.0, 0.0], [15.0, 2.0, 0.0]), 0.5,
			"a change of lane into the box, to the right")
	check_eq(_entry(field, [15.0, 4.5, 0.0], [15.0, 2.5, 0.0]), 0.5,
			"a change of lane into the box, to the left")
	check_eq(_entry(field, [15.0, 0.0, 0.0], [15.0, 1.0, 0.0]), HazardField.NO_ENTRY,
			"a move across the route that ends against the box")
	# The racer comes down from 1.5 m to the surface: the box is 0.5 m high.
	check_near(_entry(field, [15.0, 2.25, 1.5], [15.0, 2.25, 0.0]), 1.0 / 1.5, EPSILON,
			"a racer that comes down onto the box")
	check_eq(_entry(field, [15.0, 2.25, 1.5], [15.0, 2.25, 0.5]), HazardField.NO_ENTRY,
			"a racer that comes down to the height of the top of the box")
	# Along the route it reaches the box after 0.75 of 4 m, across the route after 1 of 2 m:
	# the later of the two is the moment at which the volumes meet.
	check_eq(_entry(field, [9.0, 0.0, 0.0], [13.0, 2.0, 0.0]), 0.5,
			"a diagonal move that is first beside the box and then in it")
	check_eq(_entry(field, [9.0, 0.0, 0.0], [10.0, 2.0, 0.0]), 0.75,
			"a diagonal move that is first in the lane of the box and then at it")
	check_eq(_entry(field, [9.0, 0.0, 0.0], [9.75, 2.0, 0.0]), HazardField.NO_ENTRY,
			"a diagonal move that ends against the box")


func test_the_moment_at_which_a_racer_meets_a_moving_box() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var way: int = fx.ticks(2.0)
		var per_tick: float = 24.0 / float(way)
		var note: String = fx.label()
		var proxy: CollisionProxy = Kit.box(1, [BLOCKS], [100.0, 101.0, -1.0, 1.0, 0.0, 3.0])
		proxy.schedule = Kit.schedule(0.0, 2.0, [-24.0, 0.0, 0.0], false)
		var field: HazardField = HazardField.new([proxy], fx.simulation)
		var tick: int = way / 2
		var face: float = 100.0 - per_tick * float(tick)
		# The racer rests a quarter of the way of one tick in front of the oncoming box.
		var rest: float = face - 0.25 * per_tick - HALF
		check_near(field.sweep_entry(0, tick, rest, 0.0, 0.0, rest, 0.0, 0.0, HALF, HALF, TALL),
				0.25, 0.000000001, "a resting racer and an oncoming box, %s" % note)
		# Racer and box move towards each other: the free way is closed by both.
		var step: float = 0.3
		var away: float = face - 0.5 * (per_tick + step) - HALF
		check_near(field.sweep_entry(0, tick, away, 0.0, 0.0, away + step, 0.0, 0.0, HALF, HALF,
				TALL), 0.5, 0.000000001, "a racer and a box that close on each other, %s" % note)
		# A racer that moves away as fast as the box follows is never reached.
		var ahead: float = face - HALF - 0.01
		check_eq(field.sweep_entry(0, tick, ahead, 0.0, 0.0, ahead - per_tick, 0.0, 0.0, HALF,
				HALF, TALL), HazardField.NO_ENTRY, "a racer that keeps its distance, %s" % note)
		# After its way the box rests: a racer beside its old place is not met.
		check_eq(field.sweep_entry(0, 3 * way, 99.0, 0.0, 0.0, 99.5, 0.0, 0.0, HALF, HALF, TALL),
				HazardField.NO_ENTRY, "the place that the box has left, %s" % note)
		check_eq(field.sweep_entry(0, 3 * way, 76.5, 0.0, 0.0, 76.5, 0.0, 0.0, HALF, HALF, TALL),
				0.0, "the place where the box rests now, %s" % note)


func test_the_first_solid_hit_is_the_earliest_and_ties_go_to_the_lower_index() -> void:
	var near: CollisionProxy = Kit.box(1, [BLOCKS], [10.0, 11.0, -1.0, 1.0, 0.0, 3.0])
	var far: CollisionProxy = Kit.box(2, [BLOCKS], [10.5, 11.5, -1.0, 1.0, 0.0, 3.0])
	var twin: CollisionProxy = Kit.box(3, [BLOCKS], [10.0, 12.0, -1.0, 1.0, 0.0, 3.0])
	var from: PackedFloat64Array = [9.0, 0.0, 0.0]
	var to: PackedFloat64Array = [11.0, 0.0, 0.0]
	check_eq(_first(_field_of([near, far]), from, to), 0, "the nearer box, listed first")
	check_eq(_first(_field_of([far, near]), from, to), 1, "the nearer box, listed second")
	check_eq(_first(_field_of([near, twin]), from, to), 0, "two boxes at the same place")
	check_eq(_first(_field_of([twin, near]), from, to), 0, "the same two in the other order")
	check_eq(_first(_field_of([far, twin, near]), from, to), 1,
			"three boxes: the first of the two that are met at the same moment")
	check_eq(_first(_field_of([near, far]), from, to, 1), 1, "the nearer box is left out")
	check_eq(_first(_field_of([near]), from, to, 1), HazardField.NONE, "the only box is left out")
	check_eq(_first(_field_of([near]), from, [9.6, 0.0, 0.0]), HazardField.NONE,
			"a move that ends before the box")
	var other_route: CollisionProxy = near.placed(4, 0.0, 0.0)
	other_route.route_id = 1
	check_eq(_first(_field_of([other_route]), from, to), HazardField.NONE,
			"a box of another route")
	check_eq(_first(_field_of([other_route, far]), from, to), 1, "a box of this route behind it")
	var gap: CollisionProxy = Kit.box(5, [GAP], [9.0, 12.0, -1.0, 1.0, 0.0, 0.0])
	check_eq(_first(_field_of([gap]), from, to), HazardField.NONE, "a gap is no solid box")


func test_a_gap_takes_the_ground_inside_its_footprint_only() -> void:
	var gap: CollisionProxy = Kit.box(7, [GAP], [20.0, 25.0, -1.1, 1.1, 0.0, 0.0])
	var wide: CollisionProxy = Kit.box(8, [GAP], [24.0, 30.0, -5.5, 5.5, 0.0, 0.0])
	var solid: CollisionProxy = Kit.box(9, [BLOCKS], [20.0, 25.0, -1.0, 1.0, 0.0, 3.0])
	var field: HazardField = _field_of([solid, gap, wide])
	check_eq(field.gap_at(0, 0, 22.0, 0.0, -1), 1, "a point inside the gap")
	check_eq(field.gap_at(0, 0, 20.0, 0.0, -1), HazardField.NONE, "a point on its near edge")
	check_eq(field.gap_at(0, 0, 19.99, 0.0, -1), HazardField.NONE, "a point before it")
	check_eq(field.gap_at(0, 0, 22.0, 1.1, -1), HazardField.NONE, "a point on its side edge")
	check_eq(field.gap_at(0, 0, 22.0, 2.2, -1), HazardField.NONE, "a point in the next lane")
	check_eq(field.gap_at(0, 0, 24.5, 0.0, -1), 1, "a point inside two gaps: the lower index")
	check_eq(field.gap_at(0, 0, 24.5, 0.0, 7), 2, "the same point with the first gap left out")
	check_eq(field.gap_at(0, 0, 25.0, 0.0, -1), 2, "a point on the far edge of the first gap")
	check_eq(field.gap_at(0, 0, 27.0, -4.4, -1), 2, "a point in the outer lane of the wide gap")
	check_eq(field.gap_at(0, 0, 30.0, 0.0, -1), HazardField.NONE, "a point on its far edge")
	check_eq(field.gap_at(1, 0, 22.0, 0.0, -1), HazardField.NONE, "the same place on route 1")
	check_eq(field.gap_at(0, 0, 22.0, 0.0, 9), 1, "the solid box is never a gap")


func test_a_gap_on_a_schedule_takes_the_ground_where_it_is_in_that_tick() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var gap: CollisionProxy = Kit.box(7, [GAP], [20.0, 25.0, -1.1, 1.1, 0.0, 0.0])
		gap.schedule = Kit.schedule(0.0, 1.0, [0.0, 2.2, 0.0], false)
		var field: HazardField = HazardField.new([gap], fx.simulation)
		var way: int = fx.ticks(1.0)
		check_eq(field.gap_at(0, 0, 22.0, 0.0, -1), 0, "the middle lane at tick 0, %s" % fx.label())
		check_eq(field.gap_at(0, 0, 22.0, 2.2, -1), HazardField.NONE,
				"the next lane at tick 0, %s" % fx.label())
		check_eq(field.gap_at(0, way, 22.0, 0.0, -1), HazardField.NONE,
				"the middle lane after the way, %s" % fx.label())
		check_eq(field.gap_at(0, way, 22.0, 2.2, -1), 0, "the next lane after the way, %s"
				% fx.label())


func test_a_resting_volume_overlaps_solid_boxes_by_volume_and_gaps_by_its_point() -> void:
	var gap: CollisionProxy = Kit.box(7, [GAP], [20.0, 25.0, -1.1, 1.1, 0.0, 0.0])
	var sign: CollisionProxy = Kit.box(8, [CollisionProxy.TAG_OVERHEAD],
			[30.0, 30.4, -1.0, 1.0, 1.0, 3.0])
	var block: CollisionProxy = Kit.box(9, [BLOCKS], [30.2, 31.0, -1.0, 1.0, 0.0, 3.0])
	var field: HazardField = _field_of([gap, sign, block])
	check_eq(_overlap(field, [10.0, 0.0, 0.0], TALL), HazardField.NONE, "open ground")
	check_eq(_overlap(field, [22.0, 0.0, 0.0], TALL), 0, "a racer whose point is in the gap")
	check_eq(_overlap(field, [19.9, 0.0, 0.0], TALL), HazardField.NONE,
			"a racer whose front is over the gap and whose point is not")
	check_eq(_overlap(field, [20.0, 0.0, 0.0], TALL), HazardField.NONE,
			"a racer whose point is on the edge of the gap")
	check_eq(_overlap(field, [29.8, 0.0, 0.0], TALL), 1, "a standing racer under the sign")
	check_eq(_overlap(field, [29.8, 0.0, 0.0], LOW), HazardField.NONE,
			"a sliding racer under the sign")
	check_eq(_overlap(field, [29.75, 0.0, 0.0], TALL), HazardField.NONE,
			"a standing racer against the sign")
	check_eq(_overlap(field, [30.3, 0.0, 0.0], TALL), 1, "in sign and block: the lower index")
	check_eq(_overlap(field, [30.3, 0.0, 0.0], LOW), 2, "a sliding racer in the block")
	check_eq(_overlap(field, [30.9, 1.25, 0.0], TALL), HazardField.NONE,
			"a racer beside the block, side against side")
	check_eq(_overlap(field, [30.9, 0.0, 3.0], TALL), HazardField.NONE,
			"a racer on top of the block")
	check_eq(field.overlap_at(1, 0, 30.3, 0.0, 0.0, HALF, HALF, TALL), HazardField.NONE,
			"the same place on route 1")


func test_the_queries_give_the_answers_of_a_search_through_all_proxies() -> void:
	# The fields of both rates are made here, their queries are asked side by side
	# (`side_by_side`; task 03-traversal-validation: the time of the default run) and judged
	# after that. Each rate keeps its own generator, proxies, fields and search, so its draws and
	# its answers are the ones of a run alone.
	var runs: Array[Dictionary] = []
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = SEED + rate
		var proxies: Array[CollisionProxy] = _random_proxies(generator, 240)
		var field: HazardField = HazardField.new(proxies, fx.simulation)
		check_eq(field.problems(), PackedStringArray(), "problems of the random field")
		# The same proxies in another order: the answers name the same proxies.
		var turned: Array[CollisionProxy] = proxies.duplicate()
		turned.reverse()
		# The search visits every proxy of the route of a query, in the order of the list. The
		# proxies of each route and the boxes of those without a schedule are listed once.
		var search: Dictionary = _search_lists(proxies, fx.simulation)
		var visited: int = 0
		for route: int in 2:
			var route_proxies: PackedInt32Array = search["all"][route]
			var solid: PackedInt32Array = search["solid"][route]
			var gaps_of_route: PackedInt32Array = search["gaps"][route]
			check_eq(solid.size() + gaps_of_route.size(), route_proxies.size(),
					"solid proxies and gaps of route %d" % route)
			visited += route_proxies.size()
		check_eq(visited, proxies.size(), "proxies that the search visits")
		runs.append({"fx": fx, "generator": generator, "proxies": proxies, "field": field,
				"turned_field": HazardField.new(turned, fx.simulation), "search": search,
				"counts": {}})
	side_by_side(func(index: int) -> void: _ask_queries(runs[index]), runs.size())
	for run: Dictionary in runs:
		var counts: Dictionary = run["counts"]
		var note: String = (run["fx"] as Fixture).label()
		check_eq(counts["wrong_hits"], 0, "first hits that differ from the search, %s" % note)
		check_eq(counts["wrong_gaps"], 0, "gaps that differ from the search, %s" % note)
		check_eq(counts["wrong_overlaps"], 0, "overlaps that differ from the search, %s" % note)
		check_eq(counts["wrong_order"], 0,
				"first hits whose moment depends on the order of the list, %s" % note)
		check(counts["hits"] >= 100, "queries that met a solid box: %d, %s"
				% [counts["hits"], note])
		check(counts["gaps"] >= 30, "queries whose point lay in a gap: %d, %s"
				% [counts["gaps"], note])
		check(counts["overlaps"] >= 100, "queries whose resting volume overlapped: %d, %s"
				% [counts["overlaps"], note])


## The 1500 random queries of one rate of the test above (`fx`, `generator`, `proxies`,
## `field`, `turned_field` and `search` of `run`), each compared with the search through all
## proxies; the tallies go into `run["counts"]`. It calls no check and loads no file, so that
## the rates can be asked side by side.
func _ask_queries(run: Dictionary) -> void:
	var fx: Fixture = run["fx"]
	var generator: RandomNumberGenerator = run["generator"]
	var proxies: Array[CollisionProxy] = run["proxies"]
	var field: HazardField = run["field"]
	var turned_field: HazardField = run["turned_field"]
	var search: Dictionary = run["search"]
	var wrong_hits: int = 0
	var wrong_gaps: int = 0
	var wrong_overlaps: int = 0
	var wrong_order: int = 0
	var hits: int = 0
	var gaps: int = 0
	var overlaps: int = 0
	# The boxes of a route at a tick, made at the first query of that route and tick.
	var boxes_by_tick: Dictionary[int, PackedFloat64Array] = {}
	for query: int in 1500:
		var tick: int = generator.randi_range(0, fx.ticks(6.0))
		var route: int = generator.randi_range(0, 1)
		var from: PackedFloat64Array = [generator.randf_range(-5.0, 305.0),
				generator.randf_range(-5.0, 5.0), generator.randf_range(-0.2, 1.6)]
		var to: PackedFloat64Array = [from[0] + generator.randf_range(-0.2, 0.9),
				from[1] + generator.randf_range(-0.3, 0.3),
				from[2] + generator.randf_range(-0.2, 0.2)]
		var tall: float = TALL if generator.randi_range(0, 3) > 0 else LOW
		var skip: int = generator.randi_range(-1, 60)
		var hit: int = field.first_solid_hit(route, tick, from[0], from[1], from[2], to[0],
				to[1], to[2], HALF, HALF, tall, skip)
		if hit != _searched_hit(field, search, route, tick, from, to, tall, skip):
			wrong_hits += 1
		hits += 1 if hit != HazardField.NONE else 0
		var key: int = 2 * tick + route
		if not boxes_by_tick.has(key):
			boxes_by_tick[key] = _boxes_at(proxies, search, fx.simulation, route, tick)
		var boxes: PackedFloat64Array = boxes_by_tick[key]
		var gap: int = field.gap_at(route, tick, to[0], to[1], skip)
		if gap != _searched_gap(search, boxes, route, to, skip):
			wrong_gaps += 1
		gaps += 1 if gap != HazardField.NONE else 0
		var overlap: int = field.overlap_at(route, tick, to[0], to[1], to[2], HALF, HALF, tall)
		if overlap != _searched_overlap(search, boxes, route, to, tall):
			wrong_overlaps += 1
		overlaps += 1 if overlap != HazardField.NONE else 0
		# In the turned list the volume is met at the same moment. (Which of two boxes that are
		# met at one moment is named depends on the order, by the rule.)
		var turned_hit: int = turned_field.first_solid_hit(route, tick, from[0], from[1],
				from[2], to[0], to[1], to[2], HALF, HALF, tall, skip)
		if _moment(field, hit, tick, from, to, tall) != _moment(turned_field, turned_hit, tick,
				from, to, tall):
			wrong_order += 1
	var counts: Dictionary = run["counts"]
	counts["wrong_hits"] = wrong_hits
	counts["wrong_gaps"] = wrong_gaps
	counts["wrong_overlaps"] = wrong_overlaps
	counts["wrong_order"] = wrong_order
	counts["hits"] = hits
	counts["gaps"] = gaps
	counts["overlaps"] = overlaps


## Calls `job` once with each number from 0 to `count - 1`, side by side on the worker threads of
## the engine, and returns when every call has returned (as in tests/movement/test_recovery.gd:
## a job reads and writes the objects of its own number alone, loads no file and calls no check).
func side_by_side(job: Callable, count: int) -> void:
	if count <= 0:
		return
	var group: int = WorkerThreadPool.add_group_task(job, count)
	WorkerThreadPool.wait_for_group_task_completion(group)


func _field_of(proxies: Array) -> HazardField:
	return HazardField.new(Kit.listed(proxies), Fixture.load_simulation_config())


## The moment at which the standing racer volume of the hand-made cases meets proxy 0 at tick 0.
func _entry(field: HazardField, from: PackedFloat64Array, to: PackedFloat64Array) -> float:
	return field.sweep_entry(0, 0, from[0], from[1], from[2], to[0], to[1], to[2], HALF, HALF,
			TALL)


func _first(field: HazardField, from: PackedFloat64Array, to: PackedFloat64Array,
		skip_id: int = -1) -> int:
	return field.first_solid_hit(0, 0, from[0], from[1], from[2], to[0], to[1], to[2], HALF,
			HALF, TALL, skip_id)


func _overlap(field: HazardField, place: PackedFloat64Array, tall: float) -> int:
	return field.overlap_at(0, 0, place[0], place[1], place[2], HALF, HALF, tall)


## The moment at which the volume meets the proxy that a query named, or `NO_ENTRY` for none.
func _moment(field: HazardField, index: int, tick: int, from: PackedFloat64Array,
		to: PackedFloat64Array, tall: float) -> float:
	if index == HazardField.NONE:
		return HazardField.NO_ENTRY
	return field.sweep_entry(index, tick, from[0], from[1], from[2], to[0], to[1], to[2], HALF,
			HALF, tall)


## Proxies of every kind along 300 m of two routes, a third of them on a schedule, with ids
## that are their place in the list.
func _random_proxies(generator: RandomNumberGenerator, count: int) -> Array[CollisionProxy]:
	var kinds: Array[StringName] = [BLOCKS, CollisionProxy.TAG_LOW, CollisionProxy.TAG_OVERHEAD,
			GAP]
	var proxies: Array[CollisionProxy] = []
	for index: int in count:
		var kind: StringName = kinds[generator.randi_range(0, kinds.size() - 1)]
		var start: float = generator.randf_range(0.0, 300.0)
		var left: float = generator.randf_range(-5.5, 4.5)
		var bottom: float = generator.randf_range(0.0, 1.5)
		var proxy: CollisionProxy = Kit.box(index, [kind], [start,
				start + generator.randf_range(0.05, 12.0), left,
				left + generator.randf_range(0.05, 4.0), bottom,
				bottom + generator.randf_range(0.05, 2.5)])
		proxy.route_id = generator.randi_range(0, 1)
		if generator.randi_range(0, 2) == 0:
			proxy.schedule = Kit.schedule(generator.randf_range(0.0, 2.0),
					generator.randf_range(0.2, 3.0), [generator.randf_range(-40.0, 40.0),
					generator.randf_range(-3.0, 3.0), generator.randf_range(-1.0, 1.0)],
					generator.randi_range(0, 1) == 0)
		proxies.append(proxy)
	return proxies


## What the search through all proxies visits, made once for a list (task 02-test-time-budget:
## the same search as before, without sorting out the proxies of the other route and of the
## other kind again in every query): for each route the indices of all its proxies, of its
## solid proxies and of its gaps, each in the order of the list (`all`, `solid`, `gaps`, keyed
## by route), and the box of every proxy without a schedule, which no tick changes (`fixed`,
## keyed by index).
func _search_lists(proxies: Array[CollisionProxy], simulation: SimulationConfig) -> Dictionary:
	var lists: Dictionary = {}
	for kind: String in ["all", "solid", "gaps"]:
		var by_route: Dictionary = {}
		for route: int in 2:
			var indices: PackedInt32Array = PackedInt32Array()
			for index: int in proxies.size():
				var proxy: CollisionProxy = proxies[index]
				var of_kind: bool = kind == "all" or (kind == "gaps") == proxy.is_gap()
				if proxy.route_id == route and of_kind:
					indices.append(index)
			by_route[route] = indices
		lists[kind] = by_route
	var fixed: Dictionary = {}
	for index: int in proxies.size():
		if proxies[index].schedule == null:
			fixed[index] = Kit.own_box(proxies[index], simulation, 0)
	lists["fixed"] = fixed
	# Task 03-test-time-budget: the id and the kind of each proxy, read once (`ids`, `gap`).
	var ids: PackedInt64Array = PackedInt64Array()
	var gap: PackedByteArray = PackedByteArray()
	for proxy: CollisionProxy in proxies:
		ids.append(proxy.id)
		gap.append(1 if proxy.is_gap() else 0)
	lists["ids"] = ids
	lists["gap"] = gap
	return lists


## The box of every proxy of the route at the start of `tick`: the six bounds of the proxy with
## index i at 6 i to 6 i + 5 (task 03-test-time-budget: one list instead of one per proxy, made
## once per route and tick; the same boxes as before).
func _boxes_at(proxies: Array[CollisionProxy], search: Dictionary, simulation: SimulationConfig,
		route: int, tick: int) -> PackedFloat64Array:
	var fixed: Dictionary = search["fixed"]
	var boxes: PackedFloat64Array = PackedFloat64Array()
	boxes.resize(6 * proxies.size())
	for index: int in search["all"][route]:
		var bounds: PackedFloat64Array = (fixed[index] if fixed.has(index)
				else Kit.own_box(proxies[index], simulation, tick))
		for bound: int in 6:
			boxes[6 * index + bound] = bounds[bound]
	return boxes


## The first solid hit by a search through every proxy of the list: the earliest moment, and
## of several proxies at that moment the first of the list. The proxies of another route and
## the gaps are never a solid hit; `search["solid"]` lists the others of the route in order.
func _searched_hit(field: HazardField, search: Dictionary, route: int, tick: int,
		from: PackedFloat64Array, to: PackedFloat64Array, tall: float, skip_id: int) -> int:
	var best: int = HazardField.NONE
	var best_entry: float = INF
	var ids: PackedInt64Array = search["ids"]
	for index: int in search["solid"][route]:
		if ids[index] == skip_id:
			continue
		var entry: float = field.sweep_entry(index, tick, from[0], from[1], from[2], to[0],
				to[1], to[2], HALF, HALF, tall)
		if entry != HazardField.NO_ENTRY and entry < best_entry:
			best = index
			best_entry = entry
	return best


## Written out by task 03-test-time-budget: the comparisons of `Kit.footprint_holds` on the
## bounds of `boxes` (see `_boxes_at`).
func _searched_gap(search: Dictionary, boxes: PackedFloat64Array, route: int,
		place: PackedFloat64Array, skip_id: int) -> int:
	var ids: PackedInt64Array = search["ids"]
	var s: float = place[0]
	var lateral: float = place[1]
	for index: int in search["gaps"][route]:
		if ids[index] == skip_id:
			continue
		var at: int = 6 * index
		if (s > boxes[at] and s < boxes[at + 1] and lateral > boxes[at + 2]
				and lateral < boxes[at + 3]):
			return index
	return HazardField.NONE


## Written out by task 03-test-time-budget: for a gap the comparisons of `Kit.footprint_holds`,
## for a solid proxy those of `Kit.boxes_overlap` between the racer volume (low and high bound
## along, across and upward: `s_low` to `up_high`) and the bounds of `boxes`, axis by axis.
func _searched_overlap(search: Dictionary, boxes: PackedFloat64Array, route: int,
		place: PackedFloat64Array, tall: float) -> int:
	var gap: PackedByteArray = search["gap"]
	var s: float = place[0]
	var lateral: float = place[1]
	var s_low: float = place[0] - HALF
	var s_high: float = place[0] + HALF
	var across_low: float = place[1] - HALF
	var across_high: float = place[1] + HALF
	var up_low: float = place[2]
	var up_high: float = place[2] + tall
	for index: int in search["all"][route]:
		var at: int = 6 * index
		if gap[index] == 1:
			if (s > boxes[at] and s < boxes[at + 1] and lateral > boxes[at + 2]
					and lateral < boxes[at + 3]):
				return index
		elif not (s_low >= boxes[at + 1] or boxes[at] >= s_high
				or across_low >= boxes[at + 3] or boxes[at + 2] >= across_high
				or up_low >= boxes[at + 5] or boxes[at + 4] >= up_high):
			return index
	return HazardField.NONE
