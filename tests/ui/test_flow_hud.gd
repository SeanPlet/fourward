extends "res://tests/harness/suite.gd"
## The FLOW panel and the skill callouts of the HUD scene (scenes/ui/race_hud.tscn; task
## 02-flow-hud-feedback; 08 section 5; 01 "HUD and audiovisual feedback"): over 600 frames of a
## real race with grants, a boost and an Overdrive no node is rebuilt and each text or style is
## assigned only on frames where its source changed; each callout (PERFECT DODGE, PERFECT SLIDE,
## TRICK, CLEAN LANDING, GOLD STEP, and since task 03-traversal-feedback GRIND, RAIL TRANSFER and
## ROUTE TRANSITION) comes only from its confirmed event, shows the FLOW paid, has its own label
## and shape, disappears after `HudConfig.callout_seconds` and stays outside the centre corridor at
## 1920x1080, 1280x720 and 2560x1080; and in a scripted race on the greybox course a callout comes
## in exactly the ticks of the confirmed events, never for a refusal.

const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const RaceHudSuite := preload("res://tests/ui/test_race_hud.gd")

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const SKILLED_SCRIPT_PATH: String = "res://resources/maps/greybox_scripts/skill_skilled.tres"
## The tick after the start, and the opportunity id, of the grant that is submitted twice.
const DUPLICATE_TICK: int = 30
const DUPLICATE_OPPORTUNITY: int = 900
const WINDOW_SIZES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720),
		Vector2i(2560, 1080)]
## The centre corridor that no callout may cover (task acceptance; MASTER section 10).
const CENTRE: Rect2 = Rect2(0.25, 0.20, 0.5, 0.6)
const FRAMES: int = 600
const TICK_PATTERN: PackedInt32Array = [1, 0, 2, 1, 1, 0]
const FRAME_SECONDS: float = 1.0 / 72.0
## The script of the update test, by the tick of the race counted from the first frame: a grant of
## base FLOW with the opportunity id, and the callout that the tick publishes with it; or a press.
const GRANT_TICKS: Dictionary[int, Array] = {
	20: [15, 1, &"perfect_dodge"], 70: [15, 2, &"perfect_slide"], 110: [10, 3, &"trick"],
	111: [15, 4, &"perfect_landing"], 260: [40, 5, &""], 275: [40, 6, &""],
	290: [40, 7, &"gold_step"], 360: [10, 8, &"rail_grind"], 390: [20, TRANSFER_ID,
	&"route_transition"], 420: [20, 10, &"route_transition"],
}
## The id that the tests give a rail transfer of the course (`HudCalloutModel.set_transfer_ids`): a
## perfect route transition with it shows RAIL TRANSFER, with another id ROUTE TRANSITION.
const TRANSFER_ID: int = 9
const PRESS_TICKS: PackedInt32Array = [150, 330]
const KEYS: Array[StringName] = [&"flow_value", &"flow_segments", &"flow_status", &"flow_accent",
		&"flow_combo", &"flow_tier", &"callout"]
## The skill callout of each kind: the type, the tag and the magnitude (the id) of its confirmed
## event, and its label.
const CALLOUTS: Array[Array] = [
	[&"perfect_action", &"perfect_dodge", "PERFECT DODGE", 7.0],
	[&"perfect_action", &"perfect_slide", "PERFECT SLIDE", 7.0],
	[&"perfect_action", &"trick", "TRICK", 7.0],
	[&"perfect_action", &"perfect_landing", "CLEAN LANDING", 7.0],
	[&"powerstep_qualified", &"gold_step", "GOLD STEP", 7.0],
	[&"perfect_action", &"rail_grind", "GRIND", 7.0],
	[&"perfect_action", &"route_transition", "RAIL TRANSFER", float(TRANSFER_ID)],
	[&"perfect_action", &"route_transition", "ROUTE TRANSITION", 7.0],
]

var _holder: Control = null
var _hud: RaceHud = null
var _config: HudConfig = null


