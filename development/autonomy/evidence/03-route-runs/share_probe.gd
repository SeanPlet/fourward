extends SceneTree
## Measuring probe of task 03-route-runs (evidence only, not a test): is the slow side-by-side
## stepping of tests/track_generation/test_route_runs.gd (about 930 ms for eight races whose
## slowest takes about 340 ms alone) caused by the data that the eight races share? Steps the
## eight races of the default run side by side three ways, twice each:
##   shared: as `RouteRunKit.play_all` (one assembled course for all eight);
##   course: each race with its own deep copy of the course (`DEEP_DUPLICATE_ALL`);
##   all: each race with its own deep copies of the course, the movement and the tick settings.
## Prints the time of the copies and of the stepping, and whether every finish tick, fraction, hash
## at the finish and hash digest equals that of the shared way.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/share_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const WAYS: PackedStringArray = ["shared", "course", "all", "shared", "course", "all"]


func _initialize() -> void:
	RouteKit.course()
	var reference: Array[Dictionary] = []
	for way: String in WAYS:
		var recordings: Array[RaceInputScript] = []
		var rates: PackedInt32Array = PackedInt32Array()
		for script_name: String in RouteKit.SCRIPTS:
			for rate: int in Kit.RATES:
				recordings.append(RouteKit.load_recording(script_name))
				rates.append(rate)
		var started: int = Time.get_ticks_usec()
		var races: Array[Dictionary] = []
		for index: int in recordings.size():
			races.append(_prepare(recordings[index], rates[index], way))
		var prepared: int = Time.get_ticks_usec()
		Kit.run_side_by_side(RouteKit.run_prepared.bind(races), races.size())
		var stepped: int = Time.get_ticks_usec()
		var facts: Array[Dictionary] = []
		for race: Dictionary in races:
			facts.append(race["facts"])
		if reference.is_empty():
			reference = facts
		var same: bool = true
		for index: int in facts.size():
			for key: String in ["finish_tick", "finish_fraction", "final_hash", "hash_digest"]:
				same = same and facts[index][key] == reference[index][key]
		print("SHARE_PROBE way=%s prepare_usec=%d side_by_side_usec=%d same_finishes=%s" % [way,
				prepared - started, stepped - prepared, same])
	quit(0)


func _prepare(recording: RaceInputScript, rate: int, way: String) -> Dictionary:
	var race_setup: RaceSetup = RouteKit.setup_for(recording, rate)
	if way != "shared":
		race_setup.course = race_setup.course.duplicate_deep(Resource.DEEP_DUPLICATE_ALL) as RaceCourse
	if way == "all":
		race_setup.movement = (race_setup.movement.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
				as MovementConfig)
		race_setup.config = (race_setup.config.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
				as SimulationConfig)
	return {"recording": recording, "rate": rate, "setup": race_setup,
			"simulation": Kit.make_race(race_setup),
			"checker": CleanFinishChecker.new(race_setup, recording.slot)}
