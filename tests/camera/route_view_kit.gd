extends RefCounted
## Helper of tests/camera/test_route_view.gd: the view criteria V1 to V7 of docs/plans/PHASE_01.md
## section 4.3 on the Phase 03 course (task 03-route-visuals-camera; TD-063). Bound by path:
## `preload("res://tests/camera/route_view_kit.gd")`.
##
## A line is the motion of one racer over the whole course at the tick rate of the data (60 ticks
## per second), kept once per process (static), because every test runs on a fresh suite:
## - `route_technical` and `route_safe` (12 m/s) and `route_safe_cap` (18 m/s): the committed
##   scripts of task 03-route-runs (`resources/maps/phase03_scripts/`), played as recorded;
## - `technical_cap` (18 m/s): no committed script rides the branch at the speed cap, so the
##   pilot of task 03-route-runs presses one technical race at 120 ticks per second in the process
##   (`RouteKit.record_race`, closed loop and seeded) and that script is played at 60;
## - `placement_12` and `placement_18`: a racer placed 10 m before the standing major blocker of
##   R04 in its lane, without a press, until one second after it is put into the lane beside it
##   (KI-050; the placement of `tests/track_generation/test_phase03_course.gd`).
## A window is the stretch of a line from a place (route, metres) to a later place: the U05
## S-curve (heading knots at 75, 105 and 135 m of the main route), the forks, the rails of the
## elevated branch, the merges, the drop of R04 and the F01 swing of the main route beside the
## shortcut (knots from 544 to 620 m). It is replayed through a `FollowCameraModel` with the four
## frame sequences and the arithmetic of the simulation driver (`Kit._replay`, the replay of
## tests/camera/camera_kit.gd), and measured here: V2 and V5 for the racer as the stand-in draws it
## on its route, V7 for the surface and the standing hazards of the route ahead of it (continued
## over a merge), the steps of the camera in the world (V5), and the jumps, slides and lane
## changes of the window (V3). V4 is `Kit._measure_path` on world transforms. Every window of the
## lines has hazards ahead in its states (`hazard_states`), so V7 measures hazard frames in each.

const Kit := preload("res://tests/camera/camera_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")
const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const Segments := preload("res://tests/track_generation/segment_kit.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")
const Pilot := preload("res://tests/track_generation/route_run_pilot.gd")

const RATE: int = 60
const TECHNICAL: String = "route_technical"
const TECHNICAL_CAP: String = "technical_cap"
const SAFE: String = "route_safe"
const SAFE_CAP: String = "route_safe_cap"
const PLACEMENT_12: String = "placement_12"
const PLACEMENT_18: String = "placement_18"
const LINES: Array[String] = [TECHNICAL, TECHNICAL_CAP, SAFE, SAFE_CAP]
const PLACEMENTS: Array[String] = [PLACEMENT_12, PLACEMENT_18]
const SPEEDS: Dictionary[String, float] = {
	TECHNICAL: 12.0, TECHNICAL_CAP: 18.0, SAFE: 12.0, SAFE_CAP: 18.0, PLACEMENT_12: 12.0,
	PLACEMENT_18: 18.0,
}
## The windows of a line: name, then the route and metres of its first state, then those of its
## last. Both kinds of line run the U05 S-curve of the main route (60 to 150 m, from the straight
## before it to the preview marker of the first fork at 158 m). The technical lines take both
## forks and both merges and ride the three rails; the safe lines stay on the main route and pass
## the points of the forks and merges, the rise to the deck, the ramp down of R04 and the F01
## swing (the main route beside the shortcut, 544 to 620 m).
const TECHNICAL_WINDOWS: Array = [
	["u05_s_curve", 0, 55.0, 0, 160.0],
	["fork_190", 0, 170.0, 1, 30.0],
	["rails", 1, 50.0, 1, 215.0],
	["merge_454", 1, 235.0, 0, 478.0],
	["drop_494", 0, 478.0, 0, 530.0],
	["fork_544", 0, 530.0, 2, 20.0],
	["merge_620", 2, 20.0, 0, 640.0],
]
const SAFE_WINDOWS: Array = [
	["u05_s_curve", 0, 55.0, 0, 160.0],
	["fork_190", 0, 170.0, 0, 230.0],
	["merge_454", 0, 400.0, 0, 478.0],
	["drop_494", 0, 478.0, 0, 530.0],
	["f01_swing", 0, 530.0, 0, 640.0],
]
const WINDOW_PLACEMENT: String = "placement"
## The placement: metres before the near face of the blocker, the lane of the blocker, and the time
## after the racer stood up.
const PLACEMENT_LEAD_M: float = 10.0
const PLACEMENT_LANE: int = 2
const PLACEMENT_TAIL_SECONDS: float = 1.0
const PLACEMENT_LIMIT_SECONDS: float = 6.0
## The widening schedules of the boost view: the FLOW state of the recorded race itself (its real
## boosts), and the Overdrive asked for from the first state of the window on (the widest view
## of the data, held through the window).
const SCHEDULE_RACE: String = "race"
const SCHEDULE_OVERDRIVE: String = "overdrive"
const SCHEDULES: Array[String] = [SCHEDULE_RACE, SCHEDULE_OVERDRIVE]
## V7 as in tests/camera/camera_kit.gd: the surface 10 to 80 m ahead, a hazard while its near
## face is 2 to 27 m ahead. The edges of each route surface are kept every `EDGE_STEP_M` metres
## and taken between those points along straight lines.
const SURFACE_NEAR_M: float = 10.0
const SURFACE_FAR_M: float = 80.0
const HAZARD_NEAR_M: float = 2.0
const HAZARD_FAR_M: float = 27.0
const EDGE_STEP_M: float = 2.0
## V5: a frame is a step frame if the camera moved further in the world than
## `STEP_SHARE` times the way of the drawn racer in that frame plus two lane changes per second of
## the frame (across and up). On a curve the camera on the outer side and the turn of its heading
## move it faster than the racer; a cut moves it by metres in one frame.
const STEP_SHARE: float = 1.5
const STEP_EPSILON_M: float = 0.000001
## V3 (docs/plans/PHASE_01.md section 4.3) and tests/camera/camera_kit.gd.
const JUMP_SHARE_LIMIT: float = 0.5
const LANDING_OVERSHOOT_M: float = 0.05
const SLIDE_CHANGE_M: float = 0.1
const LANE_OVERSHOOT_M: float = 0.11
const LIMIT_EPSILON: float = 0.000001

