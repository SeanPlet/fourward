extends "res://tests/harness/suite.gd"
## The stand-in racer of the greybox race (scripts/racers/racer_stand_in.gd): a box with the
## racer volume of the movement tunables, drawn from simulation state between the states of the
## last two ticks through the centreline function. Task `01-racer-placeholder` replaces it.

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
const TOLERANCE: float = 0.0001

var _course: RaceCourse = null
var _params: MovementParams = null
var _racer: RacerStandIn = null


func set_up() -> void:
	_course = load(COURSE_PATH) as RaceCourse
	_params = MovementParams.new(load(MOVEMENT_CONFIG_PATH) as MovementConfig,
			load(SIMULATION_CONFIG_PATH) as SimulationConfig)
	_racer = RacerStandIn.new()
	scene_tree().root.add_child(_racer)
	_racer.configure(_params)


func tear_down() -> void:
	if _racer != null:
		_racer.free()
		_racer = null


func test_the_box_has_the_racer_volume_that_the_collision_uses() -> void:
	var motion: MotionState = _motion(40.0, 2.2, 0.0, false)
	_racer.show_motion(_course, motion, motion, 0.0)
	var bounds: AABB = _body_bounds()
	check_near(bounds.size.x, _params.racer_width, TOLERANCE, "width")
	check_near(bounds.size.y, _params.standing_height, TOLERANCE, "standing height")
	check_near(bounds.size.z, _params.racer_length, TOLERANCE, "length")
	check_near(bounds.position.y, 0.0, TOLERANCE, "the box stands on the surface")
	check_near(bounds.get_center().x, 2.2, TOLERANCE, "centre across the route")
	check_near(-bounds.get_center().z, 40.0, TOLERANCE, "centre along the route")
	check(not _racer.is_drawn_low(), "a standing racer")
	check_near(_racer.get_drawn_body_height(), _params.standing_height, TOLERANCE, "height drawn")


func test_a_sliding_racer_is_drawn_as_low_as_its_sliding_volume() -> void:
	var motion: MotionState = _motion(40.0, 0.0, 0.0, true)
	_racer.show_motion(_course, motion, motion, 1.0)
	var bounds: AABB = _body_bounds()
	check(_racer.is_drawn_low(), "a sliding racer")
	check_near(bounds.size.y, _params.sliding_height, TOLERANCE, "sliding height")
	check_near(bounds.position.y, 0.0, TOLERANCE, "the low box lies on the surface")
	check_near(bounds.size.x, _params.racer_width, TOLERANCE, "width in a slide")
	check_near(_racer.get_drawn_body_height(), _params.body_height(true), TOLERANCE,
			"height drawn equals the height of the collision volume")
	var standing: MotionState = _motion(41.0, 0.0, 0.0, false)
	_racer.show_motion(_course, motion, standing, 1.0)
	check(not _racer.is_drawn_low(), "the racer stands up again")
	check_near(_body_bounds().size.y, _params.standing_height, TOLERANCE, "height after the slide")


func test_the_racer_is_drawn_between_the_states_of_the_last_two_ticks() -> void:
	var before: MotionState = _motion(100.0, 0.0, 0.0, false)
	var now: MotionState = _motion(100.2, 0.4, 0.6, false)
	var cases: Dictionary[float, float] = {0.0: 0.0, 0.25: 0.25, 1.0: 1.0, -3.0: 0.0, 7.5: 1.0}
	for fraction: float in cases:
		var weight: float = cases[fraction]
		_racer.show_motion(_course, before, now, fraction)
		check_near(_racer.get_drawn_s(), lerpf(before.s, now.s, weight), TOLERANCE,
				"s at fraction %s" % fraction)
		check_near(_racer.get_drawn_lateral(), lerpf(before.lateral, now.lateral, weight),
				TOLERANCE, "lateral at fraction %s" % fraction)
		check_near(_racer.get_drawn_height(), lerpf(before.height, now.height, weight),
				TOLERANCE, "height at fraction %s" % fraction)
		var wanted: Vector3 = _course.to_world(0, _racer.get_drawn_s(),
				_racer.get_drawn_lateral(), _racer.get_drawn_height())
		check(_racer.global_position.is_equal_approx(wanted),
				"world position at fraction %s: %s, wanted %s"
				% [fraction, _racer.global_position, wanted])
	check_eq(_racer.get_drawn_route(), 0, "route")
	# The profile changes half-way between the two ticks.
	var low: MotionState = _motion(100.2, 0.0, 0.0, true)
	_racer.show_motion(_course, before, low, 0.4)
	check(not _racer.is_drawn_low(), "standing before the half of the tick")
	_racer.show_motion(_course, before, low, 0.6)
	check(_racer.is_drawn_low(), "low after the half of the tick")


func test_a_racer_that_was_put_back_appears_at_its_new_place() -> void:
	var before: MotionState = _motion(300.0, 2.2, 0.0, false)
	var anchored: MotionState = _motion(280.0, 0.0, 0.0, false)
	_racer.show_motion(_course, before, anchored, 0.1)
	check_near(_racer.get_drawn_s(), 280.0, TOLERANCE, "no way back is drawn (s)")
	check_near(_racer.get_drawn_lateral(), 0.0, TOLERANCE, "no way back is drawn (lateral)")


func test_a_second_configure_replaces_the_box() -> void:
	var children: int = _racer.get_child_count()
	check_eq(children, 1, "the racer is one body")
	_racer.configure(_params)
	check_eq(_racer.get_child_count(), children, "children after a second configure")
	var body: MeshInstance3D = _racer.get_node_or_null("Body") as MeshInstance3D
	if check_not_null(body, "the body exists"):
		check_not_null(body.get_node_or_null("Visor"), "the visor marks the front")
		var visor: Node3D = body.get_node("Visor") as Node3D
		check(visor.position.z < 0.0, "the front looks along the route (against z)")


func _motion(s: float, lateral: float, height: float, low_profile: bool) -> MotionState:
	var motion: MotionState = MotionState.new()
	motion.s = s
	motion.lateral = lateral
	motion.height = height
	motion.low_profile = low_profile
	return motion


## The world bounds of the body box without its visor.
func _body_bounds() -> AABB:
	var body: MeshInstance3D = _racer.get_node("Body") as MeshInstance3D
	return body.global_transform * body.mesh.get_aabb()
