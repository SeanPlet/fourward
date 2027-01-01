extends SceneTree
## Measuring probe of task 03-route-visuals-camera (evidence only, not a test): plays committed
## Phase 03 scripts at 60 ticks/s, replays the UNCHANGED FollowCameraModel with one frame per tick
## and prints per feature window: frames, cuts, the projected racer axis (x range, y range) on the
## ground and on rails, and the smallest margin of the route surface 10-80 m ahead (both edges,
## every 5 m, continued over a merge).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/view_probe.gd

const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const SCRIPTS: PackedStringArray = ["route_technical", "route_safe", "route_safe_cap"]
const ASPECT: float = 16.0 / 9.0
const CONFIG_PATH: String = "res://resources/camera/follow_camera_config.tres"


## Session 3: the look-ahead (m) and its share of the heading that each pass uses
## (FollowCameraModel.look_ahead_m, look_share).
const VARIANTS: Array[Vector2] = [Vector2(25.0, 1.0), Vector2(25.0, 0.7), Vector2(20.0, 1.0)]


func _initialize() -> void:
	for variant: Vector2 in VARIANTS:
		print("VIEW_PROBE look_ahead_m=%s look_share=%s" % [variant.x, variant.y])
		for script_name: String in SCRIPTS:
			_probe(script_name, variant.x, variant.y)
	quit(0)


func _probe(script_name: String, look: float, share: float = 1.0) -> void:
	var recording: RaceInputScript = RouteKit.load_recording(script_name)
	var race_setup: RaceSetup = RouteKit.setup_for(recording, 60)
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		print("VIEW_PROBE %s setup failed" % script_name)
		return
	var course: RaceCourse = race_setup.course
	var params: MovementParams = simulation.get_params()
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var states: Array[MotionState] = []
	var state: RaceState = RaceState.new()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var ended: bool = false
	while not ended and simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		for event: RaceEvent in simulation.step(inputs):
			ended = ended or event.type == RaceEvents.RACE_ENDED
		simulation.copy_state_to(state)
		var motion: MotionState = MotionState.new()
		motion.copy_from(state.racer_of_slot(recording.slot).motion)
		states.append(motion)
	var graph: RouteGraph = RouteGraph.new(course)
	var model: FollowCameraModel = FollowCameraModel.new(load(CONFIG_PATH) as FollowCameraConfig,
			course)
	model.look_ahead_m = look
	model.look_share = share
	var seconds: float = race_setup.config.tick_seconds()
	var facts: Dictionary = {}
	for index: int in range(1, states.size()):
		var before: MotionState = states[index - 1]
		var now: MotionState = states[index]
		model.follow_states(before, now, 1.0, seconds, seconds)
		var window: String = _window_of(now)
		if window == "":
			continue
		if not facts.has(window):
			facts[window] = {"frames": 0, "cuts": 0, "ground": 0, "gx": Vector2(INF, -INF),
					"gy": Vector2(INF, -INF), "grind": 0, "ry": Vector2(INF, -INF),
					"surface": INF, "outside": 0, "air": 0, "air_margin": INF}
		var entry: Dictionary = facts[window]
		entry["frames"] += 1
		if model.was_cut():
			entry["cuts"] += 1
		var view: Transform3D = ViewProjection.view_of(model.get_transform())
		var tan_half: float = ViewProjection.tan_half(model.get_fov())
		var body: float = params.body_height(now.low_profile)
		var racer_view: Transform3D = view * Transform3D(
				course.centerline_transform(now.route_id, now.s).basis,
				course.to_world(now.route_id, now.s, now.lateral, now.height))
		var axis: Rect2 = ViewProjection.place_bounds(racer_view, tan_half, ASPECT,
				PackedVector3Array([Vector3.ZERO, Vector3(0.0, body, 0.0)]))
		var ground: bool = (_runs(before) and _runs(now))
		var place: String = "%d:%.1f m%d sup=%.2f lift=%.2f h=%.2f" % [now.route_id, now.s,
				now.mode, model.get_support(), model.get_lift(), now.height]
		if ground:
			entry["ground"] += 1
			if axis.position.x < entry["gx"].x:
				entry["at_xmin"] = place
			if axis.end.x > entry["gx"].y:
				entry["at_xmax"] = place
			if axis.position.y < entry["gy"].x:
				entry["at_ymin"] = place
			entry["gx"] = Vector2(minf(entry["gx"].x, axis.position.x), maxf(entry["gx"].y, axis.end.x))
			entry["gy"] = Vector2(minf(entry["gy"].x, axis.position.y), maxf(entry["gy"].y, axis.end.y))
		elif now.mode == MotionState.Mode.GRINDING:
			entry["grind"] += 1
			if axis.position.y < entry["ry"].x:
				entry["at_rail_ymin"] = place
			entry["ry"] = Vector2(minf(entry["ry"].x, axis.position.y), maxf(entry["ry"].y, axis.end.y))
		elif now.mode == MotionState.Mode.AIRBORNE:
			entry["air"] += 1
			var margins: Vector2 = ViewProjection.edge_margins(axis)
			entry["air_margin"] = minf(entry["air_margin"], minf(margins.x * ASPECT, margins.y))
		var points: PackedVector3Array = _surface_ahead(course, graph, now)
		var surface: Vector2 = ViewProjection.edge_margins(ViewProjection.place_bounds(view,
				tan_half, ASPECT, points))
		var margin: float = minf(surface.x, surface.y)
		if margin < entry["surface"]:
			entry["at_surface"] = place
		entry["surface"] = minf(entry["surface"], margin)
		if margin < 0.0:
			entry["outside"] += 1
	var passed: PackedStringArray = PackedStringArray()
	for window: String in facts:
		var entry: Dictionary = facts[window]
		if (entry["cuts"] == 0 and entry["gx"].x >= 0.35 and entry["gx"].y <= 0.65
				and entry["gy"].x >= 0.55 and entry["gy"].y <= 0.85 and entry["outside"] == 0
				and (entry["grind"] == 0 or (entry["ry"].x >= 0.55 and entry["ry"].y <= 0.85))):
			passed.append(window)
			continue
		print("VIEW_PROBE %s %s frames=%d cuts=%d ground=%d x=%.3f..%.3f y=%.3f..%.3f grind=%d"
				% [script_name, window, entry["frames"], entry["cuts"], entry["ground"],
				entry["gx"].x, entry["gx"].y, entry["gy"].x, entry["gy"].y, entry["grind"]]
				+ " rail_y=%.3f..%.3f air=%d air_margin=%.3f surface_min=%.3f outside=%d"
				% [entry["ry"].x, entry["ry"].y, entry["air"], entry["air_margin"],
				entry["surface"], entry["outside"]])
		var worst: String = ""
		for key: String in ["at_xmin", "at_xmax", "at_ymin", "at_rail_ymin", "at_surface"]:
			if entry.has(key):
				worst += " %s=[%s]" % [key, entry[key]]
		print("VIEW_PROBE_AT %s %s%s" % [script_name, window, worst])
	print("VIEW_PROBE_PASS %s %s" % [script_name, ",".join(passed)])


