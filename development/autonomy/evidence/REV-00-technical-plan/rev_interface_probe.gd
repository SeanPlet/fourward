extends SceneTree
## Reviewer probe of REV-00-technical-plan (session 2). Not game code. Read-only: it prints and writes nothing.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_interface_probe.gd
##
## Independent check of the twelve "gdscript" blocks of docs/ARCHITECTURE.md section 4 (acceptance criterion 4):
##  1. each block is compiled alone, exactly as written (expected to work only for a block that has no body-less
##     function and names no other proposed class);
##  2. all blocks are turned into inner classes of one script in two variants and compiled at the project's
##     warning levels and with debug/gdscript/warnings/untyped_declaration at 2:
##     variant ABSTRACT marks a body-less function with @abstract (the builder's method),
##     variant STUB gives every body-less function of a class that is not written as abstract a stub body, so
##     the class stays concrete as the document designs it;
##  3. a control with one untyped member must fail at level 2;
##  4. SimulationConfig.seconds_to_ticks is called for every duration that 01_FLOW_AND_MOVEMENT.md gives in
##     seconds, at 60 and at 120 ticks per second (TD-002 item 5).
## Project settings are changed in memory only; ProjectSettings.save() is never called.
## It reads nothing outside res://.

const DOCUMENT: String = "res://docs/ARCHITECTURE.md"
const MOVEMENT_SPEC: String = "res://Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md"
const KEY_UNTYPED: String = "debug/gdscript/warnings/untyped_declaration"


func _initialize() -> void:
	_run()


func _compile(source: String) -> GDScript:
	var script: GDScript = GDScript.new()
	script.source_code = source
	if script.reload() != OK:
		return null
	return script


func _set_and_wait(setting: String, value: Variant) -> void:
	ProjectSettings.set_setting(setting, value)
	await process_frame


func _read_blocks(text: String) -> Array[PackedStringArray]:
	var blocks: Array[PackedStringArray] = []
	var current: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for raw_line: String in text.split("\n"):
		var line: String = raw_line.trim_suffix("\r")
		if not inside and line.strip_edges() == "```gdscript":
			inside = true
			current = PackedStringArray()
		elif inside and line.strip_edges() == "```":
			inside = false
			blocks.append(current)
		elif inside:
			current.append(line)
	return blocks


func _stub_for(signature: String) -> String:
	var arrow: int = signature.rfind("->")
	var type_name: String = "void"
	if arrow >= 0:
		type_name = signature.substr(arrow + 2).strip_edges()
	if type_name == "void":
		return "pass"
	if type_name == "int":
		return "return 0"
	if type_name == "float":
		return "return 0.0"
	if type_name == "bool":
		return "return false"
	if type_name == "Error":
		return "return OK"
	if type_name == "PackedByteArray":
		return "return PackedByteArray()"
	if type_name.begins_with("Array["):
		return "return []"
	return "return null"


## Returns a dictionary with: name, base, written_abstract, bodyless, abstract_source, stub_source.
func _convert(block: PackedStringArray) -> Dictionary:
	var class_identifier: String = ""
	var base: String = ""
	var written_abstract: bool = false
	var bodyless: int = 0
	var abstract_body: PackedStringArray = PackedStringArray()
	var stub_body: PackedStringArray = PackedStringArray()
	for line: String in block:
		if line == "@abstract":
			written_abstract = true
		elif line.begins_with("class_name "):
			class_identifier = line.trim_prefix("class_name ").strip_edges()
		elif line.begins_with("extends "):
			base = line.trim_prefix("extends ").strip_edges()
		elif line.begins_with("@abstract func "):
			abstract_body.append("\t" + line)
			stub_body.append("\t" + line)
		elif line.begins_with("func ") and not line.ends_with(":"):
			bodyless += 1
			abstract_body.append("\t@abstract " + line)
			stub_body.append("\t" + line + ":")
			stub_body.append("\t\t" + _stub_for(line))
		elif line.strip_edges() == "":
			abstract_body.append("")
			stub_body.append("")
		else:
			abstract_body.append("\t" + line)
			stub_body.append("\t" + line)
	var header: String = "class " + class_identifier + " extends " + base + ":\n"
	var abstract_source: String = ""
	if written_abstract or bodyless > 0:
		abstract_source += "@abstract\n"
	abstract_source += header + "\n".join(abstract_body) + "\n"
	var stub_source: String = ""
	if written_abstract:
		stub_source += "@abstract\n"
	stub_source += header + "\n".join(stub_body) + "\n"
	return {
		"name": class_identifier,
		"base": base,
		"written_abstract": written_abstract,
		"bodyless": bodyless,
		"abstract_source": abstract_source,
		"stub_source": stub_source,
	}


func _durations_of_movement_spec() -> Array[float]:
	var values: Array[float] = []
	var text: String = FileAccess.get_file_as_string(MOVEMENT_SPEC)
	var group_pattern: RegEx = RegEx.create_from_string(
			"((?:\\d+(?:\\.\\d+)?\\s?(?:/|–|-|to)\\s?)*\\d+(?:\\.\\d+)?)\\s?(s|ms)\\b")
	var number_pattern: RegEx = RegEx.create_from_string("\\d+(?:\\.\\d+)?")
	for found: RegExMatch in group_pattern.search_all(text):
		var unit: String = found.get_string(2)
		for number: RegExMatch in number_pattern.search_all(found.get_string(1)):
			var seconds: float = number.get_string(0).to_float()
			if unit == "ms":
				seconds /= 1000.0
			if not values.has(seconds):
				values.append(seconds)
	values.sort()
	return values


