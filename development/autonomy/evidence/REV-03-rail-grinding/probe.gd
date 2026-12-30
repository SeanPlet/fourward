extends SceneTree
## Reviewer probe of REV-03-rail-grinding (independent review of task 03-rail-grinding). It is no
## part of the test suite and changes no project file:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-rail-grinding/probe.gd
##       -- --out=<file> --seeds=<n>
## On the fixture course of tests/race/rail_kit.gd, at 60 and 120 ticks per second and at 12 and
## 18 m/s, with and without the blocker behind rail A:
## 1. a hop from rail A two metres before gate 0: the gate counts once and the rail is paid once
##    at the landing;
## 2. the line of the fixture twice: equal hashes, both gates, 40 FLOW from three ids;
## 3. `seeds` seeded random input sequences per block, each watched by an observer that knows the
##    rules of docs/plans/PHASE_03.md section 4 and of 01 and the data of the fixture, not the
##    code: the stage from the gate positions alone, one payment per id, the record that each
##    exit from a rail, each lane press on a rail and each crossing of the technical fork must
##    get, the meter against the records, the recovery after a fall; then the same inputs again
##    with a rewind (snapshot, a stretch of ticks, restore, replay): equal hashes and records.
## Exit code 0 if nothing failed, 1 otherwise, 2 if the arguments are wrong.
##
## Second version. The first one made two mistakes of its own, which this one corrects: it added
## the record of the economy (`outcome granted`) to the record of the judge when it compared the
## meter, and it did not see a landing whose kept jump press jumps in the same tick
## (`MovementIntegrator`: "A kept jump press jumps on the landing tick").

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const GRIND: StringName = &"rail_grind"
const TRANSITION: StringName = &"route_transition"
const NONE: int = -1
const SCENARIOS: int = 7
const RUN_SECONDS: float = 45.0
const MAX_FAILURE_LINES: int = 12
const GROUNDED: int = MotionState.Mode.GROUNDED
const AIRBORNE: int = MotionState.Mode.AIRBORNE
const GRINDING: int = MotionState.Mode.GRINDING

var _failures: int = 0
var _lines: PackedStringArray = PackedStringArray()
var _counts: Dictionary[String, int] = {}
var _context: String = ""
var _jump_speed: float = 0.0

# The observer of one run.
var _paid: Dictionary[int, bool] = {}
var _event_paid: Dictionary[int, int] = {}
var _pending_rail: int = NONE
var _pending_transition: bool = false
var _takeoff_tick: int = NONE
var _stage: int = 0
var _finished: bool = false
var _sink_s: float = NAN
var _first_gates: int = 0
var _gate_events: int = 0
var _matched_records: int = 0
var _cross_reported: bool = false
var _expected: Array[Array] = []


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text("out")
	var seeds: int = arguments.get_int("seeds", 14)
	if out_path == "" or not arguments.unknown_names(PackedStringArray(["out",
			"seeds"])).is_empty():
		print("PROBE_ERROR usage: -- --out=<file> [--seeds=<n>]")
		quit(2)
		return
	_say("# Reviewer probe of REV-03-rail-grinding")
	_say("")
	_say("Seeds per block: %d. Every line below comes from `RaceSimulation.step`." % seeds)
	_say("")
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			_hop_before_gate(rate, speed)
			_line_twice(rate, speed)
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			for blocker: bool in [false, true]:
				_fuzz_block(rate, speed, blocker, seeds)
	_say("")
	_say("## What the random runs met (all blocks)")
	var keys: Array = _counts.keys()
	keys.sort()
	for key: String in keys:
		_say("- %s: %d" % [key, _counts[key]])
	_say("")
	var summary: String = "PROBE_SUMMARY failures=%d" % _failures
	_say(summary)
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("PROBE_ERROR cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	quit(0 if _failures == 0 else 1)


func _say(line: String) -> void:
	_lines.append(line)
	print(line)


func _fail(what: String) -> void:
	_failures += 1
	if _failures <= MAX_FAILURE_LINES:
		_say("PROBE_FAIL %s | %s" % [_context, what])


func _count(key: String, amount: int = 1) -> void:
	_counts[key] = _counts.get(key, 0) + amount


## Case 1: a racer on rail A at 58 m hops; gate 0 lies at 60 m.
func _hop_before_gate(rate: int, speed: float) -> void:
	_context = "hop before gate 0, %d ticks/s, %s m/s" % [rate, speed]
	var simulation: RaceSimulation = Rails.make_race(rate, speed)
	if simulation == null or Rails.put_on_rail(simulation, Rails.RAIL_A, 58.0, speed) != OK:
		_fail("the race cannot be set up")
		return
	var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
	var hopped: int = Rails.tagged(events, RaceEvents.GRIND_ENDED, Rails.RAIL_A, &"hop").size()
	var meter_in_air: int = Rails.racer(simulation).flow.meter
	var landing_tick: int = NONE
	for _tick: int in 10 * rate:
		var tick: int = simulation.get_tick()
		events.append_array(Rails.step(simulation))
		if Rails.racer(simulation).motion.mode == GROUNDED:
			landing_tick = tick
			break
	var landed: RacerState = Rails.racer(simulation)
	events.append_array(Rails.step_until(simulation, RaceEvents.RACE_ENDED, 60 * rate))
	var ended: RacerState = Rails.racer(simulation)
	var gates: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED)
	var records: Array[SkillLogEntry] = Rails.records(simulation, GRIND, Rails.RAIL_A)
	var ok: bool = (hopped == 1 and meter_in_air == 0 and landing_tick != NONE
			and landed.stage_index == 1 and landed.checkpoints_passed == 1
			and landed.motion.s > 60.0 and landed.flow.meter == Rails.GRIND_FLOW
			and records.size() == 1 and records[0].reason == &"granted"
			and records[0].tick == landing_tick and records[0].flow_change == Rails.GRIND_FLOW
			and gates.size() == 2 and int(gates[0].magnitude) == 1
			and int(gates[1].magnitude) == 2 and ended.finished)
	if not ok:
		_fail("hopped=%d meter_in_air=%d landing_tick=%d stage=%d s=%s meter=%d records=%s"
				% [hopped, meter_in_air, landing_tick, landed.stage_index, landed.motion.s,
				landed.flow.meter, Rails.reasons(simulation, GRIND, Rails.RAIL_A)]
				+ " gates=%d finished=%s" % [gates.size(), ended.finished])
	_say("- hop from rail A at 58 m, %d ticks/s, %s m/s: landed at %.3f m in stage %d, gate"
			% [rate, speed, landed.motion.s, landed.stage_index]
			+ " events to the finish %d, rail record `%s` at the landing tick, meter %d: %s"
			% [gates.size(), Rails.reasons(simulation, GRIND, Rails.RAIL_A), landed.flow.meter,
			"ok" if ok else "FAIL"])


