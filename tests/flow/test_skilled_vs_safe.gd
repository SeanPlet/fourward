extends "res://tests/harness/suite.gd"
## Gate criterion G2 of docs/plans/PHASE_02.md section 4.2 in the default run (docs/FLOW_SYSTEM.md
## section 18; docs/TESTING_GUIDE.md section 9.9): the safe and the skilled script of
## resources/maps/greybox_scripts, written by tests/flow/record_skill_runs.gd from the pilot
## tests/flow/skill_run_pilot.gd, each played once per tick rate by
## tests/flow/skill_comparison_kit.gd. The verdict of plan section 4.2 holds: at 60 and at 120
## ticks per second the skilled finish (tick plus fraction) lies strictly below the safe one, no
## effective forward speed exceeds 18 m/s, both runs are clean by `CleanFinishChecker` without an
## engine error, and each run gives the pinned hashes of the two runs of each script that
## tests/flow/skill_comparison.gd made (`PINS`: the hash at the finish and the digest of every hash
## sample), so it repeats them. The second run inside this process, and the pilot pressing the
## committed scripts again, are tests of the long run (`LONG_TESTS`; docs/TESTING_GUIDE.md section
## 5), as for the clean scripts of tests/race/test_recorded_scripts.gd.
##
## Re-pinning (docs/TESTING_GUIDE.md section 9.3): the finish ticks, fractions and hashes are pinned
## per rate. They change only when the movement, the race, the FLOW rules, a tunable, the course,
## the pilot or the byte layout of the state changes on purpose; the task that makes such a change
## records the scripts again (tests/flow/record_skill_runs.gd), runs the comparison tool, replaces
## `PINS` with its values and gives old and new values in its evidence.

const Kit := preload("res://tests/race/race_kit.gd")
const Compare := preload("res://tests/flow/skill_comparison_kit.gd")
const Pilot := preload("res://tests/flow/skill_run_pilot.gd")
const Tool := preload("res://tests/flow/skill_comparison.gd")

## Per rate and script: finish tick, fraction, hash at the finish, digest of every hash sample
## (skill_comparison.jsonl of development/autonomy/evidence/02-skilled-vs-safe). Re-pinned by task
## 03-route-graph: the state holds the mapped progress of each racer and the snapshot version is 6
## (TD-057); the finish ticks and fractions stay (old and new hashes in repin_first_run.txt, and
## the run of the comparison tool in skill_comparison.jsonl, of its evidence folder). Re-pinned by
## task 03-rail-grinding: the state holds the grind of each racer and the snapshot version is 7
## (TD-058); the finish ticks and fractions stay (old and new hashes in repin_first_run.txt of its
## evidence folder).
const PINS: Dictionary[int, Dictionary] = {
	60: {
		"skill_safe": [3794, 0.537312303970785, "6ec493c77a7cf664", "6504e52839fa2b9e"],
		"skill_skilled": [3442, 0.780780945548513, "69b15ee88dbce46f", "16f251742cd2cff1"],
	},
	120: {
		"skill_safe": [7589, 0.0652886996249287, "2ad91571d1e74b22", "752da5ac39b60a4c"],
		"skill_skilled": [6885, 0.8440775067232819, "7286383cc3d0f6aa", "4942f8f65a2cdaf4"],
	},
}
## The perfect actions of the skilled route (tests/flow/record_skill_runs.gd prints it): eleven
## dodges, ten slides, the trick and the landing of the marked launch.
const SKILLED_PERFECT: Dictionary = {
	"perfect_dodge": 11, "perfect_slide": 10, "trick": 1, "perfect_landing": 1,
}
const LONG_TESTS: PackedStringArray = [
	"test_a_second_run_of_each_script_gives_the_same_hashes",
	"test_the_pilot_presses_the_committed_scripts",
]

## The first run of each script and rate, by `"<script> <rate>"`: every test runs on a new instance
## of the suite, so the runs are kept by the script (`static`).
static var _runs: Dictionary[String, Dictionary] = {}


## Four races over the whole course, and in the long run four more and two recordings.
func get_timeout_msec() -> int:
	return 60000


