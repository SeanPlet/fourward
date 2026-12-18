extends SceneTree
## 00-repo-audit: engine audit (evidence only, not game code).
##
## Records what the pinned engine binary provides and how it sees this project, as the facts behind
## docs/REPOSITORY_AUDIT.md and docs/ASSET_LICENSES.md.
##
## Usage (repository root):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-repo-audit/engine_audit.gd
##       writes engine_audit.json next to this script.
##   tools/dev/capture res://development/autonomy/evidence/00-repo-audit/engine_audit.gd -- --render-probe=<label>
##       writes render_probe_<label>.json only (renderer, driver and adapter of a rendered run).
##
## Privacy: the script reads engine state and files inside the repository (res://) only. It records no
## path outside the repository, no executable or user-data path, no unique id and no environment variable.

const TASK_ID: String = "00-repo-audit"
const OUT_DIR: String = "res://development/autonomy/evidence/00-repo-audit"
const PROJECT_FILE: String = "res://project.godot"
const SETTLE_FRAMES: int = 3
const JOLT_ENGINE_NAME: String = "Jolt Physics"
const JOLT_SETTING_PREFIX: String = "physics/jolt_physics_3d/"

## Classes whose presence the task asks for.
const REQUIRED_CLASSES: Array[String] = [
	"ENetMultiplayerPeer",
	"ENetConnection",
	"SceneMultiplayer",
	"MultiplayerSpawner",
	"MultiplayerSynchronizer",
	"WebSocketMultiplayerPeer",
	"WebRTCMultiplayerPeer",
	"CSharpScript",
	"GDExtension",
	"Steam",
	"SteamMultiplayerPeer",
]

## Further classes that later phases rely on (transport, scripting, physics, instancing).
const CONTEXT_CLASSES: Array[String] = [
	"GDScript",
	"MultiplayerAPI",
	"MultiplayerPeer",
	"MultiplayerPeerExtension",
	"OfflineMultiplayerPeer",
	"ENetPacketPeer",
	"PacketPeerUDP",
	"WebSocketPeer",
	"UPNP",
	"PhysicsServer3D",
	"PhysicsServer3DExtension",
	"CharacterBody3D",
	"MultiMeshInstance3D",
]

## The ten settings written in the original project.godot.
const TEN_SETTINGS: Array[String] = [
	"application/config/name",
	"application/config/features",
	"application/config/icon",
	"display/window/stretch/mode",
	"display/window/stretch/aspect",
	"gui/common/auto_focus_strategy",
	"input_devices/joypads/ignore_joypad_on_unfocused_application",
	"physics/3d/physics_engine",
	"rendering/rendering_device/driver.windows",
	"rendering/lights_and_shadows/multi_bounce_occlusion/enabled",
]

const MAIN_SCENE_SETTING: String = "application/run/main_scene"

## Settings that are not written in project.godot but describe the effective configuration.
const CONTEXT_SETTINGS: Array[String] = [
	"application/config/version",
	"application/run/max_fps",
	"display/window/size/viewport_width",
	"display/window/size/viewport_height",
	"display/window/size/mode",
	"display/window/vsync/vsync_mode",
	"physics/common/physics_ticks_per_second",
	"physics/2d/physics_engine",
	"rendering/renderer/rendering_method",
	"rendering/rendering_device/driver",
	"rendering/gl_compatibility/driver",
	"rendering/gl_compatibility/driver.windows",
	"rendering/anti_aliasing/quality/msaa_3d",
]

## Settings whose editor hint lists the values this binary offers.
const HINTED_SETTINGS: Array[String] = [
	"physics/3d/physics_engine",
	"physics/2d/physics_engine",
	"rendering/renderer/rendering_method",
	"rendering/rendering_device/driver",
	"rendering/rendering_device/driver.windows",
	"rendering/gl_compatibility/driver",
	"rendering/gl_compatibility/driver.windows",
]

const FEATURE_TAGS: Array[String] = [
	"editor",
	"debug",
	"release",
	"template",
	"template_debug",
	"template_release",
	"windows",
	"pc",
	"64",
	"x86_64",
	"single",
	"double",
	"threads",
	"nothreads",
]

