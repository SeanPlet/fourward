extends RefCounted
## Text scans for the layer rules R1, R2, R5, R6, R9 and R12 of docs/ARCHITECTURE.md section 3 and
## for the scene change that TD-008 forbids, and readers of the two layer tables of that
## document. R6 is scanned for the folders that a test names (`state_write_findings`).
## The suites of tests/architecture call them for the project (`root` is "res://") and for the
## small trees under tests/architecture/fixtures, which show that each check finds what it is
## there to find.
## Bound by path: `preload("res://tests/architecture/architecture_scan.gd")`.
##
## A scan reads text and loads no script. Comments and the content of string literals are taken
## out before identifiers are compared, and an identifier is compared as a whole: `InputFrame`
## is not `Input`. A layer is one of the letters of ARCHITECTURE section 2.1. `layers` maps the
## name of a folder under `<root>/scripts` to its letter. Every finding is one line of text:
## `<path below root>:<line> <rule>: <what>`.

const SIMULATION: String = "S"
const NETWORK: String = "N"
const PRESENTATION: String = "P"
const TOOLS: String = "T"
const LAYER_LETTERS: PackedStringArray = ["S", "N", "P", "T"]

## R2: "S code uses value types, containers, `RefCounted`, `Resource` and seeded
## `RandomNumberGenerator` objects." Any other engine class that an S script names is a finding.
## A task that needs another class adds it here and records why in ARCHITECTURE section 3.3.
const SIMULATION_ENGINE_CLASSES: PackedStringArray = [
	"RefCounted", "Resource", "RandomNumberGenerator",
]
## The names that R2 forbids outright. The class check finds most of them too; they are listed
## so that the scan does not depend on what the engine build registers.
const SIMULATION_FORBIDDEN_NAMES: PackedStringArray = [
	"Node", "Input", "RenderingServer", "PhysicsServer3D", "AudioServer", "DisplayServer",
	"Time", "OS", "Engine", "ProjectSettings",
]
## Found also after a dot: the scene tree, and the two container methods that draw from the
## engine's global random source and take no generator (TD-003: "and their relatives").
const SIMULATION_FORBIDDEN_MEMBERS: PackedStringArray = ["get_tree", "shuffle", "pick_random"]
## The global random functions of R2, and `randfn`. Found unless they follow a dot:
## `generator.randi()` draws from a seeded stream, `randi()` does not.
const GLOBAL_RANDOM_FUNCTIONS: PackedStringArray = [
	"randi", "randf", "randi_range", "randf_range", "randfn", "randomize", "rand_from_seed",
	"seed",
]
## The one simulation script that makes generators; it sets every seed explicitly (TD-003).
const GENERATOR_FACTORY: String = "scripts/core/random_streams.gd"
## R5: "N never reads a clock: its caller passes the time".
const NETWORK_FORBIDDEN_NAMES: PackedStringArray = ["Time"]
## R9: the T folder whose classes no script outside it names (TD-014), the folder of the
## suites, and the folders of fixture scripts, which break rules on purpose.
const DEBUG_FOLDER: String = "debug"
const TESTS_FOLDER: String = "tests"
const FIXTURES_FOLDER: String = "fixtures"
## A script without any of these texts holds no path that R9 could judge.
const PATH_MARKS: PackedStringArray = ["res://scripts/", "res://scenes/", "res://tests", "uid://"]
## TD-008: the methods of the scene tree that replace the current scene start like this.
const SCENE_CHANGE_PREFIX: String = "change_scene_to_"
## R6: the methods that write a simulation state as a whole, and the setters that write a member
## by its name. Found after a dot.
const STATE_WRITING_METHODS: PackedStringArray = [
	"copy_from", "read_from", "reset_to_lane", "set", "set_indexed", "set_deferred",
]
## R6: an assignment, with its target: a name followed by members and indexes. `==`, `!=`, `<=`,
## `>=` and `:=` are no assignment.
const ASSIGNMENT_PATTERN: String = ("(?<![A-Za-z0-9_.])(?<target>[A-Za-z_][A-Za-z0-9_]*"
		+ "(?:[ \\t]*\\.[ \\t]*[A-Za-z_][A-Za-z0-9_]*|[ \\t]*\\[[^\\]\\n]*\\])*)[ \\t]*"
		+ "(?:\\*\\*=|<<=|>>=|[-+*/%&|^]=|=)(?!=)")
