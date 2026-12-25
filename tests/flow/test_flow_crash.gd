extends "res://tests/harness/suite.gd"
## The crash rules of docs/plans/PHASE_02.md section 4.3 (01 "FLOW economy": "A crash resets combo
## and removes 50% current FLOW"; docs/FLOW_SYSTEM.md section 7; TD-046) in the three recovery
## scripts of Phase 01, at 60 and at 120 ticks per second. Right before the hit or the fall the
## racer gets 81 FLOW, a combo of 4 and a running boost; in the tick of the hit or the fall the
## combo becomes 0, the meter keeps floor(81 / 2) = 40, the boost ends and its cooldown starts;
## nothing more is deducted until the recovery and its protection are over, and the respawn of a
## fall deducts nothing.

const FlowKit := preload("res://tests/flow/flow_kit.gd")

const METER: int = 81
const KEPT: int = 40
const COMBO: int = 4
const BOOST_TICKS_LEFT: int = 50
## The recovery of each script, as the reason of the skill log and the tag of its events.
const CAUSES: Dictionary[String, StringName] = {
	"recovery_minor": &"minor", "recovery_major": &"major", "recovery_fall": &"fall",
}


func get_timeout_msec() -> int:
	return 30000


func test_a_minor_hit_resets_the_combo_halves_flow_once_and_ends_the_boost() -> void:
	for rate: int in FlowKit.RATES:
		_check_crash("recovery_minor", rate)


func test_a_major_hit_resets_the_combo_halves_flow_once_and_ends_the_boost() -> void:
	for rate: int in FlowKit.RATES:
		_check_crash("recovery_major", rate)


func test_a_fall_halves_flow_once_and_its_respawn_deducts_nothing_more() -> void:
	for rate: int in FlowKit.RATES:
		_check_crash("recovery_fall", rate)


func test_the_deduction_keeps_the_floor_of_half_the_meter() -> void:
	for rate: int in FlowKit.RATES:
		var economy: FlowEconomy = FlowKit.economy(rate)
		for meter: int in [0, 1, 2, 3, 39, 40, 81, 99, 100]:
			var flow: FlowComponent = FlowComponent.new()
			flow.meter = meter
			economy.begin(1, 0)
			economy.crash(flow, SkillLog.REASON_MINOR)
			@warning_ignore("integer_division")
			var kept: int = meter / 2
			check_eq(flow.meter, kept, "%d keeps %d at %d ticks per second" % [meter, kept, rate])
			var lost: Array[FlowChange] = []
			for change: FlowChange in economy.changes():
				if change.kind == FlowChange.Kind.FLOW_LOST:
					lost.append(change)
			check_eq(lost.size(), 1 if meter > kept else 0, "one flow_lost when FLOW was lost")
			var entry: SkillLogEntry = economy.get_log().entries().back()
			check(entry.outcome == SkillLog.OUTCOME_CRASH and entry.flow_change == kept - meter,
					"the crash is logged with what it took, %d at %d" % [meter, rate])


