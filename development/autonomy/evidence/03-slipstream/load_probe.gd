extends SceneTree
## Evidence probe of task 03-slipstream (not a suite, not part of any test run): is a test script
## compiled again when it is loaded a second time after its only reference was dropped? It loads
## each script, drops it, loads it again and prints both times.
## Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/load_probe.gd

const PATHS: PackedStringArray = [
	"res://tests/movement/test_no_tunnelling.gd",
	"res://tests/race/test_race_simulation.gd",
	"res://tests/race/race_kit.gd",
	"res://tests/flow/test_slipstream_rules.gd",
	"res://tests/ui/test_race_hud.gd",
	"res://tests/input/test_race_input_sampler.gd",
]


func _initialize() -> void:
	for path: String in PATHS:
		var started: int = Time.get_ticks_usec()
		var script: GDScript = load(path) as GDScript
		var first_usec: int = Time.get_ticks_usec() - started
		var loaded: bool = script != null
		script = null
		var cached_between: bool = ResourceLoader.has_cached(path)
		started = Time.get_ticks_usec()
		script = load(path) as GDScript
		var second_usec: int = Time.get_ticks_usec() - started
		started = Time.get_ticks_usec()
		var again: GDScript = load(path) as GDScript
		var held_usec: int = Time.get_ticks_usec() - started
		print("LOAD_PROBE %s loaded=%s first_usec=%d cached_after_drop=%s second_usec=%d "
				% [path, loaded, first_usec, cached_between, second_usec]
				+ "while_held_usec=%d same=%s" % [held_usec, again == script])
	quit(0)
