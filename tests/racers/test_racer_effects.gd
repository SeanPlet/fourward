extends "res://tests/harness/suite.gd"
## The FLOW effects of the racer (`RacerEffectsModel`, `RacerEffects`; task 02-flow-hud-feedback;
## TD-053; 01 "HUD and audiovisual feedback", "Powerstep", "Boost and Overdrive"): the sparks, the
## pips and the trails show the tier of the chain read from `PowerstepState`, by shape and by
## colour; no effect ever holds more particles than its cap, over the scripted race of the skilled
## script on the greybox course (with an Overdrive added) and over long irregular frames; and the
## reduced-effects flag removes the trails and the accent and keeps the pips and a few sparks.
## The instance data that the model writes for the drawing (`RacerEffectsModel.write_instances`;
## KI-071) holds, float for float, the transform and colour that the getters of each particle give.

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
## instance, the transform and colour that the getters of each live particle give (the drawing
## before KI-071 handed these to the multimeshes): the same floats, not near ones.
func check_instance_data(model: RacerEffectsModel, tier_colors: Array[Color],
		source_colors: Array[Color], note: String) -> void:
	var stride: int = RacerEffectsModel.STRIDE
	var size: float = model.get_config().spark_size_m
	var sparks: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array(),
			PackedFloat32Array()]
	for index: int in model.get_spark_capacity():
		var fade: float = model.spark_fade(index)
		if fade > 0.0:
			var tier: int = clampi(model.spark_tier(index), 1, RacerEffectsConfig.TIER_COUNT) - 1
			sparks[tier].append_array(instance_row(Transform3D(Basis.from_scale(Vector3.ONE
					* (size * (0.5 + 0.5 * fade))), model.spark_position(index)),
					tier_colors[tier], fade))
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		check_eq(model.get_spark_data(tier + 1).slice(0, model.get_sparks_written(tier + 1)
				* stride), sparks[tier], "%s: sparks of tier %d" % [note, tier + 1])
	var streaks: PackedFloat32Array = PackedFloat32Array()
	for index: int in model.get_trail_capacity():
		var fade: float = model.trail_fade(index)
		if fade > 0.0:
			streaks.append_array(instance_row(model.trail_place(index),
					source_colors[model.trail_source(index)], fade))
	check_eq(model.get_trail_data().slice(0, model.get_trail_written() * stride), streaks,
			"%s: streaks" % note)
	var bands: PackedFloat32Array = PackedFloat32Array()
	for index: int in model.get_accent_capacity():
		var fade: float = model.accent_fade(index)
		if fade > 0.0:
			bands.append_array(instance_row(model.accent_place(index), model.get_accent_color(),
					0.8 * fade))
	check_eq(model.get_accent_data().slice(0, model.get_accent_written() * stride), bands,
			"%s: bands" % note)


## One instance as `MultiMesh.buffer` holds it: the transform, then the colour with an alpha.
static func instance_row(place: Transform3D, color: Color, alpha: float) -> PackedFloat32Array:
	var basis: Basis = place.basis
	return PackedFloat32Array([basis.x.x, basis.y.x, basis.z.x, place.origin.x, basis.x.y,
			basis.y.y, basis.z.y, place.origin.y, basis.x.z, basis.y.z, basis.z.z,
			place.origin.z, color.r, color.g, color.b, clampf(alpha, 0.0, 1.0)])
