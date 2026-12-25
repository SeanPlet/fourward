extends "res://tests/harness/suite.gd"
## The starting values of `FlowConfig`, each compared with the document that gives it
## (docs/TECHNICAL_PLAN.md TD-007; docs/plans/PHASE_02.md section 4.4). The script default and
## the value of the data file resources/flow/flow_config.tres are both compared, and every
## `fragment` must stand in its `file`, so a citation cannot go stale unnoticed.
##
## Pack values come from 01 "FLOW economy" and "Boost and Overdrive" and are not changed without
## the owner. The plan value is a bound that the simulation needs and the pack does not give; it
## is recorded in TD-044 and may be tuned by a later task, which then changes this table and that
## entry together.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/flow/flow_config.tres"
const PACK_01: String = "res://Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const ECONOMY: String = "01 \"FLOW economy\""
const BOOST: String = "01 \"Boost and Overdrive\""
const PERFECT: String = "01 \"Perfect actions\""
const PACK_GROUP: String = "Pack values"
const PLAN_GROUP: String = "not pack values"
## Where each combo tier starts: x1 at 0 prior events, x2 at 3, x3 at 6, x4 at 9, x5 at 12.
const TIER_STARTS: PackedInt32Array = [0, 3, 6, 9, 12]

const ROWS: Array[Dictionary] = [
	{"property": "meter_max_flow", "value": 100, "file": PACK_01, "clause": ECONOMY,
		"fragment": "One race-local meter, 0–100.", "group": PACK_GROUP},
	{"property": "combo_tier_starts", "value": TIER_STARTS, "file": PACK_01, "clause": ECONOMY,
		"fragment": "x1 for 0–2 prior events, x2 at 3–5, x3 at 6–8, x4 at 9–11, x5 at 12+",
		"group": PACK_GROUP},
	{"property": "combo_multiplier_cap", "value": 5, "file": PACK_01, "clause": ECONOMY,
		"fragment": "cap at x5. Test x2 or x3 cap as safer fallback.", "group": PACK_GROUP},
	{"property": "combo_grace_seconds", "value": 5.0, "file": PACK_01, "clause": ECONOMY,
		"fragment": "Combo grace initially 5 s of race simulation time", "group": PACK_GROUP},
	{"property": "group_cap_flow", "value": 40, "file": PACK_01, "clause": ECONOMY,
		"fragment": "Per-hazard total FLOW after multiplier capped at 40, configurable.",
		"group": PACK_GROUP},
	{"property": "launch_group_base_cap_flow", "value": 25, "file": PACK_01, "clause": ECONOMY,
		"fragment": "cap shared launch/landing group base gain at 25", "group": PACK_GROUP},
	{"property": "boost_threshold_flow", "value": 40, "file": PACK_01, "clause": BOOST,
		"fragment": "Normal boost: 40–99 FLOW, spend 40, +20% speed for 1.5 s.",
		"group": PACK_GROUP},
	{"property": "boost_spend_flow", "value": 40, "file": PACK_01, "clause": BOOST,
		"fragment": "Normal boost: 40–99 FLOW, spend 40, +20% speed for 1.5 s.",
		"group": PACK_GROUP},
	{"property": "boost_multiplier", "value": 1.2, "file": PACK_01, "clause": BOOST,
		"fragment": "Normal boost: 40–99 FLOW, spend 40, +20% speed for 1.5 s.",
		"group": PACK_GROUP},
	{"property": "boost_seconds", "value": 1.5, "file": PACK_01, "clause": BOOST,
		"fragment": "Normal boost: 40–99 FLOW, spend 40, +20% speed for 1.5 s.",
		"group": PACK_GROUP},
	{"property": "overdrive_threshold_flow", "value": 100, "file": PACK_01, "clause": BOOST,
		"fragment": "Full 100: activate Overdrive, spend all 100, +25% for 1.8 s, reset combo",
		"group": PACK_GROUP},
	{"property": "overdrive_spend_flow", "value": 100, "file": PACK_01, "clause": BOOST,
		"fragment": "Full 100: activate Overdrive, spend all 100, +25% for 1.8 s, reset combo",
		"group": PACK_GROUP},
	{"property": "overdrive_multiplier", "value": 1.25, "file": PACK_01, "clause": BOOST,
		"fragment": "Full 100: activate Overdrive, spend all 100, +25% for 1.8 s, reset combo",
		"group": PACK_GROUP},
	{"property": "overdrive_seconds", "value": 1.8, "file": PACK_01, "clause": BOOST,
		"fragment": "Full 100: activate Overdrive, spend all 100, +25% for 1.8 s, reset combo",
		"group": PACK_GROUP},
	{"property": "boost_cooldown_seconds", "value": 0.5, "file": PACK_01, "clause": BOOST,
		"fragment": "Initial common post-boost cooldown 0.5 s.", "group": PACK_GROUP},
	{"property": "crash_deduction_percent", "value": 50, "file": PACK_01, "clause": ECONOMY,
		"fragment": "A crash resets combo and removes 50% current FLOW", "group": PACK_GROUP},
	{"property": "token_flow", "value": 2, "file": PACK_01, "clause": ECONOMY,
		"fragment": "Tokens grant +2 FLOW each (configurable)", "group": PACK_GROUP},
	{"property": "perfect_dodge_flow", "value": 15, "file": PACK_01, "clause": PERFECT,
		"fragment": ("| Perfect dodge | Start a valid lane change within a 0.20 s window before "
				+ "the last safe initiation; clear the obstacle fully. | 15 |"),
		"group": PACK_GROUP},
	{"property": "perfect_slide_flow", "value": 15, "file": PACK_01, "clause": PERFECT,
		"fragment": ("| Perfect slide | Initiate slide in a 0.20 s window before latest safe "
				+ "onset; remain low until clear. | 15 |"),
		"group": PACK_GROUP},
	{"property": "perfect_window_seconds", "value": 0.2, "file": PACK_01, "clause": PERFECT,
		"fragment": ("Start a valid lane change within a 0.20 s window before the last safe "
				+ "initiation"),
		"group": PACK_GROUP},
	{"property": "skill_log_capacity", "value": 512, "file": PLAN, "clause": "TD-044",
		"fragment": "| `skill_log_capacity` | 512 |", "group": PLAN_GROUP},
]


