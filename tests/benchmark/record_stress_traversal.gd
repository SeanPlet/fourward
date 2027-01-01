extends RefCounted
## Writes the traversal course of the stress corridor and records its four scripts (task
## 03-phase03-performance; docs/BENCHMARKING.md section 16.15). Run by the entry script
##   tools/dev/godot --headless -s res://scripts/benchmark/tools/record_stress_traversal.gd
## The course is the stress course (resources/maps/stress_corridor_course.tres) with route 0
## unchanged and these additions: a technical fork out of lanes 1 to 3 at `FORK_S` into an elevated
## branch of three lanes (3.6 m on ramps, above the overhead signs of route 0; an S-curve out to
## the right and back, so that its world end meets route 0 where the merge joins it), the merge back
## into lanes 1 to 3, the preview of the fork, a recovery anchor on the branch, two rails with two
## transfers on route 0 (lanes 0 and 1) and two rails with one transfer on the branch. A branch of
## three lanes has edges and, at its fork and its merge, dividers on both sides (a narrow branch
## of two lanes has walls and no divider: `RoutePieces`). The fork and the merge lie before the
## reach of the train (100 m to 756 m): every connector end keeps 1 m from every reach on its
## route. The branch is longer than the stretch of route 0 that it replaces, so the racers that
## take it come out behind: the draft.
## The four scripts are recorded in one race at `RECORD_RATE` ticks per second (the draft needs the
## rivals): up to `PHASE_B_S` the skilled pilot of the FLOW race (tests/flow/skill_run_pilot.gd);
## then the rules of the traversal (`_route0_bits`, `_branch_bits`): slots 0 and 2 stay on
## route 0 in lane 0, grind, transfer there and back, slots 1 and 3 (the local racer) change into
## lane 2, jump through the technical fork, grind, transfer, merge and change into lane 0; from
## `PHASE_C_S` a fresh skilled pilot per racer. The pilots never press BOOST: all four press it in
## one tick once every racer may spend (the Overdrive at a full meter first, then the boost
## threshold), so that the four reach the effects together. Then the four play together at 60 and
## 120 ticks per second, twice, judged by `CleanFinishChecker`, with the traversal counts of every
## racer; last, the FLOW effects and the grind sparks of the race at 60 ticks per second are drawn
## as the benchmark draws them and each must reach what the racers can show at once inside the
## measured interval of a run. `run` returns the number of failures: a problem of the course or
## the preview, a finish that is not clean, a racer that misses its route, grind, transfer or (the
## local racer) its draft, or an effect that misses its cap. The files are committed; run the tool
## again only when the course, the tunables or the rules change on purpose.

const Pilot := preload("res://tests/flow/skill_run_pilot.gd")
const FlowTool := preload("res://tests/benchmark/record_stress_flow_scripts.gd")

