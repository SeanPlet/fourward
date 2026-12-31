extends SceneTree
## Evidence probe of task 03-slipstream (not a suite, not part of any test run): where the time of
## one tick of a recorded race goes, for the clean script `clean_01` at 120 ticks per second, as
## tests/race/test_recorded_scripts.gd plays it. It times the whole loop of `RaceKit.run_race`
## with a checker, the same loop without the checker, the movement of the racer alone, and the
## single calls of the loop. Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/tick_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")

const RATE: int = 120
const SCRIPT_NAME: String = "clean_01"
const ATTEMPTS: int = 3


func _initialize() -> void:
	var recording: RaceInputScript = Kit.load_recording(SCRIPT_NAME)
	var full_usec: int = 1 << 40
	var step_usec: int = 1 << 40
	var move_usec: int = 1 << 40
	var write_usec: int = 1 << 40
	var copy_usec: int = 1 << 40
	var observe_usec: int = 1 << 40
	var ticks: int = 0
	var move_s: float = 0.0
	var race_s: float = 0.0
	for attempt: int in ATTEMPTS:
		# The loop of `Kit.play`: the player, the step, the checker, the events.
		var started: int = Time.get_ticks_usec()
		var played: Dictionary = Kit.play(recording, RATE)
		full_usec = mini(full_usec, Time.get_ticks_usec() - started)
		var first: RaceSimulation = played["simulation"]
		ticks = first.get_tick()
		# The same loop without the checker.
		var race_setup: RaceSetup = Kit.setup_for(recording, RATE)
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
				simulation.get_start_tick())
		var inputs: Array[InputFrame] = []
		started = Time.get_ticks_usec()
		for tick: int in ticks:
			player.write_frame(tick, inputs)
			simulation.step(inputs)
		step_usec = mini(step_usec, Time.get_ticks_usec() - started)
		var racer: RacerState = RacerState.new()
		simulation.copy_racer_to(recording.slot, racer)
		race_s = racer.motion.s
		# The frames of the player alone.
		started = Time.get_ticks_usec()
		for tick: int in ticks:
			player.write_frame(tick, inputs)
		write_usec = mini(write_usec, Time.get_ticks_usec() - started)
		# The copy that the checker makes in every tick.
		started = Time.get_ticks_usec()
		for tick: int in ticks:
			simulation.copy_racer_to(recording.slot, racer)
		copy_usec = mini(copy_usec, Time.get_ticks_usec() - started)
		# The checker on a race that has ended: its copy and its early return are not what a
		# tick costs, so a second race is stepped and only the calls of `observe` are timed.
		var watched: RaceSimulation = Kit.make_race(race_setup)
		var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
		var in_observe: int = 0
		for tick: int in ticks:
			player.write_frame(tick, inputs)
			var events: Array[RaceEvent] = watched.step(inputs)
			var before: int = Time.get_ticks_usec()
			checker.observe(watched, events)
			in_observe += Time.get_ticks_usec() - before
		observe_usec = mini(observe_usec, in_observe)
		# The movement of the racer alone, with the inputs of the script, as the race asks for it
		# (no FLOW, no validator, no tracker: the multiplier is 1 in a clean script).
		var params: MovementParams = MovementParams.new(race_setup.movement, race_setup.config)
		var course: RaceCourse = race_setup.course
		var hazards: HazardField = HazardField.new(course.build_proxies(), race_setup.config)
		var integrator: MovementIntegrator = MovementIntegrator.new(params, null,
				course.build_rail_field())
		var motion: MotionState = MotionState.new()
		var lane: int = course.start_lanes[recording.slot]
		motion.reset_to_lane(lane, params.lane_center(lane))
		var report: StepReport = StepReport.new()
		var anchors: Array[RecoveryAnchor] = []
		var start_tick: int = simulation.get_start_tick()
		var frames: Array[InputFrame] = []
		for tick: int in ticks:
			frames.append(player.frame_at(tick))
		started = Time.get_ticks_usec()
		for tick: int in range(start_tick, ticks):
			integrator.step_on_course(motion, frames[tick], 1.0, tick - start_tick, hazards,
					anchors, report, null, null)
		move_usec = mini(move_usec, Time.get_ticks_usec() - started)
		move_s = motion.s
	print("TICK_PROBE script=%s rate=%d ticks=%d full_usec=%d step_usec=%d move_usec=%d "
			% [SCRIPT_NAME, RATE, ticks, full_usec, step_usec, move_usec]
			+ "write_usec=%d copy_usec=%d observe_usec=%d race_s=%s move_s=%s"
			% [write_usec, copy_usec, observe_usec, race_s, move_s])
	quit(0)
