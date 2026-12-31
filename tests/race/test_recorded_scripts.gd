extends "res://tests/harness/suite.gd"
## The recorded input scripts of the greybox course (docs/plans/PHASE_01.md sections 3, 4.1 and
## 4.4; docs/TECHNICAL_PLAN.md TD-033): ten clean scripts, one recorded at the speed cap, and
## the three recovery scenarios, as data under resources/maps/greybox_scripts/ with times in
## seconds. `CleanFinishChecker` applies the definition of a clean finish; this suite runs every
## clean script at each tick rate and asks it for its verdict, and shows what it refuses.
##
## The second run of the definition (the same set-up and inputs give the same state hashes)
## is the test of the long run `test_a_second_run_of_each_clean_script_gives_the_same_hashes`
## (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md sections 5 and 9.6): it runs every
## clean script a second time, for its state hashes alone (`repeat_hashes`). The default run
## checks one run of each script and rate against everything else of the definition and
## against its pinned hash at the finish, whose bytes hold the finish tick and the fraction of
## the racer; tests/race/test_race_determinism.gd runs a race of four of these scripts once per
## rate in the default run against its pins (and a second time in the long run).
##
## Re-pinning (docs/TESTING_GUIDE.md section 9.3): the hash at the finish of each script is
## pinned per rate. It changes only when the rules of the movement or of the race, a tunable, a
## shape, the course, the script or the byte layout of the state changes on purpose; the task
## that makes such a change replaces the values of `PINNED` with the ones that the failing
## checks print (or records the scripts again with tests/race/record_scripts.gd), and says so
## in its evidence.

const Kit := preload("res://tests/race/race_kit.gd")

## What each recovery scenario runs into: the type of its event, the proxy, and the text of
## the checker for it.
const RECOVERIES: Dictionary[String, Dictionary] = {
	"recovery_minor": {"type": "hit", "proxy": 12, "reason": "hits: 1"},
	"recovery_major": {"type": "hit", "proxy": 202, "reason": "hits: 1"},
	"recovery_fall": {"type": "fell", "proxy": 142, "reason": "falls: 1"},
}
## The hash at the finish of every script, per tick rate. A state holds the skill attempts of
## its racer (TD-048), so the hashes of `clean_02` and `clean_03`, whose races end in the same
## place, differ since task 02-perfect-dodge-slide. Re-pinned by task 02-flow-meter-boost: the
## state holds the FLOW fields and the snapshot version is 2 (TD-047). Re-pinned by task
## 02-perfect-dodge-slide: the state holds the skill attempts and the snapshot version is 3
## (TD-048). The scripts press neither E nor Shift, so their finish ticks and fractions stay
## (`FINISHES`, the regression anchor of docs/plans/PHASE_02.md section 3 item 4); every action
## of theirs starts before its perfect window and earns no FLOW (old and new values, and the
## run of tests/flow/script_flow.gd, in the COMMANDS.md of each evidence folder). Re-pinned by
## task 02-powerstep-chain: the state holds the Powerstep state and the Powerstep flag of each
## attempt, and the snapshot version is 4 (TD-049); the scripts never hold E, so no skid starts
## and every finish stays (old and new values of the 28 pins in section 4.7 of its COMMANDS.md).
## Re-pinned by task 02-trick-landing: the state holds the launch of each racer and the snapshot
## version is 5 (TD-050); the ramp lies where no script goes, so every finish stays (old and new
## values of the 28 pins in repin_first_run.txt and COMMANDS.md of its evidence folder).
## Re-pinned by task 03-route-graph: the state holds the mapped progress of each racer and the
## snapshot version is 6 (TD-057); on route 0 that progress is the position, so every movement and
## finish stays (old and new values of the 28 pins in repin_first_run.txt of its evidence folder).
## Re-pinned by task 03-rail-grinding: the state holds the grind of each racer and the snapshot
## version is 7 (TD-058); the course has no rail, so that state stays empty and every movement and
## finish stays (old and new values of the 28 pins in repin_first_run.txt of its evidence folder).
const PINNED: Dictionary[int, Dictionary] = {
	60: {
		"clean_01": "685b725b88fe0df4", "clean_02": "227648e83b2501a1",
		"clean_03": "5b161d21d5c9a284", "clean_04": "102edbdc317e58aa",
		"clean_05": "46a9259ef3be7632", "clean_06": "22256d5bf93a9877",
		"clean_07": "4830efe1d86adde8", "clean_08": "6f7daae7d591afbd",
		"clean_09": "70f92251777209ce", "clean_10": "46d201c3802864bb",
		"clean_18": "42e1db2f7d47ee66", "recovery_minor": "6373f4b5f642832a",
		"recovery_major": "5d7414194faff6d7", "recovery_fall": "1d70ed2e73c75409",
	},
	120: {
		"clean_01": "13bd713002bfccac", "clean_02": "519fc802de4923ab",
		"clean_03": "4e615a14a3bfd085", "clean_04": "6a79239fc8a6098b",
		"clean_05": "1ae5e0e009796173", "clean_06": "2bebdb1f0946a2a2",
		"clean_07": "32f0261deee593d7", "clean_08": "16e69425f4a4a09e",
		"clean_09": "1035ed4cd1b7a17b", "clean_10": "2a918198063dabd9",
		"clean_18": "0ab054046a045597", "recovery_minor": "5555333a293a3c34",
		"recovery_major": "5c8f7fb5a1212087", "recovery_fall": "79e7f7117bdfbd2c",
	},
}
## The finish tick and the fraction of every script, per tick rate, as Phase 01 left them: the
## ten clean scripts at 60 ticks per second as in gate G1 of Phase 01
## (development/autonomy/evidence/GATE-01/finish_runs_gate.jsonl), every value equal to the run
## of the same script on the course without its skill opportunities (tests/flow/script_flow.gd).
const FINISHES: Dictionary[int, Dictionary] = {
	60: {
		"clean": [3794, 0.537312303970785], "clean_18": [2594, 0.6932809355639913],
		"recovery_minor": [3801, 0.57138999135803], "recovery_major": [3881, 0.805968455983178],
		"recovery_fall": [3942, 0.537312303927584],
	},
	120: {
		"clean": [7589, 0.0652886996249287], "clean_18": [5189, 0.3778992511191939],
		"recovery_minor": [7603, 0.12940349855054378],
		"recovery_major": [7762, 0.5979330500495966],
		"recovery_fall": [7884, 0.06528869961810749],
	},
}
const NOT_SAME_HASHES: String = "the second run does not give the same state hashes"
const TOLERANCE: float = 0.000000001

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
const LONG_TESTS: PackedStringArray = [
	"test_a_second_run_of_each_clean_script_gives_the_same_hashes",
]