const BASE_COURSE_PATH: String = "res://resources/maps/stress_corridor_course.tres"
const FOLDER: String = "res://resources/maps/stress_traversal/"
const COURSE_PATH: String = FOLDER + "stress_traversal_course.tres"
const OPPORTUNITIES_PATH: String = FOLDER + "stress_traversal_opportunities.tres"
const MOVEMENT_PATH: String = "res://resources/benchmark/stress_movement_config.tres"
const SIMULATION_PATH: String = "res://resources/movement/simulation_config.tres"
const FLOW_PATH: String = "res://resources/benchmark/stress_flow_config.tres"
const EFFECTS_PATH: String = "res://resources/benchmark/stress_traversal_effects.tres"
const SCRIPT_FOLDER: String = "res://resources/maps/stress_scripts/"
const COURSE_ID: StringName = &"stress_traversal_01"
const RECORD_RATE: int = 120
const RATES: PackedInt32Array = [60, 120]
const RACE_SEED: int = 20261225
const SLOTS: PackedInt32Array = [0, 1, 2, 3]
const BRANCH_SLOTS: PackedInt32Array = [1, 3]
const LOCAL_SLOT: int = 3
## The fork (route 0, lanes 1 to 3, into the three lanes of the branch; the merge takes them back
## into the same lanes), the branch and its shape: heading knots (degrees to the right) and
## elevation knots along the branch.
const FORK_S: float = 56.5
const FORK_LANES: PackedInt32Array = [1, 2, 3]
const BRANCH_LANES: PackedInt32Array = [0, 1, 2]
const BRANCH_LENGTH_M: float = 41.0
const CURVE_S: PackedFloat64Array = [0.0, 5.0, 15.5, 25.5, 36.0, 41.0]
const CURVE_DEG: PackedFloat64Array = [0.0, 25.0, 25.0, -25.0, -25.0, 0.0]
const RISE_S: PackedFloat64Array = [0.0, 10.0, 31.0, 41.0]
const RISE_M: PackedFloat64Array = [0.0, 3.6, 3.6, 0.0]
const TRANSITION_ID: int = 901
## The preview marker: rule I4 allows at most 29.86 m (two lane changes to choose, 1.32 s).
const MARKER_S: float = 29.5
## Rails: id (also its reward group), route, lane, start, end, centre of the entry volume.
const RAIL_HEIGHT_M: float = 0.3
const RAILS: Array = [
	[911, 0, 0, 58.0, 92.0, 60.0], [912, 0, 1, 72.0, 91.0, 74.0],
	[921, 1, 1, 7.0, 36.0, 11.0], [922, 1, 0, 14.0, 34.0, 16.0],
]
## Transfers: id (also its group), from rail, to rail, where the window opens.
const TRANSFERS: Array = [[931, 911, 912, 74.0], [932, 912, 911, 82.0], [941, 921, 922, 17.5]]
## The rules of the traversal: where they take over from the first pilot and hand over to the
## fresh one, where the pairs split (the route-0 pair into lane 0, the branch pair into lane 2,
## the middle lane of the fork), the jump before the fork and the press of a transfer (half the
## 0.3 s window at 18 m/s after it opens).
const PHASE_B_S: float = 40.5
const PHASE_C_S: float = 98.0
const SPLIT_S: float = 42.0
const ROUTE0_LANE: int = 0
const FORK_LANE: int = 2
const JUMP_LEAD_M: float = 2.7
const HALF_WINDOW_M: float = 2.7
const NO_BOOST: PackedInt32Array = [101]
const MARGIN_SECONDS: float = 0.05
## The check of the effects (as tests/benchmark/record_stress_flow_scripts.gd).
const FRAMES_PER_TICK: int = 8
const WINDOW_TICKS: Vector2i = Vector2i(300, 1500)
const PARTS: PackedStringArray = [
	"SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1", "PipsTier2", "PipsTier3",
	"PipsUnlit", "Trail", "Accent", "GrindSparks",
]
const COUNTED: Dictionary = {
	"flow_grants": RaceEvents.FLOW_GRANTED, "perfect_actions": RaceEvents.PERFECT_ACTION,
	"mini_turbos": RaceEvents.POWERSTEP_CASHOUT, "boosts": RaceEvents.BOOST_STARTED,
	"overdrives": RaceEvents.OVERDRIVE_STARTED, "grinds": RaceEvents.GRIND_STARTED,
	"transfers": RaceEvents.TRANSFER_STARTED, "drafts": RaceEvents.DRAFT_STARTED,
}


