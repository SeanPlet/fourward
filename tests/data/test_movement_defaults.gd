extends "res://tests/harness/suite.gd"
## The starting values of `MovementConfig`, each compared with the document that gives it
## (docs/TECHNICAL_PLAN.md TD-007). The script default and the value of the data file
## resources/movement/movement_config.tres are both compared, and every `fragment` must stand
## in its `file`, so a citation cannot go stale unnoticed.
##
## Pack values come from the approved design pack and are not changed without the owner. Plan
## values are tunables that the integrator needs and the pack does not give; they are recorded
## in TD-028 and TD-031 and may be tuned by a later task, which then changes this table and
## that entry together.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/movement/movement_config.tres"
const PACK_01: String = "res://Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md"
const PACK_MASTER: String = "res://Fourward_Development_Pack_V5_3/MASTER_PROMPT.md"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const BASELINE: String = "01 \"Baseline movement\""
const PACK_GROUP: String = "Pack values"
const PLAN_GROUP: String = "not pack values"

const ROWS: Array[Dictionary] = [
	{"property": "base_speed_mps", "value": 12.0, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Base forward speed | 12 m/s |", "group": PACK_GROUP},
	{"property": "speed_cap_mps", "value": 18.0, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Global supported speed cap | 18 m/s |", "group": PACK_GROUP},
	{"property": "lane_width_m", "value": 2.2, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Lane width | 2.2 m |", "group": PACK_GROUP},
	{"property": "lane_change_seconds", "value": 0.16, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Lane change | 0.16 s |", "group": PACK_GROUP},
	{"property": "jump_apex_m", "value": 1.5, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Normal jump apex | 1.5 m |", "group": PACK_GROUP},
	{"property": "slide_seconds", "value": 0.7, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Slide duration | 0.7 s |", "group": PACK_GROUP},
	{"property": "jump_buffer_seconds", "value": 0.10, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Jump buffer / coyote time | 0.10 / 0.08 s |", "group": PACK_GROUP},
	{"property": "coyote_seconds", "value": 0.08, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Jump buffer / coyote time | 0.10 / 0.08 s |", "group": PACK_GROUP},
	{"property": "lane_count", "value": 5, "file": PACK_MASTER, "clause": "MASTER section 6",
		"fragment": "Five lanes as default", "group": PACK_GROUP},
	{"property": "minor_recovery_seconds", "value": 0.35, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Minor recovery | 0.35 s |", "group": PACK_GROUP},
	{"property": "major_recovery_seconds", "value": 1.2, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Major recovery | 1.2 s |", "group": PACK_GROUP},
	{"property": "fall_recovery_seconds", "value": 1.5, "file": PACK_01, "clause": BASELINE,
		"fragment": "| Fall recovery | 1.5 s |", "group": PACK_GROUP},
	{"property": "recovery_protection_seconds", "value": 0.75, "file": PACK_01,
		"clause": BASELINE, "fragment": "| Recovery protection | 0.75 s, until safe if needed |",
		"group": PACK_GROUP},
	{"property": "max_queued_lane_shifts", "value": 1, "file": PLAN, "clause": "TD-028",
		"fragment": "| `max_queued_lane_shifts` | 1 |", "group": PLAN_GROUP},
	{"property": "jump_air_seconds", "value": 0.6, "file": PLAN, "clause": "TD-028",
		"fragment": "| `jump_air_seconds` | 0.6 s |", "group": PLAN_GROUP},
	{"property": "acceleration_ease_rate", "value": 4.0, "file": PLAN, "clause": "TD-028",
		"fragment": "| `acceleration_ease_rate` | 4.0 per second |", "group": PLAN_GROUP},
	{"property": "min_acceleration_mps2", "value": 3.0, "file": PLAN, "clause": "TD-028",
		"fragment": "| `min_acceleration_mps2` | 3.0 m/s² |", "group": PLAN_GROUP},
	{"property": "slide_buffer_seconds", "value": 0.10, "file": PLAN, "clause": "TD-028",
		"fragment": "| `slide_buffer_seconds` | 0.10 s |", "group": PLAN_GROUP},
	{"property": "racer_width_m", "value": 0.6, "file": PLAN, "clause": "TD-028",
		"fragment": "| `racer_width_m` | 0.6 m |", "group": PLAN_GROUP},
	{"property": "racer_length_m", "value": 0.6, "file": PLAN, "clause": "TD-028",
		"fragment": "| `racer_length_m` | 0.6 m |", "group": PLAN_GROUP},
	{"property": "standing_height_m", "value": 1.8, "file": PLAN, "clause": "TD-028",
		"fragment": "| `standing_height_m` | 1.8 m |", "group": PLAN_GROUP},
	{"property": "sliding_height_m", "value": 0.7, "file": PLAN, "clause": "TD-028",
		"fragment": "| `sliding_height_m` | 0.7 m |", "group": PLAN_GROUP},
	{"property": "minor_hit_speed_factor", "value": 0.5, "file": PLAN, "clause": "TD-031",
		"fragment": "| `minor_hit_speed_factor` | 0.5 |", "group": PLAN_GROUP},
]


func test_the_table_is_well_formed() -> void:
	check_eq(DefaultTable.table_problems(ROWS), PackedStringArray(), "problems of the table")
	check_eq(ROWS.size(), 23, "rows")


func test_every_script_default_is_the_cited_value() -> void:
	check_eq(DefaultTable.value_problems(MovementConfig.new(), ROWS), PackedStringArray(),
			"defaults of the script that differ from the table")


func test_the_data_file_holds_the_cited_values() -> void:
	var data: MovementConfig = load(DATA_PATH) as MovementConfig
	if not check_not_null(data, "%s is a MovementConfig" % DATA_PATH):
		return
	check_eq(DefaultTable.value_problems(data, ROWS), PackedStringArray(),
			"values of the data file that differ from the table")
	check_eq(DefaultTable.explicit_value_problems(DATA_PATH, ROWS), PackedStringArray(),
			"values that the data file does not write")


func test_every_exported_value_has_a_row_in_its_group() -> void:
	check_eq(DefaultTable.coverage_problems(MovementConfig.new(), ROWS), PackedStringArray(),
			"exported properties and rows that do not match")


func test_every_cited_fragment_stands_in_its_source() -> void:
	check_eq(DefaultTable.citation_problems(ROWS), PackedStringArray(),
			"citations that were not found")


func test_the_pack_values_are_the_twelve_of_the_baseline_table_and_the_lane_count() -> void:
	var pack_rows: PackedStringArray = PackedStringArray()
	for row: Dictionary in ROWS:
		if row["group"] == PACK_GROUP:
			pack_rows.append(row["property"])
			check(str(row["file"]).begins_with("res://Fourward_Development_Pack_V5_3/"),
					"%s cites the design pack" % row["property"])
		else:
			check_eq(row["file"], PLAN, "%s, a plan value, cites the technical plan"
					% row["property"])
	check_eq(pack_rows, PackedStringArray(["base_speed_mps", "speed_cap_mps", "lane_width_m",
			"lane_change_seconds", "jump_apex_m", "slide_seconds", "jump_buffer_seconds",
			"coyote_seconds", "lane_count", "minor_recovery_seconds", "major_recovery_seconds",
			"fall_recovery_seconds", "recovery_protection_seconds"]), "pack values")


func test_the_values_can_run_a_race() -> void:
	check_eq(MovementConfig.new().problems(), PackedStringArray(), "problems of the defaults")
	var data: MovementConfig = load(DATA_PATH) as MovementConfig
	if check_not_null(data, "the data file loads"):
		check_eq(data.problems(), PackedStringArray(), "problems of the data file")
