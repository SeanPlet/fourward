extends RefCounted
## Helper of the route suites (tests/race/test_route_*.gd), of the tour tests/race/route_tour.gd and
## of the tool tests/race/route_progress_report.gd (task 03-route-graph; docs/plans/PHASE_03.md
## sections 4.2 and 4.5; docs/TECHNICAL_PLAN.md TD-057): a fixture course with three branches, what
## the tests know of it on their own, and racers placed on its routes.
## Bound by path: `preload("res://tests/race/route_kit.gd")`.
##
## The fixture course. Route 0, the main route: five lanes, 190 m, checkpoints at 64 m and 124 m,
## the finish gate at 176 m, a gap in lane 2 at 84 m, and a surface that rises by 0.5 m from 100 m
## to 110 m.
##   Route 1 (2 lanes, 50 m) forks from the lanes 3 and 4 at 24 m and merges on to them at 70 m. It
##     has gate 0 at 42 m, a low barricade in lane 0 at 8 m, a standing major blocker in lane 1 at
##     20 m and a gap in lane 0 at 34 m.
##   Route 2 (3 lanes, 44 m) forks from the lanes 0 to 2 at 96 m, rises to 3 m and drops 2.5 m on to
##     them at 144 m. It has gate 1 at 26 m and a gap in lane 0 at 38 m.
##   Route 3 (2 lanes, 28 m) forks from the lanes 0 and 1 at 160 m and merges on to them at 186 m,
##     beyond the finish gate, which it has at 18 m.
##
## The tables below are the reference of the tests: the mapped progress, the gates and the lanes
## are computed from them here, never asked of `RouteGraph` or `RouteNetwork`.

const Kit := preload("res://tests/race/race_kit.gd")

const COURSE_ID: StringName = &"route_fixture_course"
## The base speed and the speed cap of the tunables (01): every route test runs at both.
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const LANE_WIDTH: float = 2.2
const ROUTE_COUNT: int = 4
const LANES: PackedInt32Array = [5, 2, 3, 2]
const LENGTHS: PackedFloat64Array = [190.0, 50.0, 44.0, 28.0]
const CHECKPOINTS: PackedFloat64Array = [64.0, 124.0]
const FINISH_S: float = 176.0
const STAGES: int = 3
const NO_GATE: float = INF
## The position of the gate of stage k on route r, at `r * STAGES + k`.
const GATES: PackedFloat64Array = [
	64.0, 124.0, 176.0,
	42.0, INF, INF,
	INF, 26.0, INF,
	INF, INF, 18.0,
]
## The stage in which a racer enters each route.
const ENTRY_STAGES: PackedInt32Array = [0, 0, 1, 2]
## The progress anchors of a branch, at `r * KNOTS + i`: its start, its gate and its end, and the
## metres of the main route that each of them maps to. Route 0 maps to itself.
const KNOTS: int = 3
const KNOT_S: PackedFloat64Array = [
	0.0, 95.0, 190.0,
	0.0, 42.0, 50.0,
	0.0, 26.0, 44.0,
	0.0, 18.0, 28.0,
]
const KNOT_P: PackedFloat64Array = [
	0.0, 95.0, 190.0,
	24.0, 64.0, 70.0,
	96.0, 124.0, 144.0,
	160.0, 176.0, 186.0,
]
## The steepest piece of the mapped progress: the last 18 m of route 2 map to 20 m.
const MAX_SLOPE: float = 20.0 / 18.0
## The connectors, in the order of the course.
const CONNECTOR_COUNT: int = 6
const CONNECTOR_NAMES: PackedStringArray = ["fork", "merge", "fork", "drop", "fork", "merge"]
const CONNECTOR_FROM_ROUTE: PackedInt32Array = [0, 1, 0, 2, 0, 3]
const CONNECTOR_FROM_S: PackedFloat64Array = [24.0, 50.0, 96.0, 44.0, 160.0, 28.0]
const CONNECTOR_TO_ROUTE: PackedInt32Array = [1, 0, 2, 0, 3, 0]
const CONNECTOR_TO_S: PackedFloat64Array = [0.0, 70.0, 0.0, 144.0, 0.0, 186.0]
## The first lane that a connector takes, how many lanes it takes, and the lane that its first
## lane becomes.
const CONNECTOR_FIRST_LANE: PackedInt32Array = [3, 0, 0, 0, 0, 0]
const CONNECTOR_LANE_COUNT: PackedInt32Array = [2, 2, 3, 3, 2, 2]
const CONNECTOR_TARGET_LANE: PackedInt32Array = [0, 3, 0, 0, 0, 0]
const FORK_1: int = 0
const MERGE_1: int = 1
const FORK_2: int = 2
const DROP_2: int = 3
const FORK_3: int = 4
const MERGE_3: int = 5
## The end of route 2 lies 3 m high, the main route below it 0.5 m.
const DROP_HEIGHT_M: float = 2.5
## The hazards of route 1 and where a racer that falls into its gap is put.
const LOW_S: float = 8.0
const MAJOR_S: float = 20.0
const GAP_1_S: float = 34.0
const ANCHOR_1_S: float = 27.0
## The gap of route 2 and its two anchors: one before the gate of the route, one beyond it.
const GAP_2_S: float = 38.0
const ANCHOR_2_EARLY_S: float = 6.0
const ANCHOR_2_LATE_S: float = 32.0
## The gap of the main route, in lane 2, and its anchor.
const MAIN_GAP_S: float = 84.0
const MAIN_ANCHOR_S: float = 76.0
## An anchor of the main route whose position lies between the anchor and the gap of route 1 by
## the number alone: a fall on route 1 must not use it.
const MAIN_ANCHOR_BESIDE_S: float = 30.0
## Half the length of the gap shape of resources/obstacles/gap.tres.
const GAP_HALF_LENGTH_M: float = 2.5
## The key of the standing major blocker, which the fixture adds to the shapes of the greybox.
const MAJOR_KEY: String = "M"
## A numerical tolerance in metres, not an acceptance tolerance.
const TOLERANCE: float = 0.000000001


