extends SceneTree
## Reviewer probe of REV-03-route-graph: cases at the edges of the route rules that the suites
## of task 03-route-graph do not step, on the fixture course of tests/race/route_kit.gd, at 60
## and 120 ticks per second and at 12 and 18 m/s. It changes no project file and is no test of
## the project.
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-route-graph/edge_probe.gd
##
## Cases (plan section 4.2 rows C1, C2, C4; section 4.5):
##   later_stage   a racer of stage 1 enters route 1, whose own gate ends stage 0: that gate
##                 changes nothing, the progress never falls except at the fall, and the racer
##                 passes gate 1 on the main route.
##   falling_fork  a racer below the surface (falling where it lost the ground) at a fork.
##   coyote_fork   the same racer with coyote time left that jumps in the tick of the fork.
##   coyote_end    the same at the end of a branch (its merge).
##   hit_in_change a fork taken during a lane change leaves `lane_from` off the branch; a major
##                 and a minor hit in that change must leave the racer on a lane of the branch.
##   slide_drop    a sliding racer crosses a drop.
##   finished      a finished racer runs out over a merge.
##
## Exit code 0 if every check holds, 1 otherwise. Lines are printed and written to
## edge_probe.txt beside this file.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

const OUT_PATH: String = "res://development/autonomy/evidence/REV-03-route-graph/edge_probe.txt"
const ONE: PackedInt32Array = [0]
const TOLERANCE: float = 0.000000001
## Where the probe puts a proxy on route 1 for `hit_in_change`: tried in this order until the
## course has no problem.
const NEAR_ROWS: PackedFloat64Array = [1.55, 1.8, 2.0, 2.4]

var _lines: PackedStringArray = PackedStringArray()
var _failed: int = 0
var _checks: int = 0


func _initialize() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			_later_stage(rate, speed)
			_falling_at_a_fork(rate, speed, false)
			_falling_at_a_fork(rate, speed, true)
			_coyote_jump_at_the_end(rate, speed)
			_hit_in_change(rate, speed, Routes.MAJOR_KEY)
			_hit_in_change(rate, speed, "L")
			_slide_over_a_drop(rate, speed)
			_finished_over_a_merge(rate, speed)
	_line("EDGE_SUMMARY checks=%d failed=%d verdict=%s" % [_checks, _failed,
			"pass" if _failed == 0 else "fail"])
	var file: FileAccess = FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if file == null:
		print("EDGE_ERROR cannot write %s" % OUT_PATH)
		quit(2)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	quit(0 if _failed == 0 else 1)


