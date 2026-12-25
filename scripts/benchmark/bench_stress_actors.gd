class_name BenchStressActors
extends Node3D
## Everything of the stress corridor that moves (docs/BENCHMARKING.md section 16): the race of
## four racers on the real `RaceSimulation`, stepped by a `SimulationDriver` and driven by the
## recorded scripts of `BenchStressRace` (no AI); the rigged racer visuals; the follow camera on
## the local racer; the HUD shell bound to the race; the moving hazard of the course, drawn at
## the race tick (`CourseVisuals.set_race_tick`); and the capped effects. A race that ends
## starts again in place, so any duration is valid; the restarts are counted.
##
## With the simulation switched off, a kinematic stand-in takes its place: every racer runs in
## its start lane at the speed of the race (18 m/s) from the end of the countdown, on the same
## tick clock, and the race starts again when the stand-ins reach the finish. Nothing steps.

const LOCAL_LABEL: String = "local"
## Tolerance of the moving hazard: its visual and its proxy agree within this many metres.
const HAZARD_TOLERANCE_M: float = 0.001

var camera: FollowCamera = null
var racers: Array[RacerVisual] = []
var hud: RaceHud = null
var driver: SimulationDriver = null
var emitters: Array[GPUParticles3D] = []

var _race: BenchStressRace = null
var _slots: PackedInt32Array = PackedInt32Array()
var _course: RaceCourse = null
var _config: SimulationConfig = null
var _simulation_on: bool = true
var _train: CourseVisuals = null
var _track: CorridorTrack = null
var _bus: RaceEventBus = RaceEventBus.new()
var _simulation: RaceSimulation = null
var _setup: RaceSetup = null
var _players: Array[InputScriptPlayer] = []
var _seconds: float = 0.0
var _global_ticks: int = 0
var _races: int = 0
var _hits: int = 0
var _falls: int = 0
var _hash_target: int = -1
var _hash_text: String = ""
var _hash_race_tick: int = -1
var _ticks_after_interval: int = 0
var _token_glow: GPUParticles3D = null
var _streaks: GPUParticles3D = null
## The kinematic stand-in: two states, the length of its race in ticks, its start tick.
var _stand_in_previous: RaceState = RaceState.new()
var _stand_in_current: RaceState = RaceState.new()
var _stand_in_race_ticks: int = 1
## The interpolation fraction of the last drawn moment (the stand-in draws with its own).
var _shown_fraction: float = 1.0
var _fx_record: Dictionary = {}
## One node per racer slot that is drawn where the racer is (as `RacerStandIn.show_motion`
## places a racer); the boot trail and the sparks of that racer hang on it, so the effects layer
## is the same with the racers layer on or off.
var _fx_anchors: Array[Node3D] = []


## Builds the actors of the race. `train` is the visual of the moving proxies (or null when the
## train layer is off); `track` holds the tokens (the track layer, or the tokens planned without
## it when only the effects need them; null when neither is built).
func build(race: BenchStressRace, preset: BenchPreset, layers: PackedStringArray,
		simulation_on: bool, hud_on: bool, train: CourseVisuals, track: CorridorTrack,
		camera_far: float) -> void:
	_race = race
	_course = race.course
	_config = race.simulation
	_slots = race.slots()
	_simulation_on = simulation_on
	_train = train
	_track = track
	camera = FollowCamera.new()
	camera.name = "camera"
	camera.configure(load(FollowCamera.CONFIG_PATH) as FollowCameraConfig, _course)
	camera.far = camera_far
	add_child(camera)
	camera.current = true
	driver = SimulationDriver.new()
	driver.name = "driver"
	driver.auto_advance = false
	add_child(driver)
	driver.tick_completed.connect(_on_tick_completed)
	if layers.has("racers"):
		for slot: int in _slots:
			var visual: RacerVisual = RacerVisual.new()
			visual.name = "racer_%d" % slot
			add_child(visual)
			visual.set_variant(slot)
			racers.append(visual)
	if layers.has("fx"):
		for slot: int in _slots:
			var anchor: Node3D = Node3D.new()
			anchor.name = "fx_slot_%d" % slot
			add_child(anchor)
			_fx_anchors.append(anchor)
		_build_fx(preset)
	if hud_on:
		var layer: CanvasLayer = CanvasLayer.new()
		layer.name = "hud_layer"
		add_child(layer)
		hud = (load(RaceHud.SCENE_PATH) as PackedScene).instantiate() as RaceHud
		hud.name = "hud"
		layer.add_child(hud)
		hud.configure(_course, _config, HudConfig.load_default(),
				load(HudRoster.PLACEHOLDER_PATH) as HudRoster)
	_start_race()


