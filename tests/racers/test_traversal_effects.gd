extends "res://tests/harness/suite.gd"
## The rail feedback of the racers (task 03-traversal-feedback; docs/TECHNICAL_PLAN.md TD-064; 01
## "Rail grinding and parkour": "visual lean and sparks"). The lean of the placeholder racer
## (`RacerLean`) stays at or below its cap of 16 degrees, eases towards its target without passing
## it, leans to the side of the rail, into the move of a rail transfer, and stands upright again
## after the rail; a replay starts it upright. The grind sparks are born only while the racer
## grinds, stay at or below their cap (with reduced effects the reduced cap) and die after their
## life. The long run plays the scripted technical race of the Phase 03 course (route_technical at
## 60 Hz) with the effects, the lean and the HUD models: in every frame the lean and the grind
## sparks stay at or below their caps, the racer grinds and leans, the callouts GRIND, RAIL
## TRANSFER and ROUTE TRANSITION come with their confirmed events, each showing the FLOW of its own
## grant (the rail transfer of the race: GRIND +10 and RAIL TRANSFER +20 in one tick; task
## 03-traversal-feedback-fix1-1), and the progress of the HUD never jumps at a route change.

const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const EffectsSuite := preload("res://tests/racers/test_racer_effects.gd")
const HudSuite := preload("res://tests/ui/test_traversal_hud.gd")

const LONG_TESTS: PackedStringArray = [
	"test_over_the_technical_race_the_lean_and_the_grind_sparks_stay_at_or_below_their_caps",
]
const RATE: int = 60
const SECONDS_PER_FRAME: float = 1.0 / 60.0
const SPEED: float = 12.0
const SEED: int = 20270102
const ACCENT: Color = Color(0.9, 0.2, 0.3)
const GRIND_COLOR: Color = Color(1.0, 0.4, 0.7)
## The cap of the lean of 01 as the task fixes it (16 degrees), written out in radians.
const CAP_RAD: float = 16.0 * PI / 180.0
const EPSILON: float = 0.000000001
## The synthetic rail run: per leg the frames, the mode, the rail, the transfer and the lateral
## metres per frame.
const LEGS: Array[Array] = [
	[30, MotionState.Mode.GROUNDED, GrindState.NONE, GrindState.NONE, 0.0],
	[90, MotionState.Mode.GRINDING, 2, GrindState.NONE, 0.0],
	[30, MotionState.Mode.GRINDING, 2, 9, 0.05],
	[60, MotionState.Mode.GRINDING, 3, GrindState.NONE, 0.0],
	[30, MotionState.Mode.GRINDING, 3, 10, -0.05],
	[60, MotionState.Mode.GROUNDED, GrindState.NONE, GrindState.NONE, 0.0],
]
## Frames after the start of a leg from which its roll must be settled on its side (0.4 s, more
## than three time constants of the easing).
const SETTLE_FRAMES: int = 24
const TOLERANCE_M: float = 0.000001


