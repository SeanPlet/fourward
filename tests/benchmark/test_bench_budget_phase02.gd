extends "res://tests/harness/suite.gd"
## The form of the first measured budgets of the quantities that Phase 02 adds to the stress
## corridor (resources/benchmark/budget_phase02_flow_additions.json, task 02-phase02-performance;
## docs/PERFORMANCE_BUDGETS.md section 9). Their values come from logged runs and are checked
## against those runs by the task's evidence script; this suite checks only the form: a usable,
## provisional budget of whole upper limits on the FLOW effects, the HUD additions and the cues
## only, none of them a quantity of the Phase 01 file, which keeps its 17 limits.

const BUDGET: String = "res://resources/benchmark/budget_phase02_flow_additions.json"
const PHASE01_BUDGET: String = "res://resources/benchmark/budget_phase01_stress_corridor.json"
const NAME: String = "Phase 02 FLOW additions of the stress corridor"
const LIMITS: int = 23
const PHASE01_LIMITS: int = 17
## The record paths of the additions: the FLOW effects, the census of the additions, the cues.
const PREFIXES: PackedStringArray = ["flow_effects.", "phase02_additions.", "audio."]


func test_the_budget_loads_is_provisional_and_names_its_derivation() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET)
	if not check(not budget.has("load_error"), "it loads: %s" % str(budget.get("load_error", ""))):
		return
	check_eq(BenchCompare.budget_problems(budget).size(), 0, "a usable budget")
	check_eq(budget.get("schema"), BenchCompare.BUDGET_SCHEMA, "schema")
	check_eq(budget.get("name"), NAME, "name")
	check_eq(budget.get("provisional"), true, "marked provisional")
	for key: String in ["source", "applies_to", "note"]:
		check(str(budget.get(key, "")).length() > 0, "it states its %s" % key)
	check_contains(str(budget.get("source", "")), "section 9", "it names its derivation")
	# The second repair campaign of task 02-phase02-performance-fix1-1 (rules R18 and R21 item 6):
	# budget density 0.5, from the build of that campaign.
	check_contains(str(budget.get("source", "")), "budget density 0.5", "it names the budget density")
	check_contains(str(budget.get("source", "")), "builds/perf_phase02_fix2", "it names the build")


func test_it_limits_only_the_phase02_additions_with_whole_upper_limits() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET)
	var phase01: Dictionary = BenchCompare.load_budget(PHASE01_BUDGET)
	if not check(not budget.has("load_error") and not phase01.has("load_error"), "both load"):
		return
	var old_metrics: PackedStringArray = PackedStringArray()
	for limit: Variant in phase01["limits"]:
		old_metrics.append(str((limit as Dictionary).get("metric")))
	check_eq(old_metrics.size(), PHASE01_LIMITS, "the Phase 01 budget keeps its limits")
	var limits: Array = budget["limits"]
	check_eq(limits.size(), LIMITS, "limits")
	var metrics: PackedStringArray = PackedStringArray()
	for limit: Variant in limits:
		var entry: Dictionary = limit
		var metric: String = str(entry.get("metric"))
		check(not metrics.has(metric), "%s is limited once" % metric)
		metrics.append(metric)
		check(not old_metrics.has(metric), "%s is not a quantity of the Phase 01 file" % metric)
		var addition: bool = false
		for prefix: String in PREFIXES:
			addition = addition or metric.begins_with(prefix)
		check(addition, "%s is a quantity that Phase 02 adds" % metric)
		check(entry.has("max") and not entry.has("min"), "%s has an upper limit only" % metric)
		var value: float = float(entry.get("max", NAN))
		check(value >= 1.0, "%s is a positive count" % metric)
		check_eq(value, floorf(value), "%s is a whole count" % metric)
		check(str(entry.get("note", "")).length() > 0, "%s states its origin" % metric)
