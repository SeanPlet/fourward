extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Times, per file of
## `DataHold.find_files()` (tests/harness/data_hold.gd), its first load and its fingerprint in a
## fresh process, and prints the totals and the twelve dearest of each.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/hold_cost_probe.gd

const DataHold := preload("res://tests/harness/data_hold.gd")

var _held: Array[Resource] = []


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var loads: Dictionary[String, int] = {}
	var prints: Dictionary[String, int] = {}
	for path: String in DataHold.find_files():
		var started: int = Time.get_ticks_usec()
		var loaded: Resource = load(path)
		loads[path] = Time.get_ticks_usec() - started
		_held.append(loaded)
		started = Time.get_ticks_usec()
		DataHold.fingerprint(loaded)
		prints[path] = Time.get_ticks_usec() - started
	var load_sum: int = 0
	var print_sum: int = 0
	for path: String in loads:
		load_sum += loads[path]
		print_sum += prints[path]
	for table: Dictionary in [loads, prints]:
		var order: Array = table.keys()
		order.sort_custom(func(left: String, right: String) -> bool:
			return int(table[left]) > int(table[right]))
		for path: String in order.slice(0, 12):
			print("HOLD_COST %s usec=%d %s" % ["load" if table == loads else "fingerprint",
					table[path], path])
	print("HOLD_COST files=%d load_msec=%d fingerprint_msec=%d" % [loads.size(), load_sum / 1000,
			print_sum / 1000])
	quit(0)
