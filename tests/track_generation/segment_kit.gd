extends RefCounted
## What the suites of tests/track_generation share: the registry and the layout of the data files,
## the assembled Phase 03 course and each template alone (assembled once per run: no suite changes
## an assembly), and the safe-option runs of tests/race/test_course_safe_options.gd for a course
## with several routes.
##
## A safe-option run is made on one route at a time: `view_of` is a course of one route with the
## lanes, the rows and the anchors of that route, on which the recording pilot of
## tests/race/recording_pilot.gd and the movement of a single route run exactly as on the greybox
## course. Which route a racer is on is decided by the connectors, which hold no hazard (the
## clearance of TD-057), so every proxy is met on its own route.

const Table := preload("res://tests/track_generation/segment_table.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const Pilot := preload("res://tests/race/recording_pilot.gd")

const APPROACH_SECONDS: float = 1.0
## A run ends when the racer is this far beyond the reach of its proxy.
const BEYOND_M: float = 3.0
const PILOT_SEED: int = 20261231
const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## A run that has not passed its proxy after this many times the expected ticks has failed.
const PATIENCE: int = 3
## The stored properties of a resource: what its script declares and its data file holds.
const STORED: int = PROPERTY_USAGE_STORAGE | PROPERTY_USAGE_SCRIPT_VARIABLE
const LIST_TYPES: PackedInt32Array = [
	TYPE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_FLOAT64_ARRAY,
	TYPE_PACKED_STRING_ARRAY,
]

static var _registry: SegmentRegistry = null
static var _layout: SegmentCourseLayout = null
static var _course: CourseAssembly = null
static var _alone: Dictionary[StringName, CourseAssembly] = {}


## The registry of the data files. Read only. The kit holds what it loaded: a `load` of a file
## that nothing holds parses the file again, which a filtered run and a tool would pay at every
## call (a whole run holds every data file itself, docs/TESTING_GUIDE.md section 5).
static func registry() -> SegmentRegistry:
	if _registry == null:
		_registry = load(Table.REGISTRY_PATH) as SegmentRegistry
	return _registry


## The layout of the Phase 03 course of the data files. Read only.
static func layout() -> SegmentCourseLayout:
	if _layout == null:
		_layout = load(Table.LAYOUT_PATH) as SegmentCourseLayout
	return _layout


## The assembled Phase 03 course. Read only: every suite of the run gets the same object.
static func course() -> CourseAssembly:
	if _course == null:
		_course = TrackAssembler.assemble(layout(), registry())
	return _course


## The course of one template alone. Read only.
static func alone(id: StringName) -> CourseAssembly:
	if not _alone.has(id):
		_alone[id] = TrackAssembler.assemble_alone(id, layout(), registry())
	return _alone[id]


## A registry with the templates of the data, one of them replaced by `replacement` (by its id).
static func registry_with(replacement: TrackSegmentDefinition) -> SegmentRegistry:
	var changed: SegmentRegistry = SegmentRegistry.new()
	for definition: TrackSegmentDefinition in registry().definitions:
		changed.add(replacement if definition.id == replacement.id else definition)
	return changed


## A copy of a template whose track `index` is a copy too, for a test to change.
static func copy_with_track(definition: TrackSegmentDefinition,
		index: int) -> TrackSegmentDefinition:
	var copy: TrackSegmentDefinition = definition.duplicate() as TrackSegmentDefinition
	var tracks: Array[SegmentTrack] = definition.tracks.duplicate()
	var track: SegmentTrack = tracks[index].duplicate() as SegmentTrack
	track.elevation_s = track.elevation_s.duplicate()
	track.elevation_m = track.elevation_m.duplicate()
	track.row_s = track.row_s.duplicate()
	track.row_cells = track.row_cells.duplicate()
	tracks[index] = track
	copy.tracks = tracks
	return copy


## Where two values differ, each place with its path: resources by their stored script properties,
## lists element by element, frames and boxes as the engine compares them (they hold single
## precision), everything else by `==`. Empty when the two hold the same data.
static func differences(first: Variant, second: Variant, path: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var type: int = typeof(first)
	if type != typeof(second):
		found.append("%s: the types differ" % path)
	elif type == TYPE_OBJECT:
		if first == null or second == null:
			if first != second:
				found.append("%s: one of the two is missing" % path)
			return found
		for property: Dictionary in (first as Object).get_property_list():
			if (int(property["usage"]) & STORED) == STORED:
				var field: String = str(property["name"])
				found.append_array(differences(first.get(field), second.get(field),
						"%s.%s" % [path, field]))
	elif LIST_TYPES.has(type):
		if first.size() != second.size():
			found.append("%s: %d and %d entries" % [path, first.size(), second.size()])
			return found
		for index: int in first.size():
			found.append_array(differences(first[index], second[index],
					"%s[%d]" % [path, index]))
	elif type == TYPE_TRANSFORM3D or type == TYPE_AABB:
		if not first.is_equal_approx(second):
			found.append("%s: %s and %s" % [path, first, second])
	elif first != second:
		found.append("%s: %s and %s" % [path, first, second])
	return found


## The templates of the authoring table, as tests/track_generation/write_segments.gd builds them.
static func table_definitions() -> Array[TrackSegmentDefinition]:
	var shapes: Array[CollisionProxy] = Table.load_shapes(
			load(Table.MAJOR_SHAPE_PATH) as CollisionProxy)
	return Table.build_all(shapes, Kit.load_movement().base_speed_mps)


## The set-up of a race on `course` at `rate` ticks per second for all four slots.
static func setup_on(course: RaceCourse, rate: int) -> RaceSetup:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2, 3]))
	race_setup.course = course
	return race_setup


