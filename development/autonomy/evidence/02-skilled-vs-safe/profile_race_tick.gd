extends SceneTree
## One-off measurement of task 02-skilled-vs-safe (evidence, not a suite): where the time of a
## scripted race goes. Plays clean_01 REPEATS times per rate in each mode and prints the mean msec
## per race: the steps alone, the steps with `copy_racer_to`, the steps with the state hash of
## every 60th tick, the steps with the overlap query of the checker, the steps with a
## `CleanFinishChecker`, and `Kit.play` (steps, checker, all events kept). It also prints the size
## of a snapshot and the mean cost of one `state_hash`, `snapshot` and `SimHash.hash_bytes`.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/profile_race_tick.gd

const Kit := preload("res://tests/race/race_kit.gd")
const REPEATS: int = 3
const HASH_REPEATS: int = 200
const MODES: PackedStringArray = [
	"steps", "steps_copy", "steps_hash", "steps_overlap", "steps_checker", "kit_play",
]


func _initialize() -> void:
	var recording: RaceInputScript = Kit.load_recording("clean_01")
	for rate: int in Kit.RATES:
		for mode: String in MODES:
			var started: int = Time.get_ticks_usec()
			for index: int in REPEATS:
				_race(recording, rate, mode)
			var msec: float = float(Time.get_ticks_usec() - started) / 1000.0 / float(REPEATS)
			print("PROFILE rate=%d mode=%s msec_per_race=%.1f" % [rate, mode, msec])
		_hash_cost(recording, rate)
	quit(0)


func _hash_cost(recording: RaceInputScript, rate: int) -> void:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	# Half the race: the ledger and the attempts hold what a race has in its middle.
	var middle: int = simulation.get_start_tick() + roundi(30.0 * float(rate))
	while simulation.get_tick() < middle:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
	var bytes: PackedByteArray = simulation.snapshot()
	var started: int = Time.get_ticks_usec()
	for index: int in HASH_REPEATS:
		simulation.state_hash()
	var hash_usec: float = float(Time.get_ticks_usec() - started) / float(HASH_REPEATS)
	started = Time.get_ticks_usec()
	for index: int in HASH_REPEATS:
		simulation.snapshot()
	var snapshot_usec: float = float(Time.get_ticks_usec() - started) / float(HASH_REPEATS)
	started = Time.get_ticks_usec()
	for index: int in HASH_REPEATS:
		SimHash.hash_bytes(bytes)
	var bytes_usec: float = float(Time.get_ticks_usec() - started) / float(HASH_REPEATS)
	print("PROFILE rate=%d snapshot_bytes=%d state_hash_usec=%.1f snapshot_usec=%.1f"
			% [rate, bytes.size(), hash_usec, snapshot_usec]
			+ " hash_bytes_usec=%.1f" % bytes_usec)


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
	var solids: Array[CollisionProxy] = []
	for proxy: CollisionProxy in race_setup.course.build_proxies():
		if not proxy.is_gap():
			solids.append(proxy)
	var field: HazardField = HazardField.new(solids, race_setup.config)
	var params: MovementParams = simulation.get_params()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		if mode == "steps_copy":
			simulation.copy_racer_to(recording.slot, racer)
		elif mode == "steps_hash":
			if simulation.get_tick() % CleanFinishChecker.HASH_INTERVAL_TICKS == 0:
				simulation.state_hash()
		elif mode == "steps_overlap":
			simulation.copy_racer_to(recording.slot, racer)
			var motion: MotionState = racer.motion
			field.overlap_at(motion.route_id, simulation.get_tick() - simulation.get_start_tick(),
					motion.s, motion.lateral, motion.height, 0.5 * params.racer_length,
					0.5 * params.racer_width, params.body_height(motion.low_profile))
		elif mode == "steps_checker":
			checker.observe(simulation, events)