func _run() -> void:
	var version: Dictionary = Engine.get_version_info()
	print("REV_INTERFACE_PROBE engine=", version["string"], " document=", DOCUMENT)
	var blocks: Array[PackedStringArray] = _read_blocks(FileAccess.get_file_as_string(DOCUMENT))
	print("BLOCKS found=", blocks.size())

	var abstract_script: String = "extends RefCounted\n"
	var stub_script: String = "extends RefCounted\n"
	var incomplete: int = 0
	var bodyless_total: int = 0
	var converted: Array[Dictionary] = []
	for block: PackedStringArray in blocks:
		var info: Dictionary = _convert(block)
		converted.append(info)
		var class_identifier: String = info["name"]
		var base: String = info["base"]
		var bodyless: int = info["bodyless"]
		if class_identifier == "" or base == "":
			incomplete += 1
		bodyless_total += bodyless
		abstract_script += "\n\n" + String(info["abstract_source"])
		stub_script += "\n\n" + String(info["stub_source"])

	# 1. Each block alone, exactly as written. Errors are expected for some blocks, so they are not printed.
	Engine.print_error_messages = false
	for index: int in blocks.size():
		var info: Dictionary = converted[index]
		var alone: GDScript = _compile("\n".join(blocks[index]) + "\n")
		print("BLOCK name=", info["name"], " extends=", info["base"], " lines=", blocks[index].size(),
				" written_abstract=", info["written_abstract"], " bodyless_functions=", info["bodyless"],
				" compiles_alone_as_written=", alone != null)
	Engine.print_error_messages = true

	# 2. Both variants at the project's levels and at level 2.
	var original_level: int = ProjectSettings.get_setting(KEY_UNTYPED)
	var abstract_default: GDScript = _compile(abstract_script)
	var stub_default: GDScript = _compile(stub_script)
	await _set_and_wait(KEY_UNTYPED, 2)
	var abstract_strict: GDScript = _compile(abstract_script)
	var stub_strict: GDScript = _compile(stub_script)

	# 3. Control.
	Engine.print_error_messages = false
	var control: GDScript = _compile(stub_script + "\n\nclass UntypedControl extends RefCounted:\n\tvar x = 1\n")
	Engine.print_error_messages = true
	await _set_and_wait(KEY_UNTYPED, original_level)

	print("VARIANT_ABSTRACT project_level=", original_level, " compiles_at_project_levels=", abstract_default != null,
			" compiles_with_untyped_declaration_2=", abstract_strict != null)
	print("VARIANT_STUB project_level=", original_level, " compiles_at_project_levels=", stub_default != null,
			" compiles_with_untyped_declaration_2=", stub_strict != null)
	print("CONTROL untyped_member_added compiles_with_untyped_declaration_2=", control != null)

	# 4. The tick conversion of the SimulationConfig block, run for the durations of 01.
	var conversion_ok: bool = false
	if stub_default != null:
		var constants: Dictionary = stub_default.get_script_constant_map()
		var config_class: GDScript = constants.get("SimulationConfig")
		if config_class != null:
			var config: Object = config_class.new()
			print("CONFIG defaults ticks_per_second=", config.get("ticks_per_second"), " max_ticks_per_frame=",
					config.get("max_ticks_per_frame"), " max_replay_ticks=", config.get("max_replay_ticks"))
			var durations: Array[float] = _durations_of_movement_spec()
			var not_whole_at_60: PackedStringArray = PackedStringArray()
			var not_whole_at_120: PackedStringArray = PackedStringArray()
			for seconds: float in durations:
				config.set("ticks_per_second", 60)
				var ticks_60: int = config.call("seconds_to_ticks", seconds)
				config.set("ticks_per_second", 120)
				var ticks_120: int = config.call("seconds_to_ticks", seconds)
				var exact_60: float = seconds * 60.0
				var exact_120: float = seconds * 120.0
				var whole_60: bool = absf(exact_60 - roundf(exact_60)) < 0.000001
				var whole_120: bool = absf(exact_120 - roundf(exact_120)) < 0.000001
				if not whole_60:
					not_whole_at_60.append("%s s = %s -> %d" % [str(seconds), str(snappedf(exact_60, 0.001)), ticks_60])
				if not whole_120:
					not_whole_at_120.append(
							"%s s = %s -> %d" % [str(seconds), str(snappedf(exact_120, 0.001)), ticks_120])
				print("DURATION seconds=", seconds, " exact_at_60=", snappedf(exact_60, 0.001), " ticks_at_60=", ticks_60,
						" exact_at_120=", snappedf(exact_120, 0.001), " ticks_at_120=", ticks_120)
			print("NOT_WHOLE_AT_60 count=", not_whole_at_60.size(), ": ", ", ".join(not_whole_at_60))
			print("NOT_WHOLE_AT_120 count=", not_whole_at_120.size(), ": ", ", ".join(not_whole_at_120))
			config.set("ticks_per_second", 60)
			print("RACE_TICKS at_60 75s=", config.call("seconds_to_ticks", 75.0), " 110s=",
					config.call("seconds_to_ticks", 110.0), " minimum_for_0.001s=", config.call("seconds_to_ticks", 0.001))
			conversion_ok = true

	var ok: bool = (blocks.size() == 12 and incomplete == 0 and abstract_default != null and abstract_strict != null
			and stub_default != null and stub_strict != null and control == null and conversion_ok)
	print("SUMMARY blocks=", blocks.size(), " incomplete=", incomplete, " bodyless_functions_total=", bodyless_total)
	if ok:
		print("REV_INTERFACE_PROBE_OK")
		quit(0)
	else:
		print("REV_INTERFACE_PROBE_FAILED")
		quit(1)
