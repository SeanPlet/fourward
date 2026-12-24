class_name FollowCameraAvoidance
extends RefCounted
## Collision avoidance of the follow camera (MASTER section 6; docs/TECHNICAL_PLAN.md TD-004
## item 4): Jolt serves the presentation here and nothing else (layer rule R8). No result of a
## query reaches the simulation.
##
## Each frame a sphere of `avoidance_radius_m` is cast from the focus point at the racer to the
## place where the camera model wants to stand, against the tier A colliders on
## `collision_mask`. The camera stands at the share of that line that the cast found free.
## The share drops at once, so the camera is never inside geometry, and it returns to 1 with
## `avoidance_release_rate` after the obstacle has passed. The camera moves along the line to
## the focus point and keeps its direction of view, so the focus point keeps its place in the
## picture.

var _config: FollowCameraConfig = null
var _shape: SphereShape3D = SphereShape3D.new()
var _query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
var _share: float = 1.0
var _free_share: float = 1.0


func _init(config: FollowCameraConfig) -> void:
	_config = config
	_query.shape = _shape
	_query.collide_with_bodies = true
	_query.collide_with_areas = false


## Forgets an obstacle: the camera stands at the full distance again.
func reset() -> void:
	_share = 1.0
	_free_share = 1.0


## The share of the line from the focus point to the wanted place at which the camera stands:
## 1 when nothing is in the way.
func get_share() -> float:
	return _share


## The share of that line that the last cast found free.
func get_free_share() -> float:
	return _free_share


## Where the camera stands this frame: on the line from `focus` to `wanted`, as far out as the
## colliders of `space` allow. `frame_seconds` is the time since the frame before; with `cut`
## the camera takes the free place at once, also outwards.
func resolve(space: PhysicsDirectSpaceState3D, focus: Vector3, wanted: Vector3,
		frame_seconds: float, cut: bool) -> Vector3:
	_shape.radius = _config.avoidance_radius_m
	_query.collision_mask = _config.collision_mask
	_query.transform = Transform3D(Basis.IDENTITY, focus)
	_query.motion = wanted - focus
	# The answer holds the share of the motion that is free, then the share at which the shape
	# touches; both are 1 when nothing is hit.
	var shares: PackedFloat32Array = space.cast_motion(_query)
	_free_share = clampf(shares[0], 0.0, 1.0) if shares.size() >= 1 else 1.0
	if cut or _free_share <= _share:
		_share = _free_share
	else:
		var seconds: float = frame_seconds if is_finite(frame_seconds) else 0.0
		_share = _free_share - (_free_share - _share) * exp(
				-_config.avoidance_release_rate * maxf(seconds, 0.0))
	return focus + (wanted - focus) * _share
