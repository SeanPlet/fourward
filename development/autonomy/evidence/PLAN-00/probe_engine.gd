extends SceneTree
## PLAN-00 planning probe (evidence only, not game code).
##
## Verifies on the pinned engine, from a supervisor worker session:
##   - that a rendered run works and which adapter/driver/renderer it uses,
##   - that the frame-time and render-metric APIs the Phase 00 benchmark plan relies on return data,
##   - that viewport read-back (the screenshot path) works.
## Usage (repository root):
##   tools/dev/capture res://development/autonomy/evidence/PLAN-00/probe_engine.gd -- --label=<name>
##   tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-00/probe_engine.gd -- --label=headless

const OUT_DIR: String = "res://development/autonomy/evidence/PLAN-00"
const WARMUP_FRAMES: int = 60
const SAMPLE_FRAMES: int = 300

var _label: String = "probe"
var _headless: bool = false
var _frame: int = 0
var _last_usec: int = 0
var _frame_ms: PackedFloat64Array = PackedFloat64Array()
var _cpu_ms: PackedFloat64Array = PackedFloat64Array()
var _gpu_ms: PackedFloat64Array = PackedFloat64Array()
var _spinner: MeshInstance3D = null


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--label="):
			_label = arg.trim_prefix("--label=")
	_headless = DisplayServer.get_name() == "headless"
	_build_scene()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	_last_usec = Time.get_ticks_usec()


func _process(_delta: float) -> bool:
	var now: int = Time.get_ticks_usec()
	var dt_ms: float = float(now - _last_usec) / 1000.0
	_last_usec = now
	_frame += 1
	if _spinner != null:
		_spinner.rotate_y(0.02)
	if _frame > WARMUP_FRAMES:
		var vp: RID = root.get_viewport_rid()
		_frame_ms.append(dt_ms)
		_cpu_ms.append(RenderingServer.viewport_get_measured_render_time_cpu(vp)
				+ RenderingServer.get_frame_setup_time_cpu())
		_gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
	if _frame >= WARMUP_FRAMES + SAMPLE_FRAMES:
		_finish()
		return true
	return false


func _build_scene() -> void:
	var world: Node3D = Node3D.new()
	world.name = "ProbeWorld"
	root.add_child(world)

	var cam_pos: Vector3 = Vector3(0.0, 2.5, 7.0)
	var cam: Camera3D = Camera3D.new()
	cam.transform = Transform3D(Basis.looking_at(Vector3(0.0, 0.5, 0.0) - cam_pos, Vector3.UP), cam_pos)
	cam.current = true
	world.add_child(cam)

	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	sun.shadow_enabled = true
	world.add_child(sun)

	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.2, 0.5, 0.9)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 1.0, 1.0)
	env.ambient_light_energy = 0.5
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.environment = env
	world.add_child(world_env)

	var ground_mat: StandardMaterial3D = StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.9, 0.8, 0.6)
	var ground_mesh: PlaneMesh = PlaneMesh.new()
	ground_mesh.size = Vector2(30.0, 30.0)
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.mesh = ground_mesh
	ground.material_override = ground_mat
	world.add_child(ground)

	var box_mat: StandardMaterial3D = StandardMaterial3D.new()
	box_mat.albedo_color = Color(0.94, 0.27, 0.27)
	var box_mesh: BoxMesh = BoxMesh.new()
	box_mesh.size = Vector3(2.0, 2.0, 2.0)
	_spinner = MeshInstance3D.new()
	_spinner.mesh = box_mesh
	_spinner.material_override = box_mat
	_spinner.position = Vector3(0.0, 1.0, 0.0)
	world.add_child(_spinner)


func _stats(values: PackedFloat64Array) -> Dictionary:
	var n: int = values.size()
	if n == 0:
		return {"count": 0}
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	var total: float = 0.0
	var over_33: int = 0
	var over_50: int = 0
	for v: float in sorted:
		total += v
		if v > 33.0:
			over_33 += 1
		if v > 50.0:
			over_50 += 1
	var worst_count: int = maxi(1, int(ceil(float(n) * 0.01)))
	var worst_total: float = 0.0
	for i: int in range(n - worst_count, n):
		worst_total += sorted[i]
	var worst_mean: float = worst_total / float(worst_count)
	return {
		"count": n,
		"mean_ms": total / float(n),
		"median_ms": sorted[n / 2],
		"p95_ms": sorted[mini(n - 1, int(floor(float(n) * 0.95)))],
		"p99_ms": sorted[mini(n - 1, int(floor(float(n) * 0.99)))],
		"max_ms": sorted[n - 1],
		"min_ms": sorted[0],
		"one_percent_low_fps": (1000.0 / worst_mean) if worst_mean > 0.0 else 0.0,
		"mean_fps": (1000.0 * float(n) / total) if total > 0.0 else 0.0,
		"hitches_over_33ms": over_33,
		"hitches_over_50ms": over_50,
	}


