extends "res://tests/harness/suite.gd"
## Gate criterion G1 of docs/plans/PHASE_03.md section 4.1 in the default run: the four committed
## scripts of resources/maps/phase03_scripts/ (the safe baseline, the safe cap at 18 m/s, the
## technical run and the recovery run), written by tests/track_generation/record_route_runs.gd
## from the pilot tests/track_generation/route_run_pilot.gd, each played once per tick rate by
## tests/track_generation/route_run_kit.gd, the eight races stepped side by side. Each run replays
## to its pinned finish (tick and fraction), its hash at the finish and the digest of every sample
## that tests/track_generation/route_comparison.gd recorded in two runs (`PINS`), so it repeats
## them; each run shows what `RouteRunKit.run_problems` asks (clean on its routes, the technical
## alternatives each credited once, the recovery on the elevated branch, no effective speed above
## 18 m/s), and the technical clean finish lies strictly before the safe one at both rates. The
## second run inside this process and the pilot pressing the committed scripts again are tests of
## the long run (`LONG_TESTS`; docs/TESTING_GUIDE.md section 5).
##
## Re-pinning (docs/TESTING_GUIDE.md section 9.3): the pins change only when the movement, the race,
## the FLOW rules, a tunable, the course, the pilot or the byte layout of the state changes on
## purpose; the task that makes such a change records the scripts again, runs the comparison tool,
## replaces `PINS` with its values and gives old and new values in its evidence.

const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const SkillTool := preload("res://tests/flow/skill_comparison.gd")

## Per rate and script: finish tick, fraction, hash at the finish, digest of every hash sample
## (route_comparison.jsonl of development/autonomy/evidence/03-route-runs).
const PINS: Dictionary[int, Dictionary] = {
	60: {
		"route_safe": [3594, 0.5373123040162597, "2065c226dd4e67a6", "3e1bee605094b788"],
		"route_safe_cap": [2461, 0.35994760221044697, "75e1620297e40deb", "7c9871134dcf2e65"],
		"route_technical": [3386, 0.3637355731591779, "7b220ce95c8d8d35", "0d90838da1b35d2a"],
		"route_recovery": [3424, 0.9307993845718714, "65e532abc79a7a10", "62633ea7ce497427"],
	},
	120: {
		"route_safe": [7189, 0.06528869971587817, "55518fdf0e466898", "5e3733eddddc09b1"],
		"route_safe_cap": [4922, 0.7112325844121052, "568102fa01e8bfed", "42bf55ac9d80e111"],
		"route_technical": [6772, 0.5642953457389548, "0c805c0b50abe7f7", "51d86a0f1d433426"],
		"route_recovery": [6849, 0.6886948059682962, "7b31cd361c333fa3", "34ed13795929c26b"],
	},
}
## The routes of each script, in the order in which it takes them.
const ROUTES: Dictionary[String, Array] = {
	"route_safe": [0], "route_safe_cap": [0], "route_technical": [0, 1, 0, 2, 0],
	"route_recovery": [0, 1, 0, 2, 0],
}
const LONG_TESTS: PackedStringArray = [
	"test_a_second_run_of_each_script_gives_the_same_hashes",
	"test_the_pilot_presses_the_committed_scripts",
]

## The first run of each script and rate, by `"<script> <rate>"`: every test runs on a new instance
## of the suite, so the runs are kept by the script (`static`).
static var _runs: Dictionary[String, Dictionary] = {}


## Eight races over the whole course side by side, and in the long run eight more and four
## recordings.
func get_timeout_msec() -> int:
	return 60000


func test_the_committed_scripts_replay_to_their_pinned_finishes_and_hashes() -> void:
	_play_first_runs()
	check_eq(take_engine_errors(), PackedStringArray(), "engine errors")
	for rate: int in Kit.RATES:
		for script_name: String in RouteKit.SCRIPTS:
			var facts: Dictionary = first_run(script_name, rate)
			var about: String = "%s at %d ticks per second" % [script_name, rate]
			var pin: Array = (PINS[rate] as Dictionary)[script_name]
			check_eq(facts["finish_tick"], pin[0], "the finish tick of %s" % about)
			check_eq(facts["finish_fraction"], pin[1], "the finish fraction of %s" % about)
			check_eq(facts["final_hash"], pin[2], "the hash at the finish of %s" % about)
			check_eq(facts["hash_digest"], pin[3], "the hash samples of %s" % about)
			check(int(facts["hash_samples"]) >= 2, "hash samples of %s" % about)
			check(bool(facts["finished"]) and bool(facts["checkpoints_in_order"]),
					"a validated finish of %s" % about)


