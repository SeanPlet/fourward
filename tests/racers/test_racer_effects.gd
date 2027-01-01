extends "res://tests/harness/suite.gd"
## The FLOW effects of the racer (`RacerEffectsModel`, `RacerEffects`; task 02-flow-hud-feedback;
## TD-053; 01 "HUD and audiovisual feedback", "Powerstep", "Boost and Overdrive"): the sparks, the
## pips and the trails show the tier of the chain read from `PowerstepState`, by shape and by
## colour; no effect ever holds more particles than its cap, over the scripted race of the skilled
## script on the greybox course (with an Overdrive added) and over long irregular frames; and the
## reduced-effects flag removes the trails and the accent and keeps the pips and a few sparks.
## The instance data that the model writes for the drawing (`RacerEffectsModel.write_instances`;
## KI-071) holds, float for float, what each live particle was born with, and the shaders that
## move and fade it get the tunables and the drawn moment; a frame without births or deaths hands
## no instance data over.

const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const SKILLED_SCRIPT_PATH: String = "res://resources/maps/greybox_scripts/skill_skilled.tres"
## The scripted race: 60 s of drawn time from the first tick, at 60 ticks per second, one tick per
## frame. From this race tick on (30 s after the start) the meter is filled through the test entry
## point and BOOST is pressed until an Overdrive runs, so that every trail source is drawn.
const RACE_SECONDS: float = 60.0
const OVERDRIVE_TICK: int = 1800
const FILL_OPPORTUNITIES: PackedInt32Array = [9101, 9102, 9103]
const FILL_FLOW: int = 40
const SEED: int = 20261226
const ACCENT: Color = Color(0.9, 0.2, 0.3)
## Every this many frames of the scripted race the instance data is written and checked.
const DATA_EVERY_FRAMES: int = 300
## Held back from the default run (docs/TESTING_GUIDE.md section 5 rule 5; task
## 03-phase03-performance, KI-066): the scripted race of 60 s, a test of whole-race length. The
## default run still shows its statements in shorter runs: no effect above its cap over long and
## irregular frames with an Overdrive at tier 3, full and reduced
## (test_reduced_effects_remove_trails_and_extra_sparks_and_keep_the_pips); the sparks of each
## tier, the lit pips and the trail sources of the tiers, a boost and an Overdrive, with the
## instance data of the drawing (test_sparks_pips_and_trails_show_the_tier_of_the_powerstep_state).
const LONG_TESTS: PackedStringArray = [
	"test_every_effect_stays_at_or_below_its_cap_over_a_scripted_race_of_60_s",
]
const TIER_COLORS: Array[Color] = [Color(0.1, 0.8, 0.9), Color(0.6, 0.2, 0.9),
		Color(1.0, 0.8, 0.1)]
## By `RacerEffectsModel.TrailSource`: none, tiers 1 to 3, boost, Overdrive.
const SOURCE_COLORS: Array[Color] = [Color(0.4, 0.4, 0.4), Color(0.1, 0.8, 0.9),
		Color(0.6, 0.2, 0.9), Color(1.0, 0.8, 0.1), Color(0.0, 0.9, 1.0), Color(1.0, 0.85, 0.0)]


