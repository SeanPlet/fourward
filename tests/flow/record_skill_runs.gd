extends SceneTree
## Records the safe and the skilled script of gate criterion G2 of the greybox course and writes
## them as data (docs/plans/PHASE_02.md section 4.2; docs/FLOW_SYSTEM.md section 18):
##   tools/dev/godot --headless -s res://tests/flow/record_skill_runs.gd
## One race of the pilot tests/flow/skill_run_pilot.gd per script at
## `SkillComparisonKit.RECORD_RATE` ticks per second, on the course data, the opportunities and the
## baseline tunables, without cards; its presses and its holds of E are stored with their race time
## in seconds in resources/maps/greybox_scripts/skill_safe.tres and skill_skilled.tres, beside the
## scripts of tests/race/record_scripts.gd and tests/flow/record_skill_recovery.gd. Each script is
## then played at each tick rate of the suites, twice; the tool prints the planned route of the
## skilled pilot (`SKILL_ROUTE`), one `SKILL_RUN` line per script and rate and a
## `SKILL_RUN_SUMMARY`, and exits 0 only if every run is clean by `CleanFinishChecker`, the
## repeat gives the same hashes, the safe script holds no E, presses no BOOST and starts no
## action inside a perfect window, 1 if
## not. The files are committed: the suites and tests/flow/skill_comparison.gd read them, not this
## tool. Run it again only when the course, the tunables, the pilot or the rules change on purpose,
## and say so in the evidence.

const Kit := preload("res://tests/race/race_kit.gd")
const Compare := preload("res://tests/flow/skill_comparison_kit.gd")
const Pilot := preload("res://tests/flow/skill_run_pilot.gd")


func _initialize() -> void:
	var failed: int = 0
	for script_name: String in Compare.SCRIPTS:
		var kind: Pilot.Kind = (Pilot.Kind.SAFE if script_name == Compare.SAFE_SCRIPT
				else Pilot.Kind.SKILLED)
		var recorded: Dictionary = Compare.record(kind, null, Pilot.PowerstepUse.CHAIN, script_name)
		var recording: RaceInputScript = recorded["recording"]
		if kind == Pilot.Kind.SKILLED:
			for step: Dictionary in recorded["plan"]:
				print("SKILL_ROUTE type=%d id=%d lane=%d target=%d reach=%s e=%s chain=%s" % [
						step["type"], step["id"], step["lane"], step["target"], step["reach"],
						step["e"], step["chain"]])
		var path: String = Kit.SCRIPT_FOLDER + script_name + ".tres"
		var saved: Error = ResourceSaver.save(recording, path)
		print("RECORDED %s entries=%d holds=%d saved=%s problems=%s" % [script_name,
				recording.entry_count(), recording.hold_count(), error_string(saved),
				recording.problems()])
		if saved != OK or not recording.problems().is_empty():
			failed += 1
		var loaded: RaceInputScript = Kit.load_recording(script_name)
		for rate: int in Kit.RATES:
			var first: Dictionary = Compare.play(loaded, rate)
			var second: Dictionary = Compare.play(loaded, rate)
			var problems: PackedStringArray = (first["problems"] as PackedStringArray).duplicate()
			var hashes: PackedInt64Array = first["hashes"]
			if hashes.size() < 2 or hashes != (second["hashes"] as PackedInt64Array):
				problems.append("the second run does not give the same state hashes")
			if kind == Pilot.Kind.SAFE:
				if (int(first["pressed_bits"]) & (InputFrame.POWERSTEP | InputFrame.BOOST)) != 0:
					problems.append("the safe script presses E or BOOST")
				if int(first["holds"]) != 0:
					problems.append("the safe script holds a bit")
				if not (first["window_starts"] as Array).is_empty():
					problems.append("starts inside a perfect window: %s" % [first["window_starts"]])
			var line: Dictionary = Compare.line_of(first)
			line.erase("hash_list")
			line["repeat_equal"] = hashes == (second["hashes"] as PackedInt64Array)
			line["problems"] = problems
			print("SKILL_RUN %s" % JSON.stringify(line, "", true, true))
			failed += 0 if problems.is_empty() else 1
	print("SKILL_RUN_SUMMARY scripts=%d rates=%d failed=%d" % [Compare.SCRIPTS.size(),
			Kit.RATES.size(), failed])
	quit(1 if failed > 0 else 0)