func test_the_table_is_well_formed() -> void:
	check_eq(DefaultTable.table_problems(ROWS), PackedStringArray(), "problems of the table")
	check_eq(ROWS.size(), 21, "rows")


func test_every_script_default_is_the_cited_value() -> void:
	check_eq(DefaultTable.value_problems(FlowConfig.new(), ROWS), PackedStringArray(),
			"defaults of the script that differ from the table")


func test_the_data_file_holds_the_cited_values() -> void:
	var data: FlowConfig = load(DATA_PATH) as FlowConfig
	if not check_not_null(data, "%s is a FlowConfig" % DATA_PATH):
		return
	check_eq(DefaultTable.value_problems(data, ROWS), PackedStringArray(),
			"values of the data file that differ from the table")
	check_eq(DefaultTable.explicit_value_problems(DATA_PATH, ROWS), PackedStringArray(),
			"values that the data file does not write")


func test_every_exported_value_has_a_row_in_its_group() -> void:
	check_eq(DefaultTable.coverage_problems(FlowConfig.new(), ROWS), PackedStringArray(),
			"exported properties and rows that do not match")


func test_every_cited_fragment_stands_in_its_source() -> void:
	check_eq(DefaultTable.citation_problems(ROWS), PackedStringArray(),
			"citations that were not found")


