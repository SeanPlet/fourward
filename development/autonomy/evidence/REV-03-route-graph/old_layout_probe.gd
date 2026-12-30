extends SceneTree
## Reviewer probe of REV-03-route-graph for acceptance criterion AC6 (the regression anchor). It
## changes no project file and is no test of the project.
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-route-graph/old_layout_probe.gd
##
## Task 03-route-graph re-pinned 44 race hashes because the snapshot gained a field
## (`RacerState.mapped_progress`) and its version went from 5 to 6. A changed hash alone cannot
## show that nothing else moved. This probe plays the 14 scripts of Phase 01 and the three skill
## scripts of Phase 02 on the code under review, at 60 and 120 ticks per second, and writes the
## state at the finish twice: in the layout of version 6 (as a self-check: these bytes must be
## the bytes of `RaceSimulation.snapshot()` and their hash the NEW pin) and in the layout of
## version 5 (label 5, no mapped progress). The hash of the version 5 bytes must be the OLD pin,
## the value committed at HEAD before the task: then every byte of the state other than the new
## field and the version is the one of before the task.
##
## Exit code 0 if every line holds, 1 otherwise. The lines are printed and written to
## old_layout_probe.txt beside this file.

const Kit := preload("res://tests/race/race_kit.gd")

const OUT_PATH: String = ("res://development/autonomy/evidence/REV-03-route-graph/"
		+ "old_layout_probe.txt")
## The pins before the task: the values of the files at HEAD 0d2fab8 (the removed lines of
## `git diff HEAD -- tests/`), per rate and script.
const OLD_PINS: Dictionary[int, Dictionary] = {
	60: {
		"clean_01": "5bf99f830121033b", "clean_02": "1d14a8b930b40b5e",
		"clean_03": "16afa0d14374fc52", "clean_04": "389a67b085e59260",
		"clean_05": "6ff6a463f83d12d7", "clean_06": "15c248c7cb67aeca",
		"clean_07": "0c62edef116b2367", "clean_08": "72531e7715607686",
		"clean_09": "1dc35ee440c8a2f8", "clean_10": "013ab044684fedc8",
		"clean_18": "4e71ac140a868027", "recovery_minor": "23cedce4e5a354cc",
		"recovery_major": "5d371487ee8da694", "recovery_fall": "1eec8dcfdae251ee",
		"recovery_skill": "277fac59d9caaccb", "skill_safe": "1eaa28e77639e601",
		"skill_skilled": "066966f02f83f9b3",
	},
	120: {
		"clean_01": "5cfbcbd39b287b6d", "clean_02": "2b0a67e44afe24fb",
		"clean_03": "35dcb9d5d67f7294", "clean_04": "595a05b3ca9eb6be",
		"clean_05": "03456234d114ef9e", "clean_06": "0c64d85c8820f598",
		"clean_07": "60a2ee556d075399", "clean_08": "4f03067096ea586e",
		"clean_09": "26ab967caf583f23", "clean_10": "419efc4e05b2c5b5",
		"clean_18": "611b06cbbfd28460", "recovery_minor": "7cb8402eeb6aaee6",
		"recovery_major": "192dadedd34cc362", "recovery_fall": "12d3cb77b2fed570",
		"recovery_skill": "663faa43474a5ca7", "skill_safe": "4d840a1989cc141a",
		"skill_skilled": "4e1006288edd1ca3",
	},
}
## The pins of the tree under review (the added lines of the same diff).
const NEW_PINS: Dictionary[int, Dictionary] = {
	60: {
		"clean_01": "5c7db2970edf610a", "clean_02": "4d3579c729f4946f",
		"clean_03": "57d4e81ee966fce9", "clean_04": "6d9ec44b4bad8587",
		"clean_05": "25d2627a834ab3e2", "clean_06": "351cb3d22016b59d",
		"clean_07": "43b2573e4577ebab", "clean_08": "397b147bca65defc",
		"clean_09": "5af23d6ee1524f19", "clean_10": "74bc7419ca637fde",
		"clean_18": "281a51d9341346e3", "recovery_minor": "1d5a885b80804448",
		"recovery_major": "2b085fef059d9c86", "recovery_fall": "1f99b6f7d497c4b3",
		"recovery_skill": "61913ac744d19124", "skill_safe": "66aa3c3adaa491a8",
		"skill_skilled": "5f1e3e07ae79aec6",
	},
	120: {
		"clean_01": "7b22b01bfb47f886", "clean_02": "68be0528332af4fa",
		"clean_03": "0a50fa78b781739d", "clean_04": "29f629738aaea5fa",
		"clean_05": "1e89f5dee50a68a7", "clean_06": "47d2c4c2f5dbaf40",
		"clean_07": "6bef5f83fe593ebe", "clean_08": "2e0feae56aac183a",
		"clean_09": "3fd4e90b97b41c60", "clean_10": "5c44fd8346a77c50",
		"clean_18": "7e55ec068c1b5e8d", "recovery_minor": "6f2e815e1f088cae",
		"recovery_major": "33b3b05faaea12f3", "recovery_fall": "4b68647f96c12d2c",
		"recovery_skill": "6ff830e5f25e40e7", "skill_safe": "6e0664c7d2033826",
		"skill_skilled": "1cfb1a9f58b2c360",
	},
}
## The finish tick and fraction of every script per rate: `FINISHES` of
## tests/race/test_recorded_scripts.gd and of tests/flow/test_recovery_with_flow.gd and `PINS` of
## tests/flow/test_skilled_vs_safe.gd, none of which the task changed. "clean" is clean_01 to 10.
const FINISHES: Dictionary[int, Dictionary] = {
	60: {
		"clean": [3794, 0.537312303970785], "clean_18": [2594, 0.6932809355639913],
		"recovery_minor": [3801, 0.57138999135803], "recovery_major": [3881, 0.805968455983178],
		"recovery_fall": [3942, 0.537312303927584], "recovery_skill": [3932, 0.537312303927584],
		"skill_safe": [3794, 0.537312303970785], "skill_skilled": [3442, 0.780780945548513],
	},
	120: {
		"clean": [7589, 0.0652886996249287], "clean_18": [5189, 0.3778992511191939],
		"recovery_minor": [7603, 0.12940349855054378],
		"recovery_major": [7762, 0.5979330500495966],
		"recovery_fall": [7884, 0.06528869961810749],
		"recovery_skill": [7864, 0.06528869961810749],
		"skill_safe": [7589, 0.0652886996249287], "skill_skilled": [6885, 0.8440775067232819],
	},
}