## Case 2: the line of the fixture, played twice.
func _line_twice(rate: int, speed: float) -> void:
	_context = "line, %d ticks/s, %s m/s" % [rate, speed]
	var finals: PackedInt64Array = PackedInt64Array()
	var ok: bool = true
	var note: String = ""
	for _run: int in 2:
		var simulation: RaceSimulation = Rails.make_race(rate, speed)
		if simulation == null:
			_fail("the race cannot be set up")
			return
		var pressed: PackedInt32Array = PackedInt32Array()
		var hashes: PackedInt64Array = PackedInt64Array()
		var events: Array[RaceEvent] = Rails.play_line(simulation, speed, pressed, hashes)
		var racer: RacerState = Rails.racer(simulation)
		finals.append(simulation.state_hash())
		var meter_at_last_record: int = 0
		for entry: SkillLogEntry in simulation.get_skill_log():
			if entry.outcome == GRIND or entry.outcome == TRANSITION:
				meter_at_last_record = entry.meter_after
		var gate_events: int = Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED).size()
		note = "A `%s`, transfer `%s`, B `%s`, meter after the last record %d, gates %d" % [
				Rails.reasons(simulation, GRIND, Rails.RAIL_A),
				Rails.reasons(simulation, TRANSITION, Rails.TRANSFER),
				Rails.reasons(simulation, GRIND, Rails.RAIL_B), meter_at_last_record,
				gate_events]
		ok = (ok and racer.finished and racer.checkpoints_passed == 2
				and Rails.reasons(simulation, GRIND, Rails.RAIL_A) == "granted"
				and Rails.reasons(simulation, TRANSITION, Rails.TRANSFER) == "granted"
				and Rails.reasons(simulation, GRIND, Rails.RAIL_B) == "granted"
				and meter_at_last_record == 2 * Rails.GRIND_FLOW + Rails.TRANSITION_FLOW
				and gate_events == 2
				and Kit.events_of(events, RaceEvents.FELL).is_empty()
				and Kit.events_of(events, RaceEvents.HIT).is_empty())
	ok = ok and finals[0] == finals[1]
	if not ok:
		_fail("%s, hashes %d %d" % [note, finals[0], finals[1]])
	_say("- line of the fixture, %d ticks/s, %s m/s: %s, equal hashes %s: %s" % [rate, speed,
			note, finals[0] == finals[1], "ok" if ok else "FAIL"])


