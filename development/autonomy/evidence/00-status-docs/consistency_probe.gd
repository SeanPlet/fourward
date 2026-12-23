extends SceneTree
## Evidence script of task 00-status-docs: cross-document consistency of README.md, docs/*.md and
## docs/plans/PHASE_00.md, the Phase 00 rows of the task ledger with their review records, and the
## search for future-backlog scope, extra maps or modes. It reads files inside the repository
## only (never development/autonomy/runtime), renders nothing and writes nothing but its own
## output file. The full record goes to consistency_probe_output.txt beside this script; the
## summary is printed.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/consistency_probe.gd

const FOLDER: String = "res://development/autonomy/evidence/00-status-docs/"
const OUT_FILE: String = FOLDER + "consistency_probe_output.txt"
const LEDGER: String = "res://development/autonomy/tasks.json"
const REVIEWS: String = "res://development/autonomy/reviews/"
const RUNTIME_PREFIX: String = "development/autonomy/runtime"
const BUDGET_FILES: Array[String] = [
	"res://resources/benchmark/budget_09_reference_targets.json",
	"res://resources/benchmark/budget_phase00_greybox_scene.json"]
const CAPTURES: Array[String] = ["boot_final_1080p.png", "bench_final_smoke.png"]
const EVIDENCE: Array[String] = [
	"COMMANDS.md", "consistency_check.md", "boot_final_1080p.png", "bench_final_smoke.json"]
## The 16 living documents of MASTER section 16 (README.md at the root, the others under docs/).
const LIVING_DOCS: Array[String] = [
	"README.md", "docs/GAME_DESIGN.md", "docs/ARCHITECTURE.md", "docs/DEVELOPMENT_ROADMAP.md",
	"docs/DEVELOPMENT_STATUS.md", "docs/MULTIPLAYER_SETUP.md", "docs/UPGRADE_CATALOG.md",
	"docs/TRACK_SEGMENT_GUIDE.md", "docs/FLOW_SYSTEM.md", "docs/BROADCAST_AND_COMMENTARY.md",
	"docs/BALANCE_NOTES.md", "docs/ASSET_LICENSES.md", "docs/TESTING_GUIDE.md",
	"docs/KNOWN_ISSUES.md", "docs/PERFORMANCE_REPORT.md", "docs/PERFORMANCE_BUDGETS.md"]
const ROOT_FILES: Array[String] = [
	"project.godot", "icon.svg", "icon.svg.import", "new_script.gd", "new_script.gd.uid",
	".editorconfig", ".gitignore", ".gitattributes", "README.md", "CLAUDE.md",
	"export_presets.cfg"]
const PATH_ROOTS: Array[String] = [
	"docs/", "development/", "tools/", "scripts/", "scenes/", "tests/", "resources/", "builds/",
	"assets/", "addons/", "asset_sources/", "Fourward_Development_Pack_V5_3/", ".godot/"]
## A path under one of these must exist; the other roots hold planned or git-ignored content.
const MUST_EXIST_ROOTS: Array[String] = [
	"docs/", "development/", "tools/", "Fourward_Development_Pack_V5_3/", "tests/",
	"scripts/boot", "scripts/benchmark", "scenes/boot", "scenes/benchmark",
	"resources/benchmark"]
const PATTERN_MARKS: Array[String] = ["<", ">", "*", "{", " ", "...", "%", "$", "|", "=", "["]
const FACT_PATTERNS: Dictionary[String, String] = {
	"ENGINE_VERSION": "4\\.\\d+[.\\-](?:stable|dev|beta|rc)[A-Za-z0-9.]*(?: \\((?:steam|official)\\))?",
	"GODOT_NAMED": "Godot \\d\\.\\d+|Godot \\d\\.x",
	"CPU": "i[3579]-\\d{4,5}[A-Z]*|Ryzen \\d \\d{4}",
	"GPU": "(?:RTX|GTX|RX) \\d{3,4}(?: Ti)?",
	"RAM": "34[, ]?289[, ]?475[, ]?584|\\b\\d+ GB\\b",
	"OS": "10\\.0\\.\\d{5}|build \\d{5}",
	"GPU_DRIVER": "32\\.0\\.\\d+\\.\\d+|\\b621\\.\\d+",
	"DISPLAY": "2560x1440|165(?:\\.\\d+)? Hz",
	"CORES": "\\d+ logical cores",
	"FRAME_TARGETS": "8\\.3\\d* ms|16\\.6\\d* ms|4\\.165\\d* ms|at least \\d+ FPS|\\b(?:120|60) FPS",
	"RENDERER_NAMES": "Forward\\+ on D3D12|Mobile on D3D12|Forward\\+ on Vulkan|Compatibility on OpenGL",
	"TEST_TOTALS": "suites=\\d+ tests=\\d+ failed=\\d+|\\d+ suites (?:and|with) \\d+ tests",
}
const RENDERER_SWITCH: String = (
	"(?i)(?:switch(?:es|ed)? to|replaced by|now uses|selects?|selected|chosen)"
	+ "[^.|]{0,60}(?:Mobile|Vulkan|Compatibility|OpenGL)")