func test_every_effect_stays_at_or_below_its_cap_over_a_scripted_race_of_60_s() -> void:
	var config: RacerEffectsConfig = RacerEffectsConfig.load_default()
	check_eq(config.problems(), PackedStringArray(), "problems of the effects data")
	var simulation_config: SimulationConfig = Kit.load_simulation(60)
	var race_setup: RaceSetup = Kit.make_setup(60, PackedInt32Array([0]))
	race_setup.flow = FlowKit.config()
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var player: InputScriptPlayer = InputScriptPlayer.new(
			load(SKILLED_SCRIPT_PATH) as RaceInputScript, simulation_config,
			simulation.get_start_tick())
	var model: RacerEffectsModel = RacerEffectsModel.new()
	model.configure(config, SEED, ACCENT)
	var course: RaceCourse = race_setup.course
	var tick_seconds: float = simulation_config.tick_seconds()
	var states: Array[RaceState] = [RaceState.new(), RaceState.new()]
	simulation.copy_state_to(states[1])
	var first_tick: int = states[1].tick
	var start_tick: int = simulation.get_start_tick()
	var frames: int = roundi(RACE_SECONDS / tick_seconds)
	var inputs: Array[InputFrame] = []
	var most: Dictionary[StringName, int] = {}
	var shown: Dictionary[StringName, int] = {}
	var tiers: Dictionary[int, bool] = {}
	var sources: Dictionary[int, bool] = {}
	var lit_most: int = 0
	var overdrive_seen: bool = false
	var over_cap: PackedStringArray = PackedStringArray()
	for frame: int in frames:
		if states[1].phase == RaceState.Phase.ENDED:
			break
		var tick: int = simulation.get_tick()
		if tick == start_tick + OVERDRIVE_TICK:
			for opportunity: int in FILL_OPPORTUNITIES:
				simulation.submit_skill_event(0, FlowKit.hazard(0, opportunity, FILL_FLOW))
		player.write_frame(tick, inputs)
		if tick > start_tick + OVERDRIVE_TICK and not overdrive_seen:
			inputs[0] = InputFrame.create(tick, inputs[0].pressed | InputFrame.BOOST,
					inputs[0].held)
		simulation.step(inputs)
		states.reverse()
		simulation.copy_state_to(states[1])
		# The frame draws at fraction 0: the state of the tick before the newest one.
		var drawn: RacerState = states[0].racer_of_slot(0)
		var now: RacerState = states[1].racer_of_slot(0)
		overdrive_seen = overdrive_seen or now.flow.boost.kind == BoostState.Kind.OVERDRIVE
		model.advance(float(states[0].tick - first_tick) * tick_seconds, place_of(course,
				drawn.motion), now.motion, now.flow)
		for effect: StringName in RacerEffectsModel.EFFECTS:
			var alive: int = model.count_alive(effect)
			most[effect] = maxi(most.get(effect, 0), alive)
			if alive > 0:
				shown[effect] = shown.get(effect, 0) + 1
			if alive > model.cap_of(effect) and over_cap.size() < 8:
				over_cap.append("frame %d: %s %d above its cap %d" % [frame, effect, alive,
						model.cap_of(effect)])
		tiers[model.get_spark_tier()] = true
		sources[model.get_trail_source()] = true
		lit_most = maxi(lit_most, model.get_lit_pips())
		if posmod(frame, DATA_EVERY_FRAMES) == DATA_EVERY_FRAMES - 1:
			model.write_instances(TIER_COLORS, SOURCE_COLORS)
			check_instance_data(model, TIER_COLORS, SOURCE_COLORS, "frame %d" % frame)
	var seconds: float = float(states[1].tick - first_tick) * tick_seconds
	check_eq(over_cap, PackedStringArray(), "frames with an effect above its cap")
	check(seconds >= RACE_SECONDS - 0.5 or states[1].phase == RaceState.Phase.ENDED,
			"the race ran %.2f s" % seconds)
	for effect: StringName in RacerEffectsModel.EFFECTS:
		check(shown.get(effect, 0) > 0, "%s was drawn in %d frames" % [effect,
				shown.get(effect, 0)])
		check(most.get(effect, 0) <= model.cap_of(effect), "%s at most %d of its cap %d"
				% [effect, most.get(effect, 0), model.cap_of(effect)])
	check(tiers.has(1) and tiers.has(2), "the sparks showed the tiers 1 and 2: %s" % str(
			tiers.keys()))
	for source: int in [RacerEffectsModel.TrailSource.BOOST,
			RacerEffectsModel.TrailSource.OVERDRIVE]:
		check(sources.has(source), "the trail showed the source %d: %s" % [source,
				str(sources.keys())])
	check(overdrive_seen, "an Overdrive ran")
	check(lit_most >= 2, "pips lit at most: %d" % lit_most)
	print("RACER_EFFECTS_CAPS seconds=%.2f frames=%d most=%s caps=%s frames_shown=%s tiers=%s"
			% [seconds, states[1].tick - first_tick, str(most), str({
			&"sparks": config.spark_cap, &"pips": RacerEffectsConfig.PIP_COUNT,
			&"trail": config.trail_cap, &"accent": config.accent_cap}), str(shown),
			str(tiers.keys())])


