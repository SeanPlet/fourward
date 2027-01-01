extends SceneTree
## Measuring probe of task 03-route-runs (evidence only, not a test): in a fresh process, loads
## every script that tests/hygiene/test_scripts.gd loads except the six scripts of this task
## (`others`), then each script of this task (`route_runs`), and prints the time of each part and
## of each script of this task.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/load_probe.gd

const Hygiene := preload("res://tests/hygiene/test_scripts.gd")
const MINE: PackedStringArray = [
	"res://tests/track_generation/route_run_kit.gd",
	"res://tests/track_generation/route_run_pilot.gd",
	"res://tests/track_generation/route_race_kit.gd",
	"res://tests/track_generation/route_comparison.gd",
	"res://tests/track_generation/record_route_runs.gd",
	"res://tests/track_generation/test_route_runs.gd",
]


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var paths: PackedStringArray = Hygiene.find_scripts(Hygiene.SCRIPT_ROOTS)
	var missing: int = 0
	var started: int = Time.get_ticks_usec()
	var others: int = 0
	for path: String in paths:
		if MINE.has(path):
			continue
		others += 1
		if load(path) == null:
			missing += 1
	var others_usec: int = Time.get_ticks_usec() - started
	var mine_usec: int = 0
	for path: String in MINE:
		var one: int = Time.get_ticks_usec()
		if load(path) == null:
			missing += 1
		var spent: int = Time.get_ticks_usec() - one
		mine_usec += spent
		print("LOAD_PROBE_SCRIPT %s usec=%d" % [path, spent])
	print("LOAD_PROBE scripts=%d others=%d missing=%d others_msec=%d route_runs_msec=%d" % [
			paths.size(), others, missing, others_usec / 1000, mine_usec / 1000])
	quit(0)
