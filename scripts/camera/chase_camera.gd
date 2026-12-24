class_name ChaseCamera
extends Camera3D
## The simple chase camera of the greybox race: rigid, behind and above the racer, pitched
## down. Its four values start inside the ranges of MASTER 6 (7 to 9 m behind, 4 to 5 m above,
## vertical field of view 60 to 65 degrees, pitch 15 to 22 degrees down). Task
## `01-follow-camera` replaces it by the follow camera with smoothing, look-ahead rules and
## collision avoidance; nothing here is tuned.
##
## It follows the drawn position of the racer along and across the route and stays at the
## height of the route surface, so a jump or a slide does not move it. It has no state of its
## own and takes no frame time: the same racer position gives the same view.

@export_range(7.0, 9.0, 0.1) var distance_behind_m: float = 8.0
@export_range(4.0, 5.0, 0.1) var height_above_m: float = 4.5
@export_range(60.0, 65.0, 0.5) var vertical_fov_degrees: float = 62.0
@export_range(15.0, 22.0, 0.5) var pitch_down_degrees: float = 18.0


func _init() -> void:
	keep_aspect = Camera3D.KEEP_HEIGHT
	fov = vertical_fov_degrees
	near = 0.1
	far = 1200.0


## Puts the camera behind a racer that is drawn at `s` metres along the route and `lateral`
## metres from its centreline. The world position comes from the centreline function alone.
func follow(course: RaceCourse, route_id: int, s: float, lateral: float) -> void:
	fov = vertical_fov_degrees
	var frame: Transform3D = course.centerline_transform(route_id, s - distance_behind_m)
	var origin: Vector3 = (frame.origin + frame.basis.x * lateral
			+ frame.basis.y * height_above_m)
	# The camera looks against its own z axis, which is the direction of travel of the frame.
	var pitched: Basis = frame.basis * Basis(Vector3.RIGHT, -deg_to_rad(pitch_down_degrees))
	transform = Transform3D(pitched, origin)
