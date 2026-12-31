class_name RouteClearance
extends RefCounted
## The clearance between the routes of a course (03 "Routes diverge and rejoin visibly without
## invisible walls or camera clipping"; 09 tier A "no ... fake platforms on playable routes";
## docs/TRACK_SEGMENT_GUIDE.md section 9; docs/TECHNICAL_PLAN.md TD-060). The simulation keeps the
## routes apart, so nothing in it stops a course whose routes lie in each other in the world: a
## ramp that rises through the open lanes of another route, a deck that a jump reaches, a hazard
## of one route on the ground of another. This check reads the one world mapping of the course
## seen from above (`RaceCourse.plan_at`) and names such places. No node, no clock, no random
## source; `TrackAssembler` asks it for every course that it builds.
##
## The rules. (1) Where two routes cover the same ground, their surfaces are one surface (heights
## equal within `LEVEL_M`) or lie at least `headroom_m` apart. (2) No hazard of one route (a solid
## proxy or a gap) stands on ground that another route covers, inside the room of that route:
## from its surface to `headroom_m` above it. (3) The lanes that a connector joins coincide in
## the world, and the two routes run in one direction there.
##
## How. Each route is a strip: its lanes along its centreline, with a station every `STATION_M`
## metres and chunks of `CHUNK_STATIONS` stations with a box each. Where the boxes of two chunks
## of two routes overlap and the heights of the two chunks do not keep rule 1 by themselves, the
## two edges of each strip (`EDGE_M` inside it) are looked up on the other strip at every
## `SAMPLE_STATIONS`-th station, and the heights of the two surfaces there are compared; six
## points of the reach of every proxy are looked up the same way. The check resolves
## `SAMPLE_STATIONS * STATION_M` metres along a route and 1 cm across it; strips that touch edge
## to edge share no ground. On ground that two routes share in a curve, the position along the
## other route is known to about 0.3 m: shared ground is level there, or the check names it.
##
## The stations follow the knots of the centrelines as `RaceCourse.plan_at` does: a branch from
## the place and the direction of its start, a straight stretch by its direction, a stretch that
## turns by `CourseRoute.plan_at` on its two knots. For knots that ascend along their route.

## The metres between two stations of a route, and the stations of a chunk.
const STATION_M: float = 1.0
const CHUNK_STATIONS: int = 8
## Every this many stations the edges of a strip are looked up on the other strip.
const SAMPLE_STATIONS: int = 1
## A point nearer than this to the edge of a strip, in metres, is not on it.
const EDGE_M: float = 0.01
## Surfaces whose heights differ by less than this, in metres, are one surface.
const LEVEL_M: float = 0.001
## A chunk whose chord is shorter than its length by less than this, in metres, is straight.
const STRAIGHT_M: float = 0.000000001
## On a chunk that is not straight, a point nearer than this to the edge of the strip is looked
## up again in the frame of the centreline at its own position.
const REFINE_M: float = 0.1
## The two sides of a connector lie within this of each other, in metres, and run in one
## direction within this, in radians (0.01 degree).
const CLOSURE_M: float = 0.01
const CLOSURE_RAD: float = 0.00017453292519943296
## The values of a station (across, along, cosine and sine of the heading) and of a box (least
## and most across, least and most along, 1.0 for a straight chunk).
const _FRAME: int = 4
const _BOX: int = 5
## A chunk of a route has the key `route * _CHUNK_KEY + chunk`.
const _CHUNK_KEY: int = 1000000
## On a chunk that is not straight, the station nearest to a point is found in this many steps.
const _FIND_STEPS: int = 4

