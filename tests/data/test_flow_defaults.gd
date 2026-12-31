extends "res://tests/harness/suite.gd"
## The starting values of `FlowConfig`, each compared with the document that gives it
## (docs/TECHNICAL_PLAN.md TD-007; docs/plans/PHASE_02.md section 4.4). The script default and
## the value of the data file resources/flow/flow_config.tres are both compared, and every
## `fragment` must stand in its `file`, so a citation cannot go stale unnoticed.
##
## Pack values come from 01 "FLOW economy", "Boost and Overdrive", "Perfect actions",
## "Powerstep" and "Slipstream / overtaking" and are not changed without the owner. A plan value
## is one that the simulation needs and the pack does not give; it is recorded in TD-044, TD-049
## or TD-059 and may be tuned by a later task, which then changes this table and that entry
## together.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/flow/flow_config.tres"
const PACK_01: String = "res://Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const ECONOMY: String = "01 \"FLOW economy\""
const BOOST: String = "01 \"Boost and Overdrive\""
const PERFECT: String = "01 \"Perfect actions\""
const POWERSTEP: String = "01 \"Powerstep — signature drift mechanic\""
const SLIPSTREAM: String = "01 \"Slipstream / overtaking\""
## The eligible range, the rate and the delay of a draft: one sentence of 01 gives the five.
const DRAFT_RANGE: String = ("within an initial 2–8 m forward gap and lateral tolerance of roughly "
		+ "0.8 m earns 3 FLOW/s after 0.5 s continuous draft")
const PACK_GROUP: String = "Pack values"
const PLAN_GROUP: String = "not pack values"
## Where each combo tier starts: x1 at 0 prior events, x2 at 3, x3 at 6, x4 at 9, x5 at 12.
const TIER_STARTS: PackedInt32Array = [0, 3, 6, 9, 12]
## The chain tiers of 01 "Powerstep": three rows of its table, which one fragment holds.
const TIER_TABLE: String = ("| Powerstep / blue sparks | 1 | +8% for 0.8 s | | Hyperstep / purple "
		+ "sparks | 2 | +15% for 1.2 s | | Overdrive-tier Powerstep / gold sparks | 3 | +25% for "
		+ "1.8 s |")