func _fuzz_block(rate: int, speed: float, blocker: bool, seeds: int) -> void:
	_context = "block %d ticks/s, %s m/s, blocker %s" % [rate, speed, blocker]
	var simulation: RaceSimulation = Rails.make_race(rate, speed, Rails.build(blocker))
	if simulation == null:
		_fail("the race cannot be set up")
		return
	_jump_speed = simulation.get_params().jump_speed
	var base: PackedByteArray = simulation.snapshot()
	var window: int = Kit.load_simulation(rate).seconds_to_ticks(Rails.WINDOW_SECONDS)
	var failures_before: int = _failures
	var ticks: int = 0
	for seed_value: int in seeds:
		_context = "%d ticks/s, %s m/s, blocker %s, seed %d" % [rate, speed, blocker,
				seed_value]
		ticks += _fuzz_run(simulation, base, rate, speed, window, seed_value)
	_say("- random runs, %d ticks/s, %s m/s, blocker %s: %d runs, %d ticks, %d failures" % [
			rate, speed, blocker, seeds, ticks, _failures - failures_before])


## One seeded run with the observer, then the same inputs with a rewind. Returns its ticks.
func _fuzz_run(simulation: RaceSimulation, base: PackedByteArray, rate: int, speed: float,
		window: int, seed_value: int) -> int:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([rate, int(speed), seed_value, 20261230])
	if simulation.restore(base) != OK:
		_fail("the base snapshot is refused")
		return 0
	var scenario: int = seed_value % SCENARIOS
	var group: int = floori(float(seed_value) / float(SCENARIOS))
	var e_held: bool = group % 3 == 1
	var boost: bool = group % 4 == 3
	var first_bits: int = 0
	var forced_jump: int = NONE
	var forced_left: int = NONE
	var placed: Error = OK
	match scenario:
		0:
			placed = Rails.put_before_rail_a(simulation, speed)
			first_bits = InputFrame.JUMP_CONTEXT
		1:
			placed = Rails.put_on_ground(simulation, rng.randf_range(12.0, 29.0), Rails.A_LANE,
					speed)
			forced_jump = rng.randi_range(0, int(1.2 * float(rate)))
		2:
			placed = Rails.put_on_ground(simulation, rng.randf_range(138.0, 149.5),
					rng.randi_range(0, 1), speed)
			forced_left = rng.randi_range(0, int(1.3 * float(rate)))
		3:
			placed = Rails.put_on_ground(simulation, rng.randf_range(96.0, 108.0),
					rng.randi_range(3, 4), speed)
			forced_jump = rng.randi_range(0, int(1.2 * float(rate)))
		4:
			placed = Rails.put_on_ground(simulation, rng.randf_range(1.0, 7.0), 4, speed)
		5:
			placed = Rails.put_on_rail(simulation, Rails.RAIL_B, rng.randf_range(45.0, 95.0),
					speed)
		_:
			placed = Rails.put_on_rail(simulation, Rails.RAIL_A, rng.randf_range(36.0, 49.9),
					speed)
	if placed != OK:
		_fail("the racer cannot be placed (scenario %d)" % scenario)
		return 0
	var start: PackedByteArray = simulation.snapshot()
	var before: RacerState = Rails.racer(simulation)
	_reset_observer(before)
	var inputs: PackedInt32Array = PackedInt32Array()
	var hashes: PackedInt64Array = PackedInt64Array()
	var held: int = InputFrame.POWERSTEP if e_held else 0
	for index: int in int(RUN_SECONDS * float(rate)):
		var tick: int = simulation.get_tick()
		var bits: int = _random_bits(rng, rate, boost)
		if index == 0:
			bits |= first_bits
		if index == forced_jump:
			bits |= InputFrame.JUMP_CONTEXT
		if index == forced_left:
			bits = (bits & ~InputFrame.LANE_RIGHT) | InputFrame.LANE_LEFT
		var frames: Array[InputFrame] = [InputFrame.create(tick, bits, held)]
		var events: Array[RaceEvent] = simulation.step(frames)
		var after: RacerState = Rails.racer(simulation)
		inputs.append(bits)
		hashes.append(simulation.state_hash())
		_observe(simulation, tick, bits, before, after, events, window, boost)
		before = after
		if simulation.get_phase() == RaceState.Phase.ENDED:
			break
	_end_of_run(simulation, before)
	_rewind(simulation, start, inputs, held, hashes, rng, rate)
	return inputs.size()


