extends "res://tests/harness/suite.gd"
## What a press does (01 "Inputs": "only consume one action per press"; docs/ARCHITECTURE.md
## section 4.12: the actions that each motion state accepts). An action starts from an edge in
## `InputFrame.pressed`; `held` is not read by the movement of Phase 01. An edge is used at
## most once and is kept until it is used or expires. Every test runs at 60 and at 120 ticks
## per second.

const Fixture := preload("res://tests/movement/movement_fixture.gd")

const UNREAD_BITS: int = InputFrame.POWERSTEP | InputFrame.BOOST | InputFrame.ACTIVE_CARD
const STARTS: int = (MovementIntegrator.JUMP_STARTED | MovementIntegrator.SLIDE_STARTED
		| MovementIntegrator.LANE_CHANGE_STARTED)


func test_an_edge_without_held_still_acts() -> void:
	# A press shorter than one tick: the key is up again when the tick is sampled.
	var expected: Dictionary[int, int] = {
		InputFrame.LANE_LEFT: MovementIntegrator.LANE_CHANGE_STARTED,
		InputFrame.LANE_RIGHT: MovementIntegrator.LANE_CHANGE_STARTED,
		InputFrame.JUMP: MovementIntegrator.JUMP_STARTED,
		InputFrame.JUMP_CONTEXT: MovementIntegrator.JUMP_STARTED,
		InputFrame.SLIDE: MovementIntegrator.SLIDE_STARTED,
	}
	for rate: int in Fixture.RATES:
		for action: int in expected:
			var fx: Fixture = Fixture.new(rate)
			fx.step(action, 0)
			check_eq(fx.events & STARTS, expected[action],
					"what a tap of action bit %d starts, %s" % [action, fx.label()])


func test_a_key_that_is_only_held_starts_nothing() -> void:
	for rate: int in Fixture.RATES:
		for held: int in [InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT, InputFrame.JUMP,
				InputFrame.JUMP_CONTEXT, InputFrame.SLIDE, InputFrame.ALL_ACTIONS]:
			var holding: Fixture = Fixture.new(rate)
			var idle: Fixture = Fixture.new(rate)
			var differences: int = 0
			for index: int in holding.ticks(1.0):
				holding.step(0, held)
				idle.step()
				if holding.events != 0 or holding.state.to_bytes() != idle.state.to_bytes():
					differences += 1
			check_eq(differences, 0, "ticks in which held bits %d changed the racer, %s"
					% [held, idle.label()])


func test_one_edge_starts_at_most_one_action() -> void:
	for rate: int in Fixture.RATES:
		for action: int in [InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT, InputFrame.JUMP,
				InputFrame.JUMP_CONTEXT, InputFrame.SLIDE]:
			var fx: Fixture = Fixture.new(rate)
			var starts: int = 0
			# One edge, and the key stays down for five seconds.
			for index: int in fx.ticks(5.0):
				fx.step(action if index == 0 else 0, action)
				for bit: int in [MovementIntegrator.JUMP_STARTED,
						MovementIntegrator.SLIDE_STARTED, MovementIntegrator.LANE_CHANGE_STARTED]:
					starts += 1 if fx.happened(bit) else 0
			check_eq(starts, 1, "actions started by one edge of bit %d, %s" % [action, fx.label()])
			check_eq(absi(fx.state.lane_from - fx.params.middle_lane()),
					1 if action <= InputFrame.LANE_RIGHT else 0,
					"lanes moved by one edge of bit %d, %s" % [action, fx.label()])