func test_gate_g1_holds_on_the_committed_runs() -> void:
	_play_first_runs()
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		for script_name: String in RouteKit.SCRIPTS:
			var facts: Dictionary = first_run(script_name, rate)
			check_eq(RouteKit.run_problems(facts), PackedStringArray(),
					"what %s %s lacks" % [script_name, note])
			check_eq(Array(facts["routes"] as PackedInt32Array), ROUTES[script_name],
					"the routes of %s %s" % [script_name, note])
			check(float(facts["effective_speed_mps"]) <= RouteKit.SPEED_CAP + RouteKit.TOLERANCE,
					"effective speed %s m/s of %s %s" % [facts["effective_speed_mps"], script_name,
					note])
		var safe: Dictionary = first_run(RouteKit.SAFE_SCRIPT, rate)
		var technical: Dictionary = first_run(RouteKit.TECHNICAL_SCRIPT, rate)
		check(bool(safe["clean"]) and bool(technical["clean"]), "both clean %s" % note)
		check(float(technical["finish_value"]) < float(safe["finish_value"]),
				"the technical finish %s lies before the safe one %s, %s"
				% [technical["finish_value"], safe["finish_value"], note])
		check(bool(first_run(RouteKit.SAFE_CAP_SCRIPT, rate)["clean"]), "the cap run clean %s"
				% note)
		var recovery: Dictionary = first_run(RouteKit.RECOVERY_SCRIPT, rate)
		check_eq((recovery["hits"] as Array).size(), 1, "one crash of the recovery run %s" % note)
		check_eq(int((recovery["hits"] as Array)[0]["route"]), 1,
				"the crash lies on the elevated branch %s" % note)


func test_the_safe_scripts_press_no_skill_bit_and_the_technical_one_no_card() -> void:
	for script_name: String in [RouteKit.SAFE_SCRIPT, RouteKit.SAFE_CAP_SCRIPT]:
		var recording: RaceInputScript = RouteKit.load_recording(script_name)
		check_eq(recording.problems(), PackedStringArray(), "problems of %s" % script_name)
		check_eq(recording.hold_count(), 0, "holds of %s" % script_name)
		var bits: int = 0
		for value: int in recording.pressed:
			bits |= value
		check_eq(bits & (InputFrame.POWERSTEP | InputFrame.BOOST | InputFrame.ACTIVE_CARD
				| InputFrame.JUMP_CONTEXT), 0, "E, BOOST, a card or JUMP_CONTEXT in %s"
				% script_name)
	check_eq(RouteKit.load_recording(RouteKit.SAFE_CAP_SCRIPT).recorded_speed_mps,
			RouteKit.SPEED_CAP, "the cap run runs at 18 m/s")
	for script_name: String in [RouteKit.TECHNICAL_SCRIPT, RouteKit.RECOVERY_SCRIPT]:
		var recording: RaceInputScript = RouteKit.load_recording(script_name)
		check_eq(recording.problems(), PackedStringArray(), "problems of %s" % script_name)
		var bits: int = 0
		for value: int in recording.pressed:
			bits |= value
		check_eq(bits & InputFrame.ACTIVE_CARD, 0, "no card in %s" % script_name)
		check((bits & InputFrame.BOOST) != 0 and (bits & InputFrame.JUMP_CONTEXT) != 0,
				"%s presses BOOST and JUMP_CONTEXT: %d" % [script_name, bits])


## The verdict of plan section 4.1 (`RouteRunKit.judge`) on the first runs taken twice (the
## repeat with equal hashes), and each breach alone on a changed copy of one fact.
func test_the_verdict_refuses_each_breach_of_plan_section_4_1() -> void:
	_play_first_runs()
	check(bool(RouteKit.judge(_paired({}))["pass"]), "the committed runs pass")
	var technical_60: Dictionary = first_run(RouteKit.TECHNICAL_SCRIPT, 60)
	var safe_60: Dictionary = first_run(RouteKit.SAFE_SCRIPT, 60)
	var faults: Dictionary = {
		"a technical finish equal to the safe one": [RouteKit.TECHNICAL_SCRIPT, "finish_value",
				safe_60["finish_value"]],
		"a speed above the cap": [RouteKit.SAFE_CAP_SCRIPT, "effective_speed_mps", 18.001],
		"a safe run on a branch": [RouteKit.SAFE_SCRIPT, "routes", PackedInt32Array([0, 1, 0])],
		"a technical run that is not clean": [RouteKit.TECHNICAL_SCRIPT, "problems",
				PackedStringArray(["hits: 1"])],
		"a rail credited twice": [RouteKit.TECHNICAL_SCRIPT, "credited",
				_credited_twice(technical_60)],
		"a recovery without its crash": [RouteKit.RECOVERY_SCRIPT, "hits", []],
		"a repeat with other hashes": [RouteKit.SAFE_SCRIPT, "hashes", PackedInt64Array([1, 2])],
	}
	for label: String in faults:
		var refused: Dictionary = RouteKit.judge(_paired({label: faults[label]}))
		check(not bool(refused["pass"]) and not (refused["problems"] as PackedStringArray)
				.is_empty(), "the verdict refuses %s: %s" % [label, refused["problems"]])