func _random_bits(rng: RandomNumberGenerator, rate: int, boost: bool) -> int:
	var per_second: float = 1.0 / float(rate)
	var bits: int = 0
	if rng.randf() < 2.0 * per_second:
		bits |= InputFrame.JUMP_CONTEXT
	if rng.randf() < 0.4 * per_second:
		bits |= InputFrame.JUMP
	var lane: float = rng.randf()
	if lane < 1.5 * per_second:
		bits |= InputFrame.LANE_LEFT
	elif lane < 3.5 * per_second:
		bits |= InputFrame.LANE_RIGHT
	if rng.randf() < 0.4 * per_second:
		bits |= InputFrame.SLIDE
	if boost and rng.randf() < 0.5 * per_second:
		bits |= InputFrame.BOOST
	return bits


func _reset_observer(racer: RacerState) -> void:
	_paid.clear()
	_event_paid.clear()
	_pending_rail = NONE
	_pending_transition = false
	_takeoff_tick = NONE
	_stage = racer.stage_index
	_finished = false
	_sink_s = NAN
	_first_gates = racer.checkpoints_passed
	_gate_events = 0
	_matched_records = 0
	_cross_reported = false
	_expected.clear()
	if racer.stage_index != Rails.stage_at(racer.motion.s):
		_fail("the racer was placed in stage %d at %s m" % [racer.stage_index, racer.motion.s])


## Where the gate that ends `stage` stands on `route`; NAN if that route has none.
func _gate_s(route: int, stage: int) -> float:
	if route == 0:
		if stage < Rails.CHECKPOINTS.size():
			return Rails.CHECKPOINTS[stage]
		return Rails.FINISH_S
	if route == 1 and stage == 1:
		return Rails.BRANCH_GATE_S
	return NAN


func _expect(id: int, outcome: StringName, reasons: PackedStringArray) -> void:
	_expected.append([id, outcome, reasons])


## The reasons of a record that decides a payment of `id`: the first is paid, a later one is a
## duplicate.
func _expect_payment(id: int, outcome: StringName) -> void:
	if _paid.has(id):
		_expect(id, outcome, PackedStringArray(["duplicate"]))
	else:
		_paid[id] = true
		_expect(id, outcome, PackedStringArray(["granted", "meter_full_combo_only"]))