func test_sparks_pips_and_trails_show_the_tier_of_the_powerstep_state() -> void:
	var config: RacerEffectsConfig = RacerEffectsConfig.load_default()
	var effects: RacerEffects = RacerEffects.new()
	scene_tree().root.add_child(effects)
	effects.configure(config, SEED, ACCENT)
	var meshes: Array[String] = []
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		var node_name: String = RacerEffects.SPARK_NAMES[tier]
		check_eq(effects.get_instance_cap(node_name), config.spark_cap, "%s cap" % node_name)
		meshes.append((effects.get_node(node_name) as MultiMeshInstance3D).multimesh.mesh
				.get_class())
		check_eq(effects.tier_color(tier + 1), UiTheme.color(config.tier_colors[tier]),
				"colour of tier %d" % (tier + 1))
	check_eq(meshes, ["BoxMesh", "PrismMesh", "SphereMesh"], "one shape per tier")
	check_eq([config.tier_colors[0], config.tier_colors[1], config.tier_colors[2]],
			[&"cyan", &"purple", &"yellow"], "Powerstep blue, Hyperstep purple, Gold Step gold")
	var motion: MotionState = MotionState.new()
	motion.forward_speed = 12.0
	motion.lane_from = 1
	motion.lane_to = 2
	motion.lane_change_ticks_done = 3
	var time: float = 0.0
	for charge: int in [1, 2, 3]:
		for skid: bool in [true, false]:
			var flow: FlowComponent = FlowComponent.new()
			flow.powerstep.chain_count = charge
			flow.powerstep.charge = charge
			flow.powerstep.skid_ticks_left = 5 if skid else 0
			effects.reset()
			for frame: int in 30:
				time += 1.0 / 60.0
				effects.show_frame(time, Transform3D.IDENTITY, motion, flow)
			var note: String = "charge %d, %s" % [charge, "skid" if skid else "no skid"]
			var model: RacerEffectsModel = effects.get_model()
			check_drawn_data(effects, note)
			check_eq(model.get_spark_tier(), charge, "%s: spark tier" % note)
			for tier: int in RacerEffectsConfig.TIER_COUNT:
				var drawn: int = effects.get_drawn_count(RacerEffects.SPARK_NAMES[tier])
				check(drawn > 0 if tier == charge - 1 else drawn == 0, "%s: %d sparks of tier %d"
						% [note, drawn, tier + 1])
				check_eq(effects.get_drawn_count(RacerEffects.PIP_NAMES[tier]),
						charge if tier == charge - 1 else 0, "%s: lit pips of tier %d" % [note,
						tier + 1])
			check_eq(effects.get_drawn_count("PipsUnlit"), 3 - charge, "%s: unlit pips" % note)
			check_eq(model.get_trail_source(), RacerEffectsModel.tier_source(charge) if skid
					else RacerEffectsModel.TrailSource.NONE, "%s: trail source" % note)
	# A skid before the first qualified transition shows tier 1; no chain and no skid shows nothing.
	var bare: FlowComponent = FlowComponent.new()
	bare.powerstep.skid_ticks_left = 3
	effects.reset()
	effects.show_frame(time + 0.1, Transform3D.IDENTITY, motion, bare)
	check_eq([effects.get_model().get_spark_tier(), effects.get_model().get_lit_pips(),
			effects.get_drawn_count("PipsUnlit")], [1, 0, 3], "a skid without charge")
	bare.powerstep.skid_ticks_left = 0
	effects.reset()
	effects.show_frame(time + 0.2, Transform3D.IDENTITY, motion, bare)
	var idle: RacerEffectsModel = effects.get_model()
	check_eq([idle.get_spark_tier(), idle.are_pips_shown(), idle.get_trail_source()],
			[0, false, RacerEffectsModel.TrailSource.NONE], "no chain and no skid")
	# The trail: a mini-turbo of its tier, a boost in cyan, an Overdrive in gold with the accent.
	var turbo: FlowComponent = FlowComponent.new()
	turbo.powerstep.turbo_tier = 2
	turbo.powerstep.turbo_ticks_left = 30
	check_eq(RacerEffectsModel.trail_source_of(turbo), RacerEffectsModel.TrailSource.TIER_2,
			"mini-turbo of tier 2")
	turbo.boost.kind = BoostState.Kind.BOOST
	check_eq(RacerEffectsModel.trail_source_of(turbo), RacerEffectsModel.TrailSource.BOOST,
			"a boost beside it")
	check_eq(effects.source_color(RacerEffectsModel.TrailSource.BOOST),
			UiTheme.color(config.boost_color), "boost colour")
	turbo.boost.kind = BoostState.Kind.OVERDRIVE
	effects.reset()
	for frame: int in 30:
		time += 1.0 / 60.0
		effects.show_frame(time, Transform3D.IDENTITY, motion, turbo)
	check_eq(effects.get_model().get_trail_source(), RacerEffectsModel.TrailSource.OVERDRIVE,
			"an Overdrive")
	check_eq(effects.source_color(RacerEffectsModel.TrailSource.OVERDRIVE),
			UiTheme.color(&"yellow"), "Overdrive gold")
	check(effects.get_drawn_count("Trail") > 0 and effects.get_drawn_count("Accent") > 0,
			"an Overdrive draws its streaks (%d) and its accent band (%d)" % [
			effects.get_drawn_count("Trail"), effects.get_drawn_count("Accent")])
	check_drawn_data(effects, "an Overdrive")
	check_eq([effects.get_drawn_count("Trail"), effects.get_drawn_count("Accent")], [
			effects.get_model().get_trail_written(), effects.get_model().get_accent_written()],
			"the drawn streaks and bands are the instances written")
	check_eq(effects.get_model().get_accent_color(), ACCENT, "the accent is the athlete colour")
	effects.free()


