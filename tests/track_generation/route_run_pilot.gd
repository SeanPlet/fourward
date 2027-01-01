extends RefCounted
## The pilots of the route runs of gate criterion G1 (docs/plans/PHASE_03.md section 4.1;
## docs/BALANCE_NOTES.md "Are routes meaningful?"). A test tool, not an AI racer: it reads the
## course data (routes, connectors, hazard rows, rails, transfers, the marked drop, the skill
## opportunities), the tunables and the state of its own racer, and places every press by one of
## the rules below. It draws no random number and searches nothing at random.
## tests/track_generation/record_route_runs.gd records its presses as the scripts of
## resources/maps/phase03_scripts/; tests/track_generation/route_run_kit.gd records the runs that
## only tests/track_generation/route_comparison.gd plays (the risky shortcut, the four-racer race).
## The rules are those of the Phase 02 pilot tests/flow/skill_run_pilot.gd, made route-aware: the
## hazards, the lane count and the lane edges are those of the route that the racer is on, and
## the lane of a proxy is its lane on its own route.
##
## SAFE kinds (`SAFE`, `SHORTCUT`, `SHORTCUT_CRASH`, `PLAIN`). For the first proxy ahead in its
## lane on its route: a full blocker is left by a lane change when the front of the racer is
## `DODGE_LEAD_SECONDS` from its reach, an overhead sign is slid under `SLIDE_LEAD_SECONDS` before
## its centre, a low barricade or a gap is jumped `JUMP_LEAD_SECONDS` before its centre (the leads
## of the Phase 02 safe pilot: every action starts before its perfect window). The lane change goes
## into the nearest lane that is free for `ENTER_SECONDS` with every lane on the way free for
## `CROSS_SECONDS`; inside a lane zone (below) a lane of the zone first, then the one towards the
## zone, then the lower one. Lane zones come from the course data: at every fork of the main route
## the lanes that stay on the main route, or, for a fork that the kind takes, the one lane of the
## fork that leads into the first free lane of the branch; at the marked drop the lanes beside the
## ramp, from `RAMP_KEEP_OUT_M` before it to the end of its landing surface (the ramp lanes are
## closed then). A zone governs from `ZONE_SECONDS` at the current speed before its start to its
## end: on clear track the racer changes one lane at a time towards its nearest lane. SAFE takes no
## fork; SHORTCUT takes the plain fork of F01 (06 "risky shortcut"); SHORTCUT_CRASH is SHORTCUT
## that does not answer the first proxy of the shortcut in its lane (the risky shortcut with a
## crash); PLAIN takes the technical fork of U06 on the ground, without a jump and without a rail;
## PLAIN_SHORTCUT takes both forks so (the elevated branch on the ground, then the shortcut).
## No safe kind holds E, presses BOOST, presses JUMP_CONTEXT or enters a rail.
##
## TECHNICAL. On the main route it plans each stretch that it runs (from the start or a merge to
## the next fork) by the dynamic programme of the Phase 02 skilled pilot: one skill opportunity per
## row with the fewest lane changes, the marked drop in a lane of its ramp, and at the end of the
## stretch the lane of the fork that it takes (the lane that leads on to the lane of the first rail
## of a branch, else into the first free lane of the branch). It presses each planned perfect slide
## and dodge in the middle of its window (tests/flow/perfect_kit.gd), holds E for every planned
## dodge with the chain rule of the skilled pilot, JUMP_CONTEXT in the middle of the trick window
## and of the landing window of the drop, and BOOST `margin` ticks after it became legal, except in
## the quiet spans (below). At the technical fork it jumps so that the crossing lies in the middle
## of the transition window: the take-off `floor(window / 2)` ticks before the crossing tick. On a
## branch it answers proxies as the safe kinds do; on the elevated branch it changes into the lane
## of the next rail that a jump reaches (every rail that no transfer leads to) and jumps in the
## first tick from which the jump snaps on to the rail at most half a tick before the centre of
## its entry volume (the parabola of the jump sampled as the movement samples it, at the speed of
## the tick); on a rail it presses the lane change of every transfer of that rail once, in the
## middle of its window, and never JUMP_CONTEXT. Quiet spans, where it presses no BOOST so that no
## change of speed falls between a timed take-off and the moment that it aims at: before the
## technical fork and before the entry volume of every rail that it jumps on to, as long as the way
## at the speed cap in the longer spend (boost or Overdrive) and one jump, plus `QUIET_MARGIN_M`. A
## spend pressed before such a span has ended before the take-off; one pressed after it starts
## after the landing. Elsewhere (the branch between its rails, a rail) it spends when it may, so
## that a full meter does not swallow the rewards of the branch.
##
## RECOVERY. TECHNICAL without the transfer presses, which does not answer the first proxy of the
## elevated branch in the lane of its last jump rail beyond the end of that rail: it rides the rail
## to its end, runs into that proxy (one crash on the elevated branch), recovers there and goes on.
##
## SKILLED kinds (the controls of the 06 experiment: the skill of TECHNICAL on the other route
## choices). The rules of TECHNICAL with fewer forks: SKILLED_MAIN takes no fork, SKILLED_SHORTCUT
## only the plain fork of F01, SKILLED_ELEVATED only the technical fork of U06 (with its jump, its
## rails, its transfer and its quiet spans). A stretch of the main route ends at the next fork that
## the kind takes (or at the finish); at a fork that it does not take, the plan holds a step into a
## lane that stays on the main route, which it skips only at `KEEP_SKIP_COST`. Only the merge of a
## route that the kind takes starts a new stretch.

const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")

## Appended to, never renumbered.
enum Kind {
	SAFE, TECHNICAL, RECOVERY, SHORTCUT, SHORTCUT_CRASH, PLAIN, SKILLED_MAIN, SKILLED_SHORTCUT,
	SKILLED_ELEVATED, PLAIN_SHORTCUT,
}

