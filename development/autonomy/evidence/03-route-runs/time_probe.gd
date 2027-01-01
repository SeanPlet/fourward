extends SceneTree
## Where the time of tests/track_generation/test_route_runs.gd goes (task 03-route-runs):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/time_probe.gd
## Times the set-up of the eight races (sequential, on this thread), their stepping side by side,
## and one race of each script at each rate stepped alone.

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
	var started: int = Time.get_ticks_usec()
	var races: Array[Dictionary] = []
	for index: int in recordings.size():
		races.append(RouteKit.prepare(recordings[index], rates[index]))
	var prepared: int = Time.get_ticks_usec()
	Kit.run_side_by_side(RouteKit.run_prepared.bind(races), races.size())
	var stepped: int = Time.get_ticks_usec()
	print("PROBE prepare_usec=%d side_by_side_usec=%d threads=%d" % [prepared - started,
			stepped - prepared, OS.get_processor_count()])
	for batch: int in [2, 4, 8]:
		var batch_races: Array[Dictionary] = []
		for index: int in recordings.size():
			batch_races.append(RouteKit.prepare(recordings[index], rates[index]))
		var from_batch: int = Time.get_ticks_usec()
		for first: int in range(0, batch_races.size(), batch):
			var part: Array[Dictionary] = batch_races.slice(first, first + batch)
			Kit.run_side_by_side(RouteKit.run_prepared.bind(part), part.size())
		print("PROBE batch=%d usec=%d" % [batch, Time.get_ticks_usec() - from_batch])
	for index: int in recordings.size():
		var one: Array[Dictionary] = [RouteKit.prepare(recordings[index], rates[index])]
		var from: int = Time.get_ticks_usec()
		RouteKit.run_prepared(0, one)
		print("PROBE alone script=%s rate=%d usec=%d" % [recordings[index].script_id,
				rates[index], Time.get_ticks_usec() - from])
	quit(0)
