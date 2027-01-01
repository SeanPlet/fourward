extends SceneTree
## The comparison tool of gate criterion G1 (docs/plans/PHASE_03.md sections 4.1 and 7) and of the
## 06 experiment "Are routes meaningful?" without cards (docs/BALANCE_NOTES.md):
##   tools/dev/godot --headless -s res://tests/track_generation/route_comparison.gd -- --out=<file>
## It plays the four committed scripts of resources/maps/phase03_scripts/ (the safe baseline, the
## safe cap at 18 m/s, the technical run and the recovery run; tests/track_generation/
## record_route_runs.gd) on the Phase 03 course at 60 and 120 ticks per second, each twice
## (tests/track_generation/route_run_kit.gd), and judges them by plan section 4.1
## (`RouteRunKit.judge`). Beside them, for the 06 experiment, the pilot
## tests/track_generation/route_run_pilot.gd presses seven more runs in memory (closed loop at
## 120 ticks per second) that are played the same way: the risky shortcut of F01 without skills,
## the same with one crash on the shortcut, the elevated branch of U06 run on the ground without a
## rail, the same followed by the shortcut, and the skill actions of the technical pilot on the
## three other route choices (the
## controls: the main route alone, the main route with the shortcut, the elevated branch with the
## main route at F01). Last, the four-racer race of tests/track_generation/route_race_kit.gd
## (rivals on different routes, scripted by the same pilot) is played at each rate, twice.
##
## It writes one JSON line per run (script, rate, run, the route ids taken and the route changes,
## finish tick and fraction, race seconds, the clean flags and problems, the hash digest, whether
## the repeat gave equal hashes, FLOW by source with every grant, the split times at the connector
## points, the effective forward speed, hits and recoveries), the line `g1` with the verdict of
## plan section 4.1 and the technical minus safe time per rate, one line `experiment` per extra run
## with its checks, the line `routes_table` (per rate the time of every run over each section of
## the course between connector points, beside the illustrative branch timings of 03), the line
## `race` per rate (each racer, every route change with the rankings, every stretch of draft) and a
## summary line. Exit code 0 only if plan section 4.1 holds (every run as `RouteRunKit.run_problems`
## asks, equal hashes on the repeat, the technical clean finish strictly before the safe one at both
## rates), every extra run finishes as its kind should, and the four-racer race holds at both rates
## (`race_problems`); 1 if not; 2 for wrong arguments or a file that cannot be written.

const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const RaceKit := preload("res://tests/track_generation/route_race_kit.gd")
const Pilot := preload("res://tests/track_generation/route_run_pilot.gd")

const RISKY: String = "risky_shortcut"
const RISKY_CRASH: String = "risky_shortcut_crash"
const PLAIN: String = "elevated_plain"
const MAIN_SKILLED: String = "main_skilled"
const SHORTCUT_SKILLED: String = "shortcut_skilled"
const ELEVATED_SKILLED: String = "elevated_skilled"
const PLAIN_SHORTCUT: String = "elevated_shortcut_plain"
## The runs of the 06 experiment beside the committed scripts, by name: the kind of the pilot.
const EXPERIMENT_KINDS: Dictionary[String, int] = {
	RISKY: Pilot.Kind.SHORTCUT, RISKY_CRASH: Pilot.Kind.SHORTCUT_CRASH, PLAIN: Pilot.Kind.PLAIN,
	PLAIN_SHORTCUT: Pilot.Kind.PLAIN_SHORTCUT, MAIN_SKILLED: Pilot.Kind.SKILLED_MAIN,
	SHORTCUT_SKILLED: Pilot.Kind.SKILLED_SHORTCUT, ELEVATED_SKILLED: Pilot.Kind.SKILLED_ELEVATED,
}
## The routes that each run takes, in order.
const EXPERIMENT_ROUTES: Dictionary[String, Array] = {
	RISKY: [0, 2, 0], RISKY_CRASH: [0, 2, 0], PLAIN: [0, 1, 0], PLAIN_SHORTCUT: [0, 1, 0, 2, 0],
	MAIN_SKILLED: [0], SHORTCUT_SKILLED: [0, 2, 0], ELEVATED_SKILLED: [0, 1, 0],
}
## The extra runs of a skilled pilot (the skill of the technical run on other route choices).
const SKILLED_RUNS: PackedStringArray = [MAIN_SKILLED, SHORTCUT_SKILLED, ELEVATED_SKILLED]
## The routes of each racer of the four-racer race, by slot.
const RACE_ROUTES: Array = [[0, 1, 0, 2, 0], [0], [0, 2, 0], [0, 1, 0]]
## The illustrative branch timings of 03 ("Example branch timings, not measured").
const ILLUSTRATIVE: Dictionary[String, String] = {
	"main": "30 s", "technical": "24 s with clean execution",
	"high_risk": "21 s perfect but 30+ with crash",
}