## Plays the script to the tick of its first hit or fall, puts FLOW, combo and a boost into the
## racer just before that tick, and checks that tick and every tick until the recovery and its
## protection are over. Then the same tick again without a boost: a BOOST press during the
## recovery is refused as `recovering`.
func _check_crash(script_name: String, rate: int) -> void:
	var cause: StringName = CAUSES[script_name]
	var note: String = "%s at %d ticks per second" % [script_name, rate]
	var recording: RaceInputScript = FlowKit.Kit.load_recording(script_name)
	var race_setup: RaceSetup = FlowKit.Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = FlowKit.Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var params: MovementParams = simulation.get_params()
	var cooldown: int = race_setup.config.seconds_to_ticks(0.5)
	var harm_tick: int = _find_first_harm(simulation, player)
	if not check(harm_tick >= 0, "the script has a hit or a fall, %s" % note):
		return
	var before: PackedByteArray = _snapshot_before(race_setup, recording, harm_tick)
	# With a running boost.
	_restore_with_flow(simulation, before, true)
	var events: Array[RaceEvent] = _step_script(simulation, player, harm_tick, 0)
	var harm: StringName = RaceEvents.FELL if cause == &"fall" else RaceEvents.HIT
	check_eq(FlowKit.Kit.events_of(events, harm).size(), 1, "the %s happens, %s" % [harm, note])
	check_eq(FlowKit.types(events), PackedStringArray([String(harm), "combo_changed",
			"boost_ended", "flow_lost"]), "the events of the tick in catalogue order, %s" % note)
	for event: RaceEvent in events:
		if event.type != harm:
			check_eq(event.context_tags, [cause], "%s is tagged %s, %s" % [event.type, cause, note])
	var lost: Array[RaceEvent] = FlowKit.Kit.events_of(events, RaceEvents.FLOW_LOST)
	if lost.size() == 1:
		check_eq(lost[0].magnitude, float(METER - KEPT), "41 FLOW lost, %s" % note)
	var flow: FlowComponent = FlowKit.racer(simulation).flow
	check_eq(flow.meter, KEPT, "the meter keeps floor(81 / 2), %s" % note)
	check(flow.combo_count == 0 and flow.grace_ticks_left == 0, "the combo is 0, %s" % note)
	check(flow.boost.kind == BoostState.Kind.NONE and flow.boost.cooldown_ticks_left == cooldown,
			"the boost ended and its cooldown started, %s" % note)
	check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_CRASH, cause).size(), 1,
			"the crash is logged with its recovery, %s" % note)
	# Every tick until the recovery and its protection are over, with BOOST pressed in the first
	# tick after the hit (cooldown).
	var window: int = _recovery_ticks(params, cause) + params.protection_ticks + 2
	var after: Array[RaceEvent] = []
	for index: int in window:
		var tick: int = simulation.get_tick()
		after.append_array(_step_script(simulation, player, tick,
				InputFrame.BOOST if index == 0 else 0))
	check_eq(FlowKit.Kit.events_of(after, RaceEvents.RECOVERED).size(), 1,
			"the recovery ended in the window, %s" % note)
	check_eq(FlowKit.Kit.events_of(after, RaceEvents.HIT).size()
			+ FlowKit.Kit.events_of(after, RaceEvents.FELL).size(), 0,
			"protection prevents a repeated hit, %s" % note)
	check_eq(FlowKit.Kit.events_of(after, RaceEvents.FLOW_LOST).size(), 0,
			"no second deduction, also at a respawn, %s" % note)
	check_eq(FlowKit.racer(simulation).flow.meter, KEPT, "still 40 FLOW, %s" % note)
	check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
			SkillLog.REASON_COOLDOWN).size(), 1, "a press in the cooldown is refused, %s" % note)
	check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_CRASH).size(), 1,
			"one crash per recovery, %s" % note)
	# The same tick without a boost: no cooldown, so a press in the recovery is refused as such.
	_restore_with_flow(simulation, before, false)
	events = _step_script(simulation, player, harm_tick, 0)
	check_eq(FlowKit.types(events), PackedStringArray([String(harm), "combo_changed",
			"flow_lost"]), "without a boost no boost ends, %s" % note)
	_step_script(simulation, player, harm_tick + 1, InputFrame.BOOST)
	check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
			SkillLog.REASON_RECOVERING).size(), 1, "a press in the recovery is refused, %s" % note)
	flow = FlowKit.racer(simulation).flow
	check(flow.meter == KEPT and not flow.boost.is_active(), "no boost started, %s" % note)


## The tick of the first hit or fall of the script, or -1 if the race ends without one.
func _find_first_harm(simulation: RaceSimulation, player: InputScriptPlayer) -> int:
	var last: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last:
		var tick: int = simulation.get_tick()
		for event: RaceEvent in _step_script(simulation, player, tick, 0):
			if event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
				return tick
			if event.type == RaceEvents.RACE_ENDED:
				return -1
	return -1


## The snapshot of a fresh race of the script just before `harm_tick`.
func _snapshot_before(race_setup: RaceSetup, recording: RaceInputScript,
		harm_tick: int) -> PackedByteArray:
	var simulation: RaceSimulation = FlowKit.Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	while simulation.get_tick() < harm_tick:
		_step_script(simulation, player, simulation.get_tick(), 0)
	return simulation.snapshot()


## Restores the snapshot with 81 FLOW, a combo of 4 with a long grace and, if `boosting`, a
## normal boost with 50 ticks to go.
func _restore_with_flow(simulation: RaceSimulation, snapshot: PackedByteArray,
		boosting: bool) -> void:
	if simulation.restore(snapshot) != OK:
		fail("the snapshot before the hit is refused")
		return
	var state: RaceState = FlowKit.Kit.read_state(simulation)
	var flow: FlowComponent = state.racers[0].flow
	flow.meter = METER
	flow.combo_count = COMBO
	flow.grace_ticks_left = 10000
	if boosting:
		flow.boost.kind = BoostState.Kind.BOOST
		flow.boost.ticks_left = BOOST_TICKS_LEFT
	check_eq(FlowKit.Kit.write_state(simulation, state), OK, "the FLOW state is accepted")


## One tick with the input of the script and the extra bits.
func _step_script(simulation: RaceSimulation, player: InputScriptPlayer, tick: int,
		extra: int) -> Array[RaceEvent]:
	var inputs: Array[InputFrame] = []
	inputs.resize(player.get_slot() + 1)
	inputs[player.get_slot()] = InputFrame.create(tick, player.pressed_at(tick) | extra)
	return simulation.step(inputs)


func _recovery_ticks(params: MovementParams, cause: StringName) -> int:
	match cause:
		&"major":
			return params.major_recovery_ticks
		&"fall":
			return params.fall_recovery_ticks
	return params.minor_recovery_ticks