enum Step { SLIDE, DODGE, LAUNCH, LANE }

const DODGE_LEAD_SECONDS: float = 0.67
const SLIDE_LEAD_SECONDS: float = 0.40
const JUMP_LEAD_SECONDS: float = 0.30
const ENTER_SECONDS: float = 0.9
const CROSS_SECONDS: float = 0.45
const BEHIND_M: float = 1.0
const MIN_SPEED_MPS: float = 1.0
const MARGIN_SECONDS: float = 0.05
const RAMP_KEEP_OUT_M: float = 12.0
const ROUTE_LANE_CHANGE_M: float = 3.0
const ROUTE_ARRIVE_M: float = 2.0
const SKIP_COST: int = 1000
## The cost of a plan of SKILLED_MAIN that ends a fork in a lane of the fork (it would leave the
## main route): above any number of skipped rows.
const KEEP_SKIP_COST: int = SKIP_COST * 1000
const CHAIN_MARGIN_M: float = 1.0
## A lane zone governs from this race time at the current speed before its start.
const ZONE_SECONDS: float = 3.0
## Added to the length of every quiet span (see the head of the file).
const QUIET_MARGIN_M: float = 2.0

var kind: Kind = Kind.SAFE

var _course: RaceCourse = null
var _params: MovementParams = null
var _config: SimulationConfig = null
var _flow: FlowConfig = null
var _half_window: int = 0
var _margin: int = 1
var _route_lanes: PackedInt32Array = PackedInt32Array()
## Per route: per proxy `id`, `lane` (on its route), `kind`, `start`, `end`, `center`, `proxy`, by
## reach start.
var _hazards: Array[Array] = []
var _answered: Dictionary[int, bool] = {}
var _ignored: Dictionary[int, bool] = {}
## Per zone: `route`, `from_s`, `to_s`, `lanes`.
var _zones: Array[Dictionary] = []
## Per quiet span: `route`, `from_s`, `to_s`.
var _quiet: Array[Dictionary] = []
## The forks of the main route that the kind takes, by connector index: the lane it takes them in.
var _fork_lanes: Dictionary[int, int] = {}
var _technical_fork: RouteConnector = null
var _launch: LaunchOpportunity = null
var _ramp_lanes: PackedInt32Array = PackedInt32Array()
var _ramp_from: float = INF
var _ramp_to: float = -INF
## The rails that the pilot jumps on to, by entry, and the transfers that it presses.
var _jump_rails: Array[GrindRail] = []
var _transfers: Array[RailTransfer] = []
var _pressed_transfers: Dictionary[int, bool] = {}
## The plan of the stretch of the main route that the racer runs (see the head of the file).
var _plan: Array[Dictionary] = []
var _plans: Array[Dictionary] = []
var _piece_entry: float = -1.0
var _step: int = 0
var _held: int = 0
var _release_tick: int = -1
var _last_chain: int = 0
var _legal_since: int = -1
var _trick_tick: int = -1
var _landing_tick: int = -1
var _launch_seen: bool = false
## The race tick of the last `decide` of a technical kind.
var _last_tick: int = 0


func _init(pilot_kind: Kind, course: RaceCourse, params: MovementParams,
		simulation: SimulationConfig, flow: FlowConfig) -> void:
	kind = pilot_kind
	_course = course
	_params = params
	_config = simulation
	_flow = flow if flow != null else FlowConfig.new()
	_half_window = floori(0.5 * float(simulation.seconds_to_ticks(_flow.perfect_window_seconds)))
	_margin = simulation.seconds_to_ticks(MARGIN_SECONDS)
	for route_id: int in course.route_count():
		_route_lanes.append(course.lane_count_on(route_id))
		_hazards.append([])
	for proxy: CollisionProxy in course.build_proxies():
		var lanes: int = _route_lanes[proxy.route_id]
		var center: float = 0.5 * (proxy.lateral_min + proxy.lateral_max)
		(_hazards[proxy.route_id] as Array).append({
			"id": proxy.id, "lane": roundi(center / course.lane_width_m
					+ 0.5 * float(lanes - 1)), "kind": proxy.kind_tag(),
			"start": RaceCourse.reach_start(proxy), "end": RaceCourse.reach_end(proxy),
			"center": 0.5 * (proxy.s_min + proxy.s_max), "proxy": proxy,
		})
	for list: Array in _hazards:
		list.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
			if first["start"] != second["start"]:
				return float(first["start"]) < float(second["start"])
			return int(first["id"]) < int(second["id"]))
	if course.opportunity_set != null and not course.opportunity_set.launches.is_empty():
		_launch = course.opportunity_set.launches[0]
		_ramp_lanes = _launch.ramp.lanes
		_ramp_from = _launch.ramp.start_s - RAMP_KEEP_OUT_M
		_ramp_to = _launch.landing_end_s
	_plan_rails()
	_plan_forks()
	if kind == Kind.RECOVERY and not _jump_rails.is_empty():
		var last: GrindRail = _jump_rails[_jump_rails.size() - 1]
		_ignore_first(last.route_id, last.lane, last.end_s)
	if kind == Kind.SHORTCUT_CRASH:
		for index: int in _fork_lanes:
			var fork: RouteConnector = course.connectors[index]
			var lane: int = fork.to_lanes[fork.from_lanes.find(_fork_lanes[index])]
			_ignore_first(fork.to_route, lane, fork.to_s)


## A lane zone that the caller adds (the four-racer race of tests/track_generation/
## route_comparison.gd): on `route_id` from `from_s` to `to_s` the racer keeps to `lanes`.
func add_zone(route_id: int, from_s: float, to_s: float, lanes: PackedInt32Array) -> void:
	_zones.append({"route": route_id, "from_s": from_s, "to_s": to_s, "lanes": lanes})


