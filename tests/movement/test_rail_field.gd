extends "res://tests/harness/suite.gd"
## `RailField` on its own (task 03-rail-grinding; docs/TECHNICAL_PLAN.md TD-058; 01 "Rail grinding
## and parkour": "Snap only inside valid entry tolerance and with suitable velocity", "lane change
## only at marked transfer connectors"): the entry test at every boundary value of the tolerances
## and just outside each, the window of a transfer at its first position and at its end, the
## height profile, and the lookups. The values are the plan values of TD-058 as
## tests/data/test_rail_defaults.gd checks them; the suites of tests/race/ drive the same rules
## through the race.

const RAIL: int = 41
const OTHER: int = 42
const GROUND: int = 43
const BRANCH: int = 44
const TRANSFER: int = 51
const LANES: int = 5
const LANE_WIDTH: float = 2.2
const LANE: int = 1
const HEIGHT: float = 0.8
const ENTRY_S: float = 32.0
const S_TOLERANCE: float = 2.0
const LATERAL_TOLERANCE: float = 0.55
const HEIGHT_TOLERANCE: float = 0.3
const MIN_SPEED: float = 9.0
const CAP: float = 18.0
const WINDOW_SECONDS: float = 0.3
const AT_S: float = 50.0
## A step that is far above the rounding of these values and far below any tolerance.
const JUST: float = 0.000000001


func test_the_entry_takes_every_boundary_value_and_refuses_the_value_just_outside() -> void:
	var field: RailField = _field()
	var index: int = field.index_of(RAIL)
	var line: float = field.lateral_at(index)
	check_eq(line, (float(LANE) - 2.0) * LANE_WIDTH, "the line is the centre of the lane")
	# A racer that comes down from 0.9 m to 0.85 m over the middle of the entry volume, on the
	# line of the rail, at 12 m/s.
	check_eq(field.entry(0, ENTRY_S, line, LANE, 0.9, 0.85, -1.0, 12.0), index, "inside all")
	# Along the route: the two ends of the volume.
	for side: float in [-1.0, 1.0]:
		var bound: float = ENTRY_S + side * S_TOLERANCE
		check_eq(field.entry(0, bound, line, LANE, 0.9, 0.85, -1.0, 12.0), index,
				"s at the bound %s" % bound)
		check_eq(field.entry(0, bound + side * JUST, line, LANE, 0.9, 0.85, -1.0, 12.0),
				RailField.NONE, "s just beyond the bound %s" % bound)
	# Across the route: the tolerance to either side, and the lane that the racer moves to.
	for side: float in [-1.0, 1.0]:
		var bound: float = line + side * LATERAL_TOLERANCE
		check_eq(field.entry(0, ENTRY_S, bound, LANE, 0.9, 0.85, -1.0, 12.0), index,
				"lateral at the bound %s" % bound)
		check_eq(field.entry(0, ENTRY_S, bound + side * JUST, LANE, 0.9, 0.85, -1.0, 12.0),
				RailField.NONE, "lateral just beyond the bound %s" % bound)
	for lane: int in [LANE - 1, LANE + 1]:
		check_eq(field.entry(0, ENTRY_S, line, lane, 0.9, 0.85, -1.0, 12.0), RailField.NONE,
				"a racer that moves to lane %d" % lane)
	# In height: the racer ended the tick at most the tolerance above the rail, and started it at
	# most the tolerance below.
	var top: float = HEIGHT + HEIGHT_TOLERANCE
	var bottom: float = HEIGHT - HEIGHT_TOLERANCE
	check_eq(field.entry(0, ENTRY_S, line, LANE, 1.4, top, -1.0, 12.0), index,
			"it ends the tick at the upper bound")
	check_eq(field.entry(0, ENTRY_S, line, LANE, 1.4, top + JUST, -1.0, 12.0), RailField.NONE,
			"it ends the tick just above the upper bound")
	check_eq(field.entry(0, ENTRY_S, line, LANE, bottom, 0.4, -1.0, 12.0), index,
			"it starts the tick at the lower bound")
	check_eq(field.entry(0, ENTRY_S, line, LANE, bottom - JUST, 0.4, -1.0, 12.0), RailField.NONE,
			"it starts the tick just below the lower bound")
	# The sweep: a fall that passes the whole band inside one tick still snaps.
	check_eq(field.entry(0, ENTRY_S, line, LANE, 1.3, 0.2, -30.0, 12.0), index,
			"a fall through the band in one tick")
	# The forward speed: the least speed, and a step below it.
	check_eq(field.entry(0, ENTRY_S, line, LANE, 0.9, 0.85, -1.0, MIN_SPEED), index,
			"at the minimum entry speed")
	check_eq(field.entry(0, ENTRY_S, line, LANE, 0.9, 0.85, -1.0, MIN_SPEED - JUST),
			RailField.NONE, "just below the minimum entry speed")
	# Suitable velocity: not rising. At the apex the vertical speed is 0.
	check_eq(field.entry(0, ENTRY_S, line, LANE, 0.9, 0.9, 0.0, 12.0), index, "at its apex")
	check_eq(field.entry(0, ENTRY_S, line, LANE, 0.85, 0.9, JUST, 12.0), RailField.NONE,
			"a racer that rises")
	# Another route, and a route that the course does not have.
	check_eq(field.entry(1, ENTRY_S, line, LANE, 0.9, 0.85, -1.0, 12.0), RailField.NONE,
			"a racer on another route")
	check_eq(field.entry(7, ENTRY_S, line, LANE, 0.9, 0.85, -1.0, 12.0), RailField.NONE,
			"a route that the course does not have")
	check_eq(field.entry(-1, ENTRY_S, line, LANE, 0.9, 0.85, -1.0, 12.0), RailField.NONE,
			"a negative route")


