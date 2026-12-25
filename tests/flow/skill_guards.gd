extends SceneTree
## The guard tool of gate criterion G1 (docs/plans/PHASE_02.md sections 4.1 and 7;
## docs/FLOW_SYSTEM.md section 17; docs/TESTING_GUIDE.md section 9.7):
##   tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=<file>
## Runs every scenario of E1 to E5 of plan section 4.1 with the kits that the default run samples
## (tests/flow/guard_*_kit.gd), on the open fixture course and on the greybox course, at 12 and at
## 18 m/s, at 60 and at 120 ticks per second, longer and with more seeds than the suites: E1 the
## empty weave with and without E for 10 s; E2 each action in every tick and at seeded intervals
## for 10 s, and jump spam across the marked launch; E3 the repeat after each recovery kind and the
## replay after a restore; E4 2,000 random sequences of 5 s on clear track per tick rate (one line
## per course and speed, 500 sequences each) and seeded random runs over the whole of each course
## under both cashout variants, each with the bound of the distinct opportunities it reached; E5
## every pair of Shift below 40, empty and second cashouts, 5 s each. It also plays the four
## recovery scripts twice per rate (plan section 4.3, G3). One JSON line per scenario is written to
## `--out` (scenario, course, rate, speed, seeds, flow_granted, combo, charge, grants, bound,
## verdict and the facts of the run), then a summary line; `SKILL_GUARDS_FAIL` lines and
## `SKILL_GUARDS_SUMMARY` are printed. Exit code 0 only if every line passes, 1 if one fails, 2 for
## wrong arguments or a file that cannot be written. `--inject=paid_weave` adds one weave on the
## open fixture course in which a grant of 15 FLOW is submitted through the test entry point of the
## race (a source that pays an empty weave): its line fails, and the tool exits 1.

