extends SceneTree
## Generator of the capture data of the Gold Step (task 02-flow-hud-feedback, CAPTURES.md, C06).
## A Gold Step needs three qualified Powerstep transitions, each within the chain gap of 1.8 s of
## the one before (TD-049); no three dodge rows of the greybox course lie that close, even at the
## speed cap of 18 m/s (32.4 m in 1.8 s; the closest are 20 m and then 80 m apart). So the capture
## of the Gold Step uses the chain course of the Powerstep suites (tests/flow/powerstep_kit.gd:
## four full blockers 16 m apart in the lanes 2, 3, 2, 3, the greybox course without its other
## rows), saved here as data, and a recorded script of a real race on it from its countdown: E
## held from the first racing tick, each blocker dodged `granted_lead` ticks before its last safe
## initiation (between the perfect window and the end of the challenge window, as the suites do),
## E released 0.6 s after the third qualified transition, the fourth blocker dodged without E.
## The script is played again through `InputScriptPlayer` in a new race, and the run fails
## unless that race has the charges 1, 2, 3, a tier-3 cashout and no hit.
##
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/02-flow-hud-feedback/make_chain_capture.gd

const PowerstepKit := preload("res://tests/flow/powerstep_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const COURSE_OUT: String = "res://scenes/capture/flow_capture_chain_course.tres"
const SCRIPT_OUT: String = "res://scenes/capture/flow_capture_chain_script.tres"
const COURSE_ID: StringName = &"flow_capture_chain"
const SCRIPT_ID: StringName = &"flow_capture_chain"
const SEED: int = 20261226
## E goes up this long after the third qualified transition.
const RELEASE_SECONDS: float = 0.6
## The generator records this much race time; the chain is over after about 10 s.
const RECORD_SECONDS: float = 20.0
const SLOT: int = 0


func _initialize() -> void:
	quit(_make())


func _make() -> int:
	var simulation_config: SimulationConfig = load(GameManager.SIMULATION_CONFIG_PATH) as SimulationConfig
	var movement: MovementConfig = load(GameManager.MOVEMENT_CONFIG_PATH) as MovementConfig
	var flow: FlowConfig = load(GameManager.FLOW_CONFIG_PATH) as FlowConfig
	var course: RaceCourse = PowerstepKit.chain_course()
	course.course_id = COURSE_ID
	course.opportunity_set.course_id = COURSE_ID
	var course_problems: PackedStringArray = course.problems()
	if not course_problems.is_empty():
		print("CHAIN_CAPTURE_FAILED course: %s" % "; ".join(course_problems))
		return 1
	var recording: RaceInputScript = RaceInputScript.new()
	recording.script_id = SCRIPT_ID
	recording.description = ("Capture data of task 02-flow-hud-feedback: E held, the four blockers of"
			+ " the chain course dodged 2-3-2-3, E released 0.6 s after the Gold Step"
			+ " (make_chain_capture.gd)")
	recording.course_id = COURSE_ID
	recording.slot = SLOT
	recording.race_seed = SEED
	recording.recorded_speed_mps = movement.base_speed_mps
	var context: AppContext = AppContext.new()
	context.simulation_config = simulation_config
	context.movement_config = movement
	context.course = course
	context.flow_config = flow
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(ScriptedRaceRuns.setup_for(recording, context)) != OK:
		print("CHAIN_CAPTURE_FAILED the race of the chain course cannot be set up")
		return 1
	var rate: int = simulation_config.ticks_per_second
	var start_tick: int = simulation.get_start_tick()
	var params: MovementParams = simulation.get_params()
	var lead: int = PowerstepKit.granted_lead({"config": simulation_config})
	var proxies: Array[CollisionProxy] = []
	for proxy_id: int in PowerstepKit.CHAIN:
		proxies.append(PerfectKit.proxy_of(course, proxy_id))
	var racer: RacerState = RacerState.new()
	var frame: InputFrame = InputFrame.new()
	var inputs: Array[InputFrame] = [frame]
	var next: int = 0
	var qualified: int = 0
	var release: int = -1
	var press_ticks: PackedInt64Array = PackedInt64Array()
	var press_bits: PackedInt32Array = PackedInt32Array()
	var end_tick: int = start_tick + roundi(RECORD_SECONDS * rate)
	while simulation.get_tick() < end_tick:
		var tick: int = simulation.get_tick()
		var pressed: int = 0
		var racing: bool = tick >= start_tick
		if racing:
			simulation.copy_racer_to(SLOT, racer)
			var motion: MotionState = racer.motion
			# A racer that stands (the first racing ticks) has no lead yet: `lead_of` would call
			# every blocker passed.
			while next < proxies.size() and motion.forward_speed > 0.0:
				var ahead: int = PowerstepKit.lead_of(proxies[next], params, motion.s,
						motion.forward_speed)
				if ahead == PowerstepKit.PASSED:
					next += 1
					continue
				if ahead <= lead and not motion.is_changing_lane():
					pressed = (InputFrame.LANE_RIGHT if PowerstepKit.TARGETS[next] > motion.lane_to
							else InputFrame.LANE_LEFT)
					press_ticks.append(tick)
					press_bits.append(pressed)
					next += 1
				break
		var down: bool = racing and (release < 0 or tick < release)
		frame.tick = tick
		# The player of a recorded script presses the held bits in the first tick of a hold.
		frame.pressed = pressed | (InputFrame.POWERSTEP if racing and tick == start_tick else 0)
		frame.held = InputFrame.POWERSTEP if down else 0
		for event: RaceEvent in simulation.step(inputs):
			if event.type == RaceEvents.POWERSTEP_QUALIFIED and event.actor_slot == SLOT:
				qualified += 1
				if qualified == 3:
					release = event.tick + roundi(RELEASE_SECONDS * rate)
	if release < 0:
		print("CHAIN_CAPTURE_FAILED only %d qualified transitions in the recording; presses %s"
				% [qualified, str(press_ticks)])
		for entry: SkillLogEntry in simulation.get_skill_log():
			print("CHAIN_CAPTURE_LOG tick=%d outcome=%s reason=%s opportunity=%d flow=%d" % [
					entry.tick, entry.outcome, entry.reason, entry.opportunity_id,
					entry.flow_change])
		return 1
	for index: int in press_ticks.size():
		recording.times_seconds.append(float(press_ticks[index] - start_tick) / float(rate))
		recording.pressed.append(press_bits[index])
	recording.hold_from_seconds = PackedFloat64Array([0.0])
	recording.hold_until_seconds = PackedFloat64Array([float(release - start_tick) / float(rate)])
	recording.hold_bits = PackedInt32Array([InputFrame.POWERSTEP])
	var script_problems: PackedStringArray = recording.problems()
	if not script_problems.is_empty():
		print("CHAIN_CAPTURE_FAILED script: %s" % "; ".join(script_problems))
		return 1
	var verdict: String = _replay(recording, context, end_tick - start_tick)
	if not verdict.begins_with("ok"):
		print("CHAIN_CAPTURE_FAILED replay: %s" % verdict)
		return 1
	var course_error: Error = ResourceSaver.save(course, COURSE_OUT)
	var script_error: Error = ResourceSaver.save(recording, SCRIPT_OUT)
	if course_error != OK or script_error != OK:
		print("CHAIN_CAPTURE_FAILED save: course %s, script %s" % [error_string(course_error),
				error_string(script_error)])
		return 1
	print("CHAIN_CAPTURE_OK rate=%d start_tick=%d presses=%s press_seconds=%s hold_until=%.4f %s"
			% [rate, start_tick, str(press_ticks), str(recording.times_seconds),
			recording.hold_until_seconds[0], verdict])
	print("CHAIN_CAPTURE_SAVED course=%s script=%s" % [COURSE_OUT, SCRIPT_OUT])
	return 0


## Plays the script through `InputScriptPlayer` in a new race of the same set-up. Returns "ok ..."
## with the ticks of the events, or what is wrong.
func _replay(recording: RaceInputScript, context: AppContext, racing_ticks: int) -> String:
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(ScriptedRaceRuns.setup_for(recording, context)) != OK:
		return "the replay cannot be set up"
	var start_tick: int = simulation.get_start_tick()
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, context.simulation_config,
			start_tick)
	var inputs: Array[InputFrame] = []
	var charges: PackedInt32Array = PackedInt32Array()
	var tags: PackedStringArray = PackedStringArray()
	var qualified_ticks: PackedInt64Array = PackedInt64Array()
	var cashouts: PackedStringArray = PackedStringArray()
	var cashout_tick: int = -1
	var hits: int = 0
	while simulation.get_tick() < start_tick + racing_ticks:
		player.write_frame(simulation.get_tick(), inputs)
		for event: RaceEvent in simulation.step(inputs):
			if event.actor_slot != SLOT:
				continue
			if event.type == RaceEvents.POWERSTEP_QUALIFIED:
				charges.append(int(event.magnitude))
				tags.append(str(event.context_tags))
				qualified_ticks.append(event.tick)
			elif event.type == RaceEvents.POWERSTEP_CASHOUT:
				cashouts.append(str(event.context_tags))
				cashout_tick = event.tick
			elif event.type == RaceEvents.HIT:
				hits += 1
	if charges != PackedInt32Array([1, 2, 3]):
		return "charges %s, tags %s" % [str(charges), str(tags)]
	if cashouts.size() != 1 or not cashouts[0].contains("gold_step"):
		return "cashouts %s" % str(cashouts)
	if hits != 0:
		return "%d hits" % hits
	return ("ok qualified_ticks=%s race_ticks=%s tags=%s cashout_tick=%d cashout=%s hits=0" % [
			str(qualified_ticks), str(_minus(qualified_ticks, start_tick)), str(tags), cashout_tick,
			cashouts[0]])


func _minus(ticks: PackedInt64Array, start_tick: int) -> PackedInt64Array:
	var found: PackedInt64Array = PackedInt64Array()
	for tick: int in ticks:
		found.append(tick - start_tick)
	return found