## The checker of the first run of each clean script, by `"<script> <rate>"`, kept for the
## second run of the long run: every test runs on a new instance of the suite, so the checkers
## are kept by the script (`static`).
static var _first_runs: Dictionary[String, CleanFinishChecker] = {}


## Ten races over the whole course at one rate take some seconds.
func get_timeout_msec() -> int:
	return 60000


## The 14 scripts of Phase 01, the recovery script with skill actions of task
## 02-skill-gate-suites (`Kit.SKILL_RECOVERY_SCRIPT`), which tests/flow/test_recovery_with_flow.gd
## plays, and the safe and the skilled script of task 02-skilled-vs-safe (`Kit.SKILL_RUN_SCRIPTS`),
## which tests/flow/test_skilled_vs_safe.gd plays; the suites of Phase 01 play the 14 alone.
func test_the_folder_holds_seventeen_scripts_that_a_race_can_play() -> void:
	var expected: PackedStringArray = all_scripts()
	expected.sort()
	var in_folder: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(Kit.SCRIPT_FOLDER):
		if file.ends_with(".tres"):
			in_folder.append(file.trim_suffix(".tres"))
	in_folder.sort()
	check_eq(in_folder, expected, "the scripts of %s" % Kit.SCRIPT_FOLDER)
	check_eq(Kit.CLEAN_SCRIPTS.size(), 10, "clean scripts of gate criterion G1")
	check_eq(Kit.RECOVERY_SCRIPTS.size(), 3, "recovery scenarios")
	var course: RaceCourse = Kit.load_course()
	var movement: MovementConfig = Kit.load_movement()
	for script_name: String in expected:
		var recording: RaceInputScript = Kit.load_recording(script_name)
		if not check_not_null(recording, "%s is a RaceInputScript" % script_name):
			continue
		check_eq(recording.problems(), PackedStringArray(), "problems of %s" % script_name)
		check_eq(recording.script_id, script_name, "the id of %s is its file name" % script_name)
		check_eq(recording.course_id, course.course_id, "the course of %s" % script_name)
		check(recording.slot < course.start_lanes.size(), "%s has a start lane" % script_name)
		check(recording.entry_count() >= 10, "presses of %s: %d"
				% [script_name, recording.entry_count()])
		check(recording.description.length() > 10, "%s says what it does" % script_name)
		var speed: float = movement.base_speed_mps
		if script_name == Kit.FAST_SCRIPT:
			speed = movement.speed_cap_mps
		check_eq(recording.recorded_speed_mps, speed, "the speed of %s" % script_name)
		# The data holds seconds: every press lies inside the hard limit of the course.
		var last: float = recording.times_seconds[recording.entry_count() - 1]
		check(last > 10.0 and last < course.time_limit_seconds,
				"the last press of %s comes after %s s" % [script_name, last])
		var text: String = FileAccess.get_file_as_string(Kit.SCRIPT_FOLDER + script_name + ".tres")
		check_contains(text, "times_seconds = PackedFloat64Array(", "the data of %s" % script_name)