var _file: FileAccess = null
var _lines: int = 0


func _initialize() -> void:
	var out: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			out = argument.trim_prefix("--out=")
		else:
			_usage("unknown argument %s" % argument)
			return
	if out == "":
		_usage("--out is required")
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	_file = FileAccess.open(out, FileAccess.WRITE)
	if _file == null:
		_usage("cannot write %s: %s" % [out, error_string(FileAccess.get_open_error())])
		return
	var started: int = Time.get_ticks_msec()
	var committed: Array[RaceInputScript] = []
	for script_name: String in RouteKit.SCRIPTS:
		var recording: RaceInputScript = RouteKit.load_recording(script_name)
		if recording == null:
			_usage("the script %s is missing" % script_name)
			return
		committed.append(recording)
	var runs: Dictionary = _play_twice(committed, "g1")
	var verdict: Dictionary = RouteKit.judge(runs)
	var g1: Dictionary = {"line": "g1", "pass": verdict["pass"], "problems": verdict["problems"],
			"rates": verdict["rates"]}
	_write(g1)
	print("ROUTE_COMPARISON_G1 %s" % JSON.stringify(g1, "", true, true))
	var extra: Array[RaceInputScript] = []
	for name: String in EXPERIMENT_KINDS:
		var race: Dictionary = RouteKit.record_race(PackedInt32Array([RouteKit.SLOT]),
				[EXPERIMENT_KINDS[name]], RouteKit.SPEED, [[]])
		var recording: RaceInputScript = (race["recordings"] as Array)[0]
		recording.script_id = StringName(name)
		extra.append(recording)
	var experiment_runs: Dictionary = _play_twice(extra, "experiment")
	var experiment_failed: int = 0
	for name: String in EXPERIMENT_KINDS:
		var problems: PackedStringArray = experiment_problems(name, experiment_runs[name])
		experiment_failed += 0 if problems.is_empty() else 1
		var line: Dictionary = {"line": "experiment", "script": name, "pass": problems.is_empty(),
				"problems": problems}
		_write(line)
		print("ROUTE_COMPARISON_EXPERIMENT %s" % JSON.stringify(line, "", true, true))
	runs.merge(experiment_runs)
	var table: Dictionary = routes_table(runs)
	_write(table)
	print("ROUTE_COMPARISON_TABLE %s" % JSON.stringify(table, "", true, true))
	var race_recordings: Array[RaceInputScript] = RaceKit.record()
	var race_failed: int = 0
	for rate: int in Kit.RATES:
		var first: Dictionary = RaceKit.play(race_recordings, rate)
		var second: Dictionary = RaceKit.play(race_recordings, rate)
		var problems: PackedStringArray = race_problems(first, second)
		race_failed += 0 if problems.is_empty() else 1
		var line: Dictionary = first.duplicate()
		line["line"] = "race"
		line["repeat_equal"] = first["hash_digest"] == second["hash_digest"]
		line["pass"] = problems.is_empty()
		line["race_problems"] = problems
		_write(line)
		print("ROUTE_COMPARISON_RACE rate=%d pass=%s problems=%s racers=%s stretches=%s" % [rate,
				problems.is_empty(), problems, JSON.stringify(_race_brief(first)),
				JSON.stringify(first["draft_stretches"])])
	var passed: bool = bool(verdict["pass"]) and experiment_failed == 0 and race_failed == 0
	var summary: Dictionary = {
		"summary": "route_comparison", "g1_pass": verdict["pass"],
		"experiments_failed": experiment_failed, "race_rates_failed": race_failed,
		"lines": _lines, "arguments": OS.get_cmdline_user_args(),
		"msec": Time.get_ticks_msec() - started, "verdict": "pass" if passed else "fail",
		"exit_code": 0 if passed else 1,
	}
	_file.store_line(JSON.stringify(summary, "", true, true))
	_file.close()
	print("ROUTE_COMPARISON_SUMMARY %s" % JSON.stringify(summary, "", true, true))
	quit(0 if passed else 1)


func _usage(problem: String) -> void:
	print("ROUTE_COMPARISON_ERROR %s; usage: -- --out=<file>" % problem)
	quit(2)


