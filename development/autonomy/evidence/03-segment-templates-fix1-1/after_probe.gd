extends SceneTree
## After-probe of task 03-segment-templates-fix1-1, the repair of the review finding
## `branch-deck-intersects-main-lanes` (REV-03-segment-templates). No part of the test suite; it
## changes no project file and writes one text file beside itself:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/03-segment-templates-fix1-1/after_probe.gd
## It measures by brute force through the world mapping of the course
## (`RaceCourse.centerline_transform` and `to_world`) and never asks `RouteClearance` for a place:
## 1. the ground that two routes of the assembled Phase 03 course share, sampled every `STEP_M`
##    along and `ACROSS_M` across each route, with the distance of the two surfaces there: one
##    surface, a room apart, or inside the room (the defect of the review);
## 2. every proxy of one route that stands on ground of another, and whether it reaches into the
##    room of that route;
## 3. the runs of the reviewer's probe in `RaceSimulation` (a racer that stays on the main route
##    at the fork of U06 and changes two lanes to the right; a racer in each lane of the main
##    route before the merge of R04, without an input; a jump over the low barricade and over the
##    gap of the main route between the two) and three more (the branch from its fork to its
##    merge, the main route past both ends of the shortcut of F01, the shortcut itself): in every
##    tick, whether the surface of another route lies between the feet and the head of the racer;
## 4. the same measures on each template alone, between its generated lead-in and finish;
## 5. the same measures on the layout that the review found (a branch that climbs straight over
##    the lanes that it forked from), made by hand: the probe must name it;
## 6. the template U06 with its climb 12 m earlier: what the assembler says about it and what the
##    brute force says.
## Exit code 0 when the probe ran, 2 when the course could not be assembled.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Table := preload("res://tests/track_generation/segment_table.gd")
const Launch := preload("res://tests/flow/launch_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const OUT_PATH: String = ("res://development/autonomy/evidence/03-segment-templates-fix1-1/"
		+ "after_probe_output.txt")
## The metres between two samples along a route and across it (an eighth of a lane).
const STEP_M: float = 0.25
const ACROSS_M: float = 0.275
## A point nearer than this to the edge of a route is not on it: routes that touch edge to edge
## share no ground.
const EDGE_M: float = 0.01
## Surfaces whose heights differ by less than this are one surface.
const LEVEL_M: float = 0.001
## Every this many stations of a route one is looked at first.
const COARSE: int = 16
## A point is found on a route when the frame at its position has it this near to its side.
const FOUND_M: float = 0.0005
const FIND_ROUNDS: int = 12
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const LIMIT_SECONDS: int = 90
## The samples of a proxy along its route and across it, in metres.
const PROXY_STEP_M: float = 0.125
const PROXY_ACROSS_M: float = 0.1


## One route of a course seen from above: its centreline every `STEP_M`.
class Strip extends RefCounted:
	var route_id: int = 0
	var length: float = 0.0
	var half: float = 0.0
	var x: PackedFloat64Array = PackedFloat64Array()
	var z: PackedFloat64Array = PackedFloat64Array()


## What the samples of one route say about the ground of another.
class Ground extends RefCounted:
	var samples: int = 0
	var shared: int = 0
	var level: int = 0
	var apart: int = 0
	var inside: int = 0
	var most_level: float = 0.0
	var least_apart: float = INF
	var least_inside: float = INF
	var shared_s: PackedFloat64Array = PackedFloat64Array()
	var inside_s: PackedFloat64Array = PackedFloat64Array()


var _lines: PackedStringArray = PackedStringArray()
var _unresolved: int = 0
var _headroom: float = 0.0
var _standing: float = 0.0
var _body_half: float = 0.0
var _air_seconds: float = 0.0