## Files of the original project (commit d8ccdcf) that must stay byte-identical.
const ORIGINAL_FILES: Array[String] = [
	"project.godot",
	"icon.svg",
	"icon.svg.import",
	"new_script.gd",
	"new_script.gd.uid",
	".editorconfig",
]

const PROJECT_DIRS: Array[String] = ["addons", "assets", "resources", "scenes", "scripts", "tests"]

var _frames: int = 0
var _render_probe_label: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--render-probe="):
			_render_probe_label = _sanitize_label(arg.trim_prefix("--render-probe="))


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < SETTLE_FRAMES:
		return false
	var ok: bool = false
	if _render_probe_label.is_empty():
		ok = _write_audit()
	else:
		ok = _write_render_probe()
	quit(0 if ok else 1)
	return true


# ----------------------------------------------------------------------------- full audit

func _write_audit() -> bool:
	var property_infos: Dictionary = _property_infos()
	var project_file: Dictionary = _read_project_file()
	var explicit_settings: Dictionary = project_file.get("settings", {})
	var class_names: Array[String] = _sorted(ClassDB.get_class_list())
	var singleton_names: Array[String] = _sorted(Engine.get_singleton_list())
	var detail_classes: Array[String] = []
	detail_classes.append_array(REQUIRED_CLASSES)
	detail_classes.append_array(CONTEXT_CLASSES)

	var data: Dictionary = {
		"audit": {
			"task": TASK_ID,
			"script": "%s/engine_audit.gd" % OUT_DIR,
			"command": "tools/dev/godot --headless -s %s/engine_audit.gd" % OUT_DIR,
			"generated_utc": Time.get_datetime_string_from_system(true),
			"user_args": _packed_to_array(OS.get_cmdline_user_args()),
		},
		"engine": _engine(),
		"os": {
			"name": OS.get_name(),
			"version": OS.get_version(),
			"version_alias": OS.get_version_alias(),
			"distribution_name": OS.get_distribution_name(),
		},
		"display_and_rendering": _display_and_rendering(property_infos),
		"classes": _class_exists_map(REQUIRED_CLASSES),
		"class_details": _class_details(detail_classes),
		"class_count": class_names.size(),
		"multiplayer": _multiplayer(),
		"scripting": _scripting(),
		"physics": _physics(property_infos, class_names),
		"steam": _steam(class_names, singleton_names),
		"singletons": singleton_names,
		"input_map": _input_map(explicit_settings),
		"project_settings": _project_settings(explicit_settings),
		"project_file": project_file,
		"autoloads": _autoloads(explicit_settings),
		"repository": _repository(),
		"licenses": _licenses(),
	}

	var out_path: String = "%s/engine_audit.json" % OUT_DIR
	if not _write_json(out_path, data):
		return false
	var physics: Dictionary = data["physics"]
	var steam: Dictionary = data["steam"]
	var input_map: Dictionary = data["input_map"]
	var licenses: Dictionary = data["licenses"]
	print("ENGINE_AUDIT_OK file=%s version=%s debug_build=%s jolt_built_in=%s jolt_active=%s steam_binding_present=%s "
			% [out_path, str(Engine.get_version_info().get("string", "")), str(OS.is_debug_build()),
			str(physics.get("jolt_built_in", false)), str(physics.get("jolt_active_at_runtime", false)),
			str(steam.get("binding_present", false))]
			+ "input_actions=%d project_input_actions=%d explicit_settings=%d license_components=%d"
			% [int(input_map.get("action_count", 0)), int(input_map.get("project_defined_action_count", 0)),
			int(project_file.get("explicit_setting_count", 0)), int(licenses.get("component_count", 0))])
	return true


func _engine() -> Dictionary:
	var features: Dictionary = {}
	for tag: String in FEATURE_TAGS:
		features[tag] = OS.has_feature(tag)
	return {
		"version_info": _json_safe(Engine.get_version_info()),
		"architecture": Engine.get_architecture_name(),
		"is_debug_build": OS.is_debug_build(),
		"is_editor_hint": Engine.is_editor_hint(),
		"features": features,
	}


func _display_and_rendering(property_infos: Dictionary) -> Dictionary:
	var hints: Dictionary = {}
	for setting: String in HINTED_SETTINGS:
		hints[setting] = _hint_record(setting, property_infos)
	return {
		"display_server": DisplayServer.get_name(),
		"current_rendering_driver": RenderingServer.get_current_rendering_driver_name(),
		"current_rendering_method": RenderingServer.get_current_rendering_method(),
		"note": "A headless run has no adapter; rendered runs are recorded in render_probe_<label>.json.",
		"setting_hints": hints,
	}


