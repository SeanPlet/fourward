extends SceneTree
## Measuring probe of task 03-route-runs (evidence only, not a test): the eight races of
## tests/track_generation/test_route_runs.gd stepped side by side in one group of the worker pool,
## as `Kit.run_side_by_side` makes it (low priority, the number of tasks left to the pool), and in
## groups of high priority with 4, 6 and 8 tasks; each variant twice, in turn, on new races.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/pool_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")


func _initialize() -> void:
	RouteKit.course()
	var recordings: Array[RaceInputScript] = []
	var rates: PackedInt32Array = PackedInt32Array()
	for script_name: String in RouteKit.SCRIPTS:
		for rate: int in Kit.RATES:
			recordings.append(RouteKit.load_recording(script_name))
			rates.append(rate)
	var finishes: Dictionary = {}
	for round_index: int in 2:
		for variant: Array in [["low", -1, false], ["high4", 4, true], ["high6", 6, true],
				["high8", 8, true]]:
			var races: Array[Dictionary] = []
			for index: int in recordings.size():
				races.append(RouteKit.prepare(recordings[index], rates[index]))
			var started: int = Time.get_ticks_usec()
			var group: int = WorkerThreadPool.add_group_task(RouteKit.run_prepared.bind(races),
					races.size(), int(variant[1]), bool(variant[2]))
			WorkerThreadPool.wait_for_group_task_completion(group)
			var spent: int = Time.get_ticks_usec() - started
			var ends: PackedStringArray = PackedStringArray()
			for race: Dictionary in races:
				var facts: Dictionary = race["facts"]
				ends.append("%d %s" % [facts["finish_tick"], facts["final_hash"]])
			var same: bool = not finishes.has(round_index) or finishes[round_index] == ends
			finishes[round_index] = ends
			print("POOL_PROBE round=%d variant=%s usec=%d same_finishes=%s" % [round_index,
					variant[0], spent, same])
	print("POOL_PROBE threads=%d" % OS.get_processor_count())
	quit(0)
