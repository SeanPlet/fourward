extends SceneTree
## Reviewer probe of REV-03-segment-templates, cycle 2 (re-review after the repair
## 03-segment-templates-fix1-1). No part of the test suite; it changes no project file and writes
## one text file beside itself:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-segment-templates/clearance_probe.gd
## Brute force through the world mapping that the presentation uses
## (`RaceCourse.centerline_transform`), without `RouteClearance`: every 0.25 m of every route and
## every 0.1 m across it, is the point on the ground of another route, and how far apart are the
## two surfaces there; the whole footprint of every proxy on the ground of other routes; both sides
## of every connector; a route near itself; the steps of every centreline; and racers stepped in
## `RaceSimulation` through the fork of U06 and the merge of R04. The same survey, coarser across,
## for each template alone. Exit code 0 when the probe ran, 2 when the course was not assembled.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Table := preload("res://tests/track_generation/segment_table.gd")
const Launch := preload("res://tests/flow/launch_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const OUT_PATH: String = ("res://development/autonomy/evidence/REV-03-segment-templates/"
		+ "clearance_probe_output.txt")
const STEP_S: float = 0.25
const INSET_M: float = 0.02
const BUCKET_M: float = 8.0
const LEVEL_M: float = 0.001
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const KEY_SHIFT: int = 4096
const KEY_STEP: int = 8192

var _lines: PackedStringArray = PackedStringArray()
var _course: RaceCourse = null
var _headroom: float = 0.0
var _found_sq: float = INF
var _half: PackedFloat64Array = PackedFloat64Array()
var _length: PackedFloat64Array = PackedFloat64Array()
var _x: Array[PackedFloat64Array] = []
var _z: Array[PackedFloat64Array] = []
var _fx: Array[PackedFloat64Array] = []
var _fz: Array[PackedFloat64Array] = []
var _buckets: Array[Dictionary] = []


func _initialize() -> void:
	var assembly: CourseAssembly = Segments.course()
	if assembly == null or not assembly.is_valid():
		_say("CLEAR_ERROR the course is not assembled")
		_finish(2)
		return
	var movement: MovementConfig = Kit.load_movement()
	_headroom = Segments.layout().headroom_m
	_say(("CLEAR_SETUP headroom_m=%s standing_m=%s apex_m=%s step_along_m=%s inset_m=%s"
			+ " one_surface_within_m=%s") % [_headroom, movement.standing_height_m,
			movement.jump_apex_m, STEP_S, INSET_M, LEVEL_M])
	var bad: int = _survey(assembly.course, 0.1, true)
	for rate: int in Kit.RATES:
		for speed: float in SPEEDS:
			bad += _runs(rate, speed, movement.standing_height_m)
	for id: StringName in Table.FILES:
		var alone: CourseAssembly = Segments.alone(id)
		if alone == null or not alone.is_valid():
			_say("CLEAR_ERROR the template %s alone is not assembled" % id)
			bad += 1
			continue
		bad += _survey(alone.course, 0.25, false)
	_say("CLEAR_SUMMARY places_and_ticks_that_break_the_room=%d" % bad)
	_finish(0)


## The whole survey of one course. Returns the number of places that break the room.
func _survey(course: RaceCourse, lateral_step: float, detail: bool) -> int:
	_load(course)
	var bad: int = 0
	for a: int in course.route_count():
		for b: int in course.route_count():
			if a != b:
				bad += _pair(a, b, lateral_step, detail)
	bad += _proxy_check()
	bad += _connector_check(detail)
	bad += _self_check(detail)
	bad += _line_check(detail)
	_say("CLEAR_COURSE id=%s routes=%d lengths_m=%s proxies=%d connectors=%d bad=%d" % [
			course.course_id, course.route_count(), _length, course.build_proxies().size(),
			course.connectors.size(), bad])
	return bad


