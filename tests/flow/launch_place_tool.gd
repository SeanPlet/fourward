extends SceneTree
## Where the marked launch of task 02-trick-landing may lie (docs/plans/PHASE_02.md section 3
## item 4):
##   tools/dev/godot --headless -s res://tests/flow/launch_place_tool.gd
## Plays each of the 14 recorded Phase 01 scripts at 60 and at 120 ticks per second on the
## greybox course and marks, per lane and per metre along the route, every place that the volume
## of the racer reaches (its footprint against the lane widened by half the racer width, in the
## air as well). Prints, per lane, every stretch of at least `MIN_FREE_M` metres from `FIRST_S` m
## on that no script reaches: a launch inside such a stretch is passed over by none of them.
##
## Exit code: 0 after the table is printed.

const Kit := preload("res://tests/race/race_kit.gd")

## Stretches shorter than this are not printed.
const MIN_FREE_M: int = 20
## The start straight is left out: the racers accelerate there.
const FIRST_S: int = 40
const BINS: int = 760

## Per lane, one flag per metre of the route: 1 where a script reaches it.
var _taken: Array[PackedByteArray] = []


func _initialize() -> void:
	var course: RaceCourse = Kit.load_course()
	for lane: int in course.lane_count:
		var bins: PackedByteArray = PackedByteArray()
		bins.resize(BINS)
		bins.fill(0)
		_taken.append(bins)
	var names: PackedStringArray = Kit.CLEAN_SCRIPTS.duplicate()
	names.append(Kit.FAST_SCRIPT)
	names.append_array(Kit.RECOVERY_SCRIPTS)
	var runs: int = 0
	for rate: int in Kit.RATES:
		for script_name: String in names:
			_mark_run(Kit.load_recording(script_name), rate, course)
			runs += 1
	print("LAUNCH_PLACE runs=%d min_free_m=%d first_s=%d" % [runs, MIN_FREE_M, FIRST_S])
	for lane: int in course.lane_count:
		var bins: PackedByteArray = _taken[lane]
		var start: int = -1
		for metre: int in range(FIRST_S, int(course.finish_s) + 1):
			var free: bool = metre < int(course.finish_s) and bins[metre] == 0
			if free and start < 0:
				start = metre
			elif not free and start >= 0:
				if metre - start >= MIN_FREE_M:
					print("LAUNCH_PLACE_FREE lane=%d s_from=%d s_to=%d length=%d"
							% [lane, start, metre, metre - start])
				start = -1
	quit(0)


## One race of one script; every tick marks the metres that the racer volume covers in each lane.
func _mark_run(recording: RaceInputScript, rate: int, course: RaceCourse) -> void:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var params: MovementParams = simulation.get_params()
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var racer: RacerState = RacerState.new()
	var half_length: float = 0.5 * params.racer_length
	var reach: float = 0.5 * course.lane_width_m + 0.5 * params.racer_width
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		simulation.copy_racer_to(recording.slot, racer)
		var s: float = racer.motion.s
		var first: int = clampi(floori(s - half_length), 0, BINS - 1)
		var last: int = clampi(floori(s + half_length), 0, BINS - 1)
		for lane: int in course.lane_count:
			if absf(racer.motion.lateral - course.lane_center(lane)) >= reach:
				continue
			for metre: int in range(first, last + 1):
				_taken[lane][metre] = 1