func test_a_rail_on_the_surface_takes_a_racer_on_the_ground_and_none_below_it() -> void:
	var field: RailField = _field()
	var index: int = field.index_of(GROUND)
	var line: float = field.lateral_at(index)
	check_eq(field.entry(0, 152.0, line, 0, 0.0, 0.0, 0.0, 12.0), index,
			"a racer on the ground: the route entry")
	check_eq(field.entry(0, 152.0, line, 0, 0.4, HEIGHT_TOLERANCE, -2.0, 12.0), index,
			"a racer that comes down to the tolerance above it")
	check_eq(field.entry(0, 152.0, line, 0, 0.4, HEIGHT_TOLERANCE + JUST, -2.0, 12.0),
			RailField.NONE, "a racer that is still above the tolerance")
	check_eq(field.entry(0, 152.0, line, 0, -JUST, -0.1, -2.0, 12.0), RailField.NONE,
			"a racer that started the tick below the surface: it is falling")
	# The rail 0.8 m up does not take a racer on the ground under it.
	var high: int = field.index_of(RAIL)
	check_eq(field.entry(0, ENTRY_S, field.lateral_at(high), LANE, 0.0, 0.0, 0.0, 12.0),
			RailField.NONE, "a racer on the ground under a rail")


func test_the_window_of_a_transfer_holds_its_first_position_and_not_its_end() -> void:
	var field: RailField = _field()
	var from: int = field.index_of(RAIL)
	var to: int = field.index_of(OTHER)
	var transfer: int = field.transfer_index_of(TRANSFER)
	check_eq(field.transfer_count(), 1, "the transfer to a rail that the field lacks is left out")
	check_eq(field.transfer_id_at(transfer), TRANSFER, "its id")
	check_eq(field.transfer_from_at(transfer), from, "the rail that it leaves")
	check_eq(field.transfer_target_at(transfer), to, "the rail that it leads to")
	check_eq(field.transfer_direction_at(transfer), 1, "to the right")
	var closes: float = AT_S + CAP * WINDOW_SECONDS
	check_eq(field.transfer_opens_at(transfer), AT_S, "it opens at its connector")
	check_eq(field.transfer_closes_at(transfer), closes, "and is as long as the cap carries")
	check_eq(field.transfer(from, AT_S, 1), transfer, "at the position where it opens")
	check_eq(field.transfer(from, AT_S - JUST, 1), RailField.NONE, "just before it opens")
	check_eq(field.transfer(from, closes - JUST, 1), transfer, "just before it closes")
	check_eq(field.transfer(from, closes, 1), RailField.NONE, "at the position where it closes")
	check_eq(field.transfer(from, AT_S, -1), RailField.NONE, "the other direction")
	check_eq(field.transfer(to, AT_S, -1), RailField.NONE, "it leads one way")
	check_eq(field.missed_transfer(from, 1), transfer, "a press towards it outside the window")
	check_eq(field.missed_transfer(from, -1), RailField.NONE, "no transfer in that direction")
	check_eq(field.missed_transfer(to, 1), RailField.NONE, "no transfer leaves the other rail")
	check_eq(field.transfer_index_of(99), RailField.NONE, "a transfer that the field lacks")


