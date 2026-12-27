extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Loads every script that
## tests/hygiene/test_scripts.gd loads, in its order, and prints the twenty slowest loads and the
## time of the whole loop: where the 2.4 s of `test_every_script_loads_without_an_error` go.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/load_probe.gd

const Hygiene := preload("res://tests/hygiene/test_scripts.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var paths: PackedStringArray = Hygiene.find_scripts(Hygiene.SCRIPT_ROOTS)
	var times: Dictionary[String, int] = {}
	var started: int = Time.get_ticks_usec()
	var instantiable: int = 0
	for path: String in paths:
		var before: int = Time.get_ticks_usec()
		var script: GDScript = load(path) as GDScript
		if script != null and (script.can_instantiate() or script.is_abstract()):
			instantiable += 1
		times[path] = Time.get_ticks_usec() - before
	var total: int = Time.get_ticks_usec() - started
	var order: Array = times.keys()
	order.sort_custom(func(left: String, right: String) -> bool: return times[left] > times[right])
	for path: String in order.slice(0, 20):
		print("LOAD_TIME usec=%d %s" % [times[path], path])
	# A second pass over the same paths: every script is in the cache now.
	var second: int = Time.get_ticks_usec()
	for path: String in paths:
		load(path)
	print("LOAD_PROBE scripts=%d instantiable=%d first_pass_msec=%d second_pass_msec=%d" % [
			paths.size(), instantiable, total / 1000, (Time.get_ticks_usec() - second) / 1000])
	quit(0)