func _class_exists_map(class_ids: Array[String]) -> Dictionary:
	var result: Dictionary = {}
	for class_id: String in class_ids:
		result[class_id] = ClassDB.class_exists(class_id)
	return result


func _class_details(class_ids: Array[String]) -> Dictionary:
	var result: Dictionary = {}
	for class_id: String in class_ids:
		var exists: bool = ClassDB.class_exists(class_id)
		var record: Dictionary = {"exists": exists}
		if exists:
			record["can_instantiate"] = ClassDB.can_instantiate(class_id)
			record["is_class_enabled"] = ClassDB.is_class_enabled(class_id)
			record["parent"] = String(ClassDB.get_parent_class(class_id))
		result[class_id] = record
	return result


func _multiplayer() -> Dictionary:
	var api: MultiplayerAPI = get_multiplayer()
	return {
		"multiplayer_peer_classes": _sorted(ClassDB.get_inheriters_from_class("MultiplayerPeer")),
		"multiplayer_api_classes": _sorted(ClassDB.get_inheriters_from_class("MultiplayerAPI")),
		"packet_peer_classes": _sorted(ClassDB.get_inheriters_from_class("PacketPeer")),
		"default_multiplayer_interface": String(MultiplayerAPI.get_default_interface()),
		"scene_tree_multiplayer_api_class": api.get_class() if api != null else "",
	}


func _scripting() -> Dictionary:
	var language_classes: Array[String] = []
	var language_count: int = Engine.get_script_language_count()
	for index: int in range(language_count):
		var language: ScriptLanguage = Engine.get_script_language(index)
		language_classes.append(language.get_class() if language != null else "")
	return {
		"script_classes": _sorted(ClassDB.get_inheriters_from_class("Script")),
		"script_language_count": language_count,
		"script_language_object_classes": language_classes,
		"recognized_script_extensions": _sorted(ResourceLoader.get_recognized_extensions_for_type("Script")),
		"gdscript_class_exists": ClassDB.class_exists("GDScript"),
		"csharp_class_exists": ClassDB.class_exists("CSharpScript"),
		"gdextension_class_exists": ClassDB.class_exists("GDExtension"),
		"loaded_gdextensions": _packed_to_array(GDExtensionManager.get_loaded_extensions()),
	}


func _physics(property_infos: Dictionary, class_names: Array[String]) -> Dictionary:
	var hint_3d: Dictionary = _hint_record("physics/3d/physics_engine", property_infos)
	var options_3d: Array = hint_3d.get("options", [])
	var jolt_settings: Array[String] = []
	for setting: Variant in property_infos:
		var setting_name: String = str(setting)
		if setting_name.begins_with(JOLT_SETTING_PREFIX):
			jolt_settings.append(setting_name)
	jolt_settings.sort()
	var jolt_classes: Array[String] = []
	for class_id: String in class_names:
		if class_id.containsn("jolt"):
			jolt_classes.append(class_id)
	var registered: bool = options_3d.has(JOLT_ENGINE_NAME)
	var selected: String = str(ProjectSettings.get_setting("physics/3d/physics_engine", ""))

	var server: Object = Engine.get_singleton("PhysicsServer3D") if Engine.has_singleton("PhysicsServer3D") else null
	var space_state_class: String = ""
	var world: World3D = root.world_3d
	if world != null:
		var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
		if space_state != null:
			space_state_class = space_state.get_class()

	return {
		"setting_physics_3d_engine": selected,
		"physics_3d_engine_hint_string": str(hint_3d.get("hint_string", "")),
		"physics_3d_engine_options": options_3d,
		"jolt_registered_as_3d_engine": registered,
		"jolt_project_setting_count": jolt_settings.size(),
		"jolt_project_settings": jolt_settings,
		"jolt_built_in": registered and not jolt_settings.is_empty(),
		"jolt_selected_by_project": selected == JOLT_ENGINE_NAME,
		"jolt_active_at_runtime": space_state_class.begins_with("Jolt"),
		"classes_containing_jolt": jolt_classes,
		"physics_server_3d_singleton_class": server.get_class() if server != null else "",
		"root_world_direct_space_state_class": space_state_class,
		"physics_ticks_per_second": Engine.physics_ticks_per_second,
		"check_explained": "jolt_built_in is true when the editor hint of physics/3d/physics_engine lists "
				+ "'Jolt Physics' (the engines registered in this binary) and settings under "
				+ "physics/jolt_physics_3d/ are registered. jolt_active_at_runtime is true when the direct "
				+ "space state object of the root viewport's 3D world reports a class name starting with "
				+ "'Jolt', which shows the server actually created for this run. "
				+ "physics_server_3d_singleton_class is informational.",
	}


