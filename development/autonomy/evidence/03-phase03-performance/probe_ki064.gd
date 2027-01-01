extends SceneTree
## KI-064 check (task 03-phase03-performance; not a measurement): the Phase 01 race of the stress
## corridor (resources/benchmark/stress_race.tres) stepped twice side by side, once with the FLOW
## tunables of its file (now resources/flow/flow_config.tres) and once with `flow` null (the
## defaults of FlowConfig, as before the change), with the same recorded scripts. Prints the first
## tick whose state hashes differ (none expected) and the hash at the end.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/03-phase03-performance/probe_ki064.gd


func _initialize() -> void:
	var race: BenchStressRace = BenchStressRace.load_default()
	var with_file: RaceSimulation = RaceSimulation.new()
	var with_null: RaceSimulation = RaceSimulation.new()
	var setup_file: RaceSetup = race.make_setup(0)
	var setup_null: RaceSetup = race.make_setup(0)
	setup_null.flow = null
	if with_file.setup(setup_file) != OK or with_null.setup(setup_null) != OK:
		print("KI064_PROBE_ERROR the race cannot be set up")
		quit(1)
		return
	var players_file: Array[InputScriptPlayer] = []
	var players_null: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in race.scripts:
		players_file.append(InputScriptPlayer.new(recording, race.simulation,
				with_file.get_start_tick()))
		players_null.append(InputScriptPlayer.new(recording, race.simulation,
				with_null.get_start_tick()))
	var first_difference: int = -1
	var ticks: int = 0
	var inputs_file: Array[InputFrame] = []
	var inputs_null: Array[InputFrame] = []
	for step: int in with_file.get_limit_ticks():
		inputs_file.clear()
		inputs_null.clear()
		for player: InputScriptPlayer in players_file:
			player.write_frame(with_file.get_tick(), inputs_file)
		for player: InputScriptPlayer in players_null:
			player.write_frame(with_null.get_tick(), inputs_null)
		with_file.step(inputs_file)
		with_null.step(inputs_null)
		ticks += 1
		if first_difference < 0 and with_file.state_hash() != with_null.state_hash():
			first_difference = with_file.get_tick()
	print("KI064_PROBE flow_file=%s ticks=%d first_difference_tick=%d hash_file=%s hash_null=%s"
			% [race.flow.resource_path if race.flow != null else "null", ticks, first_difference,
			SimHash.to_hex(with_file.state_hash()), SimHash.to_hex(with_null.state_hash())])
	quit(0 if first_difference < 0 else 1)