## The fixture course.
static func build() -> RaceCourse:
	var course: RaceCourse = Kit.load_open_course(CHECKPOINTS.duplicate(), FINISH_S)
	course.course_id = COURSE_ID
	course.route_length_m = LENGTHS[0]
	course.countdown_seconds = 0.5
	course.time_limit_seconds = 60.0
	var major: CollisionProxy = (course.shapes[course.shape_keys.find("B")].duplicate()
			as CollisionProxy)
	var tags: Array[StringName] = [CollisionProxy.TAG_BLOCKS, CollisionProxy.TAG_MAJOR]
	major.tags = tags
	course.shape_keys.append(MAJOR_KEY)
	course.shapes.append(major)
	course.row_s = PackedFloat64Array([MAIN_GAP_S])
	course.row_cells = PackedStringArray(["..G.."])
	course.elevation_s = PackedFloat64Array([0.0, 100.0, 110.0])
	course.elevation_m = PackedFloat64Array([0.0, 0.0, 0.5])
	var high_line: CourseRoute = CourseRoute.create(LENGTHS[1], LANES[1], PackedInt32Array([0]),
			PackedFloat64Array([GATES[STAGES]]))
	high_line.row_s = PackedFloat64Array([LOW_S, MAJOR_S, GAP_1_S])
	high_line.row_cells = PackedStringArray(["L.", "." + MAJOR_KEY, "G."])
	var drop_line: CourseRoute = CourseRoute.create(LENGTHS[2], LANES[2], PackedInt32Array([1]),
			PackedFloat64Array([GATES[2 * STAGES + 1]]), PackedFloat64Array([0.0, 20.0]),
			PackedFloat64Array([0.0, 3.0]))
	drop_line.row_s = PackedFloat64Array([GAP_2_S])
	drop_line.row_cells = PackedStringArray(["G.."])
	var finish_line: CourseRoute = CourseRoute.create(LENGTHS[3], LANES[3], PackedInt32Array([2]),
			PackedFloat64Array([GATES[3 * STAGES + 2]]), PackedFloat64Array([0.0]),
			PackedFloat64Array([0.5]))
	var routes: Array[CourseRoute] = [high_line, drop_line, finish_line]
	course.routes = routes
	var connectors: Array[RouteConnector] = []
	for index: int in CONNECTOR_COUNT:
		var kind: RouteConnector.Kind = RouteConnector.Kind.FORK
		if CONNECTOR_NAMES[index] == "merge":
			kind = RouteConnector.Kind.MERGE
		elif CONNECTOR_NAMES[index] == "drop":
			kind = RouteConnector.Kind.DROP
		var from_lanes: PackedInt32Array = PackedInt32Array()
		var to_lanes: PackedInt32Array = PackedInt32Array()
		for lane: int in CONNECTOR_LANE_COUNT[index]:
			from_lanes.append(CONNECTOR_FIRST_LANE[index] + lane)
			to_lanes.append(CONNECTOR_TARGET_LANE[index] + lane)
		connectors.append(RouteConnector.create(kind, CONNECTOR_FROM_ROUTE[index],
				CONNECTOR_FROM_S[index], CONNECTOR_TO_ROUTE[index], CONNECTOR_TO_S[index],
				from_lanes, to_lanes))
	course.connectors = connectors
	var anchors: Array[RecoveryAnchor] = [
		RecoveryAnchor.create(0, MAIN_ANCHOR_S, 2),
		RecoveryAnchor.create(1, ANCHOR_1_S, 0),
		RecoveryAnchor.create(2, ANCHOR_2_EARLY_S, 1),
		RecoveryAnchor.create(2, ANCHOR_2_LATE_S, 0),
		RecoveryAnchor.create(3, 4.0, 0),
		RecoveryAnchor.create(0, MAIN_ANCHOR_BESIDE_S, 0),
	]
	course.anchors = anchors
	return course


