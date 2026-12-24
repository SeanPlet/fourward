extends "res://tests/harness/suite.gd"
## The placeholder racer on its rig (scripts/racers/racer_visual.gd; task 01-placeholder-racer-rig):
## the TEMPORARY model drawn where the stand-in box was, posed by the chosen clip at its time, in
## four colour variants that share one mesh, one skin and one animation set and differ in the
## colour of one material; the box comes back if the model cannot be used; drawing writes no state.

const RaceKit := preload("res://tests/race/race_kit.gd")
const Selector := preload("res://scripts/racers/racer_clip_selector.gd")

const TOLERANCE: float = 0.0001
const VARIANTS: int = 4

var _course: RaceCourse = null
var _params: MovementParams = null
var _racers: Array[RacerVisual] = []


func set_up() -> void:
	_course = RaceKit.load_course()
	_params = MovementParams.new(RaceKit.load_movement(), RaceKit.load_simulation())


func tear_down() -> void:
	for racer: RacerVisual in _racers:
		racer.free()
	_racers.clear()


func test_the_model_is_drawn_instead_of_the_box_at_the_drawn_state() -> void:
	var racer: RacerVisual = _make_racer(0)
	check(racer.is_model_shown(), "the model is shown: %s" % racer.get_model_problems())
	var box: MeshInstance3D = racer.get_node("Body") as MeshInstance3D
	check(not box.visible, "the stand-in box is hidden")
	check(racer.get_model().visible, "the model is visible")
	var before: RacerState = _racer_state(_motion(MotionState.Mode.GROUNDED, 100.0,
			_params.base_speed))
	var now: RacerState = _racer_state(_motion(MotionState.Mode.GROUNDED, 100.2,
			_params.base_speed))
	now.motion.lateral = 2.2
	racer.show_racer(_course, before, now, 400, 0.5)
	check_near(racer.get_drawn_s(), 100.1, TOLERANCE, "drawn between the ticks (s)")
	check_near(racer.get_drawn_lateral(), 1.1, TOLERANCE, "drawn between the ticks (lateral)")
	var wanted: Vector3 = _course.to_world(0, racer.get_drawn_s(), racer.get_drawn_lateral(), 0.0)
	check(racer.global_position.is_equal_approx(wanted), "the node stands where the centreline"
			+ " function puts it: %s, wanted %s" % [racer.global_position, wanted])
	check(racer.get_model().position.is_zero_approx(), "the model sits on the node of the racer")
	check_eq(racer.get_drawn_clip(), Selector.RUN, "a running racer runs")
	check_eq(racer.get_animation_player().callback_mode_process,
			AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL,
			"the player never advances by itself")


func test_the_pose_is_the_chosen_clip_at_its_time() -> void:
	var racer: RacerVisual = _make_racer(0)
	var sliding: MotionState = _motion(MotionState.Mode.SLIDING, 40.0, _params.base_speed)
	sliding.low_profile = true
	sliding.slide_ticks_left = _params.slide_ticks - 5
	var crashed: MotionState = _motion(MotionState.Mode.RECOVERING, 40.0, 0.0)
	crashed.recovery = MotionState.Recovery.MAJOR
	crashed.recovery_ticks_left = _params.major_recovery_ticks - 9
	var running: MotionState = _motion(MotionState.Mode.GROUNDED, 41.7, _params.base_speed)
	var cases: Array[Array] = [[sliding, Selector.SLIDE], [crashed, Selector.CRASH],
			[running, Selector.RUN]]
	var tick: int = 500
	for entry: Array in cases:
		var motion: MotionState = entry[0]
		tick += 1
		racer.pose(motion, motion, tick, 0.7)
		check_eq(racer.get_drawn_clip(), entry[1], "clip")
		_check_pose(racer, entry[1], racer.get_drawn_clip_time())


func test_four_variants_share_mesh_skin_and_animations_and_differ_in_colour_only() -> void:
	for index: int in VARIANTS:
		_make_racer(index)
	var first: RacerVisual = _racers[0]
	var mesh: Mesh = first.get_mesh_instance().mesh
	var skin: Skin = first.get_mesh_instance().skin
	var library: AnimationLibrary = first.get_animation_player().get_animation_library(&"")
	var surface: int = first.get_accent_surface()
	check(surface >= 0, "the accent surface exists")
	var source: StandardMaterial3D = mesh.surface_get_material(surface) as StandardMaterial3D
	var colours: Array[Color] = []
	for index: int in VARIANTS:
		var racer: RacerVisual = _racers[index]
		var instance: MeshInstance3D = racer.get_mesh_instance()
		check(instance.mesh == mesh, "variant %d shares the mesh" % index)
		check(instance.skin == skin, "variant %d shares the skin" % index)
		check(racer.get_animation_player().get_animation_library(&"") == library,
				"variant %d shares the animation library" % index)
		check(racer.get_skeleton() != first.get_skeleton() or index == 0,
				"variant %d has a skeleton node of its own (its own pose)" % index)
		check_eq(racer.get_skeleton().get_bone_count(), first.get_skeleton().get_bone_count(),
				"variant %d has the same bones" % index)
		for bone: int in first.get_skeleton().get_bone_count():
			var rest: Transform3D = first.get_skeleton().get_bone_rest(bone)
			check(racer.get_skeleton().get_bone_rest(bone).is_equal_approx(rest),
					"variant %d bone %d rest" % [index, bone])
		for other: int in mesh.get_surface_count():
			if other != surface:
				check_null(instance.get_surface_override_material(other),
						"variant %d keeps the shared material of surface %d" % [index, other])
		var material: StandardMaterial3D = instance.get_surface_override_material(surface)
		if not check_not_null(material, "variant %d has its accent material" % index):
			continue
		check(material == racer.get_variant_material(), "the override is the variant material")
		check(material != source, "a copy, not the shared material")
		check_eq(_differences(source, material), PackedStringArray(["albedo_color"]),
				"variant %d differs from the imported material in the colour only" % index)
		check(material.albedo_color.is_equal_approx(RacerVisual.variant_color(index)),
				"colour of variant %d" % index)
		colours.append(material.albedo_color)
	check_eq(RacerVisual.VARIANT_COLORS, PackedStringArray(["#EF4444", "#A855F7", "#FACC15",
			"#38BDF8"]), "the four colours of the task")
	for index: int in colours.size():
		for other: int in range(index + 1, colours.size()):
			check(not colours[index].is_equal_approx(colours[other]), "colours differ")
	var red: Color = Color.html("#EF4444")
	var imported: Color = source.albedo_color
	check(absf(imported.r - red.r) < 0.01 and absf(imported.g - red.g) < 0.01
			and absf(imported.b - red.b) < 0.01,
			"the imported accent is the red of the generator: %s" % imported)