func set_up() -> void:
	_config = HudConfig.load_default()
	_holder = Control.new()
	_holder.name = "FlowHudHolder"
	_holder.size = Vector2(1920.0, 1080.0)
	scene_tree().root.add_child(_holder)
	_hud = (load(RaceHud.SCENE_PATH) as PackedScene).instantiate() as RaceHud
	_holder.add_child(_hud)
	_hud.configure(load(COURSE_PATH) as RaceCourse, Kit.load_simulation(60), _config,
			load(HudRoster.PLACEHOLDER_PATH) as HudRoster, FlowKit.config())


func tear_down() -> void:
	if _holder != null:
		_holder.free()
		_holder = null


func test_over_600_frames_no_node_is_rebuilt_and_flow_values_are_set_only_on_change() -> void:
	var simulation: RaceSimulation = FlowKit.open_race(60, PackedInt32Array([0]))
	var bus: RaceEventBus = RaceEventBus.new()
	_hud.begin_race(bus, 0, Kit.RACE_ID)
	_hud.get_callout_model().set_transfer_ids(PackedInt32Array([TRANSFER_ID]))
	var state: RaceState = RaceState.new()
	simulation.copy_state_to(state)
	var first_tick: int = state.tick
	var ids_before: Array[int] = _instance_ids(_hud)
	var nodes_before: int = scene_tree().get_node_count()
	var counts: Dictionary[StringName, int] = _hud.get_assignments()
	# What the panel draws before the first frame: nothing lit, no gold, no tier, no callout.
	var previous: Dictionary = {"value": null, "status": null, "combo": null,
			"segments": [0, false], "gold": false, "tier": "", "callout": []}
	var sources_of: Dictionary[StringName, String] = {&"flow_value": "value",
			&"flow_segments": "segments", &"flow_status": "status", &"flow_accent": "gold",
			&"flow_combo": "combo", &"flow_tier": "tier", &"callout": "callout"}
	var granted: Array[bool] = [false]
	bus.event_confirmed.connect(func(event: RaceEvent) -> void:
		granted[0] = granted[0] or event.type == RaceEvents.FLOW_GRANTED)
	var mismatches: PackedStringArray = PackedStringArray()
	var changes: Dictionary[String, int] = {}
	var kinds_seen: Dictionary[int, bool] = {}
	# The panel keeps the width of the theme in every state (the captures of this task showed
	# OVERDRIVE READY and a two-digit combo widening it).
	var widest: float = 0.0
	var widest_texts: PackedStringArray = PackedStringArray()
	for frame: int in FRAMES:
		for index: int in TICK_PATTERN[frame % TICK_PATTERN.size()]:
			_step_script(simulation, bus, state.tick - first_tick)
			simulation.copy_state_to(state)
		_hud.show_state(state)
		_hud.advance(FRAME_SECONDS)
		var width: float = _hud.get_flow_panel().get_minimum_size().x
		if width > widest:
			widest = width
			widest_texts = _hud.get_flow_panel().get_texts()
		for row: HudCalloutRow in _hud.get_callouts().get_shown_rows():
			kinds_seen[row.get_kind()] = true
		var sources: Dictionary = _sources(state, granted[0])
		var now: Dictionary[StringName, int] = _hud.get_assignments()
		for key: StringName in KEYS:
			var source: String = sources_of[key]
			var changed: bool = sources[source] != previous[source]
			var assigned: bool = now.get(key, 0) > counts.get(key, 0)
			if changed:
				changes[source] = changes.get(source, 0) + 1
			if changed != assigned and mismatches.size() < 12:
				mismatches.append("frame %d tick %d: %s %s, its source %s %s" % [frame,
						state.tick, key, "assigned" if assigned else "not assigned", source,
						"changed" if changed else "did not change"])
		previous = sources
		counts = now
	check_eq(mismatches, PackedStringArray(), "assignments that do not follow their source")
	check_eq(_instance_ids(_hud), ids_before, "instance ids of the HUD nodes after %d frames"
			% FRAMES)
	check_eq(scene_tree().get_node_count(), nodes_before, "nodes in the tree")
	check(state.tick - first_tick >= 480, "the frames step %d ticks" % (state.tick - first_tick))
	check(changes.get("value", 0) >= 8 and changes.get("status", 0) >= 6
			and changes.get("gold", 0) >= 2 and changes.get("callout", 0) >= 6,
			"the sources changed: %s" % str(changes))
	check_eq(kinds_seen.size(), HudCalloutModel.KIND_COUNT, "every kind was shown: %s"
			% str(kinds_seen.keys()))
	check_eq(_hud.get_assignments().get(&"callout", 0) > 0, true, "callouts were assigned")
	# The widest state that a race can reach: a full meter (OVERDRIVE READY) with a combo of three
	# digits, drawn from a copy of the state.
	var full: RaceState = RaceState.new()
	simulation.copy_state_to(full)
	full.racers[0].flow.meter = 100
	full.racers[0].flow.combo_count = 199
	_hud.show_state(full)
	var texts: PackedStringArray = _hud.get_flow_panel().get_texts()
	check(texts.has(UiText.text(&"HUD_FLOW_OVERDRIVE_READY")) and str(texts).contains("199"),
			"the widest state is drawn: %s" % str(texts))
	if _hud.get_flow_panel().get_minimum_size().x > widest:
		widest = _hud.get_flow_panel().get_minimum_size().x
		widest_texts = texts
	check(widest <= float(UiTheme.measure(&"flow_panel_width")), "the FLOW panel needs %.1f px"
			% widest + " for %s" % str(widest_texts))
	print("FLOW_HUD_ASSIGNMENTS frames=%d ticks=%d %s" % [FRAMES, state.tick - first_tick,
			str(_hud.get_assignments())])
	print("FLOW_HUD_WIDEST width=%.1f limit=%d texts=%s" % [widest,
			UiTheme.measure(&"flow_panel_width"), str(widest_texts)])