func test_the_ten_clean_scripts_differ_from_each_other() -> void:
	var seen: Dictionary[String, String] = {}
	var seeds: Dictionary[int, bool] = {}
	var slots: Dictionary[int, bool] = {}
	for script_name: String in Kit.CLEAN_SCRIPTS:
		var recording: RaceInputScript = Kit.load_recording(script_name)
		var presses: String = "%d %s %s" % [recording.slot, recording.times_seconds,
				recording.pressed]
		check(not seen.has(presses), "%s has the presses of %s" % [script_name,
				seen.get(presses, "no other script")])
		seen[presses] = script_name
		seeds[recording.race_seed] = true
		slots[recording.slot] = true
	check_eq(seen.size(), 10, "different scripts")
	check_eq(seeds.size(), 10, "different race seeds")
	check_eq(slots.size(), RaceState.MAX_RACERS, "every slot has a clean script")


func test_the_ten_clean_scripts_are_clean_at_60_ticks_per_second() -> void:
	check_clean_scripts(60, Kit.CLEAN_SCRIPTS)


func test_the_ten_clean_scripts_are_clean_at_120_ticks_per_second() -> void:
	check_clean_scripts(120, Kit.CLEAN_SCRIPTS)


func test_a_script_is_clean_at_18_metres_per_second_set_through_the_tunables() -> void:
	var recording: RaceInputScript = Kit.load_recording(Kit.FAST_SCRIPT)
	var cap: float = Kit.load_movement().speed_cap_mps
	check_eq(cap, 18.0, "the speed cap of the tunables")
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.setup_for(recording, rate)
		check_eq(race_setup.movement.base_speed_mps, cap, "the base speed of the set-up, %s" % note)
		var checker: CleanFinishChecker = check_clean_scripts(rate,
				PackedStringArray([Kit.FAST_SCRIPT]))
		# The race lasts as long as the course is at 18 m/s, plus the eased start.
		var summary: Dictionary = checker.summary()
		var seconds: float = (float(int(summary["racing_ticks"]) - 1)
				+ float(summary["finish_fraction"])) * race_setup.config.tick_seconds()
		var at_cap: float = race_setup.course.finish_s / cap
		check(seconds > at_cap and seconds < at_cap + 1.0,
				"race time %s s; the course at the cap takes %s s, %s" % [seconds, at_cap, note])


## The long run (`LONG_TESTS`): the second run of each of the ten clean scripts and of the
## script at the speed cap, at both rates, gives the state hashes of its first run, and with them
## the verdict of `CleanFinishChecker.verdict` is empty. The first run is the one of the tests
## above when they ran in this process, otherwise it is made here.
func test_a_second_run_of_each_clean_script_gives_the_same_hashes() -> void:
	var script_names: PackedStringArray = Kit.CLEAN_SCRIPTS.duplicate()
	script_names.append(Kit.FAST_SCRIPT)
	for rate: int in Kit.RATES:
		for script_name: String in script_names:
			var note: String = "%s at %d ticks per second" % [script_name, rate]
			var recording: RaceInputScript = Kit.load_recording(script_name)
			var checker: CleanFinishChecker = first_run(script_name, rate)
			var repeat: PackedInt64Array = repeat_hashes(recording, rate)
			var engine_errors: PackedStringArray = take_engine_errors()
			# The verdict of `CleanFinishChecker.verdict`, with the hashes of the second run.
			var verdict: PackedStringArray = checker.problems()
			if repeat != checker.get_hashes() or repeat.is_empty():
				verdict.append(NOT_SAME_HASHES)
			if engine_errors.size() != 0:
				verdict.append("engine errors: %d" % engine_errors.size())
			check_eq(verdict, PackedStringArray(), "why the race of %s is not a clean finish"
					% note)
			check(checker.get_hashes().size() >= 2 and checker.get_hashes() == repeat,
					"the second run gives the same %d hashes, %s"
					% [checker.get_hashes().size(), note])


## The six races (three scripts, two rates) are set up one after the other, stepped side by side
## (`Kit.run_side_by_side`) and then judged one by one.
func test_the_three_recovery_scripts_reach_a_validated_finish() -> void:
	var runs: Array[Dictionary] = []
	for rate: int in Kit.RATES:
		for script_name: String in Kit.RECOVERY_SCRIPTS:
			runs.append(prepare_recovery_run(script_name, rate))
	Kit.run_side_by_side(step_recovery_run.bind(runs), runs.size())
	for run: Dictionary in runs:
		check_recovery_run(run)


