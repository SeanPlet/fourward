extends "res://tests/harness/suite.gd"
## The traversal feedback of the live HUD (task 03-traversal-feedback; docs/TECHNICAL_PLAN.md
## TD-064; 08 section 5; 01 "Slipstream / overtaking"). The draft indicator shows exactly while a
## draft of the local racer accrues FLOW (from its confirmed `draft_started` to its `draft_ended`:
## the rival out of the range, or the encounter at its cap), is off with reduced effects, ignores
## other racers and other races, is assigned only when it changes, and stays inside the margin,
## outside the centre corridor and clear of the panels and the callouts at 1920x1080, 1280x720 and
## 2560x1080. On the Phase 03 course the progress of the HUD is the shared mapped progress: equal on
## both sides of every connector, and in real ticks through every merge and drop it follows the
## position of the racer, never falls and never rises by more than the way of the tick (08 section
## 5: "real route progress"). The whole technical race is checked in
## tests/racers/test_traversal_effects.gd (long run).

const DraftKit := preload("res://tests/flow/draft_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const RaceHudSuite := preload("res://tests/ui/test_race_hud.gd")

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const WINDOW_SIZES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720),
		Vector2i(2560, 1080)]
## The centre corridor that no HUD feedback may cover (task acceptance; MASTER section 10).
const CENTRE: Rect2 = Rect2(0.25, 0.20, 0.5, 0.6)
const RATE: int = 60
## 01 "Slipstream / overtaking" at 60 Hz, written out: the ticks of the 0.5 s before a draft
## earns, and the most FLOW of one encounter.
const DELAY_TICKS: int = 30
const ENCOUNTER_CAP: int = 12
const GAP_IN: float = 5.0
const GAP_OUT: float = 20.0
## The draft test: the gap of the rival in each leg and the ticks run with it. The first leg
## drafts, the second leaves the range (the encounter stays open), the third drafts again up to
## the cap of the encounter.
const LEGS: Array[Array] = [[GAP_IN, 120], [GAP_OUT, 40], [GAP_IN, 300]]
## Ticks of the first leg from which reduced effects are on, and from which they are off again.
const REDUCED_ON_TICK: int = 80
const REDUCED_OFF_TICK: int = 100
const SPEED: float = 12.0
## Metres before the end of a branch where the merge test puts the racer: inside the clearance
## of the connector (`RouteGraph.CONNECTOR_CLEARANCE_M`), so no hazard and no gate is met.
const BEFORE_END_M: float = 0.5
## Ticks run after the route changed, and the most ticks before it must have changed.
const AFTER_CHANGE_TICKS: int = 4
const CHANGE_LIMIT_TICKS: int = 120
const TOLERANCE_M: float = 0.000001

var _holder: Control = null
var _hud: RaceHud = null


func tear_down() -> void:
	if _holder != null:
		_holder.free()
		_holder = null
		_hud = null


