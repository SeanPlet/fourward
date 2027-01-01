extends SceneTree
## Records the four scripts of gate criterion G1 of the Phase 03 course and writes them as data
## (docs/plans/PHASE_03.md section 4.1; docs/BALANCE_NOTES.md "Are routes meaningful?"):
##   tools/dev/godot --headless -s res://tests/track_generation/record_route_runs.gd
## One race of the pilot tests/track_generation/route_run_pilot.gd per script at
## `RouteRunKit.RECORD_RATE` ticks per second, on the course data and the baseline tunables, without
## cards; its presses and its holds of E are stored with their race time in seconds in
## resources/maps/phase03_scripts/ (`RouteRunKit.SCRIPTS`). Each script is then read back and played
## at each tick rate of the suites, twice. The tool prints the planned steps of the technical
## pilots (`ROUTE_PLAN`), one `ROUTE_RUN` line per script and rate, and `ROUTE_RUN_VERDICT`, the
## verdict of plan section 4.1 (`RouteRunKit.judge`); it exits 0 only if that verdict passes and
## every file was written, 1 if not. The files are committed: the suites and
## tests/track_generation/route_comparison.gd read them, not this tool. Run it again only when the
## course, the tunables, the pilot or the rules change on purpose, and say so in the evidence.

const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const Pilot := preload("res://tests/track_generation/route_run_pilot.gd")


func _initialize() -> void:
	var failed: int = 0
	var runs: Dictionary = {}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RouteKit.SCRIPT_FOLDER))
	for script_name: String in RouteKit.SCRIPTS:
		var recorded: Dictionary = RouteKit.record(script_name)
		var recording: RaceInputScript = recorded["recording"]
		var pilot: Pilot = recorded["pilot"]
		for step: Dictionary in pilot.plans():
			print("ROUTE_PLAN %s type=%d id=%d lane=%d target=%d reach=%s e=%s chain=%s" % [
					script_name, step["type"], step["id"], step["lane"], step["target"],
					step["reach"], step.get("e", false), step.get("chain", false)])
		var path: String = RouteKit.SCRIPT_FOLDER + script_name + ".tres"
		var saved: Error = ResourceSaver.save(recording, path)
		print("RECORDED %s entries=%d holds=%d ignored=%s saved=%s problems=%s" % [script_name,
				recording.entry_count(), recording.hold_count(), pilot.ignored_ids(),
				error_string(saved), recording.problems()])
		if saved != OK or not recording.problems().is_empty():
			failed += 1
			continue
		var loaded: RaceInputScript = RouteKit.load_recording(script_name)
		var by_rate: Dictionary = {}
		for rate: int in Kit.RATES:
			var first: Dictionary = RouteKit.play(loaded, rate)
			var second: Dictionary = RouteKit.play(loaded, rate)
			by_rate[rate] = [first, second]
			var line: Dictionary = RouteKit.line_of(first)
			line.erase("hash_list")
			line["repeat_equal"] = ((first["hashes"] as PackedInt64Array)
					== (second["hashes"] as PackedInt64Array))
			line["run_problems"] = RouteKit.run_problems(first)
			print("ROUTE_RUN %s" % JSON.stringify(line, "", true, true))
		runs[script_name] = by_rate
	var verdict: Dictionary = RouteKit.judge(runs)
	print("ROUTE_RUN_VERDICT %s" % JSON.stringify(verdict, "", true, true))
	quit(0 if bool(verdict["pass"]) and failed == 0 else 1)
