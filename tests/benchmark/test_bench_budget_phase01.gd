extends "res://tests/harness/suite.gd"
## The form of the measured scene budgets of the Phase 01 stress corridor
## (resources/benchmark/budget_phase01_stress_corridor.json, task 01-performance-baseline;
## docs/PERFORMANCE_BUDGETS.md section 8). Their values come from logged runs and are checked
## against those runs by the task's evidence script; this suite checks only the form: a usable,
## provisional budget of upper limits, one per row of the Phase 00 budget in the same order, the
## unreserved share as its frame-time limit, and whole counts. The Phase 00 file stays.

const Fixture := preload("res://tests/benchmark/bench_fixture.gd")

const TOLERANCE: float = 0.0000001
const BUDGET: String = "res://resources/benchmark/budget_phase01_stress_corridor.json"
const PHASE00_BUDGET: String = "res://resources/benchmark/budget_phase00_greybox_scene.json"
const NAME: String = "Phase 01 stress corridor scene budgets"
## One half of the 8.33 ms frame of 09 (A-041, confirmed by A-053).
const UNRESERVED_SHARE_MS: float = 8.33 / 2.0
const LIMITS: int = 17


func test_the_budget_loads_and_is_marked_provisional() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET)
	if not check(not budget.has("load_error"), "it loads: %s" % str(budget.get("load_error", ""))):
		return
	check_eq(BenchCompare.budget_problems(budget).size(), 0, "a usable budget")
	check_eq(budget.get("schema"), BenchCompare.BUDGET_SCHEMA, "schema")
	check_eq(budget.get("name"), NAME, "name")
	check_eq(budget.get("provisional"), true, "marked provisional")
	for key: String in ["source", "applies_to", "note"]:
		check(str(budget.get(key, "")).length() > 0, "it states its %s" % key)
	check_contains(str(budget.get("source", "")), "section 8", "it names its derivation")
	check_contains(str(budget.get("source", "")), "density 4", "it names the budget density")


func test_it_limits_the_rows_of_the_phase00_budget_in_their_order() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET)
	var phase00: Dictionary = BenchCompare.load_budget(PHASE00_BUDGET)
	if not check(not budget.has("load_error") and not phase00.has("load_error"), "both load"):
		return
	var limits: Array = budget["limits"]
	var old_limits: Array = phase00["limits"]
	check_eq(limits.size(), LIMITS, "limits")
	check_eq(old_limits.size(), LIMITS, "the Phase 00 budget keeps its limits")
	var metrics: PackedStringArray = PackedStringArray()
	for index: int in mini(limits.size(), old_limits.size()):
		var limit: Dictionary = limits[index]
		var metric: String = str(limit.get("metric"))
		check(not metrics.has(metric), "%s is limited once" % metric)
		metrics.append(metric)
		check_eq(metric, str((old_limits[index] as Dictionary).get("metric")), "row %d" % index)
		check(limit.has("max") and not limit.has("min"), "%s has an upper limit only" % metric)


func test_the_frame_time_limit_is_the_unreserved_share_and_every_count_is_whole() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET)
	if not check(not budget.has("load_error"), "it loads"):
		return
	var limits: Array = budget["limits"]
	var frame: Dictionary = limits[0]
	check_eq(frame.get("metric"), "frame_time_ms.p99", "first metric")
	check_near(float(frame.get("max", NAN)), UNRESERVED_SHARE_MS, TOLERANCE,
			"the unreserved share in force is the frame-time limit")
	for index: int in range(1, limits.size()):
		var limit: Dictionary = limits[index]
		var value: float = float(limit.get("max", NAN))
		var metric: String = str(limit.get("metric"))
		check(value >= 1.0, "%s is a positive count" % metric)
		check_eq(value, floorf(value), "%s is a whole count" % metric)
		check(str(limit.get("note", "")).length() > 0, "%s states its origin" % metric)


func test_a_result_is_checked_against_every_limit() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET)
	if not check(not budget.has("load_error"), "it loads"):
		return
	var limits: Array = budget["limits"]
	var rows: Array[Dictionary] = BenchCompare.check_budget(
			Fixture.synthetic_result(), budget)["rows"]
	check_eq(rows.size(), limits.size(), "one row per limit")
	for row: Dictionary in rows:
		check(str(row["status"]) != "MISSING", "a result holds %s" % row["metric"])
	var outcome: Dictionary = BenchCompare.check_budget(Fixture.invalid_result(), budget)
	check_eq(outcome["breaches"], limits.size(), "a headless result breaches every limit")