func test_the_checker_refuses_what_is_not_a_clean_finish() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		# A course that ends before its first hazard: a racer without input finishes cleanly.
		var first: CleanFinishChecker = open_run(rate, 1.0, true, 0.0)
		var second: CleanFinishChecker = open_run(rate, 1.0, true, 0.0)
		check_eq(first.problems(), PackedStringArray(), "problems of a clean run, %s" % note)
		check_eq(first.verdict(second, 0), PackedStringArray(), "its verdict, %s" % note)
		check(first.is_done() and first.has_finished(), "the checker saw the finish, %s" % note)
		check(first.get_hashes().size() >= 2, "hashes taken: %d, %s"
				% [first.get_hashes().size(), note])
		check_eq(first.verdict(second, 1), PackedStringArray(["engine errors: 1"]),
				"one engine error, %s" % note)
		check_eq(first.verdict(null, 0), PackedStringArray([NOT_SAME_HASHES]),
				"no second run, %s" % note)
		# A second run that was another race: a slower racer.
		var other: CleanFinishChecker = open_run(rate, 0.9, true, 0.0)
		check_eq(other.problems(), PackedStringArray(), "the slower run is clean in itself")
		check_eq(first.verdict(other, 0), PackedStringArray([NOT_SAME_HASHES]),
				"a second run with other hashes, %s" % note)
		# A run that the checker did not see from its first countdown tick.
		var late: CleanFinishChecker = open_run(rate, 1.0, false, 0.0)
		check_eq(late.problems(), PackedStringArray([
				"the run was not observed from the first countdown tick"]),
				"a run seen from the first racing tick on, %s" % note)
		# A race that ends by its limit before the racer has finished.
		var unfinished: CleanFinishChecker = open_run(rate, 1.0, true, 1.0)
		check(unfinished.is_done() and not unfinished.has_finished(),
				"the checker saw the end without a finish, %s" % note)
		check_eq(unfinished.problems(), PackedStringArray([
				"the racer did not cross the finish gate", "checkpoints passed in order: 1 of 2"]),
				"a race that the limit ended, %s" % note)
		# After the finish the checker looks no further.
		var summary: Dictionary = first.summary()
		check_eq(summary["finish_tick"], int(summary["countdown_ticks"])
				+ int(summary["racing_ticks"]) - 1, "the finish is the last tick it counted")


func test_a_script_player_turns_seconds_into_the_ticks_of_its_race() -> void:
	var recording: RaceInputScript = RaceInputScript.new()
	recording.slot = 2
	recording.times_seconds = PackedFloat64Array([0.0, 0.5, 0.502, 1.0, 2.26])
	recording.pressed = PackedInt32Array([InputFrame.JUMP, InputFrame.LANE_LEFT, InputFrame.SLIDE,
			InputFrame.LANE_RIGHT, InputFrame.JUMP_CONTEXT])
	check_eq(recording.problems(), PackedStringArray(), "problems of the script")
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var config: SimulationConfig = Kit.load_simulation(rate)
		var start_tick: int = config.seconds_to_ticks(3.0)
		var player: InputScriptPlayer = InputScriptPlayer.new(recording, config, start_tick)
		check_eq(player.get_slot(), 2, "the slot of the script, %s" % note)
		check_eq(player.pressed_at(start_tick), InputFrame.JUMP,
				"a press at 0 s belongs to the first racing tick, %s" % note)
		var half: int = start_tick + roundi(0.5 * float(rate))
		check_eq(player.pressed_at(half), InputFrame.LANE_LEFT | InputFrame.SLIDE,
				"two entries of one tick are pressed together, %s" % note)
		check_eq(player.pressed_at(half + 1), 0, "nothing in the tick after, %s" % note)
		check_eq(player.pressed_at(start_tick + rate), InputFrame.LANE_RIGHT,
				"a press at 1 s, %s" % note)
		var last: int = start_tick + roundi(2.26 * float(rate))
		check_eq(player.pressed_at(last), InputFrame.JUMP_CONTEXT,
				"a time between two ticks goes to the nearest one, %s" % note)
		check_eq(player.last_tick(), last, "the last tick with a press, %s" % note)
		check_eq(player.pressed_at(start_tick - 1), 0, "nothing in the countdown, %s" % note)
		var frame: InputFrame = player.frame_at(half)
		check(frame.tick == half and frame.pressed == (InputFrame.LANE_LEFT | InputFrame.SLIDE)
				and frame.held == 0, "the frame of a tick, %s" % note)
		var inputs: Array[InputFrame] = []
		player.write_frame(half, inputs)
		check_eq(inputs.size(), 3, "the list grows to the slot of the script, %s" % note)
		check(inputs[0] == null and inputs[1] == null and inputs[2].tick == half,
				"the frame stands at the place of its slot, %s" % note)
		player.write_frame(half + 1, inputs)
		check(inputs.size() == 3 and inputs[2].tick == half + 1 and inputs[2].pressed == 0,
				"the next tick replaces it, %s" % note)
	var empty: InputScriptPlayer = InputScriptPlayer.new(RaceInputScript.new(),
			Kit.load_simulation(Kit.RATES[0]), 0)
	check_eq(empty.last_tick(), -1, "the last tick of a script without presses")


