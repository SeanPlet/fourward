extends SceneTree
## Evidence probe of task 00-benchmark-harness: which of the nine settings that a benchmark
## quality profile may switch on does the current rendering method refuse?
##
## It switches each setting on, one at a time, between two printed lines, so that a warning or
## an error of the engine can be read beside the setting that caused it. A setting that a
## renderer ignores without a message cannot be seen this way. Run it rendered, once per
## rendering method (see COMMANDS.md). It reads nothing outside the project and writes no file.

const FRAMES_PER_STEP: int = 3
const VIEWPORT_ON: Dictionary = {
	"msaa_3d": Viewport.MSAA_4X,
	"screen_space_aa": Viewport.SCREEN_SPACE_AA_FXAA,
	"use_taa": true,
	"use_debanding": true,
}
const ENVIRONMENT_ON: PackedStringArray = [
	"ssao_enabled", "ssil_enabled", "sdfgi_enabled", "glow_enabled", "volumetric_fog_enabled",
]

var _environment: Environment = Environment.new()


func _initialize() -> void:
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = _environment
	root.add_child(world)
	var camera: Camera3D = Camera3D.new()
	camera.position = Vector3(0.0, 1.0, 4.0)
	root.add_child(camera)
	var box: MeshInstance3D = MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	root.add_child(box)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, 30.0, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	_probe()


func _probe() -> void:
	await _frames()
	print("QUALITY_PROBE_BEGIN method=%s driver=%s display=%s" % [
			RenderingServer.get_current_rendering_method(),
			RenderingServer.get_current_rendering_driver_name(), DisplayServer.get_name()])
	for setting: String in VIEWPORT_ON:
		await _switch(root, setting, VIEWPORT_ON[setting])
	for setting: String in ENVIRONMENT_ON:
		await _switch(_environment, setting, true)
	print("QUALITY_PROBE_END settings=%d" % (VIEWPORT_ON.size() + ENVIRONMENT_ON.size()))
	quit(0)


## Switches one setting on, lets some frames pass, prints what the object reports and puts the
## old value back.
func _switch(target: Object, setting: String, on_value: Variant) -> void:
	var old_value: Variant = target.get(setting)
	print("QUALITY_PROBE_SET %s=%s" % [setting, str(on_value)])
	target.set(setting, on_value)
	await _frames()
	print("QUALITY_PROBE_READ %s=%s" % [setting, str(target.get(setting))])
	target.set(setting, old_value)
	await _frames()


func _frames() -> void:
	for index: int in FRAMES_PER_STEP:
		await process_frame
