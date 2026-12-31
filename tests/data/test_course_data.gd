extends "res://tests/harness/suite.gd"
## The values of the greybox course resources/maps/greybox_course.tres, each compared with the
## document that gives it (docs/TECHNICAL_PLAN.md TD-007 and TD-033). The lanes and the hard
## limit of the race time are pack values; the lengths, the gates, the start lanes and the
## countdown are plan values of TD-033, and every `fragment` must stand in its `file`, so the
## data and its documents cannot drift apart unnoticed.
##
## The rows of hazards and the anchors are lists and have no row of their own: the suite
## writes them out as the two lines that TD-033 holds. Their structure, and that every hazard
## leaves a safe option, is checked by tests/race/test_race_course.gd and
## tests/race/test_course_safe_options.gd.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/maps/greybox_course.tres"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const PACK_01: String = "res://Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md"
const PACK_04: String = "res://Fourward_Development_Pack_V5_3/04_MULTIPLAYER_AND_MATCH_FLOW.md"
const PACK_MASTER: String = "res://Fourward_Development_Pack_V5_3/MASTER_PROMPT.md"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
## The proposed rate and the recorded alternative (docs/TECHNICAL_PLAN.md TD-002 item 7).
const RATES: PackedInt32Array = [60, 120]
## Seconds times the tick rate may miss a whole number by a rounding error, in ticks.
const WHOLE_TICK_TOLERANCE: float = 0.000000001

## The rows of the single values. `rows()` adds the two rows whose value is a list.
const SINGLE_ROWS: Array[Dictionary] = [
	{"property": "course_id", "value": &"greybox_01", "file": PLAN, "clause": "TD-033",
		"fragment": "| `course_id` | `greybox_01` |", "group": ""},
	{"property": "lane_count", "value": 5, "file": PACK_MASTER, "clause": "MASTER section 6",
		"fragment": "Five lanes as default", "group": ""},
	{"property": "lane_width_m", "value": 2.2, "file": PACK_01,
		"clause": "01 \"Baseline movement\"", "fragment": "| Lane width | 2.2 m |", "group": ""},
	{"property": "route_length_m", "value": 760.0, "file": PLAN, "clause": "TD-033",
		"fragment": "| `route_length_m` | 760.0 m |", "group": ""},
	{"property": "finish_s", "value": 720.0, "file": PLAN, "clause": "TD-033",
		"fragment": "| `finish_s` | 720.0 m |", "group": ""},
	{"property": "countdown_seconds", "value": 3.0, "file": PLAN, "clause": "TD-033",
		"fragment": "| `countdown_seconds` | 3.0 s |", "group": ""},
	{"property": "time_limit_seconds", "value": 110.0, "file": PACK_04,
		"clause": "04 \"State machine\"", "fragment": "hard limit (e.g. 110 seconds)",
		"group": ""},
]
## The rows whose value is also the default of the script.
const DEFAULT_PROPERTIES: PackedStringArray = [
	"lane_count", "lane_width_m", "countdown_seconds", "time_limit_seconds",
]
## The exported lists of the layout, which have no row: the hazards in rows, the anchors, and
## the skill opportunities (checked by tests/flow/test_skill_opportunities.gd). The knots of the
## centreline are empty here: this course is straight (tests/race/test_race_course.gd).
const LAYOUT_PROPERTIES: PackedStringArray = [
	"shape_keys", "shapes", "row_s", "row_cells", "anchors", "opportunity_set",
	"routes", "connectors", "elevation_s", "elevation_m", "rails", "rail_transfers",
	"centerline_s", "centerline_heading_deg",
]
## The kinds of hazard in the order of the line of TD-033: the file of each shape, and its name
## for one proxy and for several. (Three lists: a constant list of packed arrays written as
## nested literals came out with empty texts on the pinned engine.)
const KIND_FILES: PackedStringArray = [
	"low_barricade.tres", "overhead_sign.tres", "full_blocker.tres", "gap.tres",
	"scheduled_blocker.tres",
]
const KIND_SINGULAR: PackedStringArray = [
	"low barricade", "overhead sign", "full blocker", "gap", "scheduled blocker",
]
const KIND_PLURAL: PackedStringArray = [
	"low barricades", "overhead signs", "full blockers", "gaps", "scheduled blockers",
]


func test_the_table_is_well_formed() -> void:
	check_eq(DefaultTable.table_problems(rows()), PackedStringArray(), "problems of the table")
	check_eq(rows().size(), 9, "rows")