## The tick at whose end the state hash is taken: ticks since the start of the run, over all
## races (`round((warmup + duration) * ticks_per_second)`).
func set_hash_target(ticks: int) -> void:
	_hash_target = ticks


## Moves everything to this scenario time: the driver steps the ticks that are due (or the
## stand-in follows the tick clock), then racers, camera, train, effects and HUD are drawn.
func advance_to(seconds: float) -> void:
	var frame_seconds: float = maxf(seconds - _seconds, 0.0)
	_seconds = seconds
	if _simulation_on:
		if not driver.is_running():
			_start_race()
		driver.advance(frame_seconds)
		_show(driver.get_previous_state(), driver.get_current_state(),
				driver.get_interpolation_fraction(), frame_seconds)
	else:
		var fraction: float = _stand_in_at(seconds)
		_show(_stand_in_previous, _stand_in_current, fraction, frame_seconds)


## After the measured interval: steps on, tick by tick, until the hash target is reached when
## the driver fell behind (it drops ticks of long frames); the count is recorded.
func finish_interval() -> void:
	if not _simulation_on or _hash_target < 0:
		return
	var tick_seconds: float = _config.tick_seconds()
	while _global_ticks < _hash_target:
		if not driver.is_running():
			_start_race()
		var before: int = _global_ticks
		driver.advance(tick_seconds)
		_ticks_after_interval += _global_ticks - before
		if _global_ticks == before and driver.is_running():
			break


## Shows the race at this scenario time for a capture, the same in every run: a fresh race is
## stepped (or the stand-in placed) to the tick of that time, and the camera cuts to it.
func freeze_at(seconds: float) -> void:
	var target: int = roundi(seconds * float(_config.ticks_per_second))
	if not _simulation_on:
		_stand_in_at(float(target) * _config.tick_seconds())
		camera.reset()
		_show(_stand_in_previous, _stand_in_current, 1.0, 0.0)
		_freeze_effects()
		return
	var frozen: RaceSimulation = RaceSimulation.new()
	var frozen_setup: RaceSetup = _race.make_setup(0)
	if frozen.setup(frozen_setup) != OK:
		return
	var frozen_bus: RaceEventBus = RaceEventBus.new()
	var players: Array[InputScriptPlayer] = _make_players(frozen)
	if hud != null:
		hud.begin_race(frozen_bus, _race.local_slot, frozen_setup.race_id)
	var previous: RaceState = RaceState.new()
	var current: RaceState = RaceState.new()
	frozen.copy_state_to(current)
	var inputs: Array[InputFrame] = []
	for step: int in mini(target, frozen.get_limit_ticks()):
		inputs.clear()
		for player: InputScriptPlayer in players:
			player.write_frame(frozen.get_tick(), inputs)
		frozen_bus.publish_all(frozen.step(inputs))
		previous.copy_from(current)
		frozen.copy_state_to(current)
		if hud != null:
			hud.advance(_config.tick_seconds())
	camera.reset()
	_show(previous, current, 1.0, 0.0)
	_freeze_effects()


## The effects of a frozen moment: every emitter starts again with its fixed seed, simulated for
## one lifetime where it now stands, and then stands still, so that a capture shows the same
## particles in every run. Called only for a capture, after the measured interval.
func _freeze_effects() -> void:
	for emitter: GPUParticles3D in emitters:
		emitter.preprocess = emitter.lifetime
		emitter.speed_scale = 0.0
		emitter.restart(true)