func test_the_draft_indicator_shows_only_while_a_draft_of_the_local_racer_accrues() -> void:
	_make_hud()
	var simulation: RaceSimulation = DraftKit.pair(RATE, GAP_IN)
	if not check_not_null(simulation, "the race of the pair"):
		return
	var race_id: int = Kit.read_state(simulation).race_id
	var bus: RaceEventBus = RaceEventBus.new()
	_hud.begin_race(bus, 0, race_id)
	var indicator: HudDraftIndicator = _hud.get_draft_indicator()
	check(not indicator.is_shown() and not indicator.is_drafting(), "hidden at the start")
	var state: RaceState = RaceState.new()
	var no_inputs: Array[InputFrame] = []
	var wrong: PackedStringArray = PackedStringArray()
	var seen: Dictionary[String, int] = {"shown": 0, "reduced": 0, "capped": 0, "out": 0}
	var changes: int = 0
	var was_shown: bool = false
	var tick: int = 0
	for leg: int in LEGS.size():
		if leg > 0:
			check_eq(DraftKit.set_gap(simulation, LEGS[leg][0]), OK, "the gap of leg %d" % leg)
		for step: int in int(LEGS[leg][1]):
			tick += 1
			var reduced: bool = tick >= REDUCED_ON_TICK and tick < REDUCED_OFF_TICK
			if tick == REDUCED_ON_TICK or tick == REDUCED_OFF_TICK:
				_hud.set_reduced_effects(reduced)
			bus.publish_all(simulation.step(no_inputs))
			simulation.copy_state_to(state)
			var draft: DraftState = state.racer_of_slot(0).draft
			var accrues: bool = (draft.draft_ticks >= DELAY_TICKS
					and draft.encounter_flow < ENCOUNTER_CAP)
			var expected: bool = accrues and not reduced
			if ((indicator.is_drafting() != accrues or indicator.is_shown() != expected)
					and wrong.size() < 8):
				wrong.append("tick %d: drafting %s shown %s, expected %s and %s (draft ticks %d,"
						% [tick, indicator.is_drafting(), indicator.is_shown(), accrues, expected,
						draft.draft_ticks] + " encounter %d)" % draft.encounter_flow)
			seen["shown"] += 1 if expected else 0
			seen["reduced"] += 1 if accrues and reduced else 0
			seen["capped"] += 1 if draft.draft_ticks >= DELAY_TICKS and not accrues else 0
			seen["out"] += 1 if leg == 1 and draft.draft_ticks == 0 else 0
			if indicator.is_shown() != was_shown:
				changes += 1
				was_shown = indicator.is_shown()
	check_eq(wrong, PackedStringArray(), "ticks in which the indicator was wrong")
	for key: String in seen:
		check(seen[key] > 0, "ticks %s: %d" % [key, seen[key]])
	check(changes >= 5, "the indicator went on and off %d times" % changes)
	check_eq(_hud.get_assignments().get(&"draft", 0), changes,
			"its visibility is assigned only when it changes")
	check(not indicator.is_shown(), "hidden at the cap of the encounter")
	# Another racer, another race: ignored. The local racer: shown; its end: hidden.
	_publish(bus, RaceEvents.DRAFT_STARTED, 1, race_id, tick + 1)
	_publish(bus, RaceEvents.DRAFT_STARTED, 0, race_id + 1, tick + 1)
	check(not indicator.is_shown() and not indicator.is_drafting(),
			"a draft of another racer or of another race shows nothing")
	_publish(bus, RaceEvents.DRAFT_STARTED, 0, race_id, tick + 2)
	check(indicator.is_shown(), "a draft of the local racer shows it")
	check_eq(indicator.get_label().text, "DRAFT", "its label")
	# Beside the rail callouts, which stand above the FLOW panel.
	_hud.get_callout_model().set_transfer_ids(PackedInt32Array([9]))
	_publish(bus, RaceEvents.PERFECT_ACTION, 0, race_id, tick + 3, &"rail_grind", 7.0)
	_publish(bus, RaceEvents.PERFECT_ACTION, 0, race_id, tick + 4, &"route_transition", 9.0)
	_publish(bus, RaceEvents.PERFECT_ACTION, 0, race_id, tick + 5, &"route_transition", 7.0)
	# The callouts appear with the state after their ticks (`HudCalloutModel.update`); they were
	# paid by no grant of this race, so they show their labels alone.
	var covering: RaceState = RaceState.new()
	covering.race_id = race_id
	covering.tick = maxi(state.tick, tick + 6)
	_hud.get_callout_model().update(covering)
	await _check_layout()
	_hud.set_reduced_effects(true)
	check(not indicator.is_shown() and indicator.is_drafting(), "reduced effects hide it")
	_hud.set_reduced_effects(false)
	check(indicator.is_shown(), "shown again without reduced effects")
	_publish(bus, RaceEvents.DRAFT_ENDED, 0, race_id, tick + 6)
	check(not indicator.is_shown() and not indicator.is_drafting(), "its end hides it")
	_publish(bus, RaceEvents.DRAFT_STARTED, 0, race_id, tick + 7)
	_hud.begin_race(bus, 0, race_id)
	check(not indicator.is_shown(), "a new race starts hidden")


func test_the_mapped_progress_is_equal_on_both_sides_of_every_connector_of_the_phase03_course(
		) -> void:
	var course: RaceCourse = RouteKit.course()
	var tracker: RaceProgressTracker = RaceProgressTracker.new(course)
	var kinds: Dictionary[int, int] = {}
	for connector: RouteConnector in course.connectors:
		var before: float = tracker.mapped_progress(connector.from_route, connector.from_s)
		var after: float = tracker.mapped_progress(connector.to_route, connector.to_s)
		check(absf(after - before) <= TOLERANCE_M, ("the mapped progress at the connector from"
				+ " route %d at %.3f m to route %d at %.3f m: %.6f m and %.6f m") % [
				connector.from_route, connector.from_s, connector.to_route, connector.to_s,
				before, after])
		check(absf(HudFormat.mapped_share(course, after) - HudFormat.mapped_share(course, before))
				<= TOLERANCE_M / course.finish_s, "the shown share there, route %d to %d"
				% [connector.from_route, connector.to_route])
		kinds[connector.kind] = kinds.get(connector.kind, 0) + 1
	for kind: int in [RouteConnector.Kind.FORK, RouteConnector.Kind.MERGE]:
		check(kinds.get(kind, 0) > 0, "connectors of kind %d: %d" % [kind, kinds.get(kind, 0)])
	print("TRAVERSAL_HUD_CONNECTORS kinds=%s" % str(kinds))