## Writes the course, records and saves the four scripts, plays and judges them. Returns the
## number of failures (0: every check holds).
func run() -> int:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FOLDER))
	var failed: int = write_course()
	if failed > 0:
		print("RECORD_SUMMARY scripts=0 failed=%d (the course has problems)" % failed)
		return failed
	var recordings: Array[RaceInputScript] = record_all()
	if recordings.size() != SLOTS.size():
		print("RECORD_SUMMARY scripts=0 failed=1 (the race cannot be set up)")
		return 1
	for recording: RaceInputScript in recordings:
		var path: String = SCRIPT_FOLDER + String(recording.script_id) + ".tres"
		var saved: Error = ResourceSaver.save(recording, path)
		var good: bool = saved == OK and recording.problems().is_empty()
		print("RECORDED %s slot=%d entries=%d holds=%d saved=%s problems=%s" % [
				recording.script_id, recording.slot, recording.entry_count(),
				recording.hold_from_seconds.size(), error_string(saved), recording.problems()])
		failed += 0 if good else 1
	for rate: int in RATES:
		var first: Dictionary = play(recordings, rate)
		var second: Dictionary = play(recordings, rate)
		failed += judge(first, second, rate)
	failed += check_effects(recordings)
	print("RECORD_SUMMARY scripts=%d failed=%d" % [recordings.size(), failed])
	return failed


## The course of the file `COURSE_PATH` and its opportunity set, built from the stress course.
## Returns the number of problems (course, preview, world end of the branch).
func write_course() -> int:
	var base: RaceCourse = load(BASE_COURSE_PATH) as RaceCourse
	var opportunities: SkillOpportunitySet = (
			base.opportunity_set.duplicate_deep() as SkillOpportunitySet)
	opportunities.course_id = COURSE_ID
	var saved_set: Error = ResourceSaver.save(opportunities, OPPORTUNITIES_PATH)
	var course: RaceCourse = RaceCourse.new()
	course.course_id = COURSE_ID
	for field: String in ["lane_count", "lane_width_m", "route_length_m", "finish_s",
			"countdown_seconds", "time_limit_seconds"]:
		course.set(field, base.get(field))
	course.checkpoints = base.checkpoints.duplicate()
	course.start_lanes = base.start_lanes.duplicate()
	course.shape_keys = base.shape_keys.duplicate()
	course.row_s = base.row_s.duplicate()
	course.row_cells = base.row_cells.duplicate()
	var shapes: Array[CollisionProxy] = []
	for shape: CollisionProxy in base.shapes:
		var built_in: bool = shape.resource_path.contains("::")
		shapes.append(shape.duplicate_deep() as CollisionProxy if built_in else shape)
	course.shapes = shapes
	var anchors: Array[RecoveryAnchor] = []
	for anchor: RecoveryAnchor in base.anchors:
		anchors.append(anchor.duplicate_deep() as RecoveryAnchor)
	var branch_anchor: RecoveryAnchor = RecoveryAnchor.new()
	branch_anchor.route_id = 1
	branch_anchor.s = 2.0
	branch_anchor.lane = 1
	anchors.append(branch_anchor)
	course.anchors = anchors
	course.opportunity_set = load(OPPORTUNITIES_PATH) as SkillOpportunitySet
	var branch: CourseRoute = CourseRoute.create(BRANCH_LENGTH_M, BRANCH_LANES.size(),
			PackedInt32Array(), PackedFloat64Array(), RISE_S, RISE_M)
	branch.centerline_s = CURVE_S
	branch.centerline_heading_deg = CURVE_DEG
	var routes: Array[CourseRoute] = [branch]
	course.routes = routes
	var along: float = CourseRoute.plan_at(CURVE_S, CURVE_DEG, BRANCH_LENGTH_M)[1]
	var merge_s: float = FORK_S + along
	var fork: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, FORK_S, 1, 0.0,
			FORK_LANES, BRANCH_LANES)
	fork.technical = true
	fork.transition_id = TRANSITION_ID
	fork.transition_group_id = TRANSITION_ID
	var merge: RouteConnector = RouteConnector.create(RouteConnector.Kind.MERGE, 1,
			BRANCH_LENGTH_M, 0, merge_s, BRANCH_LANES, FORK_LANES)
	var connectors: Array[RouteConnector] = [fork, merge]
	course.connectors = connectors
	var rails: Array[GrindRail] = []
	for row: Array in RAILS:
		rails.append(GrindRail.create(row[0], row[0], row[1], row[2], row[3], row[4], row[5],
				RAIL_HEIGHT_M))
	course.rails = rails
	var transfers: Array[RailTransfer] = []
	for row: Array in TRANSFERS:
		transfers.append(RailTransfer.create(row[0], row[0], row[1], row[2], row[3]))
	course.rail_transfers = transfers
	var problems: PackedStringArray = course.problems()
	var movement: MovementConfig = load(MOVEMENT_PATH) as MovementConfig
	var preview: BranchPreview = BranchPreview.create(0, MARKER_S)
	var preview_problems: PackedStringArray = preview.problems(fork, course.lane_count,
			movement.base_speed_mps, movement.lane_change_seconds)
	var branch_end: Vector3 = course.to_world(1, BRANCH_LENGTH_M,
			course.lane_center_on(1, BRANCH_LANES[0]), 0.0)
	var joined: Vector3 = course.to_world(0, merge_s, course.lane_center_on(0, FORK_LANES[0]),
			0.0)
	var saved: Error = ResourceSaver.save(course, COURSE_PATH)
	print(("COURSE id=%s saved=%s set_saved=%s merge_s=%.6f extra_m=%.6f world_gap_m=%.6f"
			+ " preview_seconds=%.4f problems=%s preview_problems=%s") % [COURSE_ID,
			error_string(saved), error_string(saved_set), merge_s, BRANCH_LENGTH_M - along,
			branch_end.distance_to(joined), preview.preview_seconds(fork, movement.base_speed_mps,
			movement.lane_change_seconds), problems, preview_problems])
	var count: int = problems.size() + preview_problems.size()
	count += 0 if saved == OK and saved_set == OK else 1
	return count + (0 if branch_end.distance_to(joined) < 0.001 else 1)