func test_a_script_with_a_problem_names_it() -> void:
	var cases: Dictionary[String, RaceInputScript] = {}
	for label: String in ["a slot that does not exist", "a speed of zero",
			"lists of different lengths", "a negative time", "times that go back",
			"an entry that presses nothing", "a bit that is no action"]:
		var recording: RaceInputScript = RaceInputScript.new()
		recording.times_seconds = PackedFloat64Array([0.5, 1.0])
		recording.pressed = PackedInt32Array([InputFrame.JUMP, InputFrame.SLIDE])
		cases[label] = recording
	cases["a slot that does not exist"].slot = RaceState.MAX_RACERS
	cases["a speed of zero"].recorded_speed_mps = 0.0
	cases["lists of different lengths"].pressed = PackedInt32Array([InputFrame.JUMP])
	cases["a negative time"].times_seconds = PackedFloat64Array([-0.5, 1.0])
	cases["times that go back"].times_seconds = PackedFloat64Array([1.0, 0.5])
	cases["an entry that presses nothing"].pressed = PackedInt32Array([InputFrame.JUMP, 0])
	cases["a bit that is no action"].pressed = PackedInt32Array([InputFrame.JUMP,
			InputFrame.ALL_ACTIONS + 1])
	# The holds of task 02-skilled-vs-safe: each fault alone gives one problem.
	for label: String in ["hold lists of different lengths", "a hold that ends as it starts",
			"a hold that starts before 0 s", "holds that overlap",
			"a hold of a bit that is no action", "a hold that holds nothing"]:
		var recording: RaceInputScript = RaceInputScript.new()
		recording.hold_from_seconds = PackedFloat64Array([0.5, 1.5])
		recording.hold_until_seconds = PackedFloat64Array([1.0, 2.0])
		recording.hold_bits = PackedInt32Array([InputFrame.POWERSTEP, InputFrame.POWERSTEP])
		cases[label] = recording
	cases["hold lists of different lengths"].hold_bits = PackedInt32Array([InputFrame.POWERSTEP])
	cases["a hold that ends as it starts"].hold_until_seconds = PackedFloat64Array([0.5, 2.0])
	cases["a hold that starts before 0 s"].hold_from_seconds = PackedFloat64Array([-0.5, 1.5])
	cases["holds that overlap"].hold_from_seconds = PackedFloat64Array([0.5, 0.9])
	cases["a hold of a bit that is no action"].hold_bits = PackedInt32Array([
			InputFrame.ALL_ACTIONS + 1, InputFrame.POWERSTEP])
	cases["a hold that holds nothing"].hold_bits = PackedInt32Array([InputFrame.POWERSTEP, 0])
	for label: String in cases:
		check_eq(cases[label].problems().size(), 1, "problems of a script with %s: %s"
				% [label, cases[label].problems()])
	var good: RaceInputScript = RaceInputScript.new()
	good.times_seconds = PackedFloat64Array([0.5, 0.5, 1.0])
	good.pressed = PackedInt32Array([InputFrame.JUMP, InputFrame.SLIDE, InputFrame.ALL_ACTIONS])
	check_eq(good.problems(), PackedStringArray(), "two presses at one time are no problem")
	good.hold_from_seconds = PackedFloat64Array([0.5, 1.0])
	good.hold_until_seconds = PackedFloat64Array([1.0, 1.25])
	good.hold_bits = PackedInt32Array([InputFrame.POWERSTEP, InputFrame.POWERSTEP])
	check_eq(good.problems(), PackedStringArray(), "a hold that starts where the last one ends")
	check_eq(good.hold_count(), 2, "the holds of the script")
	check_eq(RaceInputScript.new().problems(), PackedStringArray(), "nor is an empty script")