## The bits that the pilot holds down in the tick of its last `decide` (E or nothing).
func held_bits() -> int:
	return _held


## The planned steps of every stretch of the main route planned so far, in their order: `type`
## (`Step`), `id` (the opportunity, the trick id of the drop, or the connector index of a fork),
## `lane`, `target`, `reach`, `e` and `chain`.
func plans() -> Array[Dictionary]:
	return _plans


## The ids of the proxies that the pilot runs into.
func ignored_ids() -> PackedInt32Array:
	var ids: PackedInt32Array = PackedInt32Array()
	for id: int in _ignored:
		ids.append(id)
	return ids


func is_technical() -> bool:
	return kind == Kind.TECHNICAL or kind == Kind.RECOVERY


## True for the kinds that use the skill actions: TECHNICAL, RECOVERY and the SKILLED kinds.
func is_skilled() -> bool:
	return (is_technical() or kind == Kind.SKILLED_MAIN or kind == Kind.SKILLED_SHORTCUT
			or kind == Kind.SKILLED_ELEVATED)


## True for the kinds that run the elevated branch with its jump and its rails.
func _rides_branch() -> bool:
	return is_technical() or kind == Kind.SKILLED_ELEVATED


## True if the kind takes `fork`, a fork of the main route.
func _takes(fork: RouteConnector) -> bool:
	match kind:
		Kind.TECHNICAL, Kind.RECOVERY, Kind.PLAIN_SHORTCUT:
			return true
		Kind.SHORTCUT, Kind.SHORTCUT_CRASH, Kind.SKILLED_SHORTCUT:
			return not fork.technical
		Kind.PLAIN, Kind.SKILLED_ELEVATED:
			return fork.technical
	return false


## True if the kind takes a fork of the main route into `route_id`.
func _enters(route_id: int) -> bool:
	for index: int in _fork_lanes:
		if (_course.connectors[index] as RouteConnector).to_route == route_id:
			return true
	return false