## The centreline of every route, sampled every `STEP_S`, in buckets of the ground.
func _load(course: RaceCourse) -> void:
	_course = course
	_half.clear()
	_length.clear()
	_x.clear()
	_z.clear()
	_fx.clear()
	_fz.clear()
	_buckets.clear()
	for route: int in course.route_count():
		var length: float = course.route_length_m
		if route > 0:
			length = course.routes[route - 1].length_m
		var count: int = ceili(length / STEP_S) + 1
		var xs: PackedFloat64Array = PackedFloat64Array()
		var zs: PackedFloat64Array = PackedFloat64Array()
		var fxs: PackedFloat64Array = PackedFloat64Array()
		var fzs: PackedFloat64Array = PackedFloat64Array()
		var buckets: Dictionary = {}
		for index: int in count:
			var frame: Transform3D = course.centerline_transform(route,
					minf(float(index) * STEP_S, length))
			xs.append(frame.origin.x)
			zs.append(frame.origin.z)
			fxs.append(-frame.basis.z.x)
			fzs.append(-frame.basis.z.z)
			var key: int = _key(frame.origin.x, frame.origin.z, 0, 0)
			var list: PackedInt32Array = buckets.get(key, PackedInt32Array())
			list.append(index)
			buckets[key] = list
		_half.append(0.5 * float(course.lane_count_on(route)) * course.lane_width_m)
		_length.append(length)
		_x.append(xs)
		_z.append(zs)
		_fx.append(fxs)
		_fz.append(fzs)
		_buckets.append(buckets)


func _key(x: float, z: float, shift_x: int, shift_z: int) -> int:
	return ((floori(x / BUCKET_M) + shift_x + KEY_SHIFT) * KEY_STEP
			+ floori(z / BUCKET_M) + shift_z + KEY_SHIFT)


## The sample of the centreline of a route nearest to a point of the ground, among the buckets
## `ring` around the point; -1 if there is none. `_found_sq` is its distance, squared.
func _nearest(route: int, x: float, z: float, ring: int) -> int:
	var best: int = -1
	_found_sq = INF
	var buckets: Dictionary = _buckets[route]
	var xs: PackedFloat64Array = _x[route]
	var zs: PackedFloat64Array = _z[route]
	for shift_x: int in range(-ring, ring + 1):
		for shift_z: int in range(-ring, ring + 1):
			var key: int = _key(x, z, shift_x, shift_z)
			if not buckets.has(key):
				continue
			var list: PackedInt32Array = buckets[key]
			for index: int in list:
				var from_x: float = xs[index] - x
				var from_z: float = zs[index] - z
				var distance: float = from_x * from_x + from_z * from_z
				if distance < _found_sq:
					_found_sq = distance
					best = index
	return best


## Where a point of the ground lies on a route: its position along the route, its metres to the
## right of the centreline and the height of the surface there. Empty if the route does not cover
## the point (`INSET_M` inside its edges, between its two ends).
func _locate(route: int, x: float, z: float) -> PackedFloat64Array:
	var none: PackedFloat64Array = PackedFloat64Array()
	var best: int = _nearest(route, x, z, 1)
	if best < 0:
		return none
	var length: float = _length[route]
	var s: float = minf(float(best) * STEP_S, length)
	var forward: float = ((x - _x[route][best]) * _fx[route][best]
			+ (z - _z[route][best]) * _fz[route][best])
	var lateral: float = 0.0
	var height: float = 0.0
	for step: int in 8:
		s = clampf(s + forward, 0.0, length)
		var frame: Transform3D = _course.centerline_transform(route, s)
		var from_x: float = x - frame.origin.x
		var from_z: float = z - frame.origin.z
		forward = -(from_x * frame.basis.z.x + from_z * frame.basis.z.z)
		lateral = from_x * frame.basis.x.x + from_z * frame.basis.x.z
		height = frame.origin.y
		if absf(forward) < 0.0005:
			break
	if absf(forward) > 0.005 or absf(lateral) > _half[route] - INSET_M:
		return none
	return PackedFloat64Array([s, lateral, height])