const INDEX_PATTERN: String = "\\[[^\\]\\n]*\\]"
## R6: a field of a state script is a `var` declared at the top level of the script.
const FIELD_PATTERN: String = ("(?m)^(?:@[A-Za-z_]+(?:\\([^)\\n]*\\))?[ \\t]+)*"
		+ "var[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")

const NEWLINE: int = 10
const DOUBLE_QUOTE: int = 34
const HASH: int = 35
const SINGLE_QUOTE: int = 39
const DOT: int = 46
const BACKSLASH: int = 92
## Characters that may stand between a dot and the member that follows it.
const GAP_CHARACTERS: PackedInt32Array = [9, 10, 13, 32, 92]

const IDENTIFIER_PATTERN: String = "(?<![A-Za-z0-9_])[A-Za-z_][A-Za-z0-9_]*"
const CLASS_NAME_PATTERN: String = "(?m)^class_name\\s+([A-Za-z_][A-Za-z0-9_]*)"
const GENERATOR_NEW_PATTERN: String = "(?<![A-Za-z0-9_])RandomNumberGenerator\\s*\\.\\s*new\\b"
const BACKTICKED_PATTERN: String = "`([^`]+)`"

## `split_source` and `identifiers` are pure functions of their text, and the scans of the suites
## read the same scripts several times: each text is split, and each code read for identifiers,
## once per run (task 02-flow-hud-feedback: the time of the default run). The results are only
## read, never changed, by the scans and the suites.
static var _split_cache: Dictionary[String, Dictionary] = {}
static var _identifier_cache: Dictionary[String, Array] = {}
static var _mark_patterns: Dictionary[String, RegEx] = {}
## The findings of R9 of each tree and layer table before the exceptions (`_tools_entries`).
static var _tools_cache: Dictionary[String, Array] = {}
## The marks of `_split` in code (a comment or a quote) and inside a string of each quote (a
## backslash, a line break, the quote).
const CODE_MARKS_PATTERN: String = "[#\"']"
const DOUBLE_QUOTED_MARKS_PATTERN: String = "[\\\\\\n\"]"
const SINGLE_QUOTED_MARKS_PATTERN: String = "[\\\\\\n']"


## Splits GDScript source into `{"code": String, "strings": Array[Dictionary]}`. `code` is the
## source without its comments and with the content of every string literal replaced by spaces;
## line breaks stay, so a line number of `code` is a line number of the file. Each entry of
## `strings` is `{"line": int, "text": String}`: one string literal and the line it starts on.
static func split_source(source: String) -> Dictionary:
	if _split_cache.has(source):
		return _split_cache[source]
	var parts: Dictionary = _split(source)
	_split_cache[source] = parts
	return parts


## The split jumps from one mark to the next (a comment or a quote; inside a string a backslash,
## a line break or its quote) and counts the line breaks between them, instead of reading every
## character in GDScript.
static func _split(source: String) -> Dictionary:
	var pieces: PackedStringArray = PackedStringArray()
	var strings: Array[Dictionary] = []
	var length: int = source.length()
	var marks: RegEx = _marks(CODE_MARKS_PATTERN)
	var index: int = 0
	var copied_to: int = 0
	var line: int = 1
	var counted_to: int = 0
	while index < length:
		var hit: RegExMatch = marks.search(source, index)
		if hit == null:
			break
		index = hit.get_start()
		if index > counted_to:
			line += source.count("\n", counted_to, index)
			counted_to = index
		if source.unicode_at(index) == HASH:
			var comment_end: int = source.find("\n", index)
			if comment_end < 0:
				comment_end = length
			pieces.append(source.substr(copied_to, index - copied_to))
			copied_to = comment_end
			index = comment_end
		else:
			var quote: String = source.substr(index, 1)
			var delimiter: String = quote
			if source.substr(index, 3) == quote.repeat(3):
				delimiter = quote.repeat(3)
			var start: int = index + delimiter.length()
			var end: int = _string_end(source, start, delimiter)
			var text: String = source.substr(start, end - start)
			strings.append({"line": line, "text": text})
			pieces.append(source.substr(copied_to, start - copied_to))
			pieces.append(_blank(text))
			copied_to = end
			index = end
			if source.substr(end, delimiter.length()) == delimiter:
				index = end + delimiter.length()
	pieces.append(source.substr(copied_to))
	return {"code": "".join(pieces), "strings": strings}


