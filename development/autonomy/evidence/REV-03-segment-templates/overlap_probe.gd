extends SceneTree
## Reviewer probe of REV-03-segment-templates (independent review of task 03-segment-templates).
## No part of the test suite; it changes no project file and writes one text file beside itself:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-segment-templates/overlap_probe.gd
## On the assembled Phase 03 course of the data files it measures where the surface of the
## elevated branch (route 1) lies over open lanes of the main route (route 0) in the world mapping
## of `RaceCourse.to_world`, which main-route proxies reach through that surface, and it steps
## main-route racers through the ramp of U06, the climb of R04 and a jump under the deck in
## `RaceSimulation`. Exit code 0 when the probe ran, 2 when the course could not be assembled.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Launch := preload("res://tests/flow/launch_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const OUT_PATH: String = ("res://development/autonomy/evidence/REV-03-segment-templates/"
		+ "overlap_probe_output.txt")
const STEP_M: float = 0.25
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const EPSILON_M: float = 0.000001

var _lines: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	var assembly: CourseAssembly = Segments.course()
	if assembly == null or not assembly.is_valid():
		_say("PROBE_ERROR the course is not assembled")
		_finish(2)
		return
	var course: RaceCourse = assembly.course
	var graph: RouteGraph = RouteGraph.new(course)
	var movement: MovementConfig = Kit.load_movement()
	var standing: float = movement.standing_height_m
	var envelope: float = movement.jump_apex_m + standing
	var fork: RouteConnector = course.connectors[0]
	var merge: RouteConnector = course.connectors[1]
	_say(("PROBE_COURSE id=%s fork_s=%s merge_s=%s branch_length_m=%s standing_m=%s apex_m=%s"
			+ " jump_envelope_m=%s") % [course.course_id, fork.from_s, merge.to_s,
			graph.length(1), standing, movement.jump_apex_m, envelope])
	_plan(course, graph, fork, standing, envelope)
	_proxies(course, graph, fork, merge)
	_opportunities(course, graph, fork, merge, standing)
	for rate: int in Kit.RATES:
		for speed: float in SPEEDS:
			_run_ramp(course, graph, fork, rate, speed, standing)
			_run_climb(course, graph, fork, merge, rate, speed, standing)
			_run_jump(course, graph, fork, merge, rate, speed, standing,
					movement.jump_air_seconds)
	_finish(0)


## How far the surface of the branch lies above the surface of the main route at `s0` of route 0.
func _gap(graph: RouteGraph, fork: RouteConnector, s0: float) -> float:
	var s1: float = clampf(s0 - fork.from_s, 0.0, graph.length(1))
	return graph.elevation(1, s1) - graph.elevation(0, s0)


## Where the lanes of the branch lie in the world against the lanes of the main route that the
## fork took, and where the branch surface is nearer than a standing racer and than a jump.
func _plan(course: RaceCourse, graph: RouteGraph, fork: RouteConnector, standing: float,
		envelope: float) -> void:
	var max_dx: float = 0.0
	var max_dz: float = 0.0
	var cut: PackedFloat64Array = PackedFloat64Array()
	var low: PackedFloat64Array = PackedFloat64Array()
	var steps: int = roundi(graph.length(1) / STEP_M)
	for step: int in steps + 1:
		var s1: float = float(step) * STEP_M
		var s0: float = fork.from_s + s1
		for index: int in fork.from_lanes.size():
			var above: Vector3 = course.to_world(1, s1,
					course.lane_center_on(1, fork.to_lanes[index]), 0.0)
			var below: Vector3 = course.to_world(0, s0,
					course.lane_center_on(0, fork.from_lanes[index]), 0.0)
			max_dx = maxf(max_dx, absf(above.x - below.x))
			max_dz = maxf(max_dz, absf(above.z - below.z))
		var gap: float = _gap(graph, fork, s0)
		if gap > EPSILON_M and gap < standing:
			cut.append(s0)
		if gap > EPSILON_M and gap < envelope:
			low.append(s0)
	_say("PROBE_PLAN main_lanes=%s samples=%d max_dx_m=%s max_dz_m=%s" % [fork.from_lanes,
			steps + 1, max_dx, max_dz])
	_say("PROBE_GAP branch surface above the main surface by less than standing %s m: main_s=%s"
			% [standing, _ranges(cut)])
	_say("PROBE_GAP branch surface above the main surface by less than a jump %s m: main_s=%s"
			% [envelope, _ranges(low)])