func _initialize() -> void:
	var assembly: CourseAssembly = Segments.course()
	if assembly == null or not assembly.is_valid():
		_say("AFTER_ERROR the course is not assembled: %s"
				% (assembly.problems if assembly != null else PackedStringArray()))
		_finish(2)
		return
	var course: RaceCourse = assembly.course
	var movement: MovementConfig = Kit.load_movement()
	_headroom = Segments.layout().headroom_m
	_standing = movement.standing_height_m
	_body_half = 0.5 * movement.racer_width_m
	_air_seconds = movement.jump_air_seconds
	var strips: Array[Strip] = _measure(course)
	var fork: RouteConnector = course.connectors[0]
	var merge: RouteConnector = course.connectors[1]
	var short_fork: RouteConnector = course.connectors[2]
	var short_merge: RouteConnector = course.connectors[3]
	_say(("AFTER_COURSE id=%s fingerprint=%s routes=%d lengths_m=%s fork_s=%s merge_s=%s"
			+ " shortcut_fork_s=%s shortcut_merge_s=%s headroom_m=%s standing_m=%s apex_m=%s"
			+ " body_width_m=%s deck_m=%s") % [course.course_id,
			SimHash.to_hex(assembly.fingerprint()), course.route_count(), _lengths(strips),
			fork.from_s, merge.to_s, short_fork.from_s, short_merge.to_s, _headroom, _standing,
			movement.jump_apex_m, movement.racer_width_m, Table.DECK_M])
	_say("AFTER_CHECK RouteClearance.problems of the course: %s"
			% RouteClearance.problems(course, _headroom))
	_say("AFTER_SECTION 1: the ground that two routes of the Phase 03 course share")
	var inside: int = _all_ground(course, strips, "metro_phase03")
	_say("AFTER_SECTION 2: the proxies of the Phase 03 course on ground of another route")
	inside += _proxies(course, strips, "metro_phase03")
	_say("AFTER_SECTION 3: runs in RaceSimulation on the Phase 03 course")
	var cut: int = 0
	for rate: int in Kit.RATES:
		for speed: float in SPEEDS:
			cut += _runs(course, strips, rate, speed)
	_say("AFTER_SECTION 4: each template alone, between its generated lead-in and finish")
	for id: StringName in Segments.registry().ids():
		var alone: CourseAssembly = Segments.alone(id)
		if alone == null or not alone.is_valid():
			_say("AFTER_ALONE id=%s error=%s" % [id,
					alone.problems if alone != null else PackedStringArray()])
			inside += 1
			continue
		var alone_strips: Array[Strip] = _measure(alone.course)
		var found: int = _all_ground(alone.course, alone_strips, str(alone.course.course_id))
		found += _proxies(alone.course, alone_strips, str(alone.course.course_id))
		_say("AFTER_ALONE id=%s course=%s routes=%d places_inside_a_room=%d check=%s" % [id,
				alone.course.course_id, alone.course.route_count(), found,
				RouteClearance.problems(alone.course, _headroom)])
		inside += found
	_say("AFTER_SECTION 5: the layout of the review, made by hand (the probe must name it)")
	var named: int = _review_layout()
	_say("AFTER_SECTION 6: U06 with its climb 12 m earlier (14 to 26 m of its branch)")
	named += _early_climb()
	_say(("AFTER_SUMMARY phase03_and_alone_places_inside_a_room=%d"
			+ " phase03_ticks_with_a_surface_inside_the_body_or_nearer_than_the_room=%d"
			+ " negative_fixtures_named=%d of 2 points_not_resolved=%d") % [inside, cut, named,
			_unresolved])
	_finish(0)


## The strips of the routes of a course.
func _measure(course: RaceCourse) -> Array[Strip]:
	var graph: RouteGraph = RouteGraph.new(course)
	var strips: Array[Strip] = []
	for route_id: int in course.route_count():
		var strip: Strip = Strip.new()
		strip.route_id = route_id
		strip.length = graph.length(route_id)
		strip.half = 0.5 * float(course.lane_count_on(route_id)) * course.lane_width_m
		for index: int in ceili(strip.length / STEP_M) + 1:
			var frame: Transform3D = course.centerline_transform(route_id,
					minf(float(index) * STEP_M, strip.length))
			strip.x.append(frame.origin.x)
			strip.z.append(frame.origin.z)
		strips.append(strip)
	return strips


func _lengths(strips: Array[Strip]) -> PackedFloat64Array:
	var lengths: PackedFloat64Array = PackedFloat64Array()
	for strip: Strip in strips:
		lengths.append(snappedf(strip.length, 0.0001))
	return lengths