func _steam(class_names: Array[String], singleton_names: Array[String]) -> Dictionary:
	var steam_classes: Array[String] = []
	for class_id: String in class_names:
		if class_id.containsn("steam"):
			steam_classes.append(class_id)
	var steam_singletons: Array[String] = []
	for singleton_id: String in singleton_names:
		if singleton_id.containsn("steam"):
			steam_singletons.append(singleton_id)
	var class_steam: bool = ClassDB.class_exists("Steam")
	var class_peer: bool = ClassDB.class_exists("SteamMultiplayerPeer")
	var singleton_steam: bool = Engine.has_singleton("Steam")
	var loaded_extensions: PackedStringArray = GDExtensionManager.get_loaded_extensions()
	return {
		"class_exists_Steam": class_steam,
		"class_exists_SteamMultiplayerPeer": class_peer,
		"has_singleton_Steam": singleton_steam,
		"classes_containing_steam": steam_classes,
		"singletons_containing_steam": steam_singletons,
		"addons_dir_exists": DirAccess.dir_exists_absolute("res://addons"),
		"loaded_gdextension_count": loaded_extensions.size(),
		"binding_present": class_steam or class_peer or singleton_steam or not steam_classes.is_empty()
				or not steam_singletons.is_empty(),
		"engine_build_label": str(Engine.get_version_info().get("build", "")),
		"note": "engine_build_label is the build name inside the engine version string. It is not a Steam API.",
	}


func _input_map(explicit_settings: Dictionary) -> Dictionary:
	var names: Array[String] = []
	for action: StringName in InputMap.get_actions():
		names.append(String(action))
	names.sort()
	var actions: Array[Dictionary] = []
	var without_ui_prefix: Array[String] = []
	for action_name: String in names:
		var events: Array[String] = []
		for event: InputEvent in InputMap.action_get_events(action_name):
			events.append(event.as_text())
		actions.append({
			"name": action_name,
			"deadzone": InputMap.action_get_deadzone(action_name),
			"events": events,
		})
		if not action_name.begins_with("ui_"):
			without_ui_prefix.append(action_name)
	var project_keys: Array[String] = []
	for key: Variant in explicit_settings:
		var key_name: String = str(key)
		if key_name.begins_with("input/"):
			project_keys.append(key_name.trim_prefix("input/"))
	project_keys.sort()
	return {
		"action_count": names.size(),
		"action_names": names,
		"actions": actions,
		"actions_without_ui_prefix": without_ui_prefix,
		"project_defined_actions": project_keys,
		"project_defined_action_count": project_keys.size(),
		"project_file_has_input_section": _project_file_has_section(explicit_settings, "input"),
	}


func _project_settings(explicit_settings: Dictionary) -> Dictionary:
	var ten: Dictionary = {}
	for setting: String in TEN_SETTINGS:
		ten[setting] = _setting_record(setting, explicit_settings)
	var context: Dictionary = {}
	for setting: String in CONTEXT_SETTINGS:
		context[setting] = _setting_record(setting, explicit_settings)
	return {
		"ten_original_settings": ten,
		"main_scene": _setting_record(MAIN_SCENE_SETTING, explicit_settings),
		"context_settings": context,
	}


func _setting_record(setting: String, explicit_settings: Dictionary) -> Dictionary:
	var present: bool = ProjectSettings.has_setting(setting)
	var value: Variant = ProjectSettings.get_setting(setting) if present else null
	return {
		"has_setting": present,
		"value": _json_safe(value),
		"type": type_string(typeof(value)),
		"text": var_to_str(value),
		"explicit_in_project_file": explicit_settings.has(setting),
	}