## The proxies of the main route in the lanes under the branch: those that reach through its
## surface, and those that ask for a jump.
func _proxies(course: RaceCourse, graph: RouteGraph, fork: RouteConnector,
		merge: RouteConnector) -> void:
	var edge: float = course.lane_center_on(0, fork.from_lanes[0]) - 0.5 * course.lane_width_m
	for proxy: CollisionProxy in course.build_proxies():
		var middle: float = 0.5 * (proxy.s_min + proxy.s_max)
		var lateral: float = 0.5 * (proxy.lateral_min + proxy.lateral_max)
		if (proxy.route_id != 0 or middle <= fork.from_s or middle >= merge.to_s
				or lateral < edge):
			continue
		var surface: float = minf(_gap(graph, fork, proxy.s_min), _gap(graph, fork, proxy.s_max))
		var poke: float = proxy.height_max - surface
		var jump: bool = proxy.is_gap() or proxy.has_tag(CollisionProxy.TAG_LOW)
		if poke > EPSILON_M or jump:
			_say(("PROBE_PROXY id=%d kind=%s s=%s..%s lateral=%s top_m=%s branch_surface_above_m=%s"
					+ " reaches_through_m=%s asks_for_a_jump=%s") % [proxy.id, proxy.kind_tag(),
					proxy.s_min, proxy.s_max, lateral, proxy.height_max, surface,
					maxf(poke, 0.0), jump])


## The skill opportunities of the main route in the lanes under the branch whose approach lies
## where the branch surface is nearer than a standing racer.
func _opportunities(course: RaceCourse, graph: RouteGraph, fork: RouteConnector,
		merge: RouteConnector, standing: float) -> void:
	if course.opportunity_set == null:
		return
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		var under: bool = false
		for lane: int in opportunity.lanes:
			under = under or fork.from_lanes.has(lane)
		if not under:
			continue
		var inside: PackedFloat64Array = PackedFloat64Array()
		var steps: int = ceili((opportunity.clearance_s - opportunity.approach_s) / STEP_M)
		for step: int in steps + 1:
			var s0: float = minf(opportunity.approach_s + float(step) * STEP_M,
					opportunity.clearance_s)
			if s0 <= fork.from_s or s0 >= merge.to_s:
				continue
			var gap: float = _gap(graph, fork, s0)
			if gap > EPSILON_M and gap < standing:
				inside.append(s0)
		if not inside.is_empty():
			_say(("PROBE_OPPORTUNITY id=%d lanes=%s approach_s=%s clearance_s=%s"
					+ " branch_surface_below_standing_height_at=%s") % [opportunity.id,
					opportunity.lanes, opportunity.approach_s, opportunity.clearance_s,
					_ranges(inside)])