static var _lines: Dictionary[String, Kit.Recording] = {}
static var _offsets: Dictionary[String, PackedFloat64Array] = {}
static var _line_facts: Dictionary[String, Dictionary] = {}
static var _replays: Dictionary[String, Kit.Replay] = {}
static var _views: Dictionary[String, RouteView] = {}
static var _edges: Dictionary[int, PackedVector3Array] = {}
static var _hazard_s: Dictionary[int, PackedFloat64Array] = {}
static var _hazard_corners: Dictionary[int, Array] = {}
static var _hazard_states: Dictionary[String, int] = {}
static var _moving_hazards: int = 0


## What the replay of one window shows (V2, V5, V7). Margins as in `Kit.ViewFacts`: the distance
## of a point from the nearest edge of the viewport as a share of its width or height.
class RouteView extends RefCounted:
	var frames: int = 0
	## Both states of a frame on the ground, and both on a rail: the range of the axis of the racer
	## (feet, centre, top of the head) in the picture.
	var ground_frames: int = 0
	var ground: Rect2 = Rect2()
	var rail_frames: int = 0
	var rail: Rect2 = Rect2()
	## One of the states in the air: the smallest margin of the racer box in heights of the view.
	var air_frames: int = 0
	var air_margin: float = INF
	var racer_margin: float = INF
	var racer_outside_frames: int = 0
	var surface_margin: float = INF
	var surface_outside_frames: int = 0
	var hazard_frames: int = 0
	var hazard_boxes: int = 0
	var hazard_margin: float = INF
	var hazard_outside_frames: int = 0
	## Frames whose pair of states crosses a connector, frames that the model called a cut, frames
	## that moved the camera by more than the step bound, and the largest share of that bound.
	var route_change_frames: int = 0
	var cut_frames: int = 0
	var first_cut: int = -1
	var last_cut: int = -1
	var step_frames: int = 0
	var step_share: float = 0.0
	## Frames with a widening of at least half the boost widening, on the ground, in the air and on
	## a rail, and those with at least the mean of boost and Overdrive widening.
	var widened_ground: int = 0
	var widened_air: int = 0
	var widened_rail: int = 0
	var widened_overdrive: int = 0
	## The place of the first frame that broke V2, V5 or V7 ("" if none).
	var first_problem: String = ""

	func _init() -> void:
		ground = Rect2(INF, INF, -INF, -INF)
		rail = Rect2(INF, INF, -INF, -INF)


## How the camera behaves in the jumps, slides and lane changes of one replay (V3).
class RouteMotion extends RefCounted:
	var jumps: int = 0
	## The largest share of the height of a normal jump that the camera rose by.
	var jump_share: float = 0.0
	var landings: int = 0
	var landing_overshoot: float = 0.0
	var landing_rest: float = 0.0
	var slides: int = 0
	var slide_change: float = 0.0
	var lane_changes: int = 0
	var lane_overshoot: float = 0.0
	var lane_rest: float = 0.0


