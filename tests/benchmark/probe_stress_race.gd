extends SceneTree
## Tool (not a suite): prints the motion of the four racers of the stress race at given ticks, so
## that the frozen moment of the captures (scenario time 6.0 s) can be checked against the picture.
## Run: tools/dev/godot --headless -s res://tests/benchmark/probe_stress_race.gd
##      [-- --ticks=359,360]


func _initialize() -> void:
	var race: BenchStressRace = BenchStressRace.load_default()
	var ticks: PackedInt32Array = PackedInt32Array([360])
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--ticks="):
			ticks = PackedInt32Array()
			for part: String in argument.trim_prefix("--ticks=").split(","):
				ticks.append(part.to_int())
	var simulation: RaceSimulation = RaceSimulation.new()
	var setup: RaceSetup = race.make_setup(0)
	if simulation.setup(setup) != OK:
		print("PROBE setup failed")
		quit(1)
		return
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in race.scripts:
		players.append(InputScriptPlayer.new(recording, race.simulation,
				simulation.get_start_tick()))
	var state: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	var last: int = 0
	for target: int in ticks:
		while (simulation.get_tick() < target
				and simulation.get_tick() < simulation.get_limit_ticks()):
			inputs.clear()
			for player: InputScriptPlayer in players:
				player.write_frame(simulation.get_tick(), inputs)
			simulation.step(inputs)
		simulation.copy_state_to(state)
		last = state.tick
		for racer: RacerState in state.racers:
			var motion: MotionState = racer.motion
			print(("PROBE tick=%d slot=%d s=%.3f lateral=%.3f height=%.3f mode=%d low=%s"
					+ " lane_from=%d lane_to=%d speed=%.2f") % [state.tick, racer.slot, motion.s,
					motion.lateral, motion.height, motion.mode, motion.low_profile,
					motion.lane_from, motion.lane_to, motion.forward_speed])
	print("PROBE_DONE last_tick=%d" % last)
	quit(0)
