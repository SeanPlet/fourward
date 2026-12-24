class_name RacerStandIn
extends Node3D
## Temporary stand-in of a racer for the greybox race (docs/ARCHITECTURE.md section 2.3, "Racer
## visual"): the racer volume of the movement tunables as a box, as wide, long and high as the
## volume that the collision uses, and as low as that volume in a slide. Task
## `01-racer-placeholder` replaces it by a figure on a rig.
##
## It is drawn from simulation state and never the other way round (01): `show_motion` takes
## the states of the last two ticks and the interpolation fraction of the driver. The world
## position comes from the centreline function of the course and from nothing else.

const BODY_COLOR: Color = Color(0.1, 0.85, 0.8)
const VISOR_COLOR: Color = Color(0.05, 0.08, 0.12)
## The visor marks the front: its height, its depth, and how far below the top it sits, as
## shares of the standing height.
const VISOR_HEIGHT_SHARE: float = 0.1
const VISOR_DEPTH_M: float = 0.06
const VISOR_DROP_SHARE: float = 0.12

var _body: MeshInstance3D = null
var _standing_height: float = 1.8
var _sliding_height: float = 0.7
## What was drawn last, in track-local coordinates.
var _route_id: int = 0
var _s: float = 0.0
var _lateral: float = 0.0
var _height: float = 0.0
var _low_profile: bool = false


## Builds the box from the racer volume of a race (`RaceSimulation.get_params`).
func configure(params: MovementParams) -> void:
	if _body != null:
		remove_child(_body)
		_body.free()
	_standing_height = params.standing_height
	_sliding_height = params.sliding_height
	var body_mesh: BoxMesh = BoxMesh.new()
	body_mesh.size = Vector3(params.racer_width, params.standing_height, params.racer_length)
	var body_material: StandardMaterial3D = StandardMaterial3D.new()
	body_material.albedo_color = BODY_COLOR
	body_mesh.material = body_material
	_body = MeshInstance3D.new()
	_body.name = "Body"
	_body.mesh = body_mesh
	add_child(_body)
	var visor_mesh: BoxMesh = BoxMesh.new()
	visor_mesh.size = Vector3(params.racer_width * 0.8,
			params.standing_height * VISOR_HEIGHT_SHARE, VISOR_DEPTH_M)
	var visor_material: StandardMaterial3D = StandardMaterial3D.new()
	visor_material.albedo_color = VISOR_COLOR
	visor_mesh.material = visor_material
	var visor: MeshInstance3D = MeshInstance3D.new()
	visor.name = "Visor"
	visor.mesh = visor_mesh
	# The front of the racer looks along the route: against the z axis of the centreline frame.
	visor.position = Vector3(0.0, params.standing_height * (0.5 - VISOR_DROP_SHARE),
			-0.5 * (params.racer_length + VISOR_DEPTH_M))
	_body.add_child(visor)
	_apply_profile(false)


## Draws the racer between the motion of the tick before the last one and of the last one.
## A racer that was put back along the route (a recovery anchor) is not drawn on the way back:
## it appears at its new place.
func show_motion(course: RaceCourse, previous: MotionState, current: MotionState,
		fraction: float) -> void:
	var weight: float = clampf(fraction, 0.0, 1.0)
	if current.route_id != previous.route_id or current.s < previous.s:
		weight = 1.0
	_route_id = current.route_id
	_s = lerpf(previous.s, current.s, weight)
	_lateral = lerpf(previous.lateral, current.lateral, weight)
	_height = lerpf(previous.height, current.height, weight)
	var low_profile: bool = current.low_profile if weight >= 0.5 else previous.low_profile
	if low_profile != _low_profile:
		_apply_profile(low_profile)
	var frame: Transform3D = course.centerline_transform(_route_id, _s)
	transform = Transform3D(frame.basis, course.to_world(_route_id, _s, _lateral, _height))


## Where the racer was drawn last: route, metres along it, metres from its centreline, metres
## above its surface.
func get_drawn_route() -> int:
	return _route_id


func get_drawn_s() -> float:
	return _s


func get_drawn_lateral() -> float:
	return _lateral


func get_drawn_height() -> float:
	return _height


## True while the box has its sliding height.
func is_drawn_low() -> bool:
	return _low_profile


## The height of the box as it is drawn.
func get_drawn_body_height() -> float:
	return _sliding_height if _low_profile else _standing_height


func _apply_profile(low_profile: bool) -> void:
	_low_profile = low_profile
	if _body == null:
		return
	var body_height: float = get_drawn_body_height()
	_body.scale = Vector3(1.0, body_height / _standing_height, 1.0)
	_body.position = Vector3(0.0, 0.5 * body_height, 0.0)
