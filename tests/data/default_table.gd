extends RefCounted
## Helper of the data suites (docs/TECHNICAL_PLAN.md TD-007: "a test compares them with a table
## that cites the pack clause"). A suite holds one table per tunables class. Each row is a
## dictionary with the keys
##   `property`: the exported property;
##   `value`: its starting value, with the type of the property;
##   `file`: the document that gives the value, as a `res://` path;
##   `clause`: where in that document, for the reader;
##   `fragment`: text that stands in that document and holds the value;
##   `group`: a text that the name of the property's export group contains.
## Every function returns the problems it found; an empty result is a pass.
## Bound by path: `preload("res://tests/data/default_table.gd")`.

const ROW_KEYS: PackedStringArray = ["property", "value", "file", "clause", "fragment", "group"]


## Rows that lack a key, and properties with more than one row.
static func table_problems(rows: Array[Dictionary]) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var seen: Dictionary[String, bool] = {}
	for index: int in rows.size():
		for key: String in ROW_KEYS:
			if not rows[index].has(key):
				problems.append("row %d has no %s" % [index, key])
		var property: String = str(rows[index].get("property", ""))
		if seen.has(property):
			problems.append("%s has two rows" % property)
		seen[property] = true
	return problems


## Properties of `resource` whose value is not the value of their row, in type or in value.
static func value_problems(resource: Resource, rows: Array[Dictionary]) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	for row: Dictionary in rows:
		var property: String = row["property"]
		var actual: Variant = resource.get(property)
		var expected: Variant = row["value"]
		if typeof(actual) != typeof(expected) or actual != expected:
			problems.append("%s is %s (%s), its row says %s (%s)" % [property, actual,
					type_string(typeof(actual)), expected, type_string(typeof(expected))])
	return problems


## Exported properties without a row, rows without an exported property, and properties whose
## export group does not contain the `group` text of their row.
static func coverage_problems(resource: Resource, rows: Array[Dictionary]) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var groups: Dictionary[String, String] = exported_properties(resource)
	var row_names: Dictionary[String, bool] = {}
	for row: Dictionary in rows:
		var property: String = row["property"]
		row_names[property] = true
		if not groups.has(property):
			problems.append("the row %s names no exported property" % property)
		elif not group_matches(groups[property], str(row["group"])):
			problems.append("%s is in the export group '%s', its row says '%s'"
					% [property, groups[property], row["group"]])
	for property: String in groups:
		if not row_names.has(property):
			problems.append("the exported property %s has no row" % property)
	return problems


## Rows whose `fragment` does not stand in their `file`. Runs of white space count as one
## space, so a fragment may run over a line break of the document.
static func citation_problems(rows: Array[Dictionary]) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var texts: Dictionary[String, String] = {}
	for row: Dictionary in rows:
		var file: String = row["file"]
		if not texts.has(file):
			texts[file] = single_spaced(FileAccess.get_file_as_string(file))
		var fragment: String = single_spaced(str(row["fragment"]))
		if texts[file].is_empty():
			problems.append("%s: the file %s is missing or empty" % [row["property"], file])
		elif fragment.is_empty() or not texts[file].contains(fragment):
			problems.append("%s: '%s' does not stand in %s" % [row["property"], fragment, file])
	return problems


## Properties that the text of a data file does not set explicitly. The data files of the
## tunables write every value, so that a changed script default cannot change the data.
static func explicit_value_problems(path: String, rows: Array[Dictionary]) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	for row: Dictionary in rows:
		var prefix: String = "%s = " % row["property"]
		var found: bool = false
		for line: String in lines:
			if line.begins_with(prefix):
				found = true
				break
		if not found:
			problems.append("%s does not set %s" % [path, row["property"]])
	return problems


## The exported properties of the script of `resource`, each with the name of its export group
## ("" outside a group).
static func exported_properties(resource: Resource) -> Dictionary[String, String]:
	var found: Dictionary[String, String] = {}
	var script: Script = resource.get_script() as Script
	if script == null:
		return found
	var group: String = ""
	var exported: int = PROPERTY_USAGE_SCRIPT_VARIABLE | PROPERTY_USAGE_STORAGE
	for property: Dictionary in script.get_script_property_list():
		var usage: int = property["usage"]
		if (usage & PROPERTY_USAGE_GROUP) != 0:
			group = str(property["name"])
		elif (usage & exported) == exported:
			found[str(property["name"])] = group
	return found


## A row with the group text "" stands for a property outside every export group. (The engine's
## `String.contains("")` is false, so the empty text needs its own case.)
static func group_matches(actual_group: String, row_group: String) -> bool:
	if row_group.is_empty():
		return actual_group.is_empty()
	return actual_group.contains(row_group)


static func single_spaced(text: String) -> String:
	var plain: String = text.replace("\r", " ").replace("\n", " ").replace("\t", " ")
	return " ".join(plain.split(" ", false))