func _later_stage(rate: int, speed: float) -> void:
	var note: String = "later_stage %d ticks/s %s m/s" % [rate, speed]
	var simulation: RaceSimulation = _race(rate, speed, ONE, null)
	if not _check(simulation != null, "%s: the race is set up" % note):
		return
	var step: float = speed / float(rate)
	var state: RaceState = Kit.read_state(simulation)
	Routes.place(state.racers[0], 0, Routes.CONNECTOR_FROM_S[Routes.FORK_1] - 0.5 * step, 3,
			speed, 1)
	_check(Kit.write_state(simulation, state) == OK, "%s: the state is taken" % note)
	var racer: RacerState = RacerState.new()
	var labels: PackedStringArray = PackedStringArray()
	var previous: float = -INF
	var backward: int = 0
	var wrong_share: int = 0
	var changed_on_branch: int = 0
	var branch_ticks: int = 0
	var checkpoint_route: int = -1
	var checkpoint_s: float = 0.0
	var ticks: int = 0
	while ticks < 40 * rate and racer.stage_index < 2:
		var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
		simulation.copy_racer_to(0, racer)
		ticks += 1
		var fell: bool = false
		for event: RaceEvent in events:
			labels.append(_label(event))
			fell = fell or event.type == RaceEvents.FELL
			if event.type == RaceEvents.CHECKPOINT_PASSED:
				checkpoint_route = racer.motion.route_id
				checkpoint_s = racer.motion.s
		if racer.motion.route_id == 1:
			branch_ticks += 1
			if racer.stage_index != 1 or racer.checkpoints_passed != 1:
				changed_on_branch += 1
		if racer.mapped_progress < previous and not fell:
			backward += 1
		previous = racer.mapped_progress
		var reference: float = Routes.reference_progress(racer.motion.route_id, racer.motion.s)
		var from: float = Routes.gate_on(0, racer.stage_index - 1)
		var share: float = clampf((reference - from) / (Routes.gate_on(0, racer.stage_index)
				- from), 0.0, 1.0)
		if (absf(racer.mapped_progress - reference) > TOLERANCE
				or absf(racer.stage_progress - share) > TOLERANCE):
			wrong_share += 1
	_check(branch_ticks > 0, "%s: the racer ran on route 1" % note)
	_check(changed_on_branch == 0, "%s: ticks on route 1 with another stage: %d" % [note,
			changed_on_branch])
	_check(backward == 0, "%s: ticks whose progress fell without a fall: %d" % [note, backward])
	_check(wrong_share == 0, "%s: ticks off the progress of the tables: %d" % [note, wrong_share])
	_check(labels == PackedStringArray(["hit minor low", "recovered minor", "fell",
			"recovered fall", "checkpoint_passed"]), "%s: events %s" % [note, labels])
	_check(checkpoint_route == 0 and checkpoint_s >= Routes.CHECKPOINTS[1],
			"%s: gate 1 passed on route %d at %s m" % [note, checkpoint_route, checkpoint_s])
	_check(racer.stage_index == 2 and racer.checkpoints_passed == 2,
			"%s: stage %d, checkpoints %d" % [note, racer.stage_index, racer.checkpoints_passed])
	_line("EDGE_CASE %s branch_ticks=%d events=%s gate_1_route=%d gate_1_s=%s" % [note,
			branch_ticks, labels, checkpoint_route, checkpoint_s])


## A racer below the surface half a step before fork 2 in lane 2, a lane of the fork. Without
## coyote time it falls in that tick; with coyote time and a JUMP press it jumps.
func _falling_at_a_fork(rate: int, speed: float, jumps: bool) -> void:
	var note: String = "%s %d ticks/s %s m/s" % ["coyote_fork" if jumps else "falling_fork", rate,
			speed]
	var simulation: RaceSimulation = _race(rate, speed, ONE, null)
	if not _check(simulation != null, "%s: the race is set up" % note):
		return
	var params: MovementParams = simulation.get_params()
	var step: float = speed / float(rate)
	var from_s: float = Routes.CONNECTOR_FROM_S[Routes.FORK_2] - 0.5 * step
	_put_below(simulation, 0, from_s, 2, speed, 1, 3 if jumps else 0)
	var events: Array[RaceEvent] = Routes.step_pressed(simulation, 0,
			InputFrame.JUMP if jumps else 0)
	var racer: RacerState = Routes.racer_of(simulation, 0)
	var first_route: int = racer.motion.route_id
	var first_s: float = racer.motion.s
	var first_mode: int = racer.motion.mode
	var labels: PackedStringArray = PackedStringArray()
	for event: RaceEvent in events:
		labels.append(_label(event))
	if not jumps:
		_check(labels == PackedStringArray(["fell"]), "%s: events %s" % [note, labels])
		_check(first_route == 0 and first_s == Routes.MAIN_ANCHOR_S,
				"%s: put on route %d at %s m" % [note, first_route, first_s])
		_check(racer.stage_index == 1, "%s: stage %d" % [note, racer.stage_index])
	else:
		# It goes on in the air; it must come down on a route, in a lane of it, without a
		# script error, and pass gate 1 of the route that it is on, once.
		var ticks: int = 0
		var off_lane: int = 0
		while ticks < 20 * rate and racer.stage_index < 2:
			for event: RaceEvent in Kit.step_idle(simulation, 1):
				labels.append(_label(event))
			simulation.copy_racer_to(0, racer)
			ticks += 1
			if (racer.motion.lane_to < 0
					or racer.motion.lane_to >= Routes.LANES[racer.motion.route_id]):
				off_lane += 1
		_check(off_lane == 0, "%s: ticks off the lanes of its route: %d" % [note, off_lane])
		_check(racer.stage_index == 2 and racer.checkpoints_passed == 2,
				"%s: stage %d, checkpoints %d" % [note, racer.stage_index,
				racer.checkpoints_passed])
		_check(labels.count("checkpoint_passed") == 1, "%s: events %s" % [note, labels])
	_line(("EDGE_CASE %s coyote_ticks=%d after_first_tick=route %d at %s m mode %d events=%s"
			+ " end=route %d at %s m stage %d") % [note, params.coyote_ticks, first_route, first_s,
			first_mode, labels, racer.motion.route_id, racer.motion.s, racer.stage_index])