func test_each_callout_comes_from_its_confirmed_event_and_shows_the_flow_paid() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	_hud.begin_race(bus, 2, 5)
	var model: HudCalloutModel = _hud.get_callout_model()
	model.set_transfer_ids(PackedInt32Array([TRANSFER_ID]))
	var stack: HudCalloutStack = _hud.get_callouts()
	# The state copies of the race after the ticks: the ledger of racer 2 holds the key of each
	# grant published (`HudCalloutModel.update`).
	var state: RaceState = ledger_state(5, 2)
	var ledger: FlowComponent = state.racers[0].flow
	# What publishes no callout: a grant alone, another skill event, another racer, another race.
	_publish(bus, RaceEvents.FLOW_GRANTED, 2, 5, 10, &"paid", 15.0)
	ledger.ledger_keys.append(grant_key(5, 2, 900, HudCalloutModel.action_code_of(
			HudCalloutModel.Kind.PERFECT_DODGE)))
	_publish(bus, RaceEvents.SKILL_MISSED, 2, 5, 11, &"trick", 3.0)
	_publish(bus, RaceEvents.POWERSTEP_QUALIFIED, 2, 5, 12, &"hyperstep", 2.0)
	_publish(bus, RaceEvents.PERFECT_ACTION, 1, 5, 13, &"perfect_dodge", 4.0)
	_publish(bus, RaceEvents.PERFECT_ACTION, 2, 4, 14, &"perfect_dodge", 4.0)
	_publish(bus, RaceEvents.LANDING_PENALTY, 2, 5, 15, &"no_press", 6.0)
	state.tick = 16
	model.update(state)
	check_eq(model.get_count(), 0, "no callout without its confirmed event")
	check_eq(stack.get_shown_rows().size(), 0, "no row shown")
	var labels: PackedStringArray = PackedStringArray()
	var shapes: Array[String] = []
	for kind: int in CALLOUTS.size():
		var tick: int = 100 + kind
		_publish(bus, RaceEvents.FLOW_GRANTED, 2, 5, tick, &"paid", 10.0 + kind)
		ledger.ledger_keys.append(grant_key(5, 2, int(CALLOUTS[kind][3]),
				HudCalloutModel.action_code_of(kind)))
		_publish(bus, CALLOUTS[kind][0], 2, 5, tick, CALLOUTS[kind][1], CALLOUTS[kind][3])
		check_eq(model.get_waiting_count(), 1, "callout %s waits for the state of its tick"
				% CALLOUTS[kind][2])
		state.tick = tick + 1
		model.update(state)
		_hud.advance(FRAME_SECONDS)
		var row: HudCalloutRow = stack.get_row(0)
		check_eq([row.visible, row.get_kind(), row.get_label_text(), row.get_amount_text()],
				[true, kind, CALLOUTS[kind][2], "+%d FLOW" % (10 + kind)], "callout %s"
				% CALLOUTS[kind][2])
		labels.append(row.get_label_text())
		shapes.append(_shape_of(row.get_shape().get_theme_stylebox(&"panel") as StyleBoxFlat))
	# A callout without a grant of its own in its tick shows its label alone.
	_publish(bus, RaceEvents.POWERSTEP_QUALIFIED, 2, 5, 108, &"gold_step", 3.0)
	state.tick = 109
	model.update(state)
	check_eq([stack.get_row(0).get_kind(), stack.get_row(0).get_amount_text()],
			[HudCalloutModel.Kind.GOLD_STEP, ""], "a callout without its own grant")
	for index: int in labels.size():
		for other: int in range(index + 1, labels.size()):
			check_ne(labels[index], labels[other], "label %d and %d differ" % [index, other])
			check_ne(shapes[index], shapes[other], "the shapes of %s and %s differ, not only "
					% [labels[index], labels[other]] + "their colours")
	check_eq(stack.get_shown_rows().size(), stack.get_row_count(), "the newest three are shown")
	await _check_layout()
	# The three callouts of the rails (task 03-traversal-feedback) as the newest three: each outside
	# the centre corridor and inside the margin at the three sizes.
	for kind: int in [HudCalloutModel.Kind.GRIND, HudCalloutModel.Kind.RAIL_TRANSFER,
			HudCalloutModel.Kind.ROUTE_TRANSITION]:
		_publish(bus, CALLOUTS[kind][0], 2, 5, 200 + kind, CALLOUTS[kind][1], CALLOUTS[kind][3])
	state.tick = 210
	model.update(state)
	var newest: Array[String] = []
	for row: HudCalloutRow in stack.get_shown_rows():
		newest.append(row.get_label_text())
	newest.sort()
	check_eq(newest, ["GRIND", "RAIL TRANSFER", "ROUTE TRANSITION"], "the rail callouts shown")
	await _check_layout()
	# The callouts disappear after their duration, the newest last.
	var seconds: float = 0.0
	while model.get_count() > 0 and seconds < 5.0:
		check(stack.get_row(0).visible, "the newest is shown at %.3f s" % seconds)
		_hud.advance(FRAME_SECONDS)
		seconds += FRAME_SECONDS
	check(seconds + FRAME_SECONDS >= _config.callout_seconds - 0.001
			and seconds <= _config.callout_seconds + FRAME_SECONDS,
			"the newest went after %.3f s of %.3f s" % [seconds, _config.callout_seconds])
	check_eq(stack.get_shown_rows().size(), 0, "every row is hidden")
	check_eq(_config.problems(), PackedStringArray(), "the HUD data has no problem")


