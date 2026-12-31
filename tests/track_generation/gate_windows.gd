extends RefCounted
## The placed windows of the checkpoint guards (task 03-traversal-validation; docs/plans/PHASE_03.md
## section 4.2): short stretches of a race in which each of four racers is put just before a thing
## that rules C1 to C5 and C7 are about, and runs over it as its plan says, with the gate judge
## (tests/track_generation/gate_judge.gd) watching every tick. A whole race over every route of
## the Phase 03 course lasts about a minute and costs about half a second at 120 ticks per second;
## a window lasts a fraction of a second, so every gate, connector, rail and gap of each of the 36
## configurations fits into the default run. Used by tests/track_generation/
## test_checkpoint_guards.gd and by the tool tests/track_generation/traversal_guards.gd.
## Bound by path: `preload("res://tests/track_generation/gate_windows.gd")`.
##
## The placements of a course (`placements_of`), each one racer:
## - `gate`: in the stage of a gate of a route, `LEAD_M` before it, in a lane that no proxy reaches
##   on the way: it crosses the gate. `later_gate`: the same racer one stage behind, for which the
##   gate is a later one. `other_gate`: on route 0 where a branch has a gate, which is not its own.
## - `connector`: before the point of each connector, in a lane that it takes. `outside_fork`:
##   beside a fork, in a lane that it does not take. `merge_tie`: two racers that reach a merge or
##   a drop in one tick, one from the branch and one on the route that it joins.
## - `hit`: before a solid proxy of each route in its lane. `fall`: before each gap in its lane.
## - `rail_gate`: on a rail before a gate under it. `rail_exit`: on a rail before its end.
##   `rail_entry`: free in the lane of a rail, jumping where the rules (`TraversalRules`) found a
##   snap. `hop`: on a rail, jumping off it. `transfer`: on the rail that a transfer leaves, with a
##   lane press where its window opens.
## - `random`: at a seeded random place of a random route, pressing seeded random inputs
##   (`guard_fuzz_kit.gd` `random_press`, with Shift (BOOST) and E (POWERSTEP) among its actions,
##   and the hold of E turned over one tick in ten): the small sample of rule C6 in the default
##   run.
## Every window starts from the state of the race after its countdown, so no window inherits the
## FLOW, the stage or the finish of another; a racer of the race that no placement uses stays on
## the grid and is judged as well.