## The compiled pattern of a mark pattern, made once.
static func _marks(pattern: String) -> RegEx:
	if not _mark_patterns.has(pattern):
		_mark_patterns[pattern] = RegEx.create_from_string(pattern)
	return _mark_patterns[pattern]


## Every identifier of code that `split_source` has cleaned, in order:
## `{"name": String, "line": int, "after_dot": bool}`.
static func identifiers(code: String) -> Array[Dictionary]:
	if _identifier_cache.has(code):
		var cached: Array[Dictionary] = _identifier_cache[code]
		return cached
	var found: Array[Dictionary] = _identifiers(code)
	_identifier_cache[code] = found
	return found


static func _identifiers(code: String) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var pattern: RegEx = RegEx.create_from_string(IDENTIFIER_PATTERN)
	var line: int = 1
	var counted_to: int = 0
	for hit: RegExMatch in pattern.search_all(code):
		var start: int = hit.get_start()
		if start > counted_to:
			line += code.count("\n", counted_to, start)
			counted_to = start
		found.append({
			"name": hit.get_string(),
			"line": line,
			"after_dot": _follows_dot(code, start),
		})
	return found


## Every `.gd` file below the folder, sorted. Unlike the hygiene suite it also enters folders
## with a `.gdignore` file: a rule of the layers holds for every script that lies in a folder.
## A folder whose name is in `skipped_names` is not entered.
static func script_paths(folder: String,
		skipped_names: PackedStringArray = PackedStringArray()) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var folders: PackedStringArray = [folder]
	while folders.size() > 0:
		var current: String = folders[folders.size() - 1]
		folders.remove_at(folders.size() - 1)
		if not DirAccess.dir_exists_absolute(current):
			continue
		for sub_folder: String in DirAccess.get_directories_at(current):
			if not skipped_names.has(sub_folder):
				folders.append(current.path_join(sub_folder))
		for file: String in DirAccess.get_files_at(current):
			if file.ends_with(".gd"):
				found.append(current.path_join(file))
	found.sort()
	return found