const SCOPE_PATTERNS: Dictionary[String, String] = {
	"backlog": "(?i)10_FUTURE_BACKLOG|future[- ]backlog|\\bbacklog\\b",
	"campaign": "(?i)Road to Glory|\\bcareer\\b|\\bcampaign\\b|\\bstory\\b",
	"economy_and_services": (
		"(?i)\\bendless\\b|ranked|matchmaking|battle pass|microtransaction|cosmetic shop"
		+ "|persistent currenc|dedicated server|host migration|open[- ]world|\\bhub\\b"),
	"parked_features": (
		"(?i)\\breplays?\\b|highlight|Perfect Launch|boot customi[sz]ation|\\bmastery\\b"
		+ "|rivalr|team identit|long-term cosmetic"),
	"extra_maps": (
		"(?i)(?:second|third|additional|new|more|extra|other|multiple|further|future|next)"
		+ " (?:map|maps|circuit|circuits|venue|venues|track|tracks)\\b|seven separate maps"),
	"extra_modes": (
		"(?i)(?:extra|additional|new|optional|other|more|further|future) (?:game )?modes?\\b"
		+ "|time trial|battle mode|\\bco-?op\\b|split[- ]screen|team (?:mode|race)"),
}
const DEFER_PATTERN: String = (
	"(?i)defer|out of scope|not part|exclud|parked|\\bowner|never|\\bno\\b|\\bnot\\b|separate"
	+ "|future work|\\buntil\\b|without|forbid|prohibit|must not|do not|does not")
const WINDOW: int = 160

var _out: PackedStringArray = PackedStringArray()
var _summary: PackedStringArray = PackedStringArray()
var _docs: Dictionary[String, String] = {}


func _initialize() -> void:
	_load_docs()
	_facts()
	_renderer()
	_budgets()
	_paths()
	_ledger()
	_commands()
	_links()
	_scope_search()
	_files()
	var file: FileAccess = FileAccess.open(OUT_FILE, FileAccess.WRITE)
	if file == null:
		print("CONSISTENCY_PROBE_FAILED cannot write the output file")
		quit(1)
		return
	file.store_string("\n".join(_out) + "\n")
	file.close()
	for line: String in _summary:
		print(line)
	print("CONSISTENCY_PROBE_DONE documents=%d output_lines=%d" % [_docs.size(), _out.size()])
	quit(0)


func _emit(line: String, to_summary: bool) -> void:
	_out.append(line)
	if to_summary:
		_summary.append(line)


func _short(doc: String) -> String:
	return doc.get_file().get_basename()


func _exists(path: String) -> bool:
	return FileAccess.file_exists("res://" + path) or DirAccess.dir_exists_absolute("res://" + path)


func _load_docs() -> void:
	var names: Array[String] = ["README.md"]
	var in_docs: PackedStringArray = DirAccess.get_files_at("res://docs")
	in_docs.sort()
	for file: String in in_docs:
		if file.ends_with(".md"):
			names.append("docs/" + file)
	names.append("docs/plans/PHASE_00.md")
	for doc: String in names:
		_docs[doc] = FileAccess.get_file_as_string("res://" + doc)
		_emit("DOCUMENT %s lines=%d characters=%d" % [
				doc, _docs[doc].split("\n").size(), _docs[doc].length()], false)
	_emit("DOCUMENTS count=%d" % _docs.size(), true)


## Every distinct match of each fact pattern, with its count and the documents that hold it.
func _facts() -> void:
	for title: String in FACT_PATTERNS:
		var regex: RegEx = RegEx.create_from_string(FACT_PATTERNS[title])
		var counts: Dictionary[String, int] = {}
		var where: Dictionary[String, Dictionary] = {}
		for doc: String in _docs:
			for found: RegExMatch in regex.search_all(_docs[doc]):
				var text: String = found.get_string()
				counts[text] = int(counts.get(text, 0)) + 1
				if not where.has(text):
					where[text] = {}
				where[text][_short(doc)] = true
		_emit("FACT %s distinct=%d" % [title, counts.size()], true)
		var keys: Array = counts.keys()
		keys.sort()
		for text: String in keys:
			_emit("  [%s] x%d in %s" % [text, counts[text], ", ".join(where[text].keys())], true)


