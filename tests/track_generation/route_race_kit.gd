extends RefCounted
## The four-racer race of tests/track_generation/route_comparison.gd (task 03-route-runs;
## docs/plans/PHASE_03.md section 4.1; TD-005 "ranks do not jump at a merge"; 01 "Slipstream /
## overtaking"). Four pilots of tests/track_generation/route_run_pilot.gd on different routes of the
## Phase 03 course in one race: slot 0 technical (the elevated branch with its rails, the shortcut),
## slot 1 safe (the main route alone), slot 2 the risky shortcut without skills, slot 3 the elevated
## branch on the ground. `record` presses them closed loop at `RouteRunKit.RECORD_RATE` into four
## scripts held in memory; `play` replays the four together at a rate and judges, tick by tick:
##
## Draft. A racer earns a draft point (`DraftState.points_total` rises) or has the verdict
## `IN_RANGE` only in a tick in which a rival of its own route that still races is ahead of it by
## `draft_min_gap_m` to `draft_max_gap_m` along that route, with a lateral offset of at most
## `draft_lateral_tolerance_m` and heights within `draft_level_tolerance_m` (measured here from the
## motions after the tick). A racer with a rival of another route ahead of it by that gap in mapped
## progress and no such rival of its own route has neither. Every stretch of `IN_RANGE` ticks is
## listed with its route, its nearest leader and the points that it earned.
##
## Ranks. After every tick the ranking of the race is the order of the progress rules of 03 and
## TD-005 (finished racers by finish tick, fraction and slot; the others by stage, stage progress,
## the earlier entry into the stage and slot), with the stage progress computed here from the mapped
## progress; and in every racing tick the mapped progress of every racer that races rises by the
## progress of its movement along the route graph of `RouteGraph` (across a connector: the progress
## to its point on the route left plus the progress from its point on the route entered). A rank
## change in a tick with a route change is therefore one that the movement of that tick explains.
## Every route change is listed with the rankings before and after it and the pairs that it swapped.

const Kit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const Pilot := preload("res://tests/track_generation/route_run_pilot.gd")

const SLOTS: PackedInt32Array = [0, 1, 2, 3]
const NAMES: PackedStringArray = ["race_technical", "race_safe", "race_shortcut", "race_plain"]
## The safe racer keeps to the lane of the main route into which the plain racer joins at the merge
## of R04 (the middle lane of the branch joins lane 3), from shortly before that merge (454 m) to
## shortly after it: the two then run one behind the other on the main route.
const SAFE_ZONE_FROM_M: float = 440.0
const SAFE_ZONE_TO_M: float = 456.0
const SAFE_ZONE_LANE: int = 3
const TOLERANCE: float = 0.000001


static func kinds() -> Array:
	return [Pilot.Kind.TECHNICAL, Pilot.Kind.SAFE, Pilot.Kind.SHORTCUT, Pilot.Kind.PLAIN]


static func zones() -> Array:
	return [[], [{"route": 0, "from_s": SAFE_ZONE_FROM_M, "to_s": SAFE_ZONE_TO_M,
			"lanes": PackedInt32Array([SAFE_ZONE_LANE])}], [], []]


## The four scripts of the race, pressed in one race at `RouteRunKit.RECORD_RATE`.
static func record() -> Array[RaceInputScript]:
	var race: Dictionary = RouteKit.record_race(SLOTS, kinds(), RouteKit.SPEED, zones())
	var recorded: Array = race["recordings"]
	var recordings: Array[RaceInputScript] = []
	for index: int in SLOTS.size():
		var recording: RaceInputScript = recorded[index]
		recording.script_id = StringName(NAMES[index])
		recordings.append(recording)
	return recordings