## The Phase 03 course (read only) and its branch previews.
static func course() -> RaceCourse:
	return RouteKit.course()


static func previews() -> Array[BranchPreview]:
	return Segments.course().previews


## The windows of a line: (name, first route, first metres, last route, last metres) each.
static func windows_of(line: String) -> Array:
	if line == TECHNICAL or line == TECHNICAL_CAP:
		return TECHNICAL_WINDOWS
	if line == SAFE or line == SAFE_CAP:
		return SAFE_WINDOWS
	return [[WINDOW_PLACEMENT]]


## The recording of a line, with its windows set (`Recording.problems` names what failed).
static func line(name: String) -> Kit.Recording:
	if not _lines.has(name):
		_lines[name] = _record_placement(name) if PLACEMENTS.has(name) else _record_line(name)
	return _lines[name]


## The facts of the race of a line that the checks pin: finish tick, routes, grinds, hits.
static func line_facts(name: String) -> Dictionary:
	line(name)
	return _line_facts.get(name, {})


## The replay of one window of a line with one frame sequence, without widening or with one of
## `SCHEDULES`.
static func replay(name: String, window: String, sequence: String,
		schedule: String = "") -> Kit.Replay:
	var key: String = "%s|%s|%s|%s" % [name, window, sequence, schedule]
	if not _replays.has(key):
		var source: Kit.Recording = line(name)
		_replays[key] = Kit._replay(source, window, sequence, false,
				offsets_of(name, window, schedule))
	return _replays[key]


## What a replay shows of the racer, the surface and the hazards.
static func view(name: String, window: String, sequence: String,
		schedule: String = "") -> RouteView:
	var key: String = "%s|%s|%s|%s" % [name, window, sequence, schedule]
	if not _views.has(key):
		_views[key] = measure_view(replay(name, window, sequence, schedule))
	return _views[key]


## The widening that each state of a line asks for under a schedule ("" : none).
static func offsets_of(name: String, window: String, schedule: String) -> PackedFloat64Array:
	if schedule == "":
		return PackedFloat64Array()
	if schedule == SCHEDULE_RACE:
		line(name)
		return _offsets.get(name, PackedFloat64Array())
	var source: Kit.Recording = line(name)
	var offsets: PackedFloat64Array = PackedFloat64Array()
	offsets.resize(source.states.size())
	offsets.fill(0.0)
	if source.windows.has(window):
		var widening: float = Kit.load_config().overdrive_fov_degrees
		for index: int in range(source.windows[window].x - 1, source.states.size()):
			offsets[index] = widening
	return offsets


## The number of proxies of the course that move; the measures below read standing ones only.
static func moving_hazards() -> int:
	_prepare_course()
	return _moving_hazards


## The near faces (metres along `route`) of the standing hazards that V7 reads on a route, in
## ascending order: one per standing proxy of the route (a copy).
static func hazard_places(route: int) -> PackedFloat64Array:
	_prepare_course()
	return _hazard_s.get(route, PackedFloat64Array()).duplicate()


## The number of states of a window of a line at which the data puts a standing hazard ahead
## (`hazards_ahead` of the route and place of the state): where V7 must measure hazard frames.
static func hazard_states(name: String, window: String) -> int:
	var key: String = "%s|%s" % [name, window]
	if not _hazard_states.has(key):
		var source: Kit.Recording = line(name)
		var count: int = 0
		if source.windows.has(window):
			var bounds: Vector2i = source.windows[window]
			for index: int in range(bounds.x, bounds.y + 1):
				var state: MotionState = source.states[index]
				count += 0 if hazards_ahead(state.route_id, state.s).is_empty() else 1
		_hazard_states[key] = count
	return _hazard_states[key]