func _renderer() -> void:
	var project: String = FileAccess.get_file_as_string("res://project.godot")
	_emit("RENDERER project.godot d3d12=%s forward_plus_feature=%s method_override=%s" % [
			project.contains("rendering_device/driver.windows=\"d3d12\""),
			project.contains("\"Forward Plus\""),
			project.contains("renderer/rendering_method")], true)
	var regex: RegEx = RegEx.create_from_string(RENDERER_SWITCH)
	var hits: int = 0
	for doc: String in _docs:
		var lines: PackedStringArray = _docs[doc].split("\n")
		for index: int in lines.size():
			for found: RegExMatch in regex.search_all(lines[index]):
				hits += 1
				var from: int = maxi(0, found.get_start() - 100)
				_emit("  SWITCH_WORDING %s:%d ...%s..." % [_short(doc), index + 1,
						lines[index].substr(from, 260).strip_edges()], false)
	_emit("RENDERER switch_wording_hits=%d (each is listed in the output file)" % hits, true)


func _with_commas(number: int) -> String:
	var digits: String = str(number)
	var result: String = ""
	while digits.length() > 3:
		result = "," + digits.right(3) + result
		digits = digits.left(digits.length() - 3)
	return digits + result


## The limits of the two budget files and the documents that quote each number.
func _budgets() -> void:
	for path: String in BUDGET_FILES:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not parsed is Dictionary:
			_emit("BUDGET_FILE %s unreadable" % path, true)
			continue
		var budget: Dictionary = parsed
		var limits: Array = budget.get("limits", [])
		_emit("BUDGET_FILE %s provisional=%s limits=%d" % [
				path.get_file(), budget.get("provisional"), limits.size()], true)
		for limit: Dictionary in limits:
			var kind: String = "max" if limit.has("max") else "min"
			var value: float = limit[kind]
			var forms: Array[String] = []
			if value == floorf(value):
				forms.append(str(int(value)))
				if value >= 1000.0:
					forms.append(_with_commas(int(value)))
			else:
				forms.append(String.num(value))
			var quoted: Array[String] = []
			for doc: String in _docs:
				for form: String in forms:
					if _docs[doc].contains(form) and not quoted.has(_short(doc)):
						quoted.append(_short(doc))
			var in_budgets: bool = quoted.has("PERFORMANCE_BUDGETS")
			_emit("  %s %s %s quoted_in_budgets_document=%s also=%s" % [limit.get("metric"), kind,
					forms[0], in_budgets, ", ".join(quoted)], not in_budgets)


## Backticked tokens that are repository paths, and whether each exists.
func _paths() -> void:
	var regex: RegEx = RegEx.create_from_string("`([^`\\n]+)`")
	var missing_must: Dictionary[String, Dictionary] = {}
	var total: int = 0
	var total_missing_other: int = 0
	for doc: String in _docs:
		var checked: int = 0
		var existing: int = 0
		var patterns: int = 0
		var other_missing: int = 0
		var seen: Dictionary[String, bool] = {}
		for found: RegExMatch in regex.search_all(_docs[doc]):
			var token: String = found.get_string(1).trim_prefix("res://")
			var is_path: bool = ROOT_FILES.has(token)
			for root: String in PATH_ROOTS:
				if token.begins_with(root):
					is_path = true
			if not is_path or seen.has(token) or token.begins_with(RUNTIME_PREFIX):
				continue
			seen[token] = true
			var is_pattern: bool = false
			for mark: String in PATTERN_MARKS:
				if token.contains(mark):
					is_pattern = true
			if is_pattern:
				patterns += 1
				continue
			checked += 1
			var path: String = token.rstrip("/.,;:")
			if _exists(path):
				existing += 1
				continue
			var must: bool = ROOT_FILES.has(path)
			for root: String in MUST_EXIST_ROOTS:
				if path.begins_with(root):
					must = true
			if must:
				if not missing_must.has(path):
					missing_must[path] = {}
				missing_must[path][_short(doc)] = true
			else:
				other_missing += 1
				_emit("  PATH_NOT_PRESENT planned_or_ignored_area %s in %s" % [path, _short(doc)],
						false)
		total += checked
		total_missing_other += other_missing
		_emit("PATHS %s checked=%d existing=%d not_present_planned_or_ignored=%d patterns_skipped=%d"
				% [_short(doc), checked, existing, other_missing, patterns], SCOPE_DOCS.has(doc))
	_emit("PATHS_TOTAL checked=%d missing_where_it_must_exist=%d not_present_in_planned_areas=%d"
			% [total, missing_must.size(), total_missing_other], true)
	var keys: Array = missing_must.keys()
	keys.sort()
	for path: String in keys:
		_emit("  PATH_MISSING %s in %s" % [path, ", ".join(missing_must[path].keys())], true)