func test_the_skilled_run_finishes_before_the_safe_run_at_both_rates() -> void:
	check_eq(Compare.SCRIPTS, Kit.SKILL_RUN_SCRIPTS, "the scripts of the comparison")
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var safe: Dictionary = first_run(Compare.SAFE_SCRIPT, rate)
		var skilled: Dictionary = first_run(Compare.SKILLED_SCRIPT, rate)
		check_eq(take_engine_errors(), PackedStringArray(), "engine errors %s" % note)
		for facts: Dictionary in [safe, skilled]:
			var script_name: String = facts["script"]
			var about: String = "%s %s" % [script_name, note]
			check_eq(facts["problems"], PackedStringArray(), "why %s is not clean" % about)
			check(float(facts["effective_speed_mps"]) <= Compare.SPEED_CAP + Compare.TOLERANCE,
					"effective speed %s m/s, %s" % [facts["effective_speed_mps"], about])
			var pin: Array = (PINS[rate] as Dictionary)[script_name]
			check_eq(facts["finish_tick"], pin[0], "the finish tick of %s" % about)
			check_eq(facts["finish_fraction"], pin[1], "the finish fraction of %s" % about)
			check_eq(facts["final_hash"], pin[2], "the hash at the finish of %s" % about)
			check_eq(facts["hash_digest"], pin[3], "the hash samples of %s" % about)
			check(int(facts["hash_samples"]) >= 2, "hash samples of %s" % about)
		check(float(skilled["finish_value"]) < float(safe["finish_value"]),
				"the skilled finish %s lies before the safe one %s, %s"
				% [skilled["finish_value"], safe["finish_value"], note])
		var improvement: float = ((float(safe["race_seconds"]) - float(skilled["race_seconds"]))
				/ float(safe["race_seconds"]) * 100.0)
		check(improvement > 0.0, "improvement %s %%, %s" % [improvement, note])


func test_the_safe_script_never_presses_e_or_boost_and_starts_no_action_in_a_window() -> void:
	var recording: RaceInputScript = Kit.load_recording(Compare.SAFE_SCRIPT)
	check_eq(recording.problems(), PackedStringArray(), "problems of the safe script")
	check_eq(recording.hold_count(), 0, "holds of the safe script")
	var bits: int = 0
	for value: int in recording.pressed:
		bits |= value
	check_eq(bits & (InputFrame.POWERSTEP | InputFrame.BOOST | InputFrame.ACTIVE_CARD
			| InputFrame.JUMP_CONTEXT), 0, "E, BOOST, a card or JUMP_CONTEXT in the safe script")
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var safe: Dictionary = first_run(Compare.SAFE_SCRIPT, rate)
		# Every press starts an action, and the formula found none inside a perfect window.
		check_eq(safe["action_starts"], recording.entry_count(), "action starts %s" % note)
		check_eq(safe["window_starts"], [], "starts inside a perfect window %s" % note)
		for key: String in ["flow_granted", "qualified", "skids", "boosts", "overdrives",
				"cashouts", "landing_penalties"]:
			check_eq(safe[key], 0, "%s of the safe run %s" % [key, note])
		check_eq(safe["perfect"], {}, "perfect actions of the safe run %s" % note)


