class_name TraversalRules
extends RefCounted
## The rules of docs/plans/PHASE_03.md section 4.3 that the reachability checker does not prove
## row by row (task 03-traversal-validation; docs/TRACK_SEGMENT_GUIDE.md section 10): the widths
## of the authored windows (I3), the rails and the technical connectors (I5) and the placement of
## the recovery anchors (I6). Every refusal is a named reason in `problems`; every thing checked
## leaves a line in `facts`. Layer S: no node, no clock, no file. Its probes move with
## `TraversalProbe`, the movement and collision code of the race.
##
## - I3: a window kept in seconds (perfect, trick, landing, route transition, rail transfer)
##   needs a positive value, which `SimulationConfig.seconds_to_ticks` turns into at least one
##   tick; a window along the route (the stretch of a rail transfer, the entry volume of a rail)
##   must hold at least that many ticks for a racer at its fastest speed: the transfer its
##   seconds at the speed cap of the rail it leaves, the entry one tick at the speed cap.
## - I5: from a free racer in the lane of a rail, a baseline jump snaps on to it; from a racer on
##   the rail that a transfer leaves, a lane press in the first and in the last tick of its window
##   puts it on the other rail before that rail ends, and a press one tick before or after the
##   window is missed; a racer at the end of a rail lands on a surface or falls into the recovery
##   of rule I6, never into a hit; no solid proxy stands in the clearance above a rail; a
##   technical connector leaves a route that goes on past it.
## - I6: every gap of every route has an anchor of that route at or behind it that a racer of
##   the stage of the gap may use (`RouteGraph.anchor_usable`), and every anchor can be used by a
##   racer of the stage in which it lies.

## A window along the route holds a tick if it is this close to holding it.
const TICK_EPSILON: float = 0.000001
## Ticks that a rail probe is followed beyond its event before it counts as lost.
const SETTLE_LIMIT_SECONDS: float = 4.0

## Every reason why a rule does not hold; empty when all hold.
var problems: PackedStringArray = PackedStringArray()
## One entry per thing checked: "rule", "name" and what was found.
var facts: Array[Dictionary] = []

var _probe: TraversalProbe = null
var _course: RaceCourse = null
var _params: MovementParams = null
var _simulation: SimulationConfig = null
var _flow: FlowConfig = null
var _graph: RouteGraph = null


func _init(course: RaceCourse, movement: MovementConfig, simulation: SimulationConfig,
		flow: FlowConfig = null) -> void:
	_course = course
	_simulation = simulation
	_flow = flow if flow != null else FlowConfig.new()
	_probe = TraversalProbe.new(course, movement, simulation, _flow)
	_params = _probe.params
	_graph = RouteGraph.new(course)


func get_probe() -> TraversalProbe:
	return _probe


## Checks every rule. `checker` (of the same course and tunables, after `check()`) gives where
## the reachable set is free: a rail entry must be reachable by a jump from there.
func check(checker: TraversalChecker = null) -> void:
	problems = PackedStringArray()
	facts = []
	_check_seconds_windows()
	_check_route_windows()
	_check_rail_entries(checker)
	_check_transfers()
	_check_rail_exits()
	_check_clearances()
	_check_technical_connectors()
	_check_anchors()


## The ticks of a window of `seconds` at the rate of the race: nearest tick, at least one.
func window_ticks(seconds: float) -> int:
	return _simulation.seconds_to_ticks(seconds)


## The ticks of a racer at `speed` inside a stretch of `length` metres along the route, at the
## least: a stretch of n ticks of travel holds n tick positions whatever the phase.
func stretch_ticks(length: float, speed: float) -> int:
	if speed <= 0.0:
		return 0
	return floori(length / (speed * _params.tick_seconds) + TICK_EPSILON)