var _course: RaceCourse = null
var _headroom_m: float = 0.0
## Per route: half its width, its length and the number of its stations.
var _half: PackedFloat64Array = PackedFloat64Array()
var _length: PackedFloat64Array = PackedFloat64Array()
var _stations: PackedInt32Array = PackedInt32Array()
## Per route: where it starts (across, along, the heading that its own knots are counted from,
## the cosine and the sine of that heading), the knots of its centreline, and where its own
## centreline is at each knot (across and along, from its start).
var _origins: Array[PackedFloat64Array] = []
var _knots_s: Array[PackedFloat64Array] = []
var _knots_deg: Array[PackedFloat64Array] = []
var _at_knots: Array[PackedFloat64Array] = []
## Per route: the knots of the height of its surface, and the lowest and the highest height of
## each of its chunks (NAN: not asked for yet).
var _heights_s: Array[PackedFloat64Array] = []
var _heights_m: Array[PackedFloat64Array] = []
var _low: Array[PackedFloat64Array] = []
var _high: Array[PackedFloat64Array] = []
## Per route: the frames of its stations (NAN across: not asked for yet), the boxes of its
## chunks and the box of the whole route.
var _frames: Array[PackedFloat64Array] = []
var _boxes: Array[PackedFloat64Array] = []
var _whole: Array[PackedFloat64Array] = []
## The pairs of chunks of two routes whose boxes overlap: route, chunk, route, chunk, the lower
## route first. And per chunk (by its key) the keys of the chunks of other routes that it is
## paired with.
var _pairs: PackedInt32Array = PackedInt32Array()
var _partners: Dictionary[int, PackedInt32Array] = {}
## Per pair of routes with a place that breaks the rule of the surfaces (the lower id times
## `RaceCourse.ROUTE_ID_STEP` plus the higher id): the first and the last such position on the
## route with the higher id, and the least distance between the two surfaces.
var _surface: Dictionary[int, PackedFloat64Array] = {}


## Reasons why the routes of `course` do not keep their room from each other, for a room of
## `headroom_m` above every surface: each starts with "route closure:", "surface clearance:" or
## "proxy clearance:". Empty when they do, and for a course of one route. For a course without
## problems (`RaceCourse.problems`).
static func problems(course: RaceCourse, headroom_m: float) -> PackedStringArray:
	if course == null or course.routes.is_empty():
		return PackedStringArray()
	var check: RouteClearance = RouteClearance.new()
	check._course = course
	check._headroom_m = headroom_m
	var found: PackedStringArray = check._closure_problems()
	check._measure()
	check._pair_up()
	found.append_array(check._surface_problems())
	found.append_array(check._proxy_problems())
	return found


## Rule 3: the first lane of the lane map of every connector, on both of its sides.
func _closure_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for index: int in _course.connectors.size():
		var connector: RouteConnector = _course.connectors[index]
		var from: PackedFloat64Array = _course.plan_at(connector.from_route, connector.from_s)
		var to: PackedFloat64Array = _course.plan_at(connector.to_route, connector.to_s)
		var from_right: float = _course.lane_center_on(connector.from_route,
				connector.from_lanes[0])
		var to_right: float = _course.lane_center_on(connector.to_route, connector.to_lanes[0])
		var across: float = (from[0] + from_right * cos(from[2])
				- to[0] - to_right * cos(to[2]))
		var along: float = (from[1] - from_right * sin(from[2])
				- to[1] + to_right * sin(to[2]))
		var apart: float = sqrt(across * across + along * along)
		if apart > CLOSURE_M:
			found.append(("route closure: connector %d joins lanes that lie %.2f m apart in the"
					+ " world: route %d at %.1f m and route %d at %.1f m") % [index, apart,
					connector.from_route, connector.from_s, connector.to_route, connector.to_s])
		var turn: float = absf(wrapf(from[2] - to[2], -PI, PI))
		if turn > CLOSURE_RAD:
			found.append(("route closure: connector %d joins routes that run %.2f degrees apart"
					+ " there: route %d at %.1f m and route %d at %.1f m") % [index,
					rad_to_deg(turn), connector.from_route, connector.from_s, connector.to_route,
					connector.to_s])
	return found