## The race part of a result: tick rate, ticks, races, hits and the state hash.
func simulation_record() -> Dictionary:
	if not _simulation_on:
		return {
			"enabled": false,
			"stand_in": "kinematic: start lanes at %s m/s from the end of the countdown"
					% _race.movement.base_speed_mps,
			"ticks_per_second": _config.ticks_per_second,
			"stand_in_race_ticks": _stand_in_race_ticks,
		}
	return {
		"enabled": true,
		"ticks_per_second": _config.ticks_per_second,
		"ticks_stepped": _global_ticks,
		"ticks_after_interval": _ticks_after_interval,
		"dropped_ticks_last_race": driver.get_dropped_ticks(),
		"races": _races,
		"restarts": maxi(_races - 1, 0),
		"hits": _hits,
		"falls": _falls,
		"hash_tick": _hash_target,
		"state_hash": _hash_text,
		"state_hash_race_tick": _hash_race_tick,
		"race_seed": _race.race_seed,
		"course_id": String(_course.course_id),
		"speed_mps": _race.movement.base_speed_mps,
		"local_slot": _race.local_slot,
		"scripts": _script_ids(),
	}


## The effects part of a result: the configured amounts and the emitters that were built.
func effects_record() -> Dictionary:
	var record: Dictionary = _fx_record.duplicate(true)
	record["emitters_built"] = emitters.size()
	record["particles_built"] = particle_total()
	return record


## The sum of the amounts of every emitter: fixed for the life of the actors.
func particle_total() -> int:
	var total: int = 0
	for emitter: GPUParticles3D in emitters:
		total += emitter.amount
	return total


## The largest distance between a moving proxy of the race and its visual at the drawn moment;
## -1 without a train.
func hazard_error_m() -> float:
	if _train == null:
		return -1.0
	var state: RaceState = driver.get_current_state() if _simulation_on else _stand_in_current
	var previous: RaceState = driver.get_previous_state() if _simulation_on else (
			_stand_in_previous)
	var fraction: float = driver.get_interpolation_fraction() if _simulation_on else (
			_shown_fraction)
	var field: HazardField = HazardField.new(_course.build_proxies(), _config)
	var proxies: Array[CollisionProxy] = _course.build_proxies()
	var worst: float = 0.0
	for index: int in proxies.size():
		if proxies[index].schedule == null:
			continue
		var node: MeshInstance3D = _train.proxy_node(proxies[index].id)
		var mid: float = 0.0
		for bound: int in [HazardField.S_MIN, HazardField.S_MAX]:
			mid += 0.5 * lerpf(field.bound_at(index, bound, previous.tick - previous.start_tick),
					field.bound_at(index, bound, state.tick - state.start_tick), fraction)
		worst = maxf(worst, absf(-node.position.z - mid))
	return worst


func get_race_state() -> RaceState:
	return driver.get_current_state() if _simulation_on else _stand_in_current


func get_global_ticks() -> int:
	return _global_ticks


## The races begun since the build, counting the race of the build (with the simulation off, the
## races of the stand-in that its tick clock has reached).
func races_begun() -> int:
	return _races


func _start_race() -> void:
	_races += 1
	if not _simulation_on:
		_simulation = RaceSimulation.new()
		_setup = _race.make_setup(0)
		_simulation.setup(_setup)
		_simulation.copy_state_to(_stand_in_previous)
		_simulation.copy_state_to(_stand_in_current)
		var race_seconds: float = _course.finish_s / maxf(_race.movement.base_speed_mps, 0.001)
		_stand_in_race_ticks = (_simulation.get_start_tick()
				+ ceili(race_seconds / _config.tick_seconds()) + 1)
		_configure_racers(_simulation.get_params())
		camera.reset()
		if hud != null:
			hud.begin_race(_bus, _race.local_slot, _setup.race_id)
		return
	var first_event: int = _bus.last_event_id() + 1 if _races > 1 else 0
	_setup = _race.make_setup(first_event)
	_simulation = RaceSimulation.new()
	var error: Error = _simulation.setup(_setup)
	if error != OK:
		push_error("BenchStressActors: the race cannot be set up (%s)" % error_string(error))
		return
	_players = _make_players(_simulation)
	driver.start(_simulation, _setup.config, _provide_inputs, _bus)
	_configure_racers(_simulation.get_params())
	camera.reset()
	if hud != null:
		hud.begin_race(_bus, _race.local_slot, _setup.race_id)