func test_reduced_effects_remove_trails_and_extra_sparks_and_keep_the_pips() -> void:
	var config: RacerEffectsConfig = RacerEffectsConfig.load_default()
	var motion: MotionState = MotionState.new()
	motion.forward_speed = 18.0
	var flow: FlowComponent = FlowComponent.new()
	flow.powerstep.chain_count = 3
	flow.powerstep.charge = 3
	flow.powerstep.skid_ticks_left = 10
	flow.boost.kind = BoostState.Kind.OVERDRIVE
	flow.boost.ticks_left = 100
	var counts: Dictionary[bool, Dictionary] = {}
	for reduced: bool in [false, true]:
		var model: RacerEffectsModel = RacerEffectsModel.new()
		model.configure(config, SEED, ACCENT)
		model.reduced_effects = reduced
		# Long and irregular frames: no frame makes more than the cap.
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = SEED
		var time: float = 0.0
		var most: Dictionary[StringName, int] = {}
		for frame: int in 240:
			time += generator.randf_range(1.0 / 240.0, 0.25)
			model.advance(time, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -12.0 * time)),
					motion, flow)
			for effect: StringName in RacerEffectsModel.EFFECTS:
				most[effect] = maxi(most.get(effect, 0), model.count_alive(effect))
		counts[reduced] = most
		var note: String = "reduced" if reduced else "full"
		for effect: StringName in RacerEffectsModel.EFFECTS:
			check(most[effect] <= model.cap_of(effect), "%s: %s at most %d of %d" % [note, effect,
					most[effect], model.cap_of(effect)])
	check(counts[false][&"trail"] > 0 and counts[false][&"accent"] > 0
			and counts[false][&"sparks"] > config.reduced_spark_cap,
			"without the flag: %s" % str(counts[false]))
	check_eq([counts[true][&"trail"], counts[true][&"accent"]], [0, 0],
			"reduced effects: no trail and no accent")
	check(counts[true][&"sparks"] > 0 and counts[true][&"sparks"] <= config.reduced_spark_cap,
			"reduced effects: %d sparks, at most %d" % [counts[true][&"sparks"],
			config.reduced_spark_cap])
	check_eq(counts[true][&"pips"], RacerEffectsConfig.PIP_COUNT, "reduced effects keep the pips")


## The place of the racer as `RacerStandIn.show_motion` draws it at one motion state.
static func place_of(course: RaceCourse, motion: MotionState) -> Transform3D:
	var frame: Transform3D = course.centerline_transform(motion.route_id, motion.s)
	return Transform3D(frame.basis, course.to_world(motion.route_id, motion.s, motion.lateral,
			motion.height))