## The strips of the routes: where each starts, its own centreline at its knots, its stations at
## the ends of its chunks, and the boxes.
func _measure() -> void:
	for route_id: int in _course.route_count():
		var length: float = _course.route_length_m
		var knots_s: PackedFloat64Array = _course.centerline_s
		var knots_deg: PackedFloat64Array = _course.centerline_heading_deg
		var heights_s: PackedFloat64Array = _course.elevation_s
		var heights_m: PackedFloat64Array = _course.elevation_m
		if route_id > 0:
			var route: CourseRoute = _course.routes[route_id - 1]
			length = route.length_m
			knots_s = route.centerline_s
			knots_deg = route.centerline_heading_deg
			heights_s = route.elevation_s
			heights_m = route.elevation_m
		var knots: int = mini(knots_s.size(), knots_deg.size())
		if knots_s.size() != knots:
			knots_s = knots_s.slice(0, knots)
		# Each knot from the knot before it; the first from the start, in its own heading.
		var at_knots: PackedFloat64Array = PackedFloat64Array()
		for knot: int in knots:
			var before: int = maxi(knot - 1, 0)
			var length_m: float = knots_s[knot] - (knots_s[before] if knot > 0 else 0.0)
			var way: PackedFloat64Array = _stretch(knots_deg[before], knots_deg[knot], length_m,
					length_m)
			at_knots.append(way[0] + (at_knots[2 * before] if knot > 0 else 0.0))
			at_knots.append(way[1] + (at_knots[2 * before + 1] if knot > 0 else 0.0))
		# The heading of a branch is counted from the direction of the route that it leaves.
		var start: PackedFloat64Array = _course.plan_at(route_id, 0.0)
		var turn: float = start[2] - (deg_to_rad(knots_deg[0]) if knots > 0 else 0.0)
		_origins.append(PackedFloat64Array([start[0], start[1], turn, cos(turn), sin(turn)]))
		_knots_s.append(knots_s)
		_knots_deg.append(knots_deg)
		_at_knots.append(at_knots)
		_heights_s.append(heights_s)
		_heights_m.append(heights_m)
		var count: int = ceili(length / STATION_M) + 1
		var frames: PackedFloat64Array = PackedFloat64Array()
		frames.resize(count * _FRAME)
		frames.fill(NAN)
		_half.append(0.5 * float(_course.lane_count_on(route_id)) * _course.lane_width_m)
		_length.append(length)
		_stations.append(count)
		_frames.append(frames)
		_boxes.append(_boxes_of(route_id, frames))
		var unknown: PackedFloat64Array = PackedFloat64Array()
		unknown.resize(_boxes[route_id].size() / _BOX)
		unknown.fill(NAN)
		_low.append(unknown)
		_high.append(unknown.duplicate())


## Where the centreline of a route is at `s`, as `RaceCourse.plan_at` gives it: the metres
## across, the metres along and the heading in radians.
func _frame_at(route_id: int, s: float) -> PackedFloat64Array:
	var knots_s: PackedFloat64Array = _knots_s[route_id]
	var knots_deg: PackedFloat64Array = _knots_deg[route_id]
	var own: PackedFloat64Array = PackedFloat64Array([0.0, s, 0.0])
	# The number of knots at or before `s`: the stretch of `s` starts at the last of them.
	var after: int = knots_s.bsearch(s, false)
	if after > 0:
		var knot: int = after - 1
		var last: bool = after >= knots_s.size()
		own = _stretch(knots_deg[knot], knots_deg[knot] if last else knots_deg[after],
				0.0 if last else knots_s[after] - knots_s[knot], s - knots_s[knot])
		own[0] += _at_knots[route_id][2 * knot]
		own[1] += _at_knots[route_id][2 * knot + 1]
	elif not knots_s.is_empty():
		own = _stretch(knots_deg[0], knots_deg[0], 0.0, s)
	var origin: PackedFloat64Array = _origins[route_id]
	return PackedFloat64Array([
		origin[0] + own[0] * origin[3] + own[1] * origin[4],
		origin[1] - own[0] * origin[4] + own[1] * origin[3],
		origin[2] + own[2],
	])


