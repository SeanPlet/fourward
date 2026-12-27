extends RefCounted
## Holds the data files and scenes of the project for the length of a run (task
## 03-test-time-budget; docs/TESTING_GUIDE.md section 5). A `load` of a file that nothing holds
## parses it again: about 9 ms for the greybox course and 10 ms for the HUD scene, against about
## 2 us while something holds it, and the shell, the race screen, the HUD and many suites load
## the same files again in every test. Held, every `load` of them in the run returns the one
## loaded instance, as it does today whenever two users of a file overlap.
##
## A held file is shared by every later `load`, so a test or a game script that changed a loaded
## instance in place would reach the tests after it. `changed_paths` finds that: it compares a
## fingerprint of every held file, taken when it was loaded, with one taken at the end of the
## run, and the runner fails the run for each file that differs.

## The folders whose files are held.
const ROOTS: PackedStringArray = ["res://resources", "res://scenes"]
const EXTENSIONS: PackedStringArray = ["tres", "tscn", "res"]

var _held: Dictionary[String, Resource] = {}
var _prints: Dictionary[String, int] = {}


## Every data file and scene below `roots`, sorted.
static func find_files(roots: PackedStringArray = ROOTS) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var folders: PackedStringArray = roots.duplicate()
	while not folders.is_empty():
		var folder: String = folders[folders.size() - 1]
		folders.remove_at(folders.size() - 1)
		if not DirAccess.dir_exists_absolute(folder):
			continue
		for sub_folder: String in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub_folder))
		for file: String in DirAccess.get_files_at(folder):
			if EXTENSIONS.has(file.get_extension()):
				found.append(folder.path_join(file))
	found.sort()
	return found


## Loads and holds the files of `paths` and takes the fingerprint of each. Returns the paths that
## did not load (a file that does not load is the business of the suites that use it).
func hold(paths: PackedStringArray) -> PackedStringArray:
	var missing: PackedStringArray = PackedStringArray()
	for path: String in paths:
		var loaded: Resource = load(path)
		if loaded == null:
			missing.append(path)
			continue
		_held[path] = loaded
		_prints[path] = fingerprint(loaded)
	return missing


## The number of files held.
func held_count() -> int:
	return _held.size()


## The held files whose fingerprint differs from the one taken when they were loaded.
func changed_paths() -> PackedStringArray:
	var changed: PackedStringArray = PackedStringArray()
	for path: String in _held:
		if fingerprint(_held[path]) != _prints[path]:
			changed.append(path)
	return changed


## Lets the files go.
func release() -> void:
	_held.clear()
	_prints.clear()


## A hash over every stored property of a resource and of the resources, lists and dictionaries
## inside it. Scripts are left out: they are code, not data.
static func fingerprint(value: Variant, seen: Dictionary = {}) -> int:
	match typeof(value):
		TYPE_OBJECT:
			var resource: Resource = value as Resource
			if resource == null or resource is Script:
				return 0
			if seen.has(resource):
				return int(seen[resource])
			seen[resource] = 0
			var parts: Array[int] = []
			for info: Dictionary in resource.get_property_list():
				if (int(info["usage"]) & PROPERTY_USAGE_STORAGE) == 0:
					continue
				parts.append(hash(str(info["name"])))
				parts.append(fingerprint(resource.get(StringName(str(info["name"]))), seen))
			var whole: int = hash(parts)
			seen[resource] = whole
			return whole
		TYPE_ARRAY:
			var parts: Array[int] = []
			for element: Variant in value:
				parts.append(fingerprint(element, seen))
			return hash(parts)
		TYPE_DICTIONARY:
			var parts: Array[int] = []
			var dictionary: Dictionary = value
			for key: Variant in dictionary:
				parts.append(fingerprint(key, seen))
				parts.append(fingerprint(dictionary[key], seen))
			return hash(parts)
	return hash(value)
