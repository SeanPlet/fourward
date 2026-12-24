extends SceneTree
## Prints what tests/camera/test_stable_view.gd measures (docs/plans/PHASE_01.md section 4.3,
## V2 to V5 and V7), as numbers for the evidence of a task:
##   tools/dev/godot --headless -s res://tests/camera/stable_view_report.gd -- --out=<res path>
## One line per speed, frame sequence, window and criterion. With `--out` the lines go into
## that file and only the lines that start with STABLE_VIEW time are printed; without it every
## line is printed. The tool asserts nothing: the suite does, with the limits of the plan. Its
## last line is STABLE_VIEW_REPORT_DONE, and the exit code is 0 if the file could be written.

const Kit := preload("res://tests/camera/camera_kit.gd")

const ARG_OUT: String = "out"
const OUT_PREFIX: String = "res://"
const TIME_PREFIX: String = "STABLE_VIEW time"

var _lines: PackedStringArray = PackedStringArray()
var _to_file: bool = false


func _initialize() -> void:
	var arguments: UserArgs = UserArgs.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text(ARG_OUT)
	if (not arguments.unknown_names([ARG_OUT]).is_empty() or not arguments.positional().is_empty()
			or (arguments.has(ARG_OUT) and (not out_path.begins_with(OUT_PREFIX)
			or out_path.contains("..")))):
		print("STABLE_VIEW_REPORT_FAILED usage: [--out=res://<file>]")
		quit(1)
		return
	_to_file = arguments.has(ARG_OUT)
	_report()
	var exit_code: int = 0
	if _to_file:
		var folder: String = out_path.get_base_dir()
		if not DirAccess.dir_exists_absolute(folder):
			DirAccess.make_dir_recursive_absolute(folder)
		var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		if file == null:
			print("STABLE_VIEW_REPORT_FAILED cannot write %s" % out_path)
			exit_code = 1
		else:
			file.store_string("\n".join(_lines) + "\n")
			file.close()
			print("STABLE_VIEW lines=%d file=%s" % [_lines.size(), out_path])
	print("STABLE_VIEW_REPORT_DONE")
	quit(exit_code)


func _report() -> void:
	var started: int = Time.get_ticks_usec()
	for speed: float in Kit.SPEEDS:
		var source: Kit.Recording = Kit.recording(speed)
		var placement: Kit.Recording = Kit.placement_recording(speed)
		_say("STABLE_VIEW recording speed=%s states=%d placement_states=%d problems=%s%s"
				% [speed, source.states.size(), placement.states.size(), source.problems,
				placement.problems])
		for record: Kit.Recording in [source, placement]:
			for mark: String in record.marks:
				var state: MotionState = record.states[record.marks[mark]]
				_say(("STABLE_VIEW mark speed=%s course=%s %s state=%d s=%.3f lateral=%.3f"
						+ " height=%.3f") % [speed, record.course.course_id, mark,
						record.marks[mark], state.s, state.lateral, state.height])
			for window: String in record.windows:
				_say("STABLE_VIEW window speed=%s %s states=%d..%d seconds=%.3f" % [speed, window,
						record.windows[window].x, record.windows[window].y,
						float(record.windows[window].y - record.windows[window].x)
						* record.tick_seconds])
	_say("%s recordings_msec=%d" % [TIME_PREFIX, _lap(started)])
	started = Time.get_ticks_usec()
	var frames: int = 0
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			for window: String in Kit.WINDOWS:
				frames += Kit.replay(speed, window, sequence).size()
			frames += Kit.replay(speed, Kit.WINDOW_MOVES, sequence, true).size()
	_say("%s replays_msec=%d frames=%d" % [TIME_PREFIX, _lap(started), frames])
	started = Time.get_ticks_usec()
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			for window: String in Kit.WINDOWS:
				_say_view(Kit.view_facts(speed, window, sequence), "speed=%s sequence=\"%s\""
						% [speed, sequence] + " window=%s reduced=false" % window)
			_say_view(Kit.view_facts(speed, Kit.WINDOW_MOVES, sequence, true),
					"speed=%s sequence=\"%s\" window=moves reduced=true" % [speed, sequence])
	_say("%s view_facts_msec=%d" % [TIME_PREFIX, _lap(started)])
	started = Time.get_ticks_usec()
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var motion: Kit.MotionFacts = Kit.motion_facts(speed, sequence)
			_say(("STABLE_VIEW v3 speed=%s sequence=\"%s\" apex=%.4f jump_rise=%.4f"
					+ " landing_overshoot=%.4f landing_rest=%.4f slide_change=%.4f"
					+ " lane_overshoot=%.4f lane_rest=%.5f sweep_overshoot=%.4f sweep_rest=%.5f")
					% [speed, sequence, motion.apex, motion.jump_rise, motion.landing_overshoot,
					motion.landing_rest, motion.slide_change, motion.lane_overshoot,
					motion.lane_rest, motion.sweep_overshoot, motion.sweep_rest])
			for window: String in Kit.WINDOWS:
				if sequence != Kit.SEQUENCE_120:
					var path: Kit.PathFacts = Kit.path_facts(speed, window, sequence)
					_say(("STABLE_VIEW v4 speed=%s sequence=\"%s\" window=%s frames=%d"
							+ " position_m=%.5f angle_degrees=%.5f worst_seconds=%.3f")
							% [speed, sequence, window, path.frames, path.position_m,
							path.angle_degrees, path.worst_seconds])
				var mark: String = ""
				if window == Kit.WINDOW_FALL:
					mark = Kit.MARK_FALL
				elif window == Kit.WINDOW_PLACEMENT:
					mark = Kit.MARK_MAJOR_END
				var steps: Kit.StepFacts = Kit.step_facts(speed, window, sequence, mark)
				_say(("STABLE_VIEW v5 speed=%s sequence=\"%s\" window=%s cut_frames=%d"
						+ " first_cut=%d step_frames=%d first_step=%d forward_mps=%.3f"
						+ " side_mps=%.3f cut_rest_error_m=%.6f")
						% [speed, sequence, window, steps.cut_frames, steps.first_cut,
						steps.step_frames, steps.first_step, steps.forward_mps, steps.side_mps,
						steps.cut_rest_error_m])
	_say("%s other_facts_msec=%d" % [TIME_PREFIX, _lap(started)])


func _say_view(facts: Kit.ViewFacts, note: String) -> void:
	_say(("STABLE_VIEW view %s frames=%d ground_frames=%d ground_x=%.4f..%.4f"
			+ " ground_y=%.4f..%.4f air_frames=%d air_margin=%.4f racer_margin=%.4f"
			+ " racer_outside=%d surface_margin=%.4f surface_outside=%d hazard_frames=%d"
			+ " hazard_boxes=%d hazard_margin=%.4f hazard_outside=%d")
			% [note, facts.frames, facts.ground_frames, facts.ground_x_min, facts.ground_x_max,
			facts.ground_y_min, facts.ground_y_max, facts.air_frames, facts.air_margin,
			facts.racer_margin, facts.racer_outside_frames, facts.surface_margin,
			facts.surface_outside_frames, facts.hazard_frames, facts.hazard_boxes,
			facts.hazard_margin, facts.hazard_outside_frames])


func _say(line: String) -> void:
	_lines.append(line)
	if not _to_file or line.begins_with(TIME_PREFIX):
		print(line)


func _lap(started_usec: int) -> int:
	return int(float(Time.get_ticks_usec() - started_usec) / 1000.0)
