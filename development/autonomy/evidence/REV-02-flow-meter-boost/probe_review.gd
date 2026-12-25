extends SceneTree
## Independent probe of reviewer REV-02-flow-meter-boost (read-only use of project code).
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-flow-meter-boost/probe_review.gd
## P1 (AC9): plays the 14 greybox scripts at 60 and 120 ticks/s; prints finish tick and fraction;
##   hashes the final state in the version-1 layout (Phase 01, without FLOW) and compares it with
##   the OLD pins of HEAD; compares the v2 hash with the NEW pins; counts FLOW events and log records.
## P2 (AC5): Overdrive pressed every tick vs pressed once: speed of every tick and final hash equal.
## P3 (AC4/AC6/AC8): seeded fuzz of grants and BOOST presses; invariants and a repeat for determinism.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")

const OLD: Dictionary = {
	60: {
		"clean_01": "23abd347a94d1d27", "clean_02": "66782f5c00fb5108",
		"clean_03": "66782f5c00fb5108", "clean_04": "400ce517152ac8ad",
		"clean_05": "772d7d0535dd12fb", "clean_06": "6fc88bcfbbf6a706",
		"clean_07": "63771fbae7ed0387", "clean_08": "1600036b8d4fce03",
		"clean_09": "1752a8da8b33681f", "clean_10": "1bae848fb88b7d61",
		"clean_18": "0043a39cbb6ac7fe", "recovery_minor": "6d8ebaf863229e95",
		"recovery_major": "647a612a66662744", "recovery_fall": "56634ed55c344d72",
	},
	120: {
		"clean_01": "4dc96471fd73d8bd", "clean_02": "7d38f52c9a69e06c",
		"clean_03": "7d38f52c9a69e06c", "clean_04": "63ef361fb6306bc5",
		"clean_05": "32caf674988faa3c", "clean_06": "6bfe5637f3b85337",
		"clean_07": "18b66e1aaff86f89", "clean_08": "66765d455d568798",
		"clean_09": "6c0facc31cd0326d", "clean_10": "71c5cd5fab31eae6",
		"clean_18": "32fb04b1a9c9de5d", "recovery_minor": "57b31f73b647d8f4",
		"recovery_major": "1be09dfdf79bdfda", "recovery_fall": "2ed8b470eb27412e",
	},
}
const NEW: Dictionary = {
	60: {
		"clean_01": "1ce34dc4c04bd447", "clean_02": "51c7598295bb6d16",
		"clean_03": "51c7598295bb6d16", "clean_04": "5efae06c77a3e51a",
		"clean_05": "283dc6fdc6fbfda2", "clean_06": "3d848358429293ea",
		"clean_07": "6df955b2f5eb876f", "clean_08": "4f1611b41f5c6455",
		"clean_09": "10c516142b9be995", "clean_10": "7e0cdf0a9c80a1ca",
		"clean_18": "3512d18be06539dd", "recovery_minor": "42eefd5170b85b00",
		"recovery_major": "6f9c97744e22beaa", "recovery_fall": "7d27b39c003405ad",
	},
	120: {
		"clean_01": "7dcd4ab95a033868", "clean_02": "6c42eb8e28c72418",
		"clean_03": "6c42eb8e28c72418", "clean_04": "63752d0b7b34562b",
		"clean_05": "0ee6a1c0468ef2ee", "clean_06": "3bd8df12fd66f205",
		"clean_07": "22a924f6f01b3890", "clean_08": "0c91317c0bd9e6e7",
		"clean_09": "167bc4a5950a9acf", "clean_10": "641e7c8cafcdf04d",
		"clean_18": "1a6dffbd9b7f310b", "recovery_minor": "5f10216481e71e04",
		"recovery_major": "564b6989ed88dba2", "recovery_fall": "646c51eea7f11f97",
	},
}

var _failures: int = 0


func _initialize() -> void:
	_probe_scripts()
	_probe_overdrive_spam()
	_probe_fuzz()
	print("PROBE_SUMMARY failures=%d" % _failures)
	quit(0 if _failures == 0 else 1)


