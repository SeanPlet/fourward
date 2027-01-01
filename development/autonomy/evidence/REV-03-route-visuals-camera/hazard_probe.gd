extends SceneTree
## Reviewer probe of REV-03-route-visuals-camera (evidence only, not a test): does the V7 hazard part
## of tests/camera/route_view_kit.gd see any hazard? Prints, per route, the standing proxies of the
## Phase 03 course and the entries that `_prepare_course` kept in `_hazard_s` and `_hazard_corners`,
## then `hazards_ahead` at a few places in front of known rows, and `hazard_frames` of the windows of
## the kit itself (route_safe and route_technical, 1/60 s).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/hazard_probe.gd

const Kit := preload("res://tests/camera/camera_kit.gd")
const View := preload("res://tests/camera/route_view_kit.gd")


func _initialize() -> void:
	var course: RaceCourse = View.course()
	var standing: Dictionary[int, int] = {}
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.schedule == null:
			standing[proxy.route_id] = int(standing.get(proxy.route_id, 0)) + 1
	View.moving_hazards()
	for route: int in course.route_count():
		var kept_s: PackedFloat64Array = View._hazard_s.get(route, PackedFloat64Array())
		var kept_corners: Array = View._hazard_corners.get(route, [])
		print("HAZARD_PROBE route=%d standing_proxies=%d kept_s=%d kept_corners=%d" % [route,
				int(standing.get(route, 0)), kept_s.size(), kept_corners.size()])
	for s: float in [70.0, 90.0, 160.0, 200.0, 450.0, 560.0]:
		print("HAZARD_PROBE hazards_ahead route=0 s=%.1f found=%d" % [s,
				View.hazards_ahead(0, s).size()])
	for name: String in [View.SAFE, View.TECHNICAL]:
		for window: Array in View.windows_of(name):
			var facts: View.RouteView = View.view(name, window[0], Kit.SEQUENCE_60)
			print("HAZARD_PROBE line=%s window=%s frames=%d hazard_frames=%d hazard_boxes=%d"
					% [name, window[0], facts.frames, facts.hazard_frames, facts.hazard_boxes])
	quit(0)