func test_the_data_file_holds_the_cited_values() -> void:
	var course: RaceCourse = load_data()
	if not check_not_null(course, "%s is a RaceCourse" % DATA_PATH):
		return
	check_eq(DefaultTable.value_problems(course, rows()), PackedStringArray(),
			"values of the data file that differ from the table")
	check_eq(DefaultTable.explicit_value_problems(DATA_PATH, rows()), PackedStringArray(),
			"values that the data file does not write")
	check_eq(course.problems(), PackedStringArray(), "problems of the course")
	# The table finds a value that differs: a list, and a single value.
	var changed: RaceCourse = course.duplicate() as RaceCourse
	changed.checkpoints = PackedFloat64Array([190.0, 370.0, 551.0])
	changed.finish_s = 721.0
	check_eq(DefaultTable.value_problems(changed, rows()).size(), 2,
			"a changed checkpoint and a changed finish gate")


func test_every_cited_fragment_stands_in_its_source() -> void:
	check_eq(DefaultTable.citation_problems(rows()), PackedStringArray(),
			"citations that were not found")


func test_the_script_defaults_of_the_lanes_and_durations_are_the_cited_values() -> void:
	var defaults: Array[Dictionary] = []
	for row: Dictionary in rows():
		if DEFAULT_PROPERTIES.has(str(row["property"])):
			defaults.append(row)
	check_eq(defaults.size(), DEFAULT_PROPERTIES.size(), "rows with a default of the script")
	check_eq(DefaultTable.value_problems(RaceCourse.new(), defaults), PackedStringArray(),
			"defaults of the script that differ from the table")


func test_every_exported_value_has_a_row_or_is_a_list_of_the_layout() -> void:
	var course: RaceCourse = load_data()
	if not check_not_null(course, "%s is a RaceCourse" % DATA_PATH):
		return
	var expected: PackedStringArray = LAYOUT_PROPERTIES.duplicate()
	for row: Dictionary in rows():
		expected.append(str(row["property"]))
	expected.sort()
	var exported: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = FileAccess.get_file_as_string(DATA_PATH).split("\n")
	for property: String in DefaultTable.exported_properties(course):
		exported.append(property)
		# A data file that left a value out would take it from the script default.
		var written: bool = false
		for line: String in lines:
			if line.begins_with("%s = " % property):
				written = true
				break
		check(written, "%s writes %s" % [DATA_PATH, property])
	exported.sort()
	check_eq(exported, expected, "the exported properties are the rows and the layout lists")


func test_the_lanes_are_those_of_the_movement_tunables() -> void:
	# A race refuses a course whose lanes differ from the tunables of the movement, and the
	# width of both comes from the same line of 01.
	var course: RaceCourse = load_data()
	var movement: MovementConfig = load(MOVEMENT_CONFIG_PATH) as MovementConfig
	if not check(course != null and movement != null, "the course and the tunables load"):
		return
	check_eq(course.lane_width_m, movement.lane_width_m, "lane width of the tunables")
	check_eq(course.lane_count, movement.lane_count, "lanes of the tunables")
	check_eq(course.lane_width_m, 2.2, "lane width of 01 in metres")


func test_the_durations_are_whole_ticks_at_both_rates() -> void:
	var course: RaceCourse = load_data()
	if not check_not_null(course, "%s is a RaceCourse" % DATA_PATH):
		return
	var durations: Dictionary[String, float] = {
		"countdown_seconds": course.countdown_seconds,
		"time_limit_seconds": course.time_limit_seconds,
	}
	for rate: int in RATES:
		var simulation: SimulationConfig = (load(SIMULATION_CONFIG_PATH)
				as SimulationConfig).duplicate() as SimulationConfig
		simulation.ticks_per_second = rate
		for value_name: String in durations:
			var ticks: int = simulation.seconds_to_ticks(durations[value_name])
			check(ticks >= 1, "%s is %d ticks at %d ticks per second" % [value_name, ticks, rate])
			check_near(durations[value_name] * float(rate), float(ticks), WHOLE_TICK_TOLERANCE,
					"%s is a whole number of ticks at %d ticks per second" % [value_name, rate])


func test_the_layout_lines_stand_in_the_technical_plan() -> void:
	var course: RaceCourse = load_data()
	if not check_not_null(course, "%s is a RaceCourse" % DATA_PATH):
		return
	var plan: String = DefaultTable.single_spaced(FileAccess.get_file_as_string(PLAN))
	check(not plan.is_empty(), "%s is read" % PLAN)
	for line: String in PackedStringArray([anchor_line(course), hazard_line(course)]):
		check(plan.contains(line), "'%s' stands in %s" % [line, PLAN])