## Every script at each rate, twice, stepped side by side; each run written as a line. Returns
## `runs[script][rate]`: the facts of the first and of the second run.
func _play_twice(recordings: Array[RaceInputScript], group: String) -> Dictionary:
	var order: Array[RaceInputScript] = []
	var rates: PackedInt32Array = PackedInt32Array()
	for recording: RaceInputScript in recordings:
		for rate: int in Kit.RATES:
			for index: int in 2:
				order.append(recording)
				rates.append(rate)
	var facts: Array[Dictionary] = RouteKit.play_all(order, rates)
	var runs: Dictionary = {}
	for index: int in facts.size():
		var run: Dictionary = facts[index]
		var name: String = run["script"]
		if not runs.has(name):
			runs[name] = {}
		var by_rate: Dictionary = runs[name]
		if not by_rate.has(rates[index]):
			by_rate[rates[index]] = []
		(by_rate[rates[index]] as Array).append(run)
		var line: Dictionary = RouteKit.line_of(run)
		line.erase("hash_list")
		line["line"] = "run"
		line["group"] = group
		line["run"] = (by_rate[rates[index]] as Array).size()
		if int(line["run"]) == 2:
			var first: Dictionary = (by_rate[rates[index]] as Array)[0]
			line["repeat_equal"] = ((first["hashes"] as PackedInt64Array)
					== (run["hashes"] as PackedInt64Array))
		line["run_problems"] = RouteKit.run_problems(run)
		_write(line)
	return runs


func _write(line: Dictionary) -> void:
	_lines += 1
	# Full precision: the finish fractions of the lines are the pins of the suite.
	_file.store_line(JSON.stringify(line, "", true, true))


