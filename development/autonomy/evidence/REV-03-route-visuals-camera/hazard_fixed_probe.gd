extends SceneTree
## Reviewer probe of REV-03-route-visuals-camera, session 2 (evidence only, not a test; changes no
## project file). Would the V7 hazard part of tests/camera/route_view_kit.gd hold if it measured
## anything? `_prepare_course` appends to a copy of the PackedFloat64Array kept in `_hazard_s`, so
## the s table stays empty (hazard_probe.gd). This probe lets the kit prepare its course once, then
## writes the two per-route tables again IN MEMORY the way the kit intends (standing proxies sorted by
## s_min; near face s_min; eight corners through RaceCourse.to_world), assigning the packed arrays
## back into the Dictionary. It then measures `View.view` for every window of the kit and for a U05
## window (main 55 to 160 m), in the four frame sequences, without widening, with the race's own
## FLOW widening and with Overdrive, and prints per line and window the summed frames, hazard
## frames, hazard boxes, hazard-outside frames, the smallest hazard margin and the first problem.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/hazard_fixed_probe.gd

const Kit := preload("res://tests/camera/camera_kit.gd")
const View := preload("res://tests/camera/route_view_kit.gd")

const U05_WINDOW: Array = ["u05_s_curve", 0, 55.0, 0, 160.0]


func _initialize() -> void:
	View.moving_hazards()
	var course: RaceCourse = View.course()
	var standing: Array[CollisionProxy] = []
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.schedule == null:
			standing.append(proxy)
	standing.sort_custom(func(a: CollisionProxy, b: CollisionProxy) -> bool:
		return a.s_min < b.s_min)
	var table_s: Dictionary = {}
	var table_corners: Dictionary = {}
	for route: int in course.route_count():
		table_s[route] = PackedFloat64Array()
		table_corners[route] = []
	for proxy: CollisionProxy in standing:
		var corners: PackedVector3Array = PackedVector3Array()
		for s: float in [proxy.s_min, proxy.s_max]:
			for lateral: float in [proxy.lateral_min, proxy.lateral_max]:
				for height: float in [0.0, maxf(proxy.height_max, 0.0)]:
					corners.append(course.to_world(proxy.route_id, s, lateral, height))
		var kept: PackedFloat64Array = table_s[proxy.route_id]
		kept.append(proxy.s_min)
		table_s[proxy.route_id] = kept
		(table_corners[proxy.route_id] as Array).append(corners)
	for route: int in course.route_count():
		View._hazard_s[route] = table_s[route]
		View._hazard_corners[route] = table_corners[route]
		print("HAZARD_FIXED route=%d kept_s=%d kept_corners=%d first_s=%s" % [route,
				View._hazard_s[route].size(), View._hazard_corners[route].size(),
				str(Array(View._hazard_s[route]).slice(0, 6))])
	for s: float in [70.0, 90.0, 160.0, 450.0, 560.0]:
		print("HAZARD_FIXED hazards_ahead route=0 s=%.1f found=%d" % [s,
				View.hazards_ahead(0, s).size()])
	var all_outside: int = 0
	var all_hazard_frames: int = 0
	for name: String in View.LINES:
		var record: Kit.Recording = View.line(name)
		if not record.problems.is_empty():
			print("HAZARD_FIXED line=%s problems=%s" % [name, record.problems])
			continue
		View._find_window(record, U05_WINDOW)
		var windows: Array = View.windows_of(name).duplicate()
		windows.append(U05_WINDOW)
		for window: Array in windows:
			var frames: int = 0
			var hazard_frames: int = 0
			var boxes: int = 0
			var outside: int = 0
			var margin: float = INF
			var first: String = ""
			for schedule: String in ["", View.SCHEDULE_RACE, View.SCHEDULE_OVERDRIVE]:
				for sequence: String in Kit.SEQUENCES:
					var facts: View.RouteView = View.view(name, window[0], sequence, schedule)
					frames += facts.frames
					hazard_frames += facts.hazard_frames
					boxes += facts.hazard_boxes
					outside += facts.hazard_outside_frames
					margin = minf(margin, facts.hazard_margin)
					if first == "" and facts.hazard_outside_frames > 0:
						first = "%s/%s: %s" % [sequence, "none" if schedule == "" else schedule,
								facts.first_problem]
			all_outside += outside
			all_hazard_frames += hazard_frames
			print(("HAZARD_FIXED line=%s window=%s frames=%d hazard_frames=%d hazard_boxes=%d"
					+ " hazard_outside=%d hazard_margin=%.4f first=%s") % [name, window[0], frames,
					hazard_frames, boxes, outside, margin, first])
	print("HAZARD_FIXED total hazard_frames=%d hazard_outside=%d" % [all_hazard_frames,
			all_outside])
	quit(0)
