extends SceneTree
## Measuring probe of task 03-traversal-validation (evidence only, not a test): loads every script
## that tests/hygiene/test_scripts.gd loads, either one after the other (`sequential`) or through
## the threaded requests of the resource loader (`threaded`), in a fresh process, and prints the
## time and the number of scripts that did not load.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/load_probe.gd -- sequential|threaded

const Hygiene := preload("res://tests/hygiene/test_scripts.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var mode: String = arguments[0] if arguments.size() > 0 else "sequential"
	var paths: PackedStringArray = Hygiene.find_scripts(Hygiene.SCRIPT_ROOTS)
	var missing: int = 0
	var started: int = Time.get_ticks_usec()
	if mode == "threaded":
		for path: String in paths:
			ResourceLoader.load_threaded_request(path, "", true)
		for path: String in paths:
			if ResourceLoader.load_threaded_get(path) == null:
				missing += 1
	else:
		for path: String in paths:
			if load(path) == null:
				missing += 1
	print("LOAD_PROBE mode=%s scripts=%d missing=%d msec=%d" % [mode, paths.size(), missing,
			(Time.get_ticks_usec() - started) / 1000])
	quit(0)
