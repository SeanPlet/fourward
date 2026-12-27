extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). For each recovery script of Phase 01
## and both rates, compares the snapshot before the first hit or fall that
## tests/flow/test_flow_crash.gd now makes (the latest kept snapshot of its first pass, restored
## and stepped on) with the one that it made before the task (a fresh race stepped there from its
## first tick, the code of HEAD copied below as `_old_snapshot_before`).
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/crash_snapshot_probe.gd

const Crash := preload("res://tests/flow/test_flow_crash.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")


func _initialize() -> void:
	var suite: Object = Crash.new()
	var same: int = 0
	var cases: int = 0
	for script_name: String in ["recovery_minor", "recovery_major", "recovery_fall"]:
		for rate: int in FlowKit.RATES:
			var recording: RaceInputScript = FlowKit.Kit.load_recording(script_name)
			var race_setup: RaceSetup = FlowKit.Kit.setup_for(recording, rate)
			var simulation: RaceSimulation = FlowKit.Kit.make_race(race_setup)
			var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
					simulation.get_start_tick())
			var kept: Dictionary[int, PackedByteArray] = {}
			var harm_tick: int = suite.call(&"_find_first_harm", simulation, player, kept)
			var started: int = Time.get_ticks_usec()
			var new_bytes: PackedByteArray = suite.call(&"_snapshot_before", simulation, player,
					kept, harm_tick)
			var new_usec: int = Time.get_ticks_usec() - started
			started = Time.get_ticks_usec()
			var old_bytes: PackedByteArray = _old_snapshot_before(suite, race_setup, recording,
					harm_tick)
			var old_usec: int = Time.get_ticks_usec() - started
			cases += 1
			if new_bytes == old_bytes and not new_bytes.is_empty():
				same += 1
			print("CRASH_SNAPSHOT script=%s rate=%d harm_tick=%d kept=%d bytes=%d equal=%s new_usec=%d old_usec=%d"
					% [script_name, rate, harm_tick, kept.size(), new_bytes.size(),
					new_bytes == old_bytes, new_usec, old_usec])
	print("CRASH_SNAPSHOT_PROBE cases=%d equal=%d" % [cases, same])
	quit(0 if same == cases else 1)


## `_snapshot_before` of tests/flow/test_flow_crash.gd at HEAD 1706b89.
func _old_snapshot_before(suite: Object, race_setup: RaceSetup, recording: RaceInputScript,
		harm_tick: int) -> PackedByteArray:
	var simulation: RaceSimulation = FlowKit.Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	while simulation.get_tick() < harm_tick:
		suite.call(&"_step_script", simulation, player, simulation.get_tick(), 0)
	return simulation.snapshot()
