extends "res://tests/harness/suite.gd"
## The FLOW model of the live HUD (scripts/ui/flow_view_model.gd; task 02-flow-hud-feedback),
## headless and without nodes, on copies of the state of real races at 60 and at 120 ticks per
## second (tests/flow/flow_kit.gd: grants through the test entry point, boosts through the input,
## FLOW put in through a restore): the value, the lit segments, READY at 40 and not at 39,
## OVERDRIVE READY at 100, the combo count and its tier, a running boost and Overdrive, the empty
## state before the first grant, a value that is always the one of the state, and signals that
## come only when their values changed.

const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const SEGMENTS: int = 10
const SIGNALS: Array[StringName] = [&"meter_changed", &"status_changed", &"combo_changed"]
## The grants of the script: base FLOW, then the meter, the lit segments, the status and the combo
## after it. The tiers are those of 01 (x1 for 0 to 2 prior events, x2 from 3): the fourth grant
## of base 10 pays 20.
const GRANTS: Array[Array] = [
	[39, 39, 3, FlowViewModel.Status.NONE, 1],
	[1, 40, 4, FlowViewModel.Status.READY, 2],
	[40, 80, 8, FlowViewModel.Status.READY, 3],
	[10, 100, 10, FlowViewModel.Status.OVERDRIVE_READY, 4],
]

var _model: FlowViewModel = null
var _heard: Dictionary[StringName, int] = {}
var _wanted: Dictionary[StringName, int] = {}
var _last: Array = []
var _mismatches: PackedStringArray = PackedStringArray()


func test_the_values_follow_scripted_race_states_at_60_and_at_120_ticks_per_second() -> void:
	for rate: int in FlowKit.RATES:
		_play(rate)


func test_the_segments_fit_both_thresholds_and_the_tiers_are_those_of_01() -> void:
	var flow: FlowConfig = FlowKit.config()
	var model: FlowViewModel = FlowViewModel.new()
	model.configure(flow, UiTheme.measure(&"flow_segments"))
	check_eq(model.get_segment_count(), SEGMENTS, "segments of the theme")
	check(model.segments_fit_thresholds(), "40 and 100 lie on segment boundaries")
	check_eq(model.get_threshold_segments(), 4, "the boost threshold fills four segments")
	var lit: Dictionary[int, int] = {0: 0, 9: 0, 10: 1, 39: 3, 40: 4, 99: 9, 100: 10}
	for meter: int in lit:
		check_eq(FlowViewModel.lit_of(meter, 100, SEGMENTS), lit[meter], "lit at %d" % meter)
	for combo: int in FlowKit.TIERS.size():
		check_eq(FlowViewModel.tier_of(combo, flow.combo_tier_starts, flow.combo_multiplier_cap),
				FlowKit.TIERS[combo], "tier at combo %d" % combo)
	var none: BoostState.Kind = BoostState.Kind.NONE
	check_eq(FlowViewModel.status_of(39, none, 40, 100), FlowViewModel.Status.NONE, "39")
	check_eq(FlowViewModel.status_of(40, none, 40, 100), FlowViewModel.Status.READY, "40")
	check_eq(FlowViewModel.status_of(99, none, 40, 100), FlowViewModel.Status.READY, "99")
	check_eq(FlowViewModel.status_of(100, none, 40, 100), FlowViewModel.Status.OVERDRIVE_READY,
			"100")
	check_eq(FlowViewModel.status_of(100, BoostState.Kind.BOOST, 40, 100),
			FlowViewModel.Status.BOOST, "a running boost comes first")
	check_eq(FlowViewModel.status_of(0, BoostState.Kind.OVERDRIVE, 40, 100),
			FlowViewModel.Status.OVERDRIVE, "a running Overdrive comes first")
	# Every state has its own text (01: "tier colour plus shape/label communicates state").
	var texts: PackedStringArray = PackedStringArray()
	for key: StringName in FlowViewModel.STATUS_KEYS:
		if key != &"":
			check(not texts.has(UiText.text(key)), "%s has its own text" % key)
			texts.append(UiText.text(key))
	check_eq(texts, PackedStringArray(["READY", "OVERDRIVE READY", "BOOST", "OVERDRIVE"]), "texts")
	# A segment count that cuts a threshold is reported.
	model.configure(flow, 12)
	check(not model.segments_fit_thresholds(), "12 segments cut 40 of 100")