func _check_seconds_windows() -> void:
	var windows: Array[Array] = []
	if _course.opportunity_set != null:
		if not _course.opportunity_set.opportunities.is_empty():
			windows.append(["perfect", "the perfect window", _flow.perfect_window_seconds])
		if not _course.opportunity_set.launches.is_empty():
			windows.append(["trick", "the trick window", _flow.trick_window_seconds])
			windows.append(["landing", "the landing window", _flow.landing_window_seconds])
	for connector: RouteConnector in _course.connectors:
		if connector != null and connector.technical:
			windows.append(["transition", "the window of route transition %d"
					% connector.transition_id, connector.transition_window_seconds])
	for transfer: RailTransfer in _course.rail_transfers:
		if transfer != null:
			windows.append(["transfer", "the window of transfer %d" % transfer.id,
					transfer.window_seconds])
	for window: Array in windows:
		var seconds: float = window[2]
		var ticks: int = window_ticks(seconds) if is_finite(seconds) and seconds > 0.0 else 0
		facts.append({"rule": "I3", "name": window[1], "kind": window[0], "seconds": seconds,
				"ticks": ticks})
		if ticks <= 0:
			problems.append("I3: %s is zero ticks wide: %s s" % [window[1], seconds])


func _check_route_windows() -> void:
	var rails: RailField = _probe.integrator.get_rails()
	if rails == null:
		return
	for index: int in rails.rail_count():
		var rail: GrindRail = _course.rail_of(rails.id_at(index))
		if rail == null:
			continue
		var ticks: int = stretch_ticks(2.0 * rail.entry_s_tolerance_m, _params.speed_cap)
		facts.append({"rule": "I3", "name": "the entry of rail %d" % rail.id, "kind": "entry",
				"metres": 2.0 * rail.entry_s_tolerance_m, "ticks": ticks})
		if ticks < 1:
			problems.append("I3: the entry window of rail %d is zero ticks wide at %s m/s"
					% [rail.id, _params.speed_cap])
	for index: int in rails.transfer_count():
		var length: float = rails.transfer_closes_at(index) - rails.transfer_opens_at(index)
		var cap: float = rails.speed_cap_at(rails.transfer_from_at(index))
		var transfer: RailTransfer = _transfer_of(rails.transfer_id_at(index))
		var needed: int = window_ticks(transfer.window_seconds) if transfer != null else 1
		var ticks: int = stretch_ticks(length, cap)
		facts.append({"rule": "I3", "name": "the stretch of transfer %d"
				% rails.transfer_id_at(index), "kind": "transfer_stretch", "metres": length,
				"ticks": ticks, "needed": needed})
		if ticks < 1:
			problems.append("I3: the window of transfer %d is zero ticks wide at %s m/s"
					% [rails.transfer_id_at(index), cap])
		elif ticks < needed:
			problems.append("I3: the window of transfer %d holds %d ticks at %s m/s, less than %d"
					% [rails.transfer_id_at(index), ticks, cap, needed])


## I5: a baseline jump from a free racer in the lane of each rail snaps on to it.
func _check_rail_entries(checker: TraversalChecker) -> void:
	var rails: RailField = _probe.integrator.get_rails()
	if rails == null:
		return
	var travel: float = _probe.travel()
	var reach: float = float(_params.jump_air_ticks) * travel
	for index: int in rails.rail_count():
		var rail: GrindRail = _course.rail_of(rails.id_at(index))
		if rail == null:
			continue
		var route: int = rails.route_at(index)
		var latest: float = rail.entry_s + rail.entry_s_tolerance_m
		# The racer starts free in the lane of the rail a jump and a metre before the entry
		# volume, or where the reachable set is free if that is later, and meets on its way
		# whatever stands in its lane.
		var from_s: float = maxf(0.0, rail.entry_s - rail.entry_s_tolerance_m - reach - 1.0)
		if checker != null:
			from_s = maxf(from_s, checker.free_from(route, from_s))
		# The first trigger tried is the one whose jump comes down through the height of the rail
		# at its entry (a snap needs a racer that is not rising); then the ones beside it, one
		# tick of travel further each time.
		var ideal: float = rail.entry_s - float(_fall_ticks(rails.height_at(index,
				rail.entry_s))) * travel
		var trigger: float = NAN
		var tried: int = 0
		var count: int = ceili((latest - from_s) / travel) + 1
		for step: int in 2 * count + 1:
			var candidate: float = ideal + float((step + 1) / 2) * travel * (
					1.0 if step % 2 == 1 else -1.0)
			if candidate < from_s or candidate > latest:
				continue
			tried += 1
			if _snaps(index, route, rails.lane_at(index), from_s, candidate, latest + travel):
				trigger = candidate
				break
		facts.append({"rule": "I5", "name": "the entry of rail %d" % rail.id, "kind": "entry",
				"from_s": from_s, "trigger_s": trigger, "tried": tried,
				"reached": not is_nan(trigger)})
		if is_nan(trigger):
			problems.append(("I5: the entry of rail %d at %.2f m is out of the reach of a baseline"
					+ " jump at %s m/s from a free racer in lane %d") % [rail.id, rail.entry_s,
					_params.base_speed, rails.lane_at(index)])