func _finish() -> void:
	var info: Dictionary = {}
	info["label"] = _label
	info["engine"] = str(Engine.get_version_info().get("string", ""))
	info["os_name"] = OS.get_name()
	info["os_distribution"] = OS.get_distribution_name()
	info["os_version"] = OS.get_version()
	info["os_version_alias"] = OS.get_version_alias()
	info["cpu_name"] = OS.get_processor_name()
	info["cpu_logical_cores"] = OS.get_processor_count()
	info["memory_info"] = OS.get_memory_info()
	info["is_debug_build"] = OS.is_debug_build()
	info["features"] = {
		"editor": OS.has_feature("editor"),
		"debug": OS.has_feature("debug"),
		"release": OS.has_feature("release"),
		"template": OS.has_feature("template"),
	}
	info["cmdline_user_args"] = OS.get_cmdline_user_args()
	info["display_server"] = DisplayServer.get_name()
	info["rendering_driver"] = RenderingServer.get_current_rendering_driver_name()
	info["rendering_method"] = RenderingServer.get_current_rendering_method()
	info["adapter_name"] = RenderingServer.get_video_adapter_name()
	info["adapter_vendor"] = RenderingServer.get_video_adapter_vendor()
	info["adapter_api_version"] = RenderingServer.get_video_adapter_api_version()
	info["adapter_type"] = RenderingServer.get_video_adapter_type()
	info["driver_info"] = OS.get_video_adapter_driver_info()
	info["physics_engine_setting"] = str(ProjectSettings.get_setting("physics/3d/physics_engine", ""))
	info["physics_ticks_per_second"] = Engine.physics_ticks_per_second
	info["max_fps"] = Engine.max_fps
	info["root_size"] = [root.size.x, root.size.y]
	if not _headless:
		var screen: int = DisplayServer.window_get_current_screen()
		var screen_size: Vector2i = DisplayServer.screen_get_size(screen)
		var window_size: Vector2i = DisplayServer.window_get_size()
		info["screen_count"] = DisplayServer.get_screen_count()
		info["screen_size"] = [screen_size.x, screen_size.y]
		info["screen_refresh_rate"] = DisplayServer.screen_get_refresh_rate(screen)
		info["screen_dpi"] = DisplayServer.screen_get_dpi(screen)
		info["screen_scale"] = DisplayServer.screen_get_scale(screen)
		info["window_size"] = [window_size.x, window_size.y]
		info["window_mode"] = DisplayServer.window_get_mode()
		info["window_vsync_mode"] = DisplayServer.window_get_vsync_mode()
		info["window_focused"] = DisplayServer.window_is_focused()
		info["window_can_draw"] = DisplayServer.window_can_draw()
	info["frame_time"] = _stats(_frame_ms)
	info["render_cpu_time"] = _stats(_cpu_ms)
	info["render_gpu_time"] = _stats(_gpu_ms)
	info["monitors"] = {
		"time_fps": Performance.get_monitor(Performance.TIME_FPS),
		"time_process_s": Performance.get_monitor(Performance.TIME_PROCESS),
		"time_physics_process_s": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS),
		"memory_static_bytes": Performance.get_monitor(Performance.MEMORY_STATIC),
		"memory_static_max_bytes": Performance.get_monitor(Performance.MEMORY_STATIC_MAX),
		"object_count": Performance.get_monitor(Performance.OBJECT_COUNT),
		"object_node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"object_orphan_node_count": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"render_objects_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"render_primitives_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"render_draw_calls_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"render_video_mem_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"render_texture_mem_bytes": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"render_buffer_mem_bytes": Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED),
		"physics_3d_active_objects": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
		"physics_3d_collision_pairs": Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS),
		"physics_3d_island_count": Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT),
		"pipeline_compilations_canvas": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_CANVAS),
		"pipeline_compilations_mesh": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH),
		"pipeline_compilations_surface": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE),
		"pipeline_compilations_draw": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW),
		"pipeline_compilations_specialization": Performance.get_monitor(
				Performance.PIPELINE_COMPILATIONS_SPECIALIZATION),
	}
	if not _headless:
		var tex: ViewportTexture = root.get_texture()
		var img: Image = tex.get_image() if tex != null else null
		if img != null and not img.is_empty():
			var w: int = img.get_width()
			var h: int = img.get_height()
			info["capture_size"] = [w, h]
			info["capture_pixel_center"] = img.get_pixel(w / 2, h / 2).to_html(false)
			info["capture_pixel_top_left"] = img.get_pixel(8, 8).to_html(false)
			info["capture_pixel_bottom_centre"] = img.get_pixel(w / 2, h - 8).to_html(false)
			var save_err: Error = img.save_png("%s/probe_%s.png" % [OUT_DIR, _label])
			info["capture_saved"] = save_err == OK
		else:
			info["capture_size"] = [0, 0]
			info["capture_saved"] = false
	var text: String = JSON.stringify(info, "  ")
	var file: FileAccess = FileAccess.open("%s/probe_%s.json" % [OUT_DIR, _label], FileAccess.WRITE)
	if file != null:
		file.store_string(text + "\n")
		file.close()
	print("PROBE_RESULT_BEGIN")
	print(text)
	print("PROBE_RESULT_END")