## Every point of route `a` on the ground of route `b`: one surface, far enough apart, or neither.
func _pair(a: int, b: int, lateral_step: float, detail: bool) -> int:
	var reach: float = _half[a] - INSET_M
	var near: float = _half[a] + _half[b] + 1.0
	var one: PackedFloat64Array = PackedFloat64Array()
	var apart: PackedFloat64Array = PackedFloat64Array()
	var between: PackedFloat64Array = PackedFloat64Array()
	var one_on_b: Vector2 = Vector2(INF, -INF)
	var least: float = INF
	var most: float = 0.0
	var samples: int = 0
	for index: int in _x[a].size():
		_nearest(b, _x[a][index], _z[a][index], 2)
		if _found_sq > near * near:
			continue
		var s: float = minf(float(index) * STEP_S, _length[a])
		var frame: Transform3D = _course.centerline_transform(a, s)
		var kinds: int = 0
		var lateral: float = -reach
		while true:
			var point: Vector3 = frame.origin + frame.basis.x * lateral
			var at: PackedFloat64Array = _locate(b, point.x, point.z)
			if not at.is_empty():
				var gap: float = absf(frame.origin.y - at[2])
				if gap <= LEVEL_M:
					kinds |= 1
					one_on_b = Vector2(minf(one_on_b.x, at[0]), maxf(one_on_b.y, at[0]))
				elif gap >= _headroom - LEVEL_M:
					kinds |= 2
				else:
					kinds |= 4
					samples += 1
					least = minf(least, gap)
					most = maxf(most, gap)
			if lateral >= reach:
				break
			lateral = minf(lateral + lateral_step, reach)
		if (kinds & 1) != 0:
			one.append(s)
		if (kinds & 2) != 0:
			apart.append(s)
		if (kinds & 4) != 0:
			between.append(s)
	if detail or samples > 0:
		_say(("CLEAR_PAIR course=%s route=%d on_ground_of_route=%d one_surface_at=%s"
				+ " (route %d: %s) apart_by_the_room_at=%s neither_at=%s neither_samples=%d"
				+ " neither_gap_m=%s") % [_course.course_id, a, b, _ranges(one), b,
				"none" if one.is_empty() else "%.2f to %.2f m" % [one_on_b.x, one_on_b.y],
				_ranges(apart), _ranges(between), samples,
				"none" if samples == 0 else "%.3f to %.3f" % [least, most]])
	return samples


## The whole footprint of every proxy, on the ground of every other route: inside its room?
func _proxy_check() -> int:
	var bad: int = 0
	for proxy: CollisionProxy in _course.build_proxies():
		var a: int = proxy.route_id
		var shift: float = proxy.schedule.delta_lateral if proxy.schedule != null else 0.0
		var rise: float = proxy.schedule.delta_height if proxy.schedule != null else 0.0
		var low: float = 0.0 if proxy.is_gap() else proxy.height_min + minf(rise, 0.0)
		var high: float = 0.0 if proxy.is_gap() else proxy.height_max + maxf(rise, 0.0)
		var to_s: float = RaceCourse.reach_end(proxy)
		var to_lateral: float = proxy.lateral_max + maxf(shift, 0.0)
		var found: Dictionary = {}
		var s: float = RaceCourse.reach_start(proxy)
		while true:
			var frame: Transform3D = _course.centerline_transform(a, s)
			var lateral: float = proxy.lateral_min + minf(shift, 0.0)
			while true:
				var point: Vector3 = frame.origin + frame.basis.x * lateral
				for b: int in _course.route_count():
					if b == a:
						continue
					var at: PackedFloat64Array = _locate(b, point.x, point.z)
					if at.is_empty():
						continue
					var above: float = frame.origin.y - at[2]
					if above + high > -LEVEL_M and above + low < _headroom - LEVEL_M:
						var span: Vector2 = found.get(b, Vector2(at[0], at[0]))
						found[b] = Vector2(minf(span.x, at[0]), maxf(span.y, at[0]))
				if lateral >= to_lateral:
					break
				lateral = minf(lateral + 0.1, to_lateral)
			if s >= to_s:
				break
			s = minf(s + STEP_S, to_s)
		for b: int in found:
			var span: Vector2 = found[b]
			bad += 1
			_say(("CLEAR_PROXY course=%s id=%d kind=%s route=%d s=%s..%s stands_on_ground_of_route=%d"
					+ " at %.2f to %.2f m of it, inside its room") % [_course.course_id, proxy.id,
					proxy.kind_tag(), a, proxy.s_min, proxy.s_max, b, span.x, span.y])
	return bad


## Both sides of every connector, lane by lane, in the world.
func _connector_check(detail: bool) -> int:
	var bad: int = 0
	for index: int in _course.connectors.size():
		var connector: RouteConnector = _course.connectors[index]
		var from: Transform3D = _course.centerline_transform(connector.from_route,
				connector.from_s)
		var to: Transform3D = _course.centerline_transform(connector.to_route, connector.to_s)
		var flat: float = 0.0
		var rise: float = 0.0
		for lane: int in mini(connector.from_lanes.size(), connector.to_lanes.size()):
			var here: Vector3 = _course.to_world(connector.from_route, connector.from_s,
					_course.lane_center_on(connector.from_route, connector.from_lanes[lane]), 0.0)
			var there: Vector3 = _course.to_world(connector.to_route, connector.to_s,
					_course.lane_center_on(connector.to_route, connector.to_lanes[lane]), 0.0)
			flat = maxf(flat, Vector2(here.x - there.x, here.z - there.z).length())
			rise = maxf(rise, absf(here.y - there.y))
		var turn: float = rad_to_deg(from.basis.z.angle_to(to.basis.z))
		var broken: bool = (flat > 0.01 or turn > 0.05
				or (connector.kind != RouteConnector.Kind.DROP and rise > LEVEL_M))
		if broken:
			bad += 1
		if detail or broken:
			_say(("CLEAR_CONNECTOR course=%s index=%d kind=%d route %d at %s m to route %d at %s m"
					+ " lanes=%s->%s lanes_apart_flat_max_m=%.5f heights_apart_max_m=%.5f"
					+ " headings_apart_deg=%.4f") % [_course.course_id, index, connector.kind,
					connector.from_route, connector.from_s, connector.to_route, connector.to_s,
					connector.from_lanes, connector.to_lanes, flat, rise, turn])
	return bad