## How far a stretch of a centreline has got `s` metres behind its start, if its heading turns
## from `from_deg` to `to_deg` degrees over its `length_m` metres: the metres across, the metres
## along and its heading there in radians. A stretch that keeps its heading runs straight; any
## other is the arc of `CourseRoute.plan_at`.
static func _stretch(from_deg: float, to_deg: float, length_m: float,
		s: float) -> PackedFloat64Array:
	if from_deg == to_deg:
		var heading: float = deg_to_rad(from_deg)
		return PackedFloat64Array([s * sin(heading), s * cos(heading), heading])
	return CourseRoute.plan_at(PackedFloat64Array([0.0, length_m]),
			PackedFloat64Array([from_deg, to_deg]), s)


## The boxes of the chunks of a route, whose frames are `frames`, and the box of the whole route
## (`_whole`). The box of a straight chunk holds its four corners. Any other holds its two ends,
## grown by half the width of the route and by the most that a line of its length can leave its
## chord.
func _boxes_of(route_id: int, frames: PackedFloat64Array) -> PackedFloat64Array:
	var count: int = _stations[route_id]
	var half: float = _half[route_id]
	var boxes: PackedFloat64Array = PackedFloat64Array()
	var whole: PackedFloat64Array = PackedFloat64Array([INF, -INF, INF, -INF])
	var from: int = _station(route_id, 0)
	var from_s: float = 0.0
	for first: int in range(0, count - 1, CHUNK_STATIONS):
		var last: int = mini(first + CHUNK_STATIONS, count - 1)
		var to: int = last * _FRAME
		var to_s: float = minf(float(last) * STATION_M, _length[route_id])
		# `_station`, written out: this loop meets every chunk of the course.
		var plan: PackedFloat64Array = _frame_at(route_id, to_s)
		frames[to] = plan[0]
		frames[to + 1] = plan[1]
		frames[to + 2] = cos(plan[2])
		frames[to + 3] = sin(plan[2])
		var across: float = frames[to] - frames[from]
		var along: float = frames[to + 1] - frames[from + 1]
		var length: float = to_s - from_s
		var chord: float = sqrt(across * across + along * along)
		var straight: bool = (length - chord < STRAIGHT_M and frames[from + 2] == frames[to + 2]
				and frames[from + 3] == frames[to + 3])
		var grow_across: float = half * absf(frames[from + 2])
		var grow_along: float = half * absf(frames[from + 3])
		if not straight:
			grow_across = half + 0.5 * sqrt(maxf(length * length - chord * chord, 0.0))
			grow_along = grow_across
		var low_across: float = minf(frames[from], frames[to]) - grow_across
		var high_across: float = maxf(frames[from], frames[to]) + grow_across
		var low_along: float = minf(frames[from + 1], frames[to + 1]) - grow_along
		var high_along: float = maxf(frames[from + 1], frames[to + 1]) + grow_along
		boxes.append(low_across)
		boxes.append(high_across)
		boxes.append(low_along)
		boxes.append(high_along)
		boxes.append(1.0 if straight else 0.0)
		whole[0] = minf(whole[0], low_across)
		whole[1] = maxf(whole[1], high_across)
		whole[2] = minf(whole[2], low_along)
		whole[3] = maxf(whole[3], high_along)
		from = to
		from_s = to_s
	_whole.append(whole)
	return boxes


## The position of a station on its route.
func _s_of(route_id: int, station: int) -> float:
	return minf(float(station) * STATION_M, _length[route_id])


## The index of the frame of a station in the frames of its route; the frame is worked out the
## first time.
func _station(route_id: int, station: int) -> int:
	var index: int = station * _FRAME
	if is_nan(_frames[route_id][index]):
		var plan: PackedFloat64Array = _frame_at(route_id, _s_of(route_id, station))
		_frames[route_id][index] = plan[0]
		_frames[route_id][index + 1] = plan[1]
		_frames[route_id][index + 2] = cos(plan[2])
		_frames[route_id][index + 3] = sin(plan[2])
	return index