## The bits that the racer presses in race tick `race_tick` (racing tick `racing_tick`), from its
## state after the tick before. `held_bits` then gives what it holds down in that tick.
func decide(race_tick: int, racing_tick: int, racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	if motion.recovery_ticks_left > 0 or motion.mode == MotionState.Mode.RECOVERING:
		return 0
	if not is_skilled():
		return _decide_safe(motion)
	var speed: float = maxf(motion.forward_speed, MIN_SPEED_MPS)
	_track_e(race_tick, racer.flow)
	var bits: int = _launch_presses(race_tick, racer)
	if motion.route_id == 0:
		bits |= _decide_main(racing_tick, racer, speed)
	elif motion.mode == MotionState.Mode.GRINDING:
		bits |= _transfer_press(racer)
	else:
		bits |= _decide_branch(motion, speed)
	bits |= _boost(race_tick, motion, racer.flow)
	return bits


func _plan_rails() -> void:
	if not _rides_branch():
		return
	var reached: Dictionary[int, bool] = {}
	for transfer: RailTransfer in _course.rail_transfers:
		reached[transfer.to_rail_id] = true
		if kind != Kind.RECOVERY:
			_transfers.append(transfer)
	for rail: GrindRail in _course.rails:
		if not reached.has(rail.id):
			_jump_rails.append(rail)
	_jump_rails.sort_custom(func(first: GrindRail, second: GrindRail) -> bool:
		return first.entry_s < second.entry_s)
	for rail: GrindRail in _jump_rails:
		_quiet.append({"route": rail.route_id, "from_s": rail.entry_s - _quiet_length(),
				"to_s": rail.entry_s + rail.entry_s_tolerance_m})


## The length of a quiet span (see the head of the file).
func _quiet_length() -> float:
	var spend: float = maxf(_flow.boost_seconds, _flow.overdrive_seconds)
	var jump: float = float(_params.jump_air_ticks) * _params.tick_seconds
	return (spend + jump) * _params.speed_cap + QUIET_MARGIN_M


## The forks that the kind takes, the lane of each, and the lane zones of the safe kinds.
func _plan_forks() -> void:
	for index: int in _course.connectors.size():
		var fork: RouteConnector = _course.connectors[index]
		if fork.kind != RouteConnector.Kind.FORK or fork.from_route != 0:
			continue
		var takes: bool = _takes(fork)
		if fork.technical:
			_technical_fork = fork
			if _rides_branch():
				_quiet.append({"route": 0, "from_s": fork.from_s - _quiet_length(),
						"to_s": fork.from_s})
		var lanes: PackedInt32Array = PackedInt32Array()
		if takes:
			_fork_lanes[index] = _fork_lane(fork)
			lanes.append(_fork_lanes[index])
		else:
			for lane: int in _route_lanes[0]:
				if not fork.from_lanes.has(lane):
					lanes.append(lane)
		if not is_technical():
			add_zone(0, fork.from_s, fork.from_s, lanes)
	if not is_skilled() and _launch != null:
		var beside: PackedInt32Array = PackedInt32Array()
		for lane: int in _route_lanes[0]:
			if not _ramp_lanes.has(lane):
				beside.append(lane)
		add_zone(0, _ramp_from, _ramp_to, beside)


## The lane in which the kind takes a fork: for a technical kind at the technical fork the lane
## that leads on to the lane of the first rail of the branch; else the lowest lane that leads into a
## lane that is free in the first row of the branch; else the middle one.
func _fork_lane(fork: RouteConnector) -> int:
	if fork.technical and _rides_branch():
		for rail: GrindRail in _jump_rails:
			if rail.route_id == fork.to_route and fork.to_lanes.has(rail.lane):
				return fork.from_lanes[fork.to_lanes.find(rail.lane)]
	var branch: CourseRoute = _course.routes[fork.to_route - 1]
	var first: int = -1
	for row: int in branch.row_s.size():
		if first < 0 or branch.row_s[row] < branch.row_s[first]:
			first = row
	if first >= 0:
		var cells: String = branch.row_cells[first]
		for index: int in fork.to_lanes.size():
			var lane: int = fork.to_lanes[index]
			if lane >= cells.length() or cells[lane] == RaceCourse.FREE_CELL:
				return fork.from_lanes[index]
	return fork.from_lanes[floori(0.5 * float(fork.from_lanes.size()))]


## The first proxy of `route_id` in `lane` that starts beyond `from_s`: the pilot runs into it.
func _ignore_first(route_id: int, lane: int, from_s: float) -> void:
	for hazard: Dictionary in _hazards[route_id]:
		if int(hazard["lane"]) == lane and float(hazard["start"]) > from_s:
			_ignored[int(hazard["id"])] = true
			return


func _decide_safe(motion: MotionState) -> int:
	var speed: float = maxf(motion.forward_speed, MIN_SPEED_MPS)
	var answer: int = _answer_ahead(motion, speed, PackedInt32Array(), true)
	if answer != 0 or motion.is_changing_lane() or motion.mode != MotionState.Mode.GROUNDED:
		return answer
	var zone: Dictionary = _zone_at(motion.route_id, motion.s, speed)
	if zone.is_empty():
		return 0
	var lanes: PackedInt32Array = zone["lanes"]
	var lane: int = motion.lane_to
	if lanes.has(lane):
		return 0
	var goal: int = _nearest_of(lanes, lane)
	var toward: int = lane + (1 if goal > lane else -1)
	if _is_free(motion.route_id, toward, motion.s, motion.s + speed * ENTER_SECONDS, true):
		return _lane_bits(lane, toward)
	return 0


## The zone that governs a racer of `route_id` at `s`: one that holds `s`, else the nearest one
## ahead within `ZONE_SECONDS` at `speed`; empty if none.
func _zone_at(route_id: int, s: float, speed: float) -> Dictionary:
	var found: Dictionary = {}
	for zone: Dictionary in _zones:
		if int(zone["route"]) != route_id or s > float(zone["to_s"]):
			continue
		var from_s: float = zone["from_s"]
		if s >= from_s:
			return zone
		if s >= from_s - ZONE_SECONDS * speed and (found.is_empty()
				or from_s < float(found["from_s"])):
			found = zone
	return found


static func _nearest_of(lanes: PackedInt32Array, lane: int) -> int:
	var best: int = lanes[0]
	for candidate: int in lanes:
		var distance: int = absi(candidate - lane)
		if distance < absi(best - lane) or (distance == absi(best - lane) and candidate < best):
			best = candidate
	return best


## The stretch of the main route that the racer runs now: planned when it starts one.
func _decide_main(racing_tick: int, racer: RacerState, speed: float) -> int:
	var motion: MotionState = racer.motion
	_ensure_piece(motion)
	var rear: float = motion.s - 0.5 * _params.racer_length
	while _step < _plan.size() and _is_done(_plan[_step], racer, rear):
		var done: Dictionary = _plan[_step]
		if bool(done["e"]) and _held != 0 and _release_tick < 0 and not bool(done["chain"]):
			_release_tick = _last_tick + _margin
		_step += 1
	var lane_after: int = motion.lane_to
	var bits: int = _early_slide(racing_tick, motion)
	var planned: PackedInt32Array = PackedInt32Array()
	for index: int in range(_step, mini(_step + 2, _plan.size())):
		var step: Dictionary = _plan[index]
		var type: int = step["type"]
		if type == Step.SLIDE or type == Step.DODGE:
			planned.append_array((step["opportunity"] as SkillOpportunity).proxy_ids)
		bits |= _planned_press(step, index == _step, racing_tick, motion, lane_after)
		if (bits & (InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT)) != 0:
			lane_after = int(step["target"])
	bits |= _transition_jump(motion)
	if bits == 0 and not racer.launch.is_open():
		bits = _transit(motion, speed)
	if bits == 0 and not racer.launch.is_open():
		bits = _answer_ahead(motion, speed, planned, false)
	return bits


## Plans the stretch of the main route that starts at the merge behind the racer (or at the start)
## once the racer is on it.
func _ensure_piece(motion: MotionState) -> void:
	var entry: float = 0.0
	for connector: RouteConnector in _course.connectors:
		# A merge that the racer passes on the main route starts nothing (the SKILLED kinds).
		if (connector.kind != RouteConnector.Kind.FORK and connector.to_route == 0
				and connector.to_s <= motion.s + 0.000001 and _enters(connector.from_route)):
			entry = maxf(entry, connector.to_s)
	if entry == _piece_entry:
		return
	_piece_entry = entry
	_plan = _route_piece(entry, motion.lane_to)
	_step = 0
	for step: Dictionary in _plan:
		_plans.append(step)


## The plan of the stretch of the main route from `entry_s`, where the racer is in `start_lane`,
## to the next fork that the kind takes (see the head of the file).
func _route_piece(entry_s: float, start_lane: int) -> Array[Dictionary]:
	var exit_s: float = INF
	var exit_lane: int = -1
	var exit_index: int = -1
	for index: int in _fork_lanes:
		var fork: RouteConnector = _course.connectors[index]
		if fork.from_s > entry_s and fork.from_s < exit_s:
			exit_s = fork.from_s
			exit_lane = _fork_lanes[index]
			exit_index = index
	var stages: Array[Array] = _stages(entry_s, exit_s)
	if exit_lane >= 0:
		stages.append([{"type": Step.LANE, "id": exit_index, "lane": exit_lane,
				"target": exit_lane, "reach": exit_s, "clearance": exit_s}])
	var lanes: int = _route_lanes[0]
	var costs: PackedInt32Array = PackedInt32Array()
	costs.resize(lanes)
	costs.fill(SKIP_COST * 100000)
	costs[start_lane] = 0
	var paths: Array[Array] = []
	var clears: PackedFloat64Array = PackedFloat64Array()
	for lane: int in lanes:
		paths.append([])
		clears.append(entry_s)
	for stage: Array in stages:
		var next_costs: PackedInt32Array = costs.duplicate()
		var next_paths: Array[Array] = []
		var next_clears: PackedFloat64Array = clears.duplicate()
		var skip: int = SKIP_COST
		if not stage.is_empty() and bool((stage[0] as Dictionary).get("keep", false)):
			skip = KEEP_SKIP_COST
		for lane: int in lanes:
			next_paths.append(paths[lane])
			next_costs[lane] = costs[lane] + skip
		for before: int in lanes:
			for option: Dictionary in stage:
				var changes: int = absi(int(option["lane"]) - before)
				var room: float = float(option["reach"]) - ROUTE_ARRIVE_M - clears[before]
				if changes > 0 and float(changes) * ROUTE_LANE_CHANGE_M > room:
					continue
				var cost: int = costs[before] + changes
				var exit: int = option["target"]
				if cost < next_costs[exit]:
					next_costs[exit] = cost
					var path: Array = paths[before].duplicate()
					path.append(option)
					next_paths[exit] = path
					next_clears[exit] = maxf(clears[before], float(option["clearance"]) + 0.5)
		costs = next_costs
		paths = next_paths
		clears = next_clears
	var best: int = 0
	for lane: int in lanes:
		if costs[lane] < costs[best]:
			best = lane
	var steps: Array[Dictionary] = []
	for option: Dictionary in paths[best]:
		steps.append(option.duplicate())
	for index: int in steps.size():
		var step: Dictionary = steps[index]
		var dodge: bool = int(step["type"]) == Step.DODGE
		step["e"] = dodge
		var chained: bool = false
		if dodge and index + 1 < steps.size():
			var after: Dictionary = steps[index + 1]
			chained = (int(after["type"]) == Step.DODGE and float(after["clearance"])
					- float(step["clearance"]) <= _flow.powerstep_chain_gap_seconds
					* _params.base_speed - CHAIN_MARGIN_M)
		step["chain"] = chained
	return steps


## The options of the plan by row on the main route between `entry_s` and `exit_s`: the
## opportunities of one row (the row of their first proxy) and each lane of the marked drop;
## ordered by the first approach trigger of the row.
func _stages(entry_s: float, exit_s: float) -> Array[Array]:
	var by_row: Dictionary[float, Array] = {}
	var first: Dictionary[float, float] = {}
	if _course.opportunity_set == null:
		return []
	for opportunity: SkillOpportunity in _course.opportunity_set.opportunities:
		if opportunity.route_id != 0:
			continue
		var proxy: CollisionProxy = _proxy_of(opportunity.proxy_ids[0])
		if (proxy == null or RaceCourse.reach_start(proxy) < entry_s
				or opportunity.clearance_s > exit_s):
			continue
		var row: float = 0.5 * (proxy.s_min + proxy.s_max)
		if not by_row.has(row):
			by_row[row] = []
			first[row] = INF
		first[row] = minf(first[row], opportunity.approach_s)
		for lane: int in opportunity.lanes:
			var targets: Array[int] = [lane]
			if opportunity.action == SkillOpportunity.Action.DODGE:
				targets = []
				for target: int in opportunity.target_lanes:
					if absi(target - lane) == 1:
						targets.append(target)
			for target: int in targets:
				by_row[row].append({
					"type": Step.SLIDE if opportunity.action == SkillOpportunity.Action.SLIDE
							else Step.DODGE,
					"id": opportunity.id, "lane": lane, "target": target,
					"reach": RaceCourse.reach_start(proxy), "clearance": opportunity.clearance_s,
					"opportunity": opportunity, "proxy": proxy,
				})
	if _launch != null and _launch.ramp.start_s >= entry_s and _launch.landing_end_s < exit_s:
		var key: float = _launch.ramp.start_s
		by_row[key] = []
		for lane: int in _ramp_lanes:
			if _launch.landing_lanes.has(lane):
				by_row[key].append({
					"type": Step.LAUNCH, "id": _launch.trick_id(), "lane": lane, "target": lane,
					"reach": _launch.ramp.start_s, "clearance": _launch.landing_end_s,
				})
		first[key] = _launch.ramp.start_s - ROUTE_ARRIVE_M
	if is_skilled():
		for index: int in _course.connectors.size():
			var fork: RouteConnector = _course.connectors[index]
			if (fork.kind != RouteConnector.Kind.FORK or fork.from_route != 0
					or _fork_lanes.has(index) or fork.from_s <= entry_s or fork.from_s >= exit_s):
				continue
			by_row[fork.from_s] = []
			for lane: int in _route_lanes[0]:
				if not fork.from_lanes.has(lane):
					by_row[fork.from_s].append({"type": Step.LANE, "id": index, "lane": lane,
							"target": lane, "reach": fork.from_s, "clearance": fork.from_s,
							"keep": true})
			first[fork.from_s] = fork.from_s - ROUTE_ARRIVE_M
	var rows: Array = by_row.keys()
	rows.sort_custom(func(a: float, b: float) -> bool:
		return first[a] < first[b] if first[a] != first[b] else a < b)
	var stages: Array[Array] = []
	for row: float in rows:
		var options: Array = by_row[row]
		options.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a["id"]) != int(b["id"]):
				return int(a["id"]) < int(b["id"])
			if int(a["lane"]) != int(b["lane"]):
				return int(a["lane"]) < int(b["lane"])
			return int(a["target"]) < int(b["target"]))
		stages.append(options)
	return stages


