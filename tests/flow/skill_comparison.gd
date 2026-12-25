extends SceneTree
## The comparison tool of gate criterion G2 (docs/plans/PHASE_02.md sections 4.2 and 7;
## docs/FLOW_SYSTEM.md section 18; docs/TESTING_GUIDE.md section 9.9; docs/BALANCE_NOTES.md):
##   tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=<file>
## Without a configuration argument it plays the committed scripts `skill_safe` and
## `skill_skilled` (tests/flow/record_skill_runs.gd) on the baseline tunables, without cards, at 60
## and at 120 ticks per second, each twice (tests/flow/skill_comparison_kit.gd), and writes one JSON
## line per run (script, rate, finish tick and fraction, race seconds, hashes, hits, FLOW granted
## and spent, boosts, Overdrives, mini-turbos, the share of ticks with a multiplier above 1, the
## longest continuous multiplier interval, the largest effective speed, and more), one line of the
## configuration with the verdict of plan section 4.2 and the improvement in percent beside the
## band of 06 (5 to 12 %), and a summary line. It prints one `SKILL_COMPARISON` line per
## configuration and `SKILL_COMPARISON_SUMMARY`. Exit code 0 only if plan section 4.2 holds (the
## skilled finish strictly earlier at both rates, no effective speed above 18 m/s, equal hashes on
## the repeat, both runs clean), 1 otherwise, 2 for wrong arguments or a file that cannot be
## written.
##
## Configuration arguments (06 experiments 2 and 3) change a copy of the tunables of the economy
## that every race of the run uses; the pilot tests/flow/skill_run_pilot.gd then presses the
## candidate run again with them (closed loop at 120 ticks per second), and the safe script stays
## the committed one (it earns nothing under any of them):
##   --scenario=chain|single|no_e|hold|safe_e  what the skilled pilot does with E
##       (`PowerstepUse` CHAIN, SINGLE, OFF, HOLD), or the safe pilot with E and empty weaves
##   --variant=mini_turbo_and_flow|flow_only   the cashout variant
##   --combo-cap=<1 to 5>  --grace=<seconds>  --group-cap=<FLOW>
##   --boost-threshold=<FLOW>  the threshold and the spend of a normal boost
##   --boost-at=boost|overdrive  the pilot presses BOOST at the boost threshold or at a full meter
## `--experiment=1|2|3` runs the configurations of that experiment of 06 (`EXPERIMENTS`) one after
## the other and cannot be combined with them; its exit code is 0 only if every configuration meets
## its expectation: plan section 4.2 for a skilled candidate, and for the safe pilot with E the
## rule of 06 experiment 2 "no empty zigzag advantage" (no FLOW, no qualified transition, no
## cashout, no earlier finish than the safe run, every run clean with equal hashes on the repeat
## and within the speed cap).

const Kit := preload("res://tests/race/race_kit.gd")
const Compare := preload("res://tests/flow/skill_comparison_kit.gd")
const Pilot := preload("res://tests/flow/skill_run_pilot.gd")

const SCENARIOS: PackedStringArray = ["chain", "single", "no_e", "hold", "safe_e"]
const VARIANTS: PackedStringArray = ["mini_turbo_and_flow", "flow_only"]
const BOOST_AT: PackedStringArray = ["boost", "overdrive"]
## The configurations of 06 experiments 1 to 3. Experiment 1 is the default run; the others record
## their candidate again (see the head of the file).
const EXPERIMENTS: Dictionary[int, Array] = {
	1: [{"name": "baseline"}],
	2: [
		{"name": "no_e", "scenario": "no_e"},
		{"name": "single", "scenario": "single"},
		{"name": "chain", "scenario": "chain"},
		{"name": "hold", "scenario": "hold"},
		{"name": "safe_e", "scenario": "safe_e"},
		{"name": "single_flow_only", "scenario": "single", "variant": "flow_only"},
		{"name": "chain_flow_only", "scenario": "chain", "variant": "flow_only"},
	],
	3: [
		{"name": "combo_cap_5", "combo_cap": 5},
		{"name": "combo_cap_3", "combo_cap": 3},
		{"name": "combo_cap_2", "combo_cap": 2},
		{"name": "grace_1.5", "grace": 1.5},
		{"name": "grace_2.5", "grace": 2.5},
		{"name": "grace_10", "grace": 10.0},
		{"name": "boost_threshold_30", "boost_threshold": 30},
		{"name": "boost_threshold_60", "boost_threshold": 60},
		{"name": "boost_threshold_80", "boost_threshold": 80},
		{"name": "group_cap_25", "group_cap": 25},
		{"name": "group_cap_60", "group_cap": 60},
		{"name": "group_cap_75", "group_cap": 75},
		{"name": "overdrive_only", "boost_at": "overdrive"},
		{"name": "flow_only", "variant": "flow_only"},
	],
}
## The facts of a run that the line of a configuration repeats per script and rate.
const KEPT: PackedStringArray = [
	"finish_tick", "finish_fraction", "race_seconds", "clean", "flow_granted", "flow_spent",
	"boosts", "overdrives", "mini_turbos", "cashouts", "flow_only_cashouts", "cashout_tiers",
	"qualified", "skids", "perfect", "combo_max", "meter_end", "multiplier_share", "boost_share",
	"longest_multiplier_seconds", "effective_speed_mps", "hits", "falls", "final_hash",
	"hash_digest",
]

