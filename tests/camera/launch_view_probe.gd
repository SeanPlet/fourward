extends SceneTree
## Prints what tests/camera/test_launch_view.gd measures over the marked launch of the greybox
## course (task 02-trick-landing item 5), for the evidence of the task:
##   tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd
## One line per speed and frame sequence: the frames in the air and at the apex, the smallest
## margin of the racer in the air (V2, share of the viewport height) and in every frame, the apex,
## the largest lift of the camera and its share of the apex, the overshoot after the landing and
## the distance from the rest height from 0.5 s after the landing (V3). For information it also
## prints the band of the racer on the ground (the ramp included) and the look-ahead of V7.
##
## Exit code: 0 after the lines are printed, 1 if a recording has a problem.

const Kit := preload("res://tests/camera/camera_kit.gd")


func _initialize() -> void:
	var problems: int = 0
	for speed: float in Kit.SPEEDS:
		var source: Kit.Recording = Kit.launch_recording(speed)
		for problem: String in source.problems:
			print("LAUNCH_VIEW_PROBLEM speed=%s %s" % [speed, problem])
			problems += 1
		if not source.problems.is_empty():
			continue
		var marks: Dictionary[String, int] = source.marks
		print("LAUNCH_VIEW_RECORDING speed=%s states=%d ramp=%d take_off=%d apex=%d land=%d"
				% [speed, source.states.size(), marks[Kit.MARK_RAMP], marks[Kit.MARK_TAKE_OFF],
				marks[Kit.MARK_APEX], marks[Kit.MARK_LAUNCH_LAND]]
				+ " land_s=%.3f" % source.states[marks[Kit.MARK_LAUNCH_LAND]].s)
		for sequence: String in Kit.SEQUENCES:
			var view: Kit.ViewFacts = Kit.view_facts(speed, Kit.WINDOW_LAUNCH, sequence)
			var flight: Kit.LaunchFacts = Kit.launch_facts(speed, sequence)
			print(("LAUNCH_VIEW speed=%s sequence=%s frames=%d air_frames=%d apex_frames=%d"
					+ " air_margin=%.4f racer_margin=%.4f racer_outside=%d apex_m=%.4f rise_m=%.4f"
					+ " rise_share=%.4f overshoot_m=%.4f rest_m=%.4f rest_frames=%d")
					% [speed, sequence, view.frames, view.air_frames, flight.apex_frames,
					view.air_margin, view.racer_margin, view.racer_outside_frames, flight.apex,
					flight.rise, flight.rise / flight.apex, flight.landing_overshoot,
					flight.landing_rest, flight.landing_rest_frames])
			print(("LAUNCH_VIEW_INFO speed=%s sequence=%s ground_frames=%d ground_x=%.3f..%.3f"
					+ " ground_y=%.3f..%.3f surface_outside=%d hazard_frames=%d"
					+ " hazard_outside=%d")
					% [speed, sequence, view.ground_frames, view.ground_x_min, view.ground_x_max,
					view.ground_y_min, view.ground_y_max, view.surface_outside_frames,
					view.hazard_frames, view.hazard_outside_frames])
			_print_band_split(speed, sequence)
	quit(1 if problems > 0 else 0)


## The band of the racer on the ground (feet, centre, top of the head; y from the top) split
## into the frames on the ramp (drawn above the route surface) and on the flat route surface.
func _print_band_split(speed: float, sequence: String) -> void:
	var frames: Kit.Replay = Kit.replay(speed, Kit.WINDOW_LAUNCH, sequence)
	var source: Kit.Recording = frames.source
	var counts: PackedInt32Array = PackedInt32Array([0, 0])
	var y_min: PackedFloat64Array = PackedFloat64Array([INF, INF])
	var y_max: PackedFloat64Array = PackedFloat64Array([-INF, -INF])
	var s_at_y_min: PackedFloat64Array = PackedFloat64Array([0.0, 0.0])
	for index: int in frames.size():
		var tick: int = frames.ticks[index]
		if not Kit.is_on_ground(source, tick):
			continue
		var drawn: PackedFloat64Array = Kit.drawn_racer(source, tick, frames.fractions[index])
		var view: Transform3D = ViewProjection.view_of(frames.transforms[index])
		var racer_view: Transform3D = view * Transform3D(
				source.course.centerline_transform(0, drawn[0]).basis,
				source.course.to_world(0, drawn[0], drawn[1], drawn[2]))
		var axis: Rect2 = ViewProjection.place_bounds(racer_view,
				ViewProjection.tan_half(frames.fovs[index]), Kit.ASPECT, Kit.racer_axis(drawn[3]))
		var part: int = 1 if drawn[2] > 0.0 else 0
		counts[part] += 1
		if axis.position.y < y_min[part]:
			y_min[part] = axis.position.y
			s_at_y_min[part] = drawn[0]
		y_max[part] = maxf(y_max[part], axis.end.y)
	print(("LAUNCH_VIEW_BAND speed=%s sequence=%s flat_frames=%d flat_y=%.3f..%.3f"
			+ " ramp_frames=%d ramp_y=%.3f..%.3f ramp_y_min_at_s=%.3f")
			% [speed, sequence, counts[0], y_min[0], y_max[0], counts[1], y_min[1], y_max[1],
			s_at_y_min[1]])
