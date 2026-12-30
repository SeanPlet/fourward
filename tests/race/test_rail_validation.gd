extends "res://tests/harness/suite.gd"
## What the checks refuse of a rail, a rail transfer and a technical connector, each with its
## named reason (task 03-rail-grinding; docs/TECHNICAL_PLAN.md TD-058; docs/plans/PHASE_03.md
## section 4.3: I3 "no window of zero ticks", I5 "a rail never forces a hit", I7): the data alone
## (`GrindRail.problems`, `RailTransfer.problems`, `RouteConnector.transition_problems`), the
## course (`RaceCourse.problems`) and the set-up of a race (`RaceSetup.problems`). The fixture of
## tests/race/rail_kit.gd has none of them (tests/race/test_rail_entry.gd).

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")

const LANES: int = 5
const LENGTH: float = 220.0
const PLAN_VALUES: PackedStringArray = [
	"entry_s_tolerance_m", "entry_lateral_tolerance_m", "entry_height_tolerance_m",
	"min_entry_speed_mps", "speed_cap_mps", "required_clearance_m",
]


func test_a_rail_names_each_of_its_own_problems() -> void:
	check_eq(_rail().problems(LANES, LENGTH), PackedStringArray(), "the rail of the cases")
	var rail: GrindRail = _rail()
	rail.id = 0
	_expect(rail.problems(LANES, LENGTH), "the id must be positive")
	rail = _rail()
	rail.lane = LANES
	_expect(rail.problems(LANES, LENGTH), "lane 5 does not exist on route 0")
	rail = _rail()
	rail.lane = -1
	_expect(rail.problems(LANES, LENGTH), "lane -1 does not exist on route 0")
	# The stretch: forward, after the start of the route, at most to its end.
	for stretch: Vector2 in [Vector2(0.0, 80.0), Vector2(30.0, LENGTH + 1.0), Vector2(80.0, 30.0),
			Vector2(40.0, 40.0)]:
		rail = _rail()
		rail.start_s = stretch.x
		rail.end_s = stretch.y
		_expect(rail.problems(LANES, LENGTH), "the rail must run forward inside route 0")
	rail = _rail()
	rail.height_s = PackedFloat64Array([50.0, 40.0])
	rail.height_m = PackedFloat64Array([0.8, 1.0])
	_expect(rail.problems(LANES, LENGTH), "the knots of the height profile must be in order")
	rail = _rail()
	rail.height_m = PackedFloat64Array([-0.1])
	_expect(rail.problems(LANES, LENGTH), "the rail must not run below the route surface")
	rail = _rail()
	rail.height_m = PackedFloat64Array([0.8, 1.0])
	_expect(rail.problems(LANES, LENGTH), "the height profile needs one height per knot")
	rail = _rail()
	rail.height_m = PackedFloat64Array([INF])
	_expect(rail.problems(LANES, LENGTH), "the height profile must hold finite numbers")
	for value_name: String in PLAN_VALUES:
		rail = _rail()
		rail.set(value_name, 0.0)
		_expect(rail.problems(LANES, LENGTH), "%s must be positive" % value_name)
		rail.set(value_name, NAN)
		check_eq(rail.problems(LANES, LENGTH),
				PackedStringArray(["%s must be a finite number" % value_name]),
				"a value that is no number is reported alone: %s" % value_name)
	rail = _rail()
	rail.min_entry_speed_mps = rail.speed_cap_mps + 0.5
	_expect(rail.problems(LANES, LENGTH), "min_entry_speed_mps must not be above speed_cap_mps")
	# The entry volume lies on the rail: its bounds may meet the ends of the rail.
	rail = _rail()
	rail.entry_s = rail.start_s + rail.entry_s_tolerance_m
	check_eq(rail.problems(LANES, LENGTH), PackedStringArray(),
			"a volume that starts with the rail")
	rail.entry_s = rail.start_s + rail.entry_s_tolerance_m - 0.01
	_expect(rail.problems(LANES, LENGTH), "the entry volume must lie on the rail")
	rail.entry_s = rail.end_s - rail.entry_s_tolerance_m + 0.01
	_expect(rail.problems(LANES, LENGTH), "the entry volume must lie on the rail")