var _file: FileAccess = null
var _lines: int = 0


func _initialize() -> void:
	var out: String = ""
	var experiment: int = 0
	var settings: Dictionary = {}
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			out = argument.trim_prefix("--out=")
		elif argument.begins_with("--experiment="):
			var text: String = argument.trim_prefix("--experiment=")
			if not text.is_valid_int() or not EXPERIMENTS.has(int(text)):
				_usage("--experiment takes 1, 2 or 3, not %s" % text)
				return
			experiment = int(text)
		else:
			var problem: String = parse_argument(argument, settings)
			if problem != "":
				_usage(problem)
				return
	if out == "":
		_usage("--out is required")
		return
	if experiment > 0 and not settings.is_empty():
		_usage("--experiment cannot be combined with configuration arguments")
		return
	var configurations: Array = []
	if experiment > 0:
		configurations = EXPERIMENTS[experiment]
	else:
		var configuration: Dictionary = settings.duplicate()
		configuration["name"] = "baseline" if settings.is_empty() else "configured"
		configurations = [configuration]
	for configuration: Dictionary in configurations:
		var problems: PackedStringArray = flow_of(configuration).problems()
		if not problems.is_empty():
			_usage("the tunables of %s cannot run a race: %s" % [configuration["name"], problems])
			return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	_file = FileAccess.open(out, FileAccess.WRITE)
	if _file == null:
		_usage("cannot write %s: %s" % [out, error_string(FileAccess.get_open_error())])
		return
	var started: int = Time.get_ticks_msec()
	var passed: int = 0
	var names: PackedStringArray = PackedStringArray()
	for configuration: Dictionary in configurations:
		names.append(str(configuration["name"]))
		passed += 1 if _run(configuration, experiment) else 0
	var failed: int = configurations.size() - passed
	var summary: Dictionary = {
		"summary": "skill_comparison", "experiment": experiment, "configurations": names,
		"passed": passed, "failed": failed, "lines": _lines,
		"arguments": OS.get_cmdline_user_args(), "msec": Time.get_ticks_msec() - started,
		"verdict": "pass" if failed == 0 else "fail", "exit_code": 0 if failed == 0 else 1,
	}
	_file.store_line(JSON.stringify(summary, "", true, true))
	_file.close()
	print("SKILL_COMPARISON_SUMMARY %s" % JSON.stringify(summary, "", true, true))
	quit(0 if failed == 0 else 1)


func _usage(problem: String) -> void:
	print("SKILL_COMPARISON_ERROR %s; usage: -- --out=<file> [--experiment=1|2|3 |"
			% problem + " --scenario=%s --variant=%s --combo-cap=<n> --grace=<s>"
			% ["|".join(SCENARIOS), "|".join(VARIANTS)]
			+ " --boost-threshold=<n> --group-cap=<n> --boost-at=boost|overdrive]")
	quit(2)


