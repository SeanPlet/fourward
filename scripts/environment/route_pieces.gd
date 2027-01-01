class_name RoutePieces
extends RefCounted
## The greybox pieces of a course with branches, curves, elevation or rails, computed from the
## course data and from nothing else (09 tier A; docs/TECHNICAL_PLAN.md TD-011 and TD-063; task
## 03-route-visuals-camera). `CourseVisuals` meshes them and gives the solid ones a collider for the
## camera; tests/environment/test_route_visuals.gd compares every piece with the data.
##
## A piece is a solid between two cross-sections of one route: from `S0` to `S1` metres along it,
## from `LATERAL0` to `LATERAL1` across it, and from a bottom to a top height above its surface at
## each of the two ends. Its eight corners are `RaceCourse.to_world` of those values (`corners`), so
## a piece meets the curve, the heading and the elevation of its route exactly at its ends, and two
## pieces that share an end share its corners: the surface of a curve has no gap. Between its ends a
## piece is straight: where the heading of its route turns it is at most `CURVE_PIECE_M` long, and
## every knot of the heading and of the elevation ends a piece, so a straight slope is exact.
##
## What is drawn, per route: the surface with its gaps cut out, lane lines, an edge on each side (a
## wall on a narrow branch: 03 "Risky: narrow lane"), supports under an elevated surface, and a gate
## at each of its gates (route 0: the checkpoints, the finish with its squares and the start line;
## a branch: `CourseRoute.gate_s`). Per connector: a divider along the edge of the branch on the
## side where it lies on the lanes of its parent (a fork: from the fork on, a merge: up to the
## merge), and for a drop a lip stripe at the end of the route that drops. Per rail: the bar along
## the centre of its lane at the height of its profile and posts down to the surface; per transfer
## a cue: two ties under the rails at the start and at the end of its window and a marking between
## the two lanes on the surface. Per branch preview: an arrow on every lane of the route that the
## fork leaves, at the marker: a straight arrow with one head on a lane that stays, an arrow with
## two heads turned towards the branch on a lane that the fork takes (shape, not colour alone: 03).
## Per marked launch (TD-050): in each lane of its ramp a wedge up to the surface of the ramp,
## `LaunchRamp.surface_height` above the route surface as the movement reads it, so that a ramp on
## a slope or a curve (the marked drop of R04 lies on a falling surface) is drawn where the
## movement puts the racer, with its drop at the lip; over each lane of its landing surface a flat
## marking.
##
## Supports stand on the level of the ground surface (the bottom of a surface at 0 m) and are not
## checked against another route below them: on the Phase 03 course no route passes over another
## (`RouteClearance`, docs/TRACK_SEGMENT_GUIDE.md: the deck lies beside the main route).

## The value indices of a piece (a `PackedFloat64Array` of `VALUES` numbers).
const ROUTE: int = 0
const S0: int = 1
const S1: int = 2
const LATERAL0: int = 3
const LATERAL1: int = 4
const BOTTOM0: int = 5
const TOP0: int = 6
const BOTTOM1: int = 7
const TOP1: int = 8
## 1.0 for a piece of solid scenery (a collider for the camera, layer rule R8), else 0.0.
const SOLID: int = 9
const VALUES: int = 10

## The longest piece where a route runs straight, and where it turns.
const LEVEL_PIECE_M: float = 20.0
const CURVE_PIECE_M: float = 2.0
## A branch with at most this many lanes is narrow and gets walls instead of edges.
const NARROW_MAX_LANES: int = 2
const WALL_WIDTH_M: float = 0.3
const WALL_HEIGHT_M: float = 1.2
## How far a divider runs along the edge of a branch from its fork, or up to its merge.
const DIVIDER_LENGTH_M: float = 15.0
const DIVIDER_WIDTH_M: float = 0.3
const DIVIDER_HEIGHT_M: float = 0.6
## A surface at least this high gets supports, every `SUPPORT_SPACING_M`, `SUPPORT_INSET_M` inside
## each edge; a surface piece whose top lies `DECK_MIN_M` high or more is a solid deck.
const SUPPORT_MIN_M: float = 1.0
const SUPPORT_SPACING_M: float = 8.0
const SUPPORT_SIZE_M: float = 0.6
const SUPPORT_INSET_M: float = 0.6
const DECK_MIN_M: float = 0.5
## The bar of a rail, square in section, and its posts.
const RAIL_BAR_M: float = 0.12
const RAIL_POST_M: float = 0.08
const RAIL_POST_SPACING_M: float = 4.0
## The ties of a transfer cue, along the route, and the height of its marking.
const TIE_LENGTH_M: float = 0.25
const MARK_HEIGHT_M: float = 0.012
## How far after a fork the side of its branch is read, and the least offset that is a side.
const SIDE_PROBE_M: float = 20.0
const SIDE_MIN_M: float = 0.5
const EPSILON_M: float = 0.000001