func test_the_hud_progress_never_jumps_through_a_merge_or_a_drop_of_the_phase03_course() -> void:
	var course: RaceCourse = RouteKit.course()
	var tracker: RaceProgressTracker = RaceProgressTracker.new(course)
	var slope: float = steepest_slope(tracker.get_graph(), course)
	check(slope >= 1.0 and slope < 4.0, "the steepest mapped progress per metre: %.4f" % slope)
	var joins: int = 0
	for connector: RouteConnector in course.connectors:
		if connector.kind == RouteConnector.Kind.FORK:
			continue
		joins += 1
		_run_through(course, tracker, connector, slope)
	check(joins >= 2, "merges and drops run through: %d" % joins)
	print("TRAVERSAL_HUD_MERGES joins=%d steepest_slope=%.4f" % [joins, slope])


## Plays a racer from `BEFORE_END_M` before the end of the branch of `connector` on to the route
## that it joins, with a HUD view model, and checks the shown progress in every tick.
func _run_through(course: RaceCourse, tracker: RaceProgressTracker, connector: RouteConnector,
		slope: float) -> void:
	var note: String = "the connector of kind %d from route %d to route %d" % [connector.kind,
			connector.from_route, connector.to_route]
	var simulation: RaceSimulation = Kit.make_race(RouteKit.make_setup(RATE,
			PackedInt32Array([0]), SPEED))
	if not check_not_null(simulation, "the race, %s" % note):
		return
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	var state: RaceState = Kit.read_state(simulation)
	var racer: RacerState = state.racers[0]
	var route: int = connector.from_route
	var lane: int = connector.from_lanes[0] if not connector.from_lanes.is_empty() else 0
	var s0: float = connector.from_s - BEFORE_END_M
	racer.motion.reset_to_lane(lane, course.lane_center_on(route, lane))
	racer.motion.route_id = route
	racer.motion.s = s0
	racer.motion.forward_speed = SPEED
	racer.grind.clear()
	racer.launch.clear()
	var stage: int = tracker.get_graph().stage_at(route, s0)
	racer.stage_index = stage
	racer.checkpoints_passed = stage
	racer.stage_entry_tick = state.tick - 1
	racer.mapped_progress = tracker.mapped_progress(route, s0)
	if not check_eq(Kit.write_state(simulation, state), OK, "placed on the branch, %s" % note):
		return
	var model: HudViewModel = HudViewModel.new()
	model.configure(course, Kit.load_simulation(RATE), HudConfig.load_default())
	model.begin_race(0, state.race_id)
	model.update(state)
	var shown: float = model.get_progress()
	var before: MotionState = racer.motion
	var no_inputs: Array[InputFrame] = []
	var wrong: PackedStringArray = PackedStringArray()
	var left: int = -1
	var ticks: int = 0
	while ticks < CHANGE_LIMIT_TICKS and left != 0:
		ticks += 1
		simulation.step(no_inputs)
		var now: RaceState = Kit.read_state(simulation)
		var after: MotionState = now.racers[0].motion
		model.update(now)
		var share: float = model.get_progress()
		var way: float = RouteKit.way_of(course, before, after)
		var rise_m: float = (share - shown) * course.finish_s
		var position: float = HudFormat.mapped_share(course,
				tracker.mapped_progress(after.route_id, after.s))
		if ((rise_m < -TOLERANCE_M or rise_m > slope * maxf(way, 0.0) + TOLERANCE_M
				or absf(share - position) > TOLERANCE_M / course.finish_s) and wrong.size() < 6):
			wrong.append("tick %d: route %d at %.4f m, shown %.7f (rise %.5f m, way %.5f m),"
					% [ticks, after.route_id, after.s, share, rise_m, way]
					+ " of the position %.7f" % position)
		if left < 0 and after.route_id == connector.to_route:
			left = AFTER_CHANGE_TICKS
		elif left > 0:
			left -= 1
		shown = share
		before = after
	check(left == 0, "the racer reached route %d within %d ticks, %s" % [connector.to_route,
			CHANGE_LIMIT_TICKS, note])
	check_eq(wrong, PackedStringArray(), "ticks in which the shown progress jumped, %s" % note)