## What an extra run of the 06 experiment must show, at each rate and in both runs: a validated
## finish within the speed cap on its routes, equal hashes on the repeat, no card, no rail and no
## tick without way; the safe pilots press no skill bit; the risky shortcut and the elevated branch
## on the ground (with or without the shortcut) finish clean without any FLOW; the crash run has one
## hit and one recovery, both on
## the shortcut; the skilled runs finish clean and earn FLOW, and only the skilled run of the
## elevated branch grinds.
static func experiment_problems(name: String, by_rate: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	for rate: int in Kit.RATES:
		var pair: Array = by_rate.get(rate, [])
		if pair.size() != 2:
			problems.append("%s at %d: two runs are needed" % [name, rate])
			continue
		if (pair[0]["hashes"] as PackedInt64Array) != (pair[1]["hashes"] as PackedInt64Array):
			problems.append("%s at %d: the repeat does not give the same hashes" % [name, rate])
		for facts: Dictionary in pair:
			var note: String = "%s at %d" % [name, rate]
			if not bool(facts["finished"]) or not bool(facts["checkpoints_in_order"]):
				problems.append("%s: no validated finish" % note)
			if float(facts["effective_speed_mps"]) > RouteKit.SPEED_CAP + RouteKit.TOLERANCE:
				problems.append("%s: effective speed %s" % [note, facts["effective_speed_mps"]])
			if Array(facts["routes"] as PackedInt32Array) != EXPERIMENT_ROUTES[name]:
				problems.append("%s: routes %s" % [note, facts["routes"]])
			var bits: int = facts["pressed_bits"]
			if (bits & InputFrame.ACTIVE_CARD) != 0:
				problems.append("%s: presses a card" % note)
			if not SKILLED_RUNS.has(name) and ((bits & (InputFrame.POWERSTEP | InputFrame.BOOST
					| InputFrame.JUMP_CONTEXT)) != 0 or int(facts["holds"]) != 0):
				problems.append("%s: presses a skill bit" % note)
			if int(facts["stalled_ticks"]) != 0:
				problems.append("%s: ticks without way: %d" % [note, facts["stalled_ticks"]])
			if name != ELEVATED_SKILLED and not (facts["grinds"] as Array).is_empty():
				problems.append("%s: a rail" % note)
			if SKILLED_RUNS.has(name):
				if not (facts["problems"] as PackedStringArray).is_empty():
					problems.append("%s: not clean: %s" % [note, facts["problems"]])
				if int(facts["flow_granted"]) == 0:
					problems.append("%s: no FLOW" % note)
			elif name == RISKY_CRASH:
				var hits: Array = facts["hits"]
				var recoveries: Array = facts["recoveries"]
				if (hits.size() != 1 or recoveries.size() != 1 or int(hits[0]["route"]) != 2
						or int(recoveries[0]["route"]) != 2):
					problems.append("%s: not one crash and one recovery on the shortcut: %s %s"
							% [note, hits, recoveries])
			else:
				if not (facts["problems"] as PackedStringArray).is_empty():
					problems.append("%s: not clean: %s" % [note, facts["problems"]])
				if int(facts["flow_granted"]) != 0:
					problems.append("%s: FLOW %d" % [note, facts["flow_granted"]])
	return problems


## The time of every run over each section of the course between two connector points (the split
## times at the mapped progress of `RouteRunKit.progress_marks`), its total, its FLOW by source,
## spent FLOW, hits and routes, per rate; beside the illustrative branch timings of 03.
static func routes_table(runs: Dictionary) -> Dictionary:
	var rates: Dictionary = {}
	var names: Array = runs.keys()
	for rate: int in Kit.RATES:
		var rows: Dictionary = {}
		for name: String in names:
			var facts: Dictionary = (runs[name][rate] as Array)[0]
			var marks: PackedFloat64Array = facts["split_marks"]
			var splits: PackedFloat64Array = facts["splits_seconds"]
			var sections: Dictionary = {}
			var previous_mark: String = "0"
			var previous_time: float = 0.0
			for index: int in splits.size():
				var mark: String = "%d" % roundi(marks[index])
				sections["%s-%s" % [previous_mark, mark]] = splits[index] - previous_time
				previous_mark = mark
				previous_time = splits[index]
			sections["%s-finish" % previous_mark] = float(facts["race_seconds"]) - previous_time
			rows[name] = {
				"race_seconds": facts["race_seconds"], "finish_tick": facts["finish_tick"],
				"finish_fraction": facts["finish_fraction"], "sections_seconds": sections,
				"routes": facts["routes"], "clean": facts["clean"], "hits": facts["hit_count"],
				"flow_by_source": facts["flow_by_source"], "flow_granted": facts["flow_granted"],
				"flow_spent": facts["flow_spent"], "boosts": facts["boosts"],
				"overdrives": facts["overdrives"], "mini_turbos": facts["mini_turbos"],
				"effective_speed_mps": facts["effective_speed_mps"],
			}
		rates[str(rate)] = rows
	return {"line": "routes_table", "rates": rates, "illustrative_03": ILLUSTRATIVE}


## What the four-racer race at one rate must show (`first` and `second`: two runs of it): no
## problem of `RouteRaceKit.play`, every racer with a clean validated finish on its routes, equal
## hashes on the repeat, nothing dropped from the skill log, at least one stretch of draft that
## earned FLOW (on a shared route, which `play` checks), and ticks with a rival of another route
## inside the draft gap by mapped progress (which `play` checks pay nothing).
static func race_problems(first: Dictionary, second: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = (first["problems"] as PackedStringArray).duplicate()
	var rate: int = first["rate"]
	if first["hash_digest"] != second["hash_digest"]:
		problems.append("%d: the repeat does not give the same hashes" % rate)
	if int(first["skill_log_dropped"]) != 0:
		problems.append("%d: the skill log dropped records" % rate)
	var cross: int = 0
	for racer: Dictionary in first["racers"]:
		var note: String = "%d, slot %d" % [rate, racer["slot"]]
		cross += int(racer["cross_route_ticks"])
		if not bool(racer["finished"]) or not bool(racer["checkpoints_in_order"]):
			problems.append("%s: no validated finish" % note)
		if not bool(racer["clean"]):
			problems.append("%s: not clean: %s" % [note, racer["problems"]])
		if Array(racer["routes"] as PackedInt32Array) != RACE_ROUTES[int(racer["slot"])]:
			problems.append("%s: routes %s" % [note, racer["routes"]])
	var earned: int = 0
	for stretch: Dictionary in first["draft_stretches"]:
		earned += int(stretch["points"])
	if earned == 0:
		problems.append("%d: no draft earned FLOW on a shared route" % rate)
	if cross == 0:
		problems.append("%d: no tick with a rival of another route inside the draft gap" % rate)
	return problems


static func _race_brief(race: Dictionary) -> Array:
	var brief: Array = []
	for racer: Dictionary in race["racers"]:
		brief.append({"slot": racer["slot"], "routes": racer["routes"],
				"finish": [racer["finish_tick"], racer["finish_fraction"]],
				"clean": racer["clean"], "draft_points": racer["draft_points"],
				"cross_route_ticks": racer["cross_route_ticks"]})
	return brief
