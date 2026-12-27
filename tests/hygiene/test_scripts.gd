extends "res://tests/harness/suite.gd"
## Script hygiene (docs/TECHNICAL_PLAN.md TD-012 item 4, TD-018 and TD-023). Every GDScript file
## of the game and test folders is loaded, so a script that does not compile under the typing
## rule fails the test check even if nothing else loads it, and the text of each file is checked
## against the conventions that the engine does not enforce.
## Folders that hold a `.gdignore` file are left out.

const SCRIPT_ROOTS: PackedStringArray = ["res://scripts", "res://scenes", "res://tests"]
const GAME_ROOTS: PackedStringArray = ["res://scripts", "res://scenes"]
const MAX_COLUMNS: int = 100
const TAB_COLUMNS: int = 4
const MAX_REPORTED: int = 30
const SNAKE_CASE_CHARACTERS: String = "abcdefghijklmnopqrstuvwxyz0123456789_"
const CLASS_NAME_KEYWORD: String = "class_name "

## The scripts under `SCRIPT_ROOTS` and the lines of each, found and read once for the tests of
## this suite (task 03-test-time-budget): every test runs on a new instance, and no test writes a
## script, so each test checks the same text that it would read again itself.
static var _all_scripts: PackedStringArray = PackedStringArray()
static var _lines: Dictionary[String, PackedStringArray] = {}

var _reported: int = 0


func test_every_script_loads_without_an_error() -> void:
	var paths: PackedStringArray = all_scripts()
	check(paths.size() >= 20, "scripts found under %s: %d" % [str(SCRIPT_ROOTS), paths.size()])
	for path: String in paths:
		var script: GDScript = load(path) as GDScript
		var errors: PackedStringArray = take_engine_errors()
		if errors.size() > 0:
			_report("%s does not load cleanly: %s" % [path, errors[0]])
		elif script == null:
			_report("%s is not a GDScript" % path)
		elif not script.can_instantiate() and not script.is_abstract():
			_report("%s cannot be instantiated" % path)
	_check_nothing_reported()


func test_no_script_silences_the_typing_rule() -> void:
	# Built from two parts, so that this file does not contain the annotation it looks for.
	var annotation: String = "@warning" + "_ignore"
	for path: String in all_scripts():
		var lines: PackedStringArray = _lines_of(path)
		for index: int in lines.size():
			if lines[index].contains(annotation) and lines[index].contains("untyped_declaration"):
				_report("%s:%d silences untyped_declaration" % [path, index + 1])
	_check_nothing_reported()


func test_scripts_are_indented_with_tabs_and_stay_inside_100_columns() -> void:
	for path: String in all_scripts():
		var lines: PackedStringArray = _lines_of(path)
		for index: int in lines.size():
			var line: String = lines[index]
			var indentation: String = line.substr(0, line.length() - line.lstrip(" \t").length())
			if indentation.contains(" "):
				_report("%s:%d is indented with spaces" % [path, index + 1])
			var columns: int = line.length() + line.count("\t") * (TAB_COLUMNS - 1)
			if columns > MAX_COLUMNS:
				_report("%s:%d has %d columns (limit %d, a tab counts as %d)"
						% [path, index + 1, columns, MAX_COLUMNS, TAB_COLUMNS])
	_check_nothing_reported()


func test_script_files_have_snake_case_names() -> void:
	for path: String in all_scripts():
		var base_name: String = path.get_file().get_basename()
		for character: String in base_name:
			if not SNAKE_CASE_CHARACTERS.contains(character):
				_report("%s is not a snake_case file name" % path)
				break
	_check_nothing_reported()


func test_every_class_name_is_registered_with_its_path() -> void:
	var registered: Dictionary[String, String] = {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		registered[str(entry["class"])] = str(entry["path"])
	var declared: int = 0
	for path: String in all_scripts():
		for line: String in _lines_of(path):
			if not line.begins_with(CLASS_NAME_KEYWORD):
				continue
			declared += 1
			var global_name: String = line.substr(CLASS_NAME_KEYWORD.length()).get_slice(" ", 0)
			if registered.get(global_name, "") != path:
				_report("class %s of %s is not in the class cache: run tools/dev/import (cache: %s)"
						% [global_name, path, registered.get(global_name, "<no entry>")])
	check(declared >= 1, "class_name declarations found: %d" % declared)
	_check_nothing_reported()


func test_no_game_script_extends_the_scene_tree() -> void:
	# TD-018: only test entry points and evidence scripts extend SceneTree or MainLoop.
	for path: String in find_scripts(GAME_ROOTS):
		for line: String in _lines_of(path):
			if line.begins_with("extends SceneTree") or line.begins_with("extends MainLoop"):
				_report("%s extends the main loop" % path)
	_check_nothing_reported()


func test_the_script_search_skips_ignored_folders_and_other_files() -> void:
	var fixtures: String = "res://tests/harness/fixtures"
	var found: PackedStringArray = find_scripts([fixtures])
	check(found.has(fixtures + "/fixture_passing.gd"), "a script directly in the folder")
	var deep: String = fixtures + "/discovery/area_b/deeper/test_too_deep.gd"
	var ignored: String = fixtures + "/broken/fixture_parse_error.gd"
	var nested_ignored: String = fixtures + "/discovery/ignored/test_hidden.gd"
	check(found.has(deep), "a script three levels down")
	check(not found.has(ignored), "a script in an ignored folder")
	check(not found.has(nested_ignored), "a script in a nested ignored folder")
	for path: String in found:
		check(path.ends_with(".gd"), "%s is a script file" % path)
	check_eq(find_scripts(["res://tests/no_such_folder"]).size(), 0, "scripts in a missing folder")


## Every `.gd` file below the given folders, sorted. Folders with a `.gdignore` file are skipped.
static func find_scripts(roots: PackedStringArray) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var folders: PackedStringArray = roots.duplicate()
	while folders.size() > 0:
		var folder: String = folders[folders.size() - 1]
		folders.remove_at(folders.size() - 1)
		if not DirAccess.dir_exists_absolute(folder):
			continue
		if FileAccess.file_exists(folder.path_join(".gdignore")):
			continue
		for sub_folder: String in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub_folder))
		for file: String in DirAccess.get_files_at(folder):
			if file.ends_with(".gd"):
				found.append(folder.path_join(file))
	found.sort()
	return found


## Every script under `SCRIPT_ROOTS` (`find_scripts`), found at the first use in this run.
func all_scripts() -> PackedStringArray:
	if _all_scripts.is_empty():
		_all_scripts = find_scripts(SCRIPT_ROOTS)
	return _all_scripts


## The lines of a script without their line ends, read at the first use in this run.
func _lines_of(path: String) -> PackedStringArray:
	if not _lines.has(path):
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for index: int in lines.size():
			lines[index] = lines[index].trim_suffix("\r")
		_lines[path] = lines
	return _lines[path]


## One failure per finding, up to a limit that keeps the output readable.
func _report(finding: String) -> void:
	_reported += 1
	if _reported <= MAX_REPORTED:
		fail(finding)


func _check_nothing_reported() -> void:
	check_eq(_reported, 0, "findings (the first %d are listed)" % MAX_REPORTED)