func _proxy_of(proxy_id: int) -> CollisionProxy:
	for list: Array in _hazards:
		for hazard: Dictionary in list:
			if int(hazard["id"]) == proxy_id:
				return hazard["proxy"]
	return null


## The jump at the technical fork (see the head of the file): the crossing tick lies
## `floor(window / 2)` ticks after the take-off of this tick.
func _transition_jump(motion: MotionState) -> int:
	var fork: RouteConnector = _technical_fork
	if (fork == null or not _rides_branch() or motion.route_id != fork.from_route
			or motion.s >= fork.from_s or not fork.from_lanes.has(motion.lane_to)
			or motion.is_changing_lane()):
		return 0
	if motion.mode != MotionState.Mode.GROUNDED and motion.mode != MotionState.Mode.SLIDING:
		return 0
	var step: float = motion.forward_speed * _params.tick_seconds
	if step <= 0.0:
		return 0
	var window: int = _config.seconds_to_ticks(fork.transition_window_seconds)
	var ahead: int = ceili((fork.from_s - motion.s) / step) - 1
	return InputFrame.JUMP if ahead == floori(0.5 * float(window)) else 0


## On a branch, not on a rail: the safe answers, the lane of the next rail and the jump on to it.
func _decide_branch(motion: MotionState, speed: float) -> int:
	var bits: int = _answer_ahead(motion, speed, PackedInt32Array(), false)
	if bits != 0 or motion.is_changing_lane() or motion.mode != MotionState.Mode.GROUNDED:
		return bits
	var rail: GrindRail = _next_rail(motion)
	if rail == null:
		return 0
	var lane: int = motion.lane_to
	if lane != rail.lane:
		var toward: int = lane + (1 if rail.lane > lane else -1)
		if _is_free(motion.route_id, toward, motion.s, rail.entry_s, false):
			return _lane_bits(lane, toward)
		return 0
	var step: float = motion.forward_speed * _params.tick_seconds
	var snap: float = motion.s + step * float(_snap_ticks(rail))
	if (snap >= rail.entry_s - 0.5 * step
			and snap <= rail.entry_s + rail.entry_s_tolerance_m - step):
		return InputFrame.JUMP
	return 0