func _expect(condition: bool, text: String) -> void:
	if not condition:
		_failures += 1
		print("PROBE_FAIL %s" % text)


func _probe_scripts() -> void:
	var names: PackedStringArray = Kit.CLEAN_SCRIPTS.duplicate()
	names.append(Kit.FAST_SCRIPT)
	names.append_array(Kit.RECOVERY_SCRIPTS)
	for rate: int in [60, 120]:
		for script_name: String in names:
			var recording: RaceInputScript = Kit.load_recording(script_name)
			var result: Dictionary = Kit.play(recording, rate)
			var simulation: RaceSimulation = result["simulation"]
			var events: Array = result["events"]
			var state: RaceState = RaceState.new()
			simulation.copy_state_to(state)
			var racer: RacerState = state.racers[0]
			var v1: String = SimHash.to_hex(SimHash.hash_bytes(_version_1_bytes(state)))
			var v2: String = SimHash.to_hex(simulation.state_hash())
			var flow_events: int = 0
			for event: RaceEvent in events:
				if RaceEvents.FLOW_TYPES.has(event.type):
					flow_events += 1
			var log_size: int = simulation.get_skill_log().size()
			print("P1 script=%s rate=%d finish_tick=%d finish_fraction=%.15f v1_hash=%s old_pin=%s v2_hash=%s new_pin=%s flow_events=%d log=%d meter=%d ledger=%d"
					% [script_name, rate, racer.finish_tick, racer.finish_fraction, v1,
					OLD[rate][script_name], v2, NEW[rate][script_name], flow_events, log_size,
					racer.flow.meter, racer.flow.ledger_keys.size()])
			_expect(v1 == OLD[rate][script_name], "P1 v1 hash %s %d" % [script_name, rate])
			_expect(v2 == NEW[rate][script_name], "P1 v2 hash %s %d" % [script_name, rate])
			_expect(flow_events == 0 and log_size == 0, "P1 no FLOW %s %d" % [script_name, rate])
			if Kit.CLEAN_SCRIPTS.has(script_name):
				_expect(racer.finish_tick == (3794 if rate == 60 else 7589),
						"P1 finish tick %s %d" % [script_name, rate])


func _probe_overdrive_spam() -> void:
	for rate: int in [60, 120]:
		var config: SimulationConfig = Kit.load_simulation(rate)
		var duration: int = config.seconds_to_ticks(1.8)
		var cooldown: int = config.seconds_to_ticks(0.5)
		var spammed: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		var clean: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		FlowKit.set_flow(spammed, 0, 100, 3)
		FlowKit.set_flow(clean, 0, 100, 3)
		var start: int = spammed.get_tick()
		var differences: int = 0
		var highest: float = 0.0
		for tick: int in range(start, start + duration + cooldown + 5):
			FlowKit.step_pressed(spammed, 0, InputFrame.BOOST)
			FlowKit.step_pressed(clean, 0, InputFrame.BOOST if tick == start else 0)
			var a: float = FlowKit.racer(spammed).motion.forward_speed
			var b: float = FlowKit.racer(clean).motion.forward_speed
			differences += 1 if a != b else 0
			highest = maxf(highest, a)
		var same_hash: bool = spammed.state_hash() == clean.state_hash()
		var refused: int = FlowKit.records(spammed, SkillLog.OUTCOME_REFUSED).size()
		print("P2 rate=%d speed_differences=%d same_hash=%s highest=%.6f refused_presses=%d"
				% [rate, differences, same_hash, highest, refused])
		_expect(differences == 0 and same_hash, "P2 Overdrive spam at %d" % rate)
		_expect(absf(highest - 15.0) < 0.000001, "P2 Overdrive target 15 m/s at %d" % rate)