## The station of a strip that is nearest to a point among every `stride`-th from `from` to `to`.
## Returns its index and the square of its distance.
func _nearest(strip: Strip, px: float, pz: float, from: int, to: int,
		stride: int) -> PackedFloat64Array:
	var best: int = from
	var least: float = INF
	var index: int = from
	while index <= to:
		var dx: float = px - strip.x[index]
		var dz: float = pz - strip.z[index]
		var distance: float = dx * dx + dz * dz
		if distance < least:
			least = distance
			best = index
		index += stride
	return PackedFloat64Array([float(best), least])


## Where the point (`px`, `pz`) of the ground lies on a route: its position along the route, its
## metres to the right of the centreline and the height of the surface there. Empty if the route
## does not cover the point.
func _locate(course: RaceCourse, strip: Strip, px: float, pz: float) -> PackedFloat64Array:
	var none: PackedFloat64Array = PackedFloat64Array()
	var last: int = strip.x.size() - 1
	var coarse: PackedFloat64Array = _nearest(strip, px, pz, 0, last, COARSE)
	var end: PackedFloat64Array = _nearest(strip, px, pz, last, last, 1)
	if end[1] < coarse[1]:
		coarse = end
	var reach: float = strip.half + float(COARSE) * STEP_M
	if coarse[1] > reach * reach:
		return none
	var fine: PackedFloat64Array = _nearest(strip, px, pz, maxi(int(coarse[0]) - 2 * COARSE, 0),
			mini(int(coarse[0]) + 2 * COARSE, last), 1)
	var s: float = minf(fine[0] * STEP_M, strip.length)
	for round: int in FIND_ROUNDS:
		var frame: Transform3D = course.centerline_transform(strip.route_id, s)
		var ox: float = px - frame.origin.x
		var oz: float = pz - frame.origin.z
		var along: float = -(ox * frame.basis.z.x + oz * frame.basis.z.z)
		var lateral: float = ox * frame.basis.x.x + oz * frame.basis.x.z
		if absf(along) <= FOUND_M:
			if absf(lateral) > strip.half - EDGE_M:
				return none
			return PackedFloat64Array([s, lateral, frame.origin.y])
		var next: float = clampf(s + along, 0.0, strip.length)
		if next == s:
			# The point lies before the start or beyond the end of the route.
			return none
		s = next
	_unresolved += 1
	return none


## True if a station of the strip lies within `reach` metres of the point.
func _near(strip: Strip, px: float, pz: float, reach: float) -> bool:
	var last: int = strip.x.size() - 1
	var coarse: PackedFloat64Array = _nearest(strip, px, pz, 0, last, COARSE)
	var end: PackedFloat64Array = _nearest(strip, px, pz, last, last, 1)
	return minf(coarse[1], end[1]) <= reach * reach


## The samples of route `a` on the ground of route `b`.
func _ground(course: RaceCourse, strips: Array[Strip], a: int, b: int) -> Ground:
	var found: Ground = Ground.new()
	var own: Strip = strips[a]
	var other: Strip = strips[b]
	var columns: int = roundi(2.0 * own.half / ACROSS_M)
	var reach: float = own.half + other.half + float(COARSE) * STEP_M
	for step: int in own.x.size():
		found.samples += columns + 1
		if not _near(other, own.x[step], own.z[step], reach):
			continue
		var s: float = minf(float(step) * STEP_M, own.length)
		var frame: Transform3D = course.centerline_transform(a, s)
		var shared_here: bool = false
		var inside_here: bool = false
		for column: int in columns + 1:
			var lateral: float = clampf(-own.half + float(column) * ACROSS_M, -own.half + EDGE_M,
					own.half - EDGE_M)
			var point: Vector3 = frame.origin + frame.basis.x * lateral
			var place: PackedFloat64Array = _locate(course, other, point.x, point.z)
			if place.is_empty():
				continue
			found.shared += 1
			shared_here = true
			var gap: float = absf(point.y - place[2])
			if gap <= LEVEL_M:
				found.level += 1
				found.most_level = maxf(found.most_level, gap)
			elif gap >= _headroom - LEVEL_M:
				found.apart += 1
				found.least_apart = minf(found.least_apart, gap)
			else:
				found.inside += 1
				found.least_inside = minf(found.least_inside, gap)
				inside_here = true
		if shared_here:
			found.shared_s.append(s)
		if inside_here:
			found.inside_s.append(s)
	return found