static func measure_view(frames: Kit.Replay) -> RouteView:
	var facts: RouteView = RouteView.new()
	var source: Kit.Recording = frames.source
	var the_course: RaceCourse = source.course
	var config: FollowCameraConfig = frames.config
	_prepare_course()
	facts.frames = frames.size()
	var boxes: Dictionary[float, PackedVector3Array] = {}
	var axes: Dictionary[float, PackedVector3Array] = {}
	for low: bool in [false, true]:
		var body: float = source.params.body_height(low)
		boxes[body] = Kit.racer_box(source, body)
		axes[body] = Kit.racer_axis(body)
	var side_limit: float = Kit.lane_change_speed(source)
	var last_camera: Vector3 = Vector3.ZERO
	var last_racer: Vector3 = Vector3.ZERO
	for index: int in frames.size():
		var tick: int = frames.ticks[index]
		var previous: MotionState = source.states[tick - 1]
		var current: MotionState = source.states[tick]
		var drawn: PackedFloat64Array = Kit.drawn_racer(source, tick, frames.fractions[index])
		var route: int = current.route_id
		var racer: Transform3D = Transform3D(the_course.centerline_transform(route, drawn[0]).basis,
				the_course.to_world(route, drawn[0], drawn[1], drawn[2]))
		var camera: Transform3D = frames.transforms[index]
		var view_of: Transform3D = ViewProjection.view_of(camera)
		var tan_half: float = ViewProjection.tan_half(frames.fovs[index])
		var racer_view: Transform3D = view_of * racer
		var problem: String = ""
		var box: Vector2 = Kit.edge_margins(racer_view, tan_half, boxes[drawn[3]])
		facts.racer_margin = minf(facts.racer_margin, minf(box.x, box.y))
		if box.x < 0.0 or box.y < 0.0:
			facts.racer_outside_frames += 1
			problem = "racer outside"
		var widening: float = frames.fovs[index] - config.vertical_fov_degrees
		var widened: bool = widening >= 0.5 * config.boost_fov_degrees
		if widened and widening >= 0.5 * (config.boost_fov_degrees + config.overdrive_fov_degrees):
			facts.widened_overdrive += 1
		if Kit.is_in_air(source, tick):
			facts.air_frames += 1
			facts.widened_air += 1 if widened else 0
			facts.air_margin = minf(facts.air_margin, minf(box.x * Kit.ASPECT, box.y))
		else:
			var grinding: bool = (previous.mode == MotionState.Mode.GRINDING
					and current.mode == MotionState.Mode.GRINDING)
			if grinding or Kit.is_on_ground(source, tick):
				var axis: Rect2 = ViewProjection.place_bounds(racer_view, tan_half, Kit.ASPECT,
						axes[drawn[3]])
				if grinding:
					facts.rail_frames += 1
					facts.widened_rail += 1 if widened else 0
					facts.rail = _grow(facts.rail, axis)
				else:
					facts.ground_frames += 1
					facts.widened_ground += 1 if widened else 0
					facts.ground = _grow(facts.ground, axis)
		var surface: Vector2 = Kit.edge_margins(view_of, tan_half, surface_points(route, drawn[0]))
		facts.surface_margin = minf(facts.surface_margin, minf(surface.x, surface.y))
		if surface.x < 0.0 or surface.y < 0.0:
			facts.surface_outside_frames += 1
			problem = "surface outside"
		var hazards: Array[PackedVector3Array] = hazards_ahead(route, drawn[0])
		if not hazards.is_empty():
			var hazard: float = INF
			for corners: PackedVector3Array in hazards:
				var margins: Vector2 = Kit.edge_margins(view_of, tan_half, corners)
				hazard = minf(hazard, minf(margins.x, margins.y))
			facts.hazard_frames += 1
			facts.hazard_boxes += hazards.size()
			facts.hazard_margin = minf(facts.hazard_margin, hazard)
			if hazard < 0.0:
				facts.hazard_outside_frames += 1
				problem = "hazard outside"
		if previous.route_id != current.route_id:
			facts.route_change_frames += 1
		if frames.cuts[index] == 1 and index > 0:
			facts.cut_frames += 1
			facts.last_cut = index
			if facts.first_cut < 0:
				facts.first_cut = index
		if index > 0:
			var seconds: float = frames.times[index] - frames.times[index - 1]
			var bound: float = (STEP_SHARE * racer.origin.distance_to(last_racer)
					+ 2.0 * side_limit * seconds + STEP_EPSILON_M)
			var moved: float = camera.origin.distance_to(last_camera)
			facts.step_share = maxf(facts.step_share, moved / bound)
			if moved > bound:
				facts.step_frames += 1
				if frames.cuts[index] == 0:
					problem = "step of %.3f m" % moved
		last_camera = camera.origin
		last_racer = racer.origin
		if problem != "" and facts.first_problem == "":
			facts.first_problem = "%s at %.3f s (route %d, %.2f m, mode %d)" % [problem,
					frames.times[index], route, drawn[0], current.mode]
	return facts