const SCOPE_DOCS: Array[String] = [
	"README.md", "docs/DEVELOPMENT_STATUS.md", "docs/KNOWN_ISSUES.md"]


## The Phase 00 rows of the task ledger, the review records, and the task ids used in documents.
func _ledger() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LEDGER))
	if not parsed is Dictionary:
		_emit("LEDGER unreadable", true)
		return
	var ledger: Dictionary = parsed
	var known: Dictionary[String, bool] = {}
	var tasks: Array = ledger.get("tasks", [])
	for task: Dictionary in tasks:
		known[str(task.get("id"))] = true
		if str(task.get("phase")) != "00":
			continue
		var verdicts: Array[String] = []
		var records: Array = task.get("verdicts", [])
		for verdict: Dictionary in records:
			var record: String = str(verdict.get("record"))
			verdicts.append("%s@%s valid=%s %s exists=%s" % [verdict.get("verdict"),
					str(verdict.get("sha")).left(7), verdict.get("valid"), record,
					_exists(record)])
		_emit("LEDGER %s kind=%s class=%s major=%s status=%s sessions=%d commit=%s review_of=%s"
				% [task.get("id"), task.get("kind"), task.get("class"), task.get("major"),
				task.get("status"), int(task.get("sessions", 0)),
				str(task.get("commit")).left(7), task.get("review_of")]
				+ " verdicts=[%s]" % "; ".join(verdicts), true)
	var phases: Dictionary = ledger.get("phases", {})
	_emit("LEDGER phases=%s" % JSON.stringify(phases), true)
	var review_files: PackedStringArray = DirAccess.get_files_at(REVIEWS)
	review_files.sort()
	for file: String in review_files:
		var record_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(REVIEWS + file))
		if not record_parsed is Dictionary:
			_emit("REVIEW_RECORD %s unreadable" % file, true)
			continue
		var record: Dictionary = record_parsed
		var verdict: Dictionary = record.get("verdict", {})
		var criteria: Array = verdict.get("criteria", [])
		var statuses: Dictionary[String, int] = {}
		for criterion: Dictionary in criteria:
			var status: String = str(criterion.get("status"))
			statuses[status] = int(statuses.get(status, 0)) + 1
		var issues: Array = verdict.get("issues", [])
		_emit("REVIEW_RECORD %s valid=%s task=%s reviewed=%s sha=%s verdict=%s criteria=%s issues=%d"
				% [file, record.get("valid"), verdict.get("task_id"),
				verdict.get("reviewed_task_id"), str(verdict.get("reviewed_sha")).left(7),
				verdict.get("verdict"), JSON.stringify(statuses), issues.size()]
				+ " keys=%s" % ",".join(verdict.keys()), true)
	var regex: RegEx = RegEx.create_from_string(
			"\\b(?:REV-)?00-[a-z][a-z0-9]*(?:-[a-z0-9]+)*\\b|\\b(?:PLAN|GATE)-\\d\\d\\b")
	var unknown: Dictionary[String, Dictionary] = {}
	var used: Dictionary[String, int] = {}
	for doc: String in _docs:
		for found: RegExMatch in regex.search_all(_docs[doc]):
			var id: String = found.get_string()
			used[id] = int(used.get(id, 0)) + 1
			if not known.has(id):
				if not unknown.has(id):
					unknown[id] = {}
				unknown[id][_short(doc)] = true
	_emit("TASK_IDS distinct_used=%d not_in_ledger=%d" % [used.size(), unknown.size()], true)
	for id: String in unknown:
		_emit("  TASK_ID_NOT_IN_LEDGER %s in %s" % [id, ", ".join(unknown[id].keys())], true)