func _observe(simulation: RaceSimulation, tick: int, bits: int, before: RacerState,
		after: RacerState, events: Array[RaceEvent], window: int, boost: bool) -> void:
	var hit: bool = not Kit.events_of(events, RaceEvents.HIT).is_empty()
	var fell: bool = not Kit.events_of(events, RaceEvents.FELL).is_empty()
	var harm: bool = hit or fell
	var harm_reason: PackedStringArray = PackedStringArray(["fell" if fell else "hit"])
	var racing: bool = not before.finished
	var finished_now: bool = after.finished and not before.finished
	var mode_before: int = before.motion.mode
	var mode_after: int = after.motion.mode
	var rail_before: int = before.grind.rail_id
	var rail_after: int = after.grind.rail_id
	var ready: bool = racing and before.motion.recovery_ticks_left <= 0
	var hop_press: bool = ready and (bits & InputFrame.JUMP_CONTEXT) != 0
	var direction: int = 0
	if (bits & InputFrame.LANE_RIGHT) != 0:
		direction = 1
	elif (bits & InputFrame.LANE_LEFT) != 0:
		direction = -1
	if hit:
		_count("event hit")
	if fell:
		_count("event fell")
	# The state of a racer on a rail.
	if (mode_after == GRINDING) != (rail_after != NONE):
		_fail("tick %d: mode %d with rail %d" % [tick, mode_after, rail_after])
	if after.motion.forward_speed > 18.0 + Rails.EPSILON:
		_fail("tick %d: forward speed %s" % [tick, after.motion.forward_speed])
	if rail_after != NONE:
		var lane: int = Rails.rail_lane(rail_after)
		if after.motion.height != Rails.rail_height(rail_after):
			_fail("tick %d: height %s on rail %d" % [tick, after.motion.height, rail_after])
		if after.grind.transfer_id == NONE and (after.motion.lane_to != lane
				or after.motion.lane_from != lane
				or after.motion.lateral != Rails.lane_center(0, lane)):
			_fail("tick %d: off the line of rail %d" % [tick, rail_after])
	# The grind hop.
	if rail_before != NONE and hop_press:
		_count("hop")
		if rail_after != NONE:
			_fail("tick %d: a hop left the racer on rail %d" % [tick, rail_after])
		if not harm and (mode_after != AIRBORNE or after.motion.vertical_speed <= 0.0):
			_fail("tick %d: after a hop mode %d, vertical speed %s" % [tick, mode_after,
					after.motion.vertical_speed])
		if Rails.tagged(events, RaceEvents.GRIND_ENDED, rail_before, &"hop").size() != 1:
			_fail("tick %d: no grind_ended hop of rail %d" % [tick, rail_before])
	else:
		for event: RaceEvent in Kit.events_of(events, RaceEvents.GRIND_ENDED):
			if not event.context_tags.is_empty() and event.context_tags[0] == &"hop":
				_fail("tick %d: grind_ended hop without a JUMP_CONTEXT press on a rail" % tick)
	# A lane press on a rail.
	var starts: int = Kit.events_of(events, RaceEvents.TRANSFER_STARTED).size()
	var expect_start: bool = false
	if rail_before != NONE and ready and not hop_press and direction != 0:
		var free: bool = (rail_before == Rails.RAIL_A and direction == 1
				and before.grind.transfer_id == NONE)
		expect_start = (free and before.motion.s >= Rails.TRANSFER_S and before.motion.s
				< Rails.TRANSFER_S + Rails.RAIL_CAP * Rails.WINDOW_SECONDS)
		if not expect_start:
			_count("lane press on a rail outside a transfer")
			if free:
				_expect(Rails.TRANSFER, TRANSITION, PackedStringArray(["outside_window"]))
			if (rail_after == rail_before and before.grind.transfer_id == NONE
					and (after.motion.is_changing_lane()
					or after.motion.queued_shift_count != 0)):
				_fail("tick %d: a lane press outside a transfer changed the lanes" % tick)
	if expect_start != (starts == 1) or starts > 1:
		_fail("tick %d: transfer_started %d, expected %s at %s m" % [tick, starts,
				expect_start, before.motion.s])
	if expect_start:
		_count("transfer started")
		if (after.grind.transfer_id != Rails.TRANSFER or after.motion.lane_to != Rails.B_LANE
				or rail_after != Rails.RAIL_A):
			_fail("tick %d: the transfer did not start as said" % tick)
	# A landing: on the ground at the end of the tick, or in the air again from the kept jump
	# press that jumps on the landing tick (then the vertical speed is the jump speed exactly; a
	# jump or a hop that starts before the move has lost one step of gravity by the end).
	var landed: bool = (mode_before == AIRBORNE and not harm and (mode_after == GROUNDED
			or (mode_after == AIRBORNE and after.motion.vertical_speed == _jump_speed)))
	var snapped: bool = rail_before == NONE and rail_after != NONE
	if landed and mode_after == AIRBORNE:
		_count("landing with a kept jump press")
	if snapped:
		_count("snap")
		if harm or Kit.events_of(events, RaceEvents.GRIND_STARTED).size() != 1:
			_fail("tick %d: a snap with harm or without its event" % tick)
	# What an earlier tick left open.
	if _pending_rail != NONE:
		if harm:
			_expect(_pending_rail, GRIND, harm_reason)
			_pending_rail = NONE
		elif landed or snapped:
			_expect_payment(_pending_rail, GRIND)
			_pending_rail = NONE
	if _pending_transition:
		if harm:
			_expect(Rails.TRANSITION, TRANSITION, harm_reason)
			_pending_transition = false
		elif landed or snapped:
			_expect_payment(Rails.TRANSITION, TRANSITION)
			_pending_transition = false
	# The racer left its rail in this tick.
	if rail_before != NONE and rail_after != rail_before:
		if rail_after != NONE:
			_count("transfer completed")
			if (before.grind.transfer_id != Rails.TRANSFER or rail_after != Rails.RAIL_B
					or Rails.tagged(events, RaceEvents.GRIND_ENDED, rail_before,
					&"transfer").size() != 1
					or Rails.tagged(events, RaceEvents.GRIND_STARTED, rail_after,
					&"transfer").size() != 1):
				_fail("tick %d: rail %d to rail %d without the transfer" % [tick,
						rail_before, rail_after])
			_expect_payment(rail_before, GRIND)
			_expect_payment(Rails.TRANSFER, TRANSITION)
		elif hop_press:
			if before.grind.transfer_id != NONE:
				_count("hop out of a transfer")
				_expect(before.grind.transfer_id, TRANSITION,
						PackedStringArray(["not_cleared"]))
			if harm:
				_expect(rail_before, GRIND, harm_reason)
			else:
				_pending_rail = rail_before
		elif harm:
			_count("knocked off a rail")
			_expect(rail_before, GRIND, PackedStringArray(["hit"]))
			if before.grind.transfer_id != NONE:
				_expect(before.grind.transfer_id, TRANSITION, PackedStringArray(["hit"]))
		elif mode_after == GROUNDED:
			_count("rail end on the ground")
			_expect_payment(rail_before, GRIND)
		else:
			_count("rail end in the air")
			_pending_rail = rail_before
	# A take-off: the racer moves upwards in the air and did not before.
	if (mode_after == AIRBORNE and after.motion.vertical_speed > 0.0
			and (mode_before != AIRBORNE or before.motion.vertical_speed <= 0.0)):
		_takeoff_tick = tick
	# The technical fork.
	if before.motion.route_id == 0 and after.motion.route_id == 1:
		var in_air: bool = mode_before == AIRBORNE or _takeoff_tick == tick
		if harm:
			_count("fork crossed with harm")
			_expect(Rails.TRANSITION, TRANSITION, harm_reason)
		elif not in_air:
			_count("fork crossed on the ground")
			_expect(Rails.TRANSITION, TRANSITION, PackedStringArray(["not_airborne"]))
		elif _takeoff_tick == NONE or tick - _takeoff_tick >= window:
			_count("fork crossed in the air, take-off before the window")
			_expect(Rails.TRANSITION, TRANSITION, PackedStringArray(["outside_window"]))
		elif landed:
			_count("fork crossed in the air inside the window")
			_expect_payment(Rails.TRANSITION, TRANSITION)
		else:
			_count("fork crossed in the air inside the window")
			_pending_transition = true
	# The finish closes what is open.
	if finished_now:
		_count("finish")
		if _pending_rail != NONE:
			_expect(_pending_rail, GRIND, PackedStringArray(["finished"]))
			_pending_rail = NONE
		if _pending_transition:
			_expect(Rails.TRANSITION, TRANSITION, PackedStringArray(["finished"]))
			_pending_transition = false
		if rail_after != NONE:
			_expect(rail_after, GRIND, PackedStringArray(["finished"]))
			if after.grind.transfer_id != NONE:
				_expect(after.grind.transfer_id, TRANSITION, PackedStringArray(["finished"]))
	# The open exit and the open transition of the simulation are the observer's (one line a run).
	if not _cross_reported and (after.grind.exit_rail_id != _pending_rail
			or (after.grind.transition_id != NONE) != _pending_transition):
		_cross_reported = true
		_fail("tick %d: open exit %d and transition %d, the observer has %d and %s" % [tick,
				after.grind.exit_rail_id, after.grind.transition_id, _pending_rail,
				_pending_transition])
	# The records of this tick against what the rules ask for. The economy writes one record
	# (`granted`) per movement of the meter; the judge writes the record of the outcome.
	var meter_change: int = after.flow.meter - before.flow.meter
	var payments: int = 0
	var logged: int = 0
	if (not events.is_empty() or bits != 0 or meter_change != 0 or mode_before != mode_after
			or not _expected.is_empty() or before.motion.route_id != after.motion.route_id):
		var log: Array[SkillLogEntry] = simulation.get_skill_log()
		var index: int = log.size() - 1
		while index >= 0 and log[index].tick == tick:
			index -= 1
		for at: int in range(index + 1, log.size()):
			var entry: SkillLogEntry = log[at]
			if entry.outcome == SkillLog.OUTCOME_GRANTED:
				logged += entry.flow_change
			if entry.outcome != GRIND and entry.outcome != TRANSITION:
				continue
			_count("record %s / %s" % [entry.outcome, entry.reason])
			_matched_records += 1
			payments += _check_record(tick, entry, harm)
	for missing: Array in _expected:
		_fail("tick %d: no record %s of %d with a reason of %s" % [tick, missing[1],
				missing[0], missing[2]])
	_expected.clear()
	if not harm and not finished_now and not boost and meter_change != logged:
		_fail("tick %d: the meter changed by %d, the records of the economy say %d" % [tick,
				meter_change, logged])
	var paid_events: int = 0
	for event: RaceEvent in Kit.events_of(events, RaceEvents.PERFECT_ACTION):
		if event.context_tags.is_empty():
			continue
		if event.context_tags[0] == GRIND or event.context_tags[0] == TRANSITION:
			var id: int = int(event.magnitude)
			paid_events += 1
			_event_paid[id] = _event_paid.get(id, 0) + 1
			if _event_paid[id] > 1:
				_fail("tick %d: a second perfect_action of id %d" % [tick, id])
	if paid_events != payments:
		_fail("tick %d: %d perfect_action events, %d paying records" % [tick, paid_events,
				payments])
	_observe_progress(tick, before, after, events, harm, fell)


