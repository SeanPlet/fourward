class_name BenchActors
extends Node3D
## Everything of the benchmark corridor that moves: the follow camera, four placeholder racers,
## one train and the capped particle emitters. Every position is a pure function of the scenario
## time, so each run covers the same path in the same time whatever its frame rate.
## Nothing here is gameplay: no input, no rules, no simulation state.

## The supported speed cap of 01_FLOW_AND_MOVEMENT.md.
const SPEED_M_PER_S: float = 18.0
## Camera of MASTER section 6: 7 to 9 m behind, 4 to 5 m above, vertical FOV 60 to 65 degrees,
## pitched 15 to 22 degrees down.
const CAMERA_BEHIND_M: float = 8.0
const CAMERA_ABOVE_M: float = 4.5
const CAMERA_PITCH_DEGREES: float = -18.0
const CAMERA_FOV_DEGREES: float = 62.0
const CAMERA_FAR_M: float = 600.0
## Athlete colours of MASTER section 5: Blaze, Vex, Bolt, Echo.
const RACER_COLORS: PackedStringArray = ["#EF4444", "#A855F7", "#FACC15", "#38BDF8"]
const RACER_LANES: PackedInt32Array = [2, 0, 3, 4]
## Distance of each racer ahead of the reference point, and how far and how fast it sways.
const RACER_AHEAD_M: PackedFloat32Array = [0.0, 7.0, 14.0, 24.0]
const RACER_SWAY_M: PackedFloat32Array = [0.0, 1.5, 2.0, 2.5]
const RACER_SWAY_PERIOD_S: PackedFloat32Array = [1.0, 7.0, 9.0, 11.0]
const RACER_RADIUS_M: float = 0.35
const RACER_HEIGHT_M: float = 1.8
## The train runs beside the track, against the direction of travel.
const TRAIN_X_M: float = 8.4
const TRAIN_SPEED_M_PER_S: float = 12.0
const TRAIN_START_AHEAD_M: float = 240.0
const TRAIN_END_BEHIND_M: float = 120.0
const TRAIN_CAR_SIZE_M: Vector3 = Vector3(2.8, 3.2, 18.0)
const TRAIN_CAR_GAP_M: float = 1.0

var camera: Camera3D = null
## One node per racer position. Racer bodies and effects are attached to them.
var slots: Array[Node3D] = []
var train: AnimatableBody3D = null
var scenario_seconds: float = 0.0

var _kit: BenchKit = null
var _reference: Node3D = null
var _loop_length: float = 1.0


func build(
		kit: BenchKit, preset: BenchPreset, layers: PackedStringArray, loop_length: float,
		near_z: float, far_z: float
) -> void:
	_kit = kit
	_loop_length = loop_length
	_reference = Node3D.new()
	_reference.name = "reference"
	add_child(_reference)
	camera = Camera3D.new()
	camera.name = "camera"
	camera.fov = CAMERA_FOV_DEGREES
	camera.far = CAMERA_FAR_M
	camera.rotation_degrees = Vector3(CAMERA_PITCH_DEGREES, 0.0, 0.0)
	add_child(camera)
	camera.current = true
	for index: int in RACER_COLORS.size():
		var slot: Node3D = Node3D.new()
		slot.name = "slot_%d" % index
		add_child(slot)
		slots.append(slot)
	if layers.has("racers"):
		_build_racers()
	if layers.has("train"):
		_build_train(preset, near_z, far_z)
	if layers.has("fx"):
		_build_fx(preset)


## Distance of the reference point along the corridor. It wraps at the loop length; the corridor
## repeats with that period, so the wrap changes nothing that the camera sees.
func reference_distance(seconds: float) -> float:
	return fposmod(SPEED_M_PER_S * seconds, _loop_length)


static func racer_ahead(index: int, seconds: float) -> float:
	var sway: float = sin(TAU * seconds / RACER_SWAY_PERIOD_S[index])
	return RACER_AHEAD_M[index] + RACER_SWAY_M[index] * sway


## Distance of the head of the train ahead of the reference point. The train comes towards the
## camera, passes it and starts again ahead.
static func train_ahead(seconds: float) -> float:
	var closing_speed: float = SPEED_M_PER_S + TRAIN_SPEED_M_PER_S
	var period: float = (TRAIN_START_AHEAD_M + TRAIN_END_BEHIND_M) / closing_speed
	return TRAIN_START_AHEAD_M - closing_speed * fposmod(seconds, period)


## Moves camera, racers and train to where they are at this scenario time.
func advance_to(seconds: float) -> void:
	scenario_seconds = seconds
	var reference_z: float = -reference_distance(seconds)
	_reference.position = Vector3(0.0, 0.0, reference_z)
	camera.position = Vector3(0.0, CAMERA_ABOVE_M, reference_z + CAMERA_BEHIND_M)
	for index: int in slots.size():
		slots[index].position = Vector3(
				BenchKit.lane_x(RACER_LANES[index]), 0.0,
				reference_z - racer_ahead(index, seconds))
	if train != null:
		train.position = Vector3(TRAIN_X_M, 0.0, reference_z - train_ahead(seconds))


func _build_racers() -> void:
	var body_mesh: CapsuleMesh = CapsuleMesh.new()
	body_mesh.radius = RACER_RADIUS_M
	body_mesh.height = RACER_HEIGHT_M
	body_mesh.radial_segments = 16
	body_mesh.rings = 4
	var body_shape: CapsuleShape3D = CapsuleShape3D.new()
	body_shape.radius = RACER_RADIUS_M
	body_shape.height = RACER_HEIGHT_M
	var center: Vector3 = Vector3(0.0, RACER_HEIGHT_M * 0.5, 0.0)
	for index: int in slots.size():
		var body: AnimatableBody3D = AnimatableBody3D.new()
		body.name = "racer"
		body.sync_to_physics = false
		slots[index].add_child(body)
		var shape_node: CollisionShape3D = CollisionShape3D.new()
		shape_node.shape = body_shape
		shape_node.position = center
		body.add_child(shape_node)
		var surface: StandardMaterial3D = _kit.material(
				"racer_%d" % index, Color(RACER_COLORS[index]))
		_kit.add_mesh(body, "racers", "racer_%d" % index, body_mesh, Vector3.ONE, center, surface)