## The next rail that the pilot jumps on to on the route of the racer: its entry volume lies ahead.
func _next_rail(motion: MotionState) -> GrindRail:
	for rail: GrindRail in _jump_rails:
		if (rail.route_id == motion.route_id
				and rail.entry_s + rail.entry_s_tolerance_m > motion.s):
			return rail
	return null


## The ticks after the take-off of a jump from the surface at whose end the racer snaps on to
## `rail` (the test of `RailField.entry` on the samples of the jump, as the movement makes them).
func _snap_ticks(rail: GrindRail) -> int:
	var height: float = 0.0
	var vertical: float = _params.jump_speed
	var rail_height: float = rail.height_at(rail.entry_s)
	var tolerance: float = rail.entry_height_tolerance_m
	for ticks: int in range(1, 10 * _params.ticks_per_second):
		var start: float = height
		height += vertical * _params.tick_seconds - _params.gravity_height_step
		vertical -= _params.gravity_speed_step
		if (vertical <= 0.0 and start >= rail_height - tolerance
				and height <= rail_height + tolerance):
			return ticks
	return 0


## On a rail: the lane change of each planned transfer of the rail, once, in the middle of its
## window (`RailField.transfer`: the window holds the position at the start of the tick).
func _transfer_press(racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	for transfer: RailTransfer in _transfers:
		if transfer.from_rail_id != racer.grind.rail_id or _pressed_transfers.has(transfer.id):
			continue
		var from: GrindRail = _course.rail_of(transfer.from_rail_id)
		var to: GrindRail = _course.rail_of(transfer.to_rail_id)
		var step: float = motion.forward_speed * _params.tick_seconds
		var middle: float = transfer.at_s + 0.5 * transfer.window_length(from.speed_cap_mps)
		if motion.s >= middle - 0.5 * step:
			_pressed_transfers[transfer.id] = true
			return _lane_bits(from.lane, to.lane)
	return 0


## E: down from `margin` ticks before the press of a planned dodge (`_planned_press`), up again
## `margin` ticks after the tick in which its transition qualified, unless it chains.
func _track_e(race_tick: int, flow: FlowComponent) -> void:
	_last_tick = race_tick
	var chain: int = flow.powerstep.chain_count
	if chain > _last_chain and _held != 0 and _release_tick < 0:
		var step: Dictionary = _plan[_step] if _step < _plan.size() else {}
		var chained: bool = (not step.is_empty() and bool(step.get("chain", false))
				and int(step["type"]) == Step.DODGE)
		if not chained:
			_release_tick = race_tick + _margin
	_last_chain = chain
	if _release_tick >= 0 and race_tick >= _release_tick:
		_held = 0
		_release_tick = -1


## The press of one planned step, if its moment has come. `current` is false for the step after
## the current one: only a slide in the lane that this tick's dodge changes into is pressed early.
func _planned_press(step: Dictionary, current: bool, racing_tick: int, motion: MotionState,
		lane_after: int) -> int:
	if bool(step.get("pressed", false)):
		return 0
	var type: int = step["type"]
	if type == Step.LAUNCH or type == Step.LANE:
		return 0
	var opportunity: SkillOpportunity = step["opportunity"]
	var proxy: CollisionProxy = step["proxy"]
	var tick_step: float = motion.forward_speed * _params.tick_seconds
	if type == Step.SLIDE:
		if lane_after != int(step["lane"]) or motion.mode != MotionState.Mode.GROUNDED:
			return 0
		var last_slide: int = PerfectKit.last_safe(proxy, _params, _config, opportunity.action,
				motion.s, tick_step, racing_tick)
		var late: bool = (last_slide < 0 and lane_after != motion.lane_to
				and _slide_needed(proxy, motion.lane_to, motion.s, tick_step, 0))
		if not late and (last_slide < 0 or last_slide > _half_window):
			return 0
		step["pressed"] = true
		return InputFrame.SLIDE
	if not current or motion.lane_to != int(step["lane"]) or motion.is_changing_lane():
		return 0
	if motion.mode != MotionState.Mode.GROUNDED and motion.mode != MotionState.Mode.SLIDING:
		return 0
	var last: int = PerfectKit.last_safe(proxy, _params, _config, opportunity.action, motion.s,
			tick_step, racing_tick)
	if last < 0:
		return 0
	if bool(step["e"]) and last <= _half_window + _margin:
		_held = InputFrame.POWERSTEP
	if last > _half_window:
		return 0
	step["pressed"] = true
	return PerfectKit.press_of(opportunity, int(step["lane"]), int(step["target"]))


## The early slide of the Phase 02 skilled pilot: the current step is a dodge that is not pressed
## yet, the next one a slide in its target lane whose last safe initiation comes before that
## press, so the slide is pressed now, in the lane of the dodge, where it matches no opportunity.
func _early_slide(racing_tick: int, motion: MotionState) -> int:
	if (_step + 1 >= _plan.size() or motion.mode != MotionState.Mode.GROUNDED
			or motion.is_changing_lane()):
		return 0
	var dodge: Dictionary = _plan[_step]
	var slide: Dictionary = _plan[_step + 1]
	if (int(dodge["type"]) != Step.DODGE or int(slide["type"]) != Step.SLIDE
			or bool(dodge.get("pressed", false)) or bool(slide.get("pressed", false))
			or int(slide["lane"]) != int(dodge["target"])
			or motion.lane_to != int(dodge["lane"])):
		return 0
	var sign: CollisionProxy = slide["proxy"]
	var tick_step: float = motion.forward_speed * _params.tick_seconds
	var last: int = PerfectKit.last_safe(dodge["proxy"], _params, _config,
			(dodge["opportunity"] as SkillOpportunity).action, motion.s, tick_step, racing_tick)
	if last <= _half_window or last > _half_window + _margin:
		return 0
	var delay: int = last - _half_window
	var last_slide: int = PerfectKit.last_safe(sign, _params, _config,
			(slide["opportunity"] as SkillOpportunity).action, motion.s, tick_step, racing_tick)
	if last_slide >= delay or not _slide_needed(sign, motion.lane_to, motion.s, tick_step, delay):
		return 0
	slide["pressed"] = true
	return InputFrame.SLIDE


## As in the Phase 02 skilled pilot: true if a racer that is not low and starts a lane change from
## `from_lane` into the lane of the sign `delay` ticks later would meet the sign, or pass it by
## less than `margin` ticks.
func _slide_needed(sign: CollisionProxy, from_lane: int, s: float, step: float,
		delay: int) -> bool:
	if step <= 0.0:
		return true
	var centre: float = 0.5 * (sign.lateral_min + sign.lateral_max)
	var gap: float = (absf(_params.lane_center(from_lane) - centre)
			- 0.5 * (sign.lateral_max - sign.lateral_min) - 0.5 * _params.racer_width)
	var lateral_ticks: float = (maxf(gap, 0.0) / _params.lane_width
			* float(_params.lane_change_ticks))
	var rear_clear_ticks: float = ((RaceCourse.reach_end(sign) + 0.5 * _params.racer_length - s)
			/ step - float(delay))
	return lateral_ticks < rear_clear_ticks + float(_margin)


## A planned step is done once the rear of the racer is past its clearance and its lane change
## has completed; the drop once the racer is down again beyond the ramp.
func _is_done(step: Dictionary, racer: RacerState, rear: float) -> bool:
	var motion: MotionState = racer.motion
	if int(step["type"]) == Step.LAUNCH:
		return (_launch_seen and not racer.launch.is_open()
				and motion.mode != MotionState.Mode.AIRBORNE) or rear >= float(step["clearance"])
	return rear >= float(step["clearance"]) and not motion.is_changing_lane()


## JUMP_CONTEXT in the middle of the trick window and of the landing window of the open launch.
func _launch_presses(race_tick: int, racer: RacerState) -> int:
	var launch: LaunchState = racer.launch
	if not launch.is_open() or _launch == null:
		return 0
	if not _launch_seen:
		_launch_seen = true
		var take_off: int = launch.take_off_tick
		var offset: int = _config.seconds_to_ticks(_launch.trick_offset_seconds)
		var trick: int = _config.seconds_to_ticks(_flow.trick_window_seconds)
		var landing: int = _config.seconds_to_ticks(_flow.landing_window_seconds)
		var contact: int = LaunchKit.contact_tick(_params, take_off, racer.motion.height,
				racer.motion.vertical_speed)
		_trick_tick = take_off + offset + floori(0.5 * float(trick))
		_landing_tick = contact - floori(0.5 * float(landing))
	if race_tick == _trick_tick or race_tick == _landing_tick:
		return InputFrame.JUMP_CONTEXT
	return 0


## One lane change towards the lane of the current step, once the lane is free up to its hazard
## (a lane on the way: for `CROSS_SECONDS`). None while E is held, except inside a chain.
func _transit(motion: MotionState, speed: float) -> int:
	if _step >= _plan.size() or motion.is_changing_lane():
		return 0
	if motion.mode != MotionState.Mode.GROUNDED and motion.mode != MotionState.Mode.SLIDING:
		return 0
	var step: Dictionary = _plan[_step]
	var lane: int = motion.lane_to
	var target: int = step["lane"]
	if lane == target or bool(step.get("pressed", false)):
		return 0
	if _held != 0:
		var previous: Dictionary = _plan[_step - 1] if _step > 0 else {}
		if previous.is_empty() or not bool(previous.get("chain", false)):
			return 0
	var toward: int = lane + (1 if target > lane else -1)
	var own: PackedInt32Array = PackedInt32Array()
	var type: int = step["type"]
	if type == Step.SLIDE or type == Step.DODGE:
		own = (step["opportunity"] as SkillOpportunity).proxy_ids
	if not _is_free(0, target, motion.s, float(step["reach"]), false, own):
		return 0
	for between: int in range(toward, target, 1 if target > lane else -1):
		if not _is_free(0, between, motion.s, motion.s + speed * CROSS_SECONDS, false):
			return 0
	return _lane_bits(lane, toward)


## BOOST `margin` ticks after it became legal, outside the quiet spans (see the head of the file).
func _boost(race_tick: int, motion: MotionState, flow: FlowComponent) -> int:
	var legal: bool = (flow.meter >= _flow.boost_threshold_flow
			and flow.boost.kind == BoostState.Kind.NONE and flow.boost.cooldown_ticks_left == 0
			and motion.recovery_ticks_left == 0 and flow.powerstep.turbo_tier == 0
			and not _is_quiet(motion))
	if not legal:
		_legal_since = -1
		return 0
	if _legal_since < 0:
		_legal_since = race_tick
	if race_tick < _legal_since + _margin:
		return 0
	_legal_since = -1
	return InputFrame.BOOST


func _is_quiet(motion: MotionState) -> bool:
	for span: Dictionary in _quiet:
		if (int(span["route"]) == motion.route_id and motion.s >= float(span["from_s"])
				and motion.s <= float(span["to_s"])):
			return true
	return false


## The safe answer to the first proxy ahead in the lane of the racer on its route that is not in
## `skip`, not ignored and not answered (see the head of the file).
func _answer_ahead(motion: MotionState, speed: float, skip: PackedInt32Array,
		safe: bool) -> int:
	var lane: int = motion.lane_to
	var front: float = motion.s + 0.5 * _params.racer_length
	var rear: float = motion.s - 0.5 * _params.racer_length
	for hazard: Dictionary in _hazards[motion.route_id]:
		var id: int = hazard["id"]
		if (int(hazard["lane"]) != lane or float(hazard["end"]) <= rear or skip.has(id)
				or _answered.has(id) or _ignored.has(id)):
			continue
		var kind_tag: StringName = hazard["kind"]
		if kind_tag == CollisionProxy.TAG_BLOCKS:
			if float(hazard["start"]) - front > speed * DODGE_LEAD_SECONDS:
				return 0
			if motion.is_changing_lane():
				return 0
			var target: int = _nearest_free_lane(motion, speed, safe)
			return _lane_bits(lane, target) if target >= 0 else 0
		var lead: float = SLIDE_LEAD_SECONDS
		if kind_tag != CollisionProxy.TAG_OVERHEAD:
			lead = JUMP_LEAD_SECONDS
		if float(hazard["center"]) - motion.s > speed * lead:
			return 0
		if motion.mode != MotionState.Mode.GROUNDED:
			return 0
		_answered[id] = true
		return InputFrame.SLIDE if kind_tag == CollisionProxy.TAG_OVERHEAD else InputFrame.JUMP
	return 0


## True if `lane` exists on `route_id` and no proxy of that route outside `skip` stands in it from
## `BEHIND_M` behind `s` to `until_s`; for a safe kind the ramp lanes are closed near the drop.
func _is_free(route_id: int, lane: int, s: float, until_s: float, safe: bool,
		skip: PackedInt32Array = PackedInt32Array()) -> bool:
	if lane < 0 or lane >= _route_lanes[route_id]:
		return false
	if (safe and route_id == 0 and _ramp_lanes.has(lane) and s - BEHIND_M < _ramp_to
			and until_s > _ramp_from):
		return false
	for hazard: Dictionary in _hazards[route_id]:
		if (int(hazard["lane"]) == lane and not skip.has(int(hazard["id"]))
				and float(hazard["end"]) > s - BEHIND_M and float(hazard["start"]) < until_s):
			return false
	return true


## The nearest lane that is free for `ENTER_SECONDS`, every lane on the way free for
## `CROSS_SECONDS`: first among the lanes of the zone that governs the racer, then any; of two at
## one distance the one towards the zone, then the lower one. -1 if there is none.
func _nearest_free_lane(motion: MotionState, speed: float, safe: bool) -> int:
	var route_id: int = motion.route_id
	var lane: int = motion.lane_to
	var s: float = motion.s
	var zone: Dictionary = _zone_at(route_id, s, speed)
	var allowed: PackedInt32Array = zone.get("lanes", PackedInt32Array())
	var goal: int = _nearest_of(allowed, lane) if not allowed.is_empty() else lane
	var first_side: int = 1 if goal > lane else -1
	for round_index: int in 2:
		if round_index == 1 and allowed.is_empty():
			break
		for distance: int in range(1, _route_lanes[route_id]):
			for side: int in [first_side, -first_side]:
				var candidate: int = lane + side * distance
				if round_index == 0 and not allowed.is_empty() and not allowed.has(candidate):
					continue
				if not _is_free(route_id, candidate, s, s + speed * ENTER_SECONDS, safe):
					continue
				var crossable: bool = true
				for between: int in range(1, distance):
					crossable = crossable and _is_free(route_id, lane + side * between, s,
							s + speed * CROSS_SECONDS, safe)
				if crossable:
					return candidate
	return -1


func _lane_bits(from: int, to: int) -> int:
	return InputFrame.LANE_RIGHT if to > from else InputFrame.LANE_LEFT
