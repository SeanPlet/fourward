extends "res://tests/harness/suite.gd"
## The simple chase camera of the greybox race (scripts/camera/chase_camera.gd). It is a
## stand-in: task `01-follow-camera` replaces it and brings the view measurements of
## docs/plans/PHASE_01.md section 4.3. What is fixed here is small: its four values start
## inside the ranges of MASTER 6, it stands behind and above the drawn racer through the
## centreline function, and it has no state of its own.

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const TOLERANCE: float = 0.0001
## The racer volume of the movement tunables is 1.8 m high (tests/data pins the value); the
## camera test needs only a height that a standing racer does not exceed.
const RACER_TOP_M: float = 1.8

var _course: RaceCourse = null
var _camera: ChaseCamera = null


func set_up() -> void:
	_course = load(COURSE_PATH) as RaceCourse
	_camera = ChaseCamera.new()
	scene_tree().root.add_child(_camera)


func tear_down() -> void:
	if _camera != null:
		_camera.free()
		_camera = null


func test_the_four_values_start_inside_the_ranges_of_master_6() -> void:
	check(_camera.distance_behind_m >= 7.0 and _camera.distance_behind_m <= 9.0,
			"7 to 9 m behind: %s" % _camera.distance_behind_m)
	check(_camera.height_above_m >= 4.0 and _camera.height_above_m <= 5.0,
			"4 to 5 m above: %s" % _camera.height_above_m)
	check(_camera.vertical_fov_degrees >= 60.0 and _camera.vertical_fov_degrees <= 65.0,
			"vertical field of view 60 to 65 degrees: %s" % _camera.vertical_fov_degrees)
	check(_camera.pitch_down_degrees >= 15.0 and _camera.pitch_down_degrees <= 22.0,
			"pitch 15 to 22 degrees down: %s" % _camera.pitch_down_degrees)
	check_eq(_camera.keep_aspect, Camera3D.KEEP_HEIGHT, "the field of view is the vertical one")
	check_near(_camera.fov, _camera.vertical_fov_degrees, TOLERANCE, "field of view of the node")
	# The four values are data of the node: the editor and a scene file can hold them.
	var stored: PackedStringArray = PackedStringArray()
	for property: Dictionary in _camera.get_property_list():
		if (int(property["usage"]) & PROPERTY_USAGE_STORAGE) != 0:
			stored.append(str(property["name"]))
	for value_name: String in ["distance_behind_m", "height_above_m", "vertical_fov_degrees",
			"pitch_down_degrees"]:
		check(stored.has(value_name), "%s is a stored property" % value_name)


func test_the_camera_stands_behind_and_above_the_racer_and_looks_down_the_route() -> void:
	for lateral: float in [0.0, -4.4, 4.4]:
		_camera.follow(_course, 0, 100.0, lateral)
		var wanted: Vector3 = _course.to_world(0, 100.0 - _camera.distance_behind_m, lateral,
				_camera.height_above_m)
		check(_camera.global_position.is_equal_approx(wanted),
				"position behind a racer %s m from the centreline: %s, wanted %s"
				% [lateral, _camera.global_position, wanted])
	var frame: Transform3D = _course.centerline_transform(0, 100.0)
	var forward: Vector3 = -_camera.global_transform.basis.z
	var along: Vector3 = -frame.basis.z
	var pitch: float = rad_to_deg(asin(clampf(-forward.dot(frame.basis.y), -1.0, 1.0)))
	check_near(pitch, _camera.pitch_down_degrees, 0.001, "pitch down in degrees")
	check(forward.dot(along) > 0.9, "the camera looks along the route")
	check_near(forward.dot(frame.basis.x), 0.0, TOLERANCE, "the camera does not look sideways")
	check_near(_camera.global_transform.basis.x.dot(frame.basis.y), 0.0, TOLERANCE, "no roll")


func test_the_racer_and_the_track_ahead_lie_inside_the_vertical_field_of_view() -> void:
	_camera.follow(_course, 0, 200.0, 0.0)
	var half_fov: float = 0.5 * _camera.vertical_fov_degrees
	var points: Dictionary[String, Vector3] = {
		"the feet of the racer": _course.to_world(0, 200.0, 0.0, 0.0),
		"the head of the racer": _course.to_world(0, 200.0, 0.0, RACER_TOP_M),
		"the track 10 m ahead": _course.to_world(0, 210.0, 0.0, 0.0),
		"the track 80 m ahead": _course.to_world(0, 280.0, 0.0, 0.0),
	}
	for what: String in points:
		var local: Vector3 = _camera.global_transform.affine_inverse() * points[what]
		check(local.z < 0.0, "%s lies in front of the camera" % what)
		var angle: float = rad_to_deg(atan2(local.y, -local.z))
		check(absf(angle) < half_fov, "%s lies %s degrees from the view axis, inside %s"
				% [what, angle, half_fov])


func test_the_view_depends_on_the_drawn_position_alone() -> void:
	_camera.follow(_course, 0, 50.0, 2.2)
	var first: Transform3D = _camera.global_transform
	_camera.follow(_course, 0, 300.0, -2.2)
	check(not _camera.global_transform.is_equal_approx(first), "another position, another view")
	_camera.follow(_course, 0, 50.0, 2.2)
	check(_camera.global_transform.is_equal_approx(first), "the same position, the same view")
	# A changed value is used by the next call: the values are read, not copied.
	_camera.distance_behind_m = 7.0
	_camera.vertical_fov_degrees = 60.0
	_camera.follow(_course, 0, 50.0, 2.2)
	check_near(_camera.global_position.distance_to(first.origin), 1.0, TOLERANCE,
			"one metre closer after the distance changed from 8 to 7")
	check_near(_camera.fov, 60.0, TOLERANCE, "field of view after the value changed")