func _read_project_file() -> Dictionary:
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(PROJECT_FILE)
	var sections: Array[String] = []
	var settings: Dictionary = {}
	var top_level: Dictionary = {}
	if error == OK:
		for section: String in config.get_sections():
			if not section.is_empty():
				sections.append(section)
			for key: String in config.get_section_keys(section):
				var text: String = var_to_str(config.get_value(section, key))
				if section.is_empty():
					top_level[key] = text
				else:
					settings["%s/%s" % [section, key]] = text
	return {
		"path": PROJECT_FILE,
		"load_error": int(error),
		"sections": sections,
		"top_level_keys": top_level,
		"settings": settings,
		"explicit_setting_count": settings.size(),
		"sha256": FileAccess.get_sha256(PROJECT_FILE),
	}


func _autoloads(explicit_settings: Dictionary) -> Dictionary:
	var entries: Array[Dictionary] = []
	for property: Dictionary in ProjectSettings.get_property_list():
		var property_name: String = str(property.get("name", ""))
		if property_name.begins_with("autoload/"):
			entries.append({
				"name": property_name.trim_prefix("autoload/"),
				"value": str(ProjectSettings.get_setting(property_name, "")),
			})
	return {
		"count": entries.size(),
		"entries": entries,
		"project_file_has_autoload_section": _project_file_has_section(explicit_settings, "autoload"),
	}


func _repository() -> Dictionary:
	var files: Dictionary = {}
	for file_name: String in ORIGINAL_FILES:
		var path: String = "res://%s" % file_name
		var exists: bool = FileAccess.file_exists(path)
		files[file_name] = {
			"exists": exists,
			"size_bytes": FileAccess.get_size(path) if exists else -1,
			"sha256": FileAccess.get_sha256(path) if exists else "",
		}
	var dirs: Dictionary = {}
	for dir_name: String in PROJECT_DIRS:
		dirs[dir_name] = DirAccess.dir_exists_absolute("res://%s" % dir_name)
	return {
		"original_files": files,
		"project_dirs_exist": dirs,
		"note": "sha256 values are content hashes of working-tree files inside the repository.",
	}


func _licenses() -> Dictionary:
	var license_info: Dictionary = Engine.get_license_info()
	var license_names: Array[String] = []
	for key: Variant in license_info:
		license_names.append(str(key))
	license_names.sort()

	var components: Array[Dictionary] = []
	var expressions: Dictionary = {}
	for component: Dictionary in Engine.get_copyright_info():
		var parts: Array = component.get("parts", [])
		var licenses: Array[String] = []
		for part: Dictionary in parts:
			var expression: String = str(part.get("license", ""))
			if not licenses.has(expression):
				licenses.append(expression)
			expressions[expression] = int(expressions.get(expression, 0)) + 1
		components.append({
			"name": str(component.get("name", "")),
			"part_count": parts.size(),
			"licenses": licenses,
		})

	var expression_names: Array[String] = []
	for key: Variant in expressions:
		expression_names.append(str(key))
	expression_names.sort()
	var expression_parts: Dictionary = {}
	for expression_name: String in expression_names:
		expression_parts[expression_name] = expressions[expression_name]

	var engine_text: String = Engine.get_license_text()
	return {
		"license_info_keys": license_names,
		"license_info_count": license_names.size(),
		"component_count": components.size(),
		"copyright_components": components,
		"license_expression_part_counts": expression_parts,
		"engine_license_text_length": engine_text.length(),
		"engine_license_text_sha256": engine_text.sha256_text(),
		"engine_license_text_has_mit_grant": engine_text.contains("Permission is hereby granted, free of charge"),
		"note": "Component names and licence expressions only. Copyright statements and licence texts are "
				+ "available at run time from Engine.get_copyright_info() and Engine.get_license_info().",
	}


# ----------------------------------------------------------------------------- rendered probe