## The jumps, slides and lane changes of a replay (V3). Only normal jumps count: from the ground
## to the ground of one route, with every state between in the air. A landing or a lane change
## is measured to rest only while nothing new happens for `Kit.SETTLE_LIMIT_SECONDS` after it and
## one tick more; a slide from the frame before it to its end.
static func measure_motion(frames: Kit.Replay) -> RouteMotion:
	var facts: RouteMotion = RouteMotion.new()
	var source: Kit.Recording = frames.source
	if frames.size() == 0:
		return facts
	var states: Array[MotionState] = source.states
	var share: float = frames.config.lateral_follow_share
	var first: int = frames.ticks[0]
	var last: int = frames.ticks[frames.size() - 1]
	var quiet_ticks: int = ceili(Kit.SETTLE_LIMIT_SECONDS / source.tick_seconds) + 1
	var index: int = first
	while index <= last:
		var state: MotionState = states[index]
		var before: MotionState = states[index - 1]
		# A normal jump: from the ground into the air, back on the ground of the same route.
		if Kit._runs(before) and state.mode == MotionState.Mode.AIRBORNE:
			var land: int = index
			var apex: float = 0.0
			while land <= last and states[land].mode == MotionState.Mode.AIRBORNE:
				apex = maxf(apex, states[land].height)
				land += 1
			if (land <= last and Kit._runs(states[land])
					and _one_route(states, index - 1, land) and apex > before.height):
				facts.jumps += 1
				var floor_height: float = maxf(before.height, 0.0)
				var from_time: float = source.drawn_seconds(index - 1) - Kit.TIME_EPSILON
				var to_time: float = source.drawn_seconds(land) + Kit.TIME_EPSILON
				var rise: float = 0.0
				for frame: int in frames.size():
					if frames.times[frame] >= from_time and frames.times[frame] <= to_time:
						rise = maxf(rise, frames.lifts[frame] - floor_height)
				facts.jump_share = maxf(facts.jump_share, rise / (apex - floor_height))
				if _quiet(states, land, mini(land + quiet_ticks, last), true):
					facts.landings += 1
					var landed: float = source.drawn_seconds(land) - Kit.TIME_EPSILON
					var settled: float = landed + Kit.SETTLE_LIMIT_SECONDS
					var until: float = source.drawn_seconds(mini(land + quiet_ticks, last))
					for frame: int in frames.size():
						var time: float = frames.times[frame]
						if time < landed or time > until:
							continue
						var support: float = maxf(states[frames.ticks[frame]].height, 0.0)
						var rest: float = frames.lifts[frame] - support
						facts.landing_overshoot = maxf(facts.landing_overshoot, -rest)
						if time >= settled:
							facts.landing_rest = maxf(facts.landing_rest, absf(rest))
			index = maxi(land, index + 1)
			continue
		# A slide on the ground: the height of the camera from the frame before it to its end.
		if Kit._runs(before) and not before.low_profile and state.low_profile and Kit._runs(state):
			var end: int = index
			while end <= last and states[end].low_profile and Kit._runs(states[end]):
				end += 1
			if _one_route(states, index - 1, end - 1):
				facts.slides += 1
				var start_time: float = source.drawn_seconds(index - 1) + Kit.TIME_EPSILON
				var end_time: float = source.drawn_seconds(end - 1) + Kit.TIME_EPSILON
				var before_lift: float = NAN
				for frame: int in frames.size():
					var time: float = frames.times[frame]
					var support: float = maxf(states[frames.ticks[frame]].height, 0.0)
					if time <= start_time:
						before_lift = frames.lifts[frame] - support
					elif time <= end_time and not is_nan(before_lift):
						facts.slide_change = maxf(facts.slide_change,
								absf(frames.lifts[frame] - support - before_lift))
		# The end of a lane change: the camera goes to its share of the new place.
		if (before.is_changing_lane() and not state.is_changing_lane()
				and state.queued_shift_count == 0 and before.route_id == state.route_id
				and _quiet(states, index, mini(index + quiet_ticks, last), false)):
			var start: int = index - 1
			while start > first and states[start - 1].is_changing_lane():
				start -= 1
			if states[start - 1].route_id == state.route_id:
				facts.lane_changes += 1
				var way: float = signf(state.lateral - states[start - 1].lateral)
				var final: float = state.lateral * share
				var arrived: float = source.drawn_seconds(index) - Kit.TIME_EPSILON
				var until: float = source.drawn_seconds(mini(index + quiet_ticks, last))
				for frame: int in frames.size():
					var time: float = frames.times[frame]
					if time < arrived or time > until:
						continue
					var off: float = frames.laterals[frame] - final
					facts.lane_overshoot = maxf(facts.lane_overshoot, off * way)
					if time >= arrived + Kit.SETTLE_LIMIT_SECONDS:
						facts.lane_rest = maxf(facts.lane_rest, absf(off))
		index += 1
	return facts


