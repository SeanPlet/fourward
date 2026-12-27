extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Times one race of the recorded script
## clean_01 at each rate three ways: `RaceKit.play` (the steps, the script player, the checker and
## the event list of tests/race/test_recorded_scripts.gd), the same steps with the player alone,
## and the same steps with the player and `copy_racer_to` alone: how much of a race of that suite
## is the simulation and how much is the test side.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/play_cost_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var recording: RaceInputScript = Kit.load_recording("clean_01")
	for rate: int in Kit.RATES:
		Kit.play(recording, rate)
		var started: int = Time.get_ticks_usec()
		var played: Dictionary = Kit.play(recording, rate)
		var play_usec: int = Time.get_ticks_usec() - started
		var checker: CleanFinishChecker = played["checker"]
		var bare: Dictionary = _bare(recording, rate, false)
		var copied: Dictionary = _bare(recording, rate, true)
		print("PLAY_COST rate=%d ticks=%d play_usec=%d steps_and_player_usec=%d with_copy_usec=%d setup_usec=%d hash=%s" % [
				rate, bare["ticks"], play_usec, bare["usec"], copied["usec"], bare["setup_usec"],
				checker.summary()["final_hash"]])
	quit(0)


func _bare(recording: RaceInputScript, rate: int, copy: bool) -> Dictionary:
	var started: int = Time.get_ticks_usec()
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var setup_usec: int = Time.get_ticks_usec() - started
	var inputs: Array[InputFrame] = []
	var racer: RacerState = RacerState.new()
	var ticks: int = 0
	while simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		if copy:
			simulation.copy_racer_to(recording.slot, racer)
		ticks += 1
	return {"usec": Time.get_ticks_usec() - started, "ticks": ticks, "setup_usec": setup_usec}