const TIER_MULTIPLIERS: PackedFloat64Array = [1.08, 1.15, 1.25]
const TIER_SECONDS: PackedFloat64Array = [0.8, 1.2, 1.8]
const FLOW_ONLY_CASHOUT: PackedInt32Array = [8, 24, 60]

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
	{"property": "trick_flow", "value": 10, "file": PACK_01, "clause": PERFECT,
		"fragment": ("| Aerial trick | One press during a marked ramp/drop trick window (initial "
				+ "0.30 s); credit after controlled landing. | 10 |"),
		"group": PACK_GROUP},
	{"property": "perfect_landing_flow", "value": 15, "file": PACK_01, "clause": PERFECT,
		"fragment": ("| Perfect landing | Press Space in last 0.15 s before eligible surface "
				+ "contact; land safely. | 15 |"),
		"group": PACK_GROUP},
	{"property": "trick_window_seconds", "value": 0.3, "file": PACK_01, "clause": PERFECT,
		"fragment": "One press during a marked ramp/drop trick window (initial 0.30 s)",
		"group": PACK_GROUP},
	{"property": "landing_window_seconds", "value": 0.15, "file": PACK_01, "clause": PERFECT,
		"fragment": "Press Space in last 0.15 s before eligible surface contact",
		"group": PACK_GROUP},
	{"property": "rail_grind_flow", "value": 10, "file": PACK_01, "clause": PERFECT,
		"fragment": ("| Rail grind | Enter tagged rail from valid jump/route and complete "
				+ "designated section or exit cleanly. | 10 |"),
		"group": PACK_GROUP},
	{"property": "route_transition_flow", "value": 20, "file": PACK_01, "clause": PERFECT,
		"fragment": ("| Perfect route transition | Successfully traverse authored technical "
				+ "connector with timing/clearance condition. | 20 |"),
		"group": PACK_GROUP},
	{"property": "powerstep_flow", "value": 10, "file": PACK_01, "clause": POWERSTEP,
		"fragment": "Initial charge gain: +10 FLOW per unique qualifying transition",
		"group": PACK_GROUP},
	{"property": "powerstep_chain_gap_seconds", "value": 1.8, "file": PACK_01,
		"clause": POWERSTEP, "fragment": "Chain qualified transitions within 1.8 s of each other",
		"group": PACK_GROUP},
	{"property": "powerstep_max_transitions", "value": 3, "file": PACK_01, "clause": POWERSTEP,
		"fragment": "Max three qualified transitions, no further mini-turbo increase.",
		"group": PACK_GROUP},
	{"property": "powerstep_tier_multipliers", "value": TIER_MULTIPLIERS, "file": PACK_01,
		"clause": POWERSTEP, "fragment": TIER_TABLE, "group": PACK_GROUP},
	{"property": "powerstep_tier_seconds", "value": TIER_SECONDS, "file": PACK_01,
		"clause": POWERSTEP, "fragment": TIER_TABLE, "group": PACK_GROUP},
	{"property": "powerstep_lockout_seconds", "value": 1.5, "file": PACK_01, "clause": POWERSTEP,
		"fragment": "Limit cashout to once per 1.5 s after prior mini-turbo ends",
		"group": PACK_GROUP},
	{"property": "draft_min_gap_m", "value": 2.0, "file": PACK_01, "clause": SLIPSTREAM,
		"fragment": DRAFT_RANGE, "group": PACK_GROUP},
	{"property": "draft_max_gap_m", "value": 8.0, "file": PACK_01, "clause": SLIPSTREAM,
		"fragment": DRAFT_RANGE, "group": PACK_GROUP},
	{"property": "draft_lateral_tolerance_m", "value": 0.8, "file": PACK_01, "clause": SLIPSTREAM,
		"fragment": DRAFT_RANGE, "group": PACK_GROUP},
	{"property": "draft_flow_per_second", "value": 3, "file": PACK_01, "clause": SLIPSTREAM,
		"fragment": DRAFT_RANGE, "group": PACK_GROUP},
	{"property": "draft_delay_seconds", "value": 0.5, "file": PACK_01, "clause": SLIPSTREAM,
		"fragment": DRAFT_RANGE, "group": PACK_GROUP},
	{"property": "draft_encounter_cap_flow", "value": 12, "file": PACK_01, "clause": SLIPSTREAM,
		"fragment": "Cap draft accrual to 12 FLOW per continuous encounter", "group": PACK_GROUP},
	{"property": "draft_renewal_seconds", "value": 2.0, "file": PACK_01, "clause": SLIPSTREAM,
		"fragment": ("require meaningful separation before renewal "
				+ "(e.g. 2 s outside eligible range)"),
		"group": PACK_GROUP},
	{"property": "skill_log_capacity", "value": 512, "file": PLAN, "clause": "TD-044",
		"fragment": "| `skill_log_capacity` | 512 |", "group": PLAN_GROUP},
	{"property": "powerstep_challenge_window_seconds", "value": 0.4, "file": PLAN,
		"clause": "TD-049", "fragment": "| `powerstep_challenge_window_seconds` | 0.4 |",
		"group": PLAN_GROUP},
	{"property": "powerstep_commitment_factor", "value": 0.97, "file": PLAN, "clause": "TD-049",
		"fragment": "| `powerstep_commitment_factor` | 0.97 |", "group": PLAN_GROUP},
	{"property": "powerstep_commitment_seconds", "value": 0.3, "file": PLAN, "clause": "TD-049",
		"fragment": "| `powerstep_commitment_seconds` | 0.3 |", "group": PLAN_GROUP},
	{"property": "powerstep_cashout_variant",
		"value": FlowConfig.CashoutVariant.MINI_TURBO_AND_FLOW, "file": PLAN, "clause": "TD-049",
		"fragment": "| `powerstep_cashout_variant` | 0 (`MINI_TURBO_AND_FLOW`) |",
		"group": PLAN_GROUP},
	{"property": "powerstep_flow_only_cashout_flow", "value": FLOW_ONLY_CASHOUT, "file": PLAN,
		"clause": "TD-049", "fragment": "| `powerstep_flow_only_cashout_flow` | 8, 24, 60 |",
		"group": PLAN_GROUP},
	{"property": "landing_penalty_speed_factor", "value": 0.85, "file": PLAN, "clause": "TD-050",
		"fragment": "| `landing_penalty_speed_factor` | 0.85 |", "group": PLAN_GROUP},
	{"property": "draft_level_tolerance_m", "value": 1.8, "file": PLAN, "clause": "TD-059",
		"fragment": "| `draft_level_tolerance_m` | 1.8 |", "group": PLAN_GROUP},
]


