extends SceneTree
## Evidence probe of task 03-slipstream (not a suite, not part of any test run): what do the
## loads and the two fingerprint passes of `tests/harness/data_hold.gd` cost at the start and at
## the end of a whole run? It loads every held file as `DataHold.hold` does, times the load and
## the fingerprint of each, and times a second fingerprint pass (`changed_paths`).
## Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/hold_probe.gd

const DataHold := preload("res://tests/harness/data_hold.gd")
const SHOWN: int = 12


func _initialize() -> void:
	var started: int = Time.get_ticks_usec()
	var paths: PackedStringArray = DataHold.find_files()
	var find_usec: int = Time.get_ticks_usec() - started
	var held: Array[Resource] = []
	var rows: Array[Array] = []
	var load_usec: int = 0
	var print_usec: int = 0
	for path: String in paths:
		var before: int = Time.get_ticks_usec()
		var loaded: Resource = load(path)
		var middle: int = Time.get_ticks_usec()
		DataHold.fingerprint(loaded)
		var after: int = Time.get_ticks_usec()
		held.append(loaded)
		load_usec += middle - before
		print_usec += after - middle
		rows.append([after - middle, middle - before, path])
	started = Time.get_ticks_usec()
	for loaded: Resource in held:
		DataHold.fingerprint(loaded)
	var second_usec: int = Time.get_ticks_usec() - started
	print("HOLD_PROBE files=%d find_usec=%d load_usec=%d fingerprint_usec=%d second_pass_usec=%d"
			% [paths.size(), find_usec, load_usec, print_usec, second_usec])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	for index: int in mini(SHOWN, rows.size()):
		print("HOLD_PROBE_FILE fingerprint_usec=%d load_usec=%d %s"
				% [int(rows[index][0]), int(rows[index][1]), str(rows[index][2])])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return int(a[1]) > int(b[1]))
	for index: int in mini(SHOWN, rows.size()):
		print("HOLD_PROBE_LOAD load_usec=%d fingerprint_usec=%d %s"
				% [int(rows[index][1]), int(rows[index][0]), str(rows[index][2])])
	quit(0)