func test_only_a_grant_of_the_local_racer_of_this_race_ends_the_empty_state() -> void:
	var model: FlowViewModel = FlowViewModel.new()
	model.begin_race(1, 9)
	var state: RaceState = RaceState.new()
	state.race_id = 9
	for slot: int in 2:
		var racer: RacerState = RacerState.new()
		racer.slot = slot
		state.racers.append(racer)
	model.update(state)
	for event: RaceEvent in [_granted(0, 9), _granted(1, 8)]:
		model.observe_event(event)
		model.update(state)
		check(model.is_empty(), "a grant of slot %d of race %d" % [event.actor_slot, event.race_id])
	model.observe_event(_granted(1, 9))
	model.update(state)
	check(not model.is_empty(), "the grant of the local racer ends the empty state")
	check_eq(model.get_value(), 0, "the value of the state, also when it was spent again")
	check_eq(model.get_value_text(), "0 / 100", "value text")
	model.begin_race(1, 10)
	model.update(state)
	check(model.is_empty(), "a new race starts empty")


func _play(rate: int) -> void:
	var note: String = "%d ticks/s" % rate
	var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
	var bus: RaceEventBus = RaceEventBus.new()
	_model = FlowViewModel.new()
	_model.configure(simulation.get_flow_config(), SEGMENTS)
	_model.begin_race(0, Kit.RACE_ID)
	bus.event_confirmed.connect(_model.observe_event)
	_heard.clear()
	_wanted.clear()
	_last = []
	_mismatches.clear()
	for signal_name: StringName in SIGNALS:
		_heard[signal_name] = 0
		_wanted[signal_name] = 0
		_model.connect(signal_name, func() -> void: _heard[signal_name] += 1)
	var state: RaceState = RaceState.new()
	for index: int in 3:
		_tick(simulation, bus, state, 0)
	check(_model.is_empty(), "empty before the first grant, %s" % note)
	check_null(_model.get_value(), "no value before the first grant, %s" % note)
	check_eq([_model.get_value_text(), _model.get_lit_segments(), _model.get_status_text(),
			_model.get_combo_text(), _model.get_tier_text()], ["", 0, "", "", ""],
			"the texts of the empty state, %s" % note)
	for index: int in GRANTS.size():
		var grant: Array = GRANTS[index]
		simulation.submit_skill_event(0, FlowKit.hazard(0, index + 1, grant[0]))
		_tick(simulation, bus, state, 0)
		var step: String = "grant %d of base %d, %s" % [index + 1, grant[0], note]
		check_eq([_model.get_value(), _model.get_lit_segments(), _model.get_status(),
				_model.get_combo_count()], [grant[1], grant[2], grant[3], grant[4]], step)
		check_eq(_model.get_tier(), FlowKit.TIERS[grant[4]], "tier, %s" % step)
		check_eq(_model.get_value_text(), "%d / 100" % grant[1], "value text, %s" % step)
		check_eq(_model.get_combo_text(), "COMBO %d" % grant[4], "combo text, %s" % step)
		check_eq(_model.get_tier_text(), "×%d" % FlowKit.TIERS[grant[4]], "tier text, %s" % step)
		check_eq(_model.is_full(), grant[1] == 100, "full meter, %s" % step)
	check_eq(_model.get_status_text(), "OVERDRIVE READY", "at 100, %s" % note)
	# Overdrive: spends 100 and ends the combo; the panel shows the 0 that the state holds.
	_tick(simulation, bus, state, InputFrame.BOOST)
	check_eq([_model.get_status(), _model.get_value(), _model.get_combo_count(),
			_model.get_tier_text(), _model.is_full()], [FlowViewModel.Status.OVERDRIVE, 0, 0, "",
			false], "Overdrive, %s" % note)
	check_eq(_model.get_status_text(), "OVERDRIVE", "Overdrive text, %s" % note)
	var overdrive_ticks: int = _run_out(simulation, bus, state)
	check(overdrive_ticks > rate, "the Overdrive ran %d ticks, %s" % [overdrive_ticks, note])
	check_eq(_model.get_status(), FlowViewModel.Status.NONE, "after the Overdrive, %s" % note)
	# A normal boost from a restored meter of 40: READY, then BOOST; the combo stays.
	check_eq(FlowKit.set_flow(simulation, 0, 40, 2), OK, "restore, %s" % note)
	_tick(simulation, bus, state, 0)
	check_eq([_model.get_status(), _model.get_value(), _model.get_combo_count(),
			_model.get_tier()], [FlowViewModel.Status.READY, 40, 2, 1], "restored, %s" % note)
	_tick(simulation, bus, state, InputFrame.BOOST)
	check_eq([_model.get_status(), _model.get_value(), _model.get_combo_count()],
			[FlowViewModel.Status.BOOST, 0, 2], "boost, %s" % note)
	_run_out(simulation, bus, state)
	check_eq(_model.get_status(), FlowViewModel.Status.NONE, "after the boost, %s" % note)
	check_eq(_mismatches, PackedStringArray(), "values that are not those of the state, %s"
			% note)
	for signal_name: StringName in SIGNALS:
		check_eq(_heard[signal_name], _wanted[signal_name], "%s only on change, %s"
				% [signal_name, note])


