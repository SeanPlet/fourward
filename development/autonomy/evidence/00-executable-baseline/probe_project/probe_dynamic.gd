extends SceneTree
## Evidence probe of task 00-executable-baseline (not game code).
## The entry script itself names neither the autoload nor the global class, so it always compiles.
## It reports what a "-s" run can see, and tries scripts that use the two names.
## Run from the repository root:
##   tools/dev/godot --path development/autonomy/evidence/00-executable-baseline/probe_project --headless -s res://probe_dynamic.gd

const USES_CLASS_NAME: String = "res://uses_class_name.gd"
const USES_AUTOLOAD: String = "res://uses_autoload.gd"
## Added after the first import of the probe project: a class_name script that is newer than the class cache.
const USES_LATE_CLASS_NAME: String = "res://uses_late_class_name.gd"
## The same late class, used through its file path (preload) instead of its global name.
const USES_LATE_BY_PATH: String = "res://uses_late_by_path.gd"


func _initialize() -> void:
	_run()


func _global_class_names() -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		names.append(String(entry["class"]))
	names.sort()
	return names


func _try_script(label: String, path: String) -> void:
	print("TRY_BEGIN ", label, " (any error text up to TRY_END belongs to this attempt)")
	var loaded: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	var script: GDScript = loaded as GDScript
	var valid: bool = script != null and script.can_instantiate()
	var marker: String = "<not run>"
	if valid:
		var instance: Object = script.new()
		marker = str(instance.call("marker"))
	print("TRY_END ", label, " script_loaded=", script != null, " can_instantiate=", valid, " marker=", marker)


func _report(phase: String) -> void:
	var autoload_node: Node = root.get_node_or_null("ProbeAutoload")
	print("PROBE phase=", phase,
			" autoload_setting=", ProjectSettings.has_setting("autoload/ProbeAutoload"),
			" autoload_node_in_root=", autoload_node != null,
			" root_children=", root.get_child_count(),
			" global_class_list=", _global_class_names())
	_try_script(phase + ":uses_class_name", USES_CLASS_NAME)
	_try_script(phase + ":uses_autoload", USES_AUTOLOAD)
	if FileAccess.file_exists(USES_LATE_CLASS_NAME):
		_try_script(phase + ":uses_late_class_name", USES_LATE_CLASS_NAME)
	if FileAccess.file_exists(USES_LATE_BY_PATH):
		_try_script(phase + ":uses_late_by_path", USES_LATE_BY_PATH)


func _run() -> void:
	var version: Dictionary = Engine.get_version_info()
	print("PROBE engine=", version["string"], " display=", DisplayServer.get_name())
	_report("initialize")
	await process_frame
	_report("after_first_frame")
	print("PROBE_DYNAMIC_DONE")
	quit(0)