func test_the_height_follows_the_profile_and_the_lookups_name_the_rails() -> void:
	var field: RailField = _field()
	check_eq(field.rail_count(), 3, "three rails")
	var index: int = field.index_of(OTHER)
	check_eq(field.id_at(index), OTHER, "id")
	check_eq(field.route_at(index), 0, "route")
	check_eq(field.lane_at(index), LANE + 1, "lane")
	check_eq(field.lateral_at(index), 0.0, "the middle lane lies on the centreline")
	check_eq(field.start_s_at(index), 40.0, "start")
	check_eq(field.end_s_at(index), 100.0, "the designated end")
	check_eq(field.speed_cap_at(index), 14.0, "its speed cap")
	check_eq(field.index_of(99), RailField.NONE, "a rail that the field lacks")
	# The profile of that rail: 0.8 m up to 60 m, up to 1.2 m at 70 m, level beyond.
	check_eq(field.height_at(index, 40.0), 0.8, "before the first knot")
	check_eq(field.height_at(index, 60.0), 0.8, "at the first knot")
	check_near(field.height_at(index, 65.0), 1.0, JUST, "half way up")
	check_eq(field.height_at(index, 70.0), 1.2, "at the last knot")
	check_eq(field.height_at(index, 99.0), 1.2, "beyond the last knot")
	check_eq(GrindRail.profile_at(PackedFloat64Array(), PackedFloat64Array(), 5.0), 0.0,
			"a rail without a knot lies on the surface")
	var rail: GrindRail = GrindRail.create(OTHER, OTHER, 0, LANE + 1, 40.0, 100.0, 42.0, 0.8)
	rail.height_s = PackedFloat64Array([60.0, 70.0])
	rail.height_m = PackedFloat64Array([0.8, 1.2])
	check_eq(rail.height_range(40.0, 100.0), Vector2(0.8, 1.2), "the range of the whole rail")
	check_eq(rail.height_range(62.5, 67.5), Vector2(0.9, 1.1), "the range of a piece of the slope")


func test_a_rail_of_a_branch_lies_on_a_lane_of_its_route_and_takes_a_racer_of_that_route() -> void:
	# Route 1 has two lanes: the centre of its lane 1 lies half a lane width beside its centreline,
	# where the five lanes of route 0 have no lane centre.
	var rails: Array[GrindRail] = [
		GrindRail.create(RAIL, RAIL, 0, LANE, 30.0, 80.0, ENTRY_S, HEIGHT),
		GrindRail.create(BRANCH, BRANCH, 1, 1, 10.0, 25.0, 12.0, 0.0),
	]
	var no_transfers: Array[RailTransfer] = []
	var field: RailField = RailField.new(rails, no_transfers, PackedInt32Array([LANES, 2]),
			LANE_WIDTH)
	var index: int = field.index_of(BRANCH)
	var line: float = 0.5 * LANE_WIDTH
	check_eq(field.route_at(index), 1, "its route")
	check_eq(field.lateral_at(index), line, "the centre of lane 1 of the two lanes of its route")
	check_eq(field.entry(1, 12.0, line, 1, 0.0, 0.0, 0.0, 12.0), index,
			"a racer of the branch on its line snaps")
	check_eq(field.entry(0, 12.0, line, 1, 0.0, 0.0, 0.0, 12.0), RailField.NONE,
			"a racer of the main route at the same place does not")
	check_eq(field.entry(2, 12.0, line, 1, 0.0, 0.0, 0.0, 12.0), RailField.NONE,
			"nor one of a route that the field does not have")
	var main_line: float = field.lateral_at(field.index_of(RAIL))
	check_eq(field.entry(0, ENTRY_S, main_line, LANE, HEIGHT, HEIGHT, 0.0, 12.0), 0,
			"the rail of the main route takes a racer of the main route")
	check_eq(field.entry(1, ENTRY_S, main_line, LANE, HEIGHT, HEIGHT, 0.0, 12.0), RailField.NONE,
			"and no racer of the branch")


## A field of one route with five lanes: a rail 0.8 m above lane 1, a rail with a profile above
## lane 2, a rail on the surface of lane 0, and a transfer from the first to the second; one more
## transfer names a rail that the field does not have.
func _field() -> RailField:
	var other: GrindRail = GrindRail.create(OTHER, OTHER, 0, LANE + 1, 40.0, 100.0, 42.0, 0.8)
	other.height_s = PackedFloat64Array([60.0, 70.0])
	other.height_m = PackedFloat64Array([0.8, 1.2])
	other.speed_cap_mps = 14.0
	var rails: Array[GrindRail] = [
		GrindRail.create(RAIL, RAIL, 0, LANE, 30.0, 80.0, ENTRY_S, HEIGHT),
		other,
		GrindRail.create(GROUND, GROUND, 0, 0, 150.0, 170.0, 152.0, 0.0),
		null,
	]
	var transfers: Array[RailTransfer] = [
		RailTransfer.create(TRANSFER, TRANSFER, RAIL, OTHER, AT_S),
		RailTransfer.create(TRANSFER + 1, TRANSFER + 1, RAIL, 99, AT_S),
		null,
	]
	return RailField.new(rails, transfers, PackedInt32Array([LANES, 2]), LANE_WIDTH)
