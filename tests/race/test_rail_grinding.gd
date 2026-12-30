extends "res://tests/harness/suite.gd"
## A racer on a rail, through the race on the fixture course of tests/race/rail_kit.gd (task
## 03-rail-grinding; docs/FLOW_SYSTEM.md section 20; docs/TECHNICAL_PLAN.md TD-058; 01 "Rail
## grinding and parkour"; row C3 of docs/plans/PHASE_03.md section 4.2), at 60 and 120 ticks per
## second and at 12 and 18 m/s: a lane input acts only at the marked transfer and inside its
## window (a press that misses the window is a record of that transfer in every tick, also in the
## tick of the rail end and in the tick of a hit on the rail: task 03-rail-grinding-fix1-1; the hit
## is the one case that is stepped without a race, because no course may have it), JUMP_CONTEXT is
## the grind hop before any window of a launch, the three exits (the designated end, a hop, a
## fall), gates crossed on a rail, and the speed cap of a rail.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")

const GRIND: StringName = SkillActionValidator.OUTCOME_RAIL_GRIND
const TRANSITION: StringName = SkillActionValidator.OUTCOME_ROUTE_TRANSITION
const ACTION: StringName = RaceEvents.PERFECT_ACTION
## Where the racers of the lane input cases ride: on both rails, before the window of the transfer.
const BEFORE_WINDOW_S: float = 45.0
## A record of the skill log as one text (`_records_after`): its tick, outcome, reason, opportunity
## id, key, reward group, start tick and the FLOW that it paid.
const RECORD: String = "%d %s / %s of %d, key %d, group %d, start %d, paid %d"
## The hit on a rail of the one test that is stepped without a race, because no course may have
## it: the id of the blocker across rail A, where it begins, and the tick that is stepped.
const HIT_PROXY: int = 9001
const HIT_S: float = 70.0
const HIT_TICK: int = 40


func get_timeout_msec() -> int:
	return 20000


func test_a_lane_input_on_a_rail_outside_a_transfer_changes_nothing() -> void:
	# Away from the transfer on rail A, towards it before its window, and both ways on rail B,
	# which no transfer leaves.
	var cases: Array[Vector2i] = [
		Vector2i(Rails.RAIL_A, InputFrame.LANE_LEFT),
		Vector2i(Rails.RAIL_A, InputFrame.LANE_RIGHT),
		Vector2i(Rails.RAIL_B, InputFrame.LANE_LEFT),
		Vector2i(Rails.RAIL_B, InputFrame.LANE_RIGHT),
	]
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			for case: Vector2i in cases:
				var note: String = "rail %d, bits %d, %d ticks/s, %s m/s" % [case.x, case.y, rate,
						speed]
				var simulation: RaceSimulation = Rails.make_race(rate, speed)
				var twin: RaceSimulation = Rails.make_race(rate, speed)
				if not check(simulation != null and twin != null,
						"the races are set up, %s" % note):
					continue
				Rails.put_on_rail(simulation, case.x, BEFORE_WINDOW_S, speed)
				Rails.put_on_rail(twin, case.x, BEFORE_WINDOW_S, speed)
				for tick: int in 3:
					var events: Array[RaceEvent] = Rails.step(simulation, case.y)
					Rails.step(twin)
					check(events.is_empty(), "no event, tick %d, %s" % [tick, note])
					check_eq(simulation.snapshot(), twin.snapshot(),
							"the state of a racer that pressed nothing, tick %d, %s" % [tick, note])
				# Each press towards the transfer outside its window is a record with the reason.
				var towards: bool = case == cases[1]
				check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER),
						"outside_window,outside_window,outside_window" if towards else "",
						"the records of the transfer, %s" % note)