const BATCH_WALLS: StringName = &"walls"
const BATCH_DIVIDERS: StringName = &"dividers"
const BATCH_SUPPORTS: StringName = &"supports"
const BATCH_RAILS: StringName = &"rails"
const BATCH_RAIL_POSTS: StringName = &"rail_posts"
const BATCH_TRANSFERS: StringName = &"transfer_cues"
const BATCH_DROPS: StringName = &"drop_lips"
const BATCH_RAMPS: StringName = &"launch_ramps"
const BATCH_LANDINGS: StringName = &"landing_marks"

## The six faces of a piece: four corner numbers each, in order around the face (bottom, top,
## left, right, near end, far end). Bit 0 of a corner number is the far end along the route, bit 1
## the right side, bit 2 the top. A flat list (KI-068: no constant of packed-array literals).
const FACE_CORNERS: PackedInt32Array = [
	0, 1, 3, 2, 4, 5, 7, 6, 0, 1, 5, 4, 2, 3, 7, 6, 0, 2, 6, 4, 1, 3, 7, 5,
]

var _course: RaceCourse = null
var _pieces: Dictionary[StringName, Array] = {}
var _arrows: Array[Dictionary] = []


## True for a course that `RoutePieces` draws: one with branches, heading knots, elevation or rails.
## A straight, level course of one route is drawn by `CourseVisuals` alone, as in Phase 01 and 02.
static func applies_to(course: RaceCourse) -> bool:
	return (course.route_count() > 1 or not course.centerline_s.is_empty()
			or not course.elevation_s.is_empty() or not course.rails.is_empty())


## Computes every piece of `course`. `holes` are the gaps that stand still (cut out of the surface)
## and `previews` the branch previews of its assembly (`CourseAssembly.previews`), or empty.
func build(course: RaceCourse, holes: Array[CollisionProxy],
		previews: Array[BranchPreview]) -> void:
	_course = course
	_pieces.clear()
	_arrows.clear()
	for route_id: int in course.route_count():
		if course.lane_count_on(route_id) <= 0:
			continue
		var own_holes: Array[CollisionProxy] = []
		for hole: CollisionProxy in holes:
			if hole.route_id == route_id:
				own_holes.append(hole)
		_add_ground(route_id, own_holes)
		_add_gates(route_id)
		_add_supports(route_id)
	_add_connectors()
	_add_rails()
	_add_launches()
	_add_previews(previews)


## The pieces of one batch (`CourseVisuals.BATCH_SURFACE` and the others, and the batches of this
## class), in the order in which they were made; empty for a batch that the course does not have.
func pieces_of(batch: StringName) -> Array:
	return _pieces.get(batch, [])


## The batches that hold at least one piece.
func batches() -> Array[StringName]:
	var found: Array[StringName] = []
	for batch: StringName in _pieces:
		found.append(batch)
	return found


## The arrows of the branch previews: per arrow `preview` (its index), `route`, `s`, `lane`,
## `branch` (true on a lane that the fork takes) and `turn` (-1 left, 1 right, 0 straight on; 0 on
## every lane that stays).
func arrows() -> Array[Dictionary]:
	return _arrows


## A new piece with the given values.
static func make_piece(route_id: int, s0: float, s1: float, lateral0: float, lateral1: float,
		bottom0: float, top0: float, bottom1: float, top1: float,
		solid: bool) -> PackedFloat64Array:
	return PackedFloat64Array([float(route_id), s0, s1, lateral0, lateral1, bottom0, top0, bottom1,
			top1, 1.0 if solid else 0.0])


