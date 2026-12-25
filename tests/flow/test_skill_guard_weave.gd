extends "res://tests/harness/suite.gd"
## E1 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17):
## an empty weave on clear track, with and without E held, every pair of neighbouring lanes, back
## to back and with the queued shift, for 10 s of race time, gives FLOW 0, combo 0, Powerstep
## charge 0 and no skill grant: on the open fixture course and on the clear stretches of the
## greybox course, at 12 and at 18 m/s, at 60 and at 120 ticks per second. The runs are those of
## tests/flow/guard_kit.gd, which the guard tool tests/flow/skill_guards.gd also runs.

const Guard := preload("res://tests/flow/guard_kit.gd")
const GuardCourse := preload("res://tests/flow/fixtures/guard_course.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const SEED: int = 20261225


func get_timeout_msec() -> int:
	return 30000


func test_the_clear_track_of_both_courses_has_no_reachable_opportunity() -> void:
	var params: MovementParams = PerfectKit.params_of(Guard.RATES[0])
	var fixture: RaceCourse = Guard.course_of(Guard.OPEN_FIXTURE)
	check_eq(fixture.problems(), PackedStringArray(), "the open fixture course has no problem")
	check(fixture.opportunity_set.opportunities.size() >= 3,
			"the fixture course has its opportunities: %d"
			% fixture.opportunity_set.opportunities.size())
	check_eq(fixture.opportunity_set.launches.size(), 1, "the fixture course has a launch")
	var first: float = INF
	for proxy: CollisionProxy in fixture.build_proxies():
		first = minf(first, RaceCourse.reach_start(proxy))
	for opportunity: SkillOpportunity in fixture.opportunity_set.opportunities:
		first = minf(first, opportunity.approach_s)
	first = minf(first, fixture.opportunity_set.launches[0].ramp.start_s)
	check(first >= GuardCourse.OPEN_UNTIL_M, "nothing lies before %s m: %s m"
			% [GuardCourse.OPEN_UNTIL_M, first])
	var stretches: Array[PackedFloat64Array] = Guard.clear_stretches(fixture, params)
	var reach: float = Guard.CLEAR_SECONDS * Guard.SPEEDS[Guard.SPEEDS.size() - 1]
	check(stretches.size() >= 1 and stretches[0][1] - stretches[0][0] > reach,
			"the first clear stretch of the fixture course holds 10 s at 18 m/s: %s" % [stretches])
	# The greybox course: every clear stretch is free of proxies, approach triggers and ramps.
	var greybox: RaceCourse = Guard.course_of(Guard.GREYBOX)
	stretches = Guard.clear_stretches(greybox, params)
	check(stretches.size() >= 2, "clear stretches of the greybox course: %s" % [stretches])
	var half: float = 0.5 * params.racer_length
	for stretch: PackedFloat64Array in stretches:
		for proxy: CollisionProxy in greybox.build_proxies():
			check(stretch[1] + half <= RaceCourse.reach_start(proxy)
					or stretch[0] - half >= RaceCourse.reach_end(proxy),
					"proxy %d stays out of the stretch %s" % [proxy.id, stretch])
		for opportunity: SkillOpportunity in greybox.opportunity_set.opportunities:
			check(stretch[1] < opportunity.approach_s
					or stretch[0] - half >= opportunity.clearance_s,
					"opportunity %d is not live in the stretch %s" % [opportunity.id, stretch])


func test_an_empty_weave_without_e_gives_no_flow_combo_charge_or_grant() -> void:
	_check_weave("e1_weave")


func test_an_empty_weave_with_e_held_gives_no_flow_combo_charge_or_grant() -> void:
	_check_weave("e1_weave_e_held")


func _check_weave(scenario: String) -> void:
	for course_name: String in Guard.COURSES:
		for rate: int in Guard.RATES:
			var lane_change: int = PerfectKit.params_of(rate).lane_change_ticks
			var ticks: int = roundi(Guard.CLEAR_SECONDS * float(rate))
			# At least three lane changes in each round of eight presses (fewer complete where a
			# placement puts the racer back beside an edge of the track).
			var least: int = 3 * (ticks / (8 * lane_change))
			for speed: float in Guard.SPEEDS:
				var random: RandomNumberGenerator = RandomNumberGenerator.new()
				random.seed = SEED
				var inputs: Array[PackedInt32Array] = Guard.clear_inputs(scenario, ticks,
						lane_change, random)
				var run: Guard.Run = Guard.run_clear(scenario, course_name, rate, speed, inputs,
						PackedInt64Array([SEED]))
				Guard.judge_zero(run, Guard.CLEAR_SECONDS, least)
				check_eq(run.verdict, Guard.PASS, "%s: %s" % [scenario, run.line()])