## The sparks, streaks and bands are drawn by shaders that move and fade what each instance holds
## (KI-071): the materials get the tunables and the race time of the drawn moment, the place that
## an instance holds and the arithmetic of the spark shader give the place of `spark_position`,
## the bounds of the sparks reach as far as a spark flies, and a frame in which no particle is
## born or dies hands no instance data over.
func test_the_shaders_get_the_drawn_moment_and_frames_without_births_or_deaths_hand_nothing_over(
		) -> void:
	var config: RacerEffectsConfig = RacerEffectsConfig.load_default()
	var effects: RacerEffects = RacerEffects.new()
	scene_tree().root.add_child(effects)
	effects.configure(config, SEED, ACCENT)
	var model: RacerEffectsModel = effects.get_model()
	var reach: float = (config.spark_speed_mps * config.spark_seconds
			+ 0.5 * config.spark_gravity_mps2 * config.spark_seconds * config.spark_seconds)
	var spark_material: ShaderMaterial = null
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		var holder: MultiMeshInstance3D = effects.get_node(RacerEffects.SPARK_NAMES[tier])
		spark_material = holder.material_override as ShaderMaterial
		check(spark_material != null and spark_material.shader == RacerEffects.SPARK_SHADER,
				"%s draws with the spark shader" % holder.name)
		check(holder.multimesh.use_custom_data, "%s holds custom data" % holder.name)
		check(holder.extra_cull_margin >= reach, "%s: bounds grow by %.3f m (the reach %.3f m)"
				% [holder.name, holder.extra_cull_margin, reach])
		var pips: MultiMeshInstance3D = effects.get_node(RacerEffects.PIP_NAMES[tier])
		check(pips.material_override is StandardMaterial3D and not pips.multimesh.use_custom_data,
				"%s keeps its standard material" % pips.name)
	check_eq([spark_material.get_shader_parameter(&"life"),
			spark_material.get_shader_parameter(&"gravity"),
			spark_material.get_shader_parameter(&"reference_age")], [config.spark_seconds,
			config.spark_gravity_mps2, 0.5 * config.spark_seconds], "spark tunables")
	var fade_material: ShaderMaterial = null
	for node_name: String in ["Trail", "Accent"]:
		var holder: MultiMeshInstance3D = effects.get_node(node_name)
		fade_material = holder.material_override as ShaderMaterial
		check(fade_material != null and fade_material.shader == RacerEffects.FADE_SHADER
				and holder.multimesh.use_custom_data, "%s draws with the fade shader" % node_name)
	check_eq(fade_material.get_shader_parameter(&"life"), config.trail_seconds, "trail life")
	var motion: MotionState = MotionState.new()
	motion.forward_speed = 18.0
	var flow: FlowComponent = FlowComponent.new()
	flow.powerstep.chain_count = 3
	flow.powerstep.charge = 3
	flow.powerstep.skid_ticks_left = 10
	flow.boost.kind = BoostState.Kind.OVERDRIVE
	var time: float = 0.0
	for frame: int in 90:
		time += 1.0 / 240.0
		effects.show_frame(time, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -18.0 * time)),
				motion, flow)
	check_eq([spark_material.get_shader_parameter(&"now"),
			fade_material.get_shader_parameter(&"now")], [time, time], "the drawn moment")
	check(effects.get_drawn_count("SparksTier3") > 0 and effects.get_drawn_count("Trail") > 0
			and effects.get_drawn_count("Accent") > 0, "sparks, streaks and bands are drawn")
	check_drawn_data(effects, "the Overdrive of 90 frames")
	var gravity: float = config.spark_gravity_mps2
	var reference_age: float = model.get_spark_reference_age()
	var worst: float = 0.0
	for index: int in model.get_spark_capacity():
		if model.spark_fade(index) > 0.0:
			var age: float = maxf(time - model.spark_birth(index), 0.0)
			var drawn: Vector3 = (model.spark_reference(index) + model.spark_velocity(index)
					* (age - reference_age) + Vector3.DOWN * (0.5 * gravity
					* (age * age - reference_age * reference_age)))
			worst = maxf(worst, drawn.distance_to(model.spark_position(index)))
	check(worst < 0.000001, "the spark shader places each spark at spark_position: %.9f m off"
			% worst)
	# The same moment again, then a moment before the next birth and the next death.
	var versions: Array = _versions(model)
	var counts: Array = _drawn_counts(effects)
	effects.show_frame(time, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -18.0 * time)),
			motion, flow)
	check_eq([_versions(model), _drawn_counts(effects)], [versions, counts],
			"the same moment hands nothing over")
	var quiet: float = time + 0.5 * (_next_change(model, config, time) - time)
	effects.show_frame(quiet, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -18.0 * quiet)),
			motion, flow)
	check_eq([_versions(model), _drawn_counts(effects)], [versions, counts],
			"a frame without births or deaths hands nothing over")
	check_eq(spark_material.get_shader_parameter(&"now"), quiet, "the drawn moment moves on")
	var later: float = quiet + 0.05
	effects.show_frame(later, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -18.0 * later)),
			motion, flow)
	check(_versions(model) != versions, "births hand the instance data over: %s, then %s"
			% [str(versions), str(_versions(model))])
	check_drawn_data(effects, "after the births")
	effects.free()


## KI-071: when a ring was full at its last write, a write after births visits the born particles
## alone; its instance data is the data of the pass over the whole pool (that of a model that
## writes once, at the end) and that of each live particle, also while the tiers, the sources and
## the bands change.
func test_full_rings_write_the_born_particles_alone_with_the_data_of_the_whole_pass() -> void:
	# The clocks of the benchmark effects (resources/benchmark/stress_racer_effects.tres): every
	# ring is full while the Overdrive runs.
	var config: RacerEffectsConfig = (RacerEffectsConfig.load_default().duplicate()
			as RacerEffectsConfig)
	config.spark_rate_hz = 100.0
	config.spark_idle_rate_hz = 100.0
	config.trail_interval_seconds = 0.016
	check_eq(config.problems(), PackedStringArray(), "problems of the effects data")
	var effects: RacerEffects = RacerEffects.new()
	scene_tree().root.add_child(effects)
	effects.configure(config, SEED, ACCENT)
	var model: RacerEffectsModel = effects.get_model()
	var whole: RacerEffectsModel = RacerEffectsModel.new()
	whole.configure(config, SEED, ACCENT)
	var motion: MotionState = MotionState.new()
	motion.forward_speed = 18.0
	var flow: FlowComponent = FlowComponent.new()
	flow.powerstep.chain_count = 3
	flow.powerstep.charge = 3
	flow.powerstep.skid_ticks_left = 10
	flow.boost.kind = BoostState.Kind.OVERDRIVE
	var time: float = 0.0
	var born_writes: int = 0
	for frame: int in 240:
		if frame == 160:
			# The Overdrive ends and the chain falls to tier 2: the sparks of two tiers, the
			# streaks of two sources, and the bands die.
			flow.boost.kind = BoostState.Kind.NONE
			flow.powerstep.charge = 2
		time += 1.0 / 240.0
		var place: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -18.0 * time))
		effects.show_frame(time, place, motion, flow)
		whole.advance(time, place, motion, flow)
		if frame == 159:
			born_writes = model.get_born_writes()
			check_eq([effects.get_drawn_count("SparksTier3"), effects.get_drawn_count("Trail"),
					effects.get_drawn_count("Accent")], [config.spark_cap, config.trail_cap,
					config.accent_cap], "the rings are full in the Overdrive")
		if posmod(frame, 16) == 15:
			check_drawn_data(effects, "frame %d" % frame)
	check(born_writes > 40, "writes of the born particles alone in the Overdrive: %d"
			% born_writes)
	check(model.get_born_writes() > born_writes, "and after the change: %d"
			% model.get_born_writes())
	var tier_colors: Array[Color] = []
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		tier_colors.append(effects.tier_color(tier + 1))
	var source_colors: Array[Color] = []
	for source: int in RacerEffectsModel.TrailSource.size():
		source_colors.append(effects.source_color(source as RacerEffectsModel.TrailSource))
	whole.write_instances(tier_colors, source_colors)
	check_eq(whole.get_born_writes(), 0, "the model that writes once passes over the pools")
	var stride: int = RacerEffectsModel.STRIDE
	for tier: int in range(1, RacerEffectsConfig.TIER_COUNT + 1):
		check_eq([model.get_sparks_written(tier), model.get_spark_data(tier).slice(0,
				model.get_sparks_written(tier) * stride)], [whole.get_sparks_written(tier),
				whole.get_spark_data(tier).slice(0, whole.get_sparks_written(tier) * stride)],
				"sparks of tier %d as the whole pass" % tier)
	check_eq([model.get_trail_written(), model.get_trail_data().slice(0,
			model.get_trail_written() * stride)], [whole.get_trail_written(),
			whole.get_trail_data().slice(0, whole.get_trail_written() * stride)],
			"streaks as the whole pass")
	check_eq([model.get_accent_written(), model.get_accent_data().slice(0,
			model.get_accent_written() * stride)], [whole.get_accent_written(),
			whole.get_accent_data().slice(0, whole.get_accent_written() * stride)],
			"bands as the whole pass")
	print("RACER_EFFECTS_BORN_WRITES overdrive=%d total=%d" % [born_writes,
			model.get_born_writes()])
	effects.free()