## The shared ground of every pair of routes of a course, from both sides. Returns the number of
## samples inside a room.
func _all_ground(course: RaceCourse, strips: Array[Strip], label: String) -> int:
	var inside: int = 0
	for a: int in strips.size():
		for b: int in strips.size():
			if a == b:
				continue
			var found: Ground = _ground(course, strips, a, b)
			inside += found.inside
			_say(("AFTER_GROUND course=%s route=%d on_ground_of_route=%d samples=%d shared=%d"
					+ " where_on_route_%d=%s one_surface=%d largest_difference_m=%s"
					+ " a_room_apart=%d least_m=%s inside_the_room=%d where=%s least_m=%s")
					% [label, a, b, found.samples, found.shared, a, _ranges(found.shared_s),
					found.level, snappedf(found.most_level, 0.000001), found.apart,
					_metres(found.least_apart), found.inside, _ranges(found.inside_s),
					_metres(found.least_inside)])
	return inside


## Every proxy of a course, sampled over its reach, on the ground of every other route. Returns
## the number of proxies that reach into the room of another route.
func _proxies(course: RaceCourse, strips: Array[Strip], label: String) -> int:
	var on_other: PackedInt32Array = PackedInt32Array()
	var inside: PackedInt32Array = PackedInt32Array()
	var proxies: Array[CollisionProxy] = course.build_proxies()
	for proxy: CollisionProxy in proxies:
		var a: int = proxy.route_id
		var shift: float = proxy.schedule.delta_lateral if proxy.schedule != null else 0.0
		var rise: float = proxy.schedule.delta_height if proxy.schedule != null else 0.0
		var low: float = 0.0 if proxy.is_gap() else proxy.height_min + minf(rise, 0.0)
		var high: float = 0.0 if proxy.is_gap() else proxy.height_max + maxf(rise, 0.0)
		var from_s: float = RaceCourse.reach_start(proxy)
		var to_s: float = RaceCourse.reach_end(proxy)
		var from_side: float = proxy.lateral_min + minf(shift, 0.0)
		var to_side: float = proxy.lateral_max + maxf(shift, 0.0)
		var rows: int = maxi(ceili((to_s - from_s) / PROXY_STEP_M), 1)
		var columns: int = maxi(ceili((to_side - from_side) / PROXY_ACROSS_M), 1)
		var stands: bool = false
		var reaches: bool = false
		for row: int in rows + 1:
			var s: float = from_s + (to_s - from_s) * float(row) / float(rows)
			for column: int in columns + 1:
				var lateral: float = from_side + (to_side - from_side) * float(column) / float(columns)
				var point: Vector3 = course.to_world(a, s, lateral, 0.0)
				for other: Strip in strips:
					if other.route_id == a:
						continue
					var place: PackedFloat64Array = _locate(course, other, point.x, point.z)
					if place.is_empty():
						continue
					stands = true
					var above: float = point.y - place[2]
					if above + high > -LEVEL_M and above + low < _headroom - LEVEL_M:
						reaches = true
		if stands:
			on_other.append(proxy.id)
		if reaches:
			inside.append(proxy.id)
	_say(("AFTER_PROXIES course=%s proxies=%d on_ground_of_another_route=%d ids=%s"
			+ " inside_the_room_of_that_route=%d ids=%s") % [label, proxies.size(),
			on_other.size(), on_other, inside.size(), inside])
	return inside.size()