## One record of a rail or a route transition of this tick. Returns 1 if it decided a payment.
func _check_record(tick: int, entry: SkillLogEntry, harm: bool) -> int:
	var found: int = NONE
	for index: int in _expected.size():
		var wanted: Array = _expected[index]
		var reasons: PackedStringArray = wanted[2]
		if (wanted[0] == entry.opportunity_id and wanted[1] == entry.outcome
				and reasons.has(String(entry.reason))):
			found = index
			break
	if found == NONE:
		_fail("tick %d: a record %s / %s of %d that the rules do not ask for" % [tick,
				entry.outcome, entry.reason, entry.opportunity_id])
	else:
		_expected.remove_at(found)
	var base: int = Rails.GRIND_FLOW if entry.outcome == GRIND else Rails.TRANSITION_FLOW
	if entry.base_flow != base:
		_fail("tick %d: base FLOW %d of a %s" % [tick, entry.base_flow, entry.outcome])
	if entry.reason == &"granted":
		var prior: int = entry.combo_after - 1
		var multiplier: int = mini(5, 1 + floori(float(prior) / 3.0))
		var full: int = mini(base * multiplier, 40)
		if harm:
			_fail("tick %d: a payment in a tick with a hit or a fall" % tick)
		if entry.multiplier != multiplier:
			_fail("tick %d: multiplier %d at combo %d" % [tick, entry.multiplier,
					entry.combo_after])
		if entry.flow_change != full and not (entry.flow_change < full
				and entry.flow_change >= 0 and entry.meter_after == 100):
			_fail("tick %d: paid %d of %d x %d, meter %d" % [tick, entry.flow_change, base,
					multiplier, entry.meter_after])
		_count("payment of %d FLOW (base %d x %d)" % [entry.flow_change, base, multiplier])
		return 1
	if entry.reason == &"meter_full_combo_only":
		if harm or entry.flow_change != 0 or entry.meter_after != 100:
			_fail("tick %d: meter_full_combo_only with %d at %d" % [tick, entry.flow_change,
					entry.meter_after])
		return 1
	if entry.flow_change != 0:
		_fail("tick %d: %s / %s paid %d" % [tick, entry.outcome, entry.reason,
				entry.flow_change])
	return 0