## Both edges of the route surface from `SURFACE_NEAR_M` to `SURFACE_FAR_M` ahead of a racer at
## `s` on `route`, continued over the merge at the end of a branch.
static func surface_points(route: int, s: float) -> PackedVector3Array:
	_prepare_course()
	var points: PackedVector3Array = PackedVector3Array()
	var the_course: RaceCourse = course()
	var from_s: float = s + SURFACE_NEAR_M
	var to_s: float = s + SURFACE_FAR_M
	var on: int = route
	while true:
		var length: float = _length(on)
		var merge: RouteConnector = _merge_of(on)
		var end: float = minf(to_s, length) if merge != null else to_s
		if from_s <= end:
			_append_edges(the_course, on, from_s, end, points)
		if merge == null or to_s <= length:
			break
		from_s = merge.to_s + maxf(from_s - merge.from_s, 0.0)
		to_s = merge.to_s + (to_s - merge.from_s)
		on = merge.to_route
	return points


## The eight corners of every standing hazard of the route whose near face lies
## `HAZARD_NEAR_M` to `HAZARD_FAR_M` ahead of a racer at `s` on `route`, continued over a merge.
static func hazards_ahead(route: int, s: float) -> Array[PackedVector3Array]:
	_prepare_course()
	var found: Array[PackedVector3Array] = []
	var from_s: float = s + HAZARD_NEAR_M
	var to_s: float = s + HAZARD_FAR_M
	var on: int = route
	while true:
		var near: PackedFloat64Array = _hazard_s.get(on, PackedFloat64Array())
		var corners: Array = _hazard_corners.get(on, [])
		var place: int = near.bsearch(from_s)
		while place < near.size() and near[place] <= to_s:
			found.append(corners[place])
			place += 1
		var merge: RouteConnector = _merge_of(on)
		if merge == null or to_s <= _length(on):
			break
		from_s = merge.to_s + maxf(from_s - merge.from_s, 0.0)
		to_s = merge.to_s + (to_s - merge.from_s)
		on = merge.to_route
	return found


## The route sequence of the states of a recording (each route once per stay).
static func routes_of(source: Kit.Recording) -> PackedInt32Array:
	var routes: PackedInt32Array = PackedInt32Array()
	for state: MotionState in source.states:
		if routes.is_empty() or routes[routes.size() - 1] != state.route_id:
			routes.append(state.route_id)
	return routes


static func _grow(bounds: Rect2, axis: Rect2) -> Rect2:
	var low: Vector2 = Vector2(minf(bounds.position.x, axis.position.x),
			minf(bounds.position.y, axis.position.y))
	var high: Vector2 = Vector2(maxf(bounds.position.x + bounds.size.x, axis.end.x),
			maxf(bounds.position.y + bounds.size.y, axis.end.y))
	if not is_finite(bounds.position.x):
		return axis
	return Rect2(low, high - low)


static func _one_route(states: Array[MotionState], from_index: int, to_index: int) -> bool:
	for index: int in range(from_index, to_index + 1):
		if states[index].route_id != states[from_index].route_id:
			return false
	return true


## True if the states from `from_index` to `to_index` stay on one route and on the ground, without
## a jump, a slide (`grounded`) or a new lane change (otherwise).
static func _quiet(states: Array[MotionState], from_index: int, to_index: int,
		grounded: bool) -> bool:
	for index: int in range(from_index, to_index + 1):
		var state: MotionState = states[index]
		if state.route_id != states[from_index].route_id or not Kit._runs(state):
			return false
		if grounded and state.low_profile:
			return false
		if not grounded and state.is_changing_lane():
			return false
		if state.recovery != MotionState.Recovery.NONE:
			return false
	return true


static func _length(route: int) -> float:
	var the_course: RaceCourse = course()
	if route == 0:
		return the_course.route_length_m
	return the_course.routes[route - 1].length_m


## The merge (or drop) that leaves the end of a branch; null on route 0.
static func _merge_of(route: int) -> RouteConnector:
	if route == 0:
		return null
	for connector: RouteConnector in course().connectors:
		if connector.kind != RouteConnector.Kind.FORK and connector.from_route == route:
			return connector
	return null