func test_each_callout_shows_the_flow_of_its_own_grant_in_a_tick_of_several_grants() -> void:
	# Each case is one tick of racer 0 of race 3 as the race publishes it (RaceEvents.ORDER): the
	# `flow_granted` events in the order of payment, whose keys the ledger of the state holds in
	# that order, then the `perfect_action` events (those of the launch and the rails before those
	# of the validator), then `powerstep_qualified` and `powerstep_cashout`. Grants: [FLOW, tag,
	# opportunity id, action code]; events: [type, tag, magnitude]; then the callouts expected,
	# oldest first (task 03-traversal-feedback-fix1-1, ISSUE-1 of REV-03-traversal-feedback).
	var dodge: int = HudCalloutModel.action_code_of(HudCalloutModel.Kind.PERFECT_DODGE)
	var step: int = HudCalloutModel.action_code_of(HudCalloutModel.Kind.GOLD_STEP)
	var rail: int = HudCalloutModel.action_code_of(HudCalloutModel.Kind.GRIND)
	var transition: int = HudCalloutModel.action_code_of(HudCalloutModel.Kind.ROUTE_TRANSITION)
	var draft: int = SlipstreamJudge.ACTION_CODE
	var cashout: int = SkillOpportunity.CASHOUT_ACTION_CODE
	var cases: Array[Array] = [
		# (a) A rail transfer: the grind of the rail left and the transfer, two groups.
		["grind and transfer", [[10, &"paid", 31, rail], [20, &"paid", TRANSFER_ID, transition]],
				[[RaceEvents.PERFECT_ACTION, &"rail_grind", 31.0],
				[RaceEvents.PERFECT_ACTION, &"route_transition", float(TRANSFER_ID)]],
				["GRIND +10 FLOW", "RAIL TRANSFER +20 FLOW"]],
		# (b) A draft point paid in the tick of a perfect dodge is never added to it.
		["draft point", [[15, &"paid", 41, dodge], [1, &"paid", 7, draft]],
				[[RaceEvents.PERFECT_ACTION, &"perfect_dodge", 41.0]], ["PERFECT DODGE +15 FLOW"]],
		# (c) A Gold Step that shares the reward group of its perfect dodge is paid 0.
		["shared gold step", [[15, &"paid", 42, dodge], [0, &"shared", 42, step]],
				[[RaceEvents.PERFECT_ACTION, &"perfect_dodge", 42.0],
				[RaceEvents.POWERSTEP_QUALIFIED, &"gold_step", 3.0]],
				["PERFECT DODGE +15 FLOW", "GOLD STEP"]],
		# (d) The validator pays a perfect dodge before the grind of the tick, but its event comes
		# after the events of the rails: a callout takes its own grant, not the first one.
		["dodge and grind", [[15, &"paid", 43, dodge], [10, &"paid", 32, rail]],
				[[RaceEvents.PERFECT_ACTION, &"rail_grind", 32.0],
				[RaceEvents.PERFECT_ACTION, &"perfect_dodge", 43.0]],
				["GRIND +10 FLOW", "PERFECT DODGE +15 FLOW"]],
		# (e) A flow_only cashout, paid before the movement, is never added to a callout.
		["cashout", [[30, &"paid", 44, cashout], [20, &"paid", 7, transition]],
				[[RaceEvents.PERFECT_ACTION, &"route_transition", 7.0],
				[RaceEvents.POWERSTEP_CASHOUT, &"flow_only", 3.0]], ["ROUTE TRANSITION +20 FLOW"]],
		# (f) Two qualified transitions in one tick: GOLD STEP takes the second Powerstep grant.
		["two transitions", [[20, &"paid", 45, step], [30, &"paid", 46, step]],
				[[RaceEvents.POWERSTEP_QUALIFIED, &"hyperstep", 2.0],
				[RaceEvents.POWERSTEP_QUALIFIED, &"gold_step", 3.0]], ["GOLD STEP +30 FLOW"]],
	]
	var model: HudCalloutModel = HudCalloutModel.new()
	model.configure(_config.callout_seconds, 3)
	model.set_transfer_ids(PackedInt32Array([TRANSFER_ID]))
	model.begin_race(0, 3)
	var state: RaceState = ledger_state(3, 0)
	var tick: int = 10
	for case: Array in cases:
		for grant: Array in case[1]:
			_observe(model, RaceEvents.FLOW_GRANTED, 0, 3, tick, grant[1], float(grant[0]))
			state.racers[0].flow.ledger_keys.append(grant_key(3, 0, grant[2], grant[3]))
		for event: Array in case[2]:
			_observe(model, event[0], 0, 3, tick, event[1], event[2])
		# A state of the tick of the events (not after it) shows nothing yet.
		state.tick = tick
		model.update(state)
		check_eq(model.get_waiting_count(), case[3].size(), "waiting, %s" % case[0])
		state.tick = tick + 1
		model.update(state)
		check_eq(_newest_texts(model, case[3].size()), case[3], "the callouts of %s" % case[0])
		check_eq(model.get_waiting_count(), 0, "none waits after the state, %s" % case[0])
		tick += 10
	# A ledger that does not hold the key of a published grant (a grant never published, a
	# restored state): no amount is shown that the state cannot prove; the next tick is paired again.
	_observe(model, RaceEvents.FLOW_GRANTED, 0, 3, tick, &"paid", 15.0)
	_observe(model, RaceEvents.PERFECT_ACTION, 0, 3, tick, &"perfect_dodge", 47.0)
	state.tick = tick + 1
	model.update(state)
	check_eq(_newest_texts(model, 1), ["PERFECT DODGE"], "a key missing from the ledger")
	tick += 10
	_observe(model, RaceEvents.FLOW_GRANTED, 0, 3, tick, &"paid", 15.0)
	state.racers[0].flow.ledger_keys.append(grant_key(3, 0, 48, dodge))
	_observe(model, RaceEvents.PERFECT_ACTION, 0, 3, tick, &"perfect_dodge", 48.0)
	state.tick = tick + 1
	model.update(state)
	check_eq(_newest_texts(model, 1), ["PERFECT DODGE +15 FLOW"], "paired again after it")


