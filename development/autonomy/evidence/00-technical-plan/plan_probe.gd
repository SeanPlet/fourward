extends SceneTree
## Evidence probe of task 00-technical-plan. Not game code.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/plan_probe.gd
## Project settings are changed in memory only; ProjectSettings.save() is never called.
## It reads nothing outside res:// and prints no path outside res://.

const WARN_PREFIX: String = "debug/gdscript/warnings/"
const EVIDENCE_DIR: String = "res://development/autonomy/evidence/00-technical-plan/"
const UNTYPED_SOURCE: String = "extends RefCounted\nvar x = 1\n"


func _initialize() -> void:
	_run()


func _compiles(source: String) -> bool:
	var script: GDScript = GDScript.new()
	script.source_code = source
	return script.reload() == OK


func _loads_valid(path: String) -> bool:
	var loaded: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	var script: GDScript = loaded as GDScript
	return script != null and script.can_instantiate()


func _set_and_wait(setting: String, value: Variant) -> void:
	ProjectSettings.set_setting(setting, value)
	await process_frame


func _run() -> void:
	var version: Dictionary = Engine.get_version_info()
	print("PLAN_PROBE engine=", version["string"])

	# (a) Meaning of the warning levels, taken from the property hints.
	var level_settings: PackedStringArray = PackedStringArray()
	for info: Dictionary in ProjectSettings.get_property_list():
		var setting_name: String = info["name"]
		if not setting_name.begins_with(WARN_PREFIX):
			continue
		var short_name: String = setting_name.trim_prefix(WARN_PREFIX)
		if short_name in ["untyped_declaration", "unused_parameter", "directory_rules", "enable"]:
			print("HINT ", setting_name, " type=", info["type"], " hint=", info["hint"],
					" hint_string=", info["hint_string"], " value=", ProjectSettings.get_setting(setting_name))
		if int(info["type"]) == TYPE_INT:
			level_settings.append(setting_name)
	print("WARNING_LEVEL_SETTINGS count=", level_settings.size())

	# (b) Control: does a level changed at run time reach the compiler, and how is the error reported?
	var key_untyped: String = WARN_PREFIX + "untyped_declaration"
	var original_untyped: int = ProjectSettings.get_setting(key_untyped)
	var control_level_0: bool = _compiles(UNTYPED_SOURCE)
	await _set_and_wait(key_untyped, 1)
	var control_level_1: bool = _compiles(UNTYPED_SOURCE)
	await _set_and_wait(key_untyped, 2)
	print("CONTROL_ERROR_TEXT_BEGIN")
	var control_level_2: bool = _compiles(UNTYPED_SOURCE)
	print("CONTROL_ERROR_TEXT_END")
	await _set_and_wait(key_untyped, original_untyped)
	print("CONTROL untyped_source compiles_at_level_0=", control_level_0, " level_1=", control_level_1,
			" level_2=", control_level_2)

	# (c) Which warnings does new_script.gd trigger? Each level setting is raised to 2 alone.
	Engine.print_error_messages = false
	var new_script_source: String = FileAccess.get_file_as_string("res://new_script.gd")
	var new_script_baseline: bool = _compiles(new_script_source)
	var triggered: PackedStringArray = PackedStringArray()
	for setting_name: String in level_settings:
		var original_level: int = ProjectSettings.get_setting(setting_name)
		await _set_and_wait(setting_name, 2)
		if not _compiles(new_script_source):
			triggered.append(setting_name.trim_prefix(WARN_PREFIX))
		ProjectSettings.set_setting(setting_name, original_level)
	await process_frame
	print("NEW_SCRIPT compiles_with_project_levels=", new_script_baseline,
			" fails_when_this_warning_is_an_error=", triggered)

	# (d) Do the evidence scripts of earlier tasks compile when untyped_declaration is an error?
	var old_scripts: PackedStringArray = PackedStringArray([
		"res://development/autonomy/evidence/PLAN-00/probe_engine.gd",
		"res://development/autonomy/evidence/PLAN-00/probe_scene.gd",
		"res://development/autonomy/evidence/00-repo-audit/engine_audit.gd",
		"res://development/autonomy/evidence/00-visual-reference-map/reference_probe.gd",
		"res://development/autonomy/evidence/00-visual-reference-map/glb_probe.gd",
		"res://development/autonomy/evidence/00-visual-reference-map/font_probe.gd",
	])
	for path: String in old_scripts:
		var source: String = FileAccess.get_file_as_string(path)
		var at_default: bool = _compiles(source)
		await _set_and_wait(key_untyped, 2)
		var at_error: bool = _compiles(source)
		await _set_and_wait(key_untyped, original_untyped)
		print("OLD_SCRIPT ", path.trim_prefix("res://development/autonomy/evidence/"),
				" compiles_at_default=", at_default, " compiles_with_untyped_error=", at_error)

	# (d2) Can a directory rule exempt res://development from the raised level?
	var rules_key: String = WARN_PREFIX + "directory_rules"
	var original_rules: Dictionary = ProjectSettings.get_setting(rules_key)
	var fixture: String = EVIDENCE_DIR + "untyped_fixture.gd"
	var fixture_default_levels: bool = _loads_valid(fixture)
	await _set_and_wait(key_untyped, 2)
	var fixture_error_level: bool = _loads_valid(fixture)
	var rules: Dictionary = original_rules.duplicate()
	rules["res://development"] = 0
	await _set_and_wait(rules_key, rules)
	var fixture_rule_0: bool = _loads_valid(fixture)
	await _set_and_wait(rules_key, original_rules)
	await _set_and_wait(key_untyped, original_untyped)
	print("DIRECTORY_RULES fixture_valid_at_project_levels=", fixture_default_levels,
			" with_untyped_error=", fixture_error_level,
			" with_untyped_error_and_rule_development_0=", fixture_rule_0)
	Engine.print_error_messages = true

	# (e) Where does the engine write the keys this plan adds? Saved to a probe file, never to project.godot.
	ProjectSettings.set_setting(key_untyped, 2)
	ProjectSettings.set_setting("display/window/size/viewport_width", 1920)
	ProjectSettings.set_setting("display/window/size/viewport_height", 1080)
	var order_file: String = EVIDENCE_DIR + "settings_order_probe.godot"
	var save_error: Error = ProjectSettings.save_custom(order_file)
	print("SAVE_CUSTOM error=", save_error)
	print("SETTINGS_ORDER_BEGIN")
	print(FileAccess.get_file_as_string(order_file))
	print("SETTINGS_ORDER_END")

	# (f) Number widths in this single-precision build.
	var big_float: float = 16777217.0
	var big_vector: Vector3 = Vector3(16777217.0, 0.0, 0.0)
	var big_int: int = 9007199254740993
	print("NUMBERS scalar_float_keeps_16777217=", big_float != 16777216.0,
			" vector3_component_keeps_16777217=", big_vector.x != 16777216.0, " int_2pow53_plus_1=", big_int)

	# (g) Seeded generator repeatability inside one process.
	var rng_a: RandomNumberGenerator = RandomNumberGenerator.new()
	var rng_b: RandomNumberGenerator = RandomNumberGenerator.new()
	rng_a.seed = 20261219
	rng_b.seed = 20261219
	var values: PackedInt64Array = PackedInt64Array()
	var generators_equal: bool = true
	for index: int in 4:
		var value: int = rng_a.randi()
		values.append(value)
		generators_equal = generators_equal and value == rng_b.randi()
	print("RNG seed=20261219 first_randi=", values, " two_generators_equal=", generators_equal,
			" state_after=", rng_a.state)

	# (h) Engine defaults that the tick decision refers to.
	print("ENGINE physics_ticks_per_second=", Engine.physics_ticks_per_second,
			" max_physics_steps_per_frame=", Engine.max_physics_steps_per_frame,
			" physics_jitter_fix=", Engine.physics_jitter_fix)

	# (i) Indicative cost of scalar GDScript arithmetic (toy loop; not the game simulation).
	var box_starts: PackedFloat64Array = PackedFloat64Array()
	for index: int in 8:
		box_starts.append(20.0 + 10.0 * float(index))
	var s: float = 0.0
	var lateral: float = 0.0
	var hits: int = 0
	var steps: int = 200000
	var started_usec: int = Time.get_ticks_usec()
	for step_index: int in steps:
		s += 18.0 / 60.0
		lateral = lerpf(lateral, 2.2, 0.1)
		if s > 100.0:
			s -= 100.0
		for box_index: int in 8:
			var box_start: float = box_starts[box_index]
			if s + 0.4 > box_start and s - 0.4 < box_start + 1.0 and absf(lateral) < 1.1:
				hits += 1
	var elapsed_usec: int = Time.get_ticks_usec() - started_usec
	print("MICROBENCH toy_steps=", steps, " total_usec=", elapsed_usec,
			" usec_per_step=", float(elapsed_usec) / float(steps), " hits=", hits)

	print("PLAN_PROBE_OK")
	quit(0)