func _build_train(preset: BenchPreset, near_z: float, far_z: float) -> void:
	var layer_root: Node3D = Node3D.new()
	layer_root.name = "train"
	add_child(layer_root)
	var bed_size: Vector3 = Vector3(TRAIN_CAR_SIZE_M.x + 0.6, 0.2, near_z - far_z)
	var bed_center: Vector3 = Vector3(TRAIN_X_M, -0.1, (near_z + far_z) * 0.5)
	_kit.add_box(layer_root, "train", "rail_bed", bed_size, bed_center,
			_kit.material("rail_bed", Color(0.27, 0.25, 0.24)), false)
	train = AnimatableBody3D.new()
	train.name = "body"
	train.sync_to_physics = false
	layer_root.add_child(train)
	var body_surface: StandardMaterial3D = _kit.material("train_body", Color(0.85, 0.86, 0.9))
	var stripe_surface: StandardMaterial3D = _kit.material(
			"train_stripe", Color(0.1, 0.55, 0.95), 1.5)
	for car: int in maxi(preset.train_cars, 1):
		var car_z: float = -(TRAIN_CAR_SIZE_M.z * 0.5
				+ float(car) * (TRAIN_CAR_SIZE_M.z + TRAIN_CAR_GAP_M))
		var car_center: Vector3 = Vector3(0.0, 0.4 + TRAIN_CAR_SIZE_M.y * 0.5, car_z)
		_kit.add_box(train, "train", "car", TRAIN_CAR_SIZE_M, car_center, body_surface)
		_kit.add_box_collider(train, TRAIN_CAR_SIZE_M, car_center)
		var stripe_size: Vector3 = Vector3(
				TRAIN_CAR_SIZE_M.x + 0.06, 0.5, TRAIN_CAR_SIZE_M.z - 1.0)
		_kit.add_box(train, "train", "stripe", stripe_size,
				car_center + Vector3(0.0, 0.5, 0.0), stripe_surface, false)


func _build_fx(preset: BenchPreset) -> void:
	var racers: int = slots.size()
	var wanted: int = (racers * (preset.fx_trail_particles + preset.fx_spark_particles)
			+ preset.fx_streak_particles)
	var cap_factor: float = minf(1.0, float(preset.fx_particle_cap) / float(maxi(wanted, 1)))
	var trail_amount: int = maxi(floori(float(preset.fx_trail_particles) * cap_factor), 1)
	var spark_amount: int = maxi(floori(float(preset.fx_spark_particles) * cap_factor), 1)
	var streak_amount: int = maxi(floori(float(preset.fx_streak_particles) * cap_factor), 1)

	var trail_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	trail_process.direction = Vector3(0.0, 0.05, 1.0)
	trail_process.spread = 6.0
	trail_process.initial_velocity_min = 6.0
	trail_process.initial_velocity_max = 9.0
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
	streak_process.initial_velocity_min = SPEED_M_PER_S
	streak_process.initial_velocity_max = SPEED_M_PER_S
	streak_process.gravity = Vector3.ZERO
	streak_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	streak_process.emission_box_extents = Vector3(BenchKit.TRACK_HALF_WIDTH_M, 0.0, 20.0)

	var puff: QuadMesh = QuadMesh.new()
	puff.size = Vector2(0.28, 0.28)
	var streak_mesh: PlaneMesh = PlaneMesh.new()
	streak_mesh.size = Vector2(0.08, 2.5)
	var spark_surface: StandardMaterial3D = _kit.particle_material(
			"fx_spark", Color(1.0, 0.8, 0.35, 0.9), true)
	for index: int in racers:
		var trail_color: Color = Color(RACER_COLORS[index])
		trail_color.a = 0.7
		var trail_surface: StandardMaterial3D = _kit.particle_material(
				"fx_trail_%d" % index, trail_color, true)
		_add_emitter(slots[index], "trail", trail_amount, 0.6, trail_process, puff,
				trail_surface, AABB(Vector3(-1.0, -1.0, -1.0), Vector3(2.0, 3.0, 8.0)),
				Vector3(0.0, 0.15, 0.2), index)
		_add_emitter(slots[index], "sparks", spark_amount, 0.4, spark_process, puff,
				spark_surface, AABB(Vector3(-2.0, -1.0, -2.0), Vector3(4.0, 4.0, 6.0)),
				Vector3(0.2, 0.05, 0.1), racers + index)
	var streak_surface: StandardMaterial3D = _kit.particle_material(
			"fx_streak", Color(1.0, 1.0, 1.0, 0.35), false)
	_add_emitter(_reference, "streaks", streak_amount, 1.5, streak_process, streak_mesh,
			streak_surface, AABB(Vector3(-6.0, -1.0, -46.0), Vector3(12.0, 2.0, 80.0)),
			Vector3(0.0, 0.03, -25.0), racers * 2)


func _add_emitter(
		parent: Node3D, kind: String, amount: int, lifetime: float,
		process: ParticleProcessMaterial, mesh: Mesh, surface: Material, bounds: AABB,
		offset: Vector3, emitter_seed: int
) -> void:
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
	_kit.note("fx", kind, offset, Vector3(float(amount), lifetime, 0.0))