## The racer below the surface with coyote time half a step before the end of route 1 jumps.
func _coyote_jump_at_the_end(rate: int, speed: float) -> void:
	var note: String = "coyote_end %d ticks/s %s m/s" % [rate, speed]
	var simulation: RaceSimulation = _race(rate, speed, ONE, null)
	if not _check(simulation != null, "%s: the race is set up" % note):
		return
	var step: float = speed / float(rate)
	var from_s: float = Routes.CONNECTOR_FROM_S[Routes.MERGE_1] - 0.5 * step
	_put_below(simulation, 1, from_s, 1, speed, 1, 3)
	var labels: PackedStringArray = PackedStringArray()
	for event: RaceEvent in Routes.step_pressed(simulation, 0, InputFrame.JUMP):
		labels.append(_label(event))
	var racer: RacerState = Routes.racer_of(simulation, 0)
	var first_route: int = racer.motion.route_id
	var first_s: float = racer.motion.s
	var largest: float = racer.mapped_progress
	var beyond_gate: int = 0
	var negative: int = 0
	var ticks: int = 0
	while ticks < 20 * rate and not (racer.motion.route_id == 0 and racer.motion.s > 75.0):
		for event: RaceEvent in Kit.step_idle(simulation, 1):
			labels.append(_label(event))
		simulation.copy_racer_to(0, racer)
		ticks += 1
		largest = maxf(largest, racer.mapped_progress)
		if racer.motion.s < 0.0:
			negative += 1
		if racer.mapped_progress > Routes.CHECKPOINTS[1]:
			beyond_gate += 1
	_check(negative == 0, "%s: ticks at a negative position: %d" % [note, negative])
	_check(beyond_gate == 0, "%s: ticks beyond gate 1: %d" % [note, beyond_gate])
	_check(racer.motion.route_id == 0 and racer.stage_index == 1
			and racer.checkpoints_passed == 1, "%s: ends on route %d in stage %d" % [note,
			racer.motion.route_id, racer.stage_index])
	_check(labels.count("checkpoint_passed") == 0, "%s: events %s" % [note, labels])
	_line(("EDGE_CASE %s after_first_tick=route %d at %s m events=%s end=route %d at %s m"
			+ " stage %d ticks=%d") % [note, first_route, first_s, labels, racer.motion.route_id,
			racer.motion.s, racer.stage_index, ticks])