func test_the_layout_lines_are_written_from_the_data() -> void:
	# The two lines follow the data: a changed copy gives another line.
	var course: RaceCourse = load_data()
	if not check_not_null(course, "%s is a RaceCourse" % DATA_PATH):
		return
	check_eq(anchor_line(course),
			"| `anchors` | 195.0, 290.0, 375.0 and 555.0 m, each in lane 2 |",
			"line of the anchors")
	check_eq(hazard_line(course), "| `row_s`, `row_cells` | 32 rows with 70 proxies: "
			+ "24 low barricades, 22 overhead signs, 22 full blockers, 1 gap and "
			+ "1 scheduled blocker |", "line of the hazards")
	var changed: RaceCourse = course.duplicate() as RaceCourse
	changed.anchors = [RecoveryAnchor.create(0, 195.0, 2), RecoveryAnchor.create(0, 290.0, 1)]
	changed.row_s = PackedFloat64Array([40.0, 60.0])
	changed.row_cells = PackedStringArray(["..L..", "BG.GB"])
	check_eq(anchor_line(changed), "| `anchors` | 195.0 m in lane 2 and 290.0 m in lane 1 |",
			"line of anchors in two lanes")
	check_eq(hazard_line(changed), "| `row_s`, `row_cells` | 2 rows with 5 proxies: "
			+ "1 low barricade, 0 overhead signs, 2 full blockers, 2 gaps and "
			+ "0 scheduled blockers |", "line of two rows")


func load_data() -> RaceCourse:
	return load(DATA_PATH) as RaceCourse


## The table of the suite: the single values and the two lists (a packed array is no constant).
func rows() -> Array[Dictionary]:
	var all: Array[Dictionary] = SINGLE_ROWS.duplicate()
	all.append({"property": "checkpoints", "value": PackedFloat64Array([190.0, 370.0, 550.0]),
			"file": PLAN, "clause": "TD-033",
			"fragment": "| `checkpoints` | 190.0, 370.0 and 550.0 m |", "group": ""})
	all.append({"property": "start_lanes", "value": PackedInt32Array([2, 1, 3, 0]),
			"file": PLAN, "clause": "TD-033", "fragment": "| `start_lanes` | 2, 1, 3 and 0 |",
			"group": ""})
	return all


## "a", "a and b", "a, b and c".
func listed(parts: PackedStringArray) -> String:
	if parts.size() <= 1:
		return "".join(parts)
	return "%s and %s" % [", ".join(parts.slice(0, parts.size() - 1)), parts[parts.size() - 1]]


## The line of TD-033 for the recovery anchors: where they lie, and in which lane.
func anchor_line(course: RaceCourse) -> String:
	var places: PackedStringArray = PackedStringArray()
	var with_lane: PackedStringArray = PackedStringArray()
	var one_lane: bool = true
	for anchor: RecoveryAnchor in course.anchors:
		places.append(str(anchor.s))
		with_lane.append("%s m in lane %d" % [anchor.s, anchor.lane])
		one_lane = one_lane and anchor.lane == course.anchors[0].lane
	if one_lane and not course.anchors.is_empty():
		return "| `anchors` | %s m, each in lane %d |" % [listed(places), course.anchors[0].lane]
	return "| `anchors` | %s |" % listed(with_lane)


## The line of TD-033 for the hazards: the rows, the proxies, and the proxies of each kind.
func hazard_line(course: RaceCourse) -> String:
	var per_file: Dictionary[String, int] = {}
	var total: int = 0
	for cells: String in course.row_cells:
		for lane: int in cells.length():
			var shape_index: int = course.shape_keys.find(cells[lane])
			if shape_index < 0 or shape_index >= course.shapes.size():
				continue
			var file: String = course.shapes[shape_index].resource_path.get_file()
			per_file[file] = int(per_file.get(file, 0)) + 1
			total += 1
	var parts: PackedStringArray = PackedStringArray()
	var counted: int = 0
	for kind: int in KIND_FILES.size():
		var count: int = int(per_file.get(KIND_FILES[kind], 0))
		counted += count
		parts.append("%d %s" % [count, KIND_SINGULAR[kind] if count == 1 else KIND_PLURAL[kind]])
	if counted != total:
		# A shape that the list of kinds does not hold would be left out of the line.
		parts.append("%d proxies of another kind" % (total - counted))
	return "| `row_s`, `row_cells` | %d rows with %d proxies: %s |" % [course.row_cells.size(),
			total, listed(parts)]