## Appends both edges of `route` from `from_s` to `to_s`: the two ends taken between the kept
## points, every kept point between them.
static func _append_edges(the_course: RaceCourse, route: int, from_s: float, to_s: float,
		points: PackedVector3Array) -> void:
	var edges: PackedVector3Array = _edges[route]
	var last: int = (edges.size() >> 1) - 1
	for end: float in [from_s, to_s]:
		var step: float = clampf(end / EDGE_STEP_M, 0.0, float(last))
		var low: int = mini(floori(step), maxi(last - 1, 0))
		var weight: float = step - float(low)
		points.append(edges[2 * low].lerp(edges[2 * low + 2], weight))
		points.append(edges[2 * low + 1].lerp(edges[2 * low + 3], weight))
	var first_kept: int = ceili(from_s / EDGE_STEP_M)
	var last_kept: int = mini(floori(to_s / EDGE_STEP_M), last)
	for kept: int in range(maxi(first_kept, 0), last_kept + 1):
		points.append(edges[2 * kept])
		points.append(edges[2 * kept + 1])


## The edges of every route every `EDGE_STEP_M` metres and the corners of its standing hazards
## by their near faces, once per process. A packed array read from a Dictionary is a copy, so the
## near faces of a route are collected in a local array and stored once it is complete.
static func _prepare_course() -> void:
	if not _edges.is_empty():
		return
	var the_course: RaceCourse = course()
	var near_faces: Dictionary[int, PackedFloat64Array] = {}
	for route: int in the_course.routes.size() + 1:
		var half: float = 0.5 * float(the_course.lane_count_on(route)) * the_course.lane_width_m
		var edges: PackedVector3Array = PackedVector3Array()
		var steps: int = ceili(_length(route) / EDGE_STEP_M)
		for step: int in steps + 1:
			var s: float = float(step) * EDGE_STEP_M
			edges.append(the_course.to_world(route, s, -half, 0.0))
			edges.append(the_course.to_world(route, s, half, 0.0))
		_edges[route] = edges
		near_faces[route] = PackedFloat64Array()
		_hazard_corners[route] = []
	var standing: Array[CollisionProxy] = []
	for proxy: CollisionProxy in the_course.build_proxies():
		if proxy.schedule != null:
			_moving_hazards += 1
		else:
			standing.append(proxy)
	standing.sort_custom(func(a: CollisionProxy, b: CollisionProxy) -> bool:
		return a.s_min < b.s_min)
	for proxy: CollisionProxy in standing:
		var corners: PackedVector3Array = PackedVector3Array()
		for s: float in [proxy.s_min, proxy.s_max]:
			for lateral: float in [proxy.lateral_min, proxy.lateral_max]:
				for height: float in [0.0, maxf(proxy.height_max, 0.0)]:
					corners.append(the_course.to_world(proxy.route_id, s, lateral, height))
		var faces: PackedFloat64Array = near_faces[proxy.route_id]
		faces.append(proxy.s_min)
		near_faces[proxy.route_id] = faces
		(_hazard_corners[proxy.route_id] as Array).append(corners)
	for route: int in near_faces:
		_hazard_s[route] = near_faces[route]


## The states of one line at `RATE`, its windows and the widening of its FLOW state per state.
static func _record_line(name: String) -> Kit.Recording:
	var record: Kit.Recording = Kit.Recording.new()
	record.speed = SPEEDS[name]
	var recording: RaceInputScript = null
	if name == TECHNICAL_CAP:
		var race: Dictionary = RouteKit.record_race(PackedInt32Array([RouteKit.SLOT]),
				[Pilot.Kind.TECHNICAL], RouteKit.SPEED_CAP, [[]])
		recording = (race["recordings"] as Array)[0]
	else:
		recording = RouteKit.load_recording(name)
	if recording == null:
		record.problems.append("%s: no recording" % name)
		return record
	var race_setup: RaceSetup = RouteKit.setup_for(recording, RATE)
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		record.problems.append("%s: the race cannot be set up" % name)
		return record
	_begin(record, race_setup, simulation)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var state: RaceState = RaceState.new()
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), race_setup.course)
	var offsets: PackedFloat64Array = PackedFloat64Array()
	simulation.copy_state_to(state)
	record.states.append(Kit._copy(state.racer_of_slot(recording.slot).motion))
	offsets.append(model.fov_offset_of(state.racer_of_slot(recording.slot).flow))
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var finish_tick: int = -1
	var hits: int = 0
	var grinds: int = 0
	while finish_tick < 0 and simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		for event: RaceEvent in simulation.step(inputs):
			if event.type == RaceEvents.RACE_ENDED:
				# The tick that the step computed (the simulation counts on after it).
				finish_tick = simulation.get_tick() - 1
			elif event.type == RaceEvents.HIT:
				hits += 1
		simulation.copy_state_to(state)
		var racer: RacerState = state.racer_of_slot(recording.slot)
		var motion: MotionState = Kit._copy(racer.motion)
		if (motion.mode == MotionState.Mode.GRINDING
				and record.states[record.states.size() - 1].mode != MotionState.Mode.GRINDING):
			grinds += 1
		record.states.append(motion)
		offsets.append(model.fov_offset_of(racer.flow))
	_offsets[name] = offsets
	_line_facts[name] = {"finish_tick": finish_tick, "hits": hits, "grinds": grinds,
			"routes": routes_of(record), "boost_states": _count_widened(offsets)}
	for window: Array in windows_of(name):
		_find_window(record, window)
	return record