## The eight corners of a piece in the world: corner `n` has bit 0 for the far end (`S1`), bit 1
## for the right side (`LATERAL1`) and bit 2 for the top. Each is `RaceCourse.to_world` of its
## values, computed as `to_world` computes it from the centreline frame of its end: the frame of
## each end is taken once, and with `known` (route id -> position -> frame, filled here) once for
## every piece of one build that ends there (the cost of the 1200 pieces of the Phase 03 course,
## COMMANDS.md of the task).
static func corners(course: RaceCourse, piece: PackedFloat64Array,
		known: Dictionary[int, Dictionary] = {}) -> PackedVector3Array:
	var found: PackedVector3Array = PackedVector3Array()
	var route_id: int = int(piece[ROUTE])
	if not known.has(route_id):
		known[route_id] = {}
	var own: Dictionary = known[route_id]
	for s: float in [piece[S0], piece[S1]]:
		if not own.has(s):
			own[s] = course.centerline_transform(route_id, s)
	var frames: Array[Transform3D] = [own[piece[S0]], own[piece[S1]]]
	for corner: int in 8:
		var far: bool = (corner & 1) != 0
		var height: float = 0.0
		if (corner & 4) != 0:
			height = piece[TOP1] if far else piece[TOP0]
		else:
			height = piece[BOTTOM1] if far else piece[BOTTOM0]
		var frame: Transform3D = frames[1 if far else 0]
		var lateral: float = piece[LATERAL1] if (corner & 2) != 0 else piece[LATERAL0]
		found.append(frame.origin + frame.basis.x * lateral + frame.basis.y * height)
	return found


## The height of the surface of a route in the world at `s`.
static func surface_y(course: RaceCourse, route_id: int, s: float) -> float:
	return course.centerline_transform(route_id, s).origin.y


## The length of a route: of route 0 its surface, of a branch its `length_m`.
static func route_length(course: RaceCourse, route_id: int) -> float:
	if route_id == 0:
		return course.route_length_m
	return course.routes[route_id - 1].length_m


## Half the width of the lanes of a route.
static func half_width(course: RaceCourse, route_id: int) -> float:
	return 0.5 * float(course.lane_count_on(route_id)) * course.lane_width_m


## True for a branch with at most `NARROW_MAX_LANES` lanes.
static func is_narrow(course: RaceCourse, route_id: int) -> bool:
	return route_id > 0 and course.lane_count_on(route_id) <= NARROW_MAX_LANES


## The ends of the pieces of a route from `from_s` to `to_s`: those two, every knot of its heading
## and of its elevation between them and every value of `extra` between them, and on a stretch
## whose heading turns enough more that no piece there is longer than `CURVE_PIECE_M`
## (`LEVEL_PIECE_M` where it runs straight).
func cuts(route_id: int, from_s: float, to_s: float,
		extra: PackedFloat64Array) -> PackedFloat64Array:
	var knots: PackedFloat64Array = PackedFloat64Array([from_s, to_s])
	var candidates: PackedFloat64Array = PackedFloat64Array()
	if route_id == 0:
		candidates.append_array(_course.centerline_s)
		candidates.append_array(_course.elevation_s)
	else:
		var route: CourseRoute = _course.routes[route_id - 1]
		candidates.append_array(route.centerline_s)
		candidates.append_array(route.elevation_s)
	candidates.append_array(extra)
	for s: float in candidates:
		if s > from_s + EPSILON_M and s < to_s - EPSILON_M:
			knots.append(s)
	knots.sort()
	var found: PackedFloat64Array = PackedFloat64Array()
	for index: int in knots.size() - 1:
		var a: float = knots[index]
		var b: float = knots[index + 1]
		if b - a < EPSILON_M:
			continue
		var turns: bool = _course.plan_at(route_id, a)[2] != _course.plan_at(route_id, b)[2]
		var count: int = maxi(1, ceili((b - a) / (CURVE_PIECE_M if turns else LEVEL_PIECE_M)))
		for step: int in count:
			found.append(a + (b - a) * float(step) / float(count))
	found.append(to_s)
	return found


