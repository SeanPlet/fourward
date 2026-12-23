extends RefCounted
## Helper of the suites that must cover every field of a state or message class: it lists the
## variables that the script of an object declares, so that a field added later fails the suite
## that does not know it yet. Bound by path: `preload("res://tests/core/script_fields.gd")`.


## The names of the variables declared by the script of `object`, in the order of declaration.
static func names_of(object: Object) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	var script: Script = object.get_script() as Script
	if script == null:
		return names
	for property: Dictionary in script.get_script_property_list():
		if (int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
			names.append(str(property["name"]))
	return names


## The names of the variables whose values are equal in the two objects.
static func equal_fields(first: Object, second: Object) -> PackedStringArray:
	var equal: PackedStringArray = PackedStringArray()
	for field: String in names_of(first):
		var a: Variant = first.get(field)
		var b: Variant = second.get(field)
		if typeof(a) == typeof(b) and a == b:
			equal.append(field)
	return equal


## The names of the variables whose values differ between the two objects.
static func different_fields(first: Object, second: Object) -> PackedStringArray:
	var different: PackedStringArray = PackedStringArray()
	var equal: PackedStringArray = equal_fields(first, second)
	for field: String in names_of(first):
		if not equal.has(field):
			different.append(field)
	return different
