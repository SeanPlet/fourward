extends SceneTree
## One-off measurement of task 02-skilled-vs-safe (evidence, not a suite): where the time of a
## scripted race goes. Plays clean_01 at 120 ticks per second REPEATS times in each mode and prints
## the mean msec per race: the steps alone, the steps with `copy_racer_to`, the steps with a
## `CleanFinishChecker`, and `Kit.play` (steps, checker, all events kept).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/profile_race_tick.gd

const Kit := preload("res://tests/race/race_kit.gd")
const REPEATS: int = 5


func _initialize() -> void:
	var recording: RaceInputScript = Kit.load_recording("clean_01")
	for rate: int in Kit.RATES:
		for mode: String in ["steps", "steps_copy", "steps_checker", "kit_play"]:
			var started: int = Time.get_ticks_usec()
			for index: int in REPEATS:
				_race(recording, rate, mode)
			var msec: float = float(Time.get_ticks_usec() - started) / 1000.0 / float(REPEATS)
			print("PROFILE rate=%d mode=%s msec_per_race=%.1f" % [rate, mode, msec])
	quit(0)


func _race(recording: RaceInputScript, rate: int, mode: String) -> void:
	if mode == "kit_play":
		Kit.play(recording, rate)
		return
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var racer: RacerState = RacerState.new()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		if mode == "steps_copy":
			simulation.copy_racer_to(recording.slot, racer)
		elif mode == "steps_checker":
			checker.observe(simulation, events)