func _add(batch: StringName, piece: PackedFloat64Array) -> void:
	if not _pieces.has(batch):
		_pieces[batch] = []
	_pieces[batch].append(piece)


## A piece with the same bottom and top at both ends.
func _add_flat(batch: StringName, route_id: int, s0: float, s1: float, lateral0: float,
		lateral1: float, bottom: float, top: float, solid: bool = false) -> void:
	_add(batch, make_piece(route_id, s0, s1, lateral0, lateral1, bottom, top, bottom, top, solid))


## Surface, lane lines and edges (walls on a narrow branch), in pieces that end at every hole.
func _add_ground(route_id: int, holes: Array[CollisionProxy]) -> void:
	var half: float = half_width(_course, route_id)
	var lanes: int = _course.lane_count_on(route_id)
	var start: float = -CourseVisuals.RUN_IN_M if route_id == 0 else 0.0
	var extra: PackedFloat64Array = PackedFloat64Array()
	for hole: CollisionProxy in holes:
		extra.append(hole.s_min)
		extra.append(hole.s_max)
	var ends: PackedFloat64Array = cuts(route_id, start, route_length(_course, route_id), extra)
	var narrow: bool = is_narrow(_course, route_id)
	var side_batch: StringName = BATCH_WALLS if narrow else CourseVisuals.BATCH_EDGES
	var side_width: float = WALL_WIDTH_M if narrow else CourseVisuals.EDGE_WIDTH_M
	var side_top: float = WALL_HEIGHT_M if narrow else CourseVisuals.EDGE_HEIGHT_M
	var thickness: float = CourseVisuals.SURFACE_THICKNESS_M
	for place: int in ends.size() - 1:
		var s0: float = ends[place]
		var s1: float = ends[place + 1]
		var s_mid: float = 0.5 * (s0 + s1)
		var deck: bool = (surface_y(_course, route_id, s0) >= DECK_MIN_M
				or surface_y(_course, route_id, s1) >= DECK_MIN_M)
		var across: Array[float] = [-half, half]
		for hole: CollisionProxy in holes:
			if hole.s_min < s_mid and s_mid < hole.s_max:
				across.append(clampf(hole.lateral_min, -half, half))
				across.append(clampf(hole.lateral_max, -half, half))
		across.sort()
		for strip: int in across.size() - 1:
			var lateral0: float = across[strip]
			var lateral1: float = across[strip + 1]
			if (lateral1 - lateral0 < EPSILON_M
					or _in_hole(holes, s_mid, 0.5 * (lateral0 + lateral1))):
				continue
			_add_flat(CourseVisuals.BATCH_SURFACE, route_id, s0, s1, lateral0, lateral1, -thickness,
					0.0, deck)
		for line: int in range(1, lanes):
			var lateral: float = -half + float(line) * _course.lane_width_m
			if not _in_hole(holes, s_mid, lateral):
				_add_flat(CourseVisuals.BATCH_LINES, route_id, s0, s1,
						lateral - 0.5 * CourseVisuals.LINE_WIDTH_M,
						lateral + 0.5 * CourseVisuals.LINE_WIDTH_M, 0.0,
						CourseVisuals.LINE_HEIGHT_M)
		_add_flat(side_batch, route_id, s0, s1, -half - side_width, -half, -thickness, side_top,
				narrow)
		_add_flat(side_batch, route_id, s0, s1, half, half + side_width, -thickness, side_top,
				narrow)


## True if the point lies strictly inside the footprint of a hole.
func _in_hole(holes: Array[CollisionProxy], s: float, lateral: float) -> bool:
	for hole: CollisionProxy in holes:
		if (s > hole.s_min and s < hole.s_max and lateral > hole.lateral_min
				and lateral < hole.lateral_max):
			return true
	return false


