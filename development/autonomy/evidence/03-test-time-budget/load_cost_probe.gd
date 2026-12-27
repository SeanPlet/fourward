extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Times 50 `load` calls of each data
## file that suites load per test or per call, while nothing holds the file: what a `load` of a
## file that nothing holds costs (it parses the file again).
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/load_cost_probe.gd

const CALLS: int = 50
const PATHS: PackedStringArray = [
	"res://resources/maps/greybox_course.tres",
	"res://resources/movement/simulation_config.tres",
	"res://resources/movement/movement_config.tres",
	"res://resources/flow/flow_config.tres",
	"res://resources/camera/follow_camera_config.tres",
	"res://resources/maps/greybox_opportunities.tres",
	"res://resources/ui/hud_roster_placeholder.tres",
	"res://scenes/ui/race_hud.tscn",
]


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	for path: String in PATHS:
		if not ResourceLoader.exists(path):
			print("LOAD_COST missing %s" % path)
			continue
		var started: int = Time.get_ticks_usec()
		for index: int in CALLS:
			load(path)
		var usec: int = Time.get_ticks_usec() - started
		var held: Resource = load(path)
		started = Time.get_ticks_usec()
		for index: int in CALLS:
			load(path)
		var held_usec: int = Time.get_ticks_usec() - started
		print("LOAD_COST calls=%d unheld_usec_each=%d held_usec_each=%d %s %s" % [CALLS,
				usec / CALLS, held_usec / CALLS, path, held.get_class()])
	quit(0)
