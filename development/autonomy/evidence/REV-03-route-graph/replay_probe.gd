extends SceneTree
## Reviewer probe of REV-03-route-graph, session 2: two cases that the suites of task
## 03-route-graph do not step, on the fixture course of tests/race/route_kit.gd, at 60 and 120
## ticks per second and at 12 and 18 m/s. It changes no project file and is no test of the project.
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-route-graph/replay_probe.gd
##
##   fork_in_change  a fork taken in the tick of a lane press from outside its lane range leaves
##                   `lane_from` at -1 on the branch until the change completes. A snapshot of every
##                   tick of that change, restored into another race and replayed, must give the
##                   bytes of the first run after every tick and its hash at the end (AC5).
##   nested_branch   a branch of a branch (the course of test_a_branch_of_a_branch_maps_its_
##                   progress_through_its_parent): a racer runs route 1, route 4, route 1, route 0.
##                   Its mapped progress never falls, gains at most the progress of one tick of
##                   movement, is the one of the graph in every tick, its stage changes only at
##                   gate 0 of route 1, and it passes one checkpoint (C1, C2, C7).
##
## Exit code 0 if every check holds, 1 otherwise. Lines are printed and written to
## replay_probe.txt beside this file.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

const OUT_PATH: String = "res://development/autonomy/evidence/REV-03-route-graph/replay_probe.txt"
const ONE: PackedInt32Array = [0]
const TOLERANCE: float = 0.000000001
## The steepest mapped progress of the nested course: the 10 m of route 4 map to 12 m of route 1,
## which map by 40 / 42 to the main route.
const NESTED_SLOPE: float = 1.2 * 40.0 / 42.0

var _lines: PackedStringArray = PackedStringArray()
var _failed: int = 0
var _checks: int = 0


func _initialize() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			_fork_in_change(rate, speed)
			_nested_branch(rate, speed)
	_line("REPLAY_SUMMARY checks=%d failed=%d verdict=%s" % [_checks, _failed,
			"pass" if _failed == 0 else "fail"])
	var file: FileAccess = FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if file == null:
		print("REPLAY_ERROR cannot write %s" % OUT_PATH)
		quit(2)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	quit(0 if _failed == 0 else 1)


func _fork_in_change(rate: int, speed: float) -> void:
	var note: String = "%d ticks/s %s m/s" % [rate, speed]
	var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
	var fresh: RaceSimulation = Routes.make_race(rate, speed, ONE)
	if simulation == null or fresh == null:
		_check(false, "fork_in_change: the races are set up, %s" % note)
		return
	var params: MovementParams = simulation.get_params()
	var step: float = speed * params.tick_seconds
	var state: RaceState = Kit.read_state(simulation)
	Routes.place(state.racers[0], 0, Routes.CONNECTOR_FROM_S[Routes.FORK_1] - 0.5 * step, 2,
			speed, 0)
	_check(Kit.write_state(simulation, state) == OK, "fork_in_change: the state is taken, %s" % note)
	var ticks: int = params.lane_change_ticks + 6
	var snapshots: Array[PackedByteArray] = []
	var off_lane_states: int = 0
	for index: int in ticks:
		snapshots.append(simulation.snapshot())
		_step(simulation, index)
		var motion: MotionState = Routes.racer_of(simulation, 0).motion
		if motion.route_id == 1 and motion.lane_from == -1 and motion.lane_to == 0:
			off_lane_states += 1
	snapshots.append(simulation.snapshot())
	var end_hash: int = simulation.state_hash()
	var end: MotionState = Routes.racer_of(simulation, 0).motion
	_check(off_lane_states == params.lane_change_ticks - 1,
			"fork_in_change: %d states on route 1 with lane_from -1, expected %d, %s"
			% [off_lane_states, params.lane_change_ticks - 1, note])
	_check(end.route_id == 1 and end.lane_from == 0 and end.lane_to == 0
			and end.lateral == Routes.lane_center(1, 0),
			"fork_in_change: the change ends on the centre of lane 0 of route 1, %s" % note)
	var refused: int = 0
	var wrong_states: int = 0
	var wrong_ends: int = 0
	var replayed: int = 0
	for from: int in ticks:
		if fresh.restore(snapshots[from]) != OK:
			refused += 1
			continue
		if fresh.snapshot() != snapshots[from]:
			wrong_states += 1
		for index: int in range(from, ticks):
			_step(fresh, index)
			replayed += 1
			if fresh.snapshot() != snapshots[index + 1]:
				wrong_states += 1
		if fresh.state_hash() != end_hash:
			wrong_ends += 1
	_check(refused == 0, "fork_in_change: %d snapshots refused, %s" % [refused, note])
	_check(wrong_states == 0, "fork_in_change: %d states with other bytes, %s"
			% [wrong_states, note])
	_check(wrong_ends == 0, "fork_in_change: %d replays with another end hash, %s"
			% [wrong_ends, note])
	_line(("REPLAY_CASE fork_in_change %s window_ticks=%d states_with_lane_from_-1=%d"
			+ " restores=%d replayed_ticks=%d refused=%d wrong_states=%d wrong_ends=%d")
			% [note, ticks, off_lane_states, ticks, replayed, refused, wrong_states, wrong_ends])