## The runs on the Phase 03 course at one rate and speed. Returns the ticks in which a surface of
## another route lay inside the body of the racer or nearer than the room.
func _runs(course: RaceCourse, strips: Array[Strip], rate: int, speed: float) -> int:
	var fork: RouteConnector = course.connectors[0]
	var merge: RouteConnector = course.connectors[1]
	var short_fork: RouteConnector = course.connectors[2]
	var short_merge: RouteConnector = course.connectors[3]
	var right: float = float(InputFrame.LANE_RIGHT)
	var left: float = float(InputFrame.LANE_LEFT)
	var jump: float = float(InputFrame.JUMP)
	var none: PackedFloat64Array = PackedFloat64Array()
	var cut: int = 0
	# The reviewer's PROBE_RAMP: lane 1 at the fork, then two lanes to the right behind it.
	cut += _run(course, strips, "main route behind the fork of U06, lane 1 to lane 3", rate, speed,
			fork.from_s - 4.0, 1, PackedFloat64Array([0.0, fork.from_s + 0.01, right, 0.0,
			fork.from_s + 0.01, right]), fork.from_s + 55.0)
	# The reviewer's PROBE_CLIMB (lane 3), and every other lane of the main route.
	for lane: int in course.lane_count:
		cut += _run(course, strips, "main route before the merge of R04, lane %d, no input" % lane,
				rate, speed, merge.to_s - 46.0, lane, none, merge.to_s + 4.0)
	# The reviewer's PROBE_JUMP: the low barricade and the gap of the main route beside the deck.
	for proxy: CollisionProxy in course.build_proxies():
		if (proxy.route_id != 0 or proxy.s_min < fork.from_s + 24.0
				or proxy.s_max > merge.to_s - 24.0
				or not (proxy.is_gap() or proxy.has_tag(CollisionProxy.TAG_LOW))):
			continue
		var middle: float = 0.5 * (proxy.s_min + proxy.s_max)
		var lane: int = 0
		for candidate: int in course.lane_count:
			if absf(course.lane_center(candidate)
					- 0.5 * (proxy.lateral_min + proxy.lateral_max)) < 0.5:
				lane = candidate
		cut += _run(course, strips, "main route, a jump over proxy %d (%s, %s to %s m, lane %d)"
				% [proxy.id, proxy.kind_tag(), proxy.s_min, proxy.s_max, lane], rate, speed,
				middle - 10.0, lane, PackedFloat64Array([0.0, middle - 0.5 * _air_seconds * speed,
				jump]), middle + 8.0)
	# The branch: lane 3 of the main route at the fork is lane 1 of the branch.
	cut += _run(course, strips, "elevated branch from its fork to its merge, lane 1, no input",
			rate, speed, fork.from_s - 4.0, 3, none, merge.to_s + 4.0)
	# F01: the main route past both ends of the shortcut, in the lanes that the shortcut takes.
	cut += _run(course, strips, "main route past the shortcut of F01, lane 2 to 0, then lane 1",
			rate, speed, short_fork.from_s - 4.0, 2, PackedFloat64Array([0.0,
			short_fork.from_s + 0.01, left, 0.0, short_fork.from_s + 0.01, left, 0.0,
			short_fork.from_s + 22.0, right]), short_merge.to_s + 4.0)
	# F01: the shortcut itself, around its two blockers.
	cut += _run(course, strips, "shortcut of F01 from its fork to its merge, lane 1, 0, 1", rate,
			speed, short_fork.from_s - 4.0, 1, PackedFloat64Array([2.0, 21.0, left, 2.0, 30.0,
			right]), short_merge.to_s + 4.0)
	return cut