## The set-up of a race on the fixture course at a tick rate and a base speed.
static func make_setup(rate: int, speed: float, slots: PackedInt32Array) -> RaceSetup:
	var race_setup: RaceSetup = Kit.make_setup(rate, slots, speed)
	race_setup.course = build()
	return race_setup


## A race on the fixture course after its countdown and its first racing tick, or null if the
## set-up has a problem: a test then writes the racers where it needs them (`place`).
static func make_race(rate: int, speed: float, slots: PackedInt32Array) -> RaceSimulation:
	var simulation: RaceSimulation = Kit.make_race(make_setup(rate, speed, slots))
	if simulation != null:
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, 1)
	return simulation


## Metres from the centreline of a route to the centre of one of its lanes.
static func lane_center(route: int, lane: int) -> float:
	return (float(lane) - 0.5 * float(LANES[route] - 1)) * LANE_WIDTH


## Puts a racer of a state on a route: on the ground in the centre of `lane` at `s` metres, at
## `speed` metres per second, in `stage` with that many checkpoints passed.
static func place(racer: RacerState, route: int, s: float, lane: int, speed: float,
		stage: int) -> void:
	racer.motion.reset_to_lane(lane, lane_center(route, lane))
	racer.motion.route_id = route
	racer.motion.s = s
	racer.motion.forward_speed = speed
	racer.stage_index = stage
	racer.checkpoints_passed = stage


## The position of the gate of a stage on a route, or `NO_GATE`.
static func gate_on(route: int, stage: int) -> float:
	return GATES[route * STAGES + stage]


## The stage of a position on a route: the stage in which a racer enters the route and one more
## for every gate of the route at or before the position.
static func reference_stage(route: int, s: float) -> int:
	var stage: int = ENTRY_STAGES[route]
	for index: int in STAGES:
		if gate_on(route, index) <= s:
			stage += 1
	return stage