## The long run: the second run of each script at each rate gives the hashes of its first run, so
## the whole verdict of plan section 4.1 holds (`RouteRunKit.judge`).
func test_a_second_run_of_each_script_gives_the_same_hashes() -> void:
	_play_first_runs()
	var recordings: Array[RaceInputScript] = []
	var rates: PackedInt32Array = PackedInt32Array()
	for script_name: String in RouteKit.SCRIPTS:
		for rate: int in Kit.RATES:
			recordings.append(RouteKit.load_recording(script_name))
			rates.append(rate)
	var second: Array[Dictionary] = RouteKit.play_all(recordings, rates)
	check_eq(take_engine_errors(), PackedStringArray(), "engine errors of the second runs")
	var runs: Dictionary = {}
	for index: int in second.size():
		var name: String = second[index]["script"]
		if not runs.has(name):
			runs[name] = {}
		(runs[name] as Dictionary)[rates[index]] = [first_run(name, rates[index]), second[index]]
	var verdict: Dictionary = RouteKit.judge(runs)
	check_eq(verdict["problems"], PackedStringArray(), "the verdict of plan section 4.1")
	check(bool(verdict["pass"]), "plan section 4.1 holds")


## The long run: the pilot, on the data of today, presses exactly the committed scripts.
func test_the_pilot_presses_the_committed_scripts() -> void:
	for script_name: String in RouteKit.SCRIPTS:
		var recording: RaceInputScript = RouteKit.record(script_name)["recording"]
		var committed: RaceInputScript = RouteKit.load_recording(script_name)
		check(SkillTool.same_presses(recording, committed), "the pilot presses %s" % script_name)
		check_eq(recording.description, committed.description, "the description of %s"
				% script_name)
		check_eq(recording.race_seed, committed.race_seed, "the seed of %s" % script_name)
		check_eq(recording.recorded_speed_mps, committed.recorded_speed_mps, "the speed of %s"
				% script_name)


func first_run(script_name: String, rate: int) -> Dictionary:
	_play_first_runs()
	return _runs["%s %d" % [script_name, rate]]


## The first run of every script at every rate, stepped side by side, once per process.
func _play_first_runs() -> void:
	if not _runs.is_empty():
		return
	var recordings: Array[RaceInputScript] = []
	var rates: PackedInt32Array = PackedInt32Array()
	for script_name: String in RouteKit.SCRIPTS:
		for rate: int in Kit.RATES:
			recordings.append(RouteKit.load_recording(script_name))
			rates.append(rate)
	var facts: Array[Dictionary] = RouteKit.play_all(recordings, rates)
	for index: int in facts.size():
		_runs["%s %d" % [facts[index]["script"], rates[index]]] = facts[index]


## The first runs as `RouteRunKit.judge` takes them, each run twice; `faults` maps a label to
## [script, fact, value]: the second run of that script at 60 ticks per second (both runs for the
## hashes of the first) gets that value.
func _paired(faults: Dictionary) -> Dictionary:
	var runs: Dictionary = {}
	for script_name: String in RouteKit.SCRIPTS:
		var by_rate: Dictionary = {}
		for rate: int in Kit.RATES:
			var first: Dictionary = first_run(script_name, rate)
			var second: Dictionary = first.duplicate()
			for label: String in faults:
				var fault: Array = faults[label]
				if fault[0] == script_name and rate == 60:
					second[fault[1]] = fault[2]
					if fault[1] != "hashes":
						first = second
			by_rate[rate] = [first, second]
		runs[script_name] = by_rate
	return runs


static func _credited_twice(facts: Dictionary) -> Dictionary:
	var credited: Dictionary = (facts["credited"] as Dictionary).duplicate()
	credited["rail 4801"] = 2
	return credited