func test_the_lean_eases_to_its_target_within_its_cap_and_stands_up_after_the_rail() -> void:
	var lean: RacerLean = RacerLean.new()
	var previous: MotionState = MotionState.new()
	var current: MotionState = MotionState.new()
	var grind: GrindState = GrindState.new()
	var seconds: float = 0.0
	var wrong: PackedStringArray = PackedStringArray()
	var most: float = 0.0
	var ends: PackedFloat64Array = PackedFloat64Array()
	for leg: Array in LEGS:
		for frame: int in int(leg[0]):
			previous.copy_from(current)
			seconds += SECONDS_PER_FRAME
			current.mode = int(leg[1]) as MotionState.Mode
			current.s += SPEED * SECONDS_PER_FRAME
			current.lateral += float(leg[4])
			grind.rail_id = leg[2]
			grind.transfer_id = leg[3]
			var before: float = lean.get_roll()
			var roll: float = lean.update(seconds, previous, current, grind)
			var target: float = RacerLean.target_of(previous, current, grind)
			most = maxf(most, absf(roll))
			var low: float = minf(before, target) - EPSILON
			var high: float = maxf(before, target) + EPSILON
			if (absf(roll) > CAP_RAD + EPSILON or roll < low or roll > high) and wrong.size() < 8:
				wrong.append("leg %s frame %d: roll %.4f from %.4f to the target %.4f" % [
						str(leg), frame, roll, before, target])
			if frame >= SETTLE_FRAMES and wrong.size() < 8 and not _settled(leg, roll):
				wrong.append("leg %s frame %d: roll %.2f degrees is not on its side" % [str(leg),
						frame, rad_to_deg(roll)])
		ends.append(lean.get_roll())
	check_eq(wrong, PackedStringArray(), "frames of a wrong lean")
	check(most <= CAP_RAD + EPSILON and most > deg_to_rad(14.0),
			"the largest roll %.3f degrees, at most the cap of 16" % rad_to_deg(most))
	check(absf(ends[ends.size() - 1]) < deg_to_rad(0.05), "upright after the rail: %.4f degrees"
			% rad_to_deg(ends[ends.size() - 1]))
	# A replay (an earlier moment) starts upright; a moment that is not finite changes nothing.
	current.mode = MotionState.Mode.GRINDING
	grind.rail_id = 2
	grind.transfer_id = GrindState.NONE
	lean.update(seconds + 1.0, previous, current, grind)
	var leaning: float = lean.update(seconds + 2.0, previous, current, grind)
	check(leaning > deg_to_rad(2.0), "it leans on the rail again: %.2f" % rad_to_deg(leaning))
	check_eq(lean.update(NAN, previous, current, grind), leaning, "a moment that is not finite")
	check_eq(lean.update(seconds, previous, current, grind), 0.0, "a replay starts upright")
	lean.reset()
	check_eq([lean.get_roll(), lean.get_target()], [0.0, 0.0], "reset: upright")


func test_grind_sparks_are_born_only_on_a_rail_and_stay_at_or_below_their_cap() -> void:
	var config: RacerEffectsConfig = RacerEffectsConfig.load_default()
	check_eq(config.problems(), PackedStringArray(), "problems of the effects data")
	var flow: FlowComponent = FlowComponent.new()
	for reduced: bool in [false, true]:
		var model: RacerEffectsModel = RacerEffectsModel.new()
		model.configure(config, SEED, ACCENT)
		model.reduced_effects = reduced
		var cap: int = config.grind_spark_cap_for(reduced)
		var note: String = "reduced effects" if reduced else "full effects"
		var motion: MotionState = MotionState.new()
		var seconds: float = 0.0
		var most: int = 0
		var over: PackedStringArray = PackedStringArray()
		# Grounded, on a rail, then grounded for longer than the life of a spark.
		var plan: Array[Array] = [[30, MotionState.Mode.GROUNDED],
				[120, MotionState.Mode.GRINDING],
				[ceili(config.spark_seconds / SECONDS_PER_FRAME) + 2, MotionState.Mode.GROUNDED]]
		for part: int in plan.size():
			for frame: int in int(plan[part][0]):
				seconds += SECONDS_PER_FRAME
				motion.mode = int(plan[part][1]) as MotionState.Mode
				motion.s += SPEED * SECONDS_PER_FRAME
				model.advance(seconds, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -motion.s)),
						motion, flow)
				var alive: int = model.count_alive(RacerEffectsModel.EFFECT_GRIND_SPARKS)
				most = maxi(most, alive)
				if alive > cap and over.size() < 4:
					over.append("frame %d: %d of the cap %d" % [frame, alive, cap])
				if part == 0:
					check_eq(alive, 0, "no grind spark before the rail, %s" % note)
				check_eq(model.is_grinding(), part == 1, "grinding in part %d, %s" % [part, note])
			if part == 1:
				model.write_grind_instances(GRIND_COLOR)
				check(model.get_grind_written() > 0 and model.get_grind_written() <= cap,
						"grind sparks written %d of the cap %d, %s" % [model.get_grind_written(),
						cap, note])
		check_eq(over, PackedStringArray(), "frames above the cap, %s" % note)
		check(most > 0 and most <= cap, "grind sparks at most %d of the cap %d, %s" % [most, cap,
				note])
		check_eq(model.cap_of(RacerEffectsModel.EFFECT_GRIND_SPARKS), cap, "the cap, %s" % note)
		check(not model.has_live(RacerEffectsModel.EFFECT_GRIND_SPARKS)
				and model.count_alive(RacerEffectsModel.EFFECT_GRIND_SPARKS) == 0,
				"every grind spark died after the rail, %s" % note)
		print("TRAVERSAL_GRIND_SPARKS %s most=%d cap=%d" % ["reduced" if reduced else "full",
				most, cap])