func test_opposite_lane_presses_in_one_tick_cancel() -> void:
	var both: int = InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT
	for rate: int in Fixture.RATES:
		# On the ground with no change running: nothing starts, now or later.
		var pressing: Fixture = Fixture.new(rate)
		var idle: Fixture = Fixture.new(rate)
		var differences: int = 0
		for index: int in pressing.ticks(1.0):
			pressing.step(both if index == 0 else 0)
			idle.step()
			if pressing.events != 0 or pressing.state.to_bytes() != idle.state.to_bytes():
				differences += 1
		check_eq(differences, 0, "ticks in which the two presses moved the racer, %s"
				% idle.label())
		# During a change: nothing is queued.
		var changing: Fixture = Fixture.new(rate)
		var plain: Fixture = Fixture.new(rate)
		var both_tick: int = changing.moment()
		check(both_tick > 0 and both_tick < changing.ticks(changing.config.lane_change_seconds),
				"the two presses fall inside the change, %s" % idle.label())
		differences = 0
		for index: int in changing.ticks(1.0):
			var pressed: int = InputFrame.LANE_RIGHT if index == 0 else 0
			plain.step(pressed)
			changing.step(both if index == both_tick else pressed)
			if changing.state.to_bytes() != plain.state.to_bytes():
				differences += 1
		check_eq(differences, 0, "ticks in which the two presses changed a running change, %s"
				% idle.label())
		check_eq(changing.state.lane_from, changing.params.middle_lane() + 1,
				"the running change completes alone, %s" % idle.label())


func test_jump_and_slide_in_one_tick_give_the_jump() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var air_ticks: int = fx.ticks(fx.config.jump_air_seconds)
		var slide_buffer: int = fx.ticks(fx.config.slide_buffer_seconds)
		check(air_ticks > slide_buffer + 1, "the jump outlasts the slide buffer, %s" % fx.label())
		fx.step(InputFrame.JUMP | InputFrame.SLIDE)
		check_eq(fx.events & STARTS, MovementIntegrator.JUMP_STARTED,
				"what starts, %s" % fx.label())
		check_eq(fx.state.slide_buffer_ticks_left, slide_buffer,
				"the slide press is kept for its buffer, %s" % fx.label())
		var seen: int = fx.run(air_ticks + fx.ticks(fx.config.slide_seconds))
		check_eq(seen & MovementIntegrator.SLIDE_STARTED, 0,
				"the kept slide press expires in the air, %s" % fx.label())
		check_eq(fx.state.slide_buffer_ticks_left, 0, "nothing is kept, %s" % fx.label())


func test_bits_that_the_movement_does_not_read_change_nothing() -> void:
	for rate: int in Fixture.RATES:
		var pressing: Fixture = Fixture.new(rate)
		var idle: Fixture = Fixture.new(rate)
		var differences: int = 0
		for index: int in pressing.ticks(2.0):
			pressing.step(UNREAD_BITS, UNREAD_BITS)
			idle.step()
			if pressing.events != 0 or pressing.state.to_bytes() != idle.state.to_bytes():
				differences += 1
		check_eq(differences, 0, "ticks in which Powerstep, boost or card bits moved the racer, %s"
				% idle.label())


func test_each_motion_state_accepts_its_actions() -> void:
	# The table of docs/ARCHITECTURE.md section 4.12, one cell after the other.
	var modes: Array[MotionState.Mode] = [MotionState.Mode.GROUNDED, MotionState.Mode.AIRBORNE,
			MotionState.Mode.SLIDING]
	for rate: int in Fixture.RATES:
		for mode: MotionState.Mode in modes:
			var probe: Fixture = fixture_in_mode(rate, mode)
			var jump_buffer: int = probe.ticks(probe.config.jump_buffer_seconds)
			var slide_buffer: int = probe.ticks(probe.config.slide_buffer_seconds)
			var note: String = "mode %d, %s" % [mode, probe.label()]
			check_eq(probe.state.mode, mode, "the fixture is in its mode, %s" % note)
			# A lane press starts a change in every mode.
			var lane: Fixture = fixture_in_mode(rate, mode)
			lane.step(InputFrame.LANE_RIGHT)
			check(lane.happened(MovementIntegrator.LANE_CHANGE_STARTED), "lane press, %s" % note)
			check_eq(lane.state.mode, mode, "the mode is kept by a lane press, %s" % note)
			# A jump press.
			var jump: Fixture = fixture_in_mode(rate, mode)
			jump.step(InputFrame.JUMP)
			if mode == MotionState.Mode.AIRBORNE:
				check(not jump.happened(MovementIntegrator.JUMP_STARTED), "no jump, %s" % note)
				check_eq(jump.state.jump_buffer_ticks_left, jump_buffer, "press kept, %s" % note)
			else:
				check(jump.happened(MovementIntegrator.JUMP_STARTED), "jump press, %s" % note)
				check_eq(jump.happened(MovementIntegrator.SLIDE_ENDED),
						mode == MotionState.Mode.SLIDING, "a slide ends with it, %s" % note)
				check_eq(jump.state.jump_buffer_ticks_left, 0, "press used up, %s" % note)
			# A slide press.
			var slide: Fixture = fixture_in_mode(rate, mode)
			slide.step(InputFrame.SLIDE)
			if mode == MotionState.Mode.GROUNDED:
				check(slide.happened(MovementIntegrator.SLIDE_STARTED), "slide press, %s" % note)
				check_eq(slide.state.slide_buffer_ticks_left, 0, "press used up, %s" % note)
			else:
				check(not slide.happened(MovementIntegrator.SLIDE_STARTED), "no slide, %s" % note)
				check_eq(slide.state.slide_buffer_ticks_left, slide_buffer,
						"press kept, %s" % note)
				check_eq(slide.state.mode, mode, "the mode is kept, %s" % note)


