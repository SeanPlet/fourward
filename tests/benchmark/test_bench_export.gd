extends "res://tests/harness/suite.gd"
## The export preset behind the exported-build benchmarks (docs/BENCHMARKING.md section 12,
## docs/TECHNICAL_PLAN.md TD-027). `export_presets.cfg` is committed to a public repository, and
## the editor writes the file again when somebody exports from its window. The tests keep the
## preset name that the documented commands use, and they keep an absolute path, a user folder,
## an e-mail address and a credential out of the committed file.
## No test exports or starts anything: the export itself is shown by logged commands.

const PRESET_FILE: String = "res://export_presets.cfg"
const PRESET_NAME: String = "Windows Desktop"
## The git-ignored folder that holds exported builds (D-022).
const OUTPUT_FOLDER: String = "builds/"
const MIN_TEXT_VALUES: int = 10
## A text value under a key with one of these parts in its name stays empty: the engine keeps
## credentials in `.godot/export_credentials.cfg`, which is never committed.
const CREDENTIAL_KEY_PARTS: PackedStringArray = [
	"password", "passphrase", "identity", "encryption_key", "keystore", "secret", "token",
	"api_key",
]
## Lower-case text that a path into a user profile or a home folder holds.
const USER_FOLDER_MARKERS: PackedStringArray = ["users/", "users\\", "appdata", "/home/"]
## A drive letter that begins a path (`C:/x`, `C:\x`), but not the `s:/` of `res://`.
const DRIVE_PATH_PATTERN: String = "(^|[^A-Za-z])[A-Za-z]:[\\\\/]"
const EMAIL_PATTERN: String = (
		"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)*\\.[A-Za-z]{2,}")
const ABSOLUTE_PATH: String = "an absolute path"
const USER_FOLDER: String = "a user folder"
const EMAIL_ADDRESS: String = "an e-mail address"

var _drive_path: RegEx = null
var _email: RegEx = null


func set_up() -> void:
	_drive_path = RegEx.create_from_string(DRIVE_PATH_PATTERN)
	_email = RegEx.create_from_string(EMAIL_PATTERN)


func test_the_preset_that_the_documented_commands_name_exists_once() -> void:
	var presets: ConfigFile = _load_presets()
	if presets == null:
		return
	var found: PackedStringArray = PackedStringArray()
	for candidate: String in presets.get_sections():
		if str(presets.get_value(candidate, "name", "")) == PRESET_NAME:
			found.append(candidate)
	if not check_eq(found.size(), 1, "presets named exactly <%s>" % PRESET_NAME):
		return
	var section: String = found[0]
	check_eq(presets.get_value(section, "platform", ""), "Windows Desktop", "its platform")
	check(presets.has_section(section + ".options"), "it has its options section")
	var export_path: String = str(presets.get_value(section, "export_path", ""))
	check(export_path == "" or _is_inside_output_folder(export_path),
			"its export path is empty or lies in the git-ignored folder %s" % OUTPUT_FOLDER)


func test_the_presets_hold_no_private_text_and_no_credential() -> void:
	var presets: ConfigFile = _load_presets()
	if presets == null:
		return
	var text_values: int = 0
	for section: String in presets.get_sections():
		for key: String in presets.get_section_keys(section):
			var place: String = "[%s] %s" % [section, key]
			for text: String in _texts_of(presets.get_value(section, key, "")):
				text_values += 1
				# A failure names the place and the kind of text, never the text itself.
				check_eq(_private_findings(text), PackedStringArray(), place)
				if _is_credential_key(key):
					check(text == "", "%s is a credential and stays empty" % place)
	check(text_values >= MIN_TEXT_VALUES, "text values checked: %d" % text_values)


