extends SceneTree
## Evidence script of PLAN-02, a copy of the checker of PLAN-01 with its two constants changed. Checks
## proposed_tasks.json by the rules that the supervisor applies in `apply_plan`
## (tools/fourward_autonomy/fwa/supervisor.py), and by the rules of the planning task.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-02/check_proposed_tasks.gd

const TASKS_FILE: String = "res://development/autonomy/evidence/PLAN-02/proposed_tasks.json"
const CONFIG_FILE: String = "res://development/autonomy/config.json"
const PHASE: String = "02"
const CLASSES: Array[String] = ["F0", "F1", "F2", "O", "S", "H"]
const FABLE_CLASSES: Array[String] = ["F0", "F1", "F2"]
const TEXT_FIELDS: Array[String] = ["id_suffix", "title", "description", "class"]
const BOOL_FIELDS: Array[String] = ["major", "visual"]
const LIST_FIELDS: Array[String] = ["prereqs", "scope", "spec_refs", "acceptance", "evidence"]

var _errors: Array[String] = []


func _init() -> void:
	var config: Dictionary = _read_object(CONFIG_FILE)
	var plan: Dictionary = _read_object(TASKS_FILE)
	var tasks: Array = plan.get("tasks", []) as Array
	var worker: Dictionary = config.get("worker", {}) as Dictionary
	var max_tasks: int = int(worker.get("max_plan_tasks", 12))
	var protected: Array = config.get("protected_paths", []) as Array
	var fable_scopes: Array = config.get("fable_required_scopes", []) as Array
	if tasks.size() < 3 or tasks.size() > max_tasks:
		_errors.append("task count %d is outside 3..%d" % [tasks.size(), max_tasks])
	var seen: Array[String] = []
	for entry: Variant in tasks:
		if not entry is Dictionary:
			_errors.append("a task is not an object")
			continue
		_check_task(entry as Dictionary, seen, protected, fable_scopes)
	if _errors.is_empty():
		print("PLAN_CHECK_OK tasks=%d max=%d protected_globs=%d fable_globs=%d" % [
			tasks.size(), max_tasks, protected.size(), fable_scopes.size()])
		quit(0)
		return
	for message: String in _errors:
		print("PLAN_CHECK_ERROR " + message)
	print("PLAN_CHECK_FAILED errors=%d" % _errors.size())
	quit(1)