## Reads one configuration argument into `settings`. Returns the problem, or "".
static func parse_argument(argument: String, settings: Dictionary) -> String:
	var parts: PackedStringArray = argument.trim_prefix("--").split("=", true, 1)
	if not argument.begins_with("--") or parts.size() != 2:
		return "unknown argument %s" % argument
	var value: String = parts[1]
	match parts[0]:
		"scenario":
			if not SCENARIOS.has(value):
				return "--scenario takes %s" % "|".join(SCENARIOS)
			settings["scenario"] = value
		"variant":
			if not VARIANTS.has(value):
				return "--variant takes %s" % "|".join(VARIANTS)
			settings["variant"] = value
		"boost-at":
			if not BOOST_AT.has(value):
				return "--boost-at takes boost|overdrive"
			settings["boost_at"] = value
		"combo-cap", "boost-threshold", "group-cap":
			if not value.is_valid_int():
				return "--%s takes a whole number" % parts[0]
			settings[parts[0].replace("-", "_")] = int(value)
		"grace":
			if not value.is_valid_float() or not is_finite(float(value)):
				return "--grace takes a number of seconds"
			settings["grace"] = float(value)
		_:
			return "unknown argument %s" % argument
	return ""


## The tunables of the economy of a configuration: the defaults of `FlowConfig` with its settings.
static func flow_of(configuration: Dictionary) -> FlowConfig:
	var flow: FlowConfig = FlowConfig.new()
	if str(configuration.get("variant", VARIANTS[0])) == "flow_only":
		flow.powerstep_cashout_variant = FlowConfig.CashoutVariant.FLOW_ONLY
	if configuration.has("combo_cap"):
		flow.combo_multiplier_cap = int(configuration["combo_cap"])
	if configuration.has("grace"):
		flow.combo_grace_seconds = float(configuration["grace"])
	if configuration.has("boost_threshold"):
		flow.boost_threshold_flow = int(configuration["boost_threshold"])
		flow.boost_spend_flow = int(configuration["boost_threshold"])
	if configuration.has("group_cap"):
		flow.group_cap_flow = int(configuration["group_cap"])
	return flow


static func use_of(scenario: String) -> Pilot.PowerstepUse:
	match scenario:
		"single":
			return Pilot.PowerstepUse.SINGLE
		"no_e":
			return Pilot.PowerstepUse.OFF
		"hold":
			return Pilot.PowerstepUse.HOLD
	return Pilot.PowerstepUse.CHAIN


## One configuration: the safe script and the candidate, at each rate, twice; its lines. Returns
## whether it meets its expectation (see the head of the file).
func _run(configuration: Dictionary, experiment: int) -> bool:
	var name: String = configuration["name"]
	var baseline: bool = name == "baseline"
	var flow: FlowConfig = null if baseline else flow_of(configuration)
	var scenario: String = str(configuration.get("scenario", "chain"))
	var safe: RaceInputScript = Kit.load_recording(Compare.SAFE_SCRIPT)
	var committed: RaceInputScript = Kit.load_recording(Compare.SKILLED_SCRIPT)
	var candidate: RaceInputScript = committed
	var route: Array = []
	if not baseline:
		var kind: Pilot.Kind = Pilot.Kind.SAFE_E if scenario == "safe_e" else Pilot.Kind.SKILLED
		var boost_at: int = 0
		if str(configuration.get("boost_at", "boost")) == "overdrive":
			boost_at = flow.overdrive_threshold_flow
		var recorded: Dictionary = Compare.record(kind, flow, use_of(scenario), name, boost_at)
		candidate = recorded["recording"]
		route = recorded["route_ids"]
	var safe_runs: Dictionary = {}
	var candidate_runs: Dictionary = {}
	for rate: int in Kit.RATES:
		safe_runs[rate] = _play_twice(safe, rate, flow, name, experiment)
		candidate_runs[rate] = _play_twice(candidate, rate, flow, name, experiment)
	var verdict: Dictionary = Compare.judge(safe_runs, candidate_runs)
	var expectation: String = "no_gain" if scenario == "safe_e" else "g2"
	var problems: PackedStringArray = (verdict["problems"] as PackedStringArray).duplicate()
	if expectation == "no_gain":
		problems = no_gain_problems(safe_runs, candidate_runs)
	var line: Dictionary = {
		"line": "configuration", "experiment": experiment, "configuration": name,
		"settings": configuration, "candidate": String(candidate.script_id),
		"candidate_entries": candidate.entry_count(), "candidate_holds": candidate.hold_count(),
		"route": route, "same_as_committed": same_presses(candidate, committed),
		"g2_pass": verdict["pass"], "g2_problems": verdict["problems"], "rates": verdict["rates"],
		"expectation": expectation, "met": problems.is_empty(), "problems": problems,
		"safe": _kept(safe_runs), "skilled": _kept(candidate_runs),
	}
	_write(line)
	print("SKILL_COMPARISON %s" % JSON.stringify(line, "", true, true))
	return problems.is_empty()