## The holds of a script (task 02-skilled-vs-safe): the bits are down from the tick of the start
## of a hold up to, not including, the tick of its end, and pressed in its first tick, as the
## input sampler gives a key that goes down; a hold whose times fall into one tick is a press
## shorter than one tick; outside its holds a script holds nothing.
func test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end() -> void:
	var recording: RaceInputScript = RaceInputScript.new()
	recording.times_seconds = PackedFloat64Array([0.5])
	recording.pressed = PackedInt32Array([InputFrame.LANE_LEFT])
	recording.hold_from_seconds = PackedFloat64Array([0.5, 2.0])
	recording.hold_until_seconds = PackedFloat64Array([1.25, 2.002])
	recording.hold_bits = PackedInt32Array([InputFrame.POWERSTEP, InputFrame.POWERSTEP])
	check_eq(recording.problems(), PackedStringArray(), "problems of the script")
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var config: SimulationConfig = Kit.load_simulation(rate)
		var start_tick: int = config.seconds_to_ticks(3.0)
		var player: InputScriptPlayer = InputScriptPlayer.new(recording, config, start_tick)
		var first: int = start_tick + roundi(0.5 * float(rate))
		var end: int = start_tick + roundi(1.25 * float(rate))
		var frame: InputFrame = player.frame_at(first)
		check(frame.pressed == (InputFrame.LANE_LEFT | InputFrame.POWERSTEP)
				and frame.held == InputFrame.POWERSTEP,
				"the first tick of a hold presses and holds its bits, %s" % note)
		frame = player.frame_at(first + 1)
		check(frame.pressed == 0 and frame.held == InputFrame.POWERSTEP,
				"the next tick holds them without a press, %s" % note)
		check_eq(player.held_at(end - 1), InputFrame.POWERSTEP,
				"down up to the tick before the end, %s" % note)
		frame = player.frame_at(end)
		check(frame.pressed == 0 and frame.held == 0, "up in the tick of the end, %s" % note)
		check_eq(player.held_at(first - 1), 0, "nothing held before the hold, %s" % note)
		var tap: int = start_tick + roundi(2.0 * float(rate))
		check(player.pressed_at(tap) == InputFrame.POWERSTEP and player.held_at(tap) == 0,
				"a hold inside one tick is a press shorter than one tick, %s" % note)
		check_eq(player.last_tick(), tap, "the last tick with a press, %s" % note)
	# A script of Phase 01 holds nothing in any tick of its race.
	var phase_01: RaceInputScript = Kit.load_recording(Kit.CLEAN_SCRIPTS[0])
	check_eq(phase_01.hold_count(), 0, "the holds of %s" % Kit.CLEAN_SCRIPTS[0])
	var config_60: SimulationConfig = Kit.load_simulation(Kit.RATES[0])
	var clean: InputScriptPlayer = InputScriptPlayer.new(phase_01, config_60, 0)
	var held: int = 0
	for tick: int in clean.last_tick() + 1:
		held |= clean.held_at(tick)
	check_eq(held, 0, "no bit is held in a race of %s" % Kit.CLEAN_SCRIPTS[0])


func all_scripts() -> PackedStringArray:
	var names: PackedStringArray = Kit.CLEAN_SCRIPTS.duplicate()
	names.append(Kit.FAST_SCRIPT)
	names.append_array(Kit.RECOVERY_SCRIPTS)
	names.append(Kit.SKILL_RECOVERY_SCRIPT)
	names.append_array(Kit.SKILL_RUN_SCRIPTS)
	return names


## Runs each script once at one rate and checks that the checker finds no problem in the run
## and the engine logged no error, that its events are those of a clean race, and that its hash
## at the finish is the pinned one. The second run of the definition is the test of the long
## run (`test_a_second_run_of_each_clean_script_gives_the_same_hashes`), which takes the
## checkers kept here. Returns the checker of the last script.
func check_clean_scripts(rate: int, script_names: PackedStringArray) -> CleanFinishChecker:
	var checker: CleanFinishChecker = null
	var pinned: Dictionary = PINNED.get(rate, {})
	var races: Dictionary[int, String] = {}
	# The races of the scripts are stepped side by side (`Kit.play_all`) and judged one by one
	# below; an error that the engine logged during any of them counts against each of them.
	var recordings: Array[RaceInputScript] = []
	for script_name: String in script_names:
		recordings.append(Kit.load_recording(script_name))
	var plays: Array[Dictionary] = Kit.play_all(recordings, rate)
	var engine_errors: PackedStringArray = take_engine_errors()
	for index: int in script_names.size():
		var script_name: String = script_names[index]
		var note: String = "%s at %d ticks per second" % [script_name, rate]
		var first: Dictionary = plays[index]
		checker = first["checker"]
		_first_runs[run_key(script_name, rate)] = checker
		# The verdict of `CleanFinishChecker.verdict` without its second run.
		var verdict: PackedStringArray = checker.problems()
		if engine_errors.size() != 0:
			verdict.append("engine errors: %d" % engine_errors.size())
		check_eq(verdict, PackedStringArray(), "why the race of %s is not a clean finish" % note)
		check(checker.get_hashes().size() >= 2, "hashes taken: %d, %s"
				% [checker.get_hashes().size(), note])
		var summary: Dictionary = checker.summary()
		var simulation: RaceSimulation = first["simulation"]
		check_eq(summary["countdown_ticks"], simulation.get_start_tick(),
				"the run was seen from its first countdown tick, %s" % note)
		check_eq(summary["finish_tick"], simulation.get_tick() - 1,
				"the finish is the last tick of the race, %s" % note)
		var fraction: float = summary["finish_fraction"]
		check(fraction > 0.0 and fraction <= 1.0, "the fraction of the finish tick: %s, %s"
				% [fraction, note])
		var events: Array[RaceEvent] = first["events"]
		var types: PackedStringArray = PackedStringArray()
		for event: RaceEvent in events:
			types.append(String(event.type))
		check_eq(types, PackedStringArray(["race_started", "checkpoint_passed",
				"checkpoint_passed", "checkpoint_passed", "finished", "race_ended"]),
				"the events of the race of %s" % note)
		check_eq(summary["final_hash"], pinned.get(script_name, "<no pin>"),
				"pinned hash at the finish of %s" % note)
		check_finish(rate, script_name, summary, note)
		# Different scripts are different races: no two give the same hashes on their way.
		var writer: CanonicalWriter = CanonicalWriter.new()
		for sample: int in checker.get_hashes():
			writer.write_s64(sample)
		var on_the_way: int = SimHash.hash_bytes(writer.to_bytes())
		check(not races.has(on_the_way), "the race of %s differs from the race of %s"
				% [note, races.get(on_the_way, "every other script")])
		races[on_the_way] = script_name
	return checker


