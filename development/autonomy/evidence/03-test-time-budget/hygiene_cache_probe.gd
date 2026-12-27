extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Runs the suites of the default run
## that come before tests/hygiene (quietly, as tests/run_all.gd does), then loads every script
## that tests/hygiene/test_scripts.gd loads, in its order, and prints how many were in the
## resource cache before their load, the time of the cached and of the other loads, and the
## twenty slowest loads: whether the load test compiles scripts again that earlier suites
## compiled.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/hygiene_cache_probe.gd

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const Hygiene := preload("res://tests/hygiene/test_scripts.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var before_hygiene: PackedStringArray = PackedStringArray()
	for path: String in Runner.discover():
		if path.begins_with("res://tests/hygiene"):
			break
		before_hygiene.append(path)
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	var report: Report = await runner.run(before_hygiene)
	print("HYGIENE_PROBE suites_before=%d %s run_msec=%d" % [before_hygiene.size(),
			report.summary_line(), Report.to_msec(report.run_usec)])
	var paths: PackedStringArray = Hygiene.find_scripts(Hygiene.SCRIPT_ROOTS)
	var times: Dictionary[String, int] = {}
	var cached: int = 0
	var cached_usec: int = 0
	var other_usec: int = 0
	var cached_by_area: Dictionary[String, int] = {}
	var other_by_area: Dictionary[String, int] = {}
	for path: String in paths:
		var area: String = path.get_base_dir()
		var was_cached: bool = ResourceLoader.has_cached(path)
		var started: int = Time.get_ticks_usec()
		load(path)
		var spent: int = Time.get_ticks_usec() - started
		times[path] = spent
		if was_cached:
			cached += 1
			cached_usec += spent
			cached_by_area[area] = cached_by_area.get(area, 0) + 1
		else:
			other_usec += spent
			other_by_area[area] = other_by_area.get(area, 0) + 1
	print("HYGIENE_PROBE scripts=%d cached=%d cached_msec=%d not_cached=%d not_cached_msec=%d" % [
			paths.size(), cached, cached_usec / 1000, paths.size() - cached, other_usec / 1000])
	print("HYGIENE_PROBE not_cached_by_folder=%s" % other_by_area)
	print("HYGIENE_PROBE cached_by_folder=%s" % cached_by_area)
	var order: Array = times.keys()
	order.sort_custom(func(left: String, right: String) -> bool: return times[left] > times[right])
	for path: String in order.slice(0, 20):
		print("HYGIENE_LOAD usec=%d %s" % [times[path], path])
	quit(0)
