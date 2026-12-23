extends SceneTree
## Evidence probe of task 00-renderer-selection: which rendering capabilities that the approved
## look and 09 name can be SEEN to work on the rendering method and driver of this run?
##
## Each test builds a small scene, draws it, reads the root viewport back and judges pixels or
## engine counters. Every test has a control, so that a broken set-up reads as `inconclusive`
## and not as a missing capability. Engine warnings and errors are collected per test.
## It writes `probe/<name>.json` and one contact sheet `probe/<name>.png` (tiles of 320x180 in
## the order of the `tile` numbers, six per row) and prints one `CAP` line per test.
## It reads nothing outside the project. Run it rendered, once per candidate (COMMANDS.md).

const EV: String = "res://development/autonomy/evidence/00-renderer-selection"
const CANDIDATES: Dictionary = {
	"forward_plus_d3d12": ["forward_plus", "d3d12"],
	"mobile_d3d12": ["mobile", "d3d12"],
	"forward_plus_vulkan": ["forward_plus", "vulkan"],
	"compatibility_opengl": ["gl_compatibility", "opengl3"],
}
const TILE: Vector2i = Vector2i(320, 180)
const SHEET_COLUMNS: int = 6
const SETTLE_FRAMES: int = 8
const LONG_SETTLE_FRAMES: int = 40
## A pixel counts as blended when its red value lies between these two 8-bit values.
const BLENDED_MIN: int = 12
const BLENDED_MAX: int = 243
const BANDED_SHADER: String = """
shader_type spatial;

void fragment() {
	ALBEDO = vec3(1.0);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float lambert = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float band = floor(lambert * 3.0 + 0.5) / 3.0;
	DIFFUSE_LIGHT += vec3(band) * ATTENUATION * LIGHT_COLOR / PI;
}
"""


class ProbeLogger extends Logger:
	var _mutex: Mutex = Mutex.new()
	var _lines: PackedStringArray = PackedStringArray()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		var label: String = "error"
		if error_type == ERROR_TYPE_WARNING:
			label = "warning"
		elif error_type == ERROR_TYPE_SCRIPT:
			label = "script error"
		elif error_type == ERROR_TYPE_SHADER:
			label = "shader error"
		var text: String = rationale if rationale != "" else code
		_mutex.lock()
		_lines.append("%s: %s (%s, %s:%d)" % [label, text, function, file, line])
		_mutex.unlock()

	func drain() -> PackedStringArray:
		_mutex.lock()
		var drained: PackedStringArray = _lines.duplicate()
		_lines.clear()
		_mutex.unlock()
		return drained


var _name: String = ""
var _logger: ProbeLogger = ProbeLogger.new()
var _world: WorldEnvironment = WorldEnvironment.new()
var _environment: Environment = null
var _camera: Camera3D = Camera3D.new()
var _holder: Node3D = null
var _records: Array[Dictionary] = []
var _tiles: Array[Image] = []
var _calibrated: bool = false
var _baseline_blended: int = 0


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--name="):
			_name = argument.trim_prefix("--name=")
	root.add_child(_world)
	root.add_child(_camera)
	_camera.make_current()
	OS.add_logger(_logger)
	_probe()


func _probe() -> void:
	await process_frame
	await process_frame
	var method: String = RenderingServer.get_current_rendering_method()
	var driver: String = RenderingServer.get_current_rendering_driver_name()
	print("CAPABILITY_PROBE_BEGIN name=%s method=%s driver=%s display=%s window=%dx%d" % [
			_name, method, driver, DisplayServer.get_name(), root.size.x, root.size.y])
	var problem: String = ""
	if not CANDIDATES.has(_name):
		problem = "--name is missing or is not one of the four candidates"
	elif CANDIDATES[_name][0] != method or CANDIDATES[_name][1] != driver:
		problem = "the run is %s/%s, which is not the candidate %s" % [method, driver, _name]
	elif DisplayServer.get_name() == "headless":
		problem = "headless display server: nothing is rendered"
	elif not DisplayServer.window_can_draw():
		problem = "the window cannot draw (a locked desktop or a minimised window?)"
	if problem != "":
		print("CAPABILITY_PROBE_FAILED %s" % problem)
		OS.remove_logger(_logger)
		quit(1)
		return
	await _test_calibration()
	await _test_anti_aliasing()
	await _test_directional_shadow()
	await _test_glow()
	await _test_multimesh()
	await _test_visibility_ranges()
	await _test_mesh_lod()
	await _test_occlusion_culling()
	await _test_lightmap_display()
	await _test_custom_shader()
	await _test_emissive_sign()
	await _test_particles()
	await _test_resolution_scaling()
	await _test_ssao()
	await _test_depth_fog()
	var bake: Dictionary = _report_bake()
	_write_outputs(method, driver, bake)
	OS.remove_logger(_logger)
	quit(0)


# --- shared helpers -------------------------------------------------------------------------


## Frees the scene of the last test and puts viewport, environment and camera back to a known
## state: black background, no ambient light, linear tone mapping, camera 10 m in front of the
## origin with a vertical field of view of 50 degrees.
func _reset() -> void:
	if _holder != null:
		_holder.queue_free()
	_holder = Node3D.new()
	root.add_child(_holder)
	root.msaa_3d = Viewport.MSAA_DISABLED
	root.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	root.use_taa = false
	root.use_debanding = false
	root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	root.scaling_3d_scale = 1.0
	root.use_occlusion_culling = false
	root.mesh_lod_threshold = 1.0
	_environment = Environment.new()
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = Color.BLACK
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	_environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_world.environment = _environment
	_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	_camera.fov = 50.0
	_camera.near = 0.05
	_camera.far = 300.0
	_camera.look_at_from_position(Vector3(0.0, 0.0, 10.0), Vector3.ZERO, Vector3.UP)
	await process_frame
	await process_frame
	for line: String in _logger.drain():
		print("CAP_MESSAGE between-tests %s" % line)


## Lets some frames pass, waits for the end of a drawn frame and returns the root viewport.
func _shot(frames: int = SETTLE_FRAMES) -> Image:
	for index: int in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty():
		image = Image.create_empty(TILE.x, TILE.y, false, Image.FORMAT_RGBA8)
	image.convert(Image.FORMAT_RGBA8)
	return image


## Pixel of a world point, computed from the camera transform and its field of view alone, so
## that it does not depend on how the engine reports the size of a stretched root viewport.
func _pixel_of(image: Image, point: Vector3) -> Vector2i:
	var local: Vector3 = _camera.global_transform.affine_inverse() * point
	var width: float = float(image.get_width())
	var height: float = float(image.get_height())
	var half: float = tan(deg_to_rad(_camera.fov) * 0.5) * maxf(-local.z, 0.0001)
	var x: float = (local.x / (half * width / height) * 0.5 + 0.5) * width
	var y: float = (0.5 - local.y / half * 0.5) * height
	return Vector2i(clampi(floori(x), 0, image.get_width() - 1),
			clampi(floori(y), 0, image.get_height() - 1))