## The ticks after the press of a jump on open ground until the racer comes down to `height` or
## lower; half the air time if it never rises above it.
func _fall_ticks(height: float) -> int:
	var free: MovementIntegrator = MovementIntegrator.new(_params)
	var input: InputFrame = InputFrame.new()
	var state: MotionState = MotionState.new()
	state.reset_to_lane(0, _params.lane_center(0))
	state.forward_speed = _params.base_speed
	for tick: int in _params.jump_air_ticks:
		input.tick = tick
		input.pressed = InputFrame.JUMP if tick == 0 else 0
		free.step(state, input, 1.0, null)
		_probe.steps += 1
		if state.vertical_speed <= 0.0 and state.height <= height:
			return tick + 1
	return _params.jump_air_ticks / 2


## True if a free racer in `lane` from `from_s` that presses JUMP from `trigger` on until it jumps
## snaps on to the rail at `index` before `until`, without a hit.
func _snaps(index: int, route: int, lane: int, from_s: float, trigger: float,
		until: float) -> bool:
	var racer: TraversalProbe.Racer = _probe.free_racer(route, lane, from_s, _params.base_speed)
	var jumped: bool = false
	var limit: int = ceili((until - from_s) / _probe.travel()) + _params.jump_air_ticks + 4
	for tick: int in limit:
		var bits: int = InputFrame.JUMP if not jumped and racer.motion.s >= trigger else 0
		var events: int = _probe.step(racer, bits)
		jumped = jumped or (events & MovementIntegrator.JUMP_STARTED) != 0
		if (events & TraversalProbe.HARM) != 0 or racer.motion.route_id != route:
			return false
		if (events & MovementIntegrator.GRIND_STARTED) != 0:
			return racer.grind.rail_id == _probe.integrator.get_rails().id_at(index)
		if racer.motion.s > until and racer.motion.mode == MotionState.Mode.GROUNDED:
			return false
	return false