## The race of the four scripts at `rate` (see the head of the file). Returns its facts.
static func play(recordings: Array[RaceInputScript], rate: int) -> Dictionary:
	var race_setup: RaceSetup = RouteKit.make_setup(rate, SLOTS, RouteKit.SPEED)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var the_course: RaceCourse = race_setup.course
	var graph: RouteGraph = RouteGraph.new(the_course)
	var flow: FlowConfig = simulation.get_flow_config()
	var start_tick: int = simulation.get_start_tick()
	var players: Array[InputScriptPlayer] = []
	var checkers: Array[CleanFinishChecker] = []
	for recording: RaceInputScript in recordings:
		players.append(InputScriptPlayer.new(recording, race_setup.config, start_tick))
		checkers.append(CleanFinishChecker.new(race_setup, recording.slot))
	var gates: PackedFloat64Array = the_course.checkpoints.duplicate()
	gates.append(the_course.finish_s)
	var count: int = SLOTS.size()
	var before: RaceState = RaceState.new()
	var after: RaceState = RaceState.new()
	simulation.copy_state_to(before)
	var inputs: Array[InputFrame] = []
	var problems: PackedStringArray = PackedStringArray()
	var changes: Array = []
	var stretches: Array = []
	var open: Array[Dictionary] = []
	var draft_points: PackedInt32Array = PackedInt32Array()
	var cross_ticks: PackedInt32Array = PackedInt32Array()
	var same_route_ticks: PackedInt32Array = PackedInt32Array()
	var stalls: PackedInt32Array = PackedInt32Array()
	var fork_resets: PackedInt32Array = PackedInt32Array()
	var routes: Array[PackedInt32Array] = []
	for index: int in count:
		open.append({})
		draft_points.append(0)
		cross_ticks.append(0)
		same_route_ticks.append(0)
		stalls.append(0)
		fork_resets.append(0)
		routes.append(PackedInt32Array([0]))
	var rank_ticks: int = 0
	var rank_changes: int = 0
	var last_tick: int = start_tick + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		var tick: int = simulation.get_tick()
		for player: InputScriptPlayer in players:
			player.write_frame(tick, inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		for checker: CleanFinishChecker in checkers:
			checker.observe(simulation, events)
		simulation.copy_state_to(after)
		if tick >= start_tick:
			rank_ticks += 1
			var expected: PackedInt32Array = ranking_of(after, gates)
			if expected != after.ranking:
				problems.append("tick %d: the ranking %s is not the order %s of the progress rules"
						% [tick, after.ranking, expected])
			if after.ranking != before.ranking:
				rank_changes += 1
			for index: int in count:
				var from: RacerState = before.racers[index]
				var to: RacerState = after.racers[index]
				if from.finished:
					continue
				var movement: float = progress_of_movement(graph, the_course, from.motion,
						to.motion)
				var gained: float = to.mapped_progress - from.mapped_progress
				if absf(gained - movement) > TOLERANCE:
					problems.append(("tick %d: slot %d gained %s of progress, its movement is worth"
							+ " %s") % [tick, to.slot, gained, movement])
				if to.motion.s <= from.motion.s:
					stalls[index] += 1
					if to.motion.route_id != from.motion.route_id and gained > 0.0:
						fork_resets[index] += 1
				if to.motion.route_id != from.motion.route_id:
					var taken: PackedInt32Array = routes[index]
					taken.append(to.motion.route_id)
					routes[index] = taken
					changes.append(_change_line(tick, from, to, gained, movement, before, after,
							the_course))
			_judge_drafts(tick, before, after, flow, problems, stretches, open, draft_points,
					cross_ticks, same_route_ticks)
		var swap: RaceState = before
		before = after
		after = swap
	for index: int in count:
		if not open[index].is_empty():
			stretches.append(open[index])
	var racers: Array = []
	var digest: CanonicalWriter = CanonicalWriter.new()
	for index: int in count:
		var checker: CleanFinishChecker = checkers[index]
		for sample: int in checker.get_hashes():
			digest.write_s64(sample)
		var summary: Dictionary = checker.summary()
		var checker_problems: PackedStringArray = checker.problems()
		var clean_problems: PackedStringArray = PackedStringArray()
		for problem: String in checker_problems:
			if (problem.begins_with("racing ticks without progress")
					and int(summary["stalled_ticks"]) == fork_resets[index]
					and stalls[index] == fork_resets[index]):
				continue
			clean_problems.append(problem)
		var sources: Dictionary = RouteKit.flow_by_source(simulation, SLOTS[index], the_course)
		racers.append({
			"slot": SLOTS[index], "script": String(recordings[index].script_id),
			"routes": routes[index], "finished": checker.has_finished(),
			"finish_tick": summary["finish_tick"], "finish_fraction": summary["finish_fraction"],
			"race_seconds": (float(int(summary["finish_tick"]) - start_tick)
					+ float(summary["finish_fraction"])) / float(rate),
			"checkpoints_in_order": summary["checkpoints_in_order"],
			"checker_problems": checker_problems, "fork_reset_ticks": fork_resets[index],
			"problems": clean_problems, "clean": clean_problems.is_empty(),
			"draft_points": draft_points[index], "cross_route_ticks": cross_ticks[index],
			"same_route_leader_ticks": same_route_ticks[index],
			"flow_by_source": sources["flow_by_source"], "credited": sources["credited"],
		})
	var final: RaceState = Kit.read_state(simulation)
	return {
		"rate": rate, "racers": racers, "problems": problems, "route_changes": changes,
		"draft_stretches": stretches, "rank_ticks": rank_ticks, "rank_changes": rank_changes,
		"final_ranking": final.ranking, "skill_log_dropped": simulation.get_skill_log_dropped(),
		"hash_digest": SimHash.to_hex(SimHash.hash_bytes(digest.to_bytes())),
		"final_hash": SimHash.to_hex(simulation.state_hash()),
	}


## The order of the racers of `state` by the progress rules (see the head of the file), with the
## stage progress computed from the mapped progress and the gates of route 0 (`gates`).
static func ranking_of(state: RaceState, gates: PackedFloat64Array) -> PackedInt32Array:
	var order: Array[RacerState] = []
	for racer: RacerState in state.racers:
		var place: int = order.size()
		while place > 0 and _ahead(racer, order[place - 1], gates):
			place -= 1
		order.insert(place, racer)
	var ranking: PackedInt32Array = PackedInt32Array()
	for racer: RacerState in order:
		ranking.append(racer.slot)
	return ranking


static func _ahead(first: RacerState, second: RacerState, gates: PackedFloat64Array) -> bool:
	if first.finished != second.finished:
		return first.finished
	if first.finished:
		if first.finish_tick != second.finish_tick:
			return first.finish_tick < second.finish_tick
		if first.finish_fraction != second.finish_fraction:
			return first.finish_fraction < second.finish_fraction
		return first.slot < second.slot
	if first.stage_index != second.stage_index:
		return first.stage_index > second.stage_index
	var first_share: float = share_of(first, gates)
	var second_share: float = share_of(second, gates)
	if first_share != second_share:
		return first_share > second_share
	if first.stage_entry_tick != second.stage_entry_tick:
		return first.stage_entry_tick < second.stage_entry_tick
	return first.slot < second.slot


## The share of its stage that lies behind a racer, from its mapped progress.
static func share_of(racer: RacerState, gates: PackedFloat64Array) -> float:
	var stage: int = racer.stage_index
	var from: float = 0.0 if stage <= 0 else gates[stage - 1]
	return clampf((racer.mapped_progress - from) / (gates[stage] - from), 0.0, 1.0)


## The progress of a movement from `from` to `to` along the route graph (see the head of the file).
static func progress_of_movement(graph: RouteGraph, the_course: RaceCourse, from: MotionState,
		to: MotionState) -> float:
	if to.route_id == from.route_id:
		return (graph.mapped_progress(to.route_id, to.s)
				- graph.mapped_progress(from.route_id, from.s))
	for connector: RouteConnector in the_course.connectors:
		if connector.from_route == from.route_id and connector.to_route == to.route_id:
			return ((graph.mapped_progress(from.route_id, connector.from_s)
					- graph.mapped_progress(from.route_id, from.s))
					+ (graph.mapped_progress(to.route_id, to.s)
					- graph.mapped_progress(to.route_id, connector.to_s)))
	return -INF


static func _change_line(tick: int, from: RacerState, to: RacerState, gained: float,
		movement: float, before: RaceState, after: RaceState, the_course: RaceCourse) -> Dictionary:
	var kind: String = "connector"
	for connector: RouteConnector in the_course.connectors:
		if (connector.from_route == from.motion.route_id
				and connector.to_route == to.motion.route_id):
			kind = "fork" if connector.kind == RouteConnector.Kind.FORK else "merge"
	var swapped: Array = []
	for first_place: int in before.ranking.size():
		for second_place: int in range(first_place + 1, before.ranking.size()):
			var first: int = before.ranking[first_place]
			var second: int = before.ranking[second_place]
			if after.ranking.find(first) > after.ranking.find(second):
				var was: RacerState = after.racer_of_slot(first)
				var now: RacerState = after.racer_of_slot(second)
				swapped.append({"was_ahead": first, "now_ahead": second,
						"progress_now_ahead": now.mapped_progress,
						"progress_was_ahead": was.mapped_progress,
						"stage_now_ahead": now.stage_index, "stage_was_ahead": was.stage_index})
	return {
		"tick": tick, "slot": to.slot, "kind": kind, "from_route": from.motion.route_id,
		"from_s": from.motion.s, "to_route": to.motion.route_id, "to_s": to.motion.s,
		"lane_before": from.motion.lane_to, "lane_after": to.motion.lane_to,
		"progress_before": from.mapped_progress, "progress_after": to.mapped_progress,
		"gained": gained, "of_movement": movement, "stage": to.stage_index,
		"ranking_before": before.ranking, "ranking_after": after.ranking, "swapped": swapped,
	}


## The draft of every racer in one tick (see the head of the file).
static func _judge_drafts(tick: int, before: RaceState, after: RaceState, flow: FlowConfig,
		problems: PackedStringArray, stretches: Array, open: Array[Dictionary],
		draft_points: PackedInt32Array, cross_ticks: PackedInt32Array,
		same_route_ticks: PackedInt32Array) -> void:
	for index: int in after.racers.size():
		var racer: RacerState = after.racers[index]
		var earlier: RacerState = before.racers[index]
		if racer.finished or earlier.finished:
			if not open[index].is_empty():
				stretches.append(open[index])
				open[index] = {}
			continue
		var motion: MotionState = racer.motion
		var leader: int = -1
		var leader_gap: float = INF
		var cross: int = -1
		for rival: RacerState in after.racers:
			if rival.slot == racer.slot or rival.finished:
				continue
			if rival.motion.route_id == motion.route_id:
				var gap: float = rival.motion.s - motion.s
				if (gap >= flow.draft_min_gap_m and gap <= flow.draft_max_gap_m
						and absf(rival.motion.lateral - motion.lateral)
						<= flow.draft_lateral_tolerance_m
						and absf(rival.motion.height - motion.height)
						<= flow.draft_level_tolerance_m and gap < leader_gap):
					leader = rival.slot
					leader_gap = gap
			else:
				var mapped: float = rival.mapped_progress - racer.mapped_progress
				if mapped >= flow.draft_min_gap_m and mapped <= flow.draft_max_gap_m:
					cross = rival.slot
		var points: int = racer.draft.points_total - earlier.draft.points_total
		var in_range: bool = racer.draft.verdict == DraftState.Verdict.IN_RANGE
		draft_points[index] += points
		if leader >= 0:
			same_route_ticks[index] += 1
		elif cross >= 0:
			cross_ticks[index] += 1
		if (points > 0 or in_range) and leader < 0:
			problems.append(("tick %d: slot %d drafts (verdict %d, %d points) with no rival of its"
					+ " route in range; rival of another route in mapped range: %d") % [tick,
					racer.slot, racer.draft.verdict, points, cross])
		var stretch: Dictionary = open[index]
		if in_range:
			if stretch.is_empty():
				stretch = {"slot": racer.slot, "route": motion.route_id, "from_tick": tick,
						"to_tick": tick, "leaders": [], "points": 0, "from_s": motion.s}
				open[index] = stretch
			stretch["to_tick"] = tick
			stretch["to_s"] = motion.s
			stretch["points"] = int(stretch["points"]) + points
			if leader >= 0 and not (stretch["leaders"] as Array).has(leader):
				(stretch["leaders"] as Array).append(leader)
		elif not stretch.is_empty():
			stretch["points"] = int(stretch["points"]) + points
			stretches.append(stretch)
			open[index] = {}