## One racer from `start_s` in `lane` of route 0 until it is at `stop_s` of route 0. `presses`
## holds a route, a position and the input bits for each press, in order: a press is made once,
## on the first tick on which the racer is on that route at or beyond that position (a lane change
## when the racer is in one lane). Returns the ticks in which a surface of another route lay
## inside its body or nearer than the room.
func _run(course: RaceCourse, strips: Array[Strip], what: String, rate: int, speed: float,
		start_s: float, lane: int, presses: PackedFloat64Array, stop_s: float) -> int:
	var simulation: RaceSimulation = Launch.race_at(rate, speed, course, start_s, lane)
	if simulation == null:
		_say("AFTER_RUN what=%s rate=%d speed=%s error=no race" % [what, rate, speed])
		return 1
	var probe: RacerState = RacerState.new()
	var events: Array[RaceEvent] = []
	var routes: PackedInt32Array = PackedInt32Array()
	var lanes: PackedInt32Array = PackedInt32Array()
	var next_press: int = 0
	var ticks: int = 0
	var on_other: int = 0
	var near: int = 0
	var inside: int = 0
	var highest: float = 0.0
	var least_above: float = INF
	var first_shared: String = "none"
	var last_shared: String = "none"
	var first_cut: String = "none"
	var last_cut: String = "none"
	simulation.copy_racer_to(0, probe)
	for index: int in LIMIT_SECONDS * rate:
		var bits: int = 0
		if next_press < presses.size() / 3:
			var wanted: int = int(presses[3 * next_press + 2])
			var change: bool = wanted == InputFrame.LANE_LEFT or wanted == InputFrame.LANE_RIGHT
			if (probe.motion.route_id == int(presses[3 * next_press])
					and probe.motion.s >= presses[3 * next_press + 1]
					and (not change or probe.motion.lane_from == probe.motion.lane_to)):
				bits = wanted
				next_press += 1
		var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), bits)]
		events.append_array(simulation.step(inputs))
		simulation.copy_racer_to(0, probe)
		var motion: MotionState = probe.motion
		var route: int = motion.route_id
		ticks += 1
		if not routes.has(route):
			routes.append(route)
		if not lanes.has(motion.lane_to):
			lanes.append(motion.lane_to)
		highest = maxf(highest, motion.height)
		var frame: Transform3D = course.centerline_transform(route, motion.s)
		var feet: Vector3 = frame.origin + frame.basis.x * motion.lateral + frame.basis.y * motion.height
		var where: String = "route %d at %.2f m" % [route, motion.s]
		var shared_now: bool = false
		var near_now: bool = false
		var inside_now: bool = false
		for side: float in [-_body_half, 0.0, _body_half]:
			var point: Vector3 = feet + frame.basis.x * side
			for other: Strip in strips:
				if other.route_id == route:
					continue
				var place: PackedFloat64Array = _locate(course, other, point.x, point.z)
				if place.is_empty():
					continue
				shared_now = true
				var apart: float = absf(frame.origin.y - place[2])
				if apart > LEVEL_M and apart < _headroom - LEVEL_M:
					near_now = true
				if place[2] > feet.y + LEVEL_M:
					least_above = minf(least_above, place[2] - feet.y - _standing)
					if place[2] < feet.y + _standing - LEVEL_M:
						inside_now = true
		if shared_now:
			on_other += 1
			first_shared = where if first_shared == "none" else first_shared
			last_shared = where
		near += 1 if near_now else 0
		inside += 1 if inside_now else 0
		if near_now or inside_now:
			first_cut = where if first_cut == "none" else first_cut
			last_cut = where
		if route == 0 and motion.s >= stop_s:
			break
	_say(("AFTER_RUN what=%s rate=%d speed=%s start_s=%s routes=%s lanes=%s presses=%d of %d"
			+ " ticks=%d ticks_on_ground_of_another_route=%d (%s to %s)"
			+ " ticks_with_another_surface_nearer_than_the_room=%d"
			+ " ticks_with_a_surface_of_another_route_inside_the_body=%d (%s to %s)"
			+ " feet_max_m=%s head_max_m=%s least_room_between_the_head_and_a_surface_above_m=%s"
			+ " hits=%d falls=%d end=route %d at %.2f m") % [what, rate, speed, start_s, routes,
			lanes, next_press, presses.size() / 3, ticks, on_other, first_shared, last_shared, near,
			inside, first_cut, last_cut, snappedf(highest, 0.001),
			snappedf(highest + _standing, 0.001), _metres(least_above),
			Kit.events_of(events, RaceEvents.HIT).size(),
			Kit.events_of(events, RaceEvents.FELL).size(), probe.motion.route_id, probe.motion.s])
	return near + inside