func test_a_kept_press_expires_after_its_buffer() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = fixture_in_mode(rate, MotionState.Mode.AIRBORNE)
		var jump_buffer: int = fx.ticks(fx.config.jump_buffer_seconds)
		var slide_buffer: int = fx.ticks(fx.config.slide_buffer_seconds)
		var longest: int = maxi(jump_buffer, slide_buffer)
		# The ticks of the longer buffer, the tick in which it has run out, and the one after.
		var watched: int = longest + 2
		check(fx.tick + watched < fx.ticks(fx.config.jump_air_seconds),
				"the racer stays in the air for the test, %s" % fx.label())
		var problems: PackedStringArray = PackedStringArray()
		for index: int in watched:
			fx.step(InputFrame.JUMP | InputFrame.SLIDE if index == 0 else 0)
			if fx.state.jump_buffer_ticks_left != maxi(0, jump_buffer - index):
				problems.append("tick %d jump press %d" % [index, fx.state.jump_buffer_ticks_left])
			if fx.state.slide_buffer_ticks_left != maxi(0, slide_buffer - index):
				problems.append("tick %d slide press %d" % [index,
						fx.state.slide_buffer_ticks_left])
			if fx.events != 0:
				problems.append("tick %d events %d" % [index, fx.events])
		check_eq(problems, PackedStringArray(), "ticks of the two kept presses, %s" % fx.label())


func test_a_later_press_renews_a_kept_press_and_still_gives_one_jump() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var air_ticks: int = fx.ticks(fx.config.jump_air_seconds)
		var jump_buffer: int = fx.ticks(fx.config.jump_buffer_seconds)
		var landing_tick: int = air_ticks - 1
		fx.step(InputFrame.JUMP)
		# One press too early to be kept until the landing, one within the buffer.
		fx.run_to(landing_tick - jump_buffer - 2)
		fx.step(InputFrame.JUMP)
		fx.run_to(landing_tick - 1)
		fx.step(InputFrame.JUMP)
		fx.step()
		check(fx.happened(MovementIntegrator.LANDED), "the racer lands, %s" % fx.label())
		check(fx.happened(MovementIntegrator.JUMP_STARTED), "and jumps, %s" % fx.label())
		var jumps: int = 0
		for index: int in air_ticks * 2:
			fx.step()
			jumps += 1 if fx.happened(MovementIntegrator.JUMP_STARTED) else 0
		check_eq(jumps, 0, "further jumps from the two presses, %s" % fx.label())


## A racer that has been in the given mode for a moment (`Fixture.MOMENT_SECONDS`).
func fixture_in_mode(rate: int, mode: MotionState.Mode) -> Fixture:
	var fx: Fixture = Fixture.new(rate)
	if mode == MotionState.Mode.AIRBORNE:
		fx.step(InputFrame.JUMP)
	elif mode == MotionState.Mode.SLIDING:
		fx.step(InputFrame.SLIDE)
	fx.run_to(fx.moment())
	return fx
