class_name ViewProjection
extends RefCounted
## Where a point of the world lies in the picture of a perspective camera that keeps its
## vertical field of view (`Camera3D.KEEP_HEIGHT`), computed from the camera transform, the
## field of view and the aspect ratio alone: no node and no viewport is needed, so the view
## tests of docs/plans/PHASE_01.md section 4.3 measure the camera model directly, and a capture
## fixture can write where the racer and the horizon lie in its picture.
##
## A point is given as shares of the viewport: x from the left edge (0) to the right edge (1),
## y from the top edge (0) to the bottom edge (1), and the depth in metres along the view
## axis. A point with a depth of zero or less lies behind the camera and is not in the picture.

## The x and y of a point that is not in front of the camera.
const BEHIND: float = INF


## The inverse of a camera transform: computed once per frame, then used for every point.
static func view_of(camera_transform: Transform3D) -> Transform3D:
	return camera_transform.affine_inverse()


## The tangent of half a vertical field of view that is given in degrees.
static func tan_half(vertical_fov_degrees: float) -> float:
	return tan(deg_to_rad(0.5 * vertical_fov_degrees))


## The place of a world point in the picture: (x share, y share from the top, depth).
## `view` is `view_of(camera transform)`, `tan_half_fov` is `tan_half(field of view)` and
## `aspect` the width of the viewport divided by its height.
static func place(view: Transform3D, tan_half_fov: float, aspect: float,
		point: Vector3) -> Vector3:
	var local: Vector3 = view * point
	var depth: float = -local.z
	if depth <= 0.0:
		return Vector3(BEHIND, BEHIND, depth)
	var half_height: float = depth * tan_half_fov
	return Vector3(0.5 + 0.5 * local.x / (half_height * aspect),
			0.5 - 0.5 * local.y / half_height, depth)


## The same for one point, from the camera transform and the field of view in degrees.
static func place_from(camera_transform: Transform3D, vertical_fov_degrees: float,
		aspect: float, point: Vector3) -> Vector3:
	return place(view_of(camera_transform), tan_half(vertical_fov_degrees), aspect, point)


## True if a place lies in front of the camera and inside the viewport, at least `margin_x`
## from its left and right edge and `margin_y` from its top and bottom edge (shares).
static func is_inside(placed: Vector3, margin_x: float = 0.0, margin_y: float = 0.0) -> bool:
	return (placed.z > 0.0 and placed.x >= margin_x and placed.x <= 1.0 - margin_x
			and placed.y >= margin_y and placed.y <= 1.0 - margin_y)


## The y share of the horizon of a level route for a camera that is pitched down by
## `pitch_down_degrees` and not rolled.
static func horizon_y(pitch_down_degrees: float, vertical_fov_degrees: float) -> float:
	return 0.5 - 0.5 * tan(deg_to_rad(pitch_down_degrees)) / tan_half(vertical_fov_degrees)