func _write_render_probe() -> bool:
	var headless: bool = DisplayServer.get_name() == "headless"
	var data: Dictionary = {
		"audit": {
			"task": TASK_ID,
			"script": "%s/engine_audit.gd" % OUT_DIR,
			"mode": "render_probe",
			"label": _render_probe_label,
			"generated_utc": Time.get_datetime_string_from_system(true),
			"user_args": _packed_to_array(OS.get_cmdline_user_args()),
		},
		"engine_version": str(Engine.get_version_info().get("string", "")),
		"is_debug_build": OS.is_debug_build(),
		"display_server": DisplayServer.get_name(),
		"headless": headless,
		"current_rendering_driver": RenderingServer.get_current_rendering_driver_name(),
		"current_rendering_method": RenderingServer.get_current_rendering_method(),
		"adapter_name": RenderingServer.get_video_adapter_name(),
		"adapter_vendor": RenderingServer.get_video_adapter_vendor(),
		"adapter_api_version": RenderingServer.get_video_adapter_api_version(),
		"adapter_type": int(RenderingServer.get_video_adapter_type()),
		"adapter_driver_info": _packed_to_array(OS.get_video_adapter_driver_info()),
		"root_size": [root.size.x, root.size.y],
		"frames_before_probe": _frames,
	}
	if not headless:
		var window_size: Vector2i = DisplayServer.window_get_size()
		data["window_size"] = [window_size.x, window_size.y]
		data["window_can_draw"] = DisplayServer.window_can_draw()
	var out_path: String = "%s/render_probe_%s.json" % [OUT_DIR, _render_probe_label]
	if not _write_json(out_path, data):
		return false
	print("RENDER_PROBE_OK file=%s display=%s driver=%s method=%s adapter=%s api=%s"
			% [out_path, DisplayServer.get_name(), RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			RenderingServer.get_video_adapter_api_version()])
	return true


# ----------------------------------------------------------------------------- helpers

## Maps every project setting name to its property info (type, hint, hint_string).
func _property_infos() -> Dictionary:
	var result: Dictionary = {}
	for property: Dictionary in ProjectSettings.get_property_list():
		result[str(property.get("name", ""))] = property
	return result


func _hint_record(setting: String, property_infos: Dictionary) -> Dictionary:
	if not property_infos.has(setting):
		return {"registered": false, "hint_string": "", "options": []}
	var property: Dictionary = property_infos[setting]
	var hint_string: String = str(property.get("hint_string", ""))
	var options: Array[String] = []
	for option: String in hint_string.split(",", false):
		options.append(option)
	return {
		"registered": true,
		"hint": int(property.get("hint", 0)),
		"hint_string": hint_string,
		"options": options,
		"value": _json_safe(ProjectSettings.get_setting(setting)),
	}


func _project_file_has_section(explicit_settings: Dictionary, section: String) -> bool:
	var prefix: String = "%s/" % section
	for key: Variant in explicit_settings:
		if str(key).begins_with(prefix):
			return true
	return false


func _sanitize_label(raw: String) -> String:
	var allowed: String = "abcdefghijklmnopqrstuvwxyz0123456789_"
	var result: String = ""
	for index: int in range(raw.length()):
		var character: String = raw.substr(index, 1).to_lower()
		if allowed.contains(character):
			result += character
	return result if not result.is_empty() else "probe"


func _sorted(values: PackedStringArray) -> Array[String]:
	var result: Array[String] = _packed_to_array(values)
	result.sort()
	return result


func _packed_to_array(values: PackedStringArray) -> Array[String]:
	var result: Array[String] = []
	for value: String in values:
		result.append(value)
	return result


## Converts engine values to plain JSON types (packed arrays to arrays, other types to text).
func _json_safe(value: Variant) -> Variant:
	match typeof(value):
		TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING:
			return value
		TYPE_STRING_NAME:
			return str(value)
		TYPE_PACKED_STRING_ARRAY:
			var packed: PackedStringArray = value
			return _packed_to_array(packed)
		TYPE_ARRAY:
			var source_array: Array = value
			var converted_array: Array = []
			for item: Variant in source_array:
				converted_array.append(_json_safe(item))
			return converted_array
		TYPE_DICTIONARY:
			var source_dictionary: Dictionary = value
			var converted_dictionary: Dictionary = {}
			for key: Variant in source_dictionary:
				converted_dictionary[str(key)] = _json_safe(source_dictionary[key])
			return converted_dictionary
		_:
			return var_to_str(value)


func _write_json(path: String, data: Dictionary) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		printerr("ENGINE_AUDIT_FAILED cannot open %s for writing (error %d)" % [path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(data, "  ") + "\n")
	file.close()
	return true