func test_in_a_scripted_race_callouts_come_only_in_the_ticks_of_confirmed_events() -> void:
	# The skilled script earns perfect actions. A grant submitted twice in one tick through the
	# test entry point adds a refusal (`duplicate`) that publishes no event.
	var skilled: Array[int] = _play_script(SKILLED_SCRIPT_PATH)
	check(skilled[0] >= 3, "confirmed callout events of the skilled script: %d" % skilled[0])
	check(skilled[1] >= 1, "refusals without a confirmed event: %d of %d" % [skilled[1],
			skilled[2]])


## Plays the first 1500 ticks of a recorded script on the greybox course and checks that a
## callout came in exactly the ticks of the confirmed callout events, and never in the tick of a
## refusal alone. Returns the ticks with confirmed events, the refusals alone and all refusals.
func _play_script(path: String) -> Array[int]:
	var simulation_config: SimulationConfig = Kit.load_simulation(60)
	var race_setup: RaceSetup = Kit.make_setup(60, PackedInt32Array([0]))
	race_setup.flow = FlowKit.config()
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var recording: RaceInputScript = load(path) as RaceInputScript
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, simulation_config,
			simulation.get_start_tick())
	var bus: RaceEventBus = RaceEventBus.new()
	var model: HudCalloutModel = HudCalloutModel.new()
	model.configure(_config.callout_seconds, 3)
	model.begin_race(0, race_setup.race_id)
	bus.event_confirmed.connect(model.observe_event)
	var event_ticks: Dictionary[int, int] = {}
	# The callout events of racer 0 in their order: the tick, the kind and the id, for GOLD STEP the
	# number of its `powerstep_qualified` in its tick.
	var callout_events: Array[Array] = []
	var steps: Dictionary[int, int] = {}
	bus.event_confirmed.connect(func(event: RaceEvent) -> void:
		if event.actor_slot != 0:
			return
		var number: int = roundi(event.magnitude)
		if event.type == RaceEvents.POWERSTEP_QUALIFIED:
			number = steps.get(event.tick, 0)
			steps[event.tick] = number + 1
		var kind: int = HudCalloutModel.kind_of(event)
		if kind >= 0:
			event_ticks[event.tick] = event_ticks.get(event.tick, 0) + 1
			callout_events.append([event.tick, kind, number]))
	var callout_ticks: Dictionary[int, int] = {}
	var shown: Array[Array] = []
	var last_serial: int = 0
	var inputs: Array[InputFrame] = []
	var state: RaceState = RaceState.new()
	while simulation.get_tick() < simulation.get_start_tick() + 1500:
		var tick: int = simulation.get_tick()
		if tick == simulation.get_start_tick() + DUPLICATE_TICK:
			for index: int in 2:
				simulation.submit_skill_event(0, FlowKit.hazard(0, DUPLICATE_OPPORTUNITY, 15))
		player.write_frame(tick, inputs)
		bus.publish_all(simulation.step(inputs))
		# As the race screen: the state after the tick, copied only when a callout waits for it.
		if model.get_waiting_count() > 0:
			simulation.copy_state_to(state)
			model.update(state)
		if model.get_count() > 0 and model.get_serial(0) != last_serial:
			var added: int = model.get_serial(0) - last_serial
			callout_ticks[tick] = added
			for index: int in range(mini(added, model.get_count()) - 1, -1, -1):
				shown.append([tick, model.get_kind(index), model.get_amount(index)])
			last_serial = model.get_serial(0)
	var refused: int = 0
	var refused_alone: int = 0
	# The FLOW of each accepted grant by its key, and the Powerstep grants of each tick in order.
	var paid: Dictionary[int, int] = {}
	var steps_paid: Dictionary[int, Array] = {}
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.slot == 0 and entry.outcome == SkillLog.OUTCOME_GRANTED:
			paid[entry.key] = entry.flow_change
			if SkillActionId.from_key(entry.key).action == SkillOpportunity.POWERSTEP_ACTION_CODE:
				if not steps_paid.has(entry.tick):
					steps_paid[entry.tick] = []
				steps_paid[entry.tick].append(entry.flow_change)
		if entry.slot == 0 and entry.outcome == SkillLog.OUTCOME_REFUSED:
			refused += 1
			refused_alone += 0 if event_ticks.has(entry.tick) else 1
			check(event_ticks.has(entry.tick) or not callout_ticks.has(entry.tick),
					"no callout for the refusal %s at tick %d, %s" % [entry.reason, entry.tick,
					path])
	check_eq(callout_ticks, event_ticks, "a callout in exactly the ticks of confirmed events, %s"
			% path)
	# Each callout shows the FLOW of its own grant, as the economy recorded it.
	check_eq(shown.size(), callout_events.size(), "a callout for each callout event, %s" % path)
	var wrong: PackedStringArray = PackedStringArray()
	for index: int in mini(shown.size(), callout_events.size()):
		var event: Array = callout_events[index]
		var expected: int = -1
		if event[1] == HudCalloutModel.Kind.GOLD_STEP:
			var of_tick: Array = steps_paid.get(event[0], [])
			expected = of_tick[event[2]] if event[2] < of_tick.size() else -1
		else:
			expected = paid.get(grant_key(race_setup.race_id, 0, event[2],
					HudCalloutModel.action_code_of(event[1])), -1)
		if shown[index] != [event[0], event[1], expected] and wrong.size() < 6:
			wrong.append("%s at tick %d shows %d, its grant paid %d" % [HudCalloutModel.text_of(
					event[1]), event[0], shown[index][2], expected])
	check_eq(wrong, PackedStringArray(), "callouts whose FLOW is not that of their grant, %s"
			% path)
	return [event_ticks.size(), refused_alone, refused]