## The second run of a script (docs/TESTING_GUIDE.md section 9.6, saving 1): the same set-up and
## inputs without a checker, and the state hash wherever `CleanFinishChecker` takes one: after
## every `HASH_INTERVAL_TICKS`-th tick, and after the tick in which its racer finished or the
## race ended, which is the last. A sampling rule that differed from the checker's would give
## other hashes, so the comparison fails rather than passes on such a difference.
func repeat_hashes(recording: RaceInputScript, rate: int) -> PackedInt64Array:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var hashes: PackedInt64Array = PackedInt64Array()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var done: bool = false
	while not done and simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		for event: RaceEvent in simulation.step(inputs):
			done = done or event.type == RaceEvents.RACE_ENDED or (
					event.type == RaceEvents.FINISHED and event.actor_slot == recording.slot)
		if done or simulation.get_tick() % CleanFinishChecker.HASH_INTERVAL_TICKS == 0:
			hashes.append(simulation.state_hash())
	return hashes


func run_key(script_name: String, rate: int) -> String:
	return "%s %d" % [script_name, rate]


## The checker of the first run of a clean script at one rate: the one that
## `check_clean_scripts` kept, or a new run under a checker if no test of this process made it.
func first_run(script_name: String, rate: int) -> CleanFinishChecker:
	var key: String = run_key(script_name, rate)
	if not _first_runs.has(key):
		var first: Dictionary = Kit.play(Kit.load_recording(script_name), rate)
		_first_runs[key] = first["checker"]
	return _first_runs[key]


## The race of a recovery scenario at one rate, set up and not yet stepped: the script, the rate,
## the set-up, the race, its checker and its player, and the three things that
## `step_recovery_run` fills.
func prepare_recovery_run(script_name: String, rate: int) -> Dictionary:
	var recording: RaceInputScript = Kit.load_recording(script_name)
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var all_events: Array[RaceEvent] = []
	return {
		"script": script_name, "rate": rate, "slot": recording.slot, "setup": race_setup,
		"simulation": simulation,
		"checker": CleanFinishChecker.new(race_setup, recording.slot),
		"player": InputScriptPlayer.new(recording, race_setup.config, simulation.get_start_tick()),
		"events": all_events, "largest_step": 0.0, "misplaced": PackedStringArray(),
	}


## Steps the prepared race `runs[index]` to its end under its checker, and keeps every event, the
## longest way of one tick and the falls that put the racer ahead (`events`, `largest_step`,
## `misplaced`). It reads and writes the objects of its own run alone and calls no check: it is
## the job of `Kit.run_side_by_side`.
static func step_recovery_run(index: int, runs: Array[Dictionary]) -> void:
	var run: Dictionary = runs[index]
	var slot: int = run["slot"]
	var race_setup: RaceSetup = run["setup"]
	var simulation: RaceSimulation = run["simulation"]
	var checker: CleanFinishChecker = run["checker"]
	var player: InputScriptPlayer = run["player"]
	var course: RaceCourse = race_setup.course
	var inputs: Array[InputFrame] = []
	# The motion and the progress of the racer after each step (the whole state is not needed).
	var racer: RacerState = RacerState.new()
	var all_events: Array[RaceEvent] = run["events"]
	var s_before: float = 0.0
	var largest_step: float = 0.0
	var misplaced: PackedStringArray = PackedStringArray()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		checker.observe(simulation, events)
		simulation.copy_racer_to(slot, racer)
		var s_after: float = racer.motion.s
		largest_step = maxf(largest_step, s_after - s_before)
		for event: RaceEvent in events:
			# A fall puts the racer back, and not beyond the gate of its stage.
			if event.type == RaceEvents.FELL and (s_after >= s_before
					or s_after > course.gate_s(racer.stage_index)):
				misplaced.append("tick %d: from %s m to %s m" % [event.tick, s_before, s_after])
		s_before = s_after
		all_events.append_array(events)
	run["largest_step"] = largest_step
	run["misplaced"] = misplaced


