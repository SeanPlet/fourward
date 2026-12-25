extends SceneTree
## One-off measurement of task 02-skilled-vs-safe (evidence, not a suite): how the time of one
## racing tick of a scripted race splits between the movement and the layers above it. Plays
## clean_01 REPEATS times per rate: the whole step of `RaceSimulation`, the movement alone
## (`MovementIntegrator.step_on_course` with the hazard field, anchors, report and ramps of the
## course), the movement with the progress tracker and the ranking, the script player alone, and
## an empty loop of the same length. Prints the mean msec per race of each.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/profile_step_layers.gd

const Kit := preload("res://tests/race/race_kit.gd")
const REPEATS: int = 3
const MODES: PackedStringArray = ["race_step", "movement", "movement_progress", "player", "loop"]


func _initialize() -> void:
	var recording: RaceInputScript = Kit.load_recording("clean_01")
	for rate: int in Kit.RATES:
		var ticks: int = _race_ticks(recording, rate)
		for mode: String in MODES:
			var started: int = Time.get_ticks_usec()
			for index: int in REPEATS:
				_run(recording, rate, mode, ticks)
			var msec: float = float(Time.get_ticks_usec() - started) / 1000.0 / float(REPEATS)
			print("PROFILE rate=%d ticks=%d mode=%s msec_per_race=%.1f usec_per_tick=%.2f"
					% [rate, ticks, mode, msec, msec * 1000.0 / float(ticks)])
	quit(0)


func _race_ticks(recording: RaceInputScript, rate: int) -> int:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	while simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
	return simulation.get_tick()


func _run(recording: RaceInputScript, rate: int, mode: String, ticks: int) -> void:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var start_tick: int = simulation.get_start_tick()
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config, start_tick)
	var inputs: Array[InputFrame] = []
	if mode == "race_step":
		for tick: int in ticks:
			player.write_frame(tick, inputs)
			simulation.step(inputs)
		return
	if mode == "player":
		for tick: int in ticks:
			player.write_frame(tick, inputs)
		return
	if mode == "loop":
		for tick: int in ticks:
			pass
		return
	var course: RaceCourse = race_setup.course
	var params: MovementParams = simulation.get_params()
	var integrator: MovementIntegrator = MovementIntegrator.new(params)
	var hazards: HazardField = HazardField.new(course.build_proxies(), race_setup.config)
	var tracker: RaceProgressTracker = RaceProgressTracker.new(course)
	var anchors: Array[RecoveryAnchor] = []
	for anchor: RecoveryAnchor in course.anchors:
		anchors.append(anchor)
	var report: StepReport = StepReport.new()
	var ground: GroundProfile = GroundProfile.new()
	var ramps: Array[LaunchRamp] = []
	if course.opportunity_set != null:
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			ramps.append(launch.ramp)
	ground.set_ramps(ramps)
	var racer: RacerState = RacerState.new()
	racer.slot = recording.slot
	var lane: int = course.start_lanes[racer.slot]
	racer.motion.reset_to_lane(lane, params.lane_center(lane))
	var racers: Array[RacerState] = [racer]
	for tick: int in ticks:
		player.write_frame(tick, inputs)
		if tick < start_tick:
			continue
		var s0: float = racer.motion.s
		integrator.step_on_course(racer.motion, inputs[racer.slot], 1.0, tick - start_tick,
				hazards, anchors, report, ground)
		if mode == "movement_progress":
			tracker.advance(racer, s0, tick)
			RaceProgressTracker.rank(racers)