## Steps the race one tick with `pressed`, publishes its events, shows the copy of its state and
## checks the model against the state.
func _tick(simulation: RaceSimulation, bus: RaceEventBus, state: RaceState, pressed: int) -> void:
	bus.publish_all(FlowKit.step_pressed(simulation, 0, pressed))
	simulation.copy_state_to(state)
	_model.update(state)
	var flow: FlowComponent = state.racers[0].flow
	var shown: Array = [_model.is_empty(), flow.meter]
	var status: FlowViewModel.Status = FlowViewModel.status_of(flow.meter, flow.boost.kind, 40, 100)
	var now: Array = [shown, status, flow.combo_count]
	for index: int in SIGNALS.size():
		if _last.is_empty() or now[index] != _last[index]:
			_wanted[SIGNALS[index]] += 1
	_last = now
	if _mismatches.size() >= 8:
		return
	var expected: Variant = null if _model.is_empty() else flow.meter
	if _model.get_value() != expected or _model.get_status() != status:
		_mismatches.append("tick %d: shows %s %s, the state holds %d %s" % [state.tick,
				_model.get_value(), _model.get_status(), flow.meter, status])
	if _model.get_lit_segments() != (0 if _model.is_empty() else FlowViewModel.lit_of(flow.meter,
			100, SEGMENTS)):
		_mismatches.append("tick %d: %d segments lit at %d" % [state.tick,
				_model.get_lit_segments(), flow.meter])


## Steps until the running boost and its cooldown have ended; returns the ticks of the boost.
func _run_out(simulation: RaceSimulation, bus: RaceEventBus, state: RaceState) -> int:
	var running: int = 0
	for index: int in 1000:
		var boost: BoostState = state.racers[0].flow.boost
		if not boost.is_active() and boost.cooldown_ticks_left == 0:
			break
		running += 1 if boost.is_active() else 0
		_tick(simulation, bus, state, 0)
	return running


func _granted(slot: int, race_id: int) -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.type = RaceEvents.FLOW_GRANTED
	event.actor_slot = slot
	event.race_id = race_id
	event.magnitude = 0.0
	return event