## The steepest rise of the mapped progress per metre of any route of the course (1 on route 0).
## Shared with tests/racers/test_traversal_effects.gd.
static func steepest_slope(graph: RouteGraph, course: RaceCourse) -> float:
	var steepest: float = 1.0
	for route: int in range(1, course.routes.size() + 1):
		var knots_s: PackedFloat64Array = graph.progress_knots_s(route)
		var knots_p: PackedFloat64Array = graph.progress_knots_p(route)
		for index: int in range(1, knots_s.size()):
			steepest = maxf(steepest, (knots_p[index] - knots_p[index - 1])
					/ (knots_s[index] - knots_s[index - 1]))
	return steepest


func _make_hud() -> void:
	_holder = Control.new()
	_holder.name = "TraversalHudHolder"
	_holder.size = Vector2(1920.0, 1080.0)
	scene_tree().root.add_child(_holder)
	_hud = (load(RaceHud.SCENE_PATH) as PackedScene).instantiate() as RaceHud
	_holder.add_child(_hud)
	_hud.configure(load(COURSE_PATH) as RaceCourse, Kit.load_simulation(RATE),
			HudConfig.load_default(), load(HudRoster.PLACEHOLDER_PATH) as HudRoster,
			FlowKit.config())


## The shown draft indicator stays inside the margin, outside the centre corridor and clear of the
## panels and of the shown callouts, with its mark inside it, at each window size.
func _check_layout() -> void:
	var indicator: HudDraftIndicator = _hud.get_draft_indicator()
	for window: Vector2i in WINDOW_SIZES:
		var canvas: Vector2 = RaceHudSuite.canvas_size_for(window)
		_holder.size = canvas
		await wait_frames(2)
		var note: String = "window %dx%d, canvas %dx%d" % [window.x, window.y, canvas.x, canvas.y]
		var margin: float = float(UiTheme.measure(&"margin"))
		var safe: Rect2 = Rect2(Vector2(margin, margin), canvas - 2.0 * Vector2(margin, margin))
		var centre: Rect2 = Rect2(CENTRE.position * canvas, CENTRE.size * canvas)
		var drawn: Rect2 = _drawn_rect(indicator)
		check(indicator.is_visible_in_tree() and drawn.size.x > 0.0 and drawn.size.y > 0.0,
				"the indicator is drawn, %s: %s" % [note, drawn])
		check(not drawn.intersects(centre), "it stays out of the centre, %s: %s" % [note, drawn])
		check(safe.encloses(drawn), "it stays inside the margin, %s: %s" % [note, drawn])
		for panel: Control in [_hud.get_flow_panel(), _hud.get_speed_panel(),
				_hud.get_rank_panel(), _hud.get_race_panel()]:
			check(not drawn.intersects(panel.get_global_rect()), "it is clear of %s, %s"
					% [panel.name, note])
		var rows: Array[HudCalloutRow] = _hud.get_callouts().get_shown_rows()
		check_eq(rows.size(), 3, "callouts shown, %s" % note)
		for row: HudCalloutRow in rows:
			check(not drawn.intersects(_drawn_rect(row)), "it is clear of the callout %s, %s"
					% [row.get_label_text(), note])
		check(indicator.get_global_rect().encloses(indicator.get_mark().get_global_rect()),
				"its mark inside it, %s" % note)


## The rect of a panel with the reach of the slant of its style.
static func _drawn_rect(panel: Control) -> Rect2:
	var rect: Rect2 = panel.get_global_rect()
	var reach: float = UiTheme.overhang(panel.get_theme_stylebox(&"panel"), rect.size.y)
	return rect.grow_individual(reach, 0.0, reach, 0.0)


func _publish(bus: RaceEventBus, type: StringName, slot: int, race_id: int, tick: int,
		tag: StringName = &"started", magnitude: float = 0.0) -> void:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = bus.last_event_id() + 1
	event.type = type
	event.actor_slot = slot
	event.race_id = race_id
	event.tick = tick
	event.magnitude = magnitude
	event.context_tags.append(tag)
	bus.publish(event)