## One tick of the update test: the grant, the press and the callout that the script gives it.
func _step_script(simulation: RaceSimulation, bus: RaceEventBus, script_tick: int) -> void:
	var grant: Array = GRANT_TICKS.get(script_tick, [])
	if not grant.is_empty():
		simulation.submit_skill_event(0, FlowKit.hazard(0, grant[1], grant[0]))
	var pressed: int = InputFrame.BOOST if PRESS_TICKS.has(script_tick) else 0
	var events: Array[RaceEvent] = FlowKit.step_pressed(simulation, 0, pressed)
	bus.publish_all(events)
	if not grant.is_empty() and grant[2] != &"":
		var type: StringName = (RaceEvents.POWERSTEP_QUALIFIED if grant[2] == &"gold_step"
				else RaceEvents.PERFECT_ACTION)
		_publish(bus, type, 0, Kit.RACE_ID, simulation.get_tick() - 1, grant[2], grant[1])


## The values that each key shows, from the state and the confirmed grants.
func _sources(state: RaceState, granted: bool) -> Dictionary:
	var flow: FlowComponent = state.racers[0].flow
	var shown: bool = granted or flow.meter > 0 or flow.combo_count > 0 or flow.boost.is_active()
	var lit: int = FlowViewModel.lit_of(flow.meter, 100, 10) if shown else 0
	var full: bool = shown and flow.meter >= 100
	var serials: Array[int] = []
	var model: HudCalloutModel = _hud.get_callout_model()
	for index: int in model.get_count():
		serials.append(model.get_serial(index))
	return {
		"value": [shown, flow.meter], "segments": [lit, full],
		"status": FlowViewModel.status_of(flow.meter, flow.boost.kind, 40, 100),
		"gold": full or flow.boost.kind == BoostState.Kind.OVERDRIVE, "combo": flow.combo_count,
		"tier": "" if flow.combo_count == 0 else "×%d" % FlowKit.TIERS[mini(flow.combo_count, 14)],
		"callout": serials,
	}


