extends "res://tests/harness/suite.gd"
## The slide of one racer (01 "Baseline movement": "Slide duration | 0.7 s"): the low profile
## lasts exactly its ticks, a kept slide press starts when the racer can slide, and a jump ends
## a slide. Every test runs at 60 and at 120 ticks per second and takes its tick counts from
## the tunables. The slide buffer is a plan value (docs/TECHNICAL_PLAN.md TD-028).

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const GapGround := preload("res://tests/movement/gap_ground.gd")


func test_a_slide_holds_the_low_profile_for_exactly_its_ticks() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var slide_ticks: int = fx.ticks(fx.config.slide_seconds)
		var problems: PackedStringArray = PackedStringArray()
		var low_states: int = 0
		check(not fx.state.low_profile, "standing before the slide, %s" % fx.label())
		for index: int in slide_ticks * 2:
			fx.step(InputFrame.SLIDE if index == 0 else 0)
			low_states += 1 if fx.state.low_profile else 0
			var in_slide: bool = index < slide_ticks
			if fx.state.low_profile != in_slide:
				problems.append("tick %d low profile %s" % [index, fx.state.low_profile])
			if (fx.state.mode == MotionState.Mode.SLIDING) != in_slide:
				problems.append("tick %d mode %d" % [index, fx.state.mode])
			if fx.happened(MovementIntegrator.SLIDE_STARTED) != (index == 0):
				problems.append("tick %d start flag is wrong" % index)
			if fx.happened(MovementIntegrator.SLIDE_ENDED) != (index == slide_ticks):
				problems.append("tick %d end flag is wrong" % index)
			if in_slide and fx.state.slide_ticks_left != slide_ticks - index - 1:
				problems.append("tick %d has %d ticks left" % [index, fx.state.slide_ticks_left])
		check_eq(problems, PackedStringArray(), "ticks of the slide, %s" % fx.label())
		check_eq(low_states, slide_ticks, "states in low profile, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.GROUNDED, "mode after, %s" % fx.label())


func test_the_racer_volume_is_lower_while_sliding() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		check_eq(fx.params.body_height(fx.state.low_profile), fx.config.standing_height_m,
				"height of the volume while running, %s" % fx.label())
		fx.step(InputFrame.SLIDE)
		check_eq(fx.params.body_height(fx.state.low_profile), fx.config.sliding_height_m,
				"height of the volume while sliding, %s" % fx.label())
		check(fx.config.sliding_height_m < fx.config.standing_height_m,
				"the sliding volume is the lower one, %s" % fx.label())


func test_a_slide_does_not_change_speed_position_or_height() -> void:
	for rate: int in Fixture.RATES:
		var sliding: Fixture = Fixture.new(rate)
		var running: Fixture = Fixture.new(rate)
		var differences: int = 0
		for index: int in sliding.ticks(sliding.config.slide_seconds) + sliding.moment():
			sliding.step(InputFrame.SLIDE if index == 0 else 0)
			running.step()
			if (sliding.state.s != running.state.s or sliding.state.height != 0.0
					or sliding.state.forward_speed != running.state.forward_speed
					or sliding.state.lateral != running.state.lateral):
				differences += 1
		check_eq(differences, 0, "ticks in which the slide moved the racer, %s" % sliding.label())


func test_a_jump_ends_a_slide() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var slide_ticks: int = fx.ticks(fx.config.slide_seconds)
		fx.step(InputFrame.SLIDE)
		fx.run_to(slide_ticks >> 1)
		check(fx.state.low_profile, "sliding before the jump, %s" % fx.label())
		fx.step(InputFrame.JUMP)
		check(fx.happened(MovementIntegrator.JUMP_STARTED), "the racer jumps, %s" % fx.label())
		check(fx.happened(MovementIntegrator.SLIDE_ENDED), "the slide ends, %s" % fx.label())
		check(not fx.state.low_profile, "the low profile is off, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.AIRBORNE, "mode, %s" % fx.label())
		check_eq(fx.state.slide_ticks_left, 0, "slide ticks left, %s" % fx.label())
		var seen: int = fx.run(fx.ticks(fx.config.jump_air_seconds) + slide_ticks)
		check_eq(seen & MovementIntegrator.SLIDE_STARTED, 0,
				"the slide does not come back after the landing, %s" % fx.label())


func test_a_slide_press_in_the_air_is_kept_for_the_slide_buffer() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var air_ticks: int = probe.ticks(probe.config.jump_air_seconds)
		var buffer_ticks: int = probe.ticks(probe.config.slide_buffer_seconds)
		var slide_ticks: int = probe.ticks(probe.config.slide_seconds)
		# The first tick that the racer begins on the ground: the one after the landing tick.
		var first_ground_tick: int = air_ticks
		check(first_ground_tick - buffer_ticks - 2 > 0, "the window fits, %s" % probe.label())
		for ticks_before: int in range(1, buffer_ticks + 3):
			var fx: Fixture = Fixture.new(rate)
			var kept: bool = ticks_before <= buffer_ticks
			var note: String = "press %d ticks before the first ground tick, %s" % [
					ticks_before, fx.label()]
			fx.step(InputFrame.JUMP)
			fx.run_to(first_ground_tick - ticks_before)
			fx.step(InputFrame.SLIDE)
			check(not fx.happened(MovementIntegrator.SLIDE_STARTED),
					"no slide in the air, %s" % note)
			var seen: int = fx.run_to(first_ground_tick)
			check_eq(seen & MovementIntegrator.SLIDE_STARTED, 0, "nor on the landing, %s" % note)
			check(not fx.state.low_profile, "standing after the landing tick, %s" % note)
			fx.step()
			check_eq(fx.happened(MovementIntegrator.SLIDE_STARTED), kept,
					"slide in the first ground tick, %s" % note)
			if kept:
				var low_states: int = 1
				for index: int in slide_ticks * 2:
					fx.step()
					low_states += 1 if fx.state.low_profile else 0
				check_eq(low_states, slide_ticks, "states in low profile, %s" % note)
			else:
				check_eq(fx.run(buffer_ticks * 3) & MovementIntegrator.SLIDE_STARTED, 0,
						"the old press never slides, %s" % note)


func test_a_slide_press_during_a_slide_chains_within_the_slide_buffer() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var buffer_ticks: int = probe.ticks(probe.config.slide_buffer_seconds)
		var slide_ticks: int = probe.ticks(probe.config.slide_seconds)
		# The slide pressed in tick 0 ends at the start of tick `slide_ticks`.
		for ticks_before: int in range(1, buffer_ticks + 3):
			var fx: Fixture = Fixture.new(rate)
			var kept: bool = ticks_before <= buffer_ticks
			var note: String = "press %d ticks before the slide ends, %s" % [ticks_before,
					fx.label()]
			fx.step(InputFrame.SLIDE)
			fx.run_to(slide_ticks - ticks_before)
			fx.step(InputFrame.SLIDE)
			check(not fx.happened(MovementIntegrator.SLIDE_STARTED),
					"no new slide while one runs, %s" % note)
			fx.run_to(slide_ticks)
			fx.step()
			check(fx.happened(MovementIntegrator.SLIDE_ENDED), "the first slide ends, %s" % note)
			check_eq(fx.happened(MovementIntegrator.SLIDE_STARTED), kept,
					"the second slide starts in the same tick, %s" % note)
			check_eq(fx.state.low_profile, kept, "low profile after that tick, %s" % note)
			if kept:
				var low_states: int = 1
				for index: int in slide_ticks * 2:
					fx.step()
					low_states += 1 if fx.state.low_profile else 0
				check_eq(low_states, slide_ticks, "states of the second slide, %s" % note)


func test_one_press_gives_one_slide_even_if_the_key_stays_down() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var slide_ticks: int = fx.ticks(fx.config.slide_seconds)
		var slides: int = 0
		var low_states: int = 0
		for index: int in slide_ticks * 4:
			fx.step(InputFrame.SLIDE if index == 0 else 0, InputFrame.SLIDE)
			slides += 1 if fx.happened(MovementIntegrator.SLIDE_STARTED) else 0
			low_states += 1 if fx.state.low_profile else 0
		check_eq(slides, 1, "slides from one press that is held, %s" % fx.label())
		check_eq(low_states, slide_ticks, "states in low profile, %s" % fx.label())


func test_running_off_the_ground_ends_a_slide() -> void:
	for rate: int in Fixture.RATES:
		# Where the gap of the stub ground begins is found by running over it once.
		var gap_start: float = 6.0
		var probe: Fixture = Fixture.new(rate, GapGround.new(gap_start, 1000000.0))
		var edge_tick: int = -1
		for index: int in probe.ticks(10.0):
			probe.step()
			if probe.happened(MovementIntegrator.LEFT_GROUND):
				edge_tick = index
				break
		# The slide starts a moment before the edge.
		var run_up: int = probe.moment()
		if not check(edge_tick > run_up, "the racer reaches the edge, %s" % probe.label()):
			continue
		var fx: Fixture = Fixture.new(rate, GapGround.new(gap_start, 1000000.0))
		check(fx.ticks(fx.config.slide_seconds) > run_up + 1,
				"the slide outlasts the run-up, %s" % fx.label())
		fx.run_to(edge_tick - run_up)
		fx.step(InputFrame.SLIDE)
		fx.run_to(edge_tick)
		check(fx.state.low_profile, "sliding before the edge, %s" % fx.label())
		fx.step()
		check(fx.happened(MovementIntegrator.LEFT_GROUND), "the ground ends, %s" % fx.label())
		check(fx.happened(MovementIntegrator.SLIDE_ENDED), "the slide ends, %s" % fx.label())
		check(not fx.state.low_profile, "the low profile is off, %s" % fx.label())
		check_eq(fx.state.mode, MotionState.Mode.AIRBORNE, "mode, %s" % fx.label())
		check_eq(fx.state.slide_ticks_left, 0, "slide ticks left, %s" % fx.label())