func _check_task(task: Dictionary, seen: Array[String], protected: Array, fable_scopes: Array) -> void:
	var suffix: String = str(task.get("id_suffix", ""))
	var task_id: String = "%s-%s" % [PHASE, suffix]
	for field: String in TEXT_FIELDS:
		if not task.get(field) is String or str(task.get(field)).strip_edges().is_empty():
			_errors.append("%s: field %s is missing or empty" % [task_id, field])
	for field: String in BOOL_FIELDS:
		if not task.get(field) is bool:
			_errors.append("%s: field %s is not a boolean" % [task_id, field])
	for field: String in LIST_FIELDS:
		if not task.get(field) is Array:
			_errors.append("%s: field %s is not a list" % [task_id, field])
			return
	if _slug(suffix) != suffix or suffix.length() > 40:
		_errors.append("%s: id_suffix is not a slug of at most 40 characters" % task_id)
	if seen.has(suffix):
		_errors.append("%s: duplicate id" % task_id)
	var task_class: String = str(task.get("class", ""))
	if not CLASSES.has(task_class):
		_errors.append("%s: invalid class %s" % [task_id, task_class])
	var scope: Array = task["scope"] as Array
	var acceptance: Array = task["acceptance"] as Array
	if scope.is_empty():
		_errors.append("%s: empty scope" % task_id)
	if acceptance.is_empty():
		_errors.append("%s: no acceptance criteria" % task_id)
	var fable_hits: int = 0
	for item: Variant in scope:
		var glob: String = str(item).replace("\\", "/")
		var sample: String = glob.replace("**", "x").replace("*", "x")
		if glob.split("/").has("..") or glob.begins_with("/") or glob.substr(1, 1) == ":":
			_errors.append("%s: unsafe scope %s" % [task_id, glob])
		if glob.begins_with("development/autonomy") or glob.begins_with("tools/"):
			_errors.append("%s: scope %s touches protected paths" % [task_id, glob])
		if _matches_any(sample, protected):
			_errors.append("%s: scope %s matches a protected glob" % [task_id, glob])
		if _matches_any(sample, fable_scopes):
			fable_hits += 1
			if not FABLE_CLASSES.has(task_class):
				_errors.append("%s: scope %s requires a Fable class" % [task_id, glob])
	for item: Variant in task["spec_refs"] as Array:
		var ref: String = str(item)
		if ref.contains("10_FUTURE_BACKLOG"):
			_errors.append("%s: future backlog is not a requirement source" % task_id)
		if not FileAccess.file_exists("res://" + ref):
			_errors.append("%s: spec_ref %s does not exist" % [task_id, ref])
	for item: Variant in task["prereqs"] as Array:
		if not seen.has(str(item)):
			_errors.append("%s: prereq %s is not an earlier task of the plan" % [task_id, str(item)])
	var evidence: Array = task["evidence"] as Array
	var folder: String = "development/autonomy/evidence/%s/" % task_id
	if not evidence.has(folder + "COMMANDS.md"):
		_errors.append("%s: evidence lacks COMMANDS.md" % task_id)
	for item: Variant in evidence:
		if not str(item).begins_with(folder):
			_errors.append("%s: evidence %s is outside %s" % [task_id, str(item), folder])
	for item: Variant in acceptance:
		if not item is String or str(item).length() < 20:
			_errors.append("%s: an acceptance criterion is not a sentence" % task_id)
	seen.append(suffix)
	print("TASK %s class=%s major=%s visual=%s prereqs=%d scope=%d fable_scopes=%d spec_refs=%d " % [
		task_id, task_class, str(task.get("major")), str(task.get("visual")),
		(task["prereqs"] as Array).size(), scope.size(), fable_hits, (task["spec_refs"] as Array).size()]
		+ "acceptance=%d evidence=%d description_chars=%d" % [
		acceptance.size(), evidence.size(), str(task.get("description", "")).length()])


func _read_object(path: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		_errors.append("cannot read %s" % path)
		return {}
	var json: JSON = JSON.new()
	var status: Error = json.parse(text)
	if status != OK or not json.data is Dictionary:
		_errors.append("%s is not a JSON object: line %d: %s" % [
			path, json.get_error_line(), json.get_error_message()])
		return {}
	return json.data as Dictionary


## The same rule as `norm_fp` of the supervisor: lower case, runs of other characters become one hyphen.
func _slug(text: String) -> String:
	var out: String = ""
	var pending: bool = false
	for index: int in text.to_lower().length():
		var c: String = text.to_lower()[index]
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			if pending and not out.is_empty():
				out += "-"
			pending = false
			out += c
		else:
			pending = true
	return out


func _matches_any(path: String, patterns: Array) -> bool:
	for pattern: Variant in patterns:
		var regex: RegEx = RegEx.new()
		if regex.compile(_glob_to_regex(str(pattern))) != OK:
			_errors.append("cannot compile the glob %s" % str(pattern))
			continue
		if regex.search(path) != null:
			return true
	return false


## The same rule as `glob_to_regex` of the supervisor: `**` crosses folders, `*` and `?` do not.
func _glob_to_regex(pattern: String) -> String:
	var p: String = pattern.replace("\\", "/")
	while p.begins_with("./"):
		p = p.substr(2)
	var out: String = "(?i)^"
	var i: int = 0
	while i < p.length():
		if p.substr(i, 3) == "**/":
			out += "(?:.*/)?"
			i += 3
		elif p.substr(i, 2) == "**":
			out += ".*"
			i += 2
		elif p[i] == "*":
			out += "[^/]*"
			i += 1
		elif p[i] == "?":
			out += "[^/]"
			i += 1
		else:
			if ".^$+()[]{}|\\".contains(p[i]):
				out += "\\"
			out += p[i]
			i += 1
	return out + "$"