func _commands() -> void:
	var wrappers: PackedStringArray = DirAccess.get_files_at("res://tools/dev")
	var regex: RegEx = RegEx.create_from_string("tools/dev/([a-z_]+)")
	var counts: Dictionary[String, int] = {}
	for doc: String in _docs:
		for found: RegExMatch in regex.search_all(_docs[doc]):
			var wrapper: String = found.get_string(1)
			counts[wrapper] = int(counts.get(wrapper, 0)) + 1
	for wrapper: String in counts:
		_emit("COMMAND_WRAPPER tools/dev/%s x%d exists=%s" % [
				wrapper, counts[wrapper], wrappers.has(wrapper)], true)
	var forms: RegEx = RegEx.create_from_string("`(tools/dev/[^`\\n]+)`")
	for doc: String in _docs:
		var seen: Dictionary[String, bool] = {}
		for found: RegExMatch in forms.search_all(_docs[doc]):
			seen[found.get_string(1)] = true
		for form: String in seen:
			_emit("  COMMAND_FORM %s: %s" % [_short(doc), form], false)
		_emit("COMMAND_FORMS %s distinct=%d" % [_short(doc), seen.size()], false)


func _links() -> void:
	for doc: String in LIVING_DOCS:
		_emit("LIVING_DOCUMENT %s exists=%s" % [doc, _exists(doc)], true)
	var regex: RegEx = RegEx.create_from_string("docs/[A-Za-z0-9_/]+\\.md")
	var link: RegEx = RegEx.create_from_string("\\]\\(([^)\\s]+)\\)")
	var missing: int = 0
	var checked: int = 0
	for doc: String in _docs:
		var seen: Dictionary[String, bool] = {}
		for found: RegExMatch in regex.search_all(_docs[doc]):
			seen[found.get_string()] = true
		for found: RegExMatch in link.search_all(_docs[doc]):
			var target: String = found.get_string(1).get_slice("#", 0)
			if target == "" or target.contains("://"):
				continue
			seen[doc.get_base_dir().path_join(target).simplify_path()] = true
		for target: String in seen:
			checked += 1
			if not _exists(target):
				missing += 1
				_emit("  DOCUMENT_LINK_MISSING %s in %s" % [target, _short(doc)], true)
	_emit("DOCUMENT_LINKS checked=%d missing=%d" % [checked, missing], true)


## Every hit of the scope patterns; a hit without a deferral word near it is printed for a
## reading by the worker.
func _scope_search() -> void:
	var defer: RegEx = RegEx.create_from_string(DEFER_PATTERN)
	_emit("SCOPE_SEARCH window=%d deferral_words=%s" % [WINDOW, DEFER_PATTERN], true)
	for label: String in SCOPE_PATTERNS:
		var regex: RegEx = RegEx.create_from_string(SCOPE_PATTERNS[label])
		var hits: int = 0
		var to_read: int = 0
		var per_doc: Dictionary[String, int] = {}
		_emit("SCOPE_PATTERN %s = %s" % [label, SCOPE_PATTERNS[label]], true)
		for doc: String in _docs:
			var lines: PackedStringArray = _docs[doc].split("\n")
			for index: int in lines.size():
				for found: RegExMatch in regex.search_all(lines[index]):
					hits += 1
					per_doc[_short(doc)] = int(per_doc.get(_short(doc), 0)) + 1
					var from: int = maxi(0, found.get_start() - WINDOW)
					var text: String = lines[index].substr(from,
							found.get_end() - from + WINDOW).strip_edges()
					var deferred: bool = defer.search(text) != null
					_emit("  SCOPE_HIT %s %s:%d deferral_word_near=%s [%s] ...%s..." % [label,
							_short(doc), index + 1, deferred, found.get_string(), text], false)
					if not deferred:
						to_read += 1
						_emit("  TO_READ %s:%d [%s] ...%s..." % [_short(doc), index + 1,
								found.get_string(), text.left(230)], true)
		_emit("SCOPE_RESULT %s hits=%d without_deferral_word=%d per_document=%s" % [
				label, hits, to_read, JSON.stringify(per_doc)], true)


func _files() -> void:
	for file: String in CAPTURES:
		var image: Image = Image.load_from_file(FOLDER + file)
		if image == null or image.is_empty():
			_emit("CAPTURE %s loads=false" % file, true)
			continue
		_emit("CAPTURE %s size=%dx%d" % [file, image.get_width(), image.get_height()], true)
	for file: String in EVIDENCE:
		_emit("EVIDENCE_FILE %s exists=%s" % [file, FileAccess.file_exists(FOLDER + file)], true)