const Kit := preload("res://tests/race/race_kit.gd")
const Guard := preload("res://tests/flow/guard_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const BoostKit := preload("res://tests/flow/guard_boost_kit.gd")
const RepeatKit := preload("res://tests/flow/guard_repeat_kit.gd")
const FuzzKit := preload("res://tests/flow/guard_fuzz_kit.gd")
const RecoveryKit := preload("res://tests/flow/guard_recovery_kit.gd")

## Seeds of the tool; the suites use 20261225.
const SEED: int = 20261226
const CLEAR_SEQUENCES_PER_RATE: int = 2000
const COURSE_RUNS: int = 6
const COURSE_SECONDS: float = 90.0
const PAIR_SECONDS: float = 5.0
const INJECTION: String = "paid_weave"
## The failing lines that an aggregated E4 line keeps.
const KEPT_FAILURES: int = 10

var _file: FileAccess = null
var _lines: int = 0
var _failed: int = 0
var _by_scenario: Dictionary = {}


func _initialize() -> void:
	var out: String = ""
	var inject: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			out = argument.trim_prefix("--out=")
		elif argument.begins_with("--inject="):
			inject = argument.trim_prefix("--inject=")
		else:
			_usage("unknown argument %s" % argument)
			return
	if out == "" or (inject != "" and inject != INJECTION):
		_usage("--out is required; --inject takes %s" % INJECTION)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	_file = FileAccess.open(out, FileAccess.WRITE)
	if _file == null:
		_usage("cannot write %s: %s" % [out, error_string(FileAccess.get_open_error())])
		return
	var started: int = Time.get_ticks_msec()
	_weave()
	_spam()
	_repeat()
	var clear_counts: Dictionary = _fuzz_clear()
	var course_runs: int = _fuzz_course()
	_boost()
	_recovery_scripts()
	if inject == INJECTION:
		_injected()
	var summary: Dictionary = {
		"summary": "skill_guards", "lines": _lines, "passed": _lines - _failed,
		"failed": _failed, "by_scenario": _by_scenario,
		"e4_clear_sequences_per_rate": clear_counts, "e4_course_runs": course_runs,
		"inject": inject, "seed": SEED, "msec": Time.get_ticks_msec() - started,
		"verdict": Guard.PASS if _failed == 0 else "fail",
	}
	_file.store_line(JSON.stringify(summary))
	_file.close()
	print("SKILL_GUARDS_SUMMARY %s" % JSON.stringify(summary))
	quit(0 if _failed == 0 else 1)


func _usage(problem: String) -> void:
	print("SKILL_GUARDS_ERROR %s; usage: -- --out=<file> [--inject=%s]" % [problem, INJECTION])
	quit(2)


## Writes one line; a failing one is also printed.
func _write(line: Dictionary) -> void:
	_lines += 1
	var scenario: String = str(line.get("scenario", ""))
	_by_scenario[scenario] = int(_by_scenario.get(scenario, 0)) + 1
	var text: String = JSON.stringify(line)
	_file.store_line(text)
	if str(line.get("verdict", "")) != Guard.PASS:
		_failed += 1
		print("SKILL_GUARDS_FAIL %s" % text)


## E1: the empty weave with and without E, 10 s.
func _weave() -> void:
	for course_name: String in Guard.COURSES:
		for rate: int in Guard.RATES:
			var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
			var ticks: int = roundi(Guard.CLEAR_SECONDS * float(rate))
			@warning_ignore("integer_division")
			var least: int = 3 * (ticks / (8 * lane_change))
			for speed: float in Guard.SPEEDS:
				for scenario: String in ["e1_weave", "e1_weave_e_held"]:
					var random: RandomNumberGenerator = RandomNumberGenerator.new()
					random.seed = SEED
					var run: Guard.Run = Guard.run_clear(scenario, course_name, rate, speed,
							Guard.clear_inputs(scenario, ticks, lane_change, random),
							PackedInt64Array([SEED]))
					Guard.judge_zero(run, Guard.CLEAR_SECONDS, least)
					_write(run.line())


## E2: each action in every tick and at seeded intervals for 10 s on flat track, and jump spam
## across the marked launch.
func _spam() -> void:
	for course_name: String in Guard.COURSES:
		for rate: int in Guard.RATES:
			var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
			var ticks: int = roundi(Guard.CLEAR_SECONDS * float(rate))
			for speed: float in Guard.SPEEDS:
				for scenario: String in Guard.spam_scenarios():
					var random: RandomNumberGenerator = RandomNumberGenerator.new()
					random.seed = SEED + rate
					var run: Guard.Run = Guard.run_clear(scenario, course_name, rate, speed,
							Guard.clear_inputs(scenario, ticks, lane_change, random),
							PackedInt64Array([SEED + rate]))
					Guard.judge_zero(run, Guard.CLEAR_SECONDS)
					var problems: PackedStringArray = Guard.spam_log_problems(run)
					@warning_ignore("integer_division")
					var least: int = (ticks if scenario.ends_with("_every_tick")
							else ticks / (3 * lane_change + 1))
					if run.presses < least:
						problems.append("presses=%d below %d" % [run.presses, least])
					if run.verdict == Guard.PASS and not problems.is_empty():
						run.verdict = "fail: " + ", ".join(problems)
					_write(run.line())
				for pattern: String in Guard.LAUNCH_PATTERNS:
					var launch_run: Guard.Run = Guard.launch_spam(course_name, rate, speed, pattern,
							SEED + rate)
					Guard.judge_launch(launch_run)
					_write(launch_run.line())


## E3: the repeat after each recovery kind and the replay after a restore.
func _repeat() -> void:
	for course_name: String in Guard.COURSES:
		for rate: int in Guard.RATES:
			for speed: float in Guard.SPEEDS:
				for run: Guard.Run in RepeatKit.run_course(course_name, rate, speed, SEED + rate):
					_write(run.line())


## E4 on clear track: `CLEAR_SEQUENCES_PER_RATE` sequences per rate, shared out over the courses and
## speeds; one line per course, rate and speed. Returns the number of sequences per rate.
func _fuzz_clear() -> Dictionary:
	var counts: Dictionary = {}
	var groups: Array[Array] = []
	for course_name: String in Guard.COURSES:
		for speed: float in Guard.SPEEDS:
			groups.append([course_name, speed])
	for rate: int in Guard.RATES:
		var lines: Array[Dictionary] = []
		for group: Array in groups:
			lines.append({
				"scenario": FuzzKit.CLEAR_SCENARIO, "course": group[0], "rate": rate,
				"speed": group[1], "seeds": [], "sequences": 0,
				"seconds_each": FuzzKit.CLEAR_SECONDS, "ticks": 0, "presses": 0,
				"lane_changes": 0, "placements": 0, "flow_granted": 0,
				"grants": 0, "perfect": 0, "qualified": 0, "combo_steps": 0, "combo": 0,
				"charge": 0, "meter": 0, "chain": 0, "ledger": 0, "attempts": 0, "harms": 0,
				"records": 0, "bound": 0, "failures": [], "failed": 0, "verdict": Guard.PASS,
			})
		for index: int in CLEAR_SEQUENCES_PER_RATE:
			var group: int = index % groups.size()
			var seed_value: int = SEED + 100000 * rate + index
			var run: Guard.Run = FuzzKit.run_clear_sequence(groups[group][0], rate,
					groups[group][1], seed_value)
			var line: Dictionary = lines[group]
			line["sequences"] = int(line["sequences"]) + 1
			(line["seeds"] as Array).append(seed_value)
			for field: String in ["ticks", "presses", "lane_changes", "placements",
					"flow_granted", "grants", "perfect", "qualified", "combo_steps", "harms",
					"records", "attempts"]:
				line[field] = int(line[field]) + int(run.get(field))
			for field: String in ["combo", "charge", "meter", "chain", "ledger"]:
				line[field] = maxi(int(line[field]), int(run.get(field)))
			if run.verdict != Guard.PASS:
				line["failed"] = int(line["failed"]) + 1
				line["verdict"] = "fail: %d sequences" % int(line["failed"])
				if (line["failures"] as Array).size() < KEPT_FAILURES:
					(line["failures"] as Array).append(run.line())
		var total: int = 0
		for line: Dictionary in lines:
			var seeds: Array = line["seeds"]
			line["seeds"] = [seeds[0], seeds[seeds.size() - 1]] if not seeds.is_empty() else []
			line["seed_step"] = groups.size()
			total += int(line["sequences"])
			_write(line)
		counts[str(rate)] = total
	return counts


## E4 over the whole of each course: `COURSE_RUNS` seeded random runs per course, rate, speed and
## cashout variant from the start, until the finish or `COURSE_SECONDS`. Returns the count of runs.
func _fuzz_course() -> int:
	var runs: int = 0
	for course_name: String in Guard.COURSES:
		for rate: int in Guard.RATES:
			for speed: float in Guard.SPEEDS:
				for flow_only: bool in [false, true]:
					for index: int in COURSE_RUNS:
						var seed_value: int = SEED + 1000 * rate + 100 * index + (7 if flow_only
								else 0) + (50 if speed > Guard.SPEEDS[0] else 0)
						var run: Guard.Run = FuzzKit.run_course(course_name, rate, speed, flow_only,
								COURSE_SECONDS, 0.0, seed_value)
						_write(run.line())
						runs += 1
	return runs


## E5: every pair of tests/flow/guard_boost_kit.gd for `PAIR_SECONDS`.
func _boost() -> void:
	for course_name: String in Guard.COURSES:
		for rate: int in Guard.RATES:
			for speed: float in Guard.SPEEDS:
				for scenario: String in BoostKit.SCENARIOS:
					var run: Guard.Run = BoostKit.run_scenario(scenario, course_name, rate, speed,
							PAIR_SECONDS, SEED + rate)
					if run.verdict == Guard.PASS and run.presses < 1:
						run.verdict = "fail: no press or release was refused"
					_write(run.line())


## G3: each recovery script twice per rate, a validated finish with the same hashes.
func _recovery_scripts() -> void:
	for rate: int in Kit.RATES:
		for script_name: String in RecoveryKit.SCRIPTS:
			var recording: RaceInputScript = Kit.load_recording(script_name)
			var facts: Dictionary = RecoveryKit.play_script(recording, rate)
			var problems: PackedStringArray = RecoveryKit.script_problems(script_name, facts)
			var repeat: PackedInt64Array = RecoveryKit.repeat_hashes(recording, rate)
			var hashes: PackedInt64Array = facts["hashes"]
			if hashes.size() < 2 or repeat != hashes:
				problems.append("the second run does not give the same state hashes")
			var line: Dictionary = RecoveryKit.line_of(script_name, rate, facts)
			line["scenario"] = "g3_recovery_script"
			line["speed"] = recording.recorded_speed_mps
			line["seeds"] = [recording.race_seed]
			line["hashes_equal"] = repeat == hashes
			line["problems"] = problems
			line["verdict"] = Guard.PASS if problems.is_empty() else "fail: " + ", ".join(problems)
			_write(line)


## The injected failure: the E1 weave on the open fixture course at 60 ticks per second and 12 m/s
## with a grant of `Guard.INJECTED_FLOW` submitted in the middle of the run.
func _injected() -> void:
	var rate: int = Guard.RATES[0]
	var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
	var ticks: int = roundi(Guard.CLEAR_SECONDS * float(rate))
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = SEED
	@warning_ignore("integer_division")
	var run: Guard.Run = Guard.run_clear("e1_weave_paid_injected", Guard.OPEN_FIXTURE, rate,
			Guard.SPEEDS[0], Guard.clear_inputs("e1_weave", ticks, lane_change, random),
			PackedInt64Array([SEED]), ticks / 2)
	Guard.judge_zero(run, Guard.CLEAR_SECONDS)
	_write(run.line())
