extends "res://tests/harness/suite.gd"
## E5 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17):
## Shift below 40 FLOW (at 0 and at 39), a cashout of an empty chain (plain, and after an empty
## weave with E held) and a second cashout inside 1.5 s (in the mini-turbo of the first one and in
## its lockout; the variant `FLOW_ONLY` in its lockout) change neither speed nor FLOW. Each
## scenario is a pair of runs of tests/flow/guard_boost_kit.gd (the run with the presses or
## releases, and a control run without them) on the open fixture course and on the clear
## stretches of the greybox course, at 12 and at 18 m/s, at 60 and at 120 ticks per second. The
## guard tool tests/flow/skill_guards.gd runs the same pairs for longer.

const Guard := preload("res://tests/flow/guard_kit.gd")
const BoostKit := preload("res://tests/flow/guard_boost_kit.gd")

const SEED: int = 20261225
## Race time of the presses and releases of each pair on clear track in the default run.
const PAIR_SECONDS: float = 1.0


func get_timeout_msec() -> int:
	return 30000


func test_shift_below_40_and_empty_or_second_cashouts_change_neither_speed_nor_flow() -> void:
	for rate: int in Guard.RATES:
		for course_name: String in Guard.COURSES:
			for speed: float in Guard.SPEEDS:
				for scenario: String in BoostKit.SCENARIOS:
					var run: Guard.Run = BoostKit.run_scenario(scenario, course_name, rate, speed,
							PAIR_SECONDS, SEED + rate)
					check_eq(run.verdict, Guard.PASS, "%s: %s" % [scenario, run.line()])
					check(run.presses >= 1, "%s refused %d presses or releases: %s"
							% [scenario, run.presses, run.line()])