func test_the_table_is_well_formed() -> void:
	check_eq(DefaultTable.table_problems(ROWS), PackedStringArray(), "problems of the table")
	check_eq(ROWS.size(), 47, "rows")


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


## Thirty since Phase 02; task 03-rail-grinding adds the base FLOW of the rows "Rail grind" and
## "Perfect route transition" of 01 "Perfect actions" (TD-058); task 03-slipstream the seven of
## 01 "Slipstream / overtaking" (TD-059).
func test_the_pack_values_are_the_thirty_nine_of_01() -> void:
	var pack_rows: PackedStringArray = PackedStringArray()
	for row: Dictionary in ROWS:
		if row["group"] == PACK_GROUP:
			pack_rows.append(row["property"])
			check_eq(row["file"], PACK_01, "%s cites 01" % row["property"])
		else:
			check_eq(row["file"], PLAN, "%s, a plan value, cites the technical plan"
					% row["property"])
	check_eq(pack_rows.size(), 39, "pack values: %s" % ", ".join(pack_rows))


## Task 02-trick-landing (TD-050): the values of a marked launch that cannot run a race.
func test_launch_values_that_cannot_run_a_race_are_reported() -> void:
	var windows: String = "trick_window_seconds and landing_window_seconds must be positive"
	var factor: String = "landing_penalty_speed_factor must be above 0 and at most 1"
	var cases: Dictionary[String, String] = {
		"trick_flow": "trick_flow and perfect_landing_flow must not be negative",
		"perfect_landing_flow": "trick_flow and perfect_landing_flow must not be negative",
		"rail_grind_flow": "rail_grind_flow and route_transition_flow must not be negative",
		"route_transition_flow": "rail_grind_flow and route_transition_flow must not be negative",
		"trick_window_seconds": windows,
		"landing_window_seconds": windows,
		"landing_penalty_speed_factor": factor,
		"factor_above_one": factor,
		"window_nan": "trick_window_seconds must be a finite number",
	}
	for case: String in cases:
		var config: FlowConfig = FlowConfig.new()
		match case:
			"trick_flow":
				config.trick_flow = -1
			"perfect_landing_flow":
				config.perfect_landing_flow = -1
			"rail_grind_flow":
				config.rail_grind_flow = -1
			"route_transition_flow":
				config.route_transition_flow = -1
			"trick_window_seconds":
				config.trick_window_seconds = 0.0
			"landing_window_seconds":
				config.landing_window_seconds = -0.1
			"landing_penalty_speed_factor":
				config.landing_penalty_speed_factor = 0.0
			"factor_above_one":
				config.landing_penalty_speed_factor = 1.01
			"window_nan":
				config.trick_window_seconds = NAN
		check(config.problems().has(cases[case]), "%s: '%s' in %s" % [case, cases[case],
				str(config.problems())])
	var config: FlowConfig = FlowConfig.new()
	config.landing_penalty_speed_factor = 1.0
	check_eq(config.problems(), PackedStringArray(), "a factor of 1 (no penalty) can run a race")