## The mapped progress of a position in metres of the main route, from the tables: linear between
## the progress anchors of the route.
static func reference_progress(route: int, s: float) -> float:
	if route == 0:
		return s
	var first: int = _piece(route, s)
	var share: float = (s - KNOT_S[first]) / (KNOT_S[first + 1] - KNOT_S[first])
	return KNOT_P[first] + (KNOT_P[first + 1] - KNOT_P[first]) * share


## Metres of mapped progress per metre along the route at a position.
static func reference_slope(route: int, s: float) -> float:
	if route == 0:
		return 1.0
	var first: int = _piece(route, s)
	return (KNOT_P[first + 1] - KNOT_P[first]) / (KNOT_S[first + 1] - KNOT_S[first])


static func _piece(route: int, s: float) -> int:
	var first: int = route * KNOTS
	return first + 1 if s >= KNOT_S[first + 1] else first


## The connector that leads from one route to another, or -1.
static func connector_between(from_route: int, to_route: int) -> int:
	for index: int in CONNECTOR_COUNT:
		if CONNECTOR_FROM_ROUTE[index] == from_route and CONNECTOR_TO_ROUTE[index] == to_route:
			return index
	return -1


## The share of its stage that lies behind a racer, 0 to 1, from the reference progress.
static func reference_share(racer: RacerState) -> float:
	var stage: int = racer.stage_index
	var from: float = 0.0 if stage == 0 else gate_on(0, stage - 1)
	var progress: float = reference_progress(racer.motion.route_id, racer.motion.s)
	return clampf((progress - from) / (gate_on(0, stage) - from), 0.0, 1.0)


## The slots in the order of TD-005 from the positions of a state and the tables alone: finished
## racers by finish tick, crossing fraction and slot; the others by stage, by the share of their
## stage that lies behind them on the scale of the main route, by the earlier tick of entering the
## stage and by slot.
static func expected_ranking(state: RaceState) -> PackedInt32Array:
	# The share of each racer once, then an insertion by `_ranks_before`: the place of a racer in
	# `order` is its place in the list of the racers.
	var shares: PackedFloat64Array = PackedFloat64Array()
	var order: PackedInt32Array = PackedInt32Array()
	for index: int in state.racers.size():
		var racer: RacerState = state.racers[index]
		shares.append(0.0 if racer.finished else reference_share(racer))
		var place_at: int = order.size()
		while place_at > 0 and _ranks_before(racer, shares[index],
				state.racers[order[place_at - 1]], shares[order[place_at - 1]]):
			place_at -= 1
		order.insert(place_at, index)
	var ranking: PackedInt32Array = PackedInt32Array()
	for index: int in order:
		ranking.append(state.racers[index].slot)
	return ranking


static func _ranks_before(first: RacerState, first_share: float, second: RacerState,
		second_share: float) -> bool:
	if first.finished != second.finished:
		return first.finished
	if first.finished:
		if first.finish_tick != second.finish_tick:
			return first.finish_tick < second.finish_tick
		if first.finish_fraction != second.finish_fraction:
			return first.finish_fraction < second.finish_fraction
		return first.slot < second.slot
	if first.stage_index != second.stage_index:
		return first.stage_index > second.stage_index
	if first_share != second_share:
		return first_share > second_share
	if first.stage_entry_tick != second.stage_entry_tick:
		return first.stage_entry_tick < second.stage_entry_tick
	return first.slot < second.slot


## Steps a race one tick with the given bits pressed by the racer of `slot`. Returns its events.
static func step_pressed(simulation: RaceSimulation, slot: int, bits: int) -> Array[RaceEvent]:
	var inputs: Array[InputFrame] = []
	for index: int in slot:
		inputs.append(null)
	inputs.append(InputFrame.create(simulation.get_tick(), bits))
	return simulation.step(inputs)


## The racer of `slot` after the last step of a race (its motion and progress).
static func racer_of(simulation: RaceSimulation, slot: int) -> RacerState:
	var racer: RacerState = RacerState.new()
	simulation.copy_racer_to(slot, racer)
	return racer
