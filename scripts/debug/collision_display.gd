class_name CollisionDisplay
extends Node3D
## The read-only collision display of the debug module (docs/TECHNICAL_PLAN.md TD-014;
## docs/plans/PHASE_01.md section 4.4, "Debug tools"). It draws, as lines, the box of every
## collision proxy of the course and the racer volume that the collision uses.
##
## The boxes come from the proxy data and from nothing that is drawn: the display builds a
## `HazardField` of its own from `RaceCourse.build_proxies`, so a visual that does not match
## its proxy shows as a box beside the mesh. The racer volume comes from the movement tunables
## of the race and stands where the racer is drawn. The display reads the race screen through
## its accessors and holds no way to change a race (layer rules R6 and R9).
##
## The route display (MASTER 15; task 03-route-visuals-camera): the lines of `RouteLines` in the
## node `RouteLines`, one colour per kind: the centreline and the edges of every route, the two
## sides of every connector, every rail at the height of its profile and the frame of every gate
## of every route.

const COLOR_RACER: Color = Color(0.2, 1.0, 0.3)
const COLOR_FALLBACK: Color = Color(1.0, 1.0, 1.0)
const COLORS: Dictionary[StringName, Color] = {
	CollisionProxy.TAG_LOW: Color(1.0, 0.9, 0.1),
	CollisionProxy.TAG_OVERHEAD: Color(0.2, 0.95, 1.0),
	CollisionProxy.TAG_BLOCKS: Color(1.0, 0.25, 0.25),
	CourseVisuals.KIND_MOVING: Color(1.0, 0.35, 1.0),
	CourseVisuals.KIND_GAP: Color(1.0, 1.0, 1.0),
}
## The twelve edges of a box, as pairs of corner numbers: bit 0 of a corner number is the far
## end along the route, bit 1 the right side, bit 2 the top.
const BOX_EDGES: PackedInt32Array = [
	0, 1, 2, 3, 4, 5, 6, 7, 0, 2, 1, 3, 4, 6, 5, 7, 0, 4, 1, 5, 2, 6, 3, 7,
]
const VERTICES_PER_BOX: int = 24

var _course: RaceCourse = null
var _field: HazardField = null
var _proxies: Array[CollisionProxy] = []
var _screen: RaceScreen = null
var _material: StandardMaterial3D = null
var _static_instance: MeshInstance3D = null
var _route_instance: MeshInstance3D = null
var _route_lines: RouteLines = null
var _moving_instance: MeshInstance3D = null
var _moving_mesh: ImmediateMesh = null
var _static_count: int = 0
var _moving: PackedInt32Array = PackedInt32Array()
## The boxes that were drawn last, in track-local metres: per proxy id, and of the racer.
var _drawn_boxes: Dictionary[int, PackedFloat64Array] = {}
var _racer_box: PackedFloat64Array = PackedFloat64Array()


func _process(_delta: float) -> void:
	if visible:
		refresh()


## Builds the lines of a course for one tick rate. What a call before it built is removed.
func build(course: RaceCourse, simulation: SimulationConfig) -> void:
	for child: Node in get_children():
		remove_child(child)
		child.free()
	_course = course
	_proxies = course.build_proxies()
	_field = HazardField.new(_proxies, simulation)
	_drawn_boxes.clear()
	_racer_box = PackedFloat64Array()
	_moving = PackedInt32Array()
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.vertex_color_use_as_albedo = true
	_material.no_depth_test = true
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var vertices: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	_static_count = 0
	for index: int in _proxies.size():
		var proxy: CollisionProxy = _proxies[index]
		if proxy.schedule != null:
			_moving.append(index)
			continue
		var box: PackedFloat64Array = _field.box_at(index, 0)
		_drawn_boxes[proxy.id] = box
		var color: Color = COLORS.get(CourseVisuals.kind_of(proxy), COLOR_FALLBACK)
		for corner: Vector3 in _edge_points(proxy.route_id, box):
			vertices.append(corner)
			colors.append(color)
		_static_count += 1
	_static_instance = MeshInstance3D.new()
	_static_instance.name = "StaticBoxes"
	_static_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not vertices.is_empty():
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_COLOR] = colors
		var mesh: ArrayMesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
		mesh.surface_set_material(0, _material)
		_static_instance.mesh = mesh
	add_child(_static_instance)
	_add_route_lines()
	_moving_mesh = ImmediateMesh.new()
	_moving_instance = MeshInstance3D.new()
	_moving_instance.name = "MovingBoxes"
	_moving_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_moving_instance.mesh = _moving_mesh
	add_child(_moving_instance)
	refresh()


## The race screen whose race is shown, or null: the moving boxes then stand at race tick 0
## and no racer volume is drawn.
func watch(screen: RaceScreen) -> void:
	_screen = screen
	refresh()


