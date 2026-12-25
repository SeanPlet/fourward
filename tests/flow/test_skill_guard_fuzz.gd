extends "res://tests/harness/suite.gd"
## E4 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17):
## the default run holds a small seeded sample of the checks of tests/flow/guard_fuzz_kit.gd, whose
## full set (2,000 random sequences of 5 s on clear track per tick rate, and random runs over the
## whole of both courses under both cashout variants) the guard tool tests/flow/skill_guards.gd
## runs: random sequences of 5 s on the clear track of both courses at 12 and at 18 m/s give FLOW 0,
## combo 0, charge 0 and no grant, and random runs over the hazards of each course grant at most
## the bound of the distinct opportunities that they reached, under the default cashout variant
## and under `FLOW_ONLY`, at 60 and at 120 ticks per second.

const Guard := preload("res://tests/flow/guard_kit.gd")
const FuzzKit := preload("res://tests/flow/guard_fuzz_kit.gd")

const SEED: int = 20261225
## Race time of each sample run over a course, and where it starts on the fixture course (before
## its hazards; the greybox course has its first hazard 40 m after the start line).
const COURSE_SECONDS: float = 10.0
const FIXTURE_FROM_S: float = 380.0


func get_timeout_msec() -> int:
	return 30000


func test_seeded_random_sequences_on_clear_track_give_no_flow_combo_charge_or_grant() -> void:
	for rate: int in Guard.RATES:
		var index: int = 0
		for course_name: String in Guard.COURSES:
			for speed: float in Guard.SPEEDS:
				var run: Guard.Run = FuzzKit.run_clear_sequence(course_name, rate, speed,
						SEED + 1000 * rate + index)
				index += 1
				check_eq(run.verdict, Guard.PASS, str(run.line()))
				check(run.presses > run.ticks / 3, "the sequence presses: %s" % run.line())


func test_random_runs_over_the_hazards_stay_within_the_bound_of_their_opportunities() -> void:
	for rate: int in Guard.RATES:
		for flow_only: bool in [false, true]:
			for course_name: String in Guard.COURSES:
				var speed: float = Guard.SPEEDS[1] if flow_only else Guard.SPEEDS[0]
				var from_s: float = FIXTURE_FROM_S if course_name == Guard.OPEN_FIXTURE else 0.0
				var run: Guard.Run = FuzzKit.run_course(course_name, rate, speed, flow_only,
						COURSE_SECONDS, from_s, SEED + rate + (7 if flow_only else 0))
				check_eq(run.verdict, Guard.PASS, str(run.line()))
				check(run.bound > 0, "the run reached opportunities: %s" % run.line())
