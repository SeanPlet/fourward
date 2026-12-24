extends "res://tests/harness/suite.gd"
## The starting values of `SimulationConfig`, each compared with the decision that gives it
## (docs/TECHNICAL_PLAN.md TD-002, TD-007 and TD-041). The script default and the value of the
## data file resources/movement/simulation_config.tres are both compared, and every `fragment`
## must stand in its `file`. The rate of 60 ticks per second was proposed by TD-002 item 2 and is
## confirmed by measurement in TD-041 (task 01-input-latency-tick-rate, plan section 4.2); the cap
## of ticks per frame and the replay window stay proposed values of TD-002 and TD-006.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/movement/simulation_config.tres"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"

const ROWS: Array[Dictionary] = [
	{"property": "ticks_per_second", "value": 60, "file": PLAN,
		"clause": "TD-041 item 1 (confirms TD-002 item 2)",
		"fragment": "**Confirmed rate: 60 ticks per second**", "group": ""},
	{"property": "max_ticks_per_frame", "value": 4, "file": PLAN, "clause": "TD-002 item 3",
		"fragment": "The number of ticks run in one frame is capped (proposed 4)", "group": ""},
	{"property": "max_replay_ticks", "value": 30, "file": PLAN,
		"clause": "TD-002 (tick settings); the number stands in TD-006 item 1",
		"fragment": "(bounded replay window, proposed 30 ticks)", "group": ""},
]


func test_the_table_is_well_formed() -> void:
	check_eq(DefaultTable.table_problems(ROWS), PackedStringArray(), "problems of the table")
	check_eq(ROWS.size(), 3, "rows")


func test_every_script_default_is_the_cited_value() -> void:
	check_eq(DefaultTable.value_problems(SimulationConfig.new(), ROWS), PackedStringArray(),
			"defaults of the script that differ from the table")


func test_the_data_file_holds_the_cited_values() -> void:
	var data: SimulationConfig = load(DATA_PATH) as SimulationConfig
	if not check_not_null(data, "%s is a SimulationConfig" % DATA_PATH):
		return
	check_eq(DefaultTable.value_problems(data, ROWS), PackedStringArray(),
			"values of the data file that differ from the table")
	check_eq(DefaultTable.explicit_value_problems(DATA_PATH, ROWS), PackedStringArray(),
			"values that the data file does not write")


func test_every_exported_value_has_a_row() -> void:
	check_eq(DefaultTable.coverage_problems(SimulationConfig.new(), ROWS), PackedStringArray(),
			"exported properties and rows that do not match")


func test_every_cited_fragment_stands_in_its_source() -> void:
	check_eq(DefaultTable.citation_problems(ROWS), PackedStringArray(),
			"citations that were not found")


func test_the_values_can_run_a_simulation() -> void:
	check_eq(SimulationConfig.new().problems(), PackedStringArray(), "problems of the defaults")
	var data: SimulationConfig = load(DATA_PATH) as SimulationConfig
	if check_not_null(data, "the data file loads"):
		check_eq(data.problems(), PackedStringArray(), "problems of the data file")


func test_the_helper_reports_what_it_is_there_to_find() -> void:
	# The table helper is trusted by both data suites, so its failure paths are shown here.
	var wrong_value: Array[Dictionary] = [ROWS[0].duplicate(), ROWS[1].duplicate()]
	wrong_value[0]["value"] = 61
	check_eq(DefaultTable.value_problems(SimulationConfig.new(), wrong_value).size(), 1,
			"a value that differs from the default")
	var wrong_type: Array[Dictionary] = [ROWS[0].duplicate()]
	wrong_type[0]["value"] = 60.0
	check_eq(DefaultTable.value_problems(SimulationConfig.new(), wrong_type).size(), 1,
			"a value of another type")
	check_eq(DefaultTable.coverage_problems(SimulationConfig.new(), wrong_value).size(), 1,
			"an exported property without a row")
	var unknown: Array[Dictionary] = [ROWS[0].duplicate(), ROWS[1].duplicate(),
			ROWS[2].duplicate(), ROWS[2].duplicate()]
	unknown[3]["property"] = "no_such_property"
	check_eq(DefaultTable.coverage_problems(SimulationConfig.new(), unknown).size(), 1,
			"a row without an exported property")
	check_eq(DefaultTable.table_problems([ROWS[0], ROWS[0]]).size(), 1, "a property with two rows")
	check_eq(DefaultTable.table_problems([{"property": "x"}]).size(), 5, "a row with one key")
	var stale: Array[Dictionary] = [ROWS[0].duplicate()]
	stale[0]["fragment"] = "**Proposed rate: 61 ticks per second**"
	check_eq(DefaultTable.citation_problems(stale).size(), 1, "a fragment that is not there")
	stale[0]["file"] = "res://docs/NO_SUCH_DOCUMENT.md"
	check_eq(DefaultTable.citation_problems(stale).size(), 1, "a file that is not there")
	var wrong_group: Array[Dictionary] = [ROWS[0].duplicate(), ROWS[1].duplicate(),
			ROWS[2].duplicate()]
	wrong_group[0]["group"] = "Pack values"
	check_eq(DefaultTable.coverage_problems(SimulationConfig.new(), wrong_group).size(), 1,
			"a row that names another export group")
	check_eq(DefaultTable.explicit_value_problems("res://project.godot", ROWS).size(), 3,
			"a file that sets none of the values")
	check_eq(DefaultTable.single_spaced("a  b\r\n\tc"), "a b c", "white space becomes one space")
