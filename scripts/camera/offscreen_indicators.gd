class_name OffscreenIndicators
extends RefCounted
## Where the offscreen indicator of a rival stands (MASTER section 6: "Other players naturally
## appear at varying distances; unobtrusive offscreen indicators"; 08 section 3: "On-screen
## indicator arrows for offscreen racers as needed"; task 02-flow-hud-feedback, TD-052 item 4).
## A pure function of the camera transform, the vertical field of view, the aspect ratio and the
## world point of the rival, with the arithmetic of `ViewProjection`: no node and no viewport.
##
## A rival whose point lies in front of the camera and inside the viewport has no indicator: it
## is in the view. One in front of the camera but outside the viewport gets an indicator where
## the line from the centre of the picture towards its place meets the inner rectangle `inset`
## from the edges. One behind the camera (a rival behind the racer, usually) gets an indicator on
## the bottom edge of that rectangle, on its side of the view axis. The HUD draws it
## (`HudOffscreenMarkers`); the race screen computes the places.

## How far below the centre of the picture a rival behind the camera is taken to lie, as a share
## of the height: far enough that its indicator always meets the bottom edge of the rectangle.
const BEHIND_DROP: float = 4.0
## A rival nearer than this behind the camera is taken at this distance, so that its side of the
## view axis does not swing at the plane of the camera.
const BEHIND_MIN_M: float = 1.0
## A direction shorter than this has no side; the indicator then points down.
const DIRECTION_EPSILON: float = 0.000001


## The indicator of one rival.
class Placement extends RefCounted:
	## True: the rival lies outside the view and its indicator is shown.
	var shown: bool = false
	## Where the indicator stands, as shares of the viewport (x from the left, y from the top).
	var position: Vector2 = Vector2.ZERO
	## The unit direction in the picture (pixels of equal width and height) from its centre
	## towards the rival: where the arrow of the indicator points.
	var direction: Vector2 = Vector2.ZERO
	## True: the rival lies behind the camera.
	var behind: bool = false


## The indicator of a rival at the world point `point` for a camera at `camera_transform` with the
## vertical field of view `vertical_fov_degrees` on a viewport of the aspect `aspect` (width
## divided by height). `inset` is the distance of the indicator rectangle from the edges, as
## shares of the width (x) and of the height (y), each below 0.5.
static func locate(camera_transform: Transform3D, vertical_fov_degrees: float, aspect: float,
		point: Vector3, inset: Vector2) -> Placement:
	var placement: Placement = Placement.new()
	var view: Transform3D = ViewProjection.view_of(camera_transform)
	var local: Vector3 = view * point
	var tan_half_fov: float = ViewProjection.tan_half(vertical_fov_degrees)
	var depth: float = -local.z
	var offset: Vector2 = Vector2.ZERO
	if depth > 0.0:
		var placed: Vector3 = ViewProjection.place(view, tan_half_fov, aspect, point)
		if ViewProjection.is_inside(placed):
			return placement
		offset = Vector2(placed.x - 0.5, placed.y - 0.5)
	else:
		placement.behind = true
		var reach: float = maxf(-depth, BEHIND_MIN_M) * tan_half_fov * aspect
		offset = Vector2(clampf(0.5 * local.x / reach, -0.5, 0.5), BEHIND_DROP)
	if offset.length_squared() < DIRECTION_EPSILON:
		offset = Vector2(0.0, BEHIND_DROP)
	placement.shown = true
	placement.position = edge_point(offset, inset)
	placement.direction = Vector2(offset.x * aspect, offset.y).normalized()
	return placement


## The point where the line from the centre of the picture along `offset` (shares) meets the
## rectangle `inset` from the edges.
static func edge_point(offset: Vector2, inset: Vector2) -> Vector2:
	var half: Vector2 = Vector2(0.5 - clampf(inset.x, 0.0, 0.49),
			0.5 - clampf(inset.y, 0.0, 0.49))
	var reach: float = INF
	if absf(offset.x) > DIRECTION_EPSILON:
		reach = half.x / absf(offset.x)
	if absf(offset.y) > DIRECTION_EPSILON:
		reach = minf(reach, half.y / absf(offset.y))
	if not is_finite(reach):
		return Vector2(0.5, 0.5 + half.y)
	return Vector2(0.5, 0.5) + offset * reach