## The stage of the racer from the gate positions alone, and its recovery.
func _observe_progress(tick: int, before: RacerState, after: RacerState,
		events: Array[RaceEvent], harm: bool, fell: bool) -> void:
	var gates: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED)
	for index: int in gates.size():
		_gate_events += 1
		_count("gate event")
		var wanted: int = after.checkpoints_passed - (gates.size() - 1 - index)
		if int(gates[index].magnitude) != wanted:
			_fail("tick %d: gate event %s, expected %d" % [tick, gates[index].magnitude,
					wanted])
	var s0: float = before.motion.s
	var s1: float = after.motion.s
	var ambiguous: bool = false
	if after.motion.route_id == before.motion.route_id:
		if s1 >= s0:
			var gate_s: float = _gate_s(after.motion.route_id, _stage)
			while not _finished and not is_nan(gate_s) and s0 < gate_s and gate_s <= s1:
				if absf(gate_s - s0) < Rails.EPSILON or absf(gate_s - s1) < Rails.EPSILON:
					ambiguous = true
				if after.motion.route_id == 0 and _stage >= Rails.CHECKPOINTS.size():
					_finished = true
				else:
					_stage += 1
					if before.grind.rail_id != NONE:
						_count("gate crossed on a rail")
					elif before.motion.mode == AIRBORNE:
						_count("gate crossed in the air")
				gate_s = _gate_s(after.motion.route_id, _stage)
			var next_s: float = _gate_s(after.motion.route_id, _stage)
			if not _finished and not is_nan(next_s) and (absf(next_s - s1) < Rails.EPSILON
					or absf(next_s - s0) < Rails.EPSILON):
				ambiguous = true
		else:
			_count("moved back")
			if not harm and Kit.events_of(events, RaceEvents.RECOVERED).is_empty():
				_fail("tick %d: moved back from %s to %s m without a hit or a fall" % [tick,
						s0, s1])
			if after.stage_index != before.stage_index:
				_fail("tick %d: a recovery changed the stage" % tick)
	else:
		_count("route change")
		if after.stage_index != before.stage_index:
			_fail("tick %d: a connector changed the stage" % tick)
	# The fall: the anchor lies at or behind the place where the racer sank below the surface.
	if after.motion.height < 0.0 and before.motion.height >= 0.0 and not fell:
		_sink_s = s1
	if fell:
		var next_gate: float = _gate_s(after.motion.route_id, _stage)
		if after.motion.route_id != before.motion.route_id:
			_fail("tick %d: a fall moved the racer to route %d" % [tick,
					after.motion.route_id])
		if not is_nan(_sink_s) and s1 > _sink_s:
			_fail("tick %d: the anchor at %s m lies ahead of %s m" % [tick, s1, _sink_s])
		if is_nan(_sink_s) and s1 > s0:
			_fail("tick %d: the anchor at %s m lies ahead of %s m" % [tick, s1, s0])
		if not is_nan(next_gate) and s1 >= next_gate:
			_fail("tick %d: the anchor at %s m lies beyond the gate at %s m" % [tick, s1,
					next_gate])
		if after.stage_index != before.stage_index:
			_fail("tick %d: a fall changed the stage" % tick)
		_count("fall recovered at %.1f m of route %d" % [s1, after.motion.route_id])
		_sink_s = NAN
	elif after.motion.height >= 0.0:
		_sink_s = NAN
	if ambiguous:
		_count("gate within 1e-9 m of a tick end (stage taken from the race)")
		if not after.finished:
			_stage = after.stage_index
		_finished = after.finished
	if after.finished != _finished:
		_fail("tick %d: finished %s, the observer says %s (s %s to %s)" % [tick,
				after.finished, _finished, s0, s1])
	elif not after.finished and (after.stage_index != _stage
			or after.checkpoints_passed != _stage):
		_fail("tick %d: stage %d with %d gates, the observer says %d (s %s to %s)" % [tick,
				after.stage_index, after.checkpoints_passed, _stage, s0, s1])