func test_a_second_configure_keeps_one_model() -> void:
	var racer: RacerVisual = _make_racer(2)
	var model: Node3D = racer.get_model()
	var children: int = racer.get_child_count()
	racer.configure(_params)
	check_eq(racer.get_child_count(), children, "children after a second configure")
	check(racer.get_model() == model, "the same model node")
	check(racer.is_model_shown(), "still shown")
	check_eq(racer.get_variant(), 2, "the variant stays")


func test_without_a_model_the_box_is_drawn_and_the_reason_logged() -> void:
	var racer: RacerVisual = RacerVisual.new()
	racer.model_scene_path = "res://scenes/characters/no_such_racer.tscn"
	scene_tree().root.add_child(racer)
	_racers.append(racer)
	racer.configure(_params)
	var errors: PackedStringArray = take_engine_errors()
	check(not racer.is_model_shown(), "no model")
	check((racer.get_node("Body") as MeshInstance3D).visible, "the stand-in box is drawn")
	check_eq(errors.size(), 1, "one error is logged: %s" % [errors])
	if errors.size() == 1:
		check_contains(errors[0], "no_such_racer.tscn does not exist", "the reason")
	var motion: MotionState = _motion(MotionState.Mode.GROUNDED, 10.0, _params.base_speed)
	racer.show_racer(_course, _racer_state(motion), _racer_state(motion), 100, 1.0)
	check_near(racer.get_drawn_s(), 10.0, TOLERANCE, "the box is still placed")


func test_drawing_writes_no_state() -> void:
	var racer: RacerVisual = _make_racer(1)
	var before: RacerState = _racer_state(_motion(MotionState.Mode.AIRBORNE, 55.0, 12.0))
	before.motion.vertical_speed = 2.0
	var now: RacerState = _racer_state(_motion(MotionState.Mode.GROUNDED, 55.2, 12.0))
	var bytes_before: PackedByteArray = before.motion.to_bytes()
	var bytes_now: PackedByteArray = now.motion.to_bytes()
	for fraction: float in [0.0, 0.3, 1.0]:
		racer.show_racer(_course, before, now, 900, fraction)
	check_eq(before.motion.to_bytes(), bytes_before, "the state before is unchanged")
	check_eq(now.motion.to_bytes(), bytes_now, "the state now is unchanged")


## Compares the pose of the skeleton with the clip sampled at its time, track by track.
func _check_pose(racer: RacerVisual, clip: StringName, time: float) -> void:
	var animation: Animation = racer.get_animation_player().get_animation(clip)
	var skeleton: Skeleton3D = racer.get_skeleton()
	for track: int in animation.get_track_count():
		var bone_name: String = animation.track_get_path(track).get_concatenated_subnames()
		var bone: int = skeleton.find_bone(bone_name)
		match animation.track_get_type(track):
			Animation.TYPE_ROTATION_3D:
				var wanted: Quaternion = animation.rotation_track_interpolate(track, time)
				var drawn: Quaternion = skeleton.get_bone_pose_rotation(bone)
				check(absf(wanted.dot(drawn)) > 0.99999, "%s at %.3f s: rotation of %s"
						% [clip, time, skeleton.get_bone_name(bone)])
			Animation.TYPE_POSITION_3D:
				var position: Vector3 = animation.position_track_interpolate(track, time)
				check(skeleton.get_bone_pose_position(bone).distance_to(position) < TOLERANCE,
						"%s at %.3f s: position of %s" % [clip, time, skeleton.get_bone_name(bone)])


## The stored properties in which two materials differ.
func _differences(first: Material, second: Material) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for property: Dictionary in first.get_property_list():
		if (int(property["usage"]) & PROPERTY_USAGE_STORAGE) == 0:
			continue
		var name: StringName = property["name"]
		if first.get(name) != second.get(name):
			found.append(String(name))
	return found


func _make_racer(variant: int) -> RacerVisual:
	var racer: RacerVisual = RacerVisual.new()
	scene_tree().root.add_child(racer)
	_racers.append(racer)
	racer.configure(_params)
	racer.set_variant(variant)
	return racer


func _racer_state(motion: MotionState) -> RacerState:
	var racer: RacerState = RacerState.new()
	racer.motion.copy_from(motion)
	return racer


func _motion(mode: MotionState.Mode, s: float, speed: float) -> MotionState:
	var motion: MotionState = MotionState.new()
	motion.mode = mode
	motion.s = s
	motion.forward_speed = speed
	return motion