## Two races of a script at a rate; both are written as run lines.
func _play_twice(recording: RaceInputScript, rate: int, flow: FlowConfig, name: String,
		experiment: int) -> Array:
	var runs: Array = []
	for index: int in 2:
		var facts: Dictionary = Compare.play(recording, rate, flow)
		runs.append(facts)
		var line: Dictionary = Compare.line_of(facts)
		line["line"] = "run"
		line["experiment"] = experiment
		line["configuration"] = name
		line["run"] = index + 1
		_write(line)
	return runs


func _write(line: Dictionary) -> void:
	_lines += 1
	# Full precision: the finish fractions of the lines are the pins of the suite.
	_file.store_line(JSON.stringify(line, "", true, true))


## The kept facts of the first run of each rate.
static func _kept(runs: Dictionary) -> Dictionary:
	var kept: Dictionary = {}
	for rate: int in runs:
		var first: Dictionary = (runs[rate] as Array)[0]
		var facts: Dictionary = {}
		for key: String in KEPT:
			if key == "clean":
				facts[key] = (first["problems"] as PackedStringArray).is_empty()
			else:
				facts[key] = first[key]
		kept[str(rate)] = facts
	return kept


## True if two scripts press and hold the same bits at the same times. A time read back from the
## text of a data file may differ from the recorded one in its last digits, far below a tick:
## times within `SkillComparisonKit.TOLERANCE` seconds are the same.
static func same_presses(first: RaceInputScript, second: RaceInputScript) -> bool:
	if first.pressed != second.pressed or first.hold_bits != second.hold_bits:
		return false
	return (_same_times(first.times_seconds, second.times_seconds)
			and _same_times(first.hold_from_seconds, second.hold_from_seconds)
			and _same_times(first.hold_until_seconds, second.hold_until_seconds))


static func _same_times(first: PackedFloat64Array, second: PackedFloat64Array) -> bool:
	if first.size() != second.size():
		return false
	for index: int in first.size():
		if absf(first[index] - second[index]) > Compare.TOLERANCE:
			return false
	return true


## The rule of 06 experiment 2 for the safe pilot with E: the candidate gains nothing over the safe
## run (see the head of the file).
static func no_gain_problems(safe_runs: Dictionary,
		candidate_runs: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	for rate: int in Kit.RATES:
		var all_runs: Array = ((safe_runs.get(rate, []) as Array)
				+ (candidate_runs.get(rate, []) as Array))
		if all_runs.size() != 4:
			problems.append("%d ticks per second: two runs of each script are needed" % rate)
			continue
		for run: Dictionary in all_runs:
			if not (run["problems"] as PackedStringArray).is_empty():
				problems.append("%s at %d: not clean: %s" % [run["script"], rate, run["problems"]])
			if float(run["effective_speed_mps"]) > Compare.SPEED_CAP + Compare.TOLERANCE:
				problems.append("%s at %d: effective speed %s" % [run["script"], rate,
						run["effective_speed_mps"]])
		for pair: Array in [[all_runs[0], all_runs[1]], [all_runs[2], all_runs[3]]]:
			var hashes: PackedInt64Array = pair[0]["hashes"]
			if hashes.size() < 2 or hashes != (pair[1]["hashes"] as PackedInt64Array):
				problems.append("%s at %d: the repeat does not give the same hashes"
						% [pair[0]["script"], rate])
		var weave: Dictionary = all_runs[2]
		for key: String in ["flow_granted", "qualified", "cashouts"]:
			if int(weave[key]) != 0:
				problems.append("%d ticks per second: %s %d" % [rate, key, weave[key]])
		if not (weave["perfect"] as Dictionary).is_empty():
			problems.append("%d ticks per second: perfect actions %s" % [rate, weave["perfect"]])
		if float(weave["finish_value"]) < float(all_runs[0]["finish_value"]):
			problems.append("%d ticks per second: the weave finishes before the safe run" % rate)
	return problems