## Tick `index` of the window of `_fork_in_change`: the lane press in its first tick.
func _step(simulation: RaceSimulation, index: int) -> void:
	Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT if index == 0 else 0)


func _nested_branch(rate: int, speed: float) -> void:
	var note: String = "%d ticks/s %s m/s" % [rate, speed]
	var course: RaceCourse = Routes.build()
	course.routes.append(CourseRoute.create(10.0, 2, PackedInt32Array(), PackedFloat64Array()))
	course.connectors.append(RouteConnector.create(RouteConnector.Kind.FORK, 1, 12.0, 4, 0.0,
			PackedInt32Array([1]), PackedInt32Array([0])))
	course.connectors.append(RouteConnector.create(RouteConnector.Kind.MERGE, 4, 10.0, 1, 24.0,
			PackedInt32Array([0, 1]), PackedInt32Array([0, 1])))
	course.anchors.append(RecoveryAnchor.create(4, 2.0, 0))
	var race_setup: RaceSetup = Routes.make_setup(rate, speed, ONE)
	race_setup.course = course
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if simulation == null:
		_check(false, "nested_branch: the race is set up (%s), %s" % [race_setup.problems(), note])
		return
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	var graph: RouteGraph = RouteGraph.new(course)
	var step: float = speed * simulation.get_params().tick_seconds
	var state: RaceState = Kit.read_state(simulation)
	Routes.place(state.racers[0], 1, 10.0, 1, speed, 0)
	_check(Kit.write_state(simulation, state) == OK, "nested_branch: the state is taken, %s" % note)
	var visited: PackedInt32Array = PackedInt32Array([1])
	var previous: float = graph.mapped_progress(1, 10.0)
	var racer: RacerState = RacerState.new()
	var falling: int = 0
	var jumps: int = 0
	var off_graph: int = 0
	var stage_errors: int = 0
	var checkpoints: int = 0
	var harm: int = 0
	var largest: float = 0.0
	var pressed: bool = false
	var ticks: int = 0
	while ticks < 12 * rate:
		simulation.copy_racer_to(0, racer)
		var bits: int = 0
		# Back on route 1 in lane 0: one lane to the right, away from the gap of lane 0 at 34 m.
		if not pressed and visited.size() == 3 and racer.motion.s > 25.0:
			bits = InputFrame.LANE_RIGHT
			pressed = true
		var events: Array[RaceEvent] = Routes.step_pressed(simulation, 0, bits)
		ticks += 1
		simulation.copy_racer_to(0, racer)
		var motion: MotionState = racer.motion
		if visited[visited.size() - 1] != motion.route_id:
			visited.append(motion.route_id)
		var gained: float = racer.mapped_progress - previous
		largest = maxf(largest, gained)
		falling += 1 if gained < -TOLERANCE else 0
		jumps += 1 if gained > step * NESTED_SLOPE + TOLERANCE else 0
		if absf(racer.mapped_progress - graph.mapped_progress(motion.route_id, motion.s)) > TOLERANCE:
			off_graph += 1
		previous = racer.mapped_progress
		var beyond_gate: bool = motion.route_id == 0 or (motion.route_id == 1 and motion.s >= 42.0)
		stage_errors += 1 if racer.stage_index != (1 if beyond_gate else 0) else 0
		checkpoints += Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED).size()
		harm += (Kit.events_of(events, RaceEvents.HIT).size()
				+ Kit.events_of(events, RaceEvents.FELL).size())
		if motion.route_id == 0 and motion.s > 72.0:
			break
	_check(visited == PackedInt32Array([1, 4, 1, 0]), "nested_branch: routes %s, %s"
			% [visited, note])
	_check(falling == 0, "nested_branch: %d ticks with falling progress, %s" % [falling, note])
	_check(jumps == 0, "nested_branch: %d ticks that gain more than a step, %s" % [jumps, note])
	_check(off_graph == 0, "nested_branch: %d ticks off the progress of the graph, %s"
			% [off_graph, note])
	_check(stage_errors == 0, "nested_branch: %d ticks in a wrong stage, %s" % [stage_errors, note])
	_check(checkpoints == 1, "nested_branch: %d checkpoints passed, %s" % [checkpoints, note])
	_check(harm == 0, "nested_branch: %d hits and falls, %s" % [harm, note])
	_check(pressed, "nested_branch: the lane press was made, %s" % note)
	_line(("REPLAY_CASE nested_branch %s ticks=%d routes=%s largest_gain=%s bound=%s falling=%d"
			+ " jumps=%d off_graph=%d stage_errors=%d checkpoints=%d harm=%d end=route %d at %s m"
			+ " stage %d") % [note, ticks, visited, largest, step * NESTED_SLOPE, falling, jumps,
			off_graph, stage_errors, checkpoints, harm, racer.motion.route_id, racer.motion.s,
			racer.stage_index])


func _check(holds: bool, what: String) -> void:
	_checks += 1
	if not holds:
		_failed += 1
		_line("REPLAY_FAIL %s" % what)


func _line(text: String) -> void:
	print(text)
	_lines.append(text)
