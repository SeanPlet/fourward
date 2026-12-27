extends SceneTree
## Evidence tool of task 03-test-time-budget (not a suite). Reads the per-test times of the run
## before the task (test_times_before.txt, the tool of task 02-test-time-budget) and after it
## (test_times_after.txt, suite_times.gd of this folder), adds them up per suite and writes the
## table of SUITE_TIMES.md: per suite the tests and the sum of their times before and after, the
## change, and the time of the suite after the task (its load included, `SUITE_TIME`). The sum of
## the tests of a suite is the measure that both files have; the time of a suite before the task
## is known only for the ten slowest (COMMANDS.md section 1.2).
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/suite_table.gd

const FOLDER: String = "res://development/autonomy/evidence/03-test-time-budget/"


func _initialize() -> void:
	var before: Dictionary = _read(FOLDER + "test_times_before.txt")
	var after: Dictionary = _read(FOLDER + "test_times_after.txt")
	if before.is_empty() or after.is_empty():
		print("SUITE_TABLE_FAILED a file of times is missing")
		quit(2)
		return
	var before_sums: Dictionary = before["sums"]
	var after_sums: Dictionary = after["sums"]
	var suites: Array = before_sums.keys()
	for suite: String in after_sums:
		if not suites.has(suite):
			suites.append(suite)
	suites.sort_custom(func(left: String, right: String) -> bool:
		var a: int = int(before_sums.get(left, 0))
		var b: int = int(before_sums.get(right, 0))
		if a != b:
			return a > b
		return left < right)
	var before_counts: Dictionary = before["counts"]
	var after_counts: Dictionary = after["counts"]
	var after_suites: Dictionary = after["suites"]
	var lines: PackedStringArray = PackedStringArray()
	lines.append("| Suite | Tests before | Sum of tests before (ms) | Tests after | Sum of tests after (ms) | Change (ms) | Suite after, load included (ms) |")
	lines.append("|---|---|---|---|---|---|---|")
	var total_before: int = 0
	var total_after: int = 0
	for suite: String in suites:
		var b: int = int(before_sums.get(suite, 0))
		var a: int = int(after_sums.get(suite, 0))
		total_before += b
		total_after += a
		lines.append("| `%s` | %d | %d | %d | %d | %+d | %s |" % [suite.trim_prefix("res://"),
				int(before_counts.get(suite, 0)), b, int(after_counts.get(suite, 0)), a, a - b,
				str(after_suites.get(suite, "-"))])
	lines.append("| **all** | %d | %d | %d | %d | %+d | |" % [int(before["tests"]), total_before,
			int(after["tests"]), total_after, total_after - total_before])
	var file: FileAccess = FileAccess.open(FOLDER + "suite_table.md", FileAccess.WRITE)
	if file == null:
		print("SUITE_TABLE_FAILED cannot write suite_table.md")
		quit(2)
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()
	print("SUITE_TABLE suites=%d tests_before=%d tests_after=%d sum_before_msec=%d sum_after_msec=%d"
			% [suites.size(), int(before["tests"]), int(after["tests"]), total_before, total_after])
	quit(0)


## The sums and counts of the `TEST_TIME` lines per suite, and the `SUITE_TIME` of each suite.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var sums: Dictionary = {}
	var counts: Dictionary = {}
	var suites: Dictionary = {}
	var tests: int = 0
	for line: String in FileAccess.get_file_as_string(path).split("\n", false):
		var parts: PackedStringArray = line.split(" ", false)
		if parts.size() < 3:
			continue
		var msec: int = int(parts[1].trim_prefix("msec="))
		if parts[0] == "TEST_TIME":
			var suite: String = parts[2].get_slice("::", 0)
			sums[suite] = int(sums.get(suite, 0)) + msec
			counts[suite] = int(counts.get(suite, 0)) + 1
			tests += 1
		elif parts[0] == "SUITE_TIME":
			suites[parts[2]] = msec
	return {"sums": sums, "counts": counts, "suites": suites, "tests": tests}
