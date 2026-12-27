extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Loads every data file and scene under
## res://resources and res://scenes once and holds them, then runs the default run quietly, as
## tests/run_all.gd does: how much of the run is `load` parsing files again that nothing holds.
## Prints the time of the loads, the failures, the fifteen slowest suites and the summary.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/hold_probe.gd

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const ROOTS: PackedStringArray = ["res://resources", "res://scenes"]
const EXTENSIONS: PackedStringArray = ["tres", "tscn", "res"]

var _held: Array[Resource] = []


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var started: int = Time.get_ticks_usec()
	var folders: PackedStringArray = ROOTS.duplicate()
	while not folders.is_empty():
		var folder: String = folders[folders.size() - 1]
		folders.remove_at(folders.size() - 1)
		for sub_folder: String in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub_folder))
		for file: String in DirAccess.get_files_at(folder):
			if EXTENSIONS.has(file.get_extension()):
				var loaded: Resource = load(folder.path_join(file))
				if loaded != null:
					_held.append(loaded)
	print("HOLD_PROBE held=%d load_msec=%d" % [_held.size(), (Time.get_ticks_usec() - started) / 1000])
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	var report: Report = await runner.run(Runner.discover())
	for line: String in runner.lines:
		if line.begins_with("TEST_FAIL"):
			print(line)
	for line: String in report.slowest_lines(15):
		print(line)
	print("HOLD_PROBE run_msec=%d held_back=%d %s" % [Report.to_msec(report.run_usec),
			report.long_held_back, report.summary_line()])
	quit(report.exit_code())