func test_over_the_technical_race_the_lean_and_the_grind_sparks_stay_at_or_below_their_caps(
		) -> void:
	var recording: RaceInputScript = RouteKit.load_recording(RouteKit.TECHNICAL_SCRIPT)
	if not check_not_null(recording, "the technical script"):
		return
	var race_setup: RaceSetup = RouteKit.setup_for(recording, RATE)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if not check_not_null(simulation, "the technical race"):
		return
	var course: RaceCourse = race_setup.course
	var slot: int = recording.slot
	var tracker: RaceProgressTracker = RaceProgressTracker.new(course)
	var slope: float = HudSuite.steepest_slope(tracker.get_graph(), course)
	var config: RacerEffectsConfig = RacerEffectsConfig.load_default()
	var effects: RacerEffectsModel = RacerEffectsModel.new()
	effects.configure(config, SEED, ACCENT)
	var lean: RacerLean = RacerLean.new()
	var hud: HudViewModel = HudViewModel.new()
	hud.configure(course, race_setup.config, HudConfig.load_default())
	hud.begin_race(slot, race_setup.race_id)
	var callouts: HudCalloutModel = HudCalloutModel.new()
	callouts.configure(HudConfig.load_default().callout_seconds, 3)
	callouts.set_transfer_ids(HudCalloutModel.transfer_ids_of(course))
	callouts.begin_race(slot, race_setup.race_id)
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(hud.observe_event)
	bus.event_confirmed.connect(callouts.observe_event)
	# The confirmed events of the rail callouts of the racer: the tick of each, by kind.
	var transfer_ids: Dictionary = {}
	for id: int in HudCalloutModel.transfer_ids_of(course):
		transfer_ids[id] = true
	var rail_events: Array[Array] = []
	bus.event_confirmed.connect(func(event: RaceEvent) -> void:
		var kind: int = HudCalloutModel.kind_of(event, transfer_ids)
		if event.actor_slot == slot and kind >= HudCalloutModel.Kind.GRIND:
			rail_events.append([event.tick, kind, roundi(event.magnitude)]))
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var tick_seconds: float = race_setup.config.tick_seconds()
	var states: Array[RaceState] = [RaceState.new(), RaceState.new()]
	simulation.copy_state_to(states[1])
	var first_tick: int = states[1].tick
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var inputs: Array[InputFrame] = []
	var wrong: PackedStringArray = PackedStringArray()
	var facts: Dictionary[String, Variant] = {"frames": 0, "grind_frames": 0, "lean_frames": 0,
			"sparks_most": 0, "roll_most": 0.0, "route_changes": 0, "frames_off_rail": 0}
	var kinds: Dictionary[int, int] = {}
	# Each new rail callout: the tick of its events, its kind and the FLOW that it shows.
	var rail_shown: Array[Array] = []
	var last_serial: int = 0
	var shown: float = -1.0
	var off_rail: int = 0
	while simulation.get_tick() < last_tick and states[1].phase != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		bus.publish_all(simulation.step(inputs))
		states.reverse()
		simulation.copy_state_to(states[1])
		var previous: RacerState = states[0].racer_of_slot(slot)
		var current: RacerState = states[1].racer_of_slot(slot)
		# The frame draws at fraction 0 of the newest tick, as tests/racers/test_racer_effects.gd.
		var drawn_seconds: float = float(states[0].tick - first_tick) * tick_seconds
		effects.advance(drawn_seconds, EffectsSuite.place_of(course, previous.motion),
				current.motion, current.flow)
		var roll: float = lean.update(drawn_seconds, previous.motion, current.motion, current.grind)
		hud.update(states[1])
		callouts.update(states[1])
		facts["frames"] += 1
		var grinding: bool = current.motion.mode == MotionState.Mode.GRINDING
		off_rail = 0 if grinding else off_rail + 1
		facts["grind_frames"] += 1 if grinding else 0
		facts["lean_frames"] += 1 if absf(roll) > deg_to_rad(1.0) else 0
		facts["roll_most"] = maxf(facts["roll_most"], absf(roll))
		var sparks: int = effects.count_alive(RacerEffectsModel.EFFECT_GRIND_SPARKS)
		facts["sparks_most"] = maxi(facts["sparks_most"], sparks)
		var note: String = "tick %d (route %d at %.2f m)" % [states[1].tick - first_tick,
				current.motion.route_id, current.motion.s]
		if wrong.size() < 10:
			if absf(roll) > CAP_RAD + EPSILON:
				wrong.append("%s: roll %.3f degrees" % [note, rad_to_deg(roll)])
			if sparks > effects.cap_of(RacerEffectsModel.EFFECT_GRIND_SPARKS):
				wrong.append("%s: %d grind sparks" % [note, sparks])
			if off_rail > RATE and absf(roll) > deg_to_rad(0.05):
				wrong.append("%s: roll %.3f degrees 1 s after the rail" % [note, rad_to_deg(roll)])
			if off_rail * tick_seconds > config.spark_seconds + 2.0 * tick_seconds and sparks > 0:
				wrong.append("%s: %d grind sparks after their life off the rail" % [note, sparks])
		facts["frames_off_rail"] = maxi(facts["frames_off_rail"], off_rail)
		# The progress of the HUD: the mapped share of the position, without a jump.
		var share: float = hud.get_progress()
		var position: float = HudFormat.mapped_share(course, tracker.mapped_progress(
				current.motion.route_id, current.motion.s))
		if previous.motion.route_id != current.motion.route_id:
			facts["route_changes"] += 1
		if shown >= 0.0 and not current.finished and wrong.size() < 10:
			var way: float = RouteKit.way_of(course, previous.motion, current.motion)
			var rise_m: float = (share - shown) * course.finish_s
			if (rise_m < -TOLERANCE_M or rise_m > slope * maxf(way, 0.0) + TOLERANCE_M
					or absf(share - position) > TOLERANCE_M / course.finish_s):
				wrong.append("%s: progress %.7f after %.7f (rise %.5f m, way %.5f m), position %.7f"
						% [note, share, shown, rise_m, way, position])
		shown = share
		# The callouts of the tick: each new one with its kind.
		var added: int = 0
		for index: int in callouts.get_count():
			if callouts.get_serial(index) > last_serial:
				added += 1
		# The new callouts, oldest first; the events of this step have the tick before the state.
		for index: int in range(added - 1, -1, -1):
			var kind: int = callouts.get_kind(index)
			kinds[kind] = kinds.get(kind, 0) + 1
			if kind >= HudCalloutModel.Kind.GRIND:
				rail_shown.append([states[1].tick - 1, kind, callouts.get_amount(index)])
		if added > 0:
			last_serial = callouts.get_serial(0)
		callouts.advance(tick_seconds)
	# Every rail callout shows the FLOW of its own grant: the granted record of the skill log with
	# the key of its event (ISSUE-1 of REV-03-traversal-feedback: the whole FLOW of a tick was shown
	# on its first callout).
	var paid: Dictionary[int, int] = {}
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.slot == slot and entry.outcome == SkillLog.OUTCOME_GRANTED:
			paid[entry.key] = entry.flow_change
	check_eq(simulation.get_skill_log_dropped(), 0, "the skill log kept every record")
	check_eq(rail_shown.size(), rail_events.size(), "a rail callout for each confirmed rail event")
	var transfer_tick: int = -1
	var lines: PackedStringArray = PackedStringArray()
	for index: int in mini(rail_shown.size(), rail_events.size()):
		var event: Array = rail_events[index]
		var expected: int = paid.get(SkillActionId.create(race_setup.race_id, slot, event[2],
				HudCalloutModel.action_code_of(event[1])).key(), -1)
		check_eq(rail_shown[index], [event[0], event[1], expected], "the callout %s of tick %d"
				% [HudCalloutModel.text_of(event[1]), event[0]] + " shows the FLOW of its grant")
		if event[1] == HudCalloutModel.Kind.RAIL_TRANSFER:
			transfer_tick = event[0]
		lines.append("%d:%s" % [rail_shown[index][0], (HudCalloutModel.text_of(rail_shown[index][1])
				+ " " + HudCalloutModel.amount_text_of(rail_shown[index][2])).strip_edges()])
	# The rail transfer of the race: the grind of the rail left and the transfer, paid in one tick
	# as two reward groups, each on its own callout.
	var at_transfer: Array[String] = []
	for callout: Array in rail_shown:
		if callout[0] == transfer_tick:
			at_transfer.append((HudCalloutModel.text_of(callout[1]) + " "
					+ HudCalloutModel.amount_text_of(callout[2])).strip_edges())
	check_eq(at_transfer, ["GRIND +10 FLOW", "RAIL TRANSFER +20 FLOW"],
			"the callouts of the tick %d of the rail transfer" % transfer_tick)
	print("TRAVERSAL_RAIL_CALLOUTS transfer_tick=%d callouts=%s" % [transfer_tick, str(lines)])
	check(states[1].phase == RaceState.Phase.ENDED, "the technical race ended")
	check_eq(wrong, PackedStringArray(), "frames of a wrong lean, spark count or progress")
	check(facts["grind_frames"] > 0 and facts["lean_frames"] > 0, "frames on a rail %d, leaning %d"
			% [facts["grind_frames"], facts["lean_frames"]])
	check(facts["sparks_most"] > 0, "grind sparks were drawn")
	check(facts["route_changes"] >= 4, "route changes of the technical line: %d"
			% facts["route_changes"])
	for kind: int in [HudCalloutModel.Kind.GRIND, HudCalloutModel.Kind.RAIL_TRANSFER,
			HudCalloutModel.Kind.ROUTE_TRANSITION]:
		check(kinds.get(kind, 0) > 0, "the callout %s came %d times" % [
				HudCalloutModel.text_of(kind), kinds.get(kind, 0)])
	print("TRAVERSAL_TECHNICAL_RACE frames=%d grind_frames=%d lean_frames=%d roll_most_deg=%.3f"
			% [facts["frames"], facts["grind_frames"], facts["lean_frames"],
			rad_to_deg(facts["roll_most"])] + " sparks_most=%d cap=%d route_changes=%d kinds=%s"
			% [facts["sparks_most"], effects.cap_of(RacerEffectsModel.EFFECT_GRIND_SPARKS),
			facts["route_changes"], str(kinds)])


## True if a roll settled on the side that its leg asks for: upright off the rails, to the left
## (positive) on an even rail, to the right on an odd one, into the move of a transfer.
static func _settled(leg: Array, roll: float) -> bool:
	if leg[1] != MotionState.Mode.GRINDING:
		return absf(roll) < deg_to_rad(1.0)
	if leg[3] != GrindState.NONE:
		return -signf(float(leg[4])) * roll > deg_to_rad(14.0)
	var side: float = 1.0 if posmod(int(leg[2]), 2) == 0 else -1.0
	return side * roll > deg_to_rad(2.0)