## KI-071 (task 03-traversal-feedback): the layout `MERGED` draws the instances of the layout
## `PER_SHAPE` with three multimeshes. Over the same frames (a skid of each tier, a boost, an
## Overdrive, a chain without a skid on a rail, then no chain) every part of
## `RacerEffects.PART_NAMES` counts the same drawn instances in both layouts; "Sparks" holds the
## sparks of the tiers 1 to 3 in turn, each with the shape of its tier in the alpha of its colour,
## then the grind sparks of the rail with the star shape, and "Streaks" the streaks and then the
## bands of an Overdrive, float for float the data of the parts; the instances made are the sums of
## the caps of the parts, and the grind sparks stay at or below their cap.
func test_the_merged_layout_draws_the_instances_of_the_nine_multimeshes_with_three() -> void:
	var config: RacerEffectsConfig = RacerEffectsConfig.load_default()
	var per_shape: RacerEffects = _effects_of(RacerEffects.Layout.PER_SHAPE, config)
	var merged: RacerEffects = _effects_of(RacerEffects.Layout.MERGED, config)
	var names: PackedStringArray = PackedStringArray()
	for holder: MultiMeshInstance3D in merged.get_multimesh_nodes():
		names.append(holder.name)
	check_eq(names, RacerEffects.MERGED_NAMES, "three multimeshes for the effects of one racer")
	check_eq(per_shape.get_multimesh_nodes().size(), RacerEffects.PART_NAMES.size(),
			"nine multimeshes in the layout PER_SHAPE")
	check_eq([merged.get_instance_cap("Sparks"), merged.get_instance_cap("Pips"),
			merged.get_instance_cap("Streaks")], [config.spark_cap + config.grind_spark_cap,
			RacerEffectsConfig.PIP_COUNT, config.trail_cap + config.accent_cap],
			"the instances made are the sums of the caps")
	check_eq(per_shape.get_drawn_count(RacerEffects.GRIND_PART), -1,
			"the layout PER_SHAPE draws no grind spark")
	var motion: MotionState = MotionState.new()
	motion.forward_speed = 18.0
	motion.lane_from = 1
	motion.lane_to = 2
	motion.lane_change_ticks_done = 3
	var flow: FlowComponent = FlowComponent.new()
	var charges: PackedInt32Array = PackedInt32Array([1, 2, 3, 3, 0])
	var mismatches: PackedStringArray = PackedStringArray()
	var most: Dictionary[String, int] = {}
	var time: float = 0.0
	for frame: int in 320:
		var phase: int = floori(float(frame) / 64.0)
		flow.powerstep.chain_count = charges[phase]
		flow.powerstep.charge = charges[phase]
		flow.powerstep.skid_ticks_left = 10 if phase < 3 else 0
		flow.boost.kind = BoostState.Kind.NONE
		if phase == 1:
			flow.boost.kind = BoostState.Kind.BOOST
		elif phase == 2:
			flow.boost.kind = BoostState.Kind.OVERDRIVE
		motion.mode = MotionState.Mode.GRINDING if phase == 3 else MotionState.Mode.GROUNDED
		time += 1.0 / 120.0
		var place: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -18.0 * time))
		per_shape.show_frame(time, place, motion, flow)
		merged.show_frame(time, place, motion, flow)
		for part: String in RacerEffects.PART_NAMES:
			var drawn: int = per_shape.get_drawn_count(part)
			most[part] = maxi(most.get(part, 0), drawn)
			if merged.get_drawn_count(part) != drawn and mismatches.size() < 8:
				mismatches.append("frame %d: %s %d in MERGED, %d in PER_SHAPE" % [frame, part,
						merged.get_drawn_count(part), drawn])
		var grind: int = merged.get_drawn_count(RacerEffects.GRIND_PART)
		most[RacerEffects.GRIND_PART] = maxi(most.get(RacerEffects.GRIND_PART, 0), grind)
		if (grind > config.grind_spark_cap or (phase < 3 and grind != 0)) and mismatches.size() < 8:
			mismatches.append("frame %d: %d grind sparks in phase %d" % [frame, grind, phase])
		if posmod(frame, 16) == 15:
			_check_merged_data(per_shape, merged, "frame %d" % frame)
	check_eq(mismatches, PackedStringArray(), "frames whose drawn instances differ by part")
	for part: String in RacerEffects.PART_NAMES:
		check(most.get(part, 0) > 0, "%s was drawn (at most %d)" % [part, most.get(part, 0)])
	check(most.get(RacerEffects.GRIND_PART, 0) > 0, "grind sparks were drawn (at most %d of %d)"
			% [most.get(RacerEffects.GRIND_PART, 0), config.grind_spark_cap])
	check_eq([merged.get_drawn_count("Sparks"), merged.get_drawn_count("Pips"),
			merged.get_drawn_count("Streaks")], [0, 0, 0], "nothing is drawn after the chain")
	print("RACER_EFFECTS_MERGED frames=320 most=%s" % str(most))
	per_shape.free()
	merged.free()