func _end_of_run(simulation: RaceSimulation, racer: RacerState) -> void:
	if not racer.finished:
		_count("run that did not finish in %d s" % int(RUN_SECONDS))
	if _gate_events != racer.checkpoints_passed - _first_gates:
		_fail("%d gate events for %d gates" % [_gate_events,
				racer.checkpoints_passed - _first_gates])
	var total: int = 0
	var granted: Dictionary[String, int] = {}
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.outcome != GRIND and entry.outcome != TRANSITION:
			continue
		total += 1
		if entry.reason == &"granted" or entry.reason == &"meter_full_combo_only":
			var key: String = "%s %d" % [entry.outcome, entry.opportunity_id]
			granted[key] = granted.get(key, 0) + 1
			if granted[key] > 1:
				_fail("id %s was paid twice in one race" % key)
	if total != _matched_records and simulation.get_skill_log_dropped() == 0:
		_fail("%d rail records in the log, %d seen in their ticks" % [total,
				_matched_records])


## The same inputs from the same start with a rewind in the middle: the state after every tick
## and the records of the skill log are the ones of the first run.
func _rewind(simulation: RaceSimulation, start: PackedByteArray, inputs: PackedInt32Array,
		held: int, hashes: PackedInt64Array, rng: RandomNumberGenerator, rate: int) -> void:
	var first_log: PackedStringArray = _log_texts(simulation)
	if simulation.restore(start) != OK:
		_fail("the start snapshot is refused")
		return
	var count: int = inputs.size()
	var from: int = rng.randi_range(0, maxi(0, count - 1))
	var to: int = mini(count, from + rng.randi_range(1, 3 * rate))
	var saved: PackedByteArray = PackedByteArray()
	var differing: int = 0
	var refused: int = 0
	for index: int in to:
		if index == from:
			saved = simulation.snapshot()
		elif rng.randf() < 0.05 and simulation.restore(simulation.snapshot()) != OK:
			refused += 1
		var frames: Array[InputFrame] = [InputFrame.create(simulation.get_tick(),
				inputs[index], held)]
		simulation.step(frames)
		if simulation.state_hash() != hashes[index]:
			differing += 1
	if simulation.restore(saved) != OK:
		_fail("the snapshot of tick index %d is refused" % from)
		return
	for index: int in range(from, count):
		if rng.randf() < 0.05 and simulation.restore(simulation.snapshot()) != OK:
			refused += 1
		var frames: Array[InputFrame] = [InputFrame.create(simulation.get_tick(),
				inputs[index], held)]
		simulation.step(frames)
		if simulation.state_hash() != hashes[index]:
			differing += 1
	_count("rewind and replay")
	if refused > 0:
		_fail("%d snapshots of its own state were refused by restore" % refused)
	if differing > 0:
		_fail("%d ticks of the replay with a rewind from %d to %d differ in their hash" % [
				differing, from, to])
	if _log_texts(simulation) != first_log:
		_fail("the skill log after the rewind differs from the one of the first run")


func _log_texts(simulation: RaceSimulation) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for entry: SkillLogEntry in simulation.get_skill_log():
		texts.append("%d %s %s %d %d %d" % [entry.tick, entry.outcome, entry.reason,
				entry.opportunity_id, entry.flow_change, entry.meter_after])
	return texts