## A proxy of `key` near the start of lane 0 of route 1, and a racer that takes fork 1 from
## lane 2 by a lane change pressed in the tick of the fork: `lane_from` is then -1.
func _hit_in_change(rate: int, speed: float, key: String) -> void:
	var note: String = "hit_in_change '%s' %d ticks/s %s m/s" % [key, rate, speed]
	var course: RaceCourse = null
	var row_s: float = 0.0
	for candidate: float in NEAR_ROWS:
		var built: RaceCourse = Routes.build()
		built.routes[0].row_s = PackedFloat64Array([candidate, Routes.MAJOR_S, Routes.GAP_1_S])
		built.routes[0].row_cells = PackedStringArray([key + ".", "." + Routes.MAJOR_KEY, "G."])
		if built.problems().is_empty():
			course = built
			row_s = candidate
			break
	if not _check(course != null, "%s: a course with the proxy has no problem" % note):
		return
	var simulation: RaceSimulation = _race(rate, speed, ONE, course)
	if not _check(simulation != null, "%s: the race is set up" % note):
		return
	var params: MovementParams = simulation.get_params()
	var step: float = speed / float(rate)
	var state: RaceState = Kit.read_state(simulation)
	Routes.place(state.racers[0], 0, Routes.CONNECTOR_FROM_S[Routes.FORK_1] - 0.5 * step, 2,
			speed, 0)
	_check(Kit.write_state(simulation, state) == OK, "%s: the state is taken" % note)
	Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
	var racer: RacerState = Routes.racer_of(simulation, 0)
	_check(racer.motion.route_id == 1 and racer.motion.lane_from == -1
			and racer.motion.lane_to == 0, "%s: on route %d from lane %d to lane %d" % [note,
			racer.motion.route_id, racer.motion.lane_from, racer.motion.lane_to])
	var labels: PackedStringArray = PackedStringArray()
	var hit_from: int = -99
	var off_lane: int = 0
	var off_route: int = 0
	var ticks: int = 0
	var settled: bool = false
	var left_edge: float = Routes.lane_center(1, 0) - Routes.LANE_WIDTH
	var right_edge: float = Routes.lane_center(1, 1)
	while ticks < 6 * rate and not settled:
		var from_before: int = racer.motion.lane_from
		for event: RaceEvent in Kit.step_idle(simulation, 1):
			labels.append(_label(event))
			if event.type == RaceEvents.HIT and hit_from == -99:
				hit_from = from_before
		simulation.copy_racer_to(0, racer)
		ticks += 1
		var motion: MotionState = racer.motion
		if motion.lane_to < 0 or motion.lane_to >= Routes.LANES[1]:
			off_lane += 1
		if (motion.route_id != 1 or motion.lateral < left_edge - TOLERANCE
				or motion.lateral > right_edge + TOLERANCE):
			off_route += 1
		settled = (not labels.is_empty() and motion.recovery_ticks_left <= 0
				and motion.lane_from == motion.lane_to)
	var end: MotionState = racer.motion
	_check(off_lane == 0, "%s: ticks moving to a lane that route 1 does not have: %d" % [note,
			off_lane])
	_check(off_route == 0, "%s: ticks off route 1 or beside its lanes: %d" % [note, off_route])
	_check(settled and end.lane_from == end.lane_to and end.lane_to >= 0
			and end.lane_to < Routes.LANES[1]
			and end.lateral == Routes.lane_center(1, end.lane_to),
			"%s: ends in lane %d from lane %d at %s m across" % [note, end.lane_to, end.lane_from,
			end.lateral])
	_line(("EDGE_CASE %s row_s=%s change_ticks=%d events=%s lane_from_at_the_hit=%d"
			+ " end=lane %d lateral %s mode %d ticks=%d") % [note, row_s, params.lane_change_ticks,
			labels, hit_from, end.lane_to, end.lateral, end.mode, ticks])


func _slide_over_a_drop(rate: int, speed: float) -> void:
	var note: String = "slide_drop %d ticks/s %s m/s" % [rate, speed]
	var simulation: RaceSimulation = _race(rate, speed, ONE, null)
	if not _check(simulation != null, "%s: the race is set up" % note):
		return
	var step: float = speed / float(rate)
	var end_s: float = Routes.CONNECTOR_FROM_S[Routes.DROP_2]
	var state: RaceState = Kit.read_state(simulation)
	Routes.place(state.racers[0], 2, end_s - 1.5 * step, 1, speed, 2)
	_check(Kit.write_state(simulation, state) == OK, "%s: the state is taken" % note)
	var events: Array[RaceEvent] = Routes.step_pressed(simulation, 0, InputFrame.SLIDE)
	var motion: MotionState = Routes.racer_of(simulation, 0).motion
	_check(motion.route_id == 2 and motion.mode == MotionState.Mode.SLIDING,
			"%s: sliding on route %d in mode %d" % [note, motion.route_id, motion.mode])
	events.append_array(Kit.step_idle(simulation, 1))
	motion = Routes.racer_of(simulation, 0).motion
	_check(motion.route_id == 0 and motion.mode == MotionState.Mode.AIRBORNE
			and not motion.low_profile and motion.slide_ticks_left == 0
			and absf(motion.height - Routes.DROP_HEIGHT_M) < TOLERANCE,
			"%s: after the drop on route %d, mode %d, low %s, height %s" % [note, motion.route_id,
			motion.mode, motion.low_profile, motion.height])
	var ticks: int = 0
	while motion.mode == MotionState.Mode.AIRBORNE and ticks < 3 * rate:
		events.append_array(Kit.step_idle(simulation, 1))
		motion = Routes.racer_of(simulation, 0).motion
		ticks += 1
	_check(motion.mode == MotionState.Mode.GROUNDED and motion.height == 0.0
			and motion.route_id == 0 and not motion.low_profile,
			"%s: landed in mode %d at height %s" % [note, motion.mode, motion.height])
	_check(events.is_empty(), "%s: events: %d" % [note, events.size()])
	_line("EDGE_CASE %s air_ticks=%d end=route %d at %s m mode %d" % [note, ticks,
			motion.route_id, motion.s, motion.mode])