## The feature window of a racer position, or "".
static func _window_of(motion: MotionState) -> String:
	var s: float = motion.s
	match motion.route_id:
		0:
			if s >= 60.0 and s < 140.0:
				return "bend_75"
			if s >= 170.0 and s < 230.0:
				return "fork_190"
			if s >= 400.0 and s < 454.0:
				return "deck_rise_merge_454"
			if s >= 454.0 and s < 478.0:
				return "after_merge_454"
			if s >= 478.0 and s < 530.0:
				return "drop_494"
			if s >= 530.0 and s < 544.0:
				return "before_fork_544"
			if s >= 544.0 and s < 630.0:
				return "s_curve_or_merge_620"
		1:
			if s < 45.0:
				return "branch_climb"
			if s >= 240.0:
				return "branch_merge_454"
			return "branch_deck_rails"
		2:
			return "shortcut"
	return ""


static func _runs(motion: MotionState) -> bool:
	return motion.mode == MotionState.Mode.GROUNDED or motion.mode == MotionState.Mode.SLIDING


## Both edges of the route surface from 10 m to 80 m ahead, every 5 m, continued over a merge.
static func _surface_ahead(course: RaceCourse, graph: RouteGraph,
		motion: MotionState) -> PackedVector3Array:
	var points: PackedVector3Array = PackedVector3Array()
	var ahead: float = 10.0
	while ahead <= 80.0:
		var route_id: int = motion.route_id
		var s: float = motion.s + ahead
		if s > graph.length(route_id):
			for connector: RouteConnector in course.connectors:
				if connector.kind != RouteConnector.Kind.FORK and connector.from_route == route_id:
					s = connector.to_s + (s - connector.from_s)
					route_id = connector.to_route
					break
		var half: float = 0.5 * float(course.lane_count_on(route_id)) * course.lane_width_m
		points.append(course.to_world(route_id, s, -half, 0.0))
		points.append(course.to_world(route_id, s, half, 0.0))
		ahead += 5.0
	return points