## The set-up of one race of the four racers on the traversal course at one tick rate.
func make_setup(rate: int) -> RaceSetup:
	var simulation: SimulationConfig = (load(SIMULATION_PATH) as SimulationConfig).duplicate()
	simulation.ticks_per_second = rate
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = 1
	race_setup.race_id = 1
	race_setup.race_seed = RACE_SEED
	race_setup.config = simulation
	race_setup.movement = load(MOVEMENT_PATH) as MovementConfig
	race_setup.course = load(COURSE_PATH) as RaceCourse
	race_setup.racer_slots = SLOTS
	race_setup.flow = load(FLOW_PATH) as FlowConfig
	return race_setup


## One race of the four racers at `RECORD_RATE` under the rules of the head of the file; the
## presses and holds of each as a recorded script.
func record_all() -> Array[RaceInputScript]:
	var race_setup: RaceSetup = make_setup(RECORD_RATE)
	var simulation: RaceSimulation = RaceSimulation.new()
	var recordings: Array[RaceInputScript] = []
	if simulation.setup(race_setup) != OK:
		push_error("the traversal course cannot be set up: %s" % [simulation.get_setup_problems()])
		return recordings
	var params: MovementParams = simulation.get_params()
	var course: RaceCourse = race_setup.course
	var states: Array[Dictionary] = []
	for slot: int in SLOTS:
		var recording: RaceInputScript = RaceInputScript.new()
		recording.script_id = StringName("stress_traversal_%d" % slot)
		recording.description = ("Slot %d, start in lane %d. Skilled pilot of G2 to %s m; then %s;"
				+ " a fresh skilled pilot from %s m; BOOST in one tick with the other racers.") % [
				slot, course.start_lanes[slot], PHASE_B_S, "the technical fork, the branch rails"
				+ " and the draft" if BRANCH_SLOTS.has(slot) else "the rails of route 0 there and"
				+ " back", PHASE_C_S]
		recording.course_id = course.course_id
		recording.slot = slot
		recording.race_seed = RACE_SEED
		recording.recorded_speed_mps = race_setup.movement.base_speed_mps
		recordings.append(recording)
		states.append({"phase": 0, "pilot": _pilot(race_setup, simulation, slot), "held": 0})
	var margin: int = race_setup.config.seconds_to_ticks(MARGIN_SECONDS)
	var threshold: int = race_setup.flow.boost_threshold_flow
	var spends: int = 0
	var legal_ticks: int = 0
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	inputs.resize(SLOTS.size())
	simulation.copy_state_to(view)
	var seconds: float = 0.0
	while view.phase != RaceState.Phase.ENDED:
		var tick: int = view.tick
		seconds = float(tick - view.start_tick) / float(RECORD_RATE)
		var wanted: int = race_setup.flow.overdrive_threshold_flow if spends == 0 else threshold
		var all_legal: bool = tick >= view.start_tick
		for slot: int in SLOTS:
			all_legal = all_legal and _may_spend(view.racer_of_slot(slot), maxi(wanted, threshold))
		legal_ticks = legal_ticks + 1 if all_legal else 0
		var boost_now: bool = legal_ticks > margin
		if boost_now:
			spends += 1
			legal_ticks = 0
		for index: int in SLOTS.size():
			var slot: int = SLOTS[index]
			var racer: RacerState = view.racer_of_slot(slot)
			var state: Dictionary = states[index]
			var bits: int = 0
			var held: int = 0
			if tick >= view.start_tick and not racer.finished:
				bits = _decide(state, race_setup, simulation, params, tick - view.start_tick,
						tick, racer)
				held = (state["pilot"] as Pilot).held_bits() if int(state["phase"]) != 1 else 0
				bits |= InputFrame.BOOST if boost_now else 0
			var recording: RaceInputScript = recordings[index]
			var frame_pressed: int = bits
			if held != int(state["held"]):
				if int(state["held"]) != 0:
					recording.hold_until_seconds.append(seconds)
				if held != 0:
					recording.hold_from_seconds.append(seconds)
					recording.hold_bits.append(held)
					frame_pressed |= held
			if bits != 0:
				recording.times_seconds.append(seconds)
				recording.pressed.append(bits)
			inputs[slot] = InputFrame.create(tick, frame_pressed, held)
			state["held"] = held
		simulation.step(inputs)
		simulation.copy_state_to(view)
	for index: int in SLOTS.size():
		if int(states[index]["held"]) != 0:
			recordings[index].hold_until_seconds.append(seconds + 1.0 / float(RECORD_RATE))
	return recordings