const Judge := preload("res://tests/track_generation/gate_judge.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const Fuzz := preload("res://tests/flow/guard_fuzz_kit.gd")

const SLOTS: int = 4
## Metres before its target at which a racer is placed: no whole number of ticks of travel at
## 12 or 18 m/s and 60 or 120 ticks per second (0.1, 0.15, 0.2 or 0.3 m), so no crossing falls on
## a tick boundary; more than the clearance of 1 m that gates and connector ends keep.
const LEAD_M: float = 1.15
## Metres that a racer runs beyond its target before the window ends.
const AFTER_M: float = 0.4
## Metres between the front of a racer and the proxy that it is to hit, or the edge of its gap.
const HIT_LEAD_M: float = 0.55
## A margin of the clear lane test, in metres.
const MARGIN_M: float = 0.05
## Seconds of a random placement.
const RANDOM_SECONDS: float = 0.5


## One racer of a window and what came of it.
class Placement extends RefCounted:
	var kind: String = ""
	var name: String = ""
	var route: int = 0
	var s: float = 0.0
	var lane: int = 0
	var stage: int = 0
	## The index of the rail in the rail field that the racer rides; -1 for a free racer.
	var rail: int = -1
	## The plan: `bits` pressed from the first tick in which the racer is at or beyond `trigger_s`
	## on its route, once (`once`) or in every tick while it is on the ground; or random presses
	## from `random_seed` if that is at least 0.
	var trigger_s: float = INF
	var bits: int = 0
	var once: bool = true
	var random_seed: int = -1
	var ticks: int = 0
	## Placements of one group (the two racers of a merge in one tick) share a window; -1 alone.
	var group: int = -1
	## What came of it: the events of its racer by type, the tags of its `grind_ended` events,
	## the FLOW granted to it, its draft encounters, and per route the largest position it had.
	var events: Dictionary[StringName, int] = {}
	var grind_tags: Dictionary[StringName, int] = {}
	var flow_granted: int = 0
	var draft_starts: int = 0
	var max_s: Dictionary[int, float] = {}
	var finished: bool = false
	var checkpoints_at_end: int = 0

	func saw(type: StringName) -> bool:
		return events.get(type, 0) > 0


## The placements of `course` for a race with the movement `params`. `entries` gives, by rail id,
## the start and the jump trigger of a snap (`TraversalRules` facts); `random_count` random
## placements are drawn from `random_seed`.
static func placements_of(course: RaceCourse, judge: Judge, params: MovementParams,
		entries: Dictionary[int, PackedFloat64Array], random_count: int,
		random_seed: int) -> Array[Placement]:
	var found: Array[Placement] = []
	var proxies: Array[CollisionProxy] = course.build_proxies()
	var travel: float = params.base_speed * params.tick_seconds
	var short_ticks: int = ceili((LEAD_M + AFTER_M) / travel) + 2
	var lengths: PackedFloat64Array = PackedFloat64Array([course.route_length_m])
	for route: CourseRoute in course.routes:
		lengths.append(route.length_m)
	# Gates: its own, a later one, one of another route.
	for route: int in judge.route_count():
		for stage: int in judge.stage_count():
			var gate: float = judge.gate_on(route, stage)
			if gate == Judge.NO_GATE:
				continue
			var lane: int = clear_lane(course, proxies, params, route, gate - LEAD_M,
					gate + AFTER_M, PackedInt32Array())
			if lane < 0:
				continue
			found.append(_free("gate", "gate of stage %d on route %d" % [stage, route], route,
					gate - LEAD_M, lane, stage, short_ticks))
			if stage > 0:
				found.append(_free("later_gate", "gate of stage %d on route %d in stage %d"
						% [stage, route, stage - 1], route, gate - LEAD_M, lane, stage - 1,
						short_ticks))
			if route > 0 and gate - LEAD_M > 0.0 and gate + AFTER_M < lengths[0]:
				var own: bool = false
				for other: int in judge.stage_count():
					var main_gate: float = judge.gate_on(0, other)
					own = own or (main_gate > gate - LEAD_M - 1.0
							and main_gate < gate + AFTER_M + 1.0)
				var main_lane: int = clear_lane(course, proxies, params, 0, gate - LEAD_M,
						gate + AFTER_M, PackedInt32Array())
				if not own and main_lane >= 0:
					found.append(_free("other_gate", "gate of route %d at %.2f m, on route 0"
							% [route, gate], 0, gate - LEAD_M, main_lane,
							judge.stage_at(0, gate - LEAD_M), short_ticks))
	# Connectors, the lanes beside a fork, and two racers into each merge in one tick.
	for index: int in course.connectors.size():
		var connector: RouteConnector = course.connectors[index]
		var from_s: float = connector.from_s - LEAD_M
		var taken: int = -1
		for at: int in connector.from_lanes.size():
			var lane: int = connector.from_lanes[at]
			if (clear_lane(course, proxies, params, connector.from_route, from_s,
					connector.from_s, PackedInt32Array([lane])) == lane
					and clear_lane(course, proxies, params, connector.to_route, connector.to_s,
					connector.to_s + AFTER_M, PackedInt32Array([connector.to_lanes[at]]))
					== connector.to_lanes[at]):
				taken = lane
				break
		if taken < 0:
			continue
		var stage: int = judge.stage_at(connector.from_route, from_s)
		found.append(_free("connector", "connector %d" % index, connector.from_route, from_s,
				taken, stage, short_ticks))
		if connector.kind == RouteConnector.Kind.FORK:
			var beside: PackedInt32Array = PackedInt32Array()
			for lane: int in course.lane_count_on(connector.from_route):
				if not connector.from_lanes.has(lane):
					beside.append(lane)
			var outside: int = clear_lane(course, proxies, params, connector.from_route, from_s,
					connector.from_s + AFTER_M, beside)
			if outside >= 0:
				found.append(_free("outside_fork", "beside connector %d" % index,
						connector.from_route, from_s, outside, stage, short_ticks))
			continue
		var joined: int = clear_lane(course, proxies, params, connector.to_route,
				connector.to_s - LEAD_M, connector.to_s + AFTER_M, PackedInt32Array())
		if joined >= 0:
			var into: Placement = _free("merge_tie", "into connector %d" % index,
					connector.from_route, from_s, taken, stage, short_ticks)
			var beside_it: Placement = _free("merge_tie", "on the route of connector %d" % index,
					connector.to_route, connector.to_s - LEAD_M, joined,
					judge.stage_at(connector.to_route, connector.to_s - LEAD_M), short_ticks)
			into.group = index
			beside_it.group = index
			found.append(into)
			found.append(beside_it)
	# A hit on every route that has a solid proxy, and a fall into every gap.
	var hit_routes: Dictionary[int, bool] = {}
	for proxy: CollisionProxy in proxies:
		var lane: int = _lane_of(course, proxy)
		if lane < 0 or proxy.schedule != null:
			continue
		var route: int = proxy.route_id
		var start: float = RaceCourse.reach_start(proxy)
		if proxy.is_gap():
			var s: float = proxy.s_min - HIT_LEAD_M
			if clear_lane(course, proxies, params, route, s - LEAD_M, s,
					PackedInt32Array([lane])) == lane:
				found.append(_free("fall", "gap %d" % proxy.id, route, s, lane,
						judge.stage_at(route, s), ceili((HIT_LEAD_M + 1.0) / travel)
						+ params.coyote_ticks + 4))
			continue
		if hit_routes.has(route):
			continue
		var place: float = start - 0.5 * params.racer_length - HIT_LEAD_M
		if place > 1.0 and clear_lane(course, proxies, params, route, place - LEAD_M,
				place, PackedInt32Array([lane])) == lane:
			hit_routes[route] = true
			found.append(_free("hit", "proxy %d" % proxy.id, route, place, lane,
					judge.stage_at(route, place), ceili((HIT_LEAD_M + 1.0) / travel) + 4))
	_rail_placements(course, judge, params, entries, found, short_ticks)
	# The random sample of C6.
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = random_seed
	var drawn: int = 0
	var tries: int = 0
	while drawn < random_count and tries < 100 * maxi(1, random_count):
		tries += 1
		var route: int = random.randi_range(0, judge.route_count() - 1)
		var s: float = random.randf_range(2.0, lengths[route] - 2.0)
		var lane: int = random.randi_range(0, course.lane_count_on(route) - 1)
		if (route == 0 and s >= course.finish_s - 1.0) or clear_lane(course, proxies, params,
				route, s, s, PackedInt32Array([lane])) != lane:
			continue
		var placement: Placement = _free("random", "random %d" % drawn, route, s, lane,
				judge.stage_at(route, s), roundi(RANDOM_SECONDS / params.tick_seconds))
		placement.random_seed = random_seed * 1000 + drawn
		found.append(placement)
		drawn += 1
	return found


## The rail placements: a gate under the rail, the end, the jump on to it, a hop, each transfer.
static func _rail_placements(course: RaceCourse, judge: Judge, params: MovementParams,
		entries: Dictionary[int, PackedFloat64Array], found: Array[Placement],
		short_ticks: int) -> void:
	var rails: RailField = course.build_rail_field()
	if rails == null:
		return
	var travel: float = params.base_speed * params.tick_seconds
	for index: int in rails.rail_count():
		var route: int = rails.route_at(index)
		var start: float = rails.start_s_at(index)
		var end: float = rails.end_s_at(index)
		var id: int = rails.id_at(index)
		for stage: int in judge.stage_count():
			var gate: float = judge.gate_on(route, stage)
			if gate != Judge.NO_GATE and gate - LEAD_M > start + 1.0 and gate + AFTER_M < end:
				found.append(_rider("rail_gate", "gate of stage %d on rail %d" % [stage, id],
						index, rails, gate - LEAD_M, judge, short_ticks))
		found.append(_rider("rail_exit", "end of rail %d" % id, index, rails, end - LEAD_M,
				judge, ceili(LEAD_M / travel) + params.jump_air_ticks + 4))
		var hop: Placement = _rider("hop", "hop off rail %d" % id, index, rails,
				minf(start + 2.0, 0.5 * (start + end)), judge, params.jump_air_ticks + 2)
		# The grind hop is a JUMP_CONTEXT press on a rail (JUMP alone does nothing there).
		hop.bits = InputFrame.JUMP_CONTEXT
		hop.trigger_s = -INF
		found.append(hop)
		if entries.has(id) and is_finite(entries[id][1]):
			var from_s: float = entries[id][0]
			var entry: Placement = _free("rail_entry", "jump on to rail %d" % id, route, from_s,
					rails.lane_at(index), judge.stage_at(route, from_s),
					ceili((entries[id][1] - from_s) / travel) + params.jump_air_ticks + 8)
			entry.bits = InputFrame.JUMP
			entry.trigger_s = entries[id][1]
			entry.once = false
			found.append(entry)
	for transfer: int in rails.transfer_count():
		var from: int = rails.transfer_from_at(transfer)
		var opens: float = rails.transfer_opens_at(transfer)
		var rider: Placement = _rider("transfer", "transfer %d" % rails.transfer_id_at(transfer),
				from, rails, maxf(rails.start_s_at(from), opens - 3.0 * travel), judge,
				3 * params.lane_change_ticks + 8)
		rider.bits = (InputFrame.LANE_RIGHT if rails.transfer_direction_at(transfer) > 0
				else InputFrame.LANE_LEFT)
		rider.trigger_s = opens
		found.append(rider)


static func _free(kind: String, name: String, route: int, s: float, lane: int, stage: int,
		ticks: int) -> Placement:
	var placement: Placement = Placement.new()
	placement.kind = kind
	placement.name = name
	placement.route = route
	placement.s = s
	placement.lane = lane
	placement.stage = stage
	placement.ticks = ticks
	return placement


static func _rider(kind: String, name: String, index: int, rails: RailField, s: float,
		judge: Judge, ticks: int) -> Placement:
	var placement: Placement = _free(kind, name, rails.route_at(index), s, rails.lane_at(index),
			judge.stage_at(rails.route_at(index), s), ticks)
	placement.rail = index
	return placement


## The lane of a proxy: the lane whose centre lies inside its lateral range; -1 if none does.
static func _lane_of(course: RaceCourse, proxy: CollisionProxy) -> int:
	for lane: int in course.lane_count_on(proxy.route_id):
		var center: float = course.lane_center_on(proxy.route_id, lane)
		if center > proxy.lateral_min and center < proxy.lateral_max:
			return lane
	return -1


## The first lane of `lanes` (every lane of the route if empty) in which a racer whose centre runs
## from `from_s` to `to_s` along `route` meets the reach of no proxy (a gap included); -1 if none.
static func clear_lane(course: RaceCourse, proxies: Array[CollisionProxy], params: MovementParams,
		route: int, from_s: float, to_s: float, lanes: PackedInt32Array) -> int:
	var tried: PackedInt32Array = lanes
	if tried.is_empty():
		for lane: int in course.lane_count_on(route):
			tried.append(lane)
	var half_length: float = 0.5 * params.racer_length + MARGIN_M
	var half_width: float = 0.5 * params.racer_width + MARGIN_M
	for lane: int in tried:
		if lane < 0 or lane >= course.lane_count_on(route):
			continue
		var center: float = course.lane_center_on(route, lane)
		var clear: bool = true
		for proxy: CollisionProxy in proxies:
			if proxy.route_id != route:
				continue
			var across: float = proxy.schedule.delta_lateral if proxy.schedule != null else 0.0
			if (RaceCourse.reach_start(proxy) < to_s + half_length
					and RaceCourse.reach_end(proxy) > from_s - half_length
					and proxy.lateral_min + minf(across, 0.0) < center + half_width
					and proxy.lateral_max + maxf(across, 0.0) > center - half_width):
				clear = false
				break
		if clear:
			return lane
	return -1


## Runs every placement in `simulation` (a race of four racers after its countdown, not stepped
## since) with `judge` watching, four at a time. Returns the texts of placements that the race
## refused; the outcomes stand in the placements.
static func run(simulation: RaceSimulation, judge: Judge,
		placements: Array[Placement]) -> PackedStringArray:
	var refused: PackedStringArray = PackedStringArray()
	var course_rails: RailField = judge.get_course().build_rail_field()
	var pristine: PackedByteArray = Kit.snapshot_of(Kit.read_state(simulation))
	var params: MovementParams = simulation.get_params()
	var batches: Array[Array] = batches_of(placements)
	var inputs: Array[InputFrame] = []
	for slot: int in SLOTS:
		inputs.append(InputFrame.new())
	var before: RaceState = RaceState.new()
	var after: RaceState = RaceState.new()
	var randoms: Array[RandomNumberGenerator] = []
	var held: PackedByteArray = PackedByteArray()
	held.resize(SLOTS)
	for slot: int in SLOTS:
		randoms.append(RandomNumberGenerator.new())
	for unit: Array in batches:
		var batch: Array[Placement] = []
		batch.assign(unit)
		if simulation.restore(pristine) != OK:
			refused.append("the state after the countdown is refused")
			return refused
		var state: RaceState = Kit.read_state(simulation)
		var tick: int = simulation.get_tick()
		var longest: int = 0
		for index: int in batch.size():
			var placement: Placement = batch[index]
			_place(state.racers[index], placement, params, tick, course_rails, judge)
			longest = maxi(longest, placement.ticks)
			if placement.random_seed >= 0:
				randoms[index].seed = placement.random_seed
			held[index] = 0
		if Kit.write_state(simulation, state) != OK:
			for placement: Placement in batch:
				refused.append("%s: the race refuses its start" % placement.name)
			continue
		simulation.copy_state_to(after)
		judge.start(after)
		var acted: PackedByteArray = PackedByteArray()
		acted.resize(SLOTS)
		for step: int in longest:
			var swap: RaceState = before
			before = after
			after = swap
			for index: int in SLOTS:
				var frame: InputFrame = inputs[index]
				frame.tick = simulation.get_tick()
				frame.pressed = 0
				frame.held = 0
				if index >= batch.size() or step >= batch[index].ticks:
					continue
				var placement: Placement = batch[index]
				var motion: MotionState = before.racers[index].motion
				if placement.random_seed >= 0:
					frame.pressed = Fuzz.random_press(randoms[index])
					if randoms[index].randi_range(0, 9) == 0:
						held[index] = 1 - held[index]
					frame.held = InputFrame.POWERSTEP if held[index] != 0 else 0
				elif (placement.bits != 0 and acted[index] == 0
						and motion.route_id == placement.route and motion.s >= placement.trigger_s):
					if placement.once or motion.mode != MotionState.Mode.GROUNDED:
						acted[index] = 1
					if placement.once or motion.mode == MotionState.Mode.GROUNDED:
						frame.pressed = placement.bits
			var stepped: int = simulation.get_tick()
			var events: Array[RaceEvent] = simulation.step(inputs)
			simulation.copy_state_to(after)
			judge.observe(stepped, before, after, events)
			_record(batch, step, events, after)
		for index: int in batch.size():
			batch[index].finished = after.racers[index].finished
			batch[index].checkpoints_at_end = after.racers[index].checkpoints_passed
	return refused


## The windows of the placements, at most four racers each: the placements of a group together,
## placements of about the same length together (a window lasts as long as its longest).
static func batches_of(placements: Array[Placement]) -> Array[Array]:
	var units: Array[Array] = []
	var of_group: Dictionary[int, int] = {}
	for placement: Placement in placements:
		if placement.group >= 0 and of_group.has(placement.group):
			units[of_group[placement.group]].append(placement)
			continue
		if placement.group >= 0:
			of_group[placement.group] = units.size()
		units.append([placement])
	units.sort_custom(func(first: Array, second: Array) -> bool:
			return (_longest(first) < _longest(second)
					or (_longest(first) == _longest(second) and first.size() > second.size())))
	var batches: Array[Array] = []
	for unit: Array in units:
		if batches.is_empty() or batches[batches.size() - 1].size() + unit.size() > SLOTS:
			batches.append([])
		batches[batches.size() - 1].append_array(unit)
	return batches


static func _longest(unit: Array) -> int:
	var longest: int = 0
	for placement: Placement in unit:
		longest = maxi(longest, placement.ticks)
	return longest


## Puts the racer of a state where a placement says.
static func _place(racer: RacerState, placement: Placement, params: MovementParams, tick: int,
		rails: RailField, judge: Judge) -> void:
	var motion: MotionState = MotionState.new()
	var course: RaceCourse = judge.get_course()
	motion.reset_to_lane(placement.lane, course.lane_center_on(placement.route, placement.lane))
	motion.route_id = placement.route
	motion.s = placement.s
	motion.forward_speed = params.base_speed
	racer.grind.clear()
	if placement.rail >= 0:
		motion.forward_speed = minf(params.base_speed, rails.speed_cap_at(placement.rail))
		motion.lateral = rails.lateral_at(placement.rail)
		motion.mode = MotionState.Mode.GRINDING
		motion.height = rails.height_at(placement.rail, placement.s)
		racer.grind.rail_id = rails.id_at(placement.rail)
		racer.grind.entry_tick = tick - 1
	racer.motion.copy_from(motion)
	racer.stage_index = placement.stage
	racer.checkpoints_passed = placement.stage
	racer.stage_entry_tick = tick - 1
	racer.mapped_progress = judge.progress_of(placement.route, placement.s)


## What a step did to the racers of a batch.
static func _record(batch: Array[Placement], step: int, events: Array[RaceEvent],
		after: RaceState) -> void:
	for event: RaceEvent in events:
		if event.actor_slot < 0 or event.actor_slot >= batch.size():
			continue
		var placement: Placement = batch[event.actor_slot]
		placement.events[event.type] = placement.events.get(event.type, 0) + 1
		if event.type == RaceEvents.FLOW_GRANTED:
			placement.flow_granted += roundi(event.magnitude)
		elif event.type == RaceEvents.DRAFT_STARTED:
			placement.draft_starts += 1
		elif event.type == RaceEvents.GRIND_ENDED and not event.context_tags.is_empty():
			var tag: StringName = event.context_tags[0]
			placement.grind_tags[tag] = placement.grind_tags.get(tag, 0) + 1
	for index: int in batch.size():
		if step >= batch[index].ticks:
			continue
		var motion: MotionState = after.racers[index].motion
		batch[index].max_s[motion.route_id] = maxf(batch[index].max_s.get(motion.route_id, -INF),
				motion.s)


## The bound of rule C6 for the FLOW of a racer (Phase 02 E4 on routes): `GROUP_CAP` for every
## distinct reward group of the course whose trigger the racer reached on its route (the approach
## of a hazard, the start of a ramp, of a rail, of a transfer window, the point of a technical
## connector less its window at the speed cap), and the cap of an encounter for each draft.
static func flow_bound(course: RaceCourse, max_s: Dictionary[int, float], draft_starts: int,
		draft_cap: int, speed_cap: float) -> int:
	var groups: Dictionary[int, bool] = {}
	if course.opportunity_set != null:
		for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
			if max_s.get(opportunity.route_id, -INF) >= opportunity.approach_s:
				groups[opportunity.group_id] = true
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			if max_s.get(launch.ramp.route_id, -INF) >= launch.ramp.start_s:
				groups[launch.group_id] = true
	for rail: GrindRail in course.rails:
		if max_s.get(rail.route_id, -INF) >= rail.start_s:
			groups[rail.group_id] = true
	for transfer: RailTransfer in course.rail_transfers:
		var rail: GrindRail = course.rail_of(transfer.from_rail_id)
		if rail != null and max_s.get(rail.route_id, -INF) >= transfer.at_s:
			groups[transfer.group_id] = true
	for connector: RouteConnector in course.connectors:
		if connector.technical and max_s.get(connector.from_route, -INF) >= (connector.from_s
				- connector.transition_window_seconds * speed_cap):
			groups[connector.transition_group_id] = true
	return Fuzz.GROUP_CAP * groups.size() + draft_cap * draft_starts