func _effects_of(layout: RacerEffects.Layout, config: RacerEffectsConfig) -> RacerEffects:
	var effects: RacerEffects = RacerEffects.new()
	effects.layout = layout
	scene_tree().root.add_child(effects)
	effects.configure(config, SEED, ACCENT)
	return effects


## The instance data of "Sparks" and "Streaks" of `merged` is the data of the parts of `per_shape`
## (a model each, fed the same frames): the sparks of the tiers 1 to 3 in turn, the alpha of each
## the index of its tier times `RacerEffects.SHAPE_ALPHA_STEP`, then the grind sparks (written here
## for the model of `per_shape`, which draws none) with the alpha of `RacerEffects.GRIND_SHAPE`,
## then the streaks and the bands.
func _check_merged_data(per_shape: RacerEffects, merged: RacerEffects, note: String) -> void:
	var stride: int = RacerEffectsModel.STRIDE
	var model: RacerEffectsModel = per_shape.get_model()
	var sparks: PackedFloat32Array = PackedFloat32Array()
	for tier: int in range(1, RacerEffectsConfig.TIER_COUNT + 1):
		var written: int = model.get_sparks_written(tier)
		var part: PackedFloat32Array = model.get_spark_data(tier).slice(0, written * stride)
		for index: int in written:
			part[index * stride + 15] = RacerEffects.SHAPE_ALPHA_STEP * float(tier - 1)
		sparks.append_array(part)
	model.write_grind_instances(UiTheme.color(model.get_config().grind_spark_color))
	var grind: PackedFloat32Array = model.get_grind_data().slice(0, model.get_grind_written()
			* stride)
	for index: int in model.get_grind_written():
		grind[index * stride + 15] = RacerEffects.SHAPE_ALPHA_STEP * float(RacerEffects.GRIND_SHAPE)
	sparks.append_array(grind)
	check_eq(merged.get_merged_buffer("Sparks").slice(0, merged.get_drawn_count("Sparks")
			* stride), sparks, "%s: the sparks of every tier in one buffer" % note)
	var streaks: PackedFloat32Array = model.get_trail_data().slice(0,
			model.get_trail_written() * stride)
	streaks.append_array(model.get_accent_data().slice(0, model.get_accent_written() * stride))
	check_eq(merged.get_merged_buffer("Streaks").slice(0, merged.get_drawn_count("Streaks")
			* stride), streaks, "%s: the streaks, then the bands, in one buffer" % note)


## The versions of the instance data: the sparks of the tiers 1 to 3, the streaks, the bands.
static func _versions(model: RacerEffectsModel) -> Array:
	return [model.get_spark_version(1), model.get_spark_version(2), model.get_spark_version(3),
			model.get_trail_version(), model.get_accent_version()]