func _make_players(simulation: RaceSimulation) -> Array[InputScriptPlayer]:
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in _race.scripts:
		players.append(InputScriptPlayer.new(recording, _config, simulation.get_start_tick()))
	return players


func _configure_racers(params: MovementParams) -> void:
	for visual: RacerVisual in racers:
		visual.configure(params)


func _provide_inputs(tick: int, inputs: Array[InputFrame]) -> void:
	for player: InputScriptPlayer in _players:
		player.write_frame(tick, inputs)


func _on_tick_completed(_tick: int) -> void:
	_global_ticks += 1
	for event: RaceEvent in driver.get_tick_events():
		if event.type == RaceEvents.HIT:
			_hits += 1
		elif event.type == RaceEvents.FELL:
			_falls += 1
	if _global_ticks == _hash_target:
		_hash_text = SimHash.to_hex(_simulation.state_hash())
		_hash_race_tick = _simulation.get_tick()


## Puts the stand-in at the tick of this time: every racer in its start lane, `s` growing at the
## race speed after the countdown. Returns the interpolation fraction.
func _stand_in_at(seconds: float) -> float:
	var exact: float = seconds / _config.tick_seconds()
	var clock: int = floori(exact)
	var race_tick: int = posmod(clock, _stand_in_race_ticks)
	@warning_ignore("integer_division")
	var races_begun: int = maxi(clock, 0) / _stand_in_race_ticks + 1
	_races = maxi(_races, races_begun)
	_write_stand_in(_stand_in_previous, maxi(race_tick - 1, 0))
	_write_stand_in(_stand_in_current, race_tick)
	return clampf(exact - float(clock), 0.0, 1.0)


func _write_stand_in(state: RaceState, race_tick: int) -> void:
	state.tick = race_tick
	var racing_ticks: int = maxi(race_tick - state.start_tick, 0)
	state.phase = RaceState.Phase.RACING if race_tick >= state.start_tick else (
			RaceState.Phase.COUNTDOWN)
	var speed: float = _race.movement.base_speed_mps
	for racer: RacerState in state.racers:
		var lane: int = _course.start_lanes[racer.slot]
		racer.motion.reset_to_lane(lane, _course.lane_center(lane))
		racer.motion.s = speed * float(racing_ticks) * _config.tick_seconds()
		racer.motion.forward_speed = speed if racing_ticks > 0 else 0.0


func _show(previous: RaceState, current: RaceState, fraction: float,
		frame_seconds: float) -> void:
	_shown_fraction = fraction
	for index: int in racers.size():
		var visual: RacerVisual = racers[index]
		var slot: int = _slots[index]
		var before: RacerState = previous.racer_of_slot(slot)
		var now: RacerState = current.racer_of_slot(slot)
		if before != null and now != null:
			visual.show_racer(_course, before, now, current.tick, fraction)
	for index: int in _fx_anchors.size():
		var before_fx: RacerState = previous.racer_of_slot(_slots[index])
		var now_fx: RacerState = current.racer_of_slot(_slots[index])
		if before_fx != null and now_fx != null:
			_place_anchor(_fx_anchors[index], before_fx.motion, now_fx.motion, fraction)
	var local_before: RacerState = previous.racer_of_slot(_race.local_slot)
	var local_now: RacerState = current.racer_of_slot(_race.local_slot)
	if local_before != null and local_now != null:
		camera.follow_states(local_before.motion, local_now.motion, fraction,
				_config.tick_seconds(), frame_seconds)
		_place_fx(local_now)
	if _train != null:
		_train.set_race_tick(previous.tick - previous.start_tick,
				current.tick - current.start_tick, fraction)
	if hud != null:
		hud.show_state(current)
		hud.advance(frame_seconds)