## Every shown callout stays inside the margin, outside the centre corridor and clear of the
## corner panels, at each window size.
func _check_layout() -> void:
	for window: Vector2i in WINDOW_SIZES:
		var canvas: Vector2 = RaceHudSuite.canvas_size_for(window)
		_holder.size = canvas
		await wait_frames(2)
		var note: String = "window %dx%d, canvas %dx%d" % [window.x, window.y, canvas.x, canvas.y]
		var margin: float = float(UiTheme.measure(&"margin"))
		var safe: Rect2 = Rect2(Vector2(margin, margin), canvas - 2.0 * Vector2(margin, margin))
		var centre: Rect2 = Rect2(CENTRE.position * canvas, CENTRE.size * canvas)
		var rows: Array[HudCalloutRow] = _hud.get_callouts().get_shown_rows()
		check_eq(rows.size(), 3, "rows shown, %s" % note)
		for row: HudCalloutRow in rows:
			var rect: Rect2 = row.get_global_rect()
			var reach: float = UiTheme.overhang(row.get_theme_stylebox(&"panel"), rect.size.y)
			var drawn: Rect2 = rect.grow_individual(reach, 0.0, reach, 0.0)
			check(not drawn.intersects(centre), "%s stays out of the centre, %s: %s"
					% [row.get_label_text(), note, drawn])
			check(safe.encloses(drawn), "%s inside the margin, %s: %s" % [row.get_label_text(),
					note, drawn])
			for panel: Control in [_hud.get_flow_panel(), _hud.get_rank_panel()]:
				check(not drawn.intersects(panel.get_global_rect()), "%s clear of %s, %s"
						% [row.get_label_text(), panel.name, note])
			var shape: Rect2 = row.get_shape().get_global_rect()
			check(rect.encloses(shape), "the shape of %s inside its row, %s" % [
					row.get_label_text(), note])