func test_a_transfer_starts_only_inside_its_window() -> void:
	var opens: float = Rails.TRANSFER_S
	var closes: float = Rails.TRANSFER_S + Rails.RAIL_CAP * Rails.WINDOW_SECONDS
	# The position at the start of the tick of the press, and whether the transfer starts.
	var places: PackedFloat64Array = [opens - Rails.EPSILON, opens, closes - Rails.EPSILON, closes]
	var starts: Array[bool] = [false, true, true, false]
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up"):
				continue
			for index: int in places.size():
				var note: String = "press at %.10f m, %d ticks/s, %s m/s" % [places[index], rate,
						speed]
				check_eq(Rails.put_on_rail(simulation, Rails.RAIL_A, places[index], speed), OK,
						"the racer is written, %s" % note)
				var records: int = Rails.records(simulation, TRANSITION, Rails.TRANSFER).size()
				var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.LANE_RIGHT)
				var racer: RacerState = Rails.racer(simulation)
				check_eq(Rails.tagged(events, RaceEvents.TRANSFER_STARTED, Rails.TRANSFER,
						GrindJudge.TAG_RIGHT).size(), 1 if starts[index] else 0,
						"transfer_started with the tag right, %s" % note)
				check_eq(racer.grind.transfer_id, Rails.TRANSFER if starts[index] else Rails.NONE,
						"the transfer of its grind, %s" % note)
				check_eq(racer.motion.lane_to, Rails.B_LANE if starts[index] else Rails.A_LANE,
						"the lane that it moves to, %s" % note)
				check_eq(racer.grind.rail_id, Rails.RAIL_A, "it is still on rail A, %s" % note)
				if not starts[index]:
					check_eq(Rails.records(simulation, TRANSITION, Rails.TRANSFER).size(),
							records + 1, "one more record, %s" % note)
					check(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER)
							.ends_with("outside_window"),
							"with the reason outside_window, %s" % note)
					check_eq(racer.motion.lateral, Rails.lane_center(0, Rails.A_LANE),
							"it stays on the line of rail A, %s" % note)


func test_a_missed_transfer_press_in_the_tick_of_the_rail_end_names_the_transfer() -> void:
	# Review finding REV-03-rail-grinding-1. A press towards the transfer far outside its window
	# is one record of the transfer in every tick, also in the tick in which the racer reaches the
	# designated end of its rail; a press away from it is no record. Ticks of travel before that
	# end at the start of the tick of the press: with 1.5 the racer is still on the rail after the
	# tick, with 1.0 and 0.5 it has left it.
	var ticks_before: PackedFloat64Array = [1.5, 1.0, 0.5]
	var key: int = SkillActionId.create(Kit.RACE_ID, 0, Rails.TRANSFER,
			RailTransfer.ACTION_CODE).key()
	check(key > 0 and key != SkillActionId.INVALID_KEY, "the transfer has a key of its own")
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			var twin: RaceSimulation = Rails.make_race(rate, speed)
			if not check(simulation != null and twin != null,
					"the races are set up, %d ticks/s, %s m/s" % [rate, speed]):
				continue
			var step_m: float = speed * simulation.get_params().tick_seconds
			for before: float in ticks_before:
				for towards: bool in [true, false]:
					var note: String = "%s ticks before the end, %s, %d ticks/s, %s m/s" % [before,
							"towards the transfer" if towards else "away from it", rate, speed]
					var start_s: float = Rails.A_END - before * step_m
					check(Rails.put_on_rail(simulation, Rails.RAIL_A, start_s, speed) == OK
							and Rails.put_on_rail(twin, Rails.RAIL_A, start_s, speed) == OK,
							"the racers are written, %s" % note)
					var tick: int = simulation.get_tick()
					var known: int = simulation.get_skill_log().size()
					var events: Array[RaceEvent] = Rails.step(simulation,
							InputFrame.LANE_RIGHT if towards else InputFrame.LANE_LEFT)
					Rails.step(twin)
					# At its end the racer leaves the rail, whatever it pressed.
					var leaves: bool = before <= 1.0
					var left: PackedStringArray = PackedStringArray()
					if leaves:
						left.append("%d grind_ended %s completed" % [tick, float(Rails.RAIL_A)])
					check_eq(Rails.event_texts(events), left, "the events of the tick, %s" % note)
					check_eq(Rails.racer(simulation).grind.rail_id,
							Rails.NONE if leaves else Rails.RAIL_A, "its rail, %s" % note)
					# The one record: the id, the key and the group of the transfer, no FLOW.
					var wanted: PackedStringArray = PackedStringArray()
					if towards:
						wanted.append(RECORD % [tick, TRANSITION, &"outside_window",
								Rails.TRANSFER, key, Rails.TRANSFER, tick, 0])
					check_eq(_records_after(simulation, known), wanted,
							"the records of the tick, %s" % note)
					check_eq(simulation.snapshot(), twin.snapshot(),
							"the state of a racer that pressed nothing, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER),
					"outside_window,outside_window,outside_window",
					"every press towards the transfer is a record of it, %d ticks/s, %s m/s" % [
					rate, speed])
			check_eq(simulation.get_skill_log().size(), 3,
					"and the log holds nothing else, %d ticks/s, %s m/s" % [rate, speed])