func _pilot(race_setup: RaceSetup, simulation: RaceSimulation, slot: int) -> Pilot:
	var pilot: Pilot = Pilot.new(Pilot.Kind.SKILLED, race_setup.course, simulation.get_params(),
			race_setup.config, race_setup.flow, Pilot.PowerstepUse.CHAIN_THROUGH,
			race_setup.course.start_lanes[slot])
	pilot.boost_plan = NO_BOOST
	return pilot


## The bits of one racer in one tick: the phase of the rules of the head of the file.
func _decide(state: Dictionary, race_setup: RaceSetup, simulation: RaceSimulation,
		_params: MovementParams, racing_tick: int, tick: int, racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	var branch: bool = BRANCH_SLOTS.has(racer.slot)
	if int(state["phase"]) == 0 and motion.s >= PHASE_B_S:
		state["phase"] = 1
	if (int(state["phase"]) == 1 and motion.route_id == 0 and motion.s >= PHASE_C_S
			and motion.lane_to == 0 and not motion.is_changing_lane()
			and motion.mode == MotionState.Mode.GROUNDED):
		state["phase"] = 2
		state["pilot"] = _pilot(race_setup, simulation, racer.slot)
	if int(state["phase"]) != 1:
		return (state["pilot"] as Pilot).decide(tick, racing_tick, racer)
	if motion.is_changing_lane() or motion.recovery_ticks_left > 0:
		return 0
	return _branch_bits(state, racer) if branch else _route0_bits(state, racer)


## Slots 0 and 2: into lane 0 (out of the lanes of the fork) after `SPLIT_S`, on to the rail
## 911, across to 912 and back in the middle of each window, off at its end in lane 0.
func _route0_bits(state: Dictionary, racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	if motion.mode == MotionState.Mode.GRINDING:
		if (racer.grind.rail_id == 911 and not bool(state.get("t1", false))
				and motion.s >= 74.0 + HALF_WINDOW_M):
			state["t1"] = true
			return InputFrame.LANE_RIGHT
		if (racer.grind.rail_id == 912 and not bool(state.get("t2", false))
				and motion.s >= 82.0 + HALF_WINDOW_M):
			state["t2"] = true
			return InputFrame.LANE_LEFT
		return 0
	if motion.mode != MotionState.Mode.GROUNDED or motion.s < SPLIT_S:
		return 0
	return _toward(motion.lane_to, ROUTE0_LANE)


## Slots 1 and 3: into lane 2 after `SPLIT_S`, jump `JUMP_LEAD_M` before the technical fork (in
## lane 2: branch lane 1), grind the rail 921 from the landing, across to 922 in the middle of the
## window, merge from branch lane 0 into lane 1 and change into lane 0.
func _branch_bits(state: Dictionary, racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	if motion.route_id == 0 and not bool(state.get("jumped", false)):
		if motion.mode != MotionState.Mode.GROUNDED or motion.s < SPLIT_S:
			return 0
		if motion.lane_to != FORK_LANE:
			return _toward(motion.lane_to, FORK_LANE)
		if motion.s >= FORK_S - JUMP_LEAD_M:
			state["jumped"] = true
			return InputFrame.JUMP
		return 0
	if (motion.mode == MotionState.Mode.GRINDING and racer.grind.rail_id == 921
			and not bool(state.get("t3", false)) and motion.s >= 17.5 + HALF_WINDOW_M):
		state["t3"] = true
		return InputFrame.LANE_LEFT
	if motion.route_id == 0 and motion.mode == MotionState.Mode.GROUNDED:
		return _toward(motion.lane_to, ROUTE0_LANE)
	return 0


## One lane change from `lane` towards `target`, or nothing in it.
static func _toward(lane: int, target: int) -> int:
	if lane == target:
		return 0
	return InputFrame.LANE_RIGHT if target > lane else InputFrame.LANE_LEFT


## True if the racer may spend `at` FLOW now (the legal boost of the pilot).
func _may_spend(racer: RacerState, at: int) -> bool:
	var flow: FlowComponent = racer.flow
	return (not racer.finished and flow.meter >= at and flow.boost.kind == BoostState.Kind.NONE
			and flow.boost.cooldown_ticks_left == 0 and racer.motion.recovery_ticks_left == 0
			and flow.powerstep.turbo_tier == 0)


## One race of the four scripts at one rate: a checker per racer, the counts of `COUNTED`, the
## routes that each racer ran on, the perfect transitions and the ticks of the first draft, of the
## boosts and Overdrives, and the state hash after the last tick.
func play(recordings: Array[RaceInputScript], rate: int) -> Dictionary:
	var race_setup: RaceSetup = make_setup(rate)
	var simulation: RaceSimulation = RaceSimulation.new()
	simulation.setup(race_setup)
	var players: Array[InputScriptPlayer] = []
	var checkers: Dictionary = {}
	var ways: Dictionary = {}
	var counts: Dictionary = {}
	for recording: RaceInputScript in recordings:
		players.append(InputScriptPlayer.new(recording, race_setup.config,
				simulation.get_start_tick()))
		checkers[recording.slot] = CleanFinishChecker.new(race_setup, recording.slot)
		ways[recording.slot] = ScriptedRaceRuns.RouteWays.new(race_setup.course, recording.slot)
		var zero: Dictionary = {"routes": [], "transitions": 0, "fork_perfect": 0,
				"first_draft_tick": -1, "spend_ticks": []}
		for key: String in COUNTED:
			zero[key] = 0
		counts[recording.slot] = zero
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var ended: bool = false
	while not ended and simulation.get_tick() < last_tick:
		for player: InputScriptPlayer in players:
			player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		for slot: int in checkers:
			(checkers[slot] as CleanFinishChecker).observe(simulation, events)
			(ways[slot] as ScriptedRaceRuns.RouteWays).observe(simulation)
		for event: RaceEvent in events:
			ended = ended or event.type == RaceEvents.RACE_ENDED
			if not counts.has(event.actor_slot):
				continue
			var own: Dictionary = counts[event.actor_slot]
			for key: String in COUNTED:
				own[key] = int(own[key]) + (1 if event.type == COUNTED[key] else 0)
			if (event.type == RaceEvents.PERFECT_ACTION
					and event.context_tags.has(&"route_transition")):
				own["transitions"] = int(own["transitions"]) + 1
				if roundi(event.magnitude) == TRANSITION_ID:
					own["fork_perfect"] = int(own["fork_perfect"]) + 1
			if event.type == RaceEvents.DRAFT_STARTED and int(own["first_draft_tick"]) < 0:
				own["first_draft_tick"] = event.tick
			if (event.type == RaceEvents.BOOST_STARTED
					or event.type == RaceEvents.OVERDRIVE_STARTED):
				(own["spend_ticks"] as Array).append(event.tick)
		simulation.copy_state_to(view)
		for racer: RacerState in view.racers:
			var routes: Array = counts[racer.slot]["routes"]
			if not routes.has(racer.motion.route_id):
				routes.append(racer.motion.route_id)
	return {"checkers": checkers, "ways": ways, "counts": counts, "ticks": simulation.get_tick(),
			"end_hash": SimHash.to_hex(simulation.state_hash())}


## The verdict of two plays at one rate: clean finishes (the ticks "without progress" of the checker
## are forgiven only if each is a fork tick with a positive way along the routes and no tick
## stalled: `ScriptedRaceRuns.RouteWays.judge`), the same end hash, and for every racer its route,
## a grind and a transfer; the local racer a perfect transition and a draft.
func judge(first: Dictionary, second: Dictionary, rate: int) -> int:
	var failed: int = 0 if first["end_hash"] == second["end_hash"] else 1
	var line: String = "TOGETHER %d/s" % rate
	for slot: int in SLOTS:
		var checker: CleanFinishChecker = first["checkers"][slot]
		var summary: Dictionary = checker.summary()
		var route_ways: ScriptedRaceRuns.RouteWays = first["ways"][slot]
		var verdict: PackedStringArray = route_ways.judge(checker.verdict(
				second["checkers"][slot], 0), int(summary["stalled_ticks"]))
		var own: Dictionary = first["counts"][slot]
		var wanted_routes: Array = [0, 1] if BRANCH_SLOTS.has(slot) else [0]
		var routes: Array = own["routes"]
		var good: bool = (verdict.is_empty() and routes == wanted_routes
				and int(own["grinds"]) >= 1 and int(own["transfers"]) >= 1
				and int(own["fork_perfect"]) == (1 if BRANCH_SLOTS.has(slot) else 0))
		if slot == LOCAL_SLOT:
			good = good and int(own["first_draft_tick"]) >= 0
		failed += 0 if good else 1
		line += (" | slot %d finish_tick=%d hits=%d falls=%d fork_ticks=%d way_stalls=%d"
				+ " counts=%s verdict=%s %s") % [slot, summary["finish_tick"], summary["hits"],
				summary["falls"], route_ways.fork_ticks, route_ways.stalled_ticks, own,
				"clean" if verdict.is_empty() else str(verdict), "ok" if good else "FAILED"]
	print(line + " end_hash=%s repeat_end_hash=%s ticks=%d" % [first["end_hash"],
			second["end_hash"], first["ticks"]])
	return failed


## The FLOW effects and the grind sparks of the race at 60 ticks per second, drawn as the
## benchmark draws them with `FRAMES_PER_TICK` frames per tick: per part the largest sum over the
## racers in one frame inside `WINDOW_TICKS` against what the racers can show at once. Returns
## the number of parts below it.
func check_effects(recordings: Array[RaceInputScript]) -> int:
	var config: RacerEffectsConfig = load(EFFECTS_PATH) as RacerEffectsConfig
	var race_setup: RaceSetup = make_setup(60)
	var simulation: RaceSimulation = RaceSimulation.new()
	simulation.setup(race_setup)
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in recordings:
		players.append(InputScriptPlayer.new(recording, race_setup.config,
				simulation.get_start_tick()))
	var models: Array[RacerEffectsModel] = []
	for slot: int in SLOTS:
		var model: RacerEffectsModel = RacerEffectsModel.new()
		model.configure(config, RACE_SEED + slot, Color.WHITE)
		models.append(model)
	var drawable: PackedInt32Array = PackedInt32Array()
	var caps: Dictionary = {"Trail": config.trail_cap, "Accent": config.accent_cap,
			"GrindSparks": config.grind_spark_cap}
	for part: String in PARTS:
		var made: int = config.spark_cap if part.begins_with("Sparks") else int(caps.get(part,
				RacerEffectsConfig.PIP_COUNT))
		drawable.append(SLOTS.size() * BenchStressActors.drawable_per_racer(part, made))
	var window_max: PackedInt32Array = PackedInt32Array()
	var at_cap: PackedInt32Array = PackedInt32Array()
	window_max.resize(PARTS.size())
	at_cap.resize(PARTS.size())
	var previous: RaceState = RaceState.new()
	var current: RaceState = RaceState.new()
	simulation.copy_state_to(current)
	var inputs: Array[InputFrame] = []
	var tick_seconds: float = race_setup.config.tick_seconds()
	var ended: bool = false
	while not ended and previous.tick < WINDOW_TICKS.y:
		for player: InputScriptPlayer in players:
			player.write_frame(simulation.get_tick(), inputs)
		previous.copy_from(current)
		for event: RaceEvent in simulation.step(inputs):
			ended = ended or event.type == RaceEvents.RACE_ENDED
		simulation.copy_state_to(current)
		var in_window: bool = previous.tick >= WINDOW_TICKS.x and previous.tick < WINDOW_TICKS.y
		for frame: int in FRAMES_PER_TICK:
			var drawn: float = ((float(previous.tick - previous.start_tick)
					+ float(frame) / float(FRAMES_PER_TICK)) * tick_seconds)
			var sums: PackedInt32Array = PackedInt32Array()
			sums.resize(PARTS.size())
			for index: int in SLOTS.size():
				var now: RacerState = current.racer_of_slot(SLOTS[index])
				models[index].advance(drawn, Transform3D.IDENTITY, now.motion, now.flow)
				FlowTool.add_drawn(models[index], sums)
				if models[index].has_live(RacerEffectsModel.EFFECT_GRIND_SPARKS):
					for spark: int in models[index].get_grind_capacity():
						sums[9] += 1 if models[index].grind_fade(spark) > 0.0 else 0
			if in_window:
				for part: int in PARTS.size():
					window_max[part] = maxi(window_max[part], sums[part])
					at_cap[part] += 1 if sums[part] >= drawable[part] else 0
	var missed: int = 0
	for part: int in PARTS.size():
		var good: bool = window_max[part] >= drawable[part] and at_cap[part] > 0
		missed += 0 if good else 1
		print("EFFECTS_CHECK part=%s drawable_all_racers=%d max_in_window=%d" % [PARTS[part],
				drawable[part], window_max[part]] + " frames_at_cap_in_window=%d verdict=%s" % [
				at_cap[part], "at_cap" if good else "BELOW_CAP"])
	return missed