func test_the_pack_values_are_the_twenty_of_01() -> void:
	var pack_rows: PackedStringArray = PackedStringArray()
	for row: Dictionary in ROWS:
		if row["group"] == PACK_GROUP:
			pack_rows.append(row["property"])
			check_eq(row["file"], PACK_01, "%s cites 01" % row["property"])
		else:
			check_eq(row["file"], PLAN, "%s, a plan value, cites the technical plan"
					% row["property"])
	check_eq(pack_rows.size(), 20, "pack values: %s" % ", ".join(pack_rows))


func test_the_values_can_run_a_race_and_the_cap_falls_back_to_x3_and_x2() -> void:
	check_eq(FlowConfig.new().problems(), PackedStringArray(), "problems of the defaults")
	var data: FlowConfig = load(DATA_PATH) as FlowConfig
	if check_not_null(data, "the data file loads"):
		check_eq(data.problems(), PackedStringArray(), "problems of the data file")
	# 01: "Test x2 or x3 cap as safer fallback": both are valid data.
	for cap: int in [3, 2]:
		var fallback: FlowConfig = FlowConfig.new()
		fallback.combo_multiplier_cap = cap
		check_eq(fallback.problems(), PackedStringArray(), "a cap of x%d" % cap)


func test_values_that_cannot_run_a_race_are_reported() -> void:
	var cases: Dictionary[String, String] = {
		"meter_max_flow": "meter_max_flow must be at least 1",
		"combo_tier_starts": "combo_tier_starts must start with 0",
		"combo_multiplier_cap": "combo_multiplier_cap must be 1 to the number of tiers",
		"combo_grace_seconds": "combo_grace_seconds must be positive",
		"boost_threshold_flow": "boost_threshold_flow must be 1 to meter_max_flow",
		"overdrive_threshold_flow": "overdrive_threshold_flow must be above",
		"crash_deduction_percent": "crash_deduction_percent must be 0 to 100",
		"skill_log_capacity": "skill_log_capacity must be 1 to",
		"boost_seconds": "boost_seconds must be a finite number",
		"perfect_dodge_flow": "perfect_dodge_flow and perfect_slide_flow must not be negative",
		"perfect_window_seconds": "perfect_window_seconds must be positive",
	}
	for property: String in cases:
		var config: FlowConfig = FlowConfig.new()
		match property:
			"meter_max_flow":
				config.meter_max_flow = 0
			"combo_tier_starts":
				config.combo_tier_starts = PackedInt32Array([1, 3])
			"combo_multiplier_cap":
				config.combo_multiplier_cap = 6
			"combo_grace_seconds":
				config.combo_grace_seconds = 0.0
			"boost_threshold_flow":
				config.boost_threshold_flow = 101
			"overdrive_threshold_flow":
				config.overdrive_threshold_flow = 40
			"crash_deduction_percent":
				config.crash_deduction_percent = 101
			"skill_log_capacity":
				config.skill_log_capacity = 0
			"boost_seconds":
				config.boost_seconds = NAN
			"perfect_dodge_flow":
				config.perfect_dodge_flow = -1
			"perfect_window_seconds":
				config.perfect_window_seconds = 0.0
		check_contains("; ".join(config.problems()), cases[property], "%s is checked" % property)


func test_the_economy_converts_the_durations_once_for_each_rate() -> void:
	for rate: int in [60, 120]:
		var simulation: SimulationConfig = SimulationConfig.new()
		simulation.ticks_per_second = rate
		var economy: FlowEconomy = FlowEconomy.new(FlowConfig.new(), simulation, 1)
		check_eq(economy.grace_ticks(), simulation.seconds_to_ticks(5.0), "grace at %d" % rate)
		check_eq(economy.boost_ticks(), simulation.seconds_to_ticks(1.5), "boost at %d" % rate)
		check_eq(economy.overdrive_ticks(), simulation.seconds_to_ticks(1.8),
				"Overdrive at %d" % rate)
		check_eq(economy.cooldown_ticks(), simulation.seconds_to_ticks(0.5),
				"cooldown at %d" % rate)
		check_eq(economy.grace_ticks(), 5 * rate, "5 s is %d ticks at %d" % [5 * rate, rate])