## A route that comes within its own width of itself, 30 m or more further along.
func _self_check(detail: bool) -> int:
	var bad: int = 0
	for a: int in _course.route_count():
		var width_sq: float = 4.0 * _half[a] * _half[a]
		var close: PackedFloat64Array = PackedFloat64Array()
		var buckets: Dictionary = _buckets[a]
		for index: int in range(0, _x[a].size(), 4):
			var hit: bool = false
			for shift_x: int in range(-2, 3):
				for shift_z: int in range(-2, 3):
					var key: int = _key(_x[a][index], _z[a][index], shift_x, shift_z)
					if hit or not buckets.has(key):
						continue
					var list: PackedInt32Array = buckets[key]
					for other: int in list:
						var from_x: float = _x[a][other] - _x[a][index]
						var from_z: float = _z[a][other] - _z[a][index]
						if (float(absi(other - index)) * STEP_S >= 30.0
								and from_x * from_x + from_z * from_z < width_sq):
							hit = true
							break
			if hit:
				close.append(float(index) * STEP_S)
		bad += close.size()
		if detail or not close.is_empty():
			_say("CLEAR_SELF course=%s route=%d within_its_own_width_of_itself_at=%s" % [
					_course.course_id, a, _ranges(close)])
	return bad


## The steps of every centreline: a step of `STEP_S` along the route is that far in the world,
## and how fast the route turns at most.
func _line_check(detail: bool) -> int:
	var bad: int = 0
	for a: int in _course.route_count():
		var error: float = 0.0
		var turn: float = 0.0
		var turn_s: float = 0.0
		for index: int in range(1, _x[a].size()):
			var along: float = (minf(float(index) * STEP_S, _length[a])
					- float(index - 1) * STEP_S)
			if along < 0.5 * STEP_S:
				continue
			var from_x: float = _x[a][index] - _x[a][index - 1]
			var from_z: float = _z[a][index] - _z[a][index - 1]
			error = maxf(error, absf(sqrt(from_x * from_x + from_z * from_z) - along))
			var angle: float = rad_to_deg(Vector2(_fx[a][index], _fz[a][index]).angle_to(
					Vector2(_fx[a][index - 1], _fz[a][index - 1])))
			if absf(angle) / along > turn:
				turn = absf(angle) / along
				turn_s = float(index) * STEP_S
		if error > 0.01:
			bad += 1
		if detail or error > 0.01:
			_say(("CLEAR_LINE course=%s route=%d samples=%d step_error_max_m=%.5f"
					+ " turn_max_deg_per_m=%.3f at %.2f m") % [_course.course_id, a, _x[a].size(),
					error, turn, turn_s])
	return bad


## Racers of the assembled course through the fork of U06 and the merge of R04.
func _runs(rate: int, speed: float, standing: float) -> int:
	var fork: RouteConnector = null
	var merge: RouteConnector = null
	for connector: RouteConnector in _course.connectors:
		if connector.kind == RouteConnector.Kind.FORK and connector.to_route == 1:
			fork = connector
		if connector.kind == RouteConnector.Kind.MERGE and connector.from_route == 1:
			merge = connector
	if fork == null or merge == null:
		_say("CLEAR_ERROR no fork or no merge of route 1")
		return 1
	var bad: int = 0
	# Stays on the main route in lane 1, then two lanes to the right behind the fork.
	bad += _run("RAMP", rate, speed, fork.from_s - 4.0, 1, 2, fork.from_s, fork.from_s + 40.0,
			40.0, standing)
	# Lane 3 of the main route from before R04 through its climb and its swing, no input.
	bad += _run("CLIMB", rate, speed, merge.to_s - 46.0, 3, 0, 0.0, merge.to_s + 8.0, INF,
			standing)
	# Lane 3 into the fork, no input.
	bad += _run("FORK", rate, speed, fork.from_s - 4.0, 3, 0, 0.0, fork.from_s + 60.0, 60.0,
			standing)
	# Lane 1 of the branch (lane 3 of the fork) over its last 50 m and through the merge.
	bad += _run("MERGE", rate, speed, fork.from_s - 4.0, 3, 0, 0.0, merge.to_s + 8.0, INF,
			standing)
	return bad