## Puts an anchor where `RacerStandIn.show_motion` draws a racer between two motions: a racer
## put back along the route is not drawn on the way back.
func _place_anchor(anchor: Node3D, previous: MotionState, current: MotionState,
		fraction: float) -> void:
	var weight: float = clampf(fraction, 0.0, 1.0)
	if current.route_id != previous.route_id or current.s < previous.s:
		weight = 1.0
	var s: float = lerpf(previous.s, current.s, weight)
	var frame: Transform3D = _course.centerline_transform(current.route_id, s)
	anchor.transform = Transform3D(frame.basis, _course.to_world(current.route_id, s,
			lerpf(previous.lateral, current.lateral, weight),
			lerpf(previous.height, current.height, weight)))


func _place_fx(local: RacerState) -> void:
	if _streaks != null:
		_streaks.position = _course.to_world(0, local.motion.s, 0.0, 0.03)
	if _token_glow != null and _track != null:
		var next: float = _track.next_token_s(local.motion.s)
		var index: int = _track.token_s.find(next)
		_token_glow.visible = index >= 0
		if index >= 0:
			_token_glow.position = _track.token_points[index]


func _script_ids() -> PackedStringArray:
	var ids: PackedStringArray = PackedStringArray()
	for recording: RaceInputScript in _race.scripts:
		ids.append(String(recording.script_id))
	return ids