func test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer() -> void:
	# Review finding REV-03-rail-grinding-1, the other way off a rail in the tick of a press: a hit
	# (`GRIND_LOST`). The course checks refuse a solid proxy in the clearance of a rail, so no race
	# can be set up for it: the movement and the judge of the fixture course are called here as
	# `RaceSimulation.step` calls them, against a blocker across rail A that no course may have.
	# The racer starts half a tick of travel before the contact, far beyond the window of the
	# transfer. The press is one record of the transfer; the hit is `hit` for the rail alone, and
	# never for the transfer, which did not start.
	var course: RaceCourse = Rails.build()
	var line: float = Rails.lane_center(0, Rails.A_LANE)
	var presses: PackedInt32Array = [InputFrame.LANE_RIGHT, InputFrame.LANE_LEFT, 0]
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			for major: bool in [false, true]:
				var note: String = "a %s hit, %d ticks/s, %s m/s" % [
						"major" if major else "minor", rate, speed]
				var config: SimulationConfig = Kit.load_simulation(rate)
				var params: MovementParams = MovementParams.new(Kit.load_movement(speed), config)
				var blocker: CollisionProxy = CollisionProxy.new()
				var tags: Array[StringName] = [CollisionProxy.TAG_BLOCKS]
				if major:
					tags.append(CollisionProxy.TAG_MAJOR)
				blocker.id = HIT_PROXY
				blocker.tags = tags
				blocker.s_min = HIT_S
				blocker.s_max = HIT_S + 1.0
				blocker.lateral_min = line - 0.5 * Rails.LANE_WIDTH
				blocker.lateral_max = line + 0.5 * Rails.LANE_WIDTH
				blocker.height_max = 3.0
				var proxies: Array[CollisionProxy] = [blocker]
				var hazards: HazardField = HazardField.new(proxies, config)
				var integrator: MovementIntegrator = MovementIntegrator.new(params,
						course.build_route_network(), course.build_rail_field())
				var states: Array[PackedByteArray] = []
				for pressed: int in presses:
					states.append(_check_hit_tick(course, config, params, integrator, hazards,
							major, pressed, note))
				check(states[0] == states[2] and states[1] == states[2],
						"the state of a racer that pressed nothing, %s" % note)


## One tick of the hit test. A racer on rail A of `course`, half a tick of travel before the
## blocker of `hazards`, presses `pressed`; the movement steps it and the judge judges it as
## `RaceSimulation.step` has them do, each with what it has in a race of this course, and the
## tick is checked. Returns the bytes of its motion, its grind and its FLOW after the tick.
func _check_hit_tick(course: RaceCourse, config: SimulationConfig, params: MovementParams,
		integrator: MovementIntegrator, hazards: HazardField, major: bool, pressed: int,
		case: String) -> PackedByteArray:
	var note: String = "bits %d, %s" % [pressed, case]
	var towards: bool = pressed == InputFrame.LANE_RIGHT
	var key: int = SkillActionId.create(Kit.RACE_ID, 0, Rails.TRANSFER,
			RailTransfer.ACTION_CODE).key()
	var rail_key: int = SkillActionId.create(Kit.RACE_ID, 0, Rails.RAIL_A,
			GrindRail.ACTION_CODE).key()
	var economy: FlowEconomy = FlowEconomy.new(FlowConfig.new(), config, Kit.RACE_ID)
	var judge: GrindJudge = GrindJudge.new(course.rails, course.rail_transfers,
			course.connectors, params, economy, config, Kit.RACE_ID)
	var motion: MotionState = MotionState.new()
	motion.reset_to_lane(Rails.A_LANE, Rails.lane_center(0, Rails.A_LANE))
	motion.forward_speed = params.base_speed
	motion.s = (HIT_S - 0.5 * params.racer_length
			- 0.5 * motion.forward_speed * params.tick_seconds)
	motion.height = Rails.RAIL_HEIGHT
	motion.mode = MotionState.Mode.GRINDING
	var grind: GrindState = GrindState.new()
	grind.rail_id = Rails.RAIL_A
	grind.entry_tick = HIT_TICK - 1
	var flow: FlowComponent = FlowComponent.new()
	var report: StepReport = StepReport.new()
	var no_anchors: Array[RecoveryAnchor] = []
	var bits: int = integrator.step_on_course(motion, InputFrame.create(HIT_TICK, pressed), 1.0,
			HIT_TICK, hazards, no_anchors, report, null, grind)
	judge.after_movement(HIT_TICK, 0, grind, flow, motion, bits, report, true)
	var wanted_bits: int = MovementIntegrator.GRIND_LOST | (MovementIntegrator.HIT_MAJOR
			if major else MovementIntegrator.HIT_MINOR)
	if towards:
		wanted_bits |= MovementIntegrator.TRANSFER_MISSED
	check_eq(bits, wanted_bits, "the events of the movement, %s" % note)
	check_eq([report.rail_id, report.transfer_id, report.missed_transfer_id, report.proxy_id],
			[Rails.RAIL_A, Rails.NONE, Rails.TRANSFER if towards else Rails.NONE, HIT_PROXY],
			"the rail, the transfer, the missed transfer and the proxy of the report, %s" % note)
	# The press is a record of the transfer; the hit is a record of the rail, and of nothing else.
	var wanted: PackedStringArray = PackedStringArray()
	if towards:
		wanted.append(RECORD % [HIT_TICK, TRANSITION, &"outside_window", Rails.TRANSFER, key,
				Rails.TRANSFER, HIT_TICK, 0])
	wanted.append(RECORD % [HIT_TICK, GRIND, &"hit", Rails.RAIL_A, rail_key, Rails.RAIL_A,
			HIT_TICK - 1, 0])
	var records: PackedStringArray = _record_texts(economy.get_log().entries(), 0)
	check_eq(records.size(), wanted.size(), "the number of records of the tick, %s" % note)
	for index: int in mini(records.size(), wanted.size()):
		check_eq(records[index], wanted[index], "record %d of the tick, %s" % [index, note])
	for index: int in range(wanted.size(), records.size()):
		fail("a record too many in the tick, %s: %s" % [note, records[index]])
	var changes: PackedStringArray = PackedStringArray()
	for change: FlowChange in judge.changes():
		changes.append("%d %d %s" % [change.kind, change.amount, change.cause])
	check_eq(changes, PackedStringArray(["%d %d %s" % [FlowChange.Kind.GRIND_ENDED, Rails.RAIL_A,
			"major" if major else "minor"]]),
			"the one change of the judge: the grind ended by the hit, %s" % note)
	check(grind.is_idle() and motion.mode == (MotionState.Mode.RECOVERING if major
			else MotionState.Mode.AIRBORNE), "the racer is off its rail, %s" % note)
	var writer: CanonicalWriter = CanonicalWriter.new()
	motion.write_to(writer)
	grind.write_to(writer)
	flow.write_to(writer)
	return writer.to_bytes()


