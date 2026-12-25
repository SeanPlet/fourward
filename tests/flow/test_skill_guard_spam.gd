extends "res://tests/harness/suite.gd"
## E2 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17;
## 01 "Acceptance tests" bullet 4): JUMP, JUMP_CONTEXT, SLIDE, BOOST and E pressed in every tick
## and at seeded intervals on flat track give FLOW 0, combo 0, Powerstep charge 0 and no skill
## grant, and every press leaves the record of its reason (none for a jump or a slide that meets
## no opportunity, `not_enough_flow` for each BOOST below 40 FLOW, `empty_chain` for each release
## of E); jump spam across the marked launch gives at most one trick and one perfect landing. On
## the open fixture course and on the clear stretches of the greybox course, at 12 and at 18 m/s,
## at 60 and at 120 ticks per second. The default run holds `SPAM_SECONDS` of each spam on flat
## track; the guard tool tests/flow/skill_guards.gd runs each for 10 s (`Guard.CLEAR_SECONDS`).

const Guard := preload("res://tests/flow/guard_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const SEED: int = 20261225
## Race time of each spam run on flat track in the default run.
const SPAM_SECONDS: float = 2.0


func get_timeout_msec() -> int:
	return 30000


func test_action_spam_on_flat_track_gives_no_flow_combo_charge_or_grant() -> void:
	for rate: int in Guard.RATES:
		var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
		var ticks: int = roundi(SPAM_SECONDS * float(rate))
		for scenario: String in Guard.spam_scenarios():
			for course_name: String in Guard.COURSES:
				for speed: float in Guard.SPEEDS:
					var random: RandomNumberGenerator = RandomNumberGenerator.new()
					random.seed = SEED + rate
					var inputs: Array[PackedInt32Array] = Guard.clear_inputs(scenario, ticks,
							lane_change, random)
					var run: Guard.Run = Guard.run_clear(scenario, course_name, rate, speed,
							inputs, PackedInt64Array([SEED + rate]))
					Guard.judge_zero(run, SPAM_SECONDS)
					check_eq(run.verdict, Guard.PASS, "%s: %s" % [scenario, run.line()])
					check_eq(Guard.spam_log_problems(run), PackedStringArray(),
							"the records of %s: %s" % [scenario, run.line()])
					# Seeded intervals are 1 to 3 lane changes plus one ticks long.
					var least: int = (ticks if scenario.ends_with("_every_tick")
							else ticks / (3 * lane_change + 1))
					check(run.presses >= least, "%s pressed in %d ticks: %s"
							% [scenario, run.presses, run.line()])


func test_jump_spam_across_the_marked_launch_gives_at_most_one_trick_and_one_landing() -> void:
	var took_off: Dictionary[String, int] = {}
	for pattern: String in Guard.LAUNCH_PATTERNS:
		for course_name: String in Guard.COURSES:
			for rate: int in Guard.RATES:
				for speed: float in Guard.SPEEDS:
					var run: Guard.Run = Guard.launch_spam(course_name, rate, speed, pattern,
							SEED + rate)
					Guard.judge_launch(run)
					check_eq(run.verdict, Guard.PASS, "%s: %s" % [pattern, run.line()])
					if run.tricks + run.landings > 0:
						took_off[course_name] = took_off.get(course_name, 0) + 1
	# The spam from the take-off pays the trick and the landing on each course, rate and speed.
	for course_name: String in Guard.COURSES:
		check(took_off.get(course_name, 0) >= Guard.RATES.size() * Guard.SPEEDS.size(),
				"runs over the launch of %s that paid: %d" % [course_name,
				took_off.get(course_name, 0)])