## Route 0: the start line, a gate at every checkpoint and the finish gate with its squares. A
## branch: a gate at each of its gates, the finish gate where the gate ends the last stage.
func _add_gates(route_id: int) -> void:
	var half: float = half_width(_course, route_id)
	if route_id == 0:
		var stripe: float = 0.5 * CourseVisuals.STRIPE_LENGTH_M
		_add_flat(CourseVisuals.BATCH_START, 0, -stripe, stripe, -half, half, 0.0,
				CourseVisuals.STRIPE_HEIGHT_M)
		for gate_s: float in _course.checkpoints:
			_add_gate(CourseVisuals.BATCH_CHECKPOINTS, 0, gate_s)
		_add_gate(CourseVisuals.BATCH_FINISH, 0, _course.finish_s)
		var square: float = 0.5 * _course.lane_width_m
		for row: int in 2:
			var s0: float = _course.finish_s + (float(row) - 1.0) * stripe
			for column: int in 2 * _course.lane_count:
				if (row + column) % 2 == 0:
					continue
				var lateral0: float = -half + float(column) * square
				_add_flat(CourseVisuals.BATCH_FINISH_DARK, 0, s0, s0 + stripe, lateral0,
						lateral0 + square, CourseVisuals.STRIPE_HEIGHT_M,
						2.0 * CourseVisuals.STRIPE_HEIGHT_M)
		return
	var route: CourseRoute = _course.routes[route_id - 1]
	for index: int in route.gate_s.size():
		var stage: int = route.gate_stages[index] if index < route.gate_stages.size() else -1
		var batch: StringName = (CourseVisuals.BATCH_FINISH if stage >= _course.checkpoints.size()
				else CourseVisuals.BATCH_CHECKPOINTS)
		_add_gate(batch, route_id, route.gate_s[index])


## Two posts outside the edges, a beam above the camera, and a stripe across the lanes.
func _add_gate(batch: StringName, route_id: int, gate_s: float) -> void:
	var half: float = half_width(_course, route_id)
	var s0: float = gate_s - 0.5 * CourseVisuals.GATE_POST_M
	var s1: float = gate_s + 0.5 * CourseVisuals.GATE_POST_M
	var inner: float = half + CourseVisuals.EDGE_WIDTH_M + CourseVisuals.GATE_SIDE_GAP_M
	var outer: float = inner + CourseVisuals.GATE_POST_M
	var top: float = CourseVisuals.GATE_CLEARANCE_M + CourseVisuals.GATE_BEAM_M
	_add_flat(batch, route_id, s0, s1, -outer, -inner, 0.0, top, true)
	_add_flat(batch, route_id, s0, s1, inner, outer, 0.0, top, true)
	_add_flat(batch, route_id, s0, s1, -inner, inner, CourseVisuals.GATE_CLEARANCE_M, top, true)
	var stripe: float = 0.5 * CourseVisuals.STRIPE_LENGTH_M
	_add_flat(batch, route_id, gate_s - stripe, gate_s + stripe, -half, half, 0.0,
			CourseVisuals.STRIPE_HEIGHT_M)


## Two supports under the surface every `SUPPORT_SPACING_M` where it lies `SUPPORT_MIN_M` high or
## more, from the level of the ground surface to the bottom of the surface.
func _add_supports(route_id: int) -> void:
	var half: float = half_width(_course, route_id)
	var thickness: float = CourseVisuals.SURFACE_THICKNESS_M
	var length: float = route_length(_course, route_id)
	var s: float = 0.5 * SUPPORT_SPACING_M
	while s < length:
		if surface_y(_course, route_id, s) >= SUPPORT_MIN_M:
			var s0: float = s - 0.5 * SUPPORT_SIZE_M
			var s1: float = s + 0.5 * SUPPORT_SIZE_M
			for side: float in [-1.0, 1.0]:
				var lateral: float = side * (half - SUPPORT_INSET_M)
				_add(BATCH_SUPPORTS, make_piece(route_id, s0, s1, lateral - 0.5 * SUPPORT_SIZE_M,
						lateral + 0.5 * SUPPORT_SIZE_M,
						-surface_y(_course, route_id, s0) - thickness, -thickness,
						-surface_y(_course, route_id, s1) - thickness, -thickness, true))
		s += SUPPORT_SPACING_M


