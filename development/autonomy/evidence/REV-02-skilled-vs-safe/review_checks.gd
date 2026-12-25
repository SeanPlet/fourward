extends SceneTree
## Reviewer check of REV-02-skilled-vs-safe (read-only; writes nothing).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-skilled-vs-safe/review_checks.gd
## 1. Plays each committed G2 script at 60 and 120 ticks/s and prints every record of the skill
##    action validator (opportunity, outcome, reason, start tick, last safe tick) with the offset
##    `last_safe_tick - start_tick` against the perfect window (inside iff offset < window ticks).
##    Prints the smallest offset of the safe script per rate.
## 2. Records the skilled and the safe pilot in memory (as record_skill_runs.gd does) and compares
##    the tick that each time maps to at 60 and at 120 ticks/s with the committed .tres file.

const Kit := preload("res://tests/race/race_kit.gd")
const Compare := preload("res://tests/flow/skill_comparison_kit.gd")
const Pilot := preload("res://tests/flow/skill_run_pilot.gd")


func _initialize() -> void:
	for script_name: String in Compare.SCRIPTS:
		var recording: RaceInputScript = Kit.load_recording(script_name)
		for rate: int in Kit.RATES:
			_validator_records(recording, rate)
	for script_name: String in Compare.SCRIPTS:
		var kind: Pilot.Kind = (Pilot.Kind.SAFE if script_name == Compare.SAFE_SCRIPT
				else Pilot.Kind.SKILLED)
		var recorded: Dictionary = Compare.record(kind, null, Pilot.PowerstepUse.CHAIN, script_name)
		var memory: RaceInputScript = recorded["recording"]
		var disk: RaceInputScript = Kit.load_recording(script_name)
		for rate: int in Kit.RATES:
			var diffs: int = 0
			var half_ties: int = 0
			var lists: Array = [
				["press", memory.times_seconds, disk.times_seconds, memory.pressed],
				["hold_from", memory.hold_from_seconds, disk.hold_from_seconds, memory.hold_bits],
				["hold_until", memory.hold_until_seconds, disk.hold_until_seconds, memory.hold_bits],
			]
			for entry: Array in lists:
				var mem_times: PackedFloat64Array = entry[1]
				var disk_times: PackedFloat64Array = entry[2]
				var bits: PackedInt32Array = entry[3]
				if mem_times.size() != disk_times.size():
					print("TICKMAP_SIZE %s %s rate=%d memory=%d disk=%d" % [script_name, entry[0],
							rate, mem_times.size(), disk_times.size()])
					diffs += 1
					continue
				for index: int in mem_times.size():
					var exact: float = mem_times[index] * float(rate)
					if absf(exact - floorf(exact) - 0.5) < 0.000001:
						half_ties += 1
					var tick_memory: int = roundi(mem_times[index] * float(rate))
					var tick_disk: int = roundi(disk_times[index] * float(rate))
					if tick_memory != tick_disk:
						diffs += 1
						print("TICKMAP_DIFF %s %s[%d] bits=%d rate=%d memory=%s disk=%s"
								% [script_name, entry[0], index, bits[index], rate,
								String.num(mem_times[index], 17), String.num(disk_times[index], 17)]
								+ " memory_x_rate=%s disk_x_rate=%s tick_memory=%d tick_disk=%d"
								% [String.num(mem_times[index] * float(rate), 17),
								String.num(disk_times[index] * float(rate), 17), tick_memory,
								tick_disk])
			print("TICKMAP_SUMMARY %s rate=%d half_tick_times=%d tick_differences=%d" % [
					script_name, rate, half_ties, diffs])
	quit(0)


func _validator_records(recording: RaceInputScript, rate: int) -> void:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
	var window: int = race_setup.config.seconds_to_ticks(
			simulation.get_flow_config().perfect_window_seconds)
	var smallest: int = 1000000
	var records: int = 0
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.opportunity_id < 0 or entry.start_tick < 0:
			continue
		records += 1
		var offset: int = -1
		if entry.last_safe_tick >= 0:
			offset = entry.last_safe_tick - entry.start_tick
			smallest = mini(smallest, offset)
		print("VALIDATOR %s rate=%d opp=%d outcome=%s reason=%s start=%d last_safe=%d"
				% [String(recording.script_id), rate, entry.opportunity_id, entry.outcome,
				entry.reason, entry.start_tick, entry.last_safe_tick]
				+ " offset=%d window=%d inside=%s" % [offset, window,
				str(offset >= 0 and offset < window)])
	print("VALIDATOR_SUMMARY %s rate=%d records=%d smallest_offset=%d window=%d dropped=%d"
			% [String(recording.script_id), rate, records, smallest, window,
			simulation.get_skill_log_dropped()])