## Mean colour of the block of (2 * radius + 1) squared pixels around a pixel.
func _mean(image: Image, centre: Vector2i, radius: int = 1) -> Color:
	var sum: Color = Color(0.0, 0.0, 0.0, 0.0)
	var count: int = 0
	for y: int in range(centre.y - radius, centre.y + radius + 1):
		for x: int in range(centre.x - radius, centre.x + radius + 1):
			if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
				continue
			sum += image.get_pixel(x, y)
			count += 1
	return sum / float(maxi(count, 1))


func _at(image: Image, point: Vector3) -> Color:
	return _mean(image, _pixel_of(image, point))


func _lum(color: Color) -> float:
	return 0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b


func _text(value: Variant) -> String:
	if value is float:
		return "%.3f" % value
	return str(value)


func _unshaded(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


## A lit material that shows nothing but its emission: black albedo, no specular.
func _emissive(color: Color, energy: float) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color.BLACK
	material.metallic_specular = 0.0
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


func _box(position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	_holder.add_child(instance)
	return instance


## A flat quad that faces the camera of `_reset` (no side faces that perspective could show).
func _quad(position: Vector3, size: Vector2, material: Material) -> MeshInstance3D:
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	_holder.add_child(instance)
	return instance


func _ground() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(30.0, 30.0)
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.mesh = plane
	ground.material_override = StandardMaterial3D.new()
	_holder.add_child(ground)


## Stores one result, its tile for the contact sheet and the engine messages since the last
## result. `crop_centre` selects a 1:1 crop instead of the reduced whole frame.
func _record(test: String, variant: String, verdict: String, numbers: Dictionary, image: Image,
		crop_centre: Vector2i = Vector2i(-1, -1)) -> void:
	var messages: PackedStringArray = _logger.drain()
	if not _calibrated and test != "calibration":
		verdict = "inconclusive"
		numbers["note"] = "the calibration test failed"
	var tile: Image = Image.create_empty(TILE.x, TILE.y, false, Image.FORMAT_RGBA8)
	if image.get_width() >= TILE.x and image.get_height() >= TILE.y:
		if crop_centre.x < 0:
			tile.copy_from(image)
			tile.resize(TILE.x, TILE.y, Image.INTERPOLATE_BILINEAR)
		else:
			var origin: Vector2i = Vector2i(
					clampi(crop_centre.x - TILE.x / 2, 0, image.get_width() - TILE.x),
					clampi(crop_centre.y - TILE.y / 2, 0, image.get_height() - TILE.y))
			tile = image.get_region(Rect2i(origin, TILE))
	_tiles.append(tile)
	var parts: PackedStringArray = PackedStringArray()
	for key: String in numbers:
		parts.append("%s=%s" % [key, _text(numbers[key])])
	print("CAP %s/%s verdict=%s %s messages=%d tile=%d" % [
			test, variant, verdict, " ".join(parts), messages.size(), _tiles.size() - 1])
	for message: String in messages:
		print("CAP_MESSAGE %s/%s %s" % [test, variant, message])
	_records.append({"test": test, "variant": variant, "verdict": verdict, "numbers": numbers,
			"messages": Array(messages), "tile": _tiles.size() - 1})


## The white quad with slanted edges on black that the anti-aliasing and the resolution-scaling
## tests look at. Returns its upper right corner.
func _edge_scene() -> Vector3:
	var quad: MeshInstance3D = _quad(Vector3.ZERO, Vector2(5.0, 5.0), _unshaded(Color.WHITE))
	quad.rotation_degrees = Vector3(0.0, 0.0, 17.0)
	return quad.transform * Vector3(2.5, 2.5, 0.0)


## Number of pixels that are neither black nor white, and the number of distinct grey levels
## among them (values at most 3 apart count as one level).
func _edge_stats(image: Image) -> Dictionary:
	var data: PackedByteArray = image.get_data()
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(256)
	seen.fill(0)
	var blended: int = 0
	var index: int = 0
	var end: int = data.size()
	while index < end:
		var value: int = data[index]
		if value > BLENDED_MIN and value < BLENDED_MAX:
			blended += 1
			seen[value] = 1
		index += 4
	var levels: int = 0
	var previous: int = -10
	for value: int in 256:
		if seen[value] == 1:
			if value - previous > 3:
				levels += 1
			previous = value
	return {"blended": blended, "levels": levels}


## Number of pixels whose red value differs by more than 24 of 255 between two pictures.
func _count_different(first: Image, second: Image) -> int:
	var a: PackedByteArray = first.get_data()
	var b: PackedByteArray = second.get_data()
	if a.size() != b.size():
		return -1
	var count: int = 0
	var index: int = 0
	var end: int = a.size()
	while index < end:
		if absi(a[index] - b[index]) > 24:
			count += 1
		index += 4
	return count


## Number of pixels of a rectangle that are brighter than half.
func _count_bright(image: Image, from: Vector2i, to: Vector2i) -> int:
	var count: int = 0
	for y: int in range(mini(from.y, to.y), maxi(from.y, to.y) + 1):
		for x: int in range(mini(from.x, to.x), maxi(from.x, to.x) + 1):
			if _lum(image.get_pixel(x, y)) > 0.5:
				count += 1
	return count


## Number of distinct 8-bit red values on the pixel row between two world points. A smooth
## gradient has many, a banded one a few.
func _distinct_values_on_row(image: Image, from: Vector3, to: Vector3) -> int:
	var first: Vector2i = _pixel_of(image, from)
	var last: Vector2i = _pixel_of(image, to)
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(256)
	seen.fill(0)
	for x: int in range(first.x, last.x + 1):
		seen[image.get_pixel(x, first.y).r8] = 1
	var distinct: int = 0
	for value: int in 256:
		if seen[value] == 1:
			distinct += 1
	return distinct


## Darkest pixel of the rectangle between the pixels of two world points.
func _darkest(image: Image, from: Vector3, to: Vector3) -> float:
	var first: Vector2i = _pixel_of(image, from)
	var last: Vector2i = _pixel_of(image, to)
	var darkest: float = 1.0
	for y: int in range(mini(first.y, last.y), maxi(first.y, last.y) + 1):
		for x: int in range(mini(first.x, last.x), maxi(first.x, last.x) + 1):
			darkest = minf(darkest, _lum(image.get_pixel(x, y)))
	return darkest


# --- tests ----------------------------------------------------------------------------------


## Four white markers at known places: shows that `_pixel_of` finds a world point in the
## picture. Every later verdict depends on it.
func _test_calibration() -> void:
	await _reset()
	var points: Array[Vector3] = [Vector3(-4.0, 2.0, 0.0), Vector3(4.0, 2.0, 0.0),
			Vector3(-4.0, -2.0, 0.0), Vector3(4.0, -2.0, 0.0)]
	for point: Vector3 in points:
		_quad(point, Vector2(0.5, 0.5), _unshaded(Color.WHITE))
	var image: Image = await _shot()
	var hits: int = 0
	for point: Vector3 in points:
		if _lum(_at(image, point)) > 0.9:
			hits += 1
	var centre: float = _lum(_at(image, Vector3.ZERO))
	var beside: float = _lum(_at(image, Vector3(-4.6, 2.0, 0.0)))
	_calibrated = hits == points.size() and centre < 0.05 and beside < 0.05
	var mine: Vector2i = _pixel_of(image, points[0])
	var engine: Vector2 = _camera.unproject_position(points[0])
	var visible: Rect2 = root.get_visible_rect()
	_record("calibration", "four_markers", "works" if _calibrated else "inconclusive", {
		"markers_found": hits, "markers": points.size(), "centre_lum": centre,
		"beside_marker_lum": beside,
		"image": "%dx%d" % [image.get_width(), image.get_height()],
		"window": "%dx%d" % [root.size.x, root.size.y],
		"visible_rect": "%dx%d" % [roundi(visible.size.x), roundi(visible.size.y)],
		"marker0_pixel": "%d,%d" % [mine.x, mine.y],
		"marker0_unproject_position": "%.1f,%.1f" % [engine.x, engine.y],
	}, image)


## Anti-aliasing: a slanted white edge on black has no blended pixel without anti-aliasing.
## MSAA gives one, three or seven grey levels (2x, 4x, 8x); FXAA, SMAA and TAA give many.
func _test_anti_aliasing() -> void:
	var variants: Array[Array] = [
		["control_off", Viewport.MSAA_DISABLED, Viewport.SCREEN_SPACE_AA_DISABLED, false],
		["msaa_2x", Viewport.MSAA_2X, Viewport.SCREEN_SPACE_AA_DISABLED, false],
		["msaa_4x", Viewport.MSAA_4X, Viewport.SCREEN_SPACE_AA_DISABLED, false],
		["msaa_8x", Viewport.MSAA_8X, Viewport.SCREEN_SPACE_AA_DISABLED, false],
		["fxaa", Viewport.MSAA_DISABLED, Viewport.SCREEN_SPACE_AA_FXAA, false],
		["smaa", Viewport.MSAA_DISABLED, Viewport.SCREEN_SPACE_AA_SMAA, false],
		["taa", Viewport.MSAA_DISABLED, Viewport.SCREEN_SPACE_AA_DISABLED, true],
	]
	for variant: Array in variants:
		await _reset()
		var corner: Vector3 = _edge_scene()
		root.msaa_3d = variant[1]
		root.screen_space_aa = variant[2]
		root.use_taa = variant[3]
		var image: Image = await _shot(LONG_SETTLE_FRAMES if variant[3] else SETTLE_FRAMES)
		var stats: Dictionary = _edge_stats(image)
		var blended: int = stats["blended"]
		var verdict: String = "no_effect"
		if variant[0] == "control_off":
			_baseline_blended = blended
			verdict = "works" if blended <= 2 else "inconclusive"
		elif blended >= _baseline_blended + 50:
			verdict = "works"
		_record("anti_aliasing", variant[0], verdict, {
			"blended_pixels": blended, "grey_levels": stats["levels"],
			"read_back_msaa_ssaa_taa": "%d/%d/%s" % [
					root.msaa_3d, root.screen_space_aa, str(root.use_taa)],
		}, image, _pixel_of(image, corner))


## Directional shadow: a plate above a lit ground. The ground point under the plate (along the
## light) is dark with the shadow on and as bright as open ground with the shadow off.
func _test_directional_shadow() -> void:
	var variants: Array[Array] = [
		["control_shadow_off", false, DirectionalLight3D.SHADOW_ORTHOGONAL],
		["orthogonal", true, DirectionalLight3D.SHADOW_ORTHOGONAL],
		["two_splits", true, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS],
		["four_splits", true, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS],
	]
	for variant: Array in variants:
		await _reset()
		_camera.look_at_from_position(Vector3(0.0, 5.0, 9.0), Vector3.ZERO, Vector3.UP)
		_ground()
		var plate: MeshInstance3D = _box(Vector3(0.0, 3.0, 0.0), Vector3(2.0, 0.2, 2.0),
				StandardMaterial3D.new())
		var sun: DirectionalLight3D = DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-80.0, 0.0, 0.0)
		sun.shadow_enabled = variant[1]
		sun.directional_shadow_mode = variant[2]
		_holder.add_child(sun)
		var image: Image = await _shot()
		var direction: Vector3 = -sun.global_transform.basis.z
		var under: Vector3 = plate.position + direction * (plate.position.y / -direction.y)
		var lit: float = _lum(_at(image, Vector3(-4.0, 0.0, 1.0)))
		var shaded: float = _lum(_at(image, under))
		var verdict: String = "no_effect"
		if lit < 0.5:
			verdict = "inconclusive"
		elif variant[0] == "control_shadow_off":
			verdict = "works" if shaded > 0.8 * lit else "inconclusive"
		elif shaded < 0.5 * lit:
			verdict = "works"
		_record("directional_shadow", variant[0], verdict, {
			"open_ground_lum": lit, "ground_under_plate_lum": shaded,
		}, image)


## Glow: an emitter of energy 4 and one of 0.5 on black. The halo is read beside the bright
## one (the brightest of three points 0.15, 0.3 and 0.6 m outside its edge).
func _test_glow() -> void:
	# [name, glow on, glow_intensity or -1 for the default, glow_hdr_threshold or -1].
	var variants: Array[Array] = [
		["control_glow_off", false, -1.0, -1.0],
		["default_settings", true, -1.0, -1.0],
		["intensity_1.0", true, 1.0, -1.0],
		["hdr_threshold_3.0", true, -1.0, 3.0],
		["hdr_threshold_6.0", true, -1.0, 6.0],
	]
	var halo_default: float = 0.0
	for variant: Array in variants:
		await _reset()
		_quad(Vector3(-2.5, 0.0, 0.0), Vector2(1.2, 1.2), _emissive(Color.WHITE, 4.0))
		_quad(Vector3(2.5, 0.0, 0.0), Vector2(1.2, 1.2), _emissive(Color.WHITE, 0.5))
		_environment.glow_enabled = variant[1]
		if variant[2] > 0.0:
			_environment.glow_intensity = variant[2]
		if variant[3] > 0.0:
			_environment.glow_hdr_threshold = variant[3]
		var image: Image = await _shot()
		var halo: float = 0.0
		var dim_halo: float = 0.0
		for offset: float in [0.15, 0.3, 0.6]:
			halo = maxf(halo, _lum(_at(image, Vector3(-1.9 + offset, 0.0, 0.0))))
			dim_halo = maxf(dim_halo, _lum(_at(image, Vector3(3.1 + offset, 0.0, 0.0))))
		var bright: float = _lum(_at(image, Vector3(-2.5, 0.0, 0.0)))
		var verdict: String = "no_effect"
		if bright < 0.9:
			verdict = "inconclusive"
		elif variant[0] == "control_glow_off":
			verdict = "works" if halo < 0.02 else "inconclusive"
		elif variant[0] == "default_settings":
			halo_default = halo
			verdict = "works" if halo > 0.02 else "no_effect"
		elif halo_default <= 0.02:
			verdict = "inconclusive"
		elif variant[0] == "intensity_1.0":
			verdict = "works" if halo > halo_default + 0.02 else "no_effect"
		elif variant[0] == "hdr_threshold_3.0":
			verdict = "works" if halo < halo_default - 0.01 else "no_effect"
		elif variant[0] == "hdr_threshold_6.0":
			verdict = "works" if halo < 0.5 * halo_default else "no_effect"
		_record("glow", variant[0], verdict, {
			"halo_lum_beside_energy_4": halo, "halo_lum_beside_energy_0.5": dim_halo,
			"emitter_4_lum": bright,
			"emitter_0.5_lum": _lum(_at(image, Vector3(2.5, 0.0, 0.0))),
			"top_centre_lum": _lum(_at(image, Vector3(0.0, 3.5, 0.0))),
			"read_back_intensity_threshold": "%.2f/%.2f" % [
					_environment.glow_intensity, _environment.glow_hdr_threshold],
		}, image)


## MultiMesh: one MultiMesh of 100 quads with a colour per instance. Each instance must show
## its own colour at its own place.
func _test_multimesh() -> void:
	await _reset()
	var colours: Array[Color] = [Color(1.0, 0.0, 0.0), Color(0.0, 1.0, 0.0), Color(0.0, 0.0, 1.0),
			Color(1.0, 1.0, 0.0), Color(0.0, 1.0, 1.0), Color(1.0, 0.0, 1.0), Color(1.0, 1.0, 1.0)]
	var material: StandardMaterial3D = _unshaded(Color.WHITE)
	material.vertex_color_use_as_albedo = true
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = Vector2(0.4, 0.4)
	mesh.material = material
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	multimesh.instance_count = 100
	var points: Array[Vector3] = []
	for index: int in 100:
		var row: int = floori(float(index) / 10.0)
		var point: Vector3 = Vector3((float(index % 10) - 4.5) * 0.8, (float(row) - 4.5) * 0.8, 0.0)
		points.append(point)
		multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY, point))
		multimesh.set_instance_color(index, colours[index % colours.size()])
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	_holder.add_child(instance)
	var image: Image = await _shot()
	var matches: int = 0
	var dark_gaps: int = 0
	for index: int in 100:
		var seen: Color = _at(image, points[index])
		var wanted: Color = colours[index % colours.size()]
		if (seen.r > 0.5) == (wanted.r > 0.5) and (seen.g > 0.5) == (wanted.g > 0.5) \
				and (seen.b > 0.5) == (wanted.b > 0.5):
			matches += 1
		if index % 10 != 9 and _lum(_at(image, points[index] + Vector3(0.4, 0.0, 0.0))) < 0.05:
			dark_gaps += 1
	_record("multimesh", "100_instances_with_colours",
			"works" if matches == 100 and dark_gaps == 90 else "no_effect", {
		"instances_with_their_colour": matches, "instances": 100,
		"dark_gaps_between_instances": dark_gaps, "gaps": 90,
		"draw_calls_in_frame": int(Performance.get_monitor(
				Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"objects_in_frame": int(Performance.get_monitor(
				Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
	}, image)


## Visibility ranges: begin and end distances, the fade mode and a visibility parent (HLOD).
func _test_visibility_ranges() -> void:
	# Two boxes about 10.5 m and two about 20.3 m from the camera.
	for ranged: bool in [false, true]:
		await _reset()
		var white: StandardMaterial3D = _unshaded(Color.WHITE)
		var boxes: Array[MeshInstance3D] = [
			_box(Vector3(-3.0, 1.5, 0.0), Vector3(1.0, 1.0, 1.0), white),
			_box(Vector3(3.0, 1.5, 0.0), Vector3(1.0, 1.0, 1.0), white),
			_box(Vector3(-3.0, -1.5, -10.0), Vector3(2.0, 2.0, 2.0), white),
			_box(Vector3(3.0, -1.5, -10.0), Vector3(2.0, 2.0, 2.0), white),
		]
		if ranged:
			boxes[0].visibility_range_end = 15.0
			boxes[1].visibility_range_begin = 15.0
			boxes[2].visibility_range_end = 15.0
			boxes[3].visibility_range_begin = 15.0
		var image: Image = await _shot()
		var pattern: String = ""
		for box: MeshInstance3D in boxes:
			pattern += "1" if _lum(_at(image, box.position)) > 0.5 else "0"
		var wanted: String = "1001" if ranged else "1111"
		var verdict: String = "works" if pattern == wanted else "no_effect"
		if not ranged and pattern != wanted:
			verdict = "inconclusive"
		_record("visibility_range", "begin_and_end" if ranged else "control_no_range", verdict, {
			"visible_near_end15_near_begin15_far_end15_far_begin15": pattern, "expected": wanted,
		}, image)
	# Fade: a box with end 8 m and a margin of 4 m, seen from five distances. A renderer that
	# fades shows it partly transparent at one of them at least.
	await _reset()
	var fading: MeshInstance3D = _box(Vector3.ZERO, Vector3(2.0, 2.0, 2.0),
			_unshaded(Color.WHITE))
	fading.visibility_range_end = 8.0
	fading.visibility_range_end_margin = 4.0
	fading.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	var by_distance: PackedStringArray = PackedStringArray()
	var partly: int = 0
	var fade_image: Image = null
	for distance: float in [5.0, 7.0, 9.0, 10.0, 11.0, 13.0]:
		_camera.look_at_from_position(Vector3(0.0, 0.0, distance), Vector3.ZERO, Vector3.UP)
		var shot: Image = await _shot()
		var lum: float = _lum(_at(shot, Vector3.ZERO))
		by_distance.append("%.0fm:%.2f" % [distance, lum])
		if lum > 0.1 and lum < 0.9:
			partly += 1
		if is_equal_approx(distance, 10.0):
			fade_image = shot
	_record("visibility_range", "fade_self", "works" if partly > 0 else "no_effect", {
		"box_lum_by_camera_distance": ",".join(by_distance),
		"distances_with_a_partly_transparent_box": partly,
	}, fade_image)
	# Visibility parent: the child shows only while its parent is hidden by its own begin range.
	await _reset()
	var parent: MeshInstance3D = _box(Vector3(-2.0, 0.0, 0.0), Vector3(1.5, 1.5, 1.5),
			_unshaded(Color(0.0, 1.0, 0.0)))
	parent.visibility_range_begin = 15.0
	var child: MeshInstance3D = _box(Vector3(2.0, 0.0, 0.0), Vector3(1.5, 1.5, 1.5),
			_unshaded(Color(1.0, 0.0, 0.0)))
	child.visibility_parent = child.get_path_to(parent)
	var seen: PackedStringArray = PackedStringArray()
	var far_image: Image = null
	for distance: float in [10.0, 20.0]:
		_camera.look_at_from_position(Vector3(0.0, 0.0, distance), Vector3.ZERO, Vector3.UP)
		far_image = await _shot()
		seen.append("%s%s" % [
				"1" if _at(far_image, parent.position).g > 0.5 else "0",
				"1" if _at(far_image, child.position).r > 0.5 else "0"])
	_record("visibility_range", "visibility_parent",
			"works" if seen[0] == "01" and seen[1] == "10" else "no_effect", {
		"parent_child_visible_at_10m": seen[0], "parent_child_visible_at_20m": seen[1],
		"expected": "01 then 10",
	}, far_image)


## A plane of 32 x 32 cells (2048 triangles); with a level of detail of two triangles.
func _grid_mesh(with_lod: bool) -> ArrayMesh:
	var cells: int = 32
	var vertices: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	for row: int in cells + 1:
		for column: int in cells + 1:
			vertices.append(Vector3(-1.0 + 2.0 * float(column) / float(cells),
					-1.0 + 2.0 * float(row) / float(cells), 0.0))
			normals.append(Vector3(0.0, 0.0, 1.0))
	var indices: PackedInt32Array = PackedInt32Array()
	for row: int in cells:
		for column: int in cells:
			var a: int = row * (cells + 1) + column
			var c: int = a + cells + 1
			indices.append_array(PackedInt32Array([a, c, a + 1, a + 1, c, c + 1]))
	var last: int = (cells + 1) * (cells + 1) - 1
	var coarse: PackedInt32Array = PackedInt32Array(
			[0, last - cells, cells, cells, last - cells, last])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var lods: Dictionary = {}
	if with_lod:
		lods[0.25] = coarse
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods)
	return mesh


## Mesh LOD: the same plane near (2.5 m) and far (100 m) with `mesh_lod_threshold` 8. With a
## level of detail the far picture draws far fewer primitives; without one it draws the same.
func _test_mesh_lod() -> void:
	var cases: Array[Array] = [["lod_near", true, 2.5], ["lod_far", true, 100.0],
			["plain_near", false, 2.5], ["plain_far", false, 100.0]]
	var primitives: Dictionary = {}
	var visible: Dictionary = {}
	var image: Image = null
	for case: Array in cases:
		await _reset()
		root.mesh_lod_threshold = 8.0
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = _grid_mesh(case[1])
		instance.material_override = _unshaded(Color.WHITE)
		_holder.add_child(instance)
		_camera.look_at_from_position(Vector3(0.0, 0.0, case[2]), Vector3.ZERO, Vector3.UP)
		var shot: Image = await _shot()
		primitives[case[0]] = int(Performance.get_monitor(
				Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		visible[case[0]] = _lum(_at(shot, Vector3.ZERO)) > 0.5
		if case[0] == "lod_near":
			image = shot
	var verdict: String = "no_effect"
	var all_visible: bool = visible["lod_near"] and visible["lod_far"] \
			and visible["plain_near"] and visible["plain_far"]
	if not all_visible or primitives["plain_near"] < 2048 \
			or primitives["plain_far"] < primitives["plain_near"]:
		verdict = "inconclusive"
	elif primitives["lod_far"] * 2 < primitives["lod_near"] \
			and primitives["lod_near"] >= primitives["plain_near"]:
		verdict = "works"
	_record("mesh_lod", "lod_of_2_triangles_for_2048", verdict, {
		"primitives_with_lod_near": primitives["lod_near"],
		"primitives_with_lod_far": primitives["lod_far"],
		"primitives_without_lod_near": primitives["plain_near"],
		"primitives_without_lod_far": primitives["plain_far"],
		"plane_visible_in_all_four": all_visible,
	}, image)


## Occlusion culling: 60 small boxes behind a wall with a box occluder. With occlusion culling
## the engine reports far fewer objects in the frame.
func _test_occlusion_culling() -> void:
	var objects: Dictionary = {}
	var image: Image = null
	for enabled: bool in [false, true]:
		await _reset()
		_box(Vector3(0.0, 0.0, 2.0), Vector3(6.0, 4.0, 0.3), _unshaded(Color(0.5, 0.5, 0.5)))
		var shape: BoxOccluder3D = BoxOccluder3D.new()
		shape.size = Vector3(6.0, 4.0, 0.3)
		var occluder: OccluderInstance3D = OccluderInstance3D.new()
		occluder.occluder = shape
		occluder.position = Vector3(0.0, 0.0, 2.0)
		_holder.add_child(occluder)
		var red: StandardMaterial3D = _unshaded(Color(1.0, 0.0, 0.0))
		for index: int in 60:
			var row: int = floori(float(index) / 10.0)
			_box(Vector3(-1.5 + 3.0 * float(index % 10) / 9.0, -1.0 + 2.0 * float(row) / 5.0,
					-2.0 - 0.4 * float(index % 7)), Vector3(0.2, 0.2, 0.2), red)
		root.use_occlusion_culling = enabled
		image = await _shot(LONG_SETTLE_FRAMES)
		objects[enabled] = int(Performance.get_monitor(
				Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	var verdict: String = "no_effect"
	if objects[false] < 61:
		verdict = "inconclusive"
	elif objects[true] <= objects[false] - 50:
		verdict = "works"
	_record("occlusion_culling", "60_boxes_behind_a_box_occluder", verdict, {
		"objects_in_frame_without": objects[false], "objects_in_frame_with": objects[true],
		"read_back_use_occlusion_culling": root.use_occlusion_culling,
	}, image)


## A quad of 4 x 2 m with a second UV set that covers the whole lightmap layer.
func _uv2_quad() -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-2.0, -1.0, 0.0),
			Vector3(2.0, -1.0, 0.0), Vector3(2.0, 1.0, 0.0), Vector3(-2.0, 1.0, 0.0)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3(0.0, 0.0, 1.0),
			Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, 1.0)])
	var uv: PackedVector2Array = PackedVector2Array([Vector2(0.0, 1.0), Vector2(1.0, 1.0),
			Vector2(1.0, 0.0), Vector2(0.0, 0.0)])
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Lightmap DISPLAY (not a bake): a `LightmapGIData` made by hand, one layer that is red in its
## left half and green in its right half, assigned to a white quad. No light, no ambient light:
## without the lightmap the quad is black.
func _test_lightmap_display() -> void:
	var control_lum: float = 1.0
	for with_lightmap: bool in [false, true]:
		await _reset()
		var quad: MeshInstance3D = MeshInstance3D.new()
		quad.name = "LitQuad"
		quad.mesh = _uv2_quad()
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.metallic_specular = 0.0
		quad.material_override = material
		_holder.add_child(quad)
		var create_error: int = OK
		if with_lightmap:
			var layer: Image = Image.create_empty(16, 8, false, Image.FORMAT_RGBAH)
			layer.fill_rect(Rect2i(0, 0, 8, 8), Color(1.0, 0.0, 0.0, 1.0))
			layer.fill_rect(Rect2i(8, 0, 8, 8), Color(0.0, 1.0, 0.0, 1.0))
			var layers: Array[Image] = [layer]
			var texture: Texture2DArray = Texture2DArray.new()
			create_error = texture.create_from_images(layers)
			var textures: Array[TextureLayered] = [texture]
			var data: LightmapGIData = LightmapGIData.new()
			data.set_uses_spherical_harmonics(false)
			data.lightmap_textures = textures
			data.add_user(NodePath("../LitQuad"), Rect2(0.0, 0.0, 1.0, 1.0), 0, -1)
			var lightmap: LightmapGI = LightmapGI.new()
			_holder.add_child(lightmap)
			lightmap.light_data = data
		var image: Image = await _shot()
		var left: Color = _at(image, Vector3(-1.0, 0.0, 0.0))
		var right: Color = _at(image, Vector3(1.0, 0.0, 0.0))
		if not with_lightmap:
			control_lum = maxf(_lum(left), _lum(right))
			_record("lightmap_display", "control_without_lightmap",
					"works" if control_lum < 0.05 else "inconclusive", {
				"left_rgb": "%.2f,%.2f,%.2f" % [left.r, left.g, left.b],
				"right_rgb": "%.2f,%.2f,%.2f" % [right.r, right.g, right.b],
			}, image)
			continue
		var red_left: bool = left.r > 0.5 and left.g < 0.2 and right.g > 0.5 and right.r < 0.2
		var red_right: bool = right.r > 0.5 and right.g < 0.2 and left.g > 0.5 and left.r < 0.2
		var verdict: String = "works" if red_left or red_right else "no_effect"
		if control_lum >= 0.05 or create_error != OK:
			verdict = "inconclusive"
		_record("lightmap_display", "hand_made_lightmap_data", verdict, {
			"left_rgb": "%.2f,%.2f,%.2f" % [left.r, left.g, left.b],
			"right_rgb": "%.2f,%.2f,%.2f" % [right.r, right.g, right.b],
			"texture_create_error": create_error,
		}, image)


## Stylised shading: a sphere with a spatial shader whose `light()` function quantises the
## light into bands, beside a sphere with the standard material. The banded one shows a few
## brightness levels along its middle row, the standard one many.
func _test_custom_shader() -> void:
	await _reset()
	var shader: Shader = Shader.new()
	shader.code = BANDED_SHADER
	var banded: ShaderMaterial = ShaderMaterial.new()
	banded.shader = shader
	var standard: StandardMaterial3D = StandardMaterial3D.new()
	standard.metallic_specular = 0.0
	var centres: Array[Vector3] = [Vector3(-2.5, 0.0, 0.0), Vector3(2.5, 0.0, 0.0)]
	var materials: Array[Material] = [banded, standard]
	for index: int in 2:
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = 1.6
		mesh.height = 3.2
		var sphere: MeshInstance3D = MeshInstance3D.new()
		sphere.mesh = mesh
		sphere.material_override = materials[index]
		sphere.position = centres[index]
		_holder.add_child(sphere)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(0.0, 60.0, 0.0)
	_holder.add_child(sun)
	var image: Image = await _shot()
	var reach: Vector3 = Vector3(1.3, 0.0, 0.0)
	var banded_values: int = _distinct_values_on_row(image, centres[0] - reach,
			centres[0] + reach)
	var standard_values: int = _distinct_values_on_row(image, centres[1] - reach,
			centres[1] + reach)
	var verdict: String = "no_effect"
	if standard_values < 30:
		verdict = "inconclusive"
	elif banded_values >= 2 and banded_values <= 8:
		verdict = "works"
	_record("custom_shader", "banded_light_function", verdict, {
		"distinct_values_on_banded_sphere": banded_values,
		"distinct_values_on_standard_sphere": standard_values,
		"banded_bright_side_lum": _lum(_at(image, centres[0] + Vector3(0.8, 0.0, 1.0))),
		"banded_dark_side_lum": _lum(_at(image, centres[0] - Vector3(1.2, 0.0, 0.0))),
	}, image)


## Emissive signage: a quad whose emission texture is magenta in one half and cyan in the other,
## in a scene without any light, beside a white lit box that must stay black (the sign need
## not, and does not, light its surroundings).
func _test_emissive_sign() -> void:
	await _reset()
	var picture: Image = Image.create_empty(64, 32, false, Image.FORMAT_RGBA8)
	picture.fill_rect(Rect2i(0, 0, 32, 32), Color(1.0, 0.0, 1.0, 1.0))
	picture.fill_rect(Rect2i(32, 0, 32, 32), Color(0.0, 1.0, 1.0, 1.0))
	var sign_material: StandardMaterial3D = _emissive(Color.WHITE, 1.0)
	sign_material.emission_texture = ImageTexture.create_from_image(picture)
	sign_material.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	_quad(Vector3(-1.5, 0.0, 0.0), Vector2(4.0, 2.0), sign_material)
	var neighbour: MeshInstance3D = _box(Vector3(3.0, 0.0, 0.0), Vector3(1.5, 1.5, 1.5),
			StandardMaterial3D.new())
	var image: Image = await _shot()
	var left: Color = _at(image, Vector3(-2.5, 0.0, 0.0))
	var right: Color = _at(image, Vector3(-0.5, 0.0, 0.0))
	var neighbour_lum: float = _lum(_at(image, neighbour.position))
	var left_magenta: bool = left.r > 0.8 and left.g < 0.2 and left.b > 0.8
	var left_cyan: bool = left.r < 0.2 and left.g > 0.8 and left.b > 0.8
	var right_magenta: bool = right.r > 0.8 and right.g < 0.2 and right.b > 0.8
	var right_cyan: bool = right.r < 0.2 and right.g > 0.8 and right.b > 0.8
	var both: bool = (left_magenta and right_cyan) or (left_cyan and right_magenta)
	_record("emissive_sign", "emission_texture_without_light",
			"works" if both and neighbour_lum < 0.05 else "no_effect", {
		"left_rgb": "%.2f,%.2f,%.2f" % [left.r, left.g, left.b],
		"right_rgb": "%.2f,%.2f,%.2f" % [right.r, right.g, right.b],
		"unlit_neighbour_lum": neighbour_lum,
	}, image)


## Particles: a `GPUParticles3D` on the left and a `CPUParticles3D` on the right, 64 white
## particles each, pre-processed so that they exist in the first picture.
func _test_particles() -> void:
	await _reset()
	var extents: Vector3 = Vector3(1.4, 1.4, 0.05)
	var process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = extents
	process.gravity = Vector3.ZERO
	process.initial_velocity_min = 0.0
	process.initial_velocity_max = 0.0
	var gpu_mesh: BoxMesh = BoxMesh.new()
	gpu_mesh.size = Vector3(0.12, 0.12, 0.12)
	gpu_mesh.material = _unshaded(Color.WHITE)
	var gpu: GPUParticles3D = GPUParticles3D.new()
	gpu.amount = 64
	gpu.lifetime = 4.0
	gpu.preprocess = 4.0
	gpu.process_material = process
	gpu.draw_pass_1 = gpu_mesh
	gpu.position = Vector3(-3.0, 0.0, 0.0)
	_holder.add_child(gpu)
	var cpu_mesh: BoxMesh = BoxMesh.new()
	cpu_mesh.size = Vector3(0.12, 0.12, 0.12)
	cpu_mesh.material = _unshaded(Color.WHITE)
	var cpu: CPUParticles3D = CPUParticles3D.new()
	cpu.amount = 64
	cpu.lifetime = 4.0
	cpu.preprocess = 4.0
	cpu.mesh = cpu_mesh
	cpu.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cpu.emission_box_extents = extents
	cpu.gravity = Vector3.ZERO
	cpu.initial_velocity_min = 0.0
	cpu.initial_velocity_max = 0.0
	cpu.position = Vector3(3.0, 0.0, 0.0)
	_holder.add_child(cpu)
	var image: Image = await _shot(LONG_SETTLE_FRAMES)
	var reach: Vector3 = Vector3(1.6, 1.6, 0.0)
	var gpu_pixels: int = _count_bright(image, _pixel_of(image, gpu.position - reach),
			_pixel_of(image, gpu.position + reach))
	var cpu_pixels: int = _count_bright(image, _pixel_of(image, cpu.position - reach),
			_pixel_of(image, cpu.position + reach))
	var between: int = _count_bright(image, _pixel_of(image, Vector3(-1.0, -1.6, 0.0)),
			_pixel_of(image, Vector3(1.0, 1.6, 0.0)))
	_record("particles", "gpu_particles_3d",
			"works" if gpu_pixels >= 500 and between == 0 else "no_effect", {
		"bright_pixels_in_emitter_box": gpu_pixels, "bright_pixels_between_emitters": between,
	}, image)
	_record("particles", "cpu_particles_3d",
			"works" if cpu_pixels >= 500 and between == 0 else "no_effect", {
		"bright_pixels_in_emitter_box": cpu_pixels, "bright_pixels_between_emitters": between,
	}, image)


## 3D resolution scaling: the slanted edge at scale 1.0 is the reference. A scale of 0.5 or 2.0
## must change the picture; a scaling mode other than bilinear must differ from bilinear too.
func _test_resolution_scaling() -> void:
	await _reset()
	var corner: Vector3 = _edge_scene()
	var reference: Image = await _shot()
	var crop: Vector2i = _pixel_of(reference, corner)
	var reference_stats: Dictionary = _edge_stats(reference)
	var clean: bool = reference_stats["blended"] <= 2
	_record("resolution_scaling", "control_scale_1.0", "works" if clean else "inconclusive", {
		"blended_pixels": reference_stats["blended"],
	}, reference, crop)
	var variants: Array[Array] = [
		["bilinear_0.5", Viewport.SCALING_3D_MODE_BILINEAR, 0.5],
		["bilinear_2.0", Viewport.SCALING_3D_MODE_BILINEAR, 2.0],
		["fsr1_0.5", Viewport.SCALING_3D_MODE_FSR, 0.5],
		["fsr2_0.5", Viewport.SCALING_3D_MODE_FSR2, 0.5],
		["nearest_0.5", Viewport.SCALING_3D_MODE_NEAREST, 0.5],
	]
	var bilinear_half: Image = null
	for variant: Array in variants:
		await _reset()
		_edge_scene()
		root.scaling_3d_mode = variant[1]
		root.scaling_3d_scale = variant[2]
		var temporal: bool = variant[1] == Viewport.SCALING_3D_MODE_FSR2
		var image: Image = await _shot(LONG_SETTLE_FRAMES if temporal else SETTLE_FRAMES)
		var changed: int = _count_different(image, reference)
		var against_bilinear: int = -1
		if variant[0] == "bilinear_0.5":
			bilinear_half = image
		elif is_equal_approx(variant[2], 0.5) and bilinear_half != null:
			against_bilinear = _count_different(image, bilinear_half)
		var verdict: String = "works"
		if not clean:
			verdict = "inconclusive"
		elif changed < 20:
			verdict = "no_effect"
		elif against_bilinear >= 0 and against_bilinear < 20:
			verdict = "no_effect"
		_record("resolution_scaling", variant[0], verdict, {
			"pixels_changed_against_scale_1.0": changed,
			"pixels_different_from_bilinear_0.5": against_bilinear,
			"blended_pixels": _edge_stats(image)["blended"],
			"image": "%dx%d" % [image.get_width(), image.get_height()],
			"read_back_mode_scale": "%d/%.2f" % [root.scaling_3d_mode, root.scaling_3d_scale],
		}, image, crop)


## Informational (not on the list of needed capabilities): screen-space ambient occlusion.
## Ambient light only, so box and floor have one flat colour without it; with SSAO the floor
## in front of the box darkens. The darkest pixel of the floor strip up to 0.5 m in front of
## the box is compared with the same strip of the control.
func _test_ssao() -> void:
	var crease_off: float = 0.0
	for enabled: bool in [false, true]:
		await _reset()
		_camera.look_at_from_position(Vector3(0.0, 4.0, 7.0), Vector3(0.0, 0.5, 0.0), Vector3.UP)
		_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_environment.ambient_light_color = Color.WHITE
		_environment.ambient_light_energy = 0.6
		_ground()
		_box(Vector3(0.0, 1.0, 0.0), Vector3(2.0, 2.0, 2.0), StandardMaterial3D.new())
		_environment.ssao_enabled = enabled
		var image: Image = await _shot()
		var crease: float = _darkest(image, Vector3(-0.8, 0.0, 1.02), Vector3(0.8, 0.0, 1.5))
		var open: float = _lum(_at(image, Vector3(4.0, 0.0, 1.12)))
		var verdict: String = "no_effect"
		if open < 0.3:
			verdict = "inconclusive"
		elif not enabled:
			crease_off = crease
			verdict = "works" if absf(crease - open) < 0.005 else "inconclusive"
		elif crease < crease_off - 0.01:
			verdict = "works"
		_record("ssao_informational", "ssao_on" if enabled else "control_ssao_off", verdict, {
			"darkest_floor_at_box_lum": crease, "open_floor_lum": open,
		}, image)


## Informational: depth fog (the atmospheric haze of 09). A white emitter 30 m away turns
## towards the red fog colour.
func _test_depth_fog() -> void:
	var green_off: float = 0.0
	for enabled: bool in [false, true]:
		await _reset()
		_quad(Vector3(0.0, 0.0, -20.0), Vector2(8.0, 8.0), _emissive(Color.WHITE, 1.0))
		_environment.fog_enabled = enabled
		_environment.fog_light_color = Color(1.0, 0.0, 0.0)
		_environment.fog_density = 0.05
		var image: Image = await _shot()
		var seen: Color = _at(image, Vector3(0.0, 0.0, -20.0))
		var verdict: String = "no_effect"
		if not enabled:
			green_off = seen.g
			verdict = "works" if seen.g > 0.9 else "inconclusive"
		elif green_off <= 0.9:
			verdict = "inconclusive"
		elif seen.g < green_off - 0.1 and seen.r > 0.5:
			verdict = "works"
		_record("depth_fog_informational", "fog_on" if enabled else "control_fog_off", verdict, {
			"emitter_rgb": "%.2f,%.2f,%.2f" % [seen.r, seen.g, seen.b],
		}, image)


# --- output ---------------------------------------------------------------------------------


## What a script can see of the lightmap baker. It bakes nothing.
func _report_bake() -> Dictionary:
	var with_bake: PackedStringArray = PackedStringArray()
	for method: Dictionary in ClassDB.class_get_method_list("LightmapGI", true):
		if str(method["name"]).contains("bake"):
			with_bake.append(str(method["name"]))
	var baker_exists: bool = ClassDB.class_exists("LightmapperRD")
	var info: Dictionary = {
		"lightmap_gi_has_method_bake": ClassDB.class_has_method("LightmapGI", "bake"),
		"lightmap_gi_methods_with_bake_in_the_name": ",".join(with_bake),
		"lightmapper_rd_class_exists": baker_exists,
		"lightmapper_rd_can_instantiate":
				ClassDB.can_instantiate("LightmapperRD") if baker_exists else false,
		"lightmapper_rd_has_method_bake":
				ClassDB.class_has_method("LightmapperRD", "bake") if baker_exists else false,
		"editor_hint": Engine.is_editor_hint(),
	}
	var parts: PackedStringArray = PackedStringArray()
	for key: String in info:
		parts.append("%s=%s" % [key, str(info[key])])
	print("CAP_BAKE verdict=unverified %s" % " ".join(parts))
	return info


func _write_outputs(method: String, driver: String, bake: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(EV + "/probe")
	var rows: int = ceili(float(_tiles.size()) / float(SHEET_COLUMNS))
	var sheet: Image = Image.create_empty(SHEET_COLUMNS * TILE.x, rows * TILE.y, false,
			Image.FORMAT_RGBA8)
	sheet.fill(Color(0.2, 0.2, 0.2, 1.0))
	var frame: Color = Color(0.45, 0.45, 0.45, 1.0)
	for index: int in _tiles.size():
		var row: int = floori(float(index) / float(SHEET_COLUMNS))
		var origin: Vector2i = Vector2i((index % SHEET_COLUMNS) * TILE.x, row * TILE.y)
		_tiles[index].convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(_tiles[index], Rect2i(Vector2i.ZERO, TILE), origin)
		sheet.fill_rect(Rect2i(origin, Vector2i(TILE.x, 1)), frame)
		sheet.fill_rect(Rect2i(origin, Vector2i(1, TILE.y)), frame)
	var sheet_path: String = "%s/probe/%s.png" % [EV, _name]
	var sheet_error: Error = sheet.save_png(sheet_path)
	var counts: Dictionary = {"works": 0, "no_effect": 0, "inconclusive": 0}
	var with_messages: int = 0
	for record: Dictionary in _records:
		counts[record["verdict"]] = int(counts.get(record["verdict"], 0)) + 1
		if not (record["messages"] as Array).is_empty():
			with_messages += 1
	var result: Dictionary = {
		"schema": "fourward.capability_probe/1",
		"candidate": _name,
		"rendering_method": method,
		"rendering_driver": driver,
		"gpu_name": RenderingServer.get_video_adapter_name(),
		"engine_version": str(Engine.get_version_info()["string"]),
		"display_server": DisplayServer.get_name(),
		"window_size": [root.size.x, root.size.y],
		"tile_size": [TILE.x, TILE.y],
		"sheet_columns": SHEET_COLUMNS,
		"calibrated": _calibrated,
		"verdict_counts": counts,
		"records": _records,
		"lightmap_bake": bake,
	}
	var json_path: String = "%s/probe/%s.json" % [EV, _name]
	var file: FileAccess = FileAccess.open(json_path, FileAccess.WRITE)
	if file == null or sheet_error != OK:
		print("CAPABILITY_PROBE_FAILED cannot write the outputs (sheet error %d)" % sheet_error)
		return
	file.store_string(JSON.stringify(result, "\t") + "\n")
	file.close()
	print("CAPABILITY_PROBE_END name=%s records=%d works=%d no_effect=%d inconclusive=%d" % [
			_name, _records.size(), counts["works"], counts["no_effect"], counts["inconclusive"]]
			+ " records_with_engine_messages=%d tiles=%d calibrated=%s sheet=%s json=%s" % [
			with_messages, _tiles.size(), str(_calibrated), sheet_path, json_path])