## A racer that stays on the main route at the fork (lane 1) and changes two lanes to the right
## behind it: the ticks in which the ramp surface of the branch lies between its feet and head.
func _run_ramp(course: RaceCourse, graph: RouteGraph, fork: RouteConnector, rate: int,
		speed: float, standing: float) -> void:
	var simulation: RaceSimulation = Launch.race_at(rate, speed, course, fork.from_s - 4.0, 1)
	if simulation == null:
		_say("PROBE_RAMP rate=%d speed=%s error=no race" % [rate, speed])
		return
	var edge: float = course.lane_center_on(0, fork.from_lanes[0]) - 0.5 * course.lane_width_m
	var probe: RacerState = RacerState.new()
	var events: Array[RaceEvent] = []
	var cut: PackedFloat64Array = PackedFloat64Array()
	var routes: PackedInt32Array = PackedInt32Array()
	var presses: int = 0
	var lane: int = 1
	simulation.copy_racer_to(0, probe)
	for index: int in 4 * rate:
		var bits: int = 0
		if (presses < 2 and probe.motion.s > fork.from_s + 0.01
				and probe.motion.lane_from == probe.motion.lane_to):
			bits = InputFrame.LANE_RIGHT
			presses += 1
		var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), bits)]
		events.append_array(simulation.step(inputs))
		simulation.copy_racer_to(0, probe)
		if not routes.has(probe.motion.route_id):
			routes.append(probe.motion.route_id)
		lane = maxi(lane, probe.motion.lane_to)
		var gap: float = _gap(graph, fork, probe.motion.s)
		if (probe.motion.route_id == 0 and probe.motion.s > fork.from_s
				and probe.motion.lateral >= edge and gap > probe.motion.height + EPSILON_M
				and gap < probe.motion.height + standing):
			cut.append(probe.motion.s)
		if probe.motion.s >= fork.from_s + 20.0:
			break
	_say(("PROBE_RAMP rate=%d speed=%s routes=%s highest_lane=%d presses=%d"
			+ " ticks_with_the_ramp_surface_inside_the_body=%d %s hits=%d falls=%d end_s=%s")
			% [rate, speed, routes, lane, presses, cut.size(), _span(cut),
			Kit.events_of(events, RaceEvents.HIT).size(),
			Kit.events_of(events, RaceEvents.FELL).size(), probe.motion.s])


## A racer in lane 3 of the main route before the climb of R04, without an input: the ticks in
## which the deck of the branch lies between its feet and its head.
func _run_climb(course: RaceCourse, graph: RouteGraph, fork: RouteConnector,
		merge: RouteConnector, rate: int, speed: float, standing: float) -> void:
	var simulation: RaceSimulation = Launch.race_at(rate, speed, course, merge.to_s - 30.0, 3)
	if simulation == null:
		_say("PROBE_CLIMB rate=%d speed=%s error=no race" % [rate, speed])
		return
	var probe: RacerState = RacerState.new()
	var events: Array[RaceEvent] = []
	var through: PackedFloat64Array = PackedFloat64Array()
	var routes: PackedInt32Array = PackedInt32Array()
	var lanes: PackedInt32Array = PackedInt32Array()
	var highest: float = 0.0
	for index: int in 5 * rate:
		events.append_array(Kit.step_idle(simulation, 1))
		simulation.copy_racer_to(0, probe)
		if not routes.has(probe.motion.route_id):
			routes.append(probe.motion.route_id)
		if not lanes.has(probe.motion.lane_to):
			lanes.append(probe.motion.lane_to)
		if probe.motion.s >= merge.to_s:
			break
		highest = maxf(highest, probe.motion.height)
		var feet: float = graph.elevation(0, probe.motion.s) + probe.motion.height
		var deck: float = feet + _gap(graph, fork, probe.motion.s) - probe.motion.height
		if (probe.motion.route_id == 0 and feet < deck - EPSILON_M
				and feet + standing > deck + EPSILON_M):
			through.append(probe.motion.s)
	_say(("PROBE_CLIMB rate=%d speed=%s routes=%s lanes=%s height_above_its_surface_max_m=%s"
			+ " ticks_with_the_deck_inside_the_body=%d %s hits=%d falls=%d end_s=%s")
			% [rate, speed, routes, lanes, highest, through.size(), _span(through),
			Kit.events_of(events, RaceEvents.HIT).size(),
			Kit.events_of(events, RaceEvents.FELL).size(), probe.motion.s])