## One route of a course as a course of its own: its lanes, rows and anchors, on route 0.
static func view_of(course: RaceCourse, route_id: int) -> RaceCourse:
	var view: RaceCourse = RaceCourse.new()
	view.course_id = course.course_id
	view.lane_count = course.lane_count_on(route_id)
	view.lane_width_m = course.lane_width_m
	view.shape_keys = course.shape_keys
	view.shapes = course.shapes
	view.start_lanes = PackedInt32Array([0])
	if route_id == 0:
		view.route_length_m = course.route_length_m
		view.finish_s = course.finish_s
		view.row_s = course.row_s
		view.row_cells = course.row_cells
	else:
		var route: CourseRoute = course.routes[route_id - 1]
		view.route_length_m = route.length_m
		view.finish_s = route.length_m
		view.row_s = route.row_s
		view.row_cells = route.row_cells
	for anchor: RecoveryAnchor in course.anchors:
		if anchor.route_id == route_id:
			view.anchors.append(RecoveryAnchor.create(0, anchor.s, anchor.lane))
	return view


## Runs into every proxy of every route of `course` and over every lane of every marked launch at
## `speed` m/s and `rate` ticks per second. Returns the runs that ended in a hit or a fall, each
## with its proxy; `counts` gets "runs" and "launch_runs" added.
static func safe_option_failures(course: RaceCourse, speed: float, rate: int,
		counts: Dictionary[String, int]) -> PackedStringArray:
	var failures: PackedStringArray = PackedStringArray()
	var simulation: SimulationConfig = Kit.load_simulation(rate)
	for route_id: int in course.route_count():
		var view: RaceCourse = view_of(course, route_id)
		var movement: MovementConfig = Kit.load_movement(speed)
		movement.lane_count = view.lane_count
		var params: MovementParams = MovementParams.new(movement, simulation)
		var integrator: MovementIntegrator = MovementIntegrator.new(params)
		var proxies: Array[CollisionProxy] = view.build_proxies()
		var field: HazardField = HazardField.new(proxies, simulation)
		var pilot: Pilot = Pilot.new(view, params, PILOT_SEED)
		var ground: GroundProfile = GroundProfile.new()
		var launches: Array[LaunchOpportunity] = []
		if route_id == 0 and course.opportunity_set != null:
			launches = course.opportunity_set.launches
		var ramps: Array[LaunchRamp] = []
		for launch: LaunchOpportunity in launches:
			ramps.append(launch.ramp)
		ground.set_ramps(ramps)
		for proxy: CollisionProxy in proxies:
			var lane: int = params.nearest_lane(0.5 * (proxy.lateral_min + proxy.lateral_max))
			var harm: String = _run_past(view, params, integrator, field, pilot, ground, lane,
					RaceCourse.reach_start(proxy) - speed * APPROACH_SECONDS,
					RaceCourse.reach_end(proxy) + BEYOND_M, false)
			counts["runs"] = counts.get("runs", 0) + 1
			if harm != "":
				failures.append("route %d, proxy %d (%s): %s" % [route_id, proxy.id,
						proxy.kind_tag(), harm])
		for launch: LaunchOpportunity in launches:
			for lane: int in launch.ramp.lanes:
				var harm: String = _run_past(view, params, integrator, field, pilot, ground, lane,
						launch.ramp.start_s - speed * APPROACH_SECONDS,
						launch.landing_end_s + BEYOND_M, true)
				counts["launch_runs"] = counts.get("launch_runs", 0) + 1
				if harm != "":
					failures.append("launch %d in lane %d: %s" % [launch.ramp.id, lane, harm])
	return failures


## One racer from `from_s` in `lane` to `to_s`, driven by the pilot, which starts anew for the
## run. Returns what went wrong; an empty text if the racer passed without a hit and without a
## fall and, with `must_launch`, took off on the way.
static func _run_past(view: RaceCourse, params: MovementParams, integrator: MovementIntegrator,
		field: HazardField, pilot: Pilot, ground: GroundProfile, lane: int, from_s: float,
		to_s: float, must_launch: bool) -> String:
	var state: MotionState = MotionState.new()
	state.reset_to_lane(lane, params.lane_center(lane))
	state.s = from_s
	state.forward_speed = params.base_speed
	if field.overlap_at(0, 0, state.s, state.lateral, 0.0, 0.5 * params.racer_length,
			0.5 * params.racer_width, params.standing_height) != HazardField.NONE:
		return "the run starts inside a proxy"
	pilot.restart(PILOT_SEED)
	var report: StepReport = StepReport.new()
	var expected_ticks: int = ceili((to_s - from_s) / (params.base_speed * params.tick_seconds))
	var launched: bool = false
	for tick: int in PATIENCE * expected_ticks:
		var input: InputFrame = InputFrame.create(tick, pilot.decide(state), 0)
		var events: int = integrator.step_on_course(state, input, 1.0, tick, field, view.anchors,
				report, ground)
		if (events & HARM) != 0:
			return "harmed by proxy %d at %s m in tick %d" % [report.proxy_id, state.s, tick]
		launched = launched or (events & MovementIntegrator.LAUNCHED) != 0
		if state.s >= to_s:
			return "the racer passed without taking off" if must_launch and not launched else ""
	return "the racer did not get past it: it stands at %s m" % state.s
