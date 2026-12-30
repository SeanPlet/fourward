extends "res://tests/harness/suite.gd"
## The tunables of the rails, each compared with the document that gives it (task
## 03-rail-grinding; docs/TECHNICAL_PLAN.md TD-007 and TD-058; docs/plans/PHASE_03.md section
## 4.4): the plan values of `GrindRail`, `RailTransfer` and `RouteConnector` and the constant
## `RaceCourse.RAIL_CLEARANCE_M`. 01 "Rail grinding and parkour" gives no number for a tolerance,
## the entry speed, the rail cap or a window, so every row cites the table of TD-058, and every
## `fragment` must stand there: a changed default and a changed table fail until both agree.
##
## The two pack values of the rails, the base FLOW of a rail grind (10) and of a perfect route
## transition (20), are rows of tests/data/test_flow_defaults.gd, which cites 01 "Perfect
## actions"; this suite checks that the judge of the rails pays those two.

const DefaultTable := preload("res://tests/data/default_table.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const PACK_01: String = "res://Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md"
const CLAUSE: String = "TD-058"
## The export group of every plan value of the three classes.
const PLAN_GROUP: String = "Plan values (TD-058), not pack values"
const GROUP: String = "not pack values"

const RAIL_ROWS: Array[Dictionary] = [
	{"property": "entry_s_tolerance_m", "value": 2.0, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `entry_s_tolerance_m` | 2.0 |", "group": GROUP},
	{"property": "entry_lateral_tolerance_m", "value": 0.55, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `entry_lateral_tolerance_m` | 0.55 |", "group": GROUP},
	{"property": "entry_height_tolerance_m", "value": 0.3, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `entry_height_tolerance_m` | 0.3 |", "group": GROUP},
	{"property": "min_entry_speed_mps", "value": 9.0, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `min_entry_speed_mps` | 9.0 |", "group": GROUP},
	{"property": "speed_cap_mps", "value": 18.0, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `speed_cap_mps` | 18.0 |", "group": GROUP},
	{"property": "required_clearance_m", "value": 1.8, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `required_clearance_m` | 1.8 |", "group": GROUP},
]
const TRANSFER_ROWS: Array[Dictionary] = [
	{"property": "window_seconds", "value": 0.3, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `window_seconds` | 0.3 |", "group": GROUP},
]
const CONNECTOR_ROWS: Array[Dictionary] = [
	{"property": "transition_window_seconds", "value": 0.3, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `transition_window_seconds` | 0.3 |", "group": GROUP},
]
## The constant of `RaceCourse`, a row of the same table.
const CLEARANCE_ROWS: Array[Dictionary] = [
	{"property": "RAIL_CLEARANCE_M", "value": 1.0, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `RAIL_CLEARANCE_M` | 1.0 |", "group": GROUP},
]
## What 01 says of a rail, which the reasons of TD-058 answer: the pack names the values and gives
## no number for them.
const PACK_FRAGMENTS: PackedStringArray = [
	"Authored rail splines with entry volumes, target exit, speed cap and required clearance.",
	"Snap only inside valid entry tolerance and with suitable velocity",
	"lane change only at marked transfer connectors",
]
## The height of the rail in the reason of `entry_s_tolerance_m` (the rails of the fixture).
const REASON_RAIL_HEIGHT_M: float = 0.8
## The authored fields of each class: exported, outside the group of the plan values.
const RAIL_AUTHORED: PackedStringArray = [
	"id", "group_id", "route_id", "start_s", "end_s", "lane", "height_s", "height_m", "entry_s",
]
const TRANSFER_AUTHORED: PackedStringArray = [
	"id", "group_id", "from_rail_id", "to_rail_id", "at_s",
]
const CONNECTOR_AUTHORED: PackedStringArray = [
	"kind", "from_route", "from_s", "to_route", "to_s", "from_lanes", "to_lanes", "technical",
	"transition_id", "transition_group_id",
]


func test_the_tables_are_well_formed_and_cite_td_058() -> void:
	for rows: Array[Dictionary] in _tables():
		check_eq(DefaultTable.table_problems(rows), PackedStringArray(), "problems of a table")
		for row: Dictionary in rows:
			check_eq(row["file"], PLAN, "%s, a plan value, cites the technical plan"
					% row["property"])
			check_eq(row["clause"], CLAUSE, "%s cites TD-058" % row["property"])
			check_eq(row["fragment"], "| `%s` | %s |" % [row["property"], row["value"]],
					"the fragment of %s is its row of the table" % row["property"])
	check_eq(RAIL_ROWS.size() + TRANSFER_ROWS.size() + CONNECTOR_ROWS.size()
			+ CLEARANCE_ROWS.size(), 9, "the plan values of TD-058")


func test_every_cited_fragment_stands_in_its_source() -> void:
	for rows: Array[Dictionary] in _tables():
		check_eq(DefaultTable.citation_problems(rows), PackedStringArray(),
				"citations that were not found")
	# The entry itself, and what the pack leaves open.
	var plan: String = DefaultTable.single_spaced(FileAccess.get_file_as_string(PLAN))
	check_contains(plan, "### TD-058 ", "the entry of the decision")
	var pack: String = DefaultTable.single_spaced(FileAccess.get_file_as_string(PACK_01))
	for fragment: String in PACK_FRAGMENTS:
		check_contains(pack, fragment, "01 \"Rail grinding and parkour\"")


func test_every_script_default_is_the_cited_value() -> void:
	check_eq(DefaultTable.value_problems(GrindRail.new(), RAIL_ROWS), PackedStringArray(),
			"defaults of GrindRail that differ from the table")
	check_eq(DefaultTable.value_problems(GrindRail.create(1, 1, 0, 1, 30.0, 80.0, 32.0, 0.8),
			RAIL_ROWS), PackedStringArray(), "a rail of `create` has the plan values")
	check_eq(DefaultTable.value_problems(RailTransfer.new(), TRANSFER_ROWS), PackedStringArray(),
			"defaults of RailTransfer that differ from the table")
	check_eq(DefaultTable.value_problems(RailTransfer.create(2, 2, 1, 3, 50.0), TRANSFER_ROWS),
			PackedStringArray(), "a transfer of `create` has the plan value")
	check_eq(DefaultTable.value_problems(RouteConnector.new(), CONNECTOR_ROWS),
			PackedStringArray(), "defaults of RouteConnector that differ from the table")
	var connector: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, 110.0, 1,
			0.0, PackedInt32Array([3, 4]), PackedInt32Array([0, 1]))
	check_eq(DefaultTable.value_problems(connector, CONNECTOR_ROWS), PackedStringArray(),
			"a connector of `create` has the plan value")
	var clearance: Variant = RaceCourse.RAIL_CLEARANCE_M
	check_eq(typeof(clearance), TYPE_FLOAT, "RAIL_CLEARANCE_M is a float")
	check_eq(clearance, CLEARANCE_ROWS[0]["value"], "RaceCourse.RAIL_CLEARANCE_M")


func test_every_plan_value_has_a_row_and_no_other_export_is_in_the_group() -> void:
	_check_groups(GrindRail.new(), RAIL_ROWS, RAIL_AUTHORED, "GrindRail")
	_check_groups(RailTransfer.new(), TRANSFER_ROWS, TRANSFER_AUTHORED, "RailTransfer")
	_check_groups(RouteConnector.new(), CONNECTOR_ROWS, CONNECTOR_AUTHORED, "RouteConnector")


func test_the_values_are_what_their_reasons_say_of_the_movement_and_the_flow_data() -> void:
	var movement: MovementConfig = Kit.load_movement()
	var flow: FlowConfig = FlowConfig.new()
	var rail: GrindRail = GrindRail.new()
	check_eq(rail.entry_lateral_tolerance_m, 0.25 * movement.lane_width_m,
			"the lateral tolerance is a quarter of the lane width")
	check_eq(rail.required_clearance_m, movement.standing_height_m,
			"the required clearance is the standing height of a racer")
	check_eq(rail.speed_cap_mps, movement.speed_cap_mps,
			"the cap of a rail is the speed cap of 01")
	check_eq(rail.min_entry_speed_mps, 0.75 * movement.base_speed_mps,
			"the least entry speed is three quarters of the base speed")
	check_eq(RailTransfer.new().window_seconds, flow.trick_window_seconds,
			"the window of a transfer is the trick window of 01")
	check_eq(RouteConnector.new().transition_window_seconds, flow.trick_window_seconds,
			"the window of a technical connector is the trick window of 01")
	check_eq(RailTransfer.new().window_length(rail.speed_cap_mps), 18.0 * 0.3,
			"at the cap the window of a transfer is 5.4 m of rail")
	for rate: int in Kit.RATES:
		var simulation: SimulationConfig = Kit.load_simulation(rate)
		var tick_seconds: float = simulation.tick_seconds()
		# The fastest fall of a baseline jump, the take-off speed of its landing, in one tick.
		var params: MovementParams = MovementParams.new(movement, simulation)
		check(rail.entry_height_tolerance_m > params.jump_speed * tick_seconds,
				"the height tolerance is more than the fall of one tick, %d ticks/s" % rate)
		# Plan I3: no window of zero ticks at the speed cap.
		check(2.0 * rail.entry_s_tolerance_m >= movement.speed_cap_mps * tick_seconds,
				"the entry volume holds a tick at the speed cap, %d ticks/s" % rate)
		check_eq(simulation.seconds_to_ticks(RailTransfer.new().window_seconds),
				simulation.seconds_to_ticks(flow.trick_window_seconds),
				"the window of a transfer in ticks at the cap, %d ticks/s" % rate)
		check(simulation.seconds_to_ticks(RouteConnector.new().transition_window_seconds) >= 1,
				"the window of a technical connector holds a tick, %d ticks/s" % rate)
		# The clearance along the route is more than a tick at the cap with half a racer.
		check(RaceCourse.RAIL_CLEARANCE_M >= movement.speed_cap_mps * tick_seconds
				+ 0.5 * movement.racer_length_m,
				"the rail clearance holds a tick at the cap and half a racer, %d ticks/s" % rate)
		# The reason of the s tolerance: the take-offs of a baseline jump that snap on to a rail
		# 0.8 m high fill the entry volume and the way of the fall through the height band; at
		# the speed cap, where they are fewest, they are at least the trick window of 01 in
		# ticks, whatever the place of the racer inside a tick.
		var band: Vector2i = _band_ticks(params, REASON_RAIL_HEIGHT_M,
				rail.entry_height_tolerance_m)
		var step: float = movement.speed_cap_mps * tick_seconds
		var stretch: float = 2.0 * rail.entry_s_tolerance_m + float(band.y - band.x) * step
		check(band.x > 0 and floori(stretch / step)
				>= simulation.seconds_to_ticks(flow.trick_window_seconds),
				"the press window of a rail entry is at least the trick window, %d ticks/s: %s m"
				% [rate, stretch])
	check_eq(RaceCourse.RAIL_CLEARANCE_M, RaceCourse.ANCHOR_CLEARANCE_M,
			"the rail clearance is the clearance of an anchor")
	check_eq(RaceCourse.RAIL_CLEARANCE_M, RouteGraph.CONNECTOR_CLEARANCE_M,
			"and of a connector end")


func test_the_plan_values_can_run_a_race_and_the_judge_pays_the_pack_values() -> void:
	var rail: GrindRail = GrindRail.create(1, 1, 0, 1, 30.0, 80.0, 32.0, 0.8)
	check_eq(rail.problems(5, 220.0), PackedStringArray(), "a rail with the plan values")
	var other: GrindRail = GrindRail.create(3, 3, 0, 2, 40.0, 100.0, 42.0, 0.8)
	check_eq(RailTransfer.create(2, 2, 1, 3, 50.0).problems(rail, other), PackedStringArray(),
			"a transfer with the plan value")
	# The pack values of the two rewards (rows of tests/data/test_flow_defaults.gd).
	var flow: FlowConfig = FlowConfig.new()
	check_eq(flow.rail_grind_flow, 10, "01: a rail grind pays 10 base FLOW")
	check_eq(flow.route_transition_flow, 20, "01: a perfect route transition pays 20 base FLOW")
	check_eq(GrindRail.ACTION_CODE, 7, "the action code of a rail grind")
	check_eq(RailTransfer.ACTION_CODE, 8, "the action code of a perfect route transition")


func _tables() -> Array:
	return [RAIL_ROWS, TRANSFER_ROWS, CONNECTOR_ROWS, CLEARANCE_ROWS]


## The first (x) and the last (y) tick of a jump from the ground, counted from 1 at the take-off,
## at whose end the racer is not rising and has passed the height band of a rail `rail_height`
## metres up (the rule of `RailField.entry`), by the air step of the movement; (0, 0) if none.
func _band_ticks(params: MovementParams, rail_height: float, tolerance: float) -> Vector2i:
	var height: float = 0.0
	var vertical: float = params.jump_speed
	var first: int = 0
	var last: int = 0
	for tick: int in range(1, 100000):
		var start: float = height
		height += vertical * params.tick_seconds - params.gravity_height_step
		vertical -= params.gravity_speed_step
		if (vertical <= 0.0 and start >= rail_height - tolerance
				and height <= rail_height + tolerance):
			if first == 0:
				first = tick
			last = tick
		if vertical <= 0.0 and height <= MovementIntegrator.LANDING_TOLERANCE:
			break
	return Vector2i(first, last)


## Every export of the group of the plan values has a row, every row names an export of that
## group, and the authored fields are exactly the exports outside it.
func _check_groups(resource: Resource, rows: Array[Dictionary], authored: PackedStringArray,
		what: String) -> void:
	var groups: Dictionary[String, String] = DefaultTable.exported_properties(resource)
	var with_row: Dictionary[String, bool] = {}
	for row: Dictionary in rows:
		var property: String = row["property"]
		with_row[property] = true
		check(groups.has(property), "%s exports %s" % [what, property])
		check_eq(groups.get(property, ""), PLAN_GROUP, "the export group of %s.%s"
				% [what, property])
	var outside: PackedStringArray = PackedStringArray()
	for property: String in groups:
		if groups[property] == PLAN_GROUP:
			check(with_row.has(property), "the plan value %s.%s has a row" % [what, property])
		else:
			check_eq(groups[property], "", "%s.%s is in no other export group" % [what, property])
			outside.append(property)
	check_eq(outside, authored, "the authored fields of %s" % what)