## The placement line: the racer 10 m before the standing major blocker of R04 in its lane,
## without a press, until `PLACEMENT_TAIL_SECONDS` after it stood up beside it.
static func _record_placement(name: String) -> Kit.Recording:
	var record: Kit.Recording = Kit.Recording.new()
	record.speed = SPEEDS[name]
	var the_course: RaceCourse = course()
	var major: CollisionProxy = null
	for proxy: CollisionProxy in the_course.build_proxies():
		if proxy.is_major() and proxy.schedule == null:
			major = proxy
	if major == null:
		record.problems.append("%s: the course has no standing major hazard" % name)
		return record
	var simulation: RaceSimulation = LaunchKit.race_at(RATE, record.speed, the_course,
			major.s_min - PLACEMENT_LEAD_M, PLACEMENT_LANE)
	if simulation == null:
		record.problems.append("%s: the race cannot be placed" % name)
		return record
	var config: SimulationConfig = RaceKit.load_simulation()
	record.tick_seconds = config.tick_seconds()
	record.start_tick = -LaunchKit.PLACE_TICK
	record.course = the_course
	record.params = simulation.get_params()
	var state: RaceState = RaceState.new()
	var no_inputs: Array[InputFrame] = []
	simulation.copy_state_to(state)
	record.states.append(Kit._copy(state.racers[0].motion))
	var tail: int = config.seconds_to_ticks(PLACEMENT_TAIL_SECONDS)
	for step: int in config.seconds_to_ticks(PLACEMENT_LIMIT_SECONDS):
		simulation.step(no_inputs)
		simulation.copy_state_to(state)
		var now: MotionState = Kit._copy(state.racers[0].motion)
		record.states.append(now)
		var index: int = record.states.size() - 1
		if not record.marks.has(Kit.MARK_MAJOR) and now.recovery == MotionState.Recovery.MAJOR:
			record.marks[Kit.MARK_MAJOR] = index
		if (record.marks.has(Kit.MARK_MAJOR) and not record.marks.has(Kit.MARK_MAJOR_END)
				and now.recovery == MotionState.Recovery.NONE):
			record.marks[Kit.MARK_MAJOR_END] = index
		if (record.marks.has(Kit.MARK_MAJOR_END)
				and index >= record.marks[Kit.MARK_MAJOR_END] + tail):
			break
	for mark: String in Kit.PLACEMENT_MARKS:
		if not record.marks.has(mark):
			record.problems.append("%s: the race never shows the event %s" % [name, mark])
	if record.problems.is_empty():
		Kit._set_window(record, WINDOW_PLACEMENT, 1, record.states.size() - 1)
		_line_facts[name] = {"major_at": record.states[record.marks[Kit.MARK_MAJOR]].s,
				"placed_lateral": record.states[record.marks[Kit.MARK_MAJOR_END]].lateral,
				"before_lateral": record.states[record.marks[Kit.MARK_MAJOR_END] - 1].lateral}
	return record


static func _begin(record: Kit.Recording, race_setup: RaceSetup,
		simulation: RaceSimulation) -> void:
	record.tick_seconds = race_setup.config.tick_seconds()
	record.start_tick = simulation.get_start_tick()
	record.course = race_setup.course
	record.params = simulation.get_params()


## Sets one window of `TECHNICAL_WINDOWS` or `SAFE_WINDOWS` on a recording: from its first state at
## or beyond the first place to its first state at or beyond the last place.
static func _find_window(record: Kit.Recording, window: Array) -> void:
	var first: int = -1
	var last: int = -1
	for index: int in range(1, record.states.size()):
		var state: MotionState = record.states[index]
		if first < 0:
			if state.route_id == window[1] and state.s >= window[2]:
				first = index
		elif state.route_id == window[3] and state.s >= window[4]:
			last = index
			break
	if first < 0 or last < 0:
		record.problems.append("the window %s was not found (first %d, last %d)" % [window[0],
				first, last])
		return
	Kit._set_window(record, window[0], first, last)


static func _count_widened(offsets: PackedFloat64Array) -> int:
	var count: int = 0
	for offset: float in offsets:
		count += 1 if offset > 0.0 else 0
	return count
