extends SceneTree
## Measuring probe of task 03-route-visuals-camera (evidence only, not a test): does a script with a
## static variable stay in the resource cache after its last reference is dropped (so the load test
## of tests/hygiene/test_scripts.gd finds it compiled), and one without a static variable not?
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/cache_probe.gd

const WITH_STATIC: String = "res://tests/track_generation/segment_kit.gd"
const WITHOUT_STATIC: String = "res://tests/race/case_times.gd"


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	for path: String in [WITH_STATIC, WITHOUT_STATIC]:
		var started: int = Time.get_ticks_usec()
		var script: GDScript = load(path) as GDScript
		var first: int = Time.get_ticks_usec() - started
		var valid: bool = script != null
		script = null
		await process_frame
		await process_frame
		var cached: bool = ResourceLoader.has_cached(path)
		started = Time.get_ticks_usec()
		script = load(path) as GDScript
		var second: int = Time.get_ticks_usec() - started
		print("CACHE_PROBE %s valid=%s cached_after_drop=%s first_usec=%d second_usec=%d" % [path,
				valid, cached, first, second])
		script = null
	quit(0)