func test_the_private_text_check_finds_what_it_looks_for() -> void:
	# Built from parts, so that this file holds none of the texts it looks for.
	var drive: String = "C" + ":"
	var profile: String = "/Us" + "ers/somebody"
	var address: String = "somebody" + "@" + "example.com"
	check_eq(_private_findings(drive + profile + "/build.exe"),
			PackedStringArray([ABSOLUTE_PATH, USER_FOLDER]), "a path into a user profile")
	check_eq(_private_findings(drive + "\\work\\build.exe"),
			PackedStringArray([ABSOLUTE_PATH]), "a drive path with backslashes")
	check_eq(_private_findings("--icon " + drive + "/work/icon.ico"),
			PackedStringArray([ABSOLUTE_PATH]), "a drive path inside a longer text")
	check_eq(_private_findings("/opt/engine/template"),
			PackedStringArray([ABSOLUTE_PATH]), "a path from the root of the file system")
	check_eq(_private_findings("\\\\server\\share\\template"),
			PackedStringArray([ABSOLUTE_PATH]), "a network share")
	check_eq(_private_findings("../.." + profile),
			PackedStringArray([USER_FOLDER]), "a relative path into a user profile")
	check_eq(_private_findings("signed by " + address),
			PackedStringArray([EMAIL_ADDRESS]), "an e-mail address")
	for clean: String in [
		"", "Windows Desktop", "x86_64", "all_resources", "res://icon.svg", "builds/game.exe",
		"tests/*, docs/*", "user@host_ip", "https://example.com/timestamp", "1.0.0.0",
	]:
		check_eq(_private_findings(clean), PackedStringArray(), "the clean text <%s>" % clean)
	check(_is_credential_key("codesign/password"), "a password is a credential")
	check(_is_credential_key("codesign/identity"), "a signing identity is a credential")
	check(_is_credential_key("script_encryption_key"), "an encryption key is a credential")
	check(not _is_credential_key("binary_format/architecture"), "an ordinary key")
	check(not _is_credential_key("export_path"), "the export path is no credential")
	check(_is_inside_output_folder("builds/game/game.exe"), "a path in the output folder")
	check(not _is_inside_output_folder("builds/../game.exe"), "a path that leaves the folder")
	check(not _is_inside_output_folder("game.exe"), "a path beside the project file")
	check_eq(_texts_of(PackedStringArray(["a", "b"])), PackedStringArray(["a", "b"]),
			"the texts of a packed array")
	check_eq(_texts_of(["a", 1, ["b"]]), PackedStringArray(["a", "b"]), "the texts of an array")
	check_eq(_texts_of({"k": "v"}), PackedStringArray(["k", "v"]), "the texts of a dictionary")
	check_eq(_texts_of(7), PackedStringArray(), "a number holds no text")


func _load_presets() -> ConfigFile:
	var presets: ConfigFile = ConfigFile.new()
	var error: Error = presets.load(PRESET_FILE)
	if not check_eq(error, OK, "%s loads" % PRESET_FILE):
		return null
	return presets


## What a text holds that must not be committed, by kind. Empty for a clean text.
func _private_findings(text: String) -> PackedStringArray:
	var findings: PackedStringArray = PackedStringArray()
	if text.begins_with("/") or text.begins_with("\\") or _drive_path.search(text) != null:
		findings.append(ABSOLUTE_PATH)
	var lower: String = text.to_lower()
	for marker: String in USER_FOLDER_MARKERS:
		if lower.contains(marker):
			findings.append(USER_FOLDER)
			break
	if _email.search(text) != null:
		findings.append(EMAIL_ADDRESS)
	return findings


static func _is_credential_key(key: String) -> bool:
	var lower: String = key.to_lower()
	for part: String in CREDENTIAL_KEY_PARTS:
		if lower.contains(part):
			return true
	return false


static func _is_inside_output_folder(path: String) -> bool:
	return path.begins_with(OUTPUT_FOLDER) and not path.contains("..")


## The text values inside a setting: the value itself, or the texts of an array or dictionary.
static func _texts_of(value: Variant) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	match typeof(value):
		TYPE_STRING, TYPE_STRING_NAME:
			texts.append(str(value))
		TYPE_PACKED_STRING_ARRAY:
			var packed: PackedStringArray = value
			texts.append_array(packed)
		TYPE_ARRAY:
			var elements: Array = value
			for element: Variant in elements:
				texts.append_array(_texts_of(element))
		TYPE_DICTIONARY:
			var entries: Dictionary = value
			for entry_key: Variant in entries:
				texts.append_array(_texts_of(entry_key))
				texts.append_array(_texts_of(entries[entry_key]))
	return texts