## The dividers of the forks and merges, and the lip of every drop.
func _add_connectors() -> void:
	for connector: RouteConnector in _course.connectors:
		if connector == null or connector.from_lanes.is_empty():
			continue
		if connector.kind == RouteConnector.Kind.DROP:
			var half: float = half_width(_course, connector.from_route)
			_add_flat(BATCH_DROPS, connector.from_route,
					connector.from_s - CourseVisuals.STRIPE_LENGTH_M, connector.from_s, -half, half,
					0.0, CourseVisuals.STRIPE_HEIGHT_M)
			continue
		var fork: bool = connector.kind == RouteConnector.Kind.FORK
		var branch: int = connector.to_route if fork else connector.from_route
		var parent: int = connector.from_route if fork else connector.to_route
		var parent_lanes: PackedInt32Array = connector.from_lanes if fork else connector.to_lanes
		if is_narrow(_course, branch):
			continue
		var length: float = route_length(_course, branch)
		var from_s: float = 0.0 if fork else maxf(0.0, length - DIVIDER_LENGTH_M)
		var to_s: float = minf(length, DIVIDER_LENGTH_M) if fork else length
		var half_branch: float = half_width(_course, branch)
		var ends: PackedFloat64Array = cuts(branch, from_s, to_s, PackedFloat64Array())
		for place: int in ends.size() - 1:
			if parent_lanes[0] > 0:
				_add_flat(BATCH_DIVIDERS, branch, ends[place], ends[place + 1],
						-half_branch - DIVIDER_WIDTH_M, -half_branch, 0.0, DIVIDER_HEIGHT_M)
			if parent_lanes[parent_lanes.size() - 1] < _course.lane_count_on(parent) - 1:
				_add_flat(BATCH_DIVIDERS, branch, ends[place], ends[place + 1], half_branch,
						half_branch + DIVIDER_WIDTH_M, 0.0, DIVIDER_HEIGHT_M)


## The bar and the posts of every rail, and the cue of every transfer.
func _add_rails() -> void:
	for rail: GrindRail in _course.rails:
		if rail == null:
			continue
		var lateral: float = _course.lane_center_on(rail.route_id, rail.lane)
		var ends: PackedFloat64Array = cuts(rail.route_id, rail.start_s, rail.end_s, rail.height_s)
		for place: int in ends.size() - 1:
			var top0: float = rail.height_at(ends[place])
			var top1: float = rail.height_at(ends[place + 1])
			_add(BATCH_RAILS, make_piece(rail.route_id, ends[place], ends[place + 1],
					lateral - 0.5 * RAIL_BAR_M, lateral + 0.5 * RAIL_BAR_M, top0 - RAIL_BAR_M, top0,
					top1 - RAIL_BAR_M, top1, false))
		var post_s: float = rail.start_s
		while post_s <= rail.end_s + EPSILON_M:
			var bottom_of_bar: float = rail.height_at(post_s) - RAIL_BAR_M
			if bottom_of_bar > EPSILON_M:
				_add_flat(BATCH_RAIL_POSTS, rail.route_id, post_s - 0.5 * RAIL_POST_M,
						post_s + 0.5 * RAIL_POST_M, lateral - 0.5 * RAIL_POST_M,
						lateral + 0.5 * RAIL_POST_M, 0.0, bottom_of_bar)
			post_s += RAIL_POST_SPACING_M
	for transfer: RailTransfer in _course.rail_transfers:
		var from: GrindRail = _course.rail_of(transfer.from_rail_id) if transfer != null else null
		var to: GrindRail = _course.rail_of(transfer.to_rail_id) if transfer != null else null
		if from == null or to == null:
			continue
		var from_lateral: float = _course.lane_center_on(from.route_id, from.lane)
		var to_lateral: float = _course.lane_center_on(to.route_id, to.lane)
		var lateral0: float = minf(from_lateral, to_lateral)
		var lateral1: float = maxf(from_lateral, to_lateral)
		var window_end: float = transfer.at_s + transfer.window_length(from.speed_cap_mps)
		for tie_s: float in [transfer.at_s, window_end]:
			var top: float = minf(from.height_at(tie_s), to.height_at(tie_s)) - RAIL_BAR_M
			_add_flat(BATCH_TRANSFERS, from.route_id, tie_s - 0.5 * TIE_LENGTH_M,
					tie_s + 0.5 * TIE_LENGTH_M, lateral0, lateral1, top - RAIL_BAR_M, top)
		_add_flat(BATCH_TRANSFERS, from.route_id, transfer.at_s, window_end, lateral0, lateral1,
				0.0, MARK_HEIGHT_M)