func _finished_over_a_merge(rate: int, speed: float) -> void:
	var note: String = "finished %d ticks/s %s m/s" % [rate, speed]
	var simulation: RaceSimulation = _race(rate, speed, PackedInt32Array([0, 1]), null)
	if not _check(simulation != null, "%s: the race is set up" % note):
		return
	var step: float = speed / float(rate)
	var state: RaceState = Kit.read_state(simulation)
	var done: RacerState = state.racers[0]
	Routes.place(done, 3, Routes.LENGTHS[3] - 0.25 * step, 0, speed, 2)
	done.finished = true
	done.finish_tick = state.tick - 1
	done.finish_fraction = 0.5
	done.stage_progress = 1.0
	done.mapped_progress = Routes.FINISH_S
	Routes.place(state.racers[1], 0, 5.0, 2, speed, 0)
	state.ranking = PackedInt32Array([0, 1])
	if not _check(Kit.write_state(simulation, state) == OK, "%s: the state is taken" % note):
		return
	var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
	var racer: RacerState = Routes.racer_of(simulation, 0)
	var joined: float = Routes.CONNECTOR_TO_S[Routes.MERGE_3]
	_check(racer.motion.route_id == 0 and racer.motion.s > joined
			and racer.motion.s < joined + step and racer.motion.lane_to == 0,
			"%s: on route %d at %s m in lane %d" % [note, racer.motion.route_id, racer.motion.s,
			racer.motion.lane_to])
	_check(racer.finished and racer.mapped_progress == Routes.FINISH_S
			and racer.stage_index == 2, "%s: finished %s, mapped progress %s, stage %d" % [note,
			racer.finished, racer.mapped_progress, racer.stage_index])
	_check(events.is_empty(), "%s: events: %d" % [note, events.size()])
	_check(Kit.read_state(simulation).ranking == PackedInt32Array([0, 1]),
			"%s: ranking %s" % [note, Kit.read_state(simulation).ranking])
	_line("EDGE_CASE %s end=route %d at %s m mapped=%s" % [note, racer.motion.route_id,
			racer.motion.s, racer.mapped_progress])


## A race on the fixture course, or on `course`, after its countdown and its first racing tick.
func _race(rate: int, speed: float, slots: PackedInt32Array,
		course: RaceCourse) -> RaceSimulation:
	var race_setup: RaceSetup = Routes.make_setup(rate, speed, slots)
	if course != null:
		race_setup.course = course
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if simulation == null:
		return null
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	return simulation


## Writes the racer of slot 0 on to a route, in the air a little below the surface and going
## down, having lost the ground where it is, with `coyote` ticks of coyote time.
func _put_below(simulation: RaceSimulation, route: int, s: float, lane: int, speed: float,
		stage: int, coyote: int) -> void:
	var state: RaceState = Kit.read_state(simulation)
	Routes.place(state.racers[0], route, s, lane, speed, stage)
	var motion: MotionState = state.racers[0].motion
	motion.mode = MotionState.Mode.AIRBORNE
	motion.height = -0.002
	motion.vertical_speed = -0.05
	motion.coyote_ticks_left = coyote
	motion.ground_lost_s = s
	_check(Kit.write_state(simulation, state) == OK, "a racer below the surface is taken")


func _label(event: RaceEvent) -> String:
	var label: String = String(event.type)
	for tag: StringName in event.context_tags:
		label += " " + String(tag)
	return label


func _check(holds: bool, text: String) -> bool:
	_checks += 1
	if not holds:
		_failed += 1
		_line("EDGE_FAIL %s" % text)
	return holds


func _line(text: String) -> void:
	_lines.append(text)
	print(text)
