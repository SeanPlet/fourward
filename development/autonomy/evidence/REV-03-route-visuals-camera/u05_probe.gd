extends SceneTree
## Reviewer probe of REV-03-route-visuals-camera (evidence only, not a test): the view criteria V2, V5
## and V7 (tests/camera/route_view_kit.gd `view`) and the lane changes of V3 (`measure_motion`) on the
## U05 S-curve of the Phase 03 course (main route 60 to 150 m, docs/TRACK_SEGMENT_GUIDE.md section 8),
## which no window of TECHNICAL_WINDOWS or SAFE_WINDOWS covers (they start at 170 m). Same lines, same
## four frame sequences, with and without the Overdrive widening.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/u05_probe.gd

const Kit := preload("res://tests/camera/camera_kit.gd")
const View := preload("res://tests/camera/route_view_kit.gd")

const WINDOW: String = "u05_s_curve"


func _initialize() -> void:
	for name: String in View.LINES:
		var record: Kit.Recording = View.line(name)
		if not record.problems.is_empty():
			print("U05_PROBE line=%s problems=%s" % [name, record.problems])
			continue
		View._find_window(record, [WINDOW, 0, 55.0, 0, 160.0])
		if not record.windows.has(WINDOW):
			print("U05_PROBE line=%s no window: %s" % [name, record.problems])
			continue
		for schedule: String in ["", View.SCHEDULE_OVERDRIVE]:
			for sequence: String in Kit.SEQUENCES:
				var facts: View.RouteView = View.view(name, WINDOW, sequence, schedule)
				var motion: View.RouteMotion = View.measure_motion(View.replay(name, WINDOW,
						sequence, schedule))
				print(("U05_PROBE line=%s seq=%s sched=%s frames=%d ground=%d x=%.3f..%.3f"
						+ " y=%.3f..%.3f racer_out=%d surface_out=%d (margin %.3f) hazard_out=%d/%d"
						+ " (margin %.3f) cuts=%d steps=%d lanes=%d lane_over=%.4f lane_rest=%.4f"
						+ " first_problem=%s") % [name, sequence,
						"none" if schedule == "" else schedule, facts.frames, facts.ground_frames,
						facts.ground.position.x, facts.ground.end.x, facts.ground.position.y,
						facts.ground.end.y, facts.racer_outside_frames, facts.surface_outside_frames,
						facts.surface_margin, facts.hazard_outside_frames, facts.hazard_frames,
						facts.hazard_margin, facts.cut_frames, facts.step_frames,
						motion.lane_changes, motion.lane_overshoot, motion.lane_rest,
						facts.first_problem])
	quit(0)