## The scripts of every folder of one layer that exists under `<root>/scripts`, sorted.
static func layer_scripts(root: String, layers: Dictionary[String, String],
		layer: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for folder: String in layers:
		if layers[folder] == layer:
			found.append_array(script_paths(root.path_join("scripts").path_join(folder)))
	found.sort()
	return found


## The path of a file below `root`, without a leading slash.
static func relative_path(root: String, path: String) -> String:
	return path.trim_prefix(root).trim_prefix("/")


## The `class_name` of every script in the folders of the given layers, each with the path of
## its script below `root`.
static func declared_classes(root: String, layers: Dictionary[String, String],
		wanted_layers: PackedStringArray) -> Dictionary[String, String]:
	var classes: Dictionary[String, String] = {}
	var pattern: RegEx = RegEx.create_from_string(CLASS_NAME_PATTERN)
	for layer: String in wanted_layers:
		for path: String in layer_scripts(root, layers, layer):
			var code: String = split_source(FileAccess.get_file_as_string(path))["code"]
			for hit: RegExMatch in pattern.search_all(code):
				classes[hit.get_string(1)] = relative_path(root, path)
	return classes


## What lies under `<root>/scripts` outside the layer table: a folder that the table does not
## hold, or a script that lies in no folder. Sorted; empty when every script has a layer.
static func unlisted_folders(root: String,
		layers: Dictionary[String, String]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var scripts_folder: String = root.path_join("scripts")
	for folder: String in DirAccess.get_directories_at(scripts_folder):
		if not layers.has(folder):
			found.append("scripts/%s is not in the layer table" % folder)
	for file: String in DirAccess.get_files_at(scripts_folder):
		if file.ends_with(".gd"):
			found.append("scripts/%s lies in no layer folder" % file)
	found.sort()
	return found


## The folders under `<root>/scripts` that exist, sorted.
static func existing_folders(root: String) -> PackedStringArray:
	var found: PackedStringArray = DirAccess.get_directories_at(root.path_join("scripts"))
	found.sort()
	return found


## R1 and R2 for every script of the simulation folders. `autoloads` are the names that
## `autoload_names` read from the project file.
static func simulation_findings(root: String, layers: Dictionary[String, String],
		autoloads: PackedStringArray = PackedStringArray()) -> PackedStringArray:
	var foreign: Dictionary[String, String] = declared_classes(root, layers,
			[NETWORK, PRESENTATION, TOOLS])
	var generator_new: RegEx = RegEx.create_from_string(GENERATOR_NEW_PATTERN)
	var findings: PackedStringArray = PackedStringArray()
	for path: String in layer_scripts(root, layers, SIMULATION):
		var relative: String = relative_path(root, path)
		var parts: Dictionary = split_source(FileAccess.get_file_as_string(path))
		var code: String = parts["code"]
		for token: Dictionary in identifiers(code):
			var problem: String = _simulation_problem(token, foreign, autoloads)
			if problem != "":
				findings.append("%s:%d %s" % [relative, token["line"], problem])
		if relative != GENERATOR_FACTORY:
			for hit: RegExMatch in generator_new.search_all(code):
				findings.append("%s:%d R2: makes a generator outside %s" % [relative,
						_line_at(code, hit.get_start()), GENERATOR_FACTORY])
		for line: int in _node_path_lines(code):
			findings.append("%s:%d R2: uses a node path ($)" % [relative, line])
		var strings: Array[Dictionary] = parts["strings"]
		for literal: Dictionary in strings:
			var path_note: String = path_problem(literal["text"], layers, [SIMULATION])
			if path_note != "":
				findings.append("%s:%d R1: %s" % [relative, literal["line"], path_note])
	return findings


## R5 for every script of the networking folders: no class and no path of P or T, no node, no
## scene tree and no clock. Which script may name an engine networking class is decided with the
## first transport (Phase 05) and is not checked here.
static func network_findings(root: String,
		layers: Dictionary[String, String]) -> PackedStringArray:
	var foreign: Dictionary[String, String] = declared_classes(root, layers,
			[PRESENTATION, TOOLS])
	var findings: PackedStringArray = PackedStringArray()
	for path: String in layer_scripts(root, layers, NETWORK):
		var relative: String = relative_path(root, path)
		var parts: Dictionary = split_source(FileAccess.get_file_as_string(path))
		var code: String = parts["code"]
		for token: Dictionary in identifiers(code):
			var problem: String = _network_problem(token, foreign)
			if problem != "":
				findings.append("%s:%d %s" % [relative, token["line"], problem])
		for line: int in _node_path_lines(code):
			findings.append("%s:%d R5: uses a node path ($)" % [relative, line])
		var strings: Array[Dictionary] = parts["strings"]
		for literal: Dictionary in strings:
			var path_note: String = path_problem(literal["text"], layers, [SIMULATION, NETWORK])
			if path_note != "":
				findings.append("%s:%d R5: %s" % [relative, literal["line"], path_note])
	return findings


## R12 inside S: a script of the folder at a place of `order` (`core`, `movement`, `flow`,
## `race`) names no `class_name` declared in a folder at a later place, and holds no string with a
## path under `res://scripts/<later folder>`. A folder that `order` does not hold is not judged:
## the phase plans place `upgrades`, `track_generation` and `ai` when they exist.
static func order_findings(root: String, order: PackedStringArray) -> PackedStringArray:
	var pattern: RegEx = RegEx.create_from_string(CLASS_NAME_PATTERN)
	var place_of: Dictionary[String, int] = {}
	var declared_in: Dictionary[String, String] = {}
	var sources: Dictionary[String, Dictionary] = {}
	for place: int in order.size():
		for path: String in script_paths(root.path_join("scripts").path_join(order[place])):
			var parts: Dictionary = split_source(FileAccess.get_file_as_string(path))
			sources[path] = parts
			for hit: RegExMatch in pattern.search_all(parts["code"]):
				place_of[hit.get_string(1)] = place
				declared_in[hit.get_string(1)] = relative_path(root, path)
	var findings: PackedStringArray = PackedStringArray()
	for place: int in order.size():
		for path: String in script_paths(root.path_join("scripts").path_join(order[place])):
			var relative: String = relative_path(root, path)
			var parts: Dictionary = sources[path]
			for token: Dictionary in identifiers(parts["code"]):
				var name: String = token["name"]
				if not token["after_dot"] and place_of.get(name, -1) > place:
					findings.append("%s:%d R12: names %s, declared in %s" % [relative,
							token["line"], name, declared_in[name]])
			var strings: Array[Dictionary] = parts["strings"]
			for literal: Dictionary in strings:
				var text: String = literal["text"]
				var at: int = text.find("res://scripts/")
				if at < 0:
					continue
				var folder: String = text.substr(at + 14).get_slice("/", 0)
				if order.find(folder) > place:
					findings.append("%s:%d R12: names a path under scripts/%s (after %s)"
							% [relative, literal["line"], folder, order[place]])
	return findings


## The `class_name` of every script in the folders of the given layers, each with the path of
## its script below `root`, read from the raw text: faster than `declared_classes`, and wrong
## only for a line of a multi-line string that starts with `class_name`.
static func raw_declared_classes(root: String, layers: Dictionary[String, String],
		wanted_layers: PackedStringArray) -> Dictionary[String, String]:
	var classes: Dictionary[String, String] = {}
	var pattern: RegEx = RegEx.create_from_string(CLASS_NAME_PATTERN)
	for layer: String in wanted_layers:
		for path: String in layer_scripts(root, layers, layer):
			for hit: RegExMatch in pattern.search_all(FileAccess.get_file_as_string(path)):
				classes[hit.get_string(1)] = relative_path(root, path)
	return classes


## R9 for a whole tree: T is a leaf, and the debug module is reached by path alone.
## - A script of an S, N or P folder is a finding if it names a `class_name` declared in a T
##   folder, or holds a string with a path under `res://scripts/<T folder>`,
##   `res://scenes/<T folder>` or `res://tests`, or with a `uid://` path. `allowed_paths` maps
##   a path that is an exception to the one script (below `root`) that may hold it: the
##   application shell and the scene of the debug module (TD-014).
## - A script of a T folder other than `scripts/debug`, and a script under `<root>/tests`
##   (folders named `fixtures` are not read), is a finding if it names a `class_name` declared
##   in `scripts/debug`: everything outside that folder reaches the module through `call`.
static func tools_findings(root: String, layers: Dictionary[String, String],
		allowed_paths: Dictionary[String, String] = {}) -> PackedStringArray:
	var key: String = "%s|%s" % [root, str(layers)]
	if not _tools_cache.has(key):
		_tools_cache[key] = _tools_entries(root, layers)
	var findings: PackedStringArray = PackedStringArray()
	var entries: Array[Dictionary] = _tools_cache[key]
	for entry: Dictionary in entries:
		var text: String = entry["text"]
		if text != "" and allowed_paths.get(text, "") == str(entry["relative"]):
			continue
		findings.append(str(entry["finding"]))
	return findings


## Every finding of `tools_findings` without an exception, in its order, as
## `{"finding": String, "text": String, "relative": String}`: `text` is the string literal of a
## path finding (empty for every other finding) and `relative` the script that holds it, so that
## `tools_findings` drops what `allowed_paths` allows. Made once per tree and layer table and
## kept in `_tools_cache` (task 03-test-time-budget): the suites ask for the same tree with and
## without the exceptions, and no test changes a script.
static func _tools_entries(root: String, layers: Dictionary[String, String]) -> Array[Dictionary]:
	var findings: Array[Dictionary] = []
	var tool_classes: Dictionary[String, String] = raw_declared_classes(root, layers, [TOOLS])
	var debug_prefix: String = "scripts/%s/" % DEBUG_FOLDER
	var debug_classes: Dictionary[String, String] = {}
	for global_class: String in tool_classes:
		if tool_classes[global_class].begins_with(debug_prefix):
			debug_classes[global_class] = tool_classes[global_class]
	var tool_names: PackedStringArray = PackedStringArray(tool_classes.keys())
	var debug_names: PackedStringArray = PackedStringArray(debug_classes.keys())
	var tool_folders: PackedStringArray = PackedStringArray()
	for folder: String in layers:
		if layers[folder] == TOOLS:
			tool_folders.append(folder)
	for layer: String in [SIMULATION, NETWORK, PRESENTATION]:
		for path: String in layer_scripts(root, layers, layer):
			var relative: String = relative_path(root, path)
			var source: String = FileAccess.get_file_as_string(path)
			if not (_holds_any(source, PATH_MARKS) or _holds_any(source, tool_names)):
				continue
			var parts: Dictionary = split_source(source)
			for token: Dictionary in identifiers(parts["code"]):
				var name: String = token["name"]
				if not token["after_dot"] and tool_classes.has(name):
					findings.append({"finding": "%s:%d R9: names %s, declared in %s"
							% [relative, token["line"], name, tool_classes[name]],
							"text": "", "relative": relative})
			var strings: Array[Dictionary] = parts["strings"]
			for literal: Dictionary in strings:
				var text: String = literal["text"]
				var path_note: String = tools_path_problem(text, tool_folders)
				if path_note != "":
					findings.append({"finding": "%s:%d R9: %s" % [relative, literal["line"],
							path_note], "text": text, "relative": relative})
	var outside_debug: PackedStringArray = PackedStringArray()
	for path: String in layer_scripts(root, layers, TOOLS):
		if not relative_path(root, path).begins_with(debug_prefix):
			outside_debug.append(path)
	outside_debug.append_array(script_paths(root.path_join(TESTS_FOLDER), [FIXTURES_FOLDER]))
	for path: String in outside_debug:
		var source: String = FileAccess.get_file_as_string(path)
		if not _holds_any(source, debug_names):
			continue
		for token: Dictionary in identifiers(split_source(source)["code"]):
			var name: String = token["name"]
			if not token["after_dot"] and debug_classes.has(name):
				findings.append({"finding": "%s:%d R9: names the debug class %s, declared in %s"
						% [relative_path(root, path), token["line"], name, debug_classes[name]],
						"text": "", "relative": relative_path(root, path)})
	return findings


## What is wrong with the text of a string literal in a script that must not refer to the
## tools layer, or "": a path into the scripts or the scenes of a T folder or into the tests,
## or a `uid://` path, which hides where it leads.
static func tools_path_problem(text: String, tool_folders: PackedStringArray) -> String:
	if text.begins_with("uid://"):
		return "a uid path hides the layer of its target"
	var at: int = text.find("res://")
	if at < 0:
		return ""
	var below_root: String = text.substr(at + 6)
	var top: String = below_root.get_slice("/", 0)
	if top == TESTS_FOLDER:
		return "names a path under tests (tools)"
	if top == "scripts" or top == "scenes":
		var folder: String = below_root.get_slice("/", 1)
		if tool_folders.has(folder):
			return "names a path under %s/%s (tools)" % [top, folder]
	return ""


## TD-008 for every script under `<root>/scripts`: no script changes the scene through the
## scene tree (`change_scene_to_file` and its relatives), which would discard the shell.
static func scene_change_findings(root: String) -> PackedStringArray:
	var findings: PackedStringArray = PackedStringArray()
	for path: String in script_paths(root.path_join("scripts")):
		var source: String = FileAccess.get_file_as_string(path)
		if not source.contains(SCENE_CHANGE_PREFIX):
			continue
		for token: Dictionary in identifiers(split_source(source)["code"]):
			var name: String = token["name"]
			if name.begins_with(SCENE_CHANGE_PREFIX):
				findings.append("%s:%d TD-008: uses %s" % [relative_path(root, path),
						token["line"], name])
	return findings


## R6 for every script of the given folders under `<root>/scripts`: presentation reads copies of
## the simulation state and never writes it. Found are an assignment to a member whose name is a
## field of the simulation state (`motion.s = 0.0`, `motion.height += 1.0`,
## `state.racers[0] = racer`) and a call of a method that writes a state as a whole or a member
## by its name (`STATE_WRITING_METHODS`). The fields are the top-level `var` declarations of
## `state_scripts`, paths below `root`. A presentation object whose member has the name of a field
## is a finding too: a scanned script names its own members differently. Writes without a dot
## (`mode = 3`) are writes to the script's own members and are not found.
static func state_write_findings(root: String, folders: PackedStringArray,
		state_scripts: PackedStringArray) -> PackedStringArray:
	var fields: PackedStringArray = state_fields(root, state_scripts)
	var assignment: RegEx = RegEx.create_from_string(ASSIGNMENT_PATTERN)
	var indexes: RegEx = RegEx.create_from_string(INDEX_PATTERN)
	var findings: PackedStringArray = PackedStringArray()
	for folder: String in folders:
		for path: String in script_paths(root.path_join("scripts").path_join(folder)):
			var relative: String = relative_path(root, path)
			var code: String = split_source(FileAccess.get_file_as_string(path))["code"]
			for hit: RegExMatch in assignment.search_all(code):
				var chain: String = indexes.sub(hit.get_string("target"), "", true)
				var members: PackedStringArray = chain.replace(" ", "").replace("\t", "").split(".")
				var member: String = members[members.size() - 1]
				if members.size() > 1 and fields.has(member):
					findings.append("%s:%d R6: assigns to %s, a field of the simulation state" % [
							relative, _line_at(code, hit.get_start("target")), member])
			for token: Dictionary in identifiers(code):
				if token["after_dot"] and STATE_WRITING_METHODS.has(token["name"]):
					findings.append("%s:%d R6: calls %s, which writes state" % [relative,
							token["line"], token["name"]])
	return findings


## The fields of the simulation state: the top-level `var` declarations of the scripts (paths
## below `root`), sorted and without repeats.
static func state_fields(root: String, state_scripts: PackedStringArray) -> PackedStringArray:
	var pattern: RegEx = RegEx.create_from_string(FIELD_PATTERN)
	var fields: PackedStringArray = PackedStringArray()
	for script: String in state_scripts:
		var source: String = FileAccess.get_file_as_string(root.path_join(script))
		var code: String = split_source(source)["code"]
		for hit: RegExMatch in pattern.search_all(code):
			if not fields.has(hit.get_string(1)):
				fields.append(hit.get_string(1))
	fields.sort()
	return fields


## What is wrong with the text of a string literal in a script that may refer to the layers
## `allowed` only, or "". A literal is a problem if it holds a path into the scripts of another
## layer, into the scenes or into the tests, or a `uid://` path, which hides where it leads.
static func path_problem(text: String, layers: Dictionary[String, String],
		allowed: PackedStringArray) -> String:
	if text.begins_with("uid://"):
		return "a uid path hides the layer of its target"
	var at: int = text.find("res://")
	if at < 0:
		return ""
	var below_root: String = text.substr(at + 6)
	var top: String = below_root.get_slice("/", 0)
	if top == "scenes":
		return "names a path under scenes (presentation)"
	if top == "tests":
		return "names a path under tests (tools)"
	if top == "scripts":
		var folder: String = below_root.get_slice("/", 1)
		var layer: String = layers.get(folder, "")
		if layer == "":
			return "names a path under scripts/%s, which is in no layer" % folder
		if not allowed.has(layer):
			return "names a path under scripts/%s (layer %s)" % [folder, layer]
	return ""


## The names of the autoloads that the text of a project file declares.
static func autoload_names(project_text: String) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	var in_section: bool = false
	for raw_line: String in project_text.split("\n"):
		var line: String = raw_line.strip_edges()
		if line.begins_with("["):
			in_section = line == "[autoload]"
		elif in_section and line.contains("=") and not line.begins_with(";"):
			names.append(line.get_slice("=", 0).strip_edges())
	return names


## The lines of one section of a Markdown document: from the heading line that begins with
## `heading_start` to the next heading. Empty if the document has no such heading.
static func section_lines(markdown: String, heading_start: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for raw_line: String in markdown.split("\n"):
		var line: String = raw_line.trim_suffix("\r")
		if inside and line.begins_with("#"):
			break
		if inside:
			found.append(line)
		elif line.begins_with(heading_start):
			inside = true
	return found


## Folder and layer of every row of the table "`scripts/`, by layer" (ARCHITECTURE section
## 1.2): first cell `scripts/<folder>` in backticks, third cell the layer letter. A cell that
## holds no layer letter gives "?".
static func folder_table_layers(markdown: String) -> Dictionary[String, String]:
	var found: Dictionary[String, String] = {}
	for line: String in section_lines(markdown, "### 1.2 "):
		if not line.begins_with("| `scripts/"):
			continue
		var cells: PackedStringArray = line.split("|")
		if cells.size() < 5:
			continue
		var folder: String = cells[1].strip_edges().trim_prefix("`scripts/").trim_suffix("`")
		var layer: String = cells[3].strip_edges()
		found[folder] = layer if LAYER_LETTERS.has(layer) else "?"
	return found


## Folder and layer from the table "The four layers" (ARCHITECTURE section 2.1): the first
## cell starts with the bold layer letter, the second lists the folders in backticks; what
## follows a semicolon in that cell is not a folder under `scripts/`.
static func layer_table_layers(markdown: String) -> Dictionary[String, String]:
	var found: Dictionary[String, String] = {}
	var backticked: RegEx = RegEx.create_from_string(BACKTICKED_PATTERN)
	for line: String in section_lines(markdown, "### 2.1 "):
		if not line.begins_with("| **"):
			continue
		var cells: PackedStringArray = line.split("|")
		if cells.size() < 4:
			continue
		var layer: String = cells[1].strip_edges().trim_prefix("**").substr(0, 1)
		if not LAYER_LETTERS.has(layer):
			layer = "?"
		var folder_list: String = cells[2].get_slice(";", 0)
		for hit: RegExMatch in backticked.search_all(folder_list):
			found[hit.get_string(1).trim_prefix("scripts/")] = layer
	return found


## How two layer tables differ, as text; empty when they are equal.
static func table_differences(actual: Dictionary[String, String],
		expected: Dictionary[String, String]) -> PackedStringArray:
	var differences: PackedStringArray = PackedStringArray()
	for folder: String in expected:
		if not actual.has(folder):
			differences.append("%s is missing" % folder)
		elif actual[folder] != expected[folder]:
			differences.append("%s is %s, expected %s" % [folder, actual[folder],
					expected[folder]])
	for folder: String in actual:
		if not expected.has(folder):
			differences.append("%s is not expected" % folder)
	differences.sort()
	return differences


static func _simulation_problem(token: Dictionary, foreign: Dictionary[String, String],
		autoloads: PackedStringArray) -> String:
	var name: String = token["name"]
	if SIMULATION_FORBIDDEN_MEMBERS.has(name):
		return "R2: uses %s" % name
	if token["after_dot"]:
		return ""
	if SIMULATION_FORBIDDEN_NAMES.has(name):
		return "R2: names %s" % name
	if GLOBAL_RANDOM_FUNCTIONS.has(name):
		return "R2: uses the global random function %s" % name
	if autoloads.has(name):
		return "R2: names the autoload %s" % name
	if foreign.has(name):
		return "R1: names %s, declared in %s" % [name, foreign[name]]
	if ClassDB.class_exists(name) and not SIMULATION_ENGINE_CLASSES.has(name):
		return "R2: names the engine class %s" % name
	return ""


static func _network_problem(token: Dictionary, foreign: Dictionary[String, String]) -> String:
	var name: String = token["name"]
	if name == "get_tree":
		return "R5: uses get_tree"
	if token["after_dot"]:
		return ""
	if NETWORK_FORBIDDEN_NAMES.has(name):
		return "R5: names %s" % name
	if foreign.has(name):
		return "R5: names %s, declared in %s" % [name, foreign[name]]
	if name == "Node" or (ClassDB.class_exists(name) and ClassDB.is_parent_class(name, "Node")):
		return "R5: names the node class %s" % name
	return ""


## True if the text holds at least one of the given words anywhere, also inside a comment.
static func _holds_any(text: String, words: PackedStringArray) -> bool:
	for word: String in words:
		if text.contains(word):
			return true
	return false


## Index of the delimiter that closes a string literal whose content starts at `start`, or of
## the place where an unclosed literal ends: its line break, or the end of the source.
static func _string_end(source: String, start: int, delimiter: String) -> int:
	var length: int = source.length()
	var quote: int = delimiter.unicode_at(0)
	var multi_line: bool = delimiter.length() == 3
	var marks: RegEx = _marks(DOUBLE_QUOTED_MARKS_PATTERN if quote == DOUBLE_QUOTE
			else SINGLE_QUOTED_MARKS_PATTERN)
	var index: int = start
	while index < length:
		var hit: RegExMatch = marks.search(source, index)
		if hit == null:
			return length
		index = hit.get_start()
		var character: int = source.unicode_at(index)
		if character == BACKSLASH:
			index += 2
		elif character == NEWLINE and not multi_line:
			return index
		elif character == quote and source.substr(index, delimiter.length()) == delimiter:
			return index
		else:
			index += 1
	return length


## Spaces in place of every character of the text; its line breaks stay.
static func _blank(text: String) -> String:
	var lines: PackedStringArray = text.split("\n")
	for index: int in lines.size():
		lines[index] = " ".repeat(lines[index].length())
	return "\n".join(lines)


static func _follows_dot(code: String, start: int) -> bool:
	var index: int = start - 1
	while index >= 0:
		var character: int = code.unicode_at(index)
		if not GAP_CHARACTERS.has(character):
			return character == DOT
		index -= 1
	return false


static func _line_at(code: String, offset: int) -> int:
	if offset <= 0:
		return 1
	return 1 + code.count("\n", 0, offset)


## The lines of cleaned code that hold a `$`: outside a string it can only be a node path.
static func _node_path_lines(code: String) -> PackedInt32Array:
	var lines: PackedInt32Array = PackedInt32Array()
	var at: int = code.find("$")
	while at >= 0:
		var line: int = _line_at(code, at)
		if not lines.has(line):
			lines.append(line)
		at = code.find("$", at + 1)
	return lines