func test_a_transfer_ends_on_the_adjacent_rail_and_a_second_press_is_dropped() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			var twin: RaceSimulation = Rails.make_race(rate, speed)
			if not check(simulation != null and twin != null, "the races are set up, %s" % note):
				continue
			var change_ticks: int = simulation.get_params().lane_change_ticks
			Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.TRANSFER_S, speed)
			Rails.put_on_rail(twin, Rails.RAIL_A, Rails.TRANSFER_S, speed)
			var last_tick: int = simulation.get_tick() + change_ticks - 1
			var events: Array[RaceEvent] = []
			# The twin presses once. The racer presses again in the next two ticks, to either side.
			for tick: int in change_ticks:
				var bits: int = InputFrame.LANE_RIGHT
				if tick == 2:
					bits = InputFrame.LANE_LEFT
				elif tick > 2:
					bits = 0
				events = Rails.step(simulation, bits)
				Rails.step(twin, InputFrame.LANE_RIGHT if tick == 0 else 0)
				check_eq(simulation.snapshot(), twin.snapshot(),
						"the state of the racer that pressed once, tick %d, %s" % [tick, note])
				var riding: RacerState = Rails.racer(simulation)
				check_eq(riding.motion.mode, MotionState.Mode.GRINDING,
						"it grinds, tick %d, %s" % [tick, note])
				check_eq(riding.motion.height, Rails.RAIL_HEIGHT,
						"at the height of both rails, tick %d, %s" % [tick, note])
				if tick < change_ticks - 1:
					check(events.size() == (1 if tick == 0 else 0)
							and riding.grind.rail_id == Rails.RAIL_A
							and riding.grind.transfer_id == Rails.TRANSFER,
							"on rail A in the transfer, tick %d, %s" % [tick, note])
			# The tick in which the lane change completes: the rail left, its grind, the transfer,
			# the rail entered, in the order of the catalogue.
			check_eq(Rails.event_texts(events), PackedStringArray([
				"%d flow_granted %s paid" % [last_tick, float(Rails.GRIND_FLOW)],
				"%d flow_granted %s paid" % [last_tick, float(Rails.TRANSITION_FLOW)],
				"%d combo_changed 1.0 step" % last_tick,
				"%d combo_changed 2.0 step" % last_tick,
				"%d perfect_action %s rail_grind" % [last_tick, float(Rails.RAIL_A)],
				"%d perfect_action %s route_transition" % [last_tick, float(Rails.TRANSFER)],
				"%d grind_ended %s transfer" % [last_tick, float(Rails.RAIL_A)],
				"%d grind_started %s transfer" % [last_tick, float(Rails.RAIL_B)],
			]), "the events of the tick in which the transfer completes, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check_eq(racer.grind.rail_id, Rails.RAIL_B, "it is on rail B, %s" % note)
			check_eq(racer.grind.transfer_id, Rails.NONE, "the transfer is over, %s" % note)
			check_eq(racer.grind.entry_tick, last_tick, "on rail B since that tick, %s" % note)
			check_eq(racer.motion.lateral, Rails.lane_center(0, Rails.B_LANE),
					"on the line of rail B, %s" % note)
			check(not racer.motion.is_changing_lane() and racer.motion.lane_to == Rails.B_LANE,
					"in the lane of rail B, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted",
					"the rail that it left is paid, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER), "granted",
					"the transfer is paid, %s" % note)


func test_the_grind_hop_leaves_the_rail_in_the_air_and_its_landing_is_a_clean_exit() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# W is the normal jump: on a rail it starts nothing.
			Rails.put_on_rail(simulation, Rails.RAIL_A, BEFORE_WINDOW_S, speed)
			var events: Array[RaceEvent] = Rails.step(simulation,
					InputFrame.JUMP | InputFrame.SLIDE)
			var riding: RacerState = Rails.racer(simulation)
			check(events.is_empty() and riding.motion.mode == MotionState.Mode.GRINDING
					and riding.motion.height == Rails.RAIL_HEIGHT and not riding.motion.low_profile,
					"a jump and a slide press start nothing on a rail, %s" % note)
			# JUMP_CONTEXT is the grind hop.
			Rails.put_on_rail(simulation, Rails.RAIL_A, BEFORE_WINDOW_S, speed)
			var hop_tick: int = simulation.get_tick()
			events = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			check_eq(Rails.event_texts(events), PackedStringArray([
				"%d grind_ended %s hop" % [hop_tick, float(Rails.RAIL_A)],
			]), "the events of the hop, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check_eq(racer.motion.mode, MotionState.Mode.AIRBORNE, "it is in the air, %s" % note)
			check_near(racer.motion.height, Rails.RAIL_HEIGHT + params.jump_speed
					* params.tick_seconds - params.gravity_height_step, 0.000000000001,
					"one air step above the rail, %s" % note)
			check_eq(racer.motion.vertical_speed, params.jump_speed - params.gravity_speed_step,
					"with the speed of a jump, %s" % note)
			check_eq(racer.motion.jump_buffer_ticks_left, 0, "the press is used, %s" % note)
			check_eq(racer.grind.rail_id, Rails.NONE, "on no rail, %s" % note)
			check(racer.grind.exit_rail_id == Rails.RAIL_A
					and racer.grind.exit_kind == GrindState.EXIT_HOP
					and racer.grind.jump_tick == hop_tick,
					"the exit from rail A by a hop is undecided, %s" % note)
			check_eq(Rails.records(simulation, GRIND, Rails.RAIL_A).size(), 0,
					"no record before it lands, %s" % note)
			# It lands under the rail, behind the entry volume: a clean exit, paid at the landing.
			var air: int = Rails.air_ticks(params, Rails.RAIL_HEIGHT, params.jump_speed)
			events = Kit.step_idle(simulation, air - 2)
			check(events.is_empty() and Rails.racer(simulation).motion.mode
					== MotionState.Mode.AIRBORNE, "in the air up to the tick before, %s" % note)
			events = Rails.step(simulation)
			check_eq(Rails.tagged(events, ACTION, Rails.RAIL_A, GRIND).size(), 1,
					"perfect_action of the rail at the landing, %s" % note)
			racer = Rails.racer(simulation)
			check_eq(racer.motion.mode, MotionState.Mode.GROUNDED, "it is on the ground, %s" % note)
			check(racer.grind.is_idle(), "nothing of a rail is open, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted",
					"the record of the rail, %s" % note)
			check_eq(Rails.records(simulation, GRIND, Rails.RAIL_A)[0].start_tick, hop_tick - 1,
					"it names the tick of the entry, %s" % note)


func test_one_press_is_one_action_in_the_order_hop_then_landing_then_trick_window() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# A racer on rail A whose launch is open with both of its windows open in the ticks
			# below: no step makes this state, a restore takes it.
			Rails.put_on_rail(simulation, Rails.RAIL_A, BEFORE_WINDOW_S, speed)
			var state: RaceState = Kit.read_state(simulation)
			var first: int = state.tick
			var offset: int = Kit.load_simulation(rate).seconds_to_ticks(0.05)
			state.racers[0].launch.launch_id = Rails.TRICK
			state.racers[0].launch.take_off_tick = first - offset - 1
			state.racers[0].launch.contact_tick = first + 4
			check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
			# Press 1 on the rail: the grind hop. No window of the launch is asked.
			var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			var racer: RacerState = Rails.racer(simulation)
			check_eq(Rails.tagged(events, RaceEvents.GRIND_ENDED, Rails.RAIL_A,
					GrindJudge.TAG_HOP).size(), 1, "press 1 is the grind hop, %s" % note)
			check(racer.launch.launch_id == Rails.TRICK and racer.launch.landing_tick == Rails.NONE
					and racer.launch.trick_tick == Rails.NONE
					and racer.launch.missed_tick == Rails.NONE,
					"and no window of the launch took it, %s" % note)
			check_eq(racer.motion.jump_buffer_ticks_left, 0, "nor is it kept, %s" % note)
			# Press 2 in the air: the landing window, which comes before the trick window.
			Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			racer = Rails.racer(simulation)
			check(racer.launch.landing_tick == first + 1 and racer.launch.trick_tick == Rails.NONE,
					"press 2 is taken by the landing window alone, %s" % note)
			check_eq(racer.motion.jump_buffer_ticks_left, 0,
					"and kept from the movement, %s" % note)
			# Press 3: the trick window.
			Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			racer = Rails.racer(simulation)
			check(racer.launch.landing_tick == first + 1 and racer.launch.trick_tick == first + 2,
					"press 3 is taken by the trick window, %s" % note)
			check_eq(racer.motion.jump_buffer_ticks_left, 0,
					"and kept from the movement, %s" % note)
			# Press 4: both windows have their press. It is a duplicate and reaches the movement.
			Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			racer = Rails.racer(simulation)
			check(racer.launch.landing_tick == first + 1 and racer.launch.trick_tick == first + 2,
					"press 4 changes no window, %s" % note)
			check_eq(racer.motion.jump_buffer_ticks_left, params.jump_buffer_ticks,
					"and the movement keeps it as a jump press, %s" % note)
			var duplicates: int = 0
			for entry: SkillLogEntry in simulation.get_skill_log():
				if (entry.reason == SkillActionValidator.REASON_DUPLICATE
						and entry.tick == first + 3):
					duplicates += 1
			check_eq(duplicates, 1, "with one record of the reason duplicate, %s" % note)
			check_eq(Rails.records(simulation, GRIND, Rails.RAIL_A).size(), 0,
					"one hop, undecided in the air: no record of the rail yet, %s" % note)


func test_the_end_on_the_ground_pays_at_once_and_the_end_above_it_at_the_landing() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# Rail C ends on the surface.
			Rails.put_on_rail(simulation, Rails.RAIL_C, Rails.C_END - 1.0, speed)
			var events: Array[RaceEvent] = Rails.step_until(simulation, RaceEvents.GRIND_ENDED, 60)
			var end_tick: int = simulation.get_tick() - 1
			check_eq(Rails.event_texts(events), PackedStringArray([
				"%d flow_granted %s paid" % [end_tick, float(Rails.GRIND_FLOW)],
				"%d combo_changed 1.0 step" % end_tick,
				"%d perfect_action %s rail_grind" % [end_tick, float(Rails.RAIL_C)],
				"%d grind_ended %s completed" % [end_tick, float(Rails.RAIL_C)],
			]), "the events at the end of rail C, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check(racer.motion.mode == MotionState.Mode.GROUNDED and racer.motion.height == 0.0
					and racer.motion.s >= Rails.C_END and racer.motion.lane_to == Rails.C_LANE,
					"it runs on in the lane of the rail, %s" % note)
			check(racer.grind.is_idle(), "nothing of a rail is open, %s" % note)
			# Rail A ends 0.8 m up: the racer leaves it as at an edge and is paid when it lands.
			Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.A_END - 1.0, speed)
			events = Rails.step_until(simulation, RaceEvents.GRIND_ENDED, 60)
			end_tick = simulation.get_tick() - 1
			check_eq(Rails.event_texts(events), PackedStringArray([
				"%d grind_ended %s completed" % [end_tick, float(Rails.RAIL_A)],
			]), "the events at the end of rail A, %s" % note)
			racer = Rails.racer(simulation)
			check(racer.motion.mode == MotionState.Mode.AIRBORNE
					and racer.motion.height == Rails.RAIL_HEIGHT
					and racer.motion.vertical_speed == 0.0
					and racer.motion.coyote_ticks_left == params.coyote_ticks,
					"it is in the air at the height of the rail, as at an edge, %s" % note)
			check(racer.grind.exit_rail_id == Rails.RAIL_A
					and racer.grind.exit_kind == GrindState.EXIT_END
					and racer.grind.rail_id == Rails.NONE, "the exit is undecided, %s" % note)
			var air: int = Rails.air_ticks(params, Rails.RAIL_HEIGHT, 0.0)
			events = Kit.step_idle(simulation, air - 1)
			check(events.is_empty(), "nothing before it lands, %s" % note)
			events = Rails.step(simulation)
			check_eq(Rails.tagged(events, ACTION, Rails.RAIL_A, GRIND).size(), 1,
					"perfect_action of the rail at the landing, %s" % note)
			racer = Rails.racer(simulation)
			check(racer.motion.mode == MotionState.Mode.GROUNDED and racer.grind.is_idle(),
					"on the ground with nothing open, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted",
					"the record of rail A, %s" % note)


func test_a_fall_after_a_hop_recovers_at_the_anchor_behind_it_and_pays_nothing() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# The hop from rail B that comes down in the middle of the gap under it.
			var air: int = Rails.air_ticks(params, Rails.RAIL_HEIGHT, params.jump_speed)
			var hop_s: float = Rails.GAP_S - float(air) * speed * params.tick_seconds
			check(hop_s > Rails.CHECKPOINTS[0], "the hop starts beyond gate 0, %s" % note)
			Rails.put_on_rail(simulation, Rails.RAIL_B, hop_s, speed)
			var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			events.append_array(Kit.step_idle(simulation, air - 2))
			check(Kit.events_of(events, RaceEvents.FELL).is_empty(),
					"it is in the air up to the tick before, %s" % note)
			events.append_array(Rails.step(simulation))
			check_eq(Kit.events_of(events, RaceEvents.FELL).size(), 1, "it falls, %s" % note)
			check(Kit.events_of(events, ACTION).is_empty(), "nothing is paid, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			# The anchor is the one that the checks of the course accepted: at or behind the place
			# where the racer lost the ground, in the stage that it is in.
			check(Rails.ANCHOR_S <= Rails.GAP_S - Rails.GAP_HALF_LENGTH_M
					and Rails.ANCHOR_S > Rails.CHECKPOINTS[0]
					and Rails.ANCHOR_S < Rails.CHECKPOINTS[1],
					"the anchor lies behind the gap, between the gates of the stage")
			check_eq(racer.motion.mode, MotionState.Mode.RECOVERING, "it recovers, %s" % note)
			check_eq(racer.motion.recovery, MotionState.Recovery.FALL, "from a fall, %s" % note)
			check_eq(racer.motion.s, Rails.ANCHOR_S, "at the anchor, %s" % note)
			check_eq(racer.motion.lateral, Rails.lane_center(0, Rails.ANCHOR_LANE),
					"in the lane of the anchor, %s" % note)
			check(racer.stage_index == 1 and racer.checkpoints_passed == 1,
					"in the stage that it was in, %s" % note)
			check(racer.grind.is_idle(), "nothing of a rail is open, %s" % note)
			check_eq(racer.flow.meter, 0, "its meter is empty, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_B), "fell",
					"the record of the rail, %s" % note)
			# It rejoins and the next gate counts as the second: from lane 4 the fork leads over
			# the branch, whose gate is gate 1.
			Rails.step_until(simulation, RaceEvents.RECOVERED, 1000)
			Rails.step(simulation, InputFrame.LANE_RIGHT)
			events = Rails.step_until(simulation, RaceEvents.CHECKPOINT_PASSED, 3000)
			var passed: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED)
			check(passed.size() == 1 and passed[0].magnitude == 2.0,
					"the next gate is the second checkpoint, %s" % note)


func test_a_hit_after_the_end_of_a_rail_pays_nothing() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed, Rails.build(true))
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.A_END - 1.0, speed)
			var events: Array[RaceEvent] = Rails.step_until(simulation, RaceEvents.HIT, 120)
			check_eq(Rails.tagged(events, RaceEvents.GRIND_ENDED, Rails.RAIL_A,
					GrindJudge.TAG_COMPLETED).size(), 1, "it left at the end, %s" % note)
			check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 1,
					"and met the blocker in the air, %s" % note)
			check(Kit.events_of(events, ACTION).is_empty(), "nothing is paid, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "hit",
					"the record of the rail, %s" % note)
			check(Rails.racer(simulation).grind.is_idle(), "nothing of a rail is open, %s" % note)