## The height of the surface of a route at `s`, in metres above the start of the course.
func _height(route_id: int, s: float) -> float:
	return CourseRoute.profile_at(_heights_s[route_id], _heights_m[route_id], s)


## Notes the lowest and the highest height of the surface of a route over one of its chunks: at
## its two ends and at every knot of the height between them.
func _note_heights(route_id: int, chunk: int) -> void:
	if not is_nan(_low[route_id][chunk]):
		return
	var from_s: float = _s_of(route_id, chunk * CHUNK_STATIONS)
	var to_s: float = _s_of(route_id, mini((chunk + 1) * CHUNK_STATIONS, _stations[route_id] - 1))
	var knots_s: PackedFloat64Array = _heights_s[route_id]
	var knots_m: PackedFloat64Array = _heights_m[route_id]
	var first: float = CourseRoute.profile_at(knots_s, knots_m, from_s)
	var last: float = CourseRoute.profile_at(knots_s, knots_m, to_s)
	var low: float = minf(first, last)
	var high: float = maxf(first, last)
	for index: int in range(knots_s.bsearch(from_s), mini(knots_s.size(), knots_m.size())):
		if knots_s[index] > to_s:
			break
		low = minf(low, knots_m[index])
		high = maxf(high, knots_m[index])
	_low[route_id][chunk] = low
	_high[route_id][chunk] = high


## True if box `first` of the boxes `a` and box `second` of the boxes `b` share ground.
static func _overlap(a: PackedFloat64Array, first: int, b: PackedFloat64Array,
		second: int) -> bool:
	return (a[first] < b[second + 1] - EDGE_M and b[second] < a[first + 1] - EDGE_M
			and a[first + 2] < b[second + 3] - EDGE_M and b[second + 2] < a[first + 3] - EDGE_M)


## The chunk of a route that holds the position `s`.
func _chunk_of(route_id: int, s: float) -> int:
	return clampi(floori(s / (STATION_M * float(CHUNK_STATIONS))), 0,
			_boxes[route_id].size() / _BOX - 1)


## The pairs of chunks of two routes whose boxes overlap.
func _pair_up() -> void:
	var routes: int = _course.route_count()
	for a: int in routes:
		var boxes: PackedFloat64Array = _boxes[a]
		for b: int in range(a + 1, routes):
			var whole: PackedFloat64Array = _whole[b]
			if not _overlap(_whole[a], 0, whole, 0):
				continue
			var others: PackedFloat64Array = _boxes[b]
			for first: int in range(0, boxes.size(), _BOX):
				# `_overlap`, written out: this loop meets every chunk of the course.
				if (boxes[first] >= whole[1] - EDGE_M or whole[0] >= boxes[first + 1] - EDGE_M
						or boxes[first + 2] >= whole[3] - EDGE_M
						or whole[2] >= boxes[first + 3] - EDGE_M):
					continue
				for second: int in range(0, others.size(), _BOX):
					if (boxes[first] >= others[second + 1] - EDGE_M
							or others[second] >= boxes[first + 1] - EDGE_M
							or boxes[first + 2] >= others[second + 3] - EDGE_M
							or others[second + 2] >= boxes[first + 3] - EDGE_M):
						continue
					_pairs.append_array(PackedInt32Array([a, first / _BOX, b, second / _BOX]))
					_add_partner(a * _CHUNK_KEY + first / _BOX, b * _CHUNK_KEY + second / _BOX)
					_add_partner(b * _CHUNK_KEY + second / _BOX, a * _CHUNK_KEY + first / _BOX)


func _add_partner(key: int, partner: int) -> void:
	var partners: PackedInt32Array = _partners.get(key, PackedInt32Array())
	partners.append(partner)
	_partners[key] = partners