## Four boot trails and four spark emitters on the slot anchors of the racers, the ground
## streaks under the local racer and the glow of the token ahead: fixed amounts, scaled down
## together to the cap.
func _build_fx(preset: BenchPreset) -> void:
	var count: int = _fx_anchors.size()
	var wanted: int = (count * (preset.fx_trail_particles + preset.fx_spark_particles)
			+ preset.fx_streak_particles + preset.fx_token_glow_particles)
	var cap_factor: float = minf(1.0, float(preset.fx_particle_cap) / float(maxi(wanted, 1)))
	var trail_amount: int = maxi(floori(float(preset.fx_trail_particles) * cap_factor), 1)
	var spark_amount: int = maxi(floori(float(preset.fx_spark_particles) * cap_factor), 1)
	var streak_amount: int = maxi(floori(float(preset.fx_streak_particles) * cap_factor), 1)
	var glow_amount: int = maxi(floori(float(preset.fx_token_glow_particles) * cap_factor), 1)
	# A boot trail in the frame of its racer: puffs left behind at the race speed look as a trail
	# in the world does on the straight course, and the picture of a frozen moment does not
	# depend on where the racer was before (captures, `freeze_at`).
	var trail_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	trail_process.direction = Vector3(0.0, 0.03, 1.0)
	trail_process.spread = 3.0
	trail_process.initial_velocity_min = _race.movement.base_speed_mps
	trail_process.initial_velocity_max = _race.movement.base_speed_mps
	trail_process.gravity = Vector3.ZERO
	trail_process.scale_min = 0.6
	trail_process.scale_max = 1.0
	var spark_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	spark_process.direction = Vector3(0.0, 0.6, 1.0)
	spark_process.spread = 35.0
	spark_process.initial_velocity_min = 3.0
	spark_process.initial_velocity_max = 7.0
	spark_process.scale_min = 0.3
	spark_process.scale_max = 0.6
	var streak_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	streak_process.direction = Vector3(0.0, 0.0, 1.0)
	streak_process.spread = 0.0
	streak_process.initial_velocity_min = BenchActors.SPEED_M_PER_S
	streak_process.initial_velocity_max = BenchActors.SPEED_M_PER_S
	streak_process.gravity = Vector3.ZERO
	streak_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	streak_process.emission_box_extents = Vector3(BenchKit.TRACK_HALF_WIDTH_M, 0.0, 20.0)
	var glow_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	glow_process.direction = Vector3(0.0, 1.0, 0.0)
	glow_process.spread = 60.0
	glow_process.initial_velocity_min = 0.3
	glow_process.initial_velocity_max = 0.9
	glow_process.gravity = Vector3.ZERO
	glow_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	glow_process.emission_sphere_radius = 0.5
	var puff: QuadMesh = QuadMesh.new()
	puff.size = Vector2(0.28, 0.28)
	var streak_mesh: PlaneMesh = PlaneMesh.new()
	streak_mesh.size = Vector2(0.08, 2.5)
	var spark_surface: StandardMaterial3D = _particle_material(Color(1.0, 0.8, 0.35, 0.9), true)
	for index: int in count:
		var trail_color: Color = RacerVisual.variant_color(_slots[index])
		trail_color.a = 0.75
		_add_emitter(_fx_anchors[index], "trail", trail_amount, 0.6, trail_process, puff,
				_particle_material(trail_color, true),
				AABB(Vector3(-2.0, -1.0, -2.0), Vector3(4.0, 3.0, 16.0)), Vector3(0.0, 0.15, 0.1),
				index)
		_add_emitter(_fx_anchors[index], "sparks", spark_amount, 0.4, spark_process, puff,
				spark_surface, AABB(Vector3(-2.0, -1.0, -2.0), Vector3(4.0, 4.0, 6.0)),
				Vector3(0.2, 0.05, 0.1), count + index)
	_streaks = _add_emitter(self, "streaks", streak_amount, 1.5, streak_process, streak_mesh,
			_particle_material(Color(1.0, 1.0, 1.0, 0.35), false),
			AABB(Vector3(-6.0, -1.0, -46.0), Vector3(12.0, 2.0, 80.0)), Vector3.ZERO,
			2 * count)
	_token_glow = _add_emitter(self, "token_glow", glow_amount, 1.0, glow_process, puff,
			_particle_material(Color(1.0, 0.85, 0.3, 0.85), true),
			AABB(Vector3(-2.0, -2.0, -2.0), Vector3(4.0, 4.0, 4.0)), Vector3.ZERO, 2 * count + 1)
	_fx_record = {
		"cap": preset.fx_particle_cap,
		"wanted": wanted,
		"cap_factor": snappedf(cap_factor, 0.000001),
		"per_emitter": {
			"trail": trail_amount, "sparks": spark_amount, "streaks": streak_amount,
			"token_glow": glow_amount,
		},
		"emitters_configured": 2 * count + 2,
		"particles_configured": count * (trail_amount + spark_amount) + streak_amount
				+ glow_amount,
		"boot_trails": count,
		"spark_emitters": count,
		"ground_streaks": 1,
		"token_glows": 1,
	}


func _add_emitter(parent: Node3D, kind: String, amount: int, lifetime: float,
		process: ParticleProcessMaterial, mesh: Mesh, surface: Material, bounds: AABB,
		offset: Vector3, emitter_seed: int) -> GPUParticles3D:
	var emitter: GPUParticles3D = GPUParticles3D.new()
	emitter.name = kind
	emitter.amount = amount
	emitter.lifetime = lifetime
	emitter.local_coords = true
	emitter.use_fixed_seed = true
	emitter.seed = emitter_seed + 1
	emitter.process_material = process
	emitter.draw_pass_1 = mesh
	emitter.material_override = surface
	emitter.visibility_aabb = bounds
	emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emitter.position = offset
	parent.add_child(emitter)
	emitters.append(emitter)
	return emitter


## An additive, unshaded material for particles (the same as `BenchKit.particle_material`).
func _particle_material(color: Color, billboard: bool) -> StandardMaterial3D:
	var made: StandardMaterial3D = StandardMaterial3D.new()
	made.albedo_color = color
	made.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	made.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	made.vertex_color_use_as_albedo = true
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	if billboard:
		made.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	return made