## One racer from `start_s` of route 0 in `lane`; `presses` lane changes to the right behind
## `press_after_s`. For every tick: is the racer on ground of another route, and is the surface of
## that route its own surface, inside its body, or nearer than the room.
func _run(label: String, rate: int, speed: float, start_s: float, lane: int, presses: int,
		press_after_s: float, stop_s: float, branch_stop_s: float, standing: float) -> int:
	var simulation: RaceSimulation = Launch.race_at(rate, speed, _course, start_s, lane)
	if simulation == null:
		_say("CLEAR_RUN %s rate=%d speed=%s error=no race" % [label, rate, speed])
		return 1
	var probe: RacerState = RacerState.new()
	var events: Array[RaceEvent] = []
	var routes: PackedInt32Array = PackedInt32Array()
	var lanes: PackedInt32Array = PackedInt32Array()
	var inside: PackedFloat64Array = PackedFloat64Array()
	var shared: int = 0
	var in_body: int = 0
	var pressed: int = 0
	var ticks: int = 0
	simulation.copy_racer_to(0, probe)
	for index: int in 40 * rate:
		var bits: int = 0
		if (pressed < presses and probe.motion.route_id == 0
				and probe.motion.s > press_after_s + 0.01
				and probe.motion.lane_from == probe.motion.lane_to):
			bits = InputFrame.LANE_RIGHT
			pressed += 1
		var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), bits)]
		events.append_array(simulation.step(inputs))
		simulation.copy_racer_to(0, probe)
		ticks += 1
		var route: int = probe.motion.route_id
		if not routes.has(route):
			routes.append(route)
		if not lanes.has(probe.motion.lane_to):
			lanes.append(probe.motion.lane_to)
		var frame: Transform3D = _course.centerline_transform(route, probe.motion.s)
		var point: Vector3 = frame.origin + frame.basis.x * probe.motion.lateral
		var feet: float = frame.origin.y + probe.motion.height
		for b: int in _course.route_count():
			if b == route:
				continue
			var at: PackedFloat64Array = _locate(b, point.x, point.z)
			if at.is_empty():
				continue
			var gap: float = absf(at[2] - frame.origin.y)
			if gap <= LEVEL_M:
				shared += 1
			elif gap < _headroom - LEVEL_M:
				inside.append(probe.motion.s)
			if at[2] > feet + LEVEL_M and at[2] < feet + standing:
				in_body += 1
		if ((route == 0 and probe.motion.s >= stop_s)
				or (route != 0 and probe.motion.s >= branch_stop_s)):
			break
	_say(("CLEAR_RUN %s rate=%d speed=%s start_s=%s lane=%d ticks=%d routes=%s lanes=%s presses=%d"
			+ " ticks_on_ground_shared_as_one_surface=%d"
			+ " ticks_with_a_surface_of_another_route_inside_the_body=%d"
			+ " ticks_with_such_a_surface_nearer_than_the_room=%d %s hits=%d falls=%d"
			+ " end_route=%d end_s=%.2f") % [label, rate, speed, start_s, lane, ticks, routes,
			lanes, pressed, shared, in_body, inside.size(), _span(inside),
			Kit.events_of(events, RaceEvents.HIT).size(),
			Kit.events_of(events, RaceEvents.FELL).size(), probe.motion.route_id,
			probe.motion.s])
	return in_body + inside.size()


## The first and the last of the positions of a run, as text.
func _span(values: PackedFloat64Array) -> String:
	if values.is_empty():
		return "from_s=none to_s=none"
	return "from_s=%.2f to_s=%.2f" % [values[0], values[values.size() - 1]]


## Ascending positions as stretches.
func _ranges(values: PackedFloat64Array) -> String:
	if values.is_empty():
		return "none"
	var parts: PackedStringArray = PackedStringArray()
	var start: float = values[0]
	var last: float = values[0]
	for index: int in range(1, values.size()):
		if values[index] - last > 1.5:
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
		print("CLEAR_ERROR cannot write %s" % OUT_PATH)
	else:
		file.store_string("\n".join(_lines) + "\n")
		file.close()
	quit(code)