## A racer of the main route that jumps the first low barricade under the deck: how high its head
## gets against the surface of the deck above it.
func _run_jump(course: RaceCourse, graph: RouteGraph, fork: RouteConnector,
		merge: RouteConnector, rate: int, speed: float, standing: float,
		air_seconds: float) -> void:
	var edge: float = course.lane_center_on(0, fork.from_lanes[0]) - 0.5 * course.lane_width_m
	var barricade: CollisionProxy = null
	for proxy: CollisionProxy in course.build_proxies():
		if (barricade == null and proxy.route_id == 0 and proxy.has_tag(CollisionProxy.TAG_LOW)
				and proxy.s_min > fork.from_s + 24.0 and proxy.s_max < merge.to_s - 24.0
				and 0.5 * (proxy.lateral_min + proxy.lateral_max) >= edge):
			barricade = proxy
	if barricade == null:
		_say("PROBE_JUMP rate=%d speed=%s error=no low barricade under the deck" % [rate, speed])
		return
	var lane: int = fork.from_lanes[0]
	for candidate: int in fork.from_lanes:
		if absf(course.lane_center_on(0, candidate)
				- 0.5 * (barricade.lateral_min + barricade.lateral_max)) < 0.5:
			lane = candidate
	var middle: float = 0.5 * (barricade.s_min + barricade.s_max)
	var simulation: RaceSimulation = Launch.race_at(rate, speed, course, middle - 10.0, lane)
	if simulation == null:
		_say("PROBE_JUMP rate=%d speed=%s error=no race" % [rate, speed])
		return
	var probe: RacerState = RacerState.new()
	var events: Array[RaceEvent] = []
	var above: PackedFloat64Array = PackedFloat64Array()
	var pressed: bool = false
	var highest: float = 0.0
	var deck: float = 0.0
	simulation.copy_racer_to(0, probe)
	for index: int in 3 * rate:
		var bits: int = 0
		if not pressed and probe.motion.s >= middle - 0.5 * air_seconds * speed:
			bits = InputFrame.JUMP
			pressed = true
		var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), bits)]
		events.append_array(simulation.step(inputs))
		simulation.copy_racer_to(0, probe)
		highest = maxf(highest, probe.motion.height)
		deck = _gap(graph, fork, probe.motion.s)
		if probe.motion.route_id == 0 and probe.motion.height + standing > deck + EPSILON_M:
			above.append(probe.motion.s)
		if probe.motion.s >= middle + 8.0:
			break
	_say(("PROBE_JUMP rate=%d speed=%s barricade_id=%d s=%s..%s lane=%d feet_max_m=%s head_max_m=%s"
			+ " deck_surface_m=%s ticks_with_the_head_above_the_deck_surface=%d %s hits=%d"
			+ " falls=%d") % [rate, speed, barricade.id, barricade.s_min, barricade.s_max, lane,
			highest, highest + standing, deck, above.size(), _span(above),
			Kit.events_of(events, RaceEvents.HIT).size(),
			Kit.events_of(events, RaceEvents.FELL).size()])


## The first and the last of the positions of a run, as text.
func _span(values: PackedFloat64Array) -> String:
	if values.is_empty():
		return "from_s=none to_s=none"
	return "from_s=%.2f to_s=%.2f" % [values[0], values[values.size() - 1]]


## Positions on the sample grid as stretches.
func _ranges(values: PackedFloat64Array) -> String:
	if values.is_empty():
		return "none"
	var parts: PackedStringArray = PackedStringArray()
	var start: float = values[0]
	var last: float = values[0]
	for index: int in range(1, values.size()):
		if values[index] - last > STEP_M * 1.5:
			parts.append("%.2f to %.2f m" % [start, last])
			start = values[index]
		last = values[index]
	parts.append("%.2f to %.2f m" % [start, last])
	return ", ".join(parts)


func _say(line: String) -> void:
	print(line)
	_lines.append(line)


func _finish(code: int) -> void:
	var file: FileAccess = FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if file == null:
		print("PROBE_ERROR cannot write %s" % OUT_PATH)
	else:
		file.store_string("\n".join(_lines) + "\n")
		file.close()
	quit(code)