## The position on route `route_id` of the point (`across`, `along`) of the ground, if chunk
## `chunk` of the route covers it; NAN if it does not.
func _find(route_id: int, chunk: int, across: float, along: float) -> float:
	var first: int = chunk * CHUNK_STATIONS
	var last: int = mini(first + CHUNK_STATIONS, _stations[route_id] - 1)
	var straight: bool = _boxes[route_id][chunk * _BOX + 4] == 1.0
	var station: int = first
	var forward: float = 0.0
	var sideways: float = 0.0
	# A straight chunk is measured from its first station; any other from the station nearest
	# to the point, which a few steps find.
	for step: int in _FIND_STEPS:
		var index: int = _station(route_id, station)
		var frames: PackedFloat64Array = _frames[route_id]
		var from_across: float = across - frames[index]
		var from_along: float = along - frames[index + 1]
		forward = from_across * frames[index + 3] + from_along * frames[index + 2]
		sideways = from_across * frames[index + 2] - from_along * frames[index + 3]
		var nearest: int = clampi(station + roundi(forward / STATION_M), first, last)
		if straight or nearest == station or step == _FIND_STEPS - 1:
			break
		station = nearest
	var s: float = _s_of(route_id, station) + forward
	var from_s: float = _s_of(route_id, first)
	var to_s: float = _s_of(route_id, last)
	var reach: float = _half[route_id] - 0.5 * EDGE_M
	if (not straight and s >= from_s - STATION_M and s <= to_s + STATION_M
			and absf(absf(sideways) - reach) < REFINE_M):
		var plan: PackedFloat64Array = _frame_at(route_id, clampf(s, from_s, to_s))
		var from_across: float = across - plan[0]
		var from_along: float = along - plan[1]
		s = clampf(s, from_s, to_s) + from_across * sin(plan[2]) + from_along * cos(plan[2])
		sideways = from_across * cos(plan[2]) - from_along * sin(plan[2])
	if s < from_s or s > to_s or absf(sideways) > reach:
		return NAN
	return s


## Rule 1, for every pair of chunks whose heights do not keep it by themselves.
func _surface_problems() -> PackedStringArray:
	for index: int in range(0, _pairs.size(), 4):
		var a: int = _pairs[index]
		var first: int = _pairs[index + 1]
		var b: int = _pairs[index + 2]
		var second: int = _pairs[index + 3]
		_note_heights(a, first)
		_note_heights(b, second)
		# Every height of the one chunk against every height of the other: one surface, or apart.
		var most: float = maxf(_high[a][first] - _low[b][second],
				_high[b][second] - _low[a][first])
		var least: float = maxf(_low[a][first] - _high[b][second],
				_low[b][second] - _high[a][first])
		if most <= LEVEL_M or least >= _headroom_m - LEVEL_M:
			continue
		_compare(a, first, b, second)
		_compare(b, second, a, first)
	var found: PackedStringArray = PackedStringArray()
	for key: int in _surface:
		var entry: PackedFloat64Array = _surface[key]
		found.append(("surface clearance: route %d from %.1f m to %.1f m lies on ground of route %d"
				+ " with as little as %.2f m between the two surfaces: they must be one surface"
				+ " or at least %s m apart") % [key % RaceCourse.ROUTE_ID_STEP, entry[0], entry[1],
				key / RaceCourse.ROUTE_ID_STEP, entry[2], _headroom_m])
	return found


