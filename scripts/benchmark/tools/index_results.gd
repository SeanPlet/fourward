extends SceneTree
## Index tool of the benchmark harness (docs/BENCHMARKING.md section 9).
##
##   tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd --
##       --dir=<folder with result files> [--out=<path>.md]
## It writes `INDEX.md` into the folder (or the file given with `--out`): one row per result
## file and, per configuration, the median and the min-max of the warm runs. Exit code 0: index
## written; 2: wrong arguments, no folder, no result file, or the index cannot be written.
##
## An entry script for `-s` has to extend SceneTree (docs/TECHNICAL_PLAN.md TD-025). All logic
## is in `BenchIndex` (scripts/benchmark/bench_index.gd), which the tests call directly.
## `BenchIndex` is found through the class cache: run `tools/dev/import` on a fresh checkout.


func _initialize() -> void:
	var outcome: Dictionary = BenchIndex.run(OS.get_cmdline_user_args())
	var lines: PackedStringArray = outcome["lines"]
	for line: String in lines:
		print(line)
	var exit_code: int = outcome["exit_code"]
	quit(exit_code)