## I5 and I3: a lane press towards the other rail in the first and in the last tick of the window
## of each transfer puts a racer on that rail before it ends; one tick before or after is missed.
func _check_transfers() -> void:
	var rails: RailField = _probe.integrator.get_rails()
	if rails == null:
		return
	for index: int in rails.transfer_count():
		var from: int = rails.transfer_from_at(index)
		var target: int = rails.transfer_target_at(index)
		var id: int = rails.transfer_id_at(index)
		var bits: int = (InputFrame.LANE_RIGHT if rails.transfer_direction_at(index) > 0
				else InputFrame.LANE_LEFT)
		var opens: float = rails.transfer_opens_at(index)
		var closes: float = rails.transfer_closes_at(index)
		var rider: TraversalProbe.Racer = _probe.rail_racer(from, maxf(rails.start_s_at(from),
				opens - 3.0 * _probe.travel()))
		# The states of the rider at the start of each tick from before the window to beyond it.
		var states: Array[TraversalProbe.Racer] = []
		while rider.motion.s < closes + 2.0 * _probe.travel() and states.size() < 100000:
			states.append(rider.duplicate_racer())
			if (_probe.step(rider, 0) & TraversalProbe.HARM) != 0 or not rider.grind.is_grinding():
				break
		var inside: PackedInt32Array = PackedInt32Array()
		for tick: int in states.size():
			if states[tick].motion.s >= opens and states[tick].motion.s < closes:
				inside.append(tick)
		var reached: PackedStringArray = PackedStringArray()
		if inside.is_empty():
			problems.append("I5: no tick of a racer on rail %d lies inside the window of %s"
					% [rails.id_at(from), "transfer %d" % id])
			continue
		for tick: int in [inside[0], inside[inside.size() - 1]]:
			var outcome: String = _transfer_outcome(states[tick], bits, target)
			reached.append(outcome)
			if outcome != "transferred":
				problems.append(("I5: transfer %d needs a lane change faster than %.2f s: a press"
						+ " at %.2f m %s") % [id, _params.lane_change_ticks * _params.tick_seconds,
						states[tick].motion.s, outcome])
		for tick: int in [inside[0] - 1, inside[inside.size() - 1] + 1]:
			if tick < 0 or tick >= states.size():
				continue
			var outcome: String = _transfer_outcome(states[tick], bits, target)
			reached.append(outcome)
			if outcome != "missed":
				problems.append("I3: a press at %.2f m outside the window of transfer %d %s"
						% [states[tick].motion.s, id, outcome])
		facts.append({"rule": "I5", "name": "transfer %d" % id, "kind": "transfer",
				"window_ticks": inside.size(), "outcomes": reached})


## What a lane press `bits` of a racer in the state `state` does: "transferred" (on the rail at
## `target` before it ends, without a hit), "missed" (still on its rail), or what went wrong.
func _transfer_outcome(state: TraversalProbe.Racer, bits: int, target: int) -> String:
	var racer: TraversalProbe.Racer = state.duplicate_racer()
	var rails: RailField = _probe.integrator.get_rails()
	var events: int = _probe.step(racer, bits)
	if (events & TraversalProbe.HARM) != 0:
		return "meets a hit"
	if (events & MovementIntegrator.TRANSFER_MISSED) != 0:
		return "missed" if racer.grind.is_grinding() else "leaves the rail"
	if (events & MovementIntegrator.TRANSFER_STARTED) == 0:
		return "starts no transfer"
	for tick: int in 4 * _params.lane_change_ticks:
		events = _probe.step(racer, 0)
		if (events & TraversalProbe.HARM) != 0:
			return "meets a hit"
		if (events & MovementIntegrator.GRIND_TRANSFERRED) != 0:
			if (racer.grind.rail_id == rails.id_at(target)
					and racer.motion.s < rails.end_s_at(target)):
				return "transferred"
			return "ends at %.2f m, beyond the end of rail %d at %.2f m" % [racer.motion.s,
					rails.id_at(target), rails.end_s_at(target)]
		if not racer.grind.is_grinding():
			return "leaves the rails at %.2f m" % racer.motion.s
	return "never ends its transfer"


## I5: a racer at the designated end of each rail lands on a surface, or falls into a recovery;
## it is never hit.
func _check_rail_exits() -> void:
	var rails: RailField = _probe.integrator.get_rails()
	if rails == null:
		return
	for index: int in rails.rail_count():
		var end_s: float = rails.end_s_at(index)
		var racer: TraversalProbe.Racer = _probe.rail_racer(index, maxf(rails.start_s_at(index),
				end_s - 3.0 * _probe.travel()))
		var outcome: String = "lands"
		for tick: int in ceili(SETTLE_LIMIT_SECONDS * float(_params.ticks_per_second)):
			var events: int = _probe.step(racer, 0)
			if (events & (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR)) != 0:
				outcome = "is hit"
				break
			if (events & MovementIntegrator.FELL) != 0:
				outcome = "falls"
				break
			if racer.motion.s > end_s and _probe.is_settled(racer):
				break
			if tick + 1 == ceili(SETTLE_LIMIT_SECONDS * float(_params.ticks_per_second)):
				outcome = "never lands"
		facts.append({"rule": "I5", "name": "the end of rail %d" % rails.id_at(index),
				"kind": "exit", "outcome": outcome})
		if outcome == "is hit" or outcome == "never lands":
			problems.append("I5: a racer at the end of rail %d at %.2f m %s" % [rails.id_at(index),
					end_s, outcome])