## Looks the two edges of route `a` in its chunk `first` up on chunk `second` of route `b` and
## notes the places where the two surfaces are neither one surface nor far enough apart.
func _compare(a: int, first: int, b: int, second: int) -> void:
	var reach: float = _half[a] - EDGE_M
	var from: int = first * CHUNK_STATIONS
	var to: int = from + CHUNK_STATIONS
	# The last chunk of a route holds its last station.
	if to >= _stations[a] - 1:
		to = _stations[a]
	var box: int = second * _BOX
	for station: int in range(from, to, SAMPLE_STATIONS):
		var index: int = _station(a, station)
		var frames: PackedFloat64Array = _frames[a]
		var s: float = _s_of(a, station)
		for side: float in [-reach, reach]:
			var across: float = frames[index] + side * frames[index + 2]
			var along: float = frames[index + 1] - side * frames[index + 3]
			if not _holds(_boxes[b], box, across, along):
				continue
			var other: float = _find(b, second, across, along)
			if is_nan(other):
				continue
			var apart: float = absf(_height(a, s) - _height(b, other))
			if apart <= LEVEL_M or apart >= _headroom_m - LEVEL_M:
				continue
			var key: int = mini(a, b) * RaceCourse.ROUTE_ID_STEP + maxi(a, b)
			var place: float = s if a > b else other
			var entry: PackedFloat64Array = _surface.get(key,
					PackedFloat64Array([place, place, apart]))
			entry[0] = minf(entry[0], place)
			entry[1] = maxf(entry[1], place)
			entry[2] = minf(entry[2], apart)
			_surface[key] = entry


## Rule 2, for every proxy whose reach lies in a chunk that is paired with a chunk of another
## route.
func _proxy_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if _partners.is_empty():
		return found
	for proxy: CollisionProxy in _course.build_proxies():
		var a: int = proxy.route_id
		var from_s: float = RaceCourse.reach_start(proxy)
		var to_s: float = RaceCourse.reach_end(proxy)
		var near: PackedInt32Array = PackedInt32Array()
		for chunk: int in range(_chunk_of(a, from_s), _chunk_of(a, to_s) + 1):
			near.append_array(_partners.get(a * _CHUNK_KEY + chunk, PackedInt32Array()))
		if near.is_empty():
			continue
		var reason: String = _reach_problem(proxy, from_s, to_s, near)
		if reason != "":
			found.append(reason)
	return found


## Six points of the reach of a proxy (its two ends and its middle, on both sides), looked up on
## the chunks `near` of other routes. A solid proxy is its box above its own surface; a gap is a
## hole in that surface. Returns the first place that breaks rule 2, or an empty text.
func _reach_problem(proxy: CollisionProxy, from_s: float, to_s: float,
		near: PackedInt32Array) -> String:
	var a: int = proxy.route_id
	var shift: float = proxy.schedule.delta_lateral if proxy.schedule != null else 0.0
	var rise: float = proxy.schedule.delta_height if proxy.schedule != null else 0.0
	var low: float = 0.0 if proxy.is_gap() else proxy.height_min + minf(rise, 0.0)
	var high: float = 0.0 if proxy.is_gap() else proxy.height_max + maxf(rise, 0.0)
	for s: float in [from_s, 0.5 * (from_s + to_s), to_s]:
		var plan: PackedFloat64Array = _frame_at(a, s)
		for lateral: float in [proxy.lateral_min + minf(shift, 0.0),
				proxy.lateral_max + maxf(shift, 0.0)]:
			var across: float = plan[0] + lateral * cos(plan[2])
			var along: float = plan[1] - lateral * sin(plan[2])
			for key: int in near:
				var b: int = key / _CHUNK_KEY
				var second: int = key % _CHUNK_KEY
				if not _holds(_boxes[b], second * _BOX, across, along):
					continue
				var other: float = _find(b, second, across, along)
				if is_nan(other):
					continue
				var above: float = _height(a, s) - _height(b, other)
				if above + high > -LEVEL_M and above + low < _headroom_m - LEVEL_M:
					return ("proxy clearance: proxy %d of route %d stands on ground of route %d,"
							+ " at %.1f m of it, inside its room: from its surface to %s m above"
							+ " it") % [proxy.id, a, b, other, _headroom_m]
	return ""


## True if box `index` of `boxes` holds the point (`across`, `along`) of the ground.
static func _holds(boxes: PackedFloat64Array, index: int, across: float, along: float) -> bool:
	return (across >= boxes[index] and across <= boxes[index + 1]
			and along >= boxes[index + 2] and along <= boxes[index + 3])
