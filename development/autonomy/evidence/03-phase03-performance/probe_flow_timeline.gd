extends SceneTree
## Design probe of task 03-phase03-performance (not a measurement, no result of a run): the FLOW
## race of a benchmark race file played at 60 ticks per second, headless, with the FLOW effects of
## every racer drawn by their model at 8 frames per tick (as tests/benchmark/
## record_stress_flow_scripts.gd `check_effects`). Prints once per second the route, s, lane and
## speed of every racer, the draft, grind, boost and Overdrive events, and per effect the first tick
## at which all racers together show what they can show at once, and the frames at that cap inside
## the measured interval of a benchmark run (ticks 300 to 1500).
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/03-phase03-performance/probe_flow_timeline.gd -- [--race=res://...tres]

const FRAMES_PER_TICK: int = 8
const WINDOW_TICKS: Vector2i = Vector2i(300, 1500)
const PARTS: PackedStringArray = [
	"SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1", "PipsTier2", "PipsTier3",
	"PipsUnlit", "Trail", "Accent", "GrindSparks",
]
const EVENTS: Array[StringName] = [
	RaceEvents.DRAFT_STARTED, RaceEvents.DRAFT_ENDED, RaceEvents.GRIND_STARTED,
	RaceEvents.GRIND_ENDED, RaceEvents.TRANSFER_STARTED, RaceEvents.BOOST_STARTED,
	RaceEvents.OVERDRIVE_STARTED, RaceEvents.HIT, RaceEvents.FELL,
]


func _initialize() -> void:
	var path: String = "res://resources/benchmark/stress_flow_race.tres"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--race="):
			path = argument.trim_prefix("--race=")
	var race: BenchStressRace = BenchStressRace.load_from(path)
	var simulation: RaceSimulation = RaceSimulation.new()
	var race_setup: RaceSetup = race.make_setup(0)
	if simulation.setup(race_setup) != OK:
		print("PROBE_ERROR %s" % [simulation.get_setup_problems()])
		quit(1)
		return
	var slots: PackedInt32Array = race.slots()
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in race.scripts:
		players.append(InputScriptPlayer.new(recording, race.simulation, simulation.get_start_tick()))
	var config: RacerEffectsConfig = race.effects_config()
	var models: Array[RacerEffectsModel] = []
	for slot: int in slots:
		var model: RacerEffectsModel = RacerEffectsModel.new()
		model.configure(config, race.race_seed + slot, Color.WHITE)
		models.append(model)
	var caps: PackedInt32Array = PackedInt32Array()
	for part: String in PARTS:
		var made: int = RacerEffectsConfig.PIP_COUNT
		if part.begins_with("Sparks"):
			made = config.spark_cap
		elif part == "Trail":
			made = config.trail_cap
		elif part == "Accent":
			made = config.accent_cap
		elif part == "GrindSparks":
			made = config.grind_spark_cap
		caps.append(slots.size() * BenchStressActors.drawable_per_racer(part, made))
	var first_at_cap: PackedInt32Array = PackedInt32Array()
	var frames_at_cap: PackedInt32Array = PackedInt32Array()
	var window_max: PackedInt32Array = PackedInt32Array()
	for array: PackedInt32Array in [first_at_cap, frames_at_cap, window_max]:
		array.resize(PARTS.size())
	first_at_cap.fill(-1)
	var previous: RaceState = RaceState.new()
	var current: RaceState = RaceState.new()
	simulation.copy_state_to(current)
	var inputs: Array[InputFrame] = []
	var tick_seconds: float = race.simulation.tick_seconds()
	var ended: bool = false
	var lines: PackedStringArray = PackedStringArray()
	while not ended and simulation.get_tick() < simulation.get_start_tick() + simulation.get_limit_ticks():
		inputs.clear()
		for player: InputScriptPlayer in players:
			player.write_frame(simulation.get_tick(), inputs)
		previous.copy_from(current)
		for event: RaceEvent in simulation.step(inputs):
			ended = ended or event.type == RaceEvents.RACE_ENDED
			if EVENTS.has(event.type):
				lines.append("EVENT tick=%d slot=%d %s tags=%s magnitude=%s" % [event.tick,
						event.actor_slot, event.type, event.context_tags, event.magnitude])
		simulation.copy_state_to(current)
		var in_window: bool = previous.tick >= WINDOW_TICKS.x and previous.tick < WINDOW_TICKS.y
		for frame: int in FRAMES_PER_TICK:
			var drawn: float = ((float(previous.tick - previous.start_tick)
					+ float(frame) / float(FRAMES_PER_TICK)) * tick_seconds)
			var sums: PackedInt32Array = PackedInt32Array()
			sums.resize(PARTS.size())
			for index: int in slots.size():
				var now: RacerState = current.racer_of_slot(slots[index])
				models[index].advance(drawn, Transform3D.IDENTITY, now.motion, now.flow)
				_add_drawn(models[index], sums)
			for part: int in PARTS.size():
				if sums[part] >= caps[part] and first_at_cap[part] < 0:
					first_at_cap[part] = previous.tick
				if in_window:
					window_max[part] = maxi(window_max[part], sums[part])
					frames_at_cap[part] += 1 if sums[part] >= caps[part] else 0
		if (current.tick - current.start_tick) % 60 == 0:
			var row: String = "AT tick=%d" % current.tick
			for slot: int in slots:
				var motion: MotionState = current.racer_of_slot(slot).motion
				row += " | %d r%d s=%.1f lane=%d v=%.2f mode=%d flow=%d" % [slot, motion.route_id,
						motion.s, motion.lane_to, motion.forward_speed, motion.mode,
						current.racer_of_slot(slot).flow.meter]
			lines.append(row)
	for line: String in lines:
		print(line)
	for part: int in PARTS.size():
		print("CAP part=%s drawable_all=%d first_tick_at_cap=%d window_max=%d frames_at_cap_in_window=%d"
				% [PARTS[part], caps[part], first_at_cap[part], window_max[part], frames_at_cap[part]])
	print("PROBE_DONE race=%s ticks=%d start_tick=%d" % [path, current.tick, current.start_tick])
	quit(0)


static func _add_drawn(model: RacerEffectsModel, sums: PackedInt32Array) -> void:
	if model.has_live(RacerEffectsModel.EFFECT_SPARKS):
		for index: int in model.get_spark_capacity():
			if model.spark_fade(index) > 0.0:
				sums[clampi(model.spark_tier(index), 1, RacerEffectsConfig.TIER_COUNT) - 1] += 1
	if model.are_pips_shown():
		var lit: int = model.get_lit_pips()
		sums[3 + clampi(lit, 1, RacerEffectsConfig.TIER_COUNT) - 1] += lit
		sums[6] += RacerEffectsConfig.PIP_COUNT - lit
	if model.has_live(RacerEffectsModel.EFFECT_TRAIL):
		for index: int in model.get_trail_capacity():
			sums[7] += 1 if model.trail_fade(index) > 0.0 else 0
	if model.has_live(RacerEffectsModel.EFFECT_ACCENT):
		for index: int in model.get_accent_capacity():
			sums[8] += 1 if model.accent_fade(index) > 0.0 else 0
	if model.has_live(RacerEffectsModel.EFFECT_GRIND_SPARKS):
		for index: int in model.get_grind_capacity():
			sums[9] += 1 if model.grind_fade(index) > 0.0 else 0
