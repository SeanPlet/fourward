extends SceneTree
## Evidence tool of task 02-phase02-performance-fix1-2 (rules R12, R18, R19 and R22), written by
## `make_tools3.gd` of this folder from that of 02-phase02-performance-fix1-1 with the edits of
## `tools3_edits.txt`: the result files of `bench3/` (the third repair campaign), the output in
## `compare_results3.log` (the earlier campaigns' outputs stay in `../02-phase02-performance-fix1-1/`).
## The budget density of R7 is 4, so R12 (d) and R18 read `density_4_scale1`, `density_4_scale2` and
## `races_d4`; R12 (b) reads density 4 at both render scales as well. By R22 item 7 every warm run of a
## named configuration is compared, the extra warm runs (`_warm4` to `_warm9`) of a close point included.
## Runs the comparison tool's own function, `BenchCompare.run` (all that
## scripts/benchmark/tools/compare_results.gd does is print its lines and exit with its exit code),
## once per argument list below, in this order, and writes for each the command it stands for, every
## line it returned, unchanged, and its exit code into `compare_results3.log` of this folder. It prints
## one line per run (the exit code, the verdict line and the names of the limits breached) and a
## summary. It reads files of this repository only and writes nothing but that log.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/compare_batch.gd

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
const EV2: String = "res://development/autonomy/evidence/01-performance-baseline"
const BENCH: String = "bench3"
const LOG: String = "compare_results3.log"
const TOOL: String = "tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd --"
const PHASE01: String = "res://resources/benchmark/budget_phase01_stress_corridor.json"
const TARGETS_09: String = "res://resources/benchmark/budget_09_reference_targets.json"
const PHASE02: String = "res://resources/benchmark/budget_phase02_flow_additions.json"
const WARM: PackedStringArray = ["warm1", "warm2", "warm3"]
## R22 item 6: the close points, with the extra warm runs `_warm4` to `_warm9`.
const CLOSE_POINTS: PackedStringArray = ["density_1_scale2", "density_0p5_scale2", "density_2_scale2",
		"density_4_scale2"]
const EXTRA_WARM: PackedStringArray = ["warm4", "warm5", "warm6", "warm7", "warm8", "warm9"]


func _initialize() -> void:
	var jobs: Array = _jobs()
	var text: PackedStringArray = PackedStringArray([
		"# Output of the comparison tool, task 02-phase02-performance-fix1-2, third repair campaign (R22)",
		"",
		"Written by compare_batch.gd of this folder: for each argument list, the command it stands for,",
		"every line that BenchCompare.run returned for it (the function that compare_results.gd prints),",
		"and its exit code (0 compared or inside, 1 budget breach, 2 refused). Do not edit by hand.",
	])
	var counts: Dictionary = {0: 0, 1: 0, 2: 0}
	for index: int in jobs.size():
		var job: Array = jobs[index]
		var args: PackedStringArray = job[1]
		var outcome: Dictionary = BenchCompare.run(args)
		var lines: PackedStringArray = outcome["lines"]
		var code: int = outcome["exit_code"]
		counts[code] = int(counts.get(code, 0)) + 1
		text.append("")
		text.append("## %d. %s" % [index + 1, job[0]])
		text.append("")
		text.append("$ %s %s" % [TOOL, " ".join(args)])
		text.append_array(lines)
		text.append("exit status %d" % code)
		var breached: PackedStringArray = PackedStringArray()
		for line: String in lines:
			if line.ends_with(" BREACH"):
				breached.append(line.get_slice(" ", 0))
		print("COMPARE_RUN n=%d rule=%s exit=%d verdict=%s breached=%s" % [index + 1, job[0], code,
				lines[lines.size() - 1].get_slice(" ", 0) if not lines.is_empty() else "<none>",
				"none" if breached.is_empty() else ",".join(breached)])
	var out: FileAccess = FileAccess.open(EV.path_join(LOG), FileAccess.WRITE)
	out.store_string("\n".join(text) + "\n")
	out.close()
	print("COMPARE_BATCH runs=%d exit0=%d exit1=%d exit2=%d log=%s" % [jobs.size(), counts[0],
			counts[1], counts[2], EV.path_join(LOG)])
	quit(0 if int(counts[2]) == 0 else 2)


## [rule and run, arguments], in the order of R12 (a) to (d).
static func _jobs() -> Array:
	var jobs: Array = []
	for id: String in ["baseline", "p01_composition"]:
		jobs.append(["R12 (a) entry 2 baseline_warm2 against %s_warm2" % id, PackedStringArray([
				"--a=%s/bench/baseline_warm2.json" % EV2, "--b=%s/%s/%s_warm2.json" % [EV, BENCH, id]])])
	for id: String in ["p01_composition", "d4_p01_composition", "baseline", "density_4_scale1",
			"density_4_scale2"]:
		for kind: String in _warm_kinds(id):
			jobs.append(["R12 (b), R19 item 2: Phase 01 file on %s_%s" % [id, kind],
					_budget_args(id, kind, PHASE01)])
	for kind: String in WARM:
		jobs.append(["R12 (c): 09 targets on baseline_%s" % kind, _budget_args("baseline", kind,
				TARGETS_09)])
	for id: String in ["baseline", "density_4_scale1", "density_4_scale2", "races", "races_d4"]:
		for kind: String in _warm_kinds(id):
			jobs.append(["R12 (d), R18: Phase 02 file on %s_%s" % [id, kind],
					_budget_args(id, kind, PHASE02)])
	return jobs


## Every warm run of a configuration (R22 item 7).
static func _warm_kinds(id: String) -> PackedStringArray:
	var kinds: PackedStringArray = WARM.duplicate()
	if CLOSE_POINTS.has(id):
		kinds.append_array(EXTRA_WARM)
	return kinds


static func _budget_args(id: String, kind: String, budget: String) -> PackedStringArray:
	return PackedStringArray(["--result=%s/%s/%s_%s.json" % [EV, BENCH, id, kind],
			"--budget=%s" % budget])