func test_the_skilled_script_uses_every_kind_of_skill_without_cards() -> void:
	var recording: RaceInputScript = Kit.load_recording(Compare.SKILLED_SCRIPT)
	check_eq(recording.problems(), PackedStringArray(), "problems of the skilled script")
	var bits: int = 0
	for value: int in recording.pressed:
		bits |= value
	check_eq(bits & InputFrame.ACTIVE_CARD, 0, "no card")
	check((bits & InputFrame.BOOST) != 0 and (bits & InputFrame.JUMP_CONTEXT) != 0,
			"the skilled script presses BOOST and JUMP_CONTEXT: %d" % bits)
	check(recording.hold_count() >= 2, "holds of E: %d" % recording.hold_count())
	for value: int in recording.hold_bits:
		check_eq(value, InputFrame.POWERSTEP, "a hold holds E alone")
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var skilled: Dictionary = first_run(Compare.SKILLED_SCRIPT, rate)
		check_eq(skilled["perfect"], SKILLED_PERFECT, "perfect actions %s" % note)
		check(int(skilled["qualified"]) >= 2 and int(skilled["mini_turbos"]) >= 1,
				"Powersteps %s and mini-turbos %s, %s" % [skilled["qualified"],
				skilled["mini_turbos"], note])
		check((skilled["cashout_tiers"] as Array).has(2), "a chain of two cashed out %s" % note)
		check(int(skilled["boosts"]) + int(skilled["overdrives"]) >= 1, "a boost %s" % note)
		check(int(skilled["flow_spent"]) > 0 and int(skilled["flow_granted"]) > 0,
				"FLOW granted and spent %s" % note)


## The verdict of plan section 4.2 (`SkillComparisonKit.judge`) on made-up facts: it passes two
## clean runs of each script with equal hashes, a skilled finish before the safe one and speeds at
## the cap, and refuses each fault alone.
func test_the_verdict_refuses_each_breach_of_plan_section_4_2() -> void:
	var good: Array = _fake_runs({})
	var verdict: Dictionary = Compare.judge(good[0], good[1])
	check_eq(verdict["problems"], PackedStringArray(), "problems of a good comparison")
	check(bool(verdict["pass"]), "a good comparison passes")
	check_near(float(verdict["rates"]["60"]["improvement_percent"]), 10.0, 0.000001,
			"the improvement in percent")
	check(bool(verdict["rates"]["60"]["in_band"]), "10 % lies in the band of 06")
	var faults: Dictionary = {
		"a skilled finish equal to the safe one": {"skilled_value": 3794.5},
		"a speed above the cap": {"speed": 18.001},
		"a repeat with other hashes": {"repeat_hash": 9},
		"a run that is not clean": {"problems": PackedStringArray(["hits: 1"])},
		"one run alone": {"single": true},
	}
	for label: String in faults:
		var runs: Array = _fake_runs(faults[label])
		var refused: Dictionary = Compare.judge(runs[0], runs[1])
		check(not bool(refused["pass"]) and not (refused["problems"] as PackedStringArray)
				.is_empty(), "the verdict refuses %s: %s" % [label, refused["problems"]])


func test_the_tool_reads_its_arguments_and_every_experiment_can_run() -> void:
	var settings: Dictionary = {}
	for argument: String in ["--scenario=hold", "--variant=flow_only", "--combo-cap=3",
			"--grace=2.5", "--boost-threshold=30", "--group-cap=60", "--boost-at=overdrive"]:
		check_eq(Tool.parse_argument(argument, settings), "", "the argument %s" % argument)
	check_eq(settings, {"scenario": "hold", "variant": "flow_only", "combo_cap": 3,
			"grace": 2.5, "boost_threshold": 30, "group_cap": 60, "boost_at": "overdrive"},
			"what the arguments set")
	for argument: String in ["--combo-cap=x", "--grace=soon", "--scenario=zigzag",
			"--variant=both", "--boost-at=never", "--speed=3", "combo-cap=3", "--grace"]:
		check_ne(Tool.parse_argument(argument, {}), "", "a wrong argument %s" % argument)
	var flow: FlowConfig = Tool.flow_of(settings)
	check(flow.combo_multiplier_cap == 3 and flow.combo_grace_seconds == 2.5
			and flow.boost_threshold_flow == 30 and flow.boost_spend_flow == 30
			and flow.group_cap_flow == 60
			and flow.powerstep_cashout_variant == FlowConfig.CashoutVariant.FLOW_ONLY,
			"the tunables of the arguments")
	check_eq(Tool.use_of("hold"), Pilot.PowerstepUse.HOLD, "the use of E of --scenario=hold")
	var defaults: FlowConfig = Tool.flow_of({"name": "baseline"})
	check_eq(defaults.combo_multiplier_cap, FlowConfig.new().combo_multiplier_cap,
			"no argument keeps the defaults")
	for experiment: int in Tool.EXPERIMENTS:
		for configuration: Dictionary in Tool.EXPERIMENTS[experiment]:
			check_eq(Tool.flow_of(configuration).problems(), PackedStringArray(),
					"the tunables of %s can run a race" % configuration["name"])


