extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Times 200 calls of `shape` of
## tests/movement/hazard_kit.gd per shape of resources/obstacles/ while nothing else holds the file,
## and 200 copies made from one held copy the way the kit does it: whether `load` parses the file
## again on every call.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/shape_cost_probe.gd

const Kit := preload("res://tests/movement/hazard_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")
const CALLS: int = 200


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	for path: String in Kit.SHAPE_PATHS:
		var started: int = Time.get_ticks_usec()
		for index: int in CALLS:
			Kit.shape(path)
		var kit_usec: int = Time.get_ticks_usec() - started
		var held: CollisionProxy = (load(path) as CollisionProxy).duplicate() as CollisionProxy
		started = Time.get_ticks_usec()
		for index: int in CALLS:
			var proxy: CollisionProxy = held.duplicate() as CollisionProxy
			proxy.tags = proxy.tags.duplicate()
			if proxy.schedule != null:
				proxy.schedule = proxy.schedule.duplicate() as ProxySchedule
		var held_usec: int = Time.get_ticks_usec() - started
		print("SHAPE_COST calls=%d kit_shape_usec_each=%d copy_of_held_usec_each=%d %s" % [CALLS,
				kit_usec / CALLS, held_usec / CALLS, path])
	# The recorded scripts that tests/race/race_kit.gd loads with `load_recording`.
	for script_name: String in ["clean_01", "recovery_fall", "skill_skilled"]:
		var started: int = Time.get_ticks_usec()
		for index: int in CALLS:
			RaceKit.load_recording(script_name)
		var kit_usec: int = Time.get_ticks_usec() - started
		var held: RaceInputScript = RaceKit.load_recording(script_name).duplicate() as RaceInputScript
		started = Time.get_ticks_usec()
		for index: int in CALLS:
			held.duplicate()
		var held_usec: int = Time.get_ticks_usec() - started
		print("RECORDING_COST calls=%d load_recording_usec_each=%d copy_of_held_usec_each=%d %s"
				% [CALLS, kit_usec / CALLS, held_usec / CALLS, script_name])
	quit(0)