## Draws the boxes that move and the racer volume for the frame that the screen shows.
## `_process` calls it while the display is visible.
func refresh() -> void:
	if _field == null:
		return
	_moving_mesh.clear_surfaces()
	_racer_box = PackedFloat64Array()
	var previous_tick: int = 0
	var current_tick: int = 0
	var fraction: float = 0.0
	var racer: RacerStandIn = null
	var params: MovementParams = null
	if _screen != null and is_instance_valid(_screen) and _screen.get_simulation() != null:
		var driver: SimulationDriver = _screen.get_driver()
		var previous: RaceState = driver.get_previous_state()
		var current: RaceState = driver.get_current_state()
		previous_tick = previous.tick - previous.start_tick
		current_tick = current.tick - current.start_tick
		fraction = clampf(driver.get_interpolation_fraction(), 0.0, 1.0)
		racer = _screen.get_racer()
		params = _screen.get_simulation().get_params()
	if _moving.is_empty() and racer == null:
		return
	_moving_mesh.surface_begin(Mesh.PRIMITIVE_LINES, _material)
	for index: int in _moving:
		var proxy: CollisionProxy = _proxies[index]
		var box: PackedFloat64Array = PackedFloat64Array()
		for bound: int in HazardField.BOUND_COUNT:
			box.append(lerpf(_field.bound_at(index, bound, previous_tick),
					_field.bound_at(index, bound, current_tick), fraction))
		_drawn_boxes[proxy.id] = box
		_add_lines(proxy.route_id, box, COLORS.get(CourseVisuals.kind_of(proxy), COLOR_FALLBACK))
	if racer != null and params != null:
		var bottom: float = racer.get_drawn_height()
		_racer_box = PackedFloat64Array([
			racer.get_drawn_s() - 0.5 * params.racer_length,
			racer.get_drawn_s() + 0.5 * params.racer_length,
			racer.get_drawn_lateral() - 0.5 * params.racer_width,
			racer.get_drawn_lateral() + 0.5 * params.racer_width,
			bottom,
			bottom + params.body_height(racer.is_drawn_low()),
		])
		_add_lines(racer.get_drawn_route(), _racer_box, COLOR_RACER)
	_moving_mesh.surface_end()


## The number of proxies that stand still, and of those on a schedule.
func static_box_count() -> int:
	return _static_count


func moving_box_count() -> int:
	return _moving.size()


## The number of line vertices of the boxes that stand still: 24 per box.
func static_vertex_count() -> int:
	if _static_instance == null or _static_instance.mesh == null:
		return 0
	var arrays: Array = _static_instance.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	return vertices.size()


## The world bounds of the lines of the boxes that stand still.
func static_bounds() -> AABB:
	if _static_instance == null or _static_instance.mesh == null:
		return AABB()
	return _static_instance.global_transform * _static_instance.mesh.get_aabb()


## The box of a proxy as it was drawn last, in the order of the bounds of `HazardField`
## (track-local metres); empty for an id that the course does not have.
func drawn_box(proxy_id: int) -> PackedFloat64Array:
	return _drawn_boxes.get(proxy_id, PackedFloat64Array())


## The racer volume as it was drawn last, in the same order; empty while no race is watched.
func drawn_racer_box() -> PackedFloat64Array:
	return _racer_box


## The segment end points of one kind of the route display (`RouteLines.KINDS`), in the world.
func route_lines(kind: StringName) -> PackedVector3Array:
	return _route_lines.lines_of(kind) if _route_lines != null else PackedVector3Array()


## The line vertices of the node `RouteLines`: those of every kind, in the order of the kinds.
func route_vertex_count() -> int:
	if _route_instance == null or _route_instance.mesh == null:
		return 0
	var arrays: Array = _route_instance.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	return vertices.size()


## The route display: one line mesh of every kind of `RouteLines`, each in its colour.
func _add_route_lines() -> void:
	_route_lines = RouteLines.new()
	_route_lines.build(_course)
	var vertices: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	for kind: StringName in RouteLines.KINDS:
		var points: PackedVector3Array = _route_lines.lines_of(kind)
		vertices.append_array(points)
		var color: Color = RouteLines.COLORS[kind]
		for index: int in points.size():
			colors.append(color)
	_route_instance = MeshInstance3D.new()
	_route_instance.name = "RouteLines"
	_route_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not vertices.is_empty():
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_COLOR] = colors
		var mesh: ArrayMesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
		mesh.surface_set_material(0, _material)
		_route_instance.mesh = mesh
	add_child(_route_instance)


func _add_lines(route_id: int, box: PackedFloat64Array, color: Color) -> void:
	for corner: Vector3 in _edge_points(route_id, box):
		_moving_mesh.surface_set_color(color)
		_moving_mesh.surface_add_vertex(corner)


## The 24 end points of the twelve edges of a box, in world coordinates.
func _edge_points(route_id: int, box: PackedFloat64Array) -> PackedVector3Array:
	var corners: PackedVector3Array = PackedVector3Array()
	for corner: int in 8:
		corners.append(_course.to_world(route_id,
				box[HazardField.S_MAX] if (corner & 1) != 0 else box[HazardField.S_MIN],
				box[HazardField.LATERAL_MAX] if (corner & 2) != 0
				else box[HazardField.LATERAL_MIN],
				box[HazardField.HEIGHT_MAX] if (corner & 4) != 0
				else box[HazardField.HEIGHT_MIN]))
	var points: PackedVector3Array = PackedVector3Array()
	for corner: int in BOX_EDGES:
		points.append(corners[corner])
	return points