## The long run: the second run of each script at each rate gives the hashes of its first run, so
## the whole verdict of plan section 4.2 holds (`SkillComparisonKit.judge`).
func test_a_second_run_of_each_script_gives_the_same_hashes() -> void:
	var safe_runs: Dictionary = {}
	var skilled_runs: Dictionary = {}
	for rate: int in Kit.RATES:
		safe_runs[rate] = [first_run(Compare.SAFE_SCRIPT, rate),
				Compare.play(Kit.load_recording(Compare.SAFE_SCRIPT), rate)]
		skilled_runs[rate] = [first_run(Compare.SKILLED_SCRIPT, rate),
				Compare.play(Kit.load_recording(Compare.SKILLED_SCRIPT), rate)]
	check_eq(take_engine_errors(), PackedStringArray(), "engine errors of the second runs")
	var verdict: Dictionary = Compare.judge(safe_runs, skilled_runs)
	check_eq(verdict["problems"], PackedStringArray(), "the verdict of plan section 4.2")
	check(bool(verdict["pass"]), "plan section 4.2 holds")


## The long run: the pilot, on the data of today, presses exactly the committed scripts.
func test_the_pilot_presses_the_committed_scripts() -> void:
	for script_name: String in Compare.SCRIPTS:
		var kind: Pilot.Kind = (Pilot.Kind.SAFE if script_name == Compare.SAFE_SCRIPT
				else Pilot.Kind.SKILLED)
		var recorded: Dictionary = Compare.record(kind, null, Pilot.PowerstepUse.CHAIN,
				script_name)
		var recording: RaceInputScript = recorded["recording"]
		var committed: RaceInputScript = Kit.load_recording(script_name)
		check(Tool.same_presses(recording, committed), "the pilot presses %s" % script_name)
		check_eq(recording.description, committed.description, "the description of %s"
				% script_name)
		check_eq(recording.race_seed, committed.race_seed, "the seed of %s" % script_name)


func first_run(script_name: String, rate: int) -> Dictionary:
	var key: String = "%s %d" % [script_name, rate]
	if not _runs.has(key):
		_runs[key] = Compare.play(Kit.load_recording(script_name), rate)
	return _runs[key]


## Made-up runs of both scripts at both rates, two each: a safe finish at 3794.5 (60.0 s), a
## skilled one at 3434.5 (54.0 s), speeds of 12 and 18 m/s, equal hashes, all clean; `fault`
## changes one thing (see `test_the_verdict_refuses_each_breach_of_plan_section_4_2`).
func _fake_runs(fault: Dictionary) -> Array:
	var safe_runs: Dictionary = {}
	var skilled_runs: Dictionary = {}
	for rate: int in Kit.RATES:
		var safe: Array = []
		var skilled: Array = []
		for index: int in 2:
			safe.append(_fake("skill_safe", 3794.5, 60.0, 12.0, 1, PackedStringArray()))
			var hash_value: int = int(fault.get("repeat_hash", 2)) if index == 1 else 2
			skilled.append(_fake("skill_skilled", float(fault.get("skilled_value", 3434.5)),
					54.0, float(fault.get("speed", 18.0)), hash_value,
					fault.get("problems", PackedStringArray())))
		if bool(fault.get("single", false)):
			skilled.resize(1)
		safe_runs[rate] = safe
		skilled_runs[rate] = skilled
	return [safe_runs, skilled_runs]


func _fake(script_name: String, value: float, seconds: float, speed: float, hash_value: int,
		problems: PackedStringArray) -> Dictionary:
	return {
		"script": script_name, "problems": problems, "effective_speed_mps": speed,
		"hashes": PackedInt64Array([7, hash_value]), "finish_value": value,
		"finish_tick": floori(value), "finish_fraction": value - floorf(value),
		"race_seconds": seconds,
	}