func test_a_transfer_and_a_technical_connector_name_their_own_problems() -> void:
	var from: GrindRail = GrindRail.create(1, 1, 0, 1, 30.0, 80.0, 32.0, 0.8)
	var to: GrindRail = GrindRail.create(2, 2, 0, 2, 40.0, 100.0, 42.0, 0.8)
	check_eq(_transfer(50.0).problems(from, to), PackedStringArray(), "the transfer of the cases")
	var transfer: RailTransfer = _transfer(50.0)
	transfer.id = 0
	_expect(transfer.problems(from, to), "the id must be positive")
	transfer = _transfer(50.0)
	transfer.window_seconds = 0.0
	_expect(transfer.problems(from, to), "window_seconds must be positive")
	transfer = _transfer(NAN)
	_expect(transfer.problems(from, to), "at_s and window_seconds must be finite numbers")
	_expect(_transfer(50.0).problems(from, null), "it must join two rails of the course")
	_expect(_transfer(50.0).problems(null, to), "it must join two rails of the course")
	var far: GrindRail = GrindRail.create(3, 3, 0, 3, 40.0, 100.0, 42.0, 0.8)
	_expect(_transfer(50.0).problems(from, far),
			"it must join rails in adjacent lanes of one route")
	var elsewhere: GrindRail = GrindRail.create(4, 4, 1, 2, 40.0, 100.0, 42.0, 0.8)
	_expect(_transfer(50.0).problems(from, elsewhere),
			"it must join rails in adjacent lanes of one route")
	# The window, 5.4 m at the cap of 18 m/s, lies on both rails: from 40 m, where the second
	# rail starts, to 74.6 m, where it ends with the first.
	check_eq(_transfer(40.0).problems(from, to), PackedStringArray(), "the first window")
	_expect(_transfer(39.9).problems(from, to), "its window must lie on both rails")
	check_eq(_transfer(74.5).problems(from, to), PackedStringArray(), "a late window")
	_expect(_transfer(74.7).problems(from, to), "its window must lie on both rails")
	var connector: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, 110.0, 1,
			0.0, PackedInt32Array([3, 4]), PackedInt32Array([0, 1]))
	connector.transition_window_seconds = 0.0
	check_eq(connector.transition_problems(), PackedStringArray(),
			"a connector that is not technical has no transition to check")
	connector.technical = true
	_expect(connector.transition_problems(), "a technical connector needs a positive transition id")
	_expect(connector.transition_problems(),
			"transition_window_seconds must be a positive, finite number")
	connector.transition_id = 721
	connector.transition_window_seconds = NAN
	check_eq(connector.transition_problems(),
			PackedStringArray(["transition_window_seconds must be a positive, finite number"]),
			"a window that is no number")
	connector.transition_window_seconds = 0.3
	check_eq(connector.transition_problems(), PackedStringArray(), "a technical connector")


func test_the_course_names_each_problem_of_its_rails() -> void:
	var course: RaceCourse = Rails.build()
	course.rails.append(null)
	_expect(course.problems(), "rail entry 3 is empty")
	course = Rails.build()
	course.rails[2].route_id = 7
	_expect(course.problems(), "rail 703 names route 7, which the course does not have")
	course = Rails.build()
	course.rails[2].lane = 5
	_expect(course.problems(), "rail 703: lane 5 does not exist on route 0")
	# A rail ends before the finish gate.
	course = Rails.build()
	course.rails[2].end_s = Rails.FINISH_S
	_expect(course.problems(), "rail 703 must end before the finish gate")
	# It keeps the clearance of a connector end: the fork at 110 m, the merge at 142 m.
	course = Rails.build()
	course.rails[2] = GrindRail.create(Rails.RAIL_C, Rails.RAIL_C, 0, 0, 100.0, 109.5, 102.0, 0.0)
	_expect(course.problems(), "rail 703 lies less than 1.0 m from connector 0")
	# Two rails of one lane do not overlap; in another lane they may.
	course = Rails.build()
	course.rails.append(GrindRail.create(704, 704, 0, Rails.A_LANE, 79.0, 100.0, 81.0, 0.8))
	_expect(course.problems(), "the rails 701 and 704 overlap in lane 1 of route 0")
	course = Rails.build()
	course.rails.append(GrindRail.create(704, 704, 0, 3, 30.0, 80.0, 32.0, 0.8))
	check_eq(course.problems(), PackedStringArray(), "a third rail beside the two")
	# I5: no solid proxy reaches into the space that a racer on the rail needs. A blocker in the
	# lane of rail A does, 1 m behind its end too; 3 m behind it does not, and the gap of the
	# fixture under rail B never does.
	for blocker_s: float in [50.0, Rails.A_END + 1.0]:
		course = Rails.build()
		course.row_s = PackedFloat64Array([blocker_s, Rails.GAP_S])
		course.row_cells = PackedStringArray([".B...", "..G.."])
		_expect(course.problems(), "reaches into the required clearance of rail 701")
	course = Rails.build()
	course.row_s = PackedFloat64Array([Rails.A_END + 3.0, Rails.GAP_S])
	course.row_cells = PackedStringArray([".B...", "..G.."])
	check_eq(course.problems(), PackedStringArray(), "a blocker 3 m behind the rail, a gap under B")
	# No rail crosses the ramp of a launch (lane 4, 8 m to 12 m).
	course = Rails.build()
	course.rails.append(GrindRail.create(704, 704, 0, 4, 10.0, 30.0, 14.0, 0.8))
	_expect(course.problems(), "rail 704 crosses the ramp of launch 501")


