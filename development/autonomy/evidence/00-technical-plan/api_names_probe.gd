extends SceneTree
## Evidence probe of task 00-technical-plan. Not game code.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/api_names_probe.gd
##
## It reads the three documents of the task and collects every token written between backticks. It sorts the
## tokens into: words that look like command-line flags, project settings that the engine knows, names of
## engine classes (with the member, where the token is "Class.member"), annotations, other capitalised names and
## plain lower-case identifiers. The lists are the input of api_checks.md: they show which names the documents
## use, so that none is missed. The same lines are stored in api_names_probe_output.txt.
## Limits: a name that stands only inside a code block without backticks is not seen here (the code blocks are
## compiled by interface_probe.gd); built-in value types and global functions are not in ClassDB, so they
## appear in the lists OTHER_CAPITALISED and LOWER_CASE and are checked by hand against the reference files.
## It reads nothing outside res:// and prints no path outside res://.

const EVIDENCE_DIR: String = "res://development/autonomy/evidence/00-technical-plan/"
const DOCUMENTS: Array[String] = [
	"res://docs/TECHNICAL_PLAN.md",
	"res://docs/ARCHITECTURE.md",
	"res://docs/DEVELOPMENT_ROADMAP.md",
]
## P = technical plan, A = architecture, R = roadmap.
const LETTERS: Array[String] = ["P", "A", "R"]
const SETTING_ROOTS: Array[String] = [
	"application", "debug", "display", "gui", "physics", "rendering", "input_devices", "filesystem",
	"audio", "editor", "internationalization", "layer_names", "navigation", "network", "memory", "input",
]

var _lines: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	_run()
	quit(0)


func _emit(line: String) -> void:
	print(line)
	_lines.append(line)


func _add(target: Dictionary, key: String, letter: String) -> void:
	var letters: String = target.get(key, "")
	if not letters.contains(letter):
		letters += letter
	target[key] = letters


func _member_kind(class_identifier: String, member: String) -> String:
	if ClassDB.class_has_method(class_identifier, member):
		return "method"
	if ClassDB.class_has_signal(class_identifier, member):
		return "signal"
	for info: Dictionary in ClassDB.class_get_property_list(class_identifier):
		var property_name: String = info["name"]
		if property_name == member:
			return "property"
	return "MISSING"


func _emit_joined(label: String, items: Dictionary) -> void:
	var keys: Array = items.keys()
	keys.sort()
	var parts: PackedStringArray = PackedStringArray()
	for key: String in keys:
		var letters: String = items[key]
		parts.append(key + "[" + letters + "]")
	_emit(label + " count=" + str(parts.size()) + ": " + ", ".join(parts))


func _run() -> void:
	var known_settings: Dictionary = {}
	for info: Dictionary in ProjectSettings.get_property_list():
		var setting_name: String = info["name"]
		known_settings[setting_name] = true

	var token_pattern: RegEx = RegEx.create_from_string("`([^`\\n]+)`")
	var lower_pattern: RegEx = RegEx.create_from_string("^[a-z_][a-z0-9_]*(\\(\\))?$")
	var camel_pattern: RegEx = RegEx.create_from_string(
			"^[A-Z][A-Za-z0-9]*(\\.[A-Za-z_][A-Za-z0-9_]*)?(\\(\\))?$")

	var flags: Dictionary = {}
	var settings: Dictionary = {}
	var setting_like: Dictionary = {}
	var engine_names: Dictionary = {}
	var other_capitalised: Dictionary = {}
	var lower_case: Dictionary = {}
	var annotations: Dictionary = {}
	var token_count: int = 0

	for index: int in DOCUMENTS.size():
		var letter: String = LETTERS[index]
		var text: String = FileAccess.get_file_as_string(DOCUMENTS[index])
		for found: RegExMatch in token_pattern.search_all(text):
			var token: String = found.get_string(1).strip_edges()
			token_count += 1
			for word: String in token.split(" ", false):
				var head: String = word.get_slice("=", 0)
				if head.length() >= 2 and head.begins_with("-") and not head.begins_with("---"):
					_add(flags, head, letter)
				elif head.contains("/"):
					var clean: String = head.trim_suffix(",").trim_suffix(".")
					if known_settings.has(clean):
						_add(settings, clean, letter)
					elif SETTING_ROOTS.has(clean.get_slice("/", 0)):
						_add(setting_like, clean, letter)
			if token.begins_with("@"):
				_add(annotations, token, letter)
			elif camel_pattern.search(token) != null:
				var plain: String = token.trim_suffix("()")
				if ClassDB.class_exists(plain.get_slice(".", 0)):
					_add(engine_names, plain, letter)
				else:
					_add(other_capitalised, plain, letter)
			elif lower_pattern.search(token) != null:
				_add(lower_case, token.trim_suffix("()"), letter)

	var engine_checked: Dictionary = {}
	var missing_members: int = 0
	for plain: String in engine_names:
		var kind: String = "class"
		if plain.contains("."):
			kind = _member_kind(plain.get_slice(".", 0), plain.get_slice(".", 1))
			if kind == "MISSING":
				missing_members += 1
		var letters: String = engine_names[plain]
		engine_checked[plain + "=" + kind] = letters

	var version: Dictionary = Engine.get_version_info()
	_emit("API_NAMES_PROBE engine=" + String(version["string"]) + " backticked_tokens=" + str(token_count)
			+ " documents=P:TECHNICAL_PLAN,A:ARCHITECTURE,R:DEVELOPMENT_ROADMAP")
	_emit_joined("FLAG_LIKE", flags)
	_emit_joined("SETTINGS_KNOWN_TO_ENGINE", settings)
	_emit_joined("SETTING_LIKE_UNKNOWN", setting_like)
	_emit_joined("ENGINE_CLASS_NAMES", engine_checked)
	_emit_joined("ANNOTATIONS", annotations)
	_emit_joined("OTHER_CAPITALISED", other_capitalised)
	_emit_joined("LOWER_CASE", lower_case)
	_emit("API_NAMES_PROBE_OK missing_members=" + str(missing_members)
			+ " setting_like_unknown=" + str(setting_like.size()))

	var out_file: FileAccess = FileAccess.open(EVIDENCE_DIR + "api_names_probe_output.txt", FileAccess.WRITE)
	if out_file != null:
		out_file.store_string("\n".join(_lines) + "\n")
		out_file.close()
