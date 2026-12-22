extends SceneTree
## Comparison tool of the benchmark harness (docs/BENCHMARKING.md section 9).
##
## Two result files (prints a table of deltas, exit code 0):
##   tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd --
##       --a=<result.json> --b=<result.json>
## One result file against a budget file (exit code 1 on a breach):
##   tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd --
##       --result=<result.json> --budget=<budget.json>
## Exit code 2: wrong arguments, an unreadable file, or a result that is not a valid rendering
## measurement in a comparison of two results.
##
## An entry script for `-s` has to extend SceneTree (docs/TECHNICAL_PLAN.md TD-025). All logic
## is in `BenchCompare` (scripts/benchmark/bench_compare.gd), which the tests call directly.
## `BenchCompare` is found through the class cache: run `tools/dev/import` on a fresh checkout.


func _initialize() -> void:
	var outcome: Dictionary = BenchCompare.run(OS.get_cmdline_user_args())
	var lines: PackedStringArray = outcome["lines"]
	for line: String in lines:
		print(line)
	var exit_code: int = outcome["exit_code"]
	quit(exit_code)