func test_the_course_names_each_problem_of_its_transfers_and_reward_ids() -> void:
	var course: RaceCourse = Rails.build()
	course.rail_transfers.append(null)
	_expect(course.problems(), "rail transfer entry 1 is empty")
	course = Rails.build()
	course.rail_transfers[0].to_rail_id = 799
	_expect(course.problems(), "rail transfer 711: it must join two rails of the course")
	# Rail B two lanes from rail A: the transfer joins no neighbours.
	course = Rails.build()
	course.rails[1].lane = Rails.A_LANE + 2
	_expect(course.problems(),
			"rail transfer 711: it must join rails in adjacent lanes of one route")
	course = Rails.build()
	course.rail_transfers[0].at_s = 75.0
	_expect(course.problems(), "rail transfer 711: its window must lie on both rails")
	course = Rails.build()
	course.connectors[0].transition_id = 0
	_expect(course.problems(), "connector 0: a technical connector needs a positive transition id")
	# One name space of opportunity ids: the rails, the transfers, the transitions, the tricks
	# and the landings.
	course = Rails.build()
	course.rails[1].id = Rails.RAIL_A
	_expect(course.problems(), "the opportunity id 701 stands twice")
	course = Rails.build()
	course.rail_transfers[0].id = Rails.RAIL_C
	_expect(course.problems(), "the opportunity id 703 stands twice")
	course = Rails.build()
	course.connectors[0].transition_id = Rails.TRANSFER
	_expect(course.problems(), "the opportunity id 711 stands twice")
	course = Rails.build()
	course.rails[2].id = Rails.TRICK
	_expect(course.problems(), "the opportunity id 501 stands twice")
	course = Rails.build()
	course.connectors[0].transition_id = Rails.LANDING
	_expect(course.problems(), "the opportunity id 502 stands twice")
	# A reward group has one kind: the group of a launch is no group of a rail.
	course = Rails.build()
	course.rails[0].group_id = Rails.LAUNCH_GROUP
	_expect(course.problems(), "rail 701: its reward group 500 is that of a launch")
	course = Rails.build()
	course.rail_transfers[0].group_id = Rails.LAUNCH_GROUP
	_expect(course.problems(), "rail transfer 711: its reward group 500 is that of a launch")
	course = Rails.build()
	course.connectors[0].transition_group_id = Rails.LAUNCH_GROUP
	_expect(course.problems(), "connector 0: its reward group 500 is that of a launch")


func test_the_set_up_refuses_a_window_of_zero_ticks_and_a_transfer_that_ends_off_a_rail() -> void:
	for rate: int in Kit.RATES:
		var note: String = "%d ticks/s" % rate
		# I3: an entry volume and a transfer window hold at least one tick at the speed cap.
		var course: RaceCourse = Rails.build()
		course.rails[0].entry_s_tolerance_m = 0.05
		var race_setup: RaceSetup = Rails.make_setup(rate, 12.0, course)
		_expect(race_setup.problems(), "rail 701: its entry volume of 0.1 m is shorter than", note)
		check_null(Kit.make_race(race_setup), "no race is set up on it, %s" % note)
		course = Rails.build()
		course.rail_transfers[0].window_seconds = 0.005
		_expect(Rails.make_setup(rate, 12.0, course).problems(),
				"rail transfer 711: its window of 0.09 m is shorter than", note)
		# I7: a lane change that starts at the end of the window ends on both rails. The window
		# from 74 m ends at 79.4 m, and the lane change needs 3 m more at the cap of 18 m/s.
		course = Rails.build()
		course.rail_transfers[0].at_s = 74.0
		check_eq(course.problems(), PackedStringArray(), "the course alone accepts it, %s" % note)
		_expect(Rails.make_setup(rate, 12.0, course).problems(),
				"rail transfer 711: a lane change that starts at the end of its window ends", note)
		# With a rail cap of 10 m/s the same transfer fits: 3 m of window and 1.7 m of lane change.
		course = Rails.build(false, 10.0)
		course.rail_transfers[0].at_s = 74.0
		check_eq(Rails.make_setup(rate, 12.0, course).problems(), PackedStringArray(),
				"at a rail cap of 10 m/s it ends on the rails, %s" % note)


func _rail() -> GrindRail:
	return GrindRail.create(41, 41, 0, 1, 30.0, 80.0, 32.0, 0.8)


func _transfer(at_s: float) -> RailTransfer:
	return RailTransfer.create(51, 51, 1, 2, at_s)


## Checks that one of `problems` holds `fragment`.
func _expect(problems: PackedStringArray, fragment: String, note: String = "") -> void:
	for problem: String in problems:
		if problem.contains(fragment):
			check(true)
			return
	fail("no problem holds '%s'%s; the problems: %s" % [fragment,
			"" if note == "" else " (%s)" % note, problems])