static func _drawn_counts(effects: RacerEffects) -> Array:
	var counts: Array = []
	for node_name: String in ["SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1",
			"PipsTier2", "PipsTier3", "PipsUnlit", "Trail", "Accent"]:
		counts.append(effects.get_drawn_count(node_name))
	return counts


## The first moment after `now` at which a spark or a trail segment is born or a live particle dies.
static func _next_change(model: RacerEffectsModel, config: RacerEffectsConfig, now: float
		) -> float:
	var next: float = minf((floorf(now * config.spark_rate_hz) + 1.0) / config.spark_rate_hz,
			(floorf(now / config.trail_interval_seconds) + 1.0) * config.trail_interval_seconds)
	for index: int in model.get_spark_capacity():
		if model.spark_fade(index) > 0.0:
			next = minf(next, model.spark_birth(index) + config.spark_seconds)
	for index: int in model.get_trail_capacity():
		if model.trail_fade(index) > 0.0:
			next = minf(next, model.trail_birth(index) + config.trail_seconds)
	for index: int in model.get_accent_capacity():
		if model.accent_fade(index) > 0.0:
			next = minf(next, model.accent_birth(index) + config.trail_seconds)
	return next


## `check_instance_data` with the colours of a drawn `RacerEffects`, which wrote its model's
## instance data in its last frame.
func check_drawn_data(effects: RacerEffects, note: String) -> void:
	var tier_colors: Array[Color] = []
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		tier_colors.append(effects.tier_color(tier + 1))
	var source_colors: Array[Color] = []
	for source: int in RacerEffectsModel.TrailSource.size():
		source_colors.append(effects.source_color(source as RacerEffectsModel.TrailSource))
	check_instance_data(effects.get_model(), tier_colors, source_colors, note)


## The instance data that `RacerEffectsModel.write_instances` wrote last equals, instance by
## instance in the order of each pool, what each live particle holds (KI-071: the shaders move
## and fade it): a spark its place at the reference age (`spark_reference`) at the scale
## `spark_size_m`, the colour of its tier with alpha 1, its velocity and birth; a streak its place,
## the colour of its source with alpha 1 and its birth; a band its place, the athlete colour with
## alpha 0.8 and its birth. The same floats, not near ones.
func check_instance_data(model: RacerEffectsModel, tier_colors: Array[Color],
		source_colors: Array[Color], note: String) -> void:
	var stride: int = RacerEffectsModel.STRIDE
	var size: float = model.get_config().spark_size_m
	var sparks: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array(),
			PackedFloat32Array()]
	for index: int in model.get_spark_capacity():
		if model.spark_fade(index) > 0.0:
			var tier: int = clampi(model.spark_tier(index), 1, RacerEffectsConfig.TIER_COUNT) - 1
			var velocity: Vector3 = model.spark_velocity(index)
			sparks[tier].append_array(instance_row(Transform3D(Basis.from_scale(Vector3.ONE
					* size), model.spark_reference(index)), tier_colors[tier], 1.0,
					PackedFloat32Array([velocity.x, velocity.y, velocity.z,
					model.spark_birth(index)])))
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		check_eq(model.get_spark_data(tier + 1).slice(0, model.get_sparks_written(tier + 1)
				* stride), sparks[tier], "%s: sparks of tier %d" % [note, tier + 1])
	var streaks: PackedFloat32Array = PackedFloat32Array()
	for index: int in model.get_trail_capacity():
		if model.trail_fade(index) > 0.0:
			streaks.append_array(instance_row(model.trail_place(index),
					source_colors[model.trail_source(index)], 1.0,
					PackedFloat32Array([0.0, 0.0, 0.0, model.trail_birth(index)])))
	check_eq(model.get_trail_data().slice(0, model.get_trail_written() * stride), streaks,
			"%s: streaks" % note)
	var bands: PackedFloat32Array = PackedFloat32Array()
	for index: int in model.get_accent_capacity():
		if model.accent_fade(index) > 0.0:
			bands.append_array(instance_row(model.accent_place(index), model.get_accent_color(),
					0.8, PackedFloat32Array([0.0, 0.0, 0.0, model.accent_birth(index)])))
	check_eq(model.get_accent_data().slice(0, model.get_accent_written() * stride), bands,
			"%s: bands" % note)


## One instance as `MultiMesh.buffer` holds it: the transform, the colour with an alpha, then the
## custom data.
static func instance_row(place: Transform3D, color: Color, alpha: float,
		custom: PackedFloat32Array) -> PackedFloat32Array:
	var basis: Basis = place.basis
	var row: PackedFloat32Array = PackedFloat32Array([basis.x.x, basis.y.x, basis.z.x,
			place.origin.x, basis.x.y, basis.y.y, basis.z.y, place.origin.y, basis.x.z, basis.y.z,
			basis.z.z, place.origin.z, color.r, color.g, color.b, alpha])
	row.append_array(custom)
	return row