## I5: no solid proxy reaches into the clearance above a rail where a racer on it passes.
func _check_clearances() -> void:
	var half_width: float = 0.5 * _params.racer_width
	for rail: GrindRail in _course.rails:
		if rail == null:
			continue
		var lateral: float = _course.lane_center_on(rail.route_id, rail.lane)
		for proxy: CollisionProxy in _probe.proxies:
			if (proxy.route_id != rail.route_id or proxy.is_gap()
					or RaceCourse.reach_end(proxy) < rail.start_s
					or RaceCourse.reach_start(proxy) > rail.end_s
					or proxy.lateral_max <= lateral - half_width
					or proxy.lateral_min >= lateral + half_width):
				continue
			var heights: Vector2 = rail.height_range(maxf(rail.start_s,
					RaceCourse.reach_start(proxy)), minf(rail.end_s, RaceCourse.reach_end(proxy)))
			if (proxy.height_max > heights.x
					and proxy.height_min < heights.y + rail.required_clearance_m):
				problems.append("I5: proxy %d stands in the clearance of rail %d" % [proxy.id,
						rail.id])
		facts.append({"rule": "I5", "name": "the clearance of rail %d" % rail.id,
				"kind": "clearance", "metres": rail.required_clearance_m})


## I5: every technical connector leaves a route that goes on beyond it, to a connector that is not
## technical or to the finish: the baseline alternative (03 "All mandatory access points have
## baseline alternative").
func _check_technical_connectors() -> void:
	for connector: RouteConnector in _course.connectors:
		if connector == null or not connector.technical:
			continue
		var route: int = connector.from_route
		var goes_on: bool = route == 0 and connector.from_s < _course.finish_s
		for other: RouteConnector in _course.connectors:
			if (other != null and other != connector and not other.technical
					and other.from_route == route and other.from_s > connector.from_s
					and other.kind != RouteConnector.Kind.FORK):
				goes_on = true
		facts.append({"rule": "I5", "name": "route transition %d" % connector.transition_id,
				"kind": "technical", "alternative": goes_on})
		if not goes_on:
			problems.append("I5: technical connector %d has no baseline alternative: route %d"
					% [connector.transition_id, route] + " does not go on beyond it")


## I6: the anchors that serve the gaps, and the stage in which each anchor may be used.
func _check_anchors() -> void:
	for proxy: CollisionProxy in _probe.proxies:
		if not proxy.is_gap():
			continue
		var route: int = proxy.route_id
		var at_s: float = RaceCourse.reach_start(proxy)
		var stage: int = _graph.stage_at(route, at_s)
		var served: float = -INF
		for anchor: RecoveryAnchor in _course.anchors:
			if (anchor != null and anchor.route_id == route and anchor.s <= at_s
					and _graph.anchor_usable(anchor, stage)):
				served = maxf(served, anchor.s)
		facts.append({"rule": "I6", "name": "the gap %d" % proxy.id, "kind": "gap",
				"route": route, "s": at_s, "stage": stage, "anchor_s": served})
		if served == -INF:
			problems.append("I6: no anchor of route %d that stage %d may use lies at or behind the"
					% [route, stage] + " gap %d at %.2f m" % [proxy.id, at_s])
	for anchor: RecoveryAnchor in _course.anchors:
		if anchor == null:
			continue
		var stage: int = _graph.stage_at(anchor.route_id, anchor.s)
		if stage >= _graph.stage_count() or not _graph.anchor_usable(anchor, stage):
			problems.append("I6: the anchor at %.2f m of route %d lies beyond the gate of stage %d"
					% [anchor.s, anchor.route_id, mini(stage, _graph.stage_count() - 1)])


func _transfer_of(id: int) -> RailTransfer:
	for transfer: RailTransfer in _course.rail_transfers:
		if transfer != null and transfer.id == id:
			return transfer
	return null