## The layout that the review found, made by hand: a main route of five lanes, and a branch of
## three lanes that leaves its lanes 2 to 4 at 50 m, climbs to the deck over 4 to 16 m straight
## over them and comes down over 84 to 96 m to merge at 150 m. Returns 1 if the probe names it.
func _review_layout() -> int:
	var course: RaceCourse = RaceCourse.new()
	course.course_id = &"review_layout"
	course.lane_count = 5
	course.lane_width_m = Table.LANE_WIDTH_M
	course.route_length_m = 200.0
	course.finish_s = 190.0
	course.start_lanes = PackedInt32Array([2, 1, 3, 0])
	course.shape_keys = Segments.layout().shape_keys
	course.shapes = Segments.layout().shapes
	var routes: Array[CourseRoute] = [CourseRoute.create(100.0, 3, PackedInt32Array(),
			PackedFloat64Array(), PackedFloat64Array([4.0, 16.0, 84.0, 96.0]),
			PackedFloat64Array([0.0, Table.DECK_M, Table.DECK_M, 0.0]))]
	course.routes = routes
	var connectors: Array[RouteConnector] = [
		RouteConnector.create(RouteConnector.Kind.FORK, 0, 50.0, 1, 0.0,
				PackedInt32Array([2, 3, 4]), PackedInt32Array([0, 1, 2])),
		RouteConnector.create(RouteConnector.Kind.MERGE, 1, 100.0, 0, 150.0,
				PackedInt32Array([0, 1, 2]), PackedInt32Array([2, 3, 4])),
	]
	course.connectors = connectors
	var anchors: Array[RecoveryAnchor] = [RecoveryAnchor.create(1, 2.0, 1)]
	course.anchors = anchors
	# A blocker of the main route under the ramp, as the lane-4 blocker of the old U06.
	course.row_s = PackedFloat64Array([60.0])
	course.row_cells = PackedStringArray(["....B"])
	_say("AFTER_FIXTURE review_layout RaceCourse.problems=%s" % course.problems())
	_say("AFTER_FIXTURE review_layout RouteClearance.problems=%s"
			% RouteClearance.problems(course, _headroom))
	var strips: Array[Strip] = _measure(course)
	var inside: int = _all_ground(course, strips, "review_layout")
	var reaching: int = _proxies(course, strips, "review_layout")
	var cut: int = 0
	for rate: int in Kit.RATES:
		for speed: float in SPEEDS:
			cut += _run(course, strips, "review layout, main route in lane 3 behind the fork",
					rate, speed, 50.5, 3, PackedFloat64Array(), 75.0)
	_say(("AFTER_FIXTURE review_layout samples_inside_the_room=%d proxies_inside_a_room=%d"
			+ " ticks_with_a_surface_inside_the_body_or_nearer_than_the_room=%d") % [inside,
			reaching, cut])
	return 1 if inside > 0 and reaching > 0 and cut > 0 else 0


## U06 with the climb of its branch 12 m earlier, in the Phase 03 course: the ramp rises out of
## ground that the main route still crosses while it swings away. Returns 1 if the assembler and
## the brute force both name it.
func _early_climb() -> int:
	var source: TrackSegmentDefinition = Segments.registry().find(&"U06")
	var early: TrackSegmentDefinition = Segments.copy_with_track(source, 1)
	_say("AFTER_FIXTURE early_climb the branch of U06 climbs over %s m; here over [14.0, 26.0] m"
			% source.tracks[1].elevation_s)
	early.tracks[1].elevation_s = PackedFloat64Array([14.0, 26.0])
	var assembly: CourseAssembly = TrackAssembler.assemble(Segments.layout(),
			Segments.registry_with(early))
	_say("AFTER_FIXTURE early_climb the assembler: course=%s valid=%s problems=%s" % [
			assembly.course != null, assembly.is_valid(), assembly.problems])
	if assembly.course == null:
		return 0
	_say("AFTER_FIXTURE early_climb RaceCourse.problems=%s" % assembly.course.problems())
	var inside: int = _all_ground(assembly.course, _measure(assembly.course), "early_climb")
	return 1 if inside > 0 and not assembly.is_valid() else 0


## A distance as text; "none" for one that was never measured.
func _metres(value: float) -> String:
	return "none" if is_inf(value) else str(snappedf(value, 0.001))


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
		print("AFTER_ERROR cannot write %s" % OUT_PATH)
	else:
		file.store_string("\n".join(_lines) + "\n")
		file.close()
	quit(code)
