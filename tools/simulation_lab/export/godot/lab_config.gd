class_name LabConfig
extends RefCounted
## Reads the simulation lab's exported JSON into typed dictionaries.
##
## NOT YET RUN IN GODOT: written beside the lab, where no Godot binary was available. It sits under
## tools/simulation_lab (.gdignore), so the game cannot load it by accident. Before use, move it into
## scripts/, add a test under tests/ and run tools/dev/run_tests.

const SCHEMA: int = 1


## The whole document, or an empty dictionary with an error when it is not one of ours.
static func read(path: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("LabConfig: cannot read %s" % path)
		return {}
	var data: Variant = JSON.parse_string(text)
	if data is not Dictionary or int((data as Dictionary).get("schema", 0)) != SCHEMA:
		push_error("LabConfig: %s is not a schema %d document" % [path, SCHEMA])
		return {}
	return data as Dictionary


## Copies the values whose names match exported properties of [param target], and returns the names
## that matched nothing, so that a caller can fail loudly instead of ignoring a typo.
static func apply(values: Dictionary, target: Resource) -> PackedStringArray:
	var known: Dictionary[StringName, bool] = {}
	for property: Dictionary in target.get_property_list():
		known[StringName(property["name"])] = true
	var unknown: PackedStringArray = []
	for key: String in values:
		if known.has(StringName(key)):
			target.set(StringName(key), values[key])
		else:
			unknown.append(key)
	return unknown