func _probe_fuzz() -> void:
	for rate: int in [60, 120]:
		var violations: Dictionary[String, int] = {
			"speed": 0, "meter": 0, "grace": 0, "group_cap": 0, "launch_cap": 0, "dup_key": 0,
			"boost_state": 0, "determinism": 0,
		}
		var ticks: int = Kit.load_simulation(rate).seconds_to_ticks(1.0)
		for sequence: int in 100:
			var hashes: Array[int] = []
			for repeat: int in 2:
				var generator: RandomNumberGenerator = RandomNumberGenerator.new()
				generator.seed = 77001 + 1000 * rate + sequence
				var scale: float = [0.9, 1.0, 1.3, 1.5][generator.randi_range(0, 3)]
				var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]),
						null, PackedFloat64Array([scale]))
				FlowKit.set_flow(simulation, 0, generator.randi_range(0, 100),
						generator.randi_range(0, 13))
				var view: RaceState = RaceState.new()
				for index: int in ticks:
					var draw: int = generator.randi_range(0, 9)
					if draw >= 6:
						var opportunity: int = generator.randi_range(0, 40)
						var base: int = generator.randi_range(0, 30)
						@warning_ignore("integer_division")
						var group: int = opportunity / 3
						var event: SkillEvent = (FlowKit.launch(0, opportunity, base, group)
								if group % 2 == 0 else FlowKit.hazard(0, opportunity, base, group))
						simulation.submit_skill_event(0, event)
					FlowKit.step_pressed(simulation, 0, InputFrame.BOOST if draw == 0 else 0)
					simulation.copy_state_to(view)
					var flow: FlowComponent = view.racers[0].flow
					violations["speed"] += 1 if view.racers[0].motion.forward_speed > 18.0 else 0
					violations["meter"] += 1 if flow.meter < 0 or flow.meter > 100 else 0
					violations["grace"] += 1 if (flow.combo_count > 0) != (flow.grace_ticks_left > 0) else 0
					var keys: Dictionary[int, bool] = {}
					for key: int in flow.ledger_keys:
						violations["dup_key"] += 1 if keys.has(key) else 0
						keys[key] = true
					for group_state: RewardGroup in flow.groups:
						violations["group_cap"] += 1 if group_state.credited_flow > 40 else 0
						if group_state.kind == RewardGroup.Kind.LAUNCH:
							violations["launch_cap"] += (1 if group_state.credited_flow
									> 25 * group_state.multiplier else 0)
					var active: bool = flow.boost.kind != BoostState.Kind.NONE
					violations["boost_state"] += (1 if (active and (flow.boost.ticks_left <= 0
							or flow.boost.cooldown_ticks_left != 0)) else 0)
				hashes.append(simulation.state_hash())
			violations["determinism"] += 1 if hashes[0] != hashes[1] else 0
		print("P3 rate=%d sequences=100 ticks_each=%d violations=%s" % [rate, ticks, violations])
		for name: String in violations:
			_expect(violations[name] == 0, "P3 %s at %d" % [name, rate])


## The bytes of a snapshot in the layout of version 1 (Phase 01, HEAD): racers without FLOW.
func _version_1_bytes(state: RaceState) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(1)
	writer.write_s64(state.match_id)
	writer.write_s64(state.race_id)
	writer.write_s64(state.tick)
	writer.write_u8(state.phase)
	writer.write_s64(state.start_tick)
	writer.write_s64(state.next_event_id)
	writer.write_s32(state.racers.size())
	for racer: RacerState in state.racers:
		writer.write_s64(racer.slot)
		racer.motion.write_to(writer)
		writer.write_s64(racer.stage_index)
		writer.write_f64(racer.stage_progress)
		writer.write_s64(racer.stage_entry_tick)
		writer.write_s64(racer.checkpoints_passed)
		writer.write_bool(racer.finished)
		writer.write_s64(racer.finish_tick)
		writer.write_f64(racer.finish_fraction)
		writer.write_bool(racer.did_not_finish)
	writer.write_s32(state.ranking.size())
	for slot: int in state.ranking:
		writer.write_s64(slot)
	return writer.to_bytes()
