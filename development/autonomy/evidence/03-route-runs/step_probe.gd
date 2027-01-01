extends SceneTree
## Measuring probe of task 03-route-runs (evidence only, not a test): one race of each committed
## script at 120 ticks/s, alone, three ways: the bare loop (the script player and the step only),
## the loop with `CleanFinishChecker.observe`, and `RouteRunKit.run_prepared` (the checker and the
## per-tick observation of the kit).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/step_probe.gd

const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")


func _initialize() -> void:
	RouteKit.course()
	for script_name: String in RouteKit.SCRIPTS:
		var recording: RaceInputScript = RouteKit.load_recording(script_name)
		var bare: int = _loop(recording, false)
		var checked: int = _loop(recording, true)
		var one: Array[Dictionary] = [RouteKit.prepare(recording, 120)]
		var from: int = Time.get_ticks_usec()
		RouteKit.run_prepared(0, one)
		var kit: int = Time.get_ticks_usec() - from
		print("STEP_PROBE script=%s bare_usec=%d checker_usec=%d kit_usec=%d" % [script_name,
				bare, checked, kit])
	quit(0)


func _loop(recording: RaceInputScript, with_checker: bool) -> int:
	var race: Dictionary = RouteKit.prepare(recording, 120)
	var simulation: RaceSimulation = race["simulation"]
	var checker: CleanFinishChecker = race["checker"]
	var race_setup: RaceSetup = race["setup"]
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var from: int = Time.get_ticks_usec()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		if with_checker:
			checker.observe(simulation, events)
	return Time.get_ticks_usec() - from