## One race of a recovery scenario, stepped by `step_recovery_run`: it runs into its proxy once,
## recovers, and finishes after every checkpoint. Nothing puts the racer ahead of where it was.
func check_recovery_run(run: Dictionary) -> void:
	var script_name: String = run["script"]
	var rate: int = run["rate"]
	var note: String = "%s at %d ticks per second" % [script_name, rate]
	var expected: Dictionary = RECOVERIES[script_name]
	var proxy_id: int = expected["proxy"]
	var race_setup: RaceSetup = run["setup"]
	var simulation: RaceSimulation = run["simulation"]
	var course: RaceCourse = race_setup.course
	var params: MovementParams = simulation.get_params()
	var checker: CleanFinishChecker = run["checker"]
	var all_events: Array[RaceEvent] = run["events"]
	var largest_step: float = run["largest_step"]
	var misplaced: PackedStringArray = run["misplaced"]
	var summary: Dictionary = checker.summary()
	check(checker.has_finished(), "the racer of %s crossed the finish gate" % note)
	check_eq(summary["checkpoints"], course.checkpoints.size(), "checkpoints of %s" % note)
	check(bool(summary["checkpoints_in_order"]), "in order, %s" % note)
	check_eq(Kit.events_of(all_events, RaceEvents.FINISHED).size(), 1,
			"finish events of %s" % note)
	check_eq(all_events[all_events.size() - 1].context_tags,
			[RaceEvents.TAG_ALL_FINISHED] as Array[StringName], "why the race of %s ended" % note)
	# One hit or fall, by the proxy of the scenario, and one recovery.
	var harms: Array[RaceEvent] = Kit.events_of(all_events, StringName(str(expected["type"])))
	check_eq(harms.size(), 1, "events of the type %s, %s" % [expected["type"], note])
	check_eq(int(summary["hits"]) + int(summary["falls"]), 1, "hits and falls of %s" % note)
	check_eq(summary["recoveries"], 1, "recoveries of %s" % note)
	check_eq(Kit.events_of(all_events, RaceEvents.RECOVERED).size(), 1,
			"recoveries that ended, %s" % note)
	var by_proxy: Dictionary[int, int] = {proxy_id: 1}
	check_eq(checker.get_hits_by_proxy(), by_proxy, "no proxy acts twice, %s" % note)
	# No recovery puts the racer ahead of its progress or beyond its next checkpoint.
	check_eq(summary["misplaced_recoveries"], 0, "misplaced recoveries of %s" % note)
	check_eq(misplaced, PackedStringArray(), "falls that put the racer ahead, %s" % note)
	check(largest_step <= params.base_speed * params.tick_seconds + TOLERANCE,
			"the longest way of one tick: %s m, %s" % [largest_step, note])
	# The checker does not take the run for a clean finish, and says why.
	var problems: PackedStringArray = checker.problems()
	check(problems.has(str(expected["reason"])) and problems.has("recoveries: 1"),
			"what the checker says about %s: %s" % [note, problems])
	if script_name != "recovery_minor":
		check("".join(problems).contains("racing ticks without progress:"),
				"the racer of %s waited" % note)
	if script_name != "recovery_fall":
		check("".join(problems).contains("ticks that end inside a proxy:"),
				"the racer of %s ended ticks inside its proxy" % note)
	var pinned: Dictionary = PINNED.get(rate, {})
	check_eq(summary["final_hash"], pinned.get(script_name, "<no pin>"),
			"pinned hash at the finish of %s" % note)
	check_finish(rate, script_name, summary, note)


## The regression anchor: the finish tick and the fraction of the script are those of `FINISHES`.
func check_finish(rate: int, script_name: String, summary: Dictionary, note: String) -> void:
	var finishes: Dictionary = FINISHES.get(rate, {})
	var row: String = "clean" if Kit.CLEAN_SCRIPTS.has(script_name) else script_name
	var expected: Array = finishes.get(row, [-1, -1.0])
	check_eq(summary["finish_tick"], expected[0], "the finish tick of %s" % note)
	check_eq(summary["finish_fraction"], expected[1], "the finish fraction of %s" % note)


## A race of one racer without input on a course without hazards that is 30 m long, with two
## checkpoints. `multiplier` is the speed scale of the racer (`RaceSetup.speed_scales`, the
## replacement of `speed_multipliers` with the same meaning, TD-045); with `from_start` false
## the checker sees the race from its first racing tick on; `limit_seconds` above 0 is the hard
## limit.
func open_run(rate: int, multiplier: float, from_start: bool,
		limit_seconds: float) -> CleanFinishChecker:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]))
	race_setup.course = Kit.load_open_course(PackedFloat64Array([5.0, 20.0]), 30.0)
	race_setup.speed_scales = PackedFloat64Array([multiplier])
	if limit_seconds > 0.0:
		race_setup.course.time_limit_seconds = limit_seconds
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, 0)
	if not from_start:
		Kit.skip_countdown(simulation)
	var no_players: Array[InputScriptPlayer] = []
	var checkers: Array[CleanFinishChecker] = [checker]
	Kit.run_race(simulation, no_players, checkers)
	return checker