## What a shape style draws, without its colours.
static func _shape_of(box: StyleBoxFlat) -> String:
	if box == null:
		return "none"
	return "skew %.2f/%.2f radius %d margins %.0f/%.0f borders %d/%d/%d/%d centre %s" % [
			box.skew.x, box.skew.y, box.corner_radius_top_left, box.expand_margin_left,
			box.expand_margin_top, box.border_width_left, box.border_width_top,
			box.border_width_right, box.border_width_bottom, box.draw_center]


## A state copy of race `race_id` with one racer in `slot` and an empty ledger: the fixture of the
## callout tests, whose ledger takes the key of each grant that they publish, in its order.
static func ledger_state(race_id: int, slot: int) -> RaceState:
	var state: RaceState = RaceState.new()
	state.race_id = race_id
	var racer: RacerState = RacerState.new()
	racer.slot = slot
	state.racers.append(racer)
	return state


## The reward key of a grant (`SkillActionId`).
static func grant_key(race_id: int, slot: int, opportunity: int, action: int) -> int:
	return SkillActionId.create(race_id, slot, opportunity, action).key()


## The texts of the newest `count` callouts of a model, oldest first: "GRIND +10 FLOW".
static func _newest_texts(model: HudCalloutModel, count: int) -> Array[String]:
	var texts: Array[String] = []
	for index: int in range(mini(count, model.get_count()) - 1, -1, -1):
		texts.append(("%s %s" % [HudCalloutModel.text_of(model.get_kind(index)),
				HudCalloutModel.amount_text_of(model.get_amount(index))]).strip_edges())
	return texts


## Hands a confirmed event straight to a model.
static func _observe(model: HudCalloutModel, type: StringName, slot: int, race_id: int,
		tick: int, tag: StringName, magnitude: float) -> void:
	var event: RaceEvent = RaceEvent.new()
	event.type = type
	event.actor_slot = slot
	event.race_id = race_id
	event.tick = tick
	event.magnitude = magnitude
	event.context_tags.append(tag)
	model.observe_event(event)


func _publish(bus: RaceEventBus, type: StringName, slot: int, race_id: int, tick: int,
		tag: StringName, magnitude: float) -> void:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = bus.last_event_id() + 1
	event.type = type
	event.actor_slot = slot
	event.race_id = race_id
	event.tick = tick
	event.magnitude = magnitude
	event.context_tags.append(tag)
	bus.publish(event)


func _all_nodes(root: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child: Node in root.get_children(true):
		found.append(child)
		found.append_array(_all_nodes(child))
	return found


func _instance_ids(root: Node) -> Array[int]:
	var ids: Array[int] = [root.get_instance_id()]
	for node: Node in _all_nodes(root):
		ids.append(node.get_instance_id())
	return ids
