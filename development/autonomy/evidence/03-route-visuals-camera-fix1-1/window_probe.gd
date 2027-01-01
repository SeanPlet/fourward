extends SceneTree
## Evidence probe of task 03-route-visuals-camera-fix1-1 (not a test; writes no file). Prints the data
## that the repair relies on (the heading knots of the main route, the branch previews, the hazard
## tables of tests/camera/route_view_kit.gd against the standing proxies of the course) and, per line
## and window of the kit, the states with a hazard ahead and what V2, V5 and V7 measure over the four
## frame sequences without widening, with the race's own FLOW widening and with Overdrive (summed
## frames, smallest margins, the range of the racer on the ground; the first problem if any).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera-fix1-1/window_probe.gd

const Kit := preload("res://tests/camera/camera_kit.gd")
const View := preload("res://tests/camera/route_view_kit.gd")


func _initialize() -> void:
	var course: RaceCourse = View.course()
	var knots: PackedStringArray = PackedStringArray()
	for index: int in course.centerline_s.size():
		knots.append("%.2f:%.2f" % [course.centerline_s[index], course.centerline_heading_deg[index]])
	print("WINDOW_PROBE knots route=0 %s" % " ".join(knots))
	var previews: Array[BranchPreview] = View.previews()
	for index: int in previews.size():
		var fork: RouteConnector = course.connectors[previews[index].connector]
		print("WINDOW_PROBE preview=%d marker_s=%.2f fork_from_route=%d fork_s=%.2f to_route=%d lanes=%s"
				% [index, previews[index].marker_s, fork.from_route, fork.from_s, fork.to_route,
				str(fork.from_lanes)])
	var standing: Dictionary[int, int] = {}
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.schedule == null:
			standing[proxy.route_id] = standing.get(proxy.route_id, 0) + 1
	for route: int in course.route_count():
		var kept: PackedFloat64Array = View.hazard_places(route)
		print("WINDOW_PROBE hazards route=%d standing=%d kept=%d first=%s" % [route,
				standing.get(route, 0), kept.size(), str(Array(kept).slice(0, 6))])
	var total_hazard_frames: int = 0
	var total_outside: int = 0
	var smallest: float = INF
	var empty_windows: int = 0
	for name: String in View.LINES:
		var record: Kit.Recording = View.line(name)
		if not record.problems.is_empty():
			print("WINDOW_PROBE line=%s problems=%s" % [name, record.problems])
			continue
		for window: Array in View.windows_of(name):
			var bounds: Vector2i = record.windows[window[0]]
			var first: MotionState = record.states[bounds.x]
			var last: MotionState = record.states[bounds.y]
			var frames: int = 0
			var hazard_frames: int = 0
			var boxes: int = 0
			var outside: int = 0
			var surface_out: int = 0
			var racer_out: int = 0
			var cuts: int = 0
			var steps: int = 0
			var hazard_margin: float = INF
			var surface_margin: float = INF
			var racer_margin: float = INF
			var ground: Rect2 = Rect2()
			var least_hazard_frames: int = 1 << 30
			var problem: String = ""
			for schedule: String in ["", View.SCHEDULE_RACE, View.SCHEDULE_OVERDRIVE]:
				for sequence: String in Kit.SEQUENCES:
					var facts: View.RouteView = View.view(name, window[0], sequence, schedule)
					frames += facts.frames
					hazard_frames += facts.hazard_frames
					least_hazard_frames = mini(least_hazard_frames, facts.hazard_frames)
					boxes += facts.hazard_boxes
					outside += facts.hazard_outside_frames
					surface_out += facts.surface_outside_frames
					racer_out += facts.racer_outside_frames
					cuts += facts.cut_frames
					steps += facts.step_frames
					hazard_margin = minf(hazard_margin, facts.hazard_margin)
					surface_margin = minf(surface_margin, facts.surface_margin)
					racer_margin = minf(racer_margin, facts.racer_margin)
					if facts.ground_frames > 0:
						ground = facts.ground if ground.size == Vector2.ZERO else ground.merge(
								facts.ground)
					if problem == "" and facts.first_problem != "":
						problem = "%s/%s: %s" % [sequence, "none" if schedule == "" else schedule,
								facts.first_problem]
			total_hazard_frames += hazard_frames
			total_outside += outside
			smallest = minf(smallest, hazard_margin)
			empty_windows += 1 if least_hazard_frames == 0 else 0
			print(("WINDOW_PROBE line=%s window=%s from=%d/%.2f to=%d/%.2f hazard_states=%d |"
					+ " 12 replays: frames=%d hazard_frames=%d (least %d) boxes=%d hazard_out=%d"
					+ " hazard_margin=%.4f surface_out=%d surface_margin=%.4f racer_out=%d"
					+ " racer_margin=%.4f ground_x=%.3f..%.3f ground_y=%.3f..%.3f cuts=%d steps=%d"
					+ " problem=%s") % [name, window[0], first.route_id, first.s, last.route_id,
					last.s, View.hazard_states(name, window[0]), frames, hazard_frames,
					least_hazard_frames, boxes, outside, hazard_margin, surface_out, surface_margin,
					racer_out, racer_margin, ground.position.x, ground.end.x, ground.position.y,
					ground.end.y, cuts, steps, problem])
	print(("WINDOW_PROBE total hazard_frames=%d hazard_outside=%d smallest_hazard_margin=%.4f"
			+ " windows_with_a_replay_without_hazard_frames=%d") % [total_hazard_frames, total_outside,
			smallest,
			empty_windows])
	quit(0)