func test_the_powerstep_plan_values_cite_td_049_and_fit_the_rules() -> void:
	# TD-049: the challenge window holds the perfect window, so that a perfect dodge with E held
	# is always also a qualified transition; the commitment slows and never speeds up.
	var config: FlowConfig = FlowConfig.new()
	check(config.powerstep_challenge_window_seconds >= config.perfect_window_seconds,
			"the challenge window holds the perfect window")
	check(config.powerstep_commitment_factor > 0.0 and config.powerstep_commitment_factor < 1.0,
			"the commitment is a slight reduction")
	for row: Dictionary in ROWS:
		if str(row["property"]).begins_with("powerstep_") and row["group"] == PLAN_GROUP:
			check_eq(row["clause"], "TD-049", "%s cites TD-049" % row["property"])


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
		"powerstep_flow": "powerstep_flow must not be negative",
		"powerstep_chain_gap_seconds": "powerstep_chain_gap_seconds and powerstep_lockout_seconds",
		"powerstep_max_transitions": "powerstep_max_transitions must be at least 1",
		"powerstep_tier_multipliers": "powerstep_tier_multipliers must be at least 1",
		"powerstep_tier_seconds": "powerstep_tier_multipliers and powerstep_tier_seconds must be",
		"powerstep_tier_seconds_zero": "powerstep_tier_seconds must be positive",
		"powerstep_flow_only_cashout_flow": "need one value per tier",
		"powerstep_challenge_window_seconds": "must be at least perfect_window_seconds",
		"powerstep_commitment_factor": "powerstep_commitment_factor must be above 0",
		"powerstep_commitment_seconds": "powerstep_commitment_seconds must be positive",
		"powerstep_cashout_variant": "powerstep_cashout_variant does not exist",
		"draft_min_gap_m": "draft_min_gap_m must be positive and at most draft_max_gap_m",
		"draft_max_gap_m": "draft_min_gap_m must be positive and at most draft_max_gap_m",
		"draft_lateral_tolerance_m": "draft_level_tolerance_m must not be negative",
		"draft_level_tolerance_m": "draft_level_tolerance_m must not be negative",
		"draft_flow_per_second": "draft_encounter_cap_flow must not be negative",
		"draft_encounter_cap_flow": "draft_encounter_cap_flow must not be negative",
		"draft_delay_seconds": "draft_renewal_seconds must be positive",
		"draft_renewal_seconds": "draft_renewal_seconds must be positive",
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
			"powerstep_flow":
				config.powerstep_flow = -1
			"powerstep_chain_gap_seconds":
				config.powerstep_chain_gap_seconds = 0.0
			"powerstep_max_transitions":
				config.powerstep_max_transitions = 0
			"powerstep_tier_multipliers":
				config.powerstep_tier_multipliers = PackedFloat64Array([1.08, 0.9, 1.25])
			"powerstep_tier_seconds":
				config.powerstep_tier_seconds = PackedFloat64Array([0.8, NAN, 1.8])
			"powerstep_tier_seconds_zero":
				config.powerstep_tier_seconds = PackedFloat64Array([0.8, 0.0, 1.8])
			"powerstep_flow_only_cashout_flow":
				config.powerstep_flow_only_cashout_flow = PackedInt32Array([8, 24])
			"powerstep_challenge_window_seconds":
				config.powerstep_challenge_window_seconds = 0.1
			"powerstep_commitment_factor":
				config.powerstep_commitment_factor = 1.1
			"powerstep_commitment_seconds":
				config.powerstep_commitment_seconds = 0.0
			"powerstep_cashout_variant":
				config.set("powerstep_cashout_variant", FlowConfig.CASHOUT_VARIANT_COUNT)
			"draft_min_gap_m":
				config.draft_min_gap_m = 0.0
			"draft_max_gap_m":
				config.draft_max_gap_m = 1.9
			"draft_lateral_tolerance_m":
				config.draft_lateral_tolerance_m = -0.1
			"draft_level_tolerance_m":
				config.draft_level_tolerance_m = -0.1
			"draft_flow_per_second":
				config.draft_flow_per_second = -1
			"draft_encounter_cap_flow":
				config.draft_encounter_cap_flow = -1
			"draft_delay_seconds":
				config.draft_delay_seconds = 0.0
			"draft_renewal_seconds":
				config.draft_renewal_seconds = 0.0
		check_contains("; ".join(config.problems()), cases[property], "%s is checked" % property)
	# Both cashout variants are valid data (01; 06 experiment 2).
	var flow_only: FlowConfig = FlowConfig.new()
	flow_only.powerstep_cashout_variant = FlowConfig.CashoutVariant.FLOW_ONLY
	check_eq(flow_only.problems(), PackedStringArray(), "the variant flow_only is valid data")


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
		check_eq(economy.chain_gap_ticks(), simulation.seconds_to_ticks(1.8),
				"chain gap at %d" % rate)
		check_eq(economy.lockout_ticks(), simulation.seconds_to_ticks(1.5),
				"cashout lockout at %d" % rate)
		check_eq(economy.commitment_ticks(), simulation.seconds_to_ticks(0.3),
				"speed commitment at %d" % rate)
		var tier_seconds: PackedFloat64Array = [0.8, 1.2, 1.8]
		for tier: int in range(1, 4):
			check_eq(economy.turbo_ticks(tier), simulation.seconds_to_ticks(tier_seconds[tier - 1]),
					"mini-turbo of tier %d at %d" % [tier, rate])
		check_eq(economy.turbo_ticks(0), 0, "no tier 0")
		check_eq(economy.turbo_ticks(4), 0, "no tier 4")