func test_a_gate_crossed_on_a_rail_or_in_a_hop_counts() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			for hop: bool in [false, true]:
				var note: String = "%s, %d ticks/s, %s m/s" % ["hop" if hop else "grind", rate,
						speed]
				var simulation: RaceSimulation = Rails.make_race(rate, speed)
				if not check_not_null(simulation, "the race is set up, %s" % note):
					continue
				Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.CHECKPOINTS[0] - 1.0, speed)
				var events: Array[RaceEvent] = []
				if hop:
					events = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
				events.append_array(Rails.step_until(simulation, RaceEvents.CHECKPOINT_PASSED, 60))
				var passed: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED)
				check(passed.size() == 1 and passed[0].magnitude == 1.0,
						"gate 0 is the first checkpoint, %s" % note)
				var racer: RacerState = Rails.racer(simulation)
				check_eq(racer.motion.mode, MotionState.Mode.AIRBORNE if hop
						else MotionState.Mode.GRINDING, "its mode at the gate, %s" % note)
				check(racer.stage_index == 1 and racer.checkpoints_passed == 1
						and racer.motion.s >= Rails.CHECKPOINTS[0],
						"it is in the second stage, %s" % note)


func test_the_line_over_both_rails_counts_every_gate_in_order_to_the_finish() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var events: Array[RaceEvent] = Rails.play_line(simulation, speed, PackedInt32Array(),
					PackedInt64Array())
			# What happened on the line, without the ticks and without the changes of the meter
			# and the combo.
			var line: PackedStringArray = PackedStringArray()
			for event: RaceEvent in events:
				if (event.type != RaceEvents.FLOW_GRANTED and event.type != RaceEvents.COMBO_CHANGED
						and event.type != RaceEvents.COMBO_EXPIRED):
					line.append("%s %d %s" % [event.type, int(event.magnitude),
							event.context_tags[0] if not event.context_tags.is_empty() else &""])
			check_eq(line.slice(0, line.size() - 2), PackedStringArray([
				"grind_started 701 jump",
				"transfer_started 711 right",
				"perfect_action 701 rail_grind",
				"perfect_action 711 route_transition",
				"grind_ended 701 transfer",
				"grind_started 702 transfer",
				"checkpoint_passed 1 ",
				"grind_ended 702 completed",
				"perfect_action 702 rail_grind",
				"checkpoint_passed 2 ",
			]), "the events of the line in their order, %s" % note)
			check(line.size() >= 2 and line[line.size() - 2].begins_with("finished")
					and line[line.size() - 1].begins_with("race_ended"),
					"it ends with the finish, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check(racer.finished and racer.checkpoints_passed == 2, "both gates count, %s" % note)
			check_eq(racer.flow.meter, 2 * Rails.GRIND_FLOW + Rails.TRANSITION_FLOW,
					"two rails and one transition are paid, %s" % note)


func test_forward_travel_on_a_rail_is_at_most_its_cap() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			for capped: bool in [true, false]:
				var cap: float = 10.0 if capped else Rails.RAIL_CAP
				var note: String = "rail cap %s, %d ticks/s, %s m/s" % [cap, rate, speed]
				# A racer with twice its base speed runs at the speed cap of the movement.
				var simulation: RaceSimulation = Rails.make_race(rate, speed,
						Rails.build(false, cap), 2.0)
				if not check_not_null(simulation, "the race is set up, %s" % note):
					continue
				var params: MovementParams = simulation.get_params()
				Rails.put_in_air(simulation, Rails.A_ENTRY - params.speed_cap * params.tick_seconds,
						Rails.A_LANE, params.speed_cap, 0.9, -1.0)
				var events: Array[RaceEvent] = Rails.step(simulation)
				check_eq(Kit.events_of(events, RaceEvents.GRIND_STARTED).size(), 1,
						"it snaps, %s" % note)
				var before: RacerState = Rails.racer(simulation)
				check_eq(before.motion.forward_speed, minf(params.speed_cap, cap),
						"at the snap its speed is at most the cap of the rail, %s" % note)
				for tick: int in 3:
					Rails.step(simulation)
					var racer: RacerState = Rails.racer(simulation)
					check_eq(racer.motion.forward_speed, minf(params.speed_cap, cap),
							"its speed stays there, tick %d, %s" % [tick, note])
					check_near(racer.motion.s - before.motion.s, minf(params.speed_cap, cap)
							* params.tick_seconds, 0.000000000001,
							"and it moves that far in a tick, tick %d, %s" % [tick, note])
					before = racer


## The records that the skill log of a race gained after its first `known` ones, oldest first,
## each as the text of `RECORD`.
func _records_after(simulation: RaceSimulation, known: int) -> PackedStringArray:
	return _record_texts(simulation.get_skill_log(), known)


## The records of a skill log after its first `known` ones, oldest first, each as the text of
## `RECORD`.
func _record_texts(entries: Array[SkillLogEntry], known: int) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for index: int in range(known, entries.size()):
		var entry: SkillLogEntry = entries[index]
		texts.append(RECORD % [entry.tick, entry.outcome, entry.reason, entry.opportunity_id,
				entry.key, entry.group_id, entry.start_tick, entry.flow_change])
	return texts
