extends "res://tests/harness/suite.gd"
## E3 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17;
## 01 "Prevent double-dipping"): the same hazard approached again after a minor hit, a major hit
## and a fall with its respawn, and the same ticks replayed after a snapshot restore, give no
## second reward for any source (perfect dodge, Powerstep, perfect slide, trick, perfect
## landing). The runs of tests/flow/guard_repeat_kit.gd, on the open fixture course and on the
## greybox course, at 12 and at 18 m/s, at 60 and at 120 ticks per second; the guard tool
## tests/flow/skill_guards.gd runs the same ones.

const Guard := preload("res://tests/flow/guard_kit.gd")
const RepeatKit := preload("res://tests/flow/guard_repeat_kit.gd")

const SEED: int = 20261225


func get_timeout_msec() -> int:
	return 60000


func test_a_hazard_again_after_each_recovery_and_a_replay_after_a_restore_pay_once() -> void:
	for rate: int in Guard.RATES:
		for course_name: String in Guard.COURSES:
			for speed: float in Guard.SPEEDS:
				for run: Guard.Run in RepeatKit.run_course(course_name, rate, speed, SEED + rate):
					check_eq(run.verdict, Guard.PASS, "%s: %s" % [run.scenario, run.line()])