## The wedges of the ramps and the markings of the landing surfaces of the marked launches, one
## lane wide around the centre of each of their lanes: the movement puts a racer on a ramp while
## the lane nearest to its centre is one of the lanes of the ramp. A wedge stands on the bottom of
## the route surface, as the surface does, so that its foot is a face and not an edge; the part
## below the surface is hidden in it. A wedge is not solid: the launch has no collider for the
## camera (TD-050).
func _add_launches() -> void:
	if _course.opportunity_set == null:
		return
	var half_lane: float = 0.5 * _course.lane_width_m
	var bottom: float = -CourseVisuals.SURFACE_THICKNESS_M
	for launch: LaunchOpportunity in _course.opportunity_set.launches:
		if launch == null or launch.ramp == null:
			continue
		var ramp: LaunchRamp = launch.ramp
		var ends: PackedFloat64Array = cuts(ramp.route_id, ramp.start_s, ramp.lip_s,
				PackedFloat64Array())
		for lane: int in ramp.lanes:
			var centre: float = _course.lane_center_on(ramp.route_id, lane)
			for place: int in ends.size() - 1:
				_add(BATCH_RAMPS, make_piece(ramp.route_id, ends[place], ends[place + 1],
						centre - half_lane, centre + half_lane, bottom,
						ramp.surface_height(ends[place]), bottom,
						ramp.surface_height(ends[place + 1]), false))
		var marks: PackedFloat64Array = cuts(ramp.route_id, launch.landing_start_s,
				launch.landing_end_s, PackedFloat64Array())
		for lane: int in launch.landing_lanes:
			var centre: float = _course.lane_center_on(ramp.route_id, lane)
			for place: int in marks.size() - 1:
				_add_flat(BATCH_LANDINGS, ramp.route_id, marks[place], marks[place + 1],
						centre - half_lane, centre + half_lane, 0.0,
						CourseVisuals.LANDING_MARK_HEIGHT_M)


## The arrows of every branch preview: one per lane of the route that its fork leaves.
func _add_previews(previews: Array[BranchPreview]) -> void:
	for index: int in previews.size():
		var preview: BranchPreview = previews[index]
		if (preview == null or preview.connector < 0
				or preview.connector >= _course.connectors.size()):
			continue
		var fork: RouteConnector = _course.connectors[preview.connector]
		if fork == null or fork.kind != RouteConnector.Kind.FORK or fork.from_lanes.is_empty():
			continue
		var side: int = branch_side(_course, fork)
		for lane: int in _course.lane_count_on(fork.from_route):
			var taken: bool = fork.from_lanes.has(lane)
			_arrows.append({"preview": index, "route": fork.from_route, "s": preview.marker_s,
					"lane": lane, "branch": taken, "turn": side if taken else 0})


## The side to which the branch of a fork goes: -1 left, 1 right, 0 straight on. Read
## `SIDE_PROBE_M` after the fork, from the middle of the lanes that it takes.
static func branch_side(course: RaceCourse, fork: RouteConnector) -> int:
	var last: int = fork.from_lanes.size() - 1
	var from_middle: float = 0.5 * (course.lane_center_on(fork.from_route, fork.from_lanes[0])
			+ course.lane_center_on(fork.from_route, fork.from_lanes[last]))
	var to_middle: float = 0.5 * (course.lane_center_on(fork.to_route, fork.to_lanes[0])
			+ course.lane_center_on(fork.to_route, fork.to_lanes[last]))
	var parent: Transform3D = course.centerline_transform(fork.from_route,
			fork.from_s + SIDE_PROBE_M)
	var branch_point: Vector3 = course.to_world(fork.to_route, fork.to_s + SIDE_PROBE_M,
			to_middle, 0.0)
	var offset: float = (branch_point - parent.origin - parent.basis.x * from_middle).dot(
			parent.basis.x)
	if absf(offset) < SIDE_MIN_M:
		return 0
	return 1 if offset > 0.0 else -1