var _lines: PackedStringArray = PackedStringArray()
var _failed: int = 0
var _runs: int = 0


func _initialize() -> void:
	var names: PackedStringArray = Kit.CLEAN_SCRIPTS.duplicate()
	names.append(Kit.FAST_SCRIPT)
	names.append_array(Kit.RECOVERY_SCRIPTS)
	names.append(Kit.SKILL_RECOVERY_SCRIPT)
	names.append_array(Kit.SKILL_RUN_SCRIPTS)
	_line("OLD_LAYOUT_PROBE snapshot_version=%d scripts=%d rates=%s" % [
			RaceSimulation.SNAPSHOT_VERSION, names.size(), Kit.RATES])
	for rate: int in Kit.RATES:
		for script_name: String in names:
			_probe(script_name, rate)
	_line("OLD_LAYOUT_SUMMARY runs=%d failed=%d verdict=%s" % [_runs, _failed,
			"pass" if _failed == 0 else "fail"])
	var file: FileAccess = FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if file == null:
		print("OLD_LAYOUT_ERROR cannot write %s" % OUT_PATH)
		quit(2)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	quit(0 if _failed == 0 else 1)


## One race of one script at one rate, and what its state at the finish hashes to in both layouts.
func _probe(script_name: String, rate: int) -> void:
	_runs += 1
	var recording: RaceInputScript = Kit.load_recording(script_name)
	if recording == null:
		_fail("%s at %d: the script does not load" % [script_name, rate])
		return
	var played: Dictionary[String, Variant] = Kit.play(recording, rate)
	var simulation: RaceSimulation = played["simulation"]
	var state: RaceState = Kit.read_state(simulation)
	var racer: RacerState = state.racers[0]
	var now: PackedByteArray = _layout_bytes(state, 6)
	var before: PackedByteArray = _layout_bytes(state, 5)
	var new_hash: String = SimHash.to_hex(SimHash.hash_bytes(now))
	var old_hash: String = SimHash.to_hex(SimHash.hash_bytes(before))
	var new_pin: String = NEW_PINS[rate][script_name]
	var old_pin: String = OLD_PINS[rate][script_name]
	var row: String = "clean" if Kit.CLEAN_SCRIPTS.has(script_name) else script_name
	var finish: Array = FINISHES[rate][row]
	var finish_tick: int = finish[0]
	var finish_fraction: float = finish[1]
	var holds: bool = true
	# The self-check of the probe: its writer gives the bytes of the race in the layout of now.
	if now != simulation.snapshot():
		holds = false
		_fail("%s at %d: the layout 6 bytes of the probe are not the snapshot" % [script_name,
				rate])
	if new_hash != new_pin or SimHash.to_hex(simulation.state_hash()) != new_pin:
		holds = false
		_fail("%s at %d: layout 6 hash %s, new pin %s" % [script_name, rate, new_hash, new_pin])
	if now.size() - before.size() != 8 * state.racers.size():
		holds = false
		_fail("%s at %d: the layouts differ by %d bytes" % [script_name, rate,
				now.size() - before.size()])
	# The proof: without the new field and under the old label the bytes hash to the old pin.
	if old_hash != old_pin:
		holds = false
		_fail("%s at %d: layout 5 hash %s, old pin %s" % [script_name, rate, old_hash, old_pin])
	if (not racer.finished or racer.finish_tick != finish_tick
			or racer.finish_fraction != finish_fraction):
		holds = false
		_fail("%s at %d: finished %s at tick %d + %s, expected %d + %s" % [script_name, rate,
				racer.finished, racer.finish_tick, racer.finish_fraction, finish_tick,
				finish_fraction])
	# On a course of one route the new field is the position of the racer.
	if racer.motion.route_id != 0 or racer.mapped_progress != racer.motion.s:
		holds = false
		_fail("%s at %d: route %d, mapped progress %s, position %s" % [script_name, rate,
				racer.motion.route_id, racer.mapped_progress, racer.motion.s])
	_line(("OLD_LAYOUT_RUN script=%s rate=%d finish_tick=%d finish_fraction=%s layout6=%s"
			+ " new_pin=%s layout5=%s old_pin=%s bytes6=%d bytes5=%d holds=%s") % [script_name,
			rate, racer.finish_tick, racer.finish_fraction, new_hash, new_pin, old_hash, old_pin,
			now.size(), before.size(), holds])


## The bytes of a snapshot of `state` in the layout of version 6, or of version 5, which has no
## mapped progress behind the progress inside the stage; the version field is the layout.
func _layout_bytes(state: RaceState, layout: int) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(layout)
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
		if layout >= 6:
			writer.write_f64(racer.mapped_progress)
		writer.write_s64(racer.stage_entry_tick)
		writer.write_s64(racer.checkpoints_passed)
		writer.write_bool(racer.finished)
		writer.write_s64(racer.finish_tick)
		writer.write_f64(racer.finish_fraction)
		writer.write_bool(racer.did_not_finish)
		racer.flow.write_to(writer)
		racer.skills.write_to(writer)
		racer.launch.write_to(writer)
	writer.write_s32(state.ranking.size())
	for slot: int in state.ranking:
		writer.write_s64(slot)
	return writer.to_bytes()


func _line(text: String) -> void:
	_lines.append(text)
	print(text)


func _fail(text: String) -> void:
	_failed += 1
	_line("OLD_LAYOUT_FAIL %s" % text)
