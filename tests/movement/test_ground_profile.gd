extends "res://tests/harness/suite.gd"
## `GroundProfile` (docs/ARCHITECTURE.md section 4.12): where a route has a surface to run on.
## The base class is an unbroken surface, and the integrator asks a profile once per racer and
## tick, with the position after the move of that tick. The coyote tests rest on the stub
## tests/movement/gap_ground.gd, so the edges of its gap are shown here as well.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const GapGround := preload("res://tests/movement/gap_ground.gd")
const RecordingGround := preload("res://tests/movement/recording_ground.gd")

const RUN_SECONDS: float = 30.0
## Acceptance tolerance of a distance in metres (task 01-sim-core-movement).
const DISTANCE_TOLERANCE_M: float = 0.01
## A length far below one tick of travel, in metres.
const SMALL_STEP_M: float = 0.000001


func test_the_base_profile_is_an_unbroken_surface() -> void:
	var ground: GroundProfile = GroundProfile.new()
	var asked: int = 0
	var missing: PackedStringArray = PackedStringArray()
	for route_id: int in [-1, 0, 1, 7]:
		for s: float in [-1000.0, -0.001, 0.0, 0.5, 6.0, 123456.75, 1000000000000.0]:
			for lateral: float in [-1000.0, -4.4, 0.0, 4.4, 1000.0]:
				asked += 1
				if not ground.has_ground(route_id, s, lateral):
					missing.append("route %d, s %s, lateral %s" % [route_id, s, lateral])
	check_eq(missing, PackedStringArray(), "positions without ground")
	check_eq(asked, 4 * 7 * 5, "positions asked")


func test_a_racer_on_the_base_profile_never_leaves_the_ground() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var seen: int = fx.run(fx.ticks(RUN_SECONDS))
		check_eq(seen & MovementIntegrator.LEFT_GROUND, 0, "ground lost, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.GROUNDED, "mode, %s" % fx.label())
		check_eq(fx.state.height, 0.0, "height, %s" % fx.label())
		check_near(fx.state.s, fx.config.base_speed_mps * RUN_SECONDS, DISTANCE_TOLERANCE_M,
				"metres covered on the ground, %s" % fx.label())


func test_the_stub_has_no_ground_from_the_start_of_its_gap_to_its_end() -> void:
	var gap_start: float = 6.0
	var gap_end: float = 9.0
	var ground: GroundProfile = GapGround.new(gap_start, gap_end)
	check(ground.has_ground(0, 0.0, 0.0), "ground at the start of the route")
	check(ground.has_ground(0, gap_start - SMALL_STEP_M, 0.0), "ground just before the gap")
	check(not ground.has_ground(0, gap_start, 0.0), "no ground where the gap begins")
	check(not ground.has_ground(0, 0.5 * (gap_start + gap_end), 0.0), "no ground inside the gap")
	check(not ground.has_ground(0, gap_end - SMALL_STEP_M, 0.0),
			"no ground just before the gap ends")
	check(ground.has_ground(0, gap_end, 0.0), "ground where the gap ends")
	for lateral: float in [-4.4, 0.0, 4.4]:
		check(not ground.has_ground(3, gap_start, lateral),
				"the gap crosses every lane of every route, lateral %s" % lateral)
		check(ground.has_ground(3, gap_end, lateral),
				"and so does the ground behind it, lateral %s" % lateral)


func test_the_integrator_asks_once_per_tick_with_the_position_after_the_move() -> void:
	for rate: int in Fixture.RATES:
		var ground: RecordingGround = RecordingGround.new()
		var fx: Fixture = Fixture.new(rate, ground)
		fx.state.route_id = 3
		var count: int = fx.ticks(2.0)
		var problems: PackedStringArray = PackedStringArray()
		var seen: int = 0
		# A lane change after a moment and a jump after another, so that the racer is asked for
		# in the air as well and its lateral position changes.
		var lane_press_tick: int = fx.moment()
		var jump_press_tick: int = lane_press_tick * 2
		for index: int in count:
			var pressed: int = 0
			if index == lane_press_tick:
				pressed = InputFrame.LANE_RIGHT
			elif index == jump_press_tick:
				pressed = InputFrame.JUMP
			var s_before: float = fx.state.s
			seen |= fx.step(pressed)
			if ground.questions.size() != index + 1:
				problems.append("tick %d: %d questions so far" % [index,
						ground.questions.size()])
				break
			var question: Dictionary = ground.questions[index]
			if (question["route_id"] != fx.state.route_id or question["s"] != fx.state.s
					or question["lateral"] != fx.state.lateral):
				problems.append("tick %d asked for %s" % [index, question])
			if fx.state.s <= s_before:
				problems.append("tick %d did not move forward" % index)
		check_eq(problems, PackedStringArray(), "questions of %d ticks, %s" % [count, fx.label()])
		check_eq(ground.questions.size(), count, "one question per tick, %s" % fx.label())
		var acted: int = (MovementIntegrator.JUMP_STARTED | MovementIntegrator.LANDED
				| MovementIntegrator.LANE_CHANGE_COMPLETED)
		check_eq(seen & acted, acted,
				"the racer jumped, landed and changed lane, %s" % fx.label())
		check_eq(seen & MovementIntegrator.LEFT_GROUND, 0, "ground lost, %s" % fx.label())
