extends SceneTree
## Reviewer probe of REV-00-technical-plan (session 2). Not game code. Read-only: it prints and writes nothing.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_docs_probe.gd -- <parts>
## <parts> is a word made of the letters a, b, c, d (for example "ad"); without it every part runs.
##
## PART_A (criterion 6): collects the engine names that docs/TECHNICAL_PLAN.md (P), docs/ARCHITECTURE.md (A) and
##   docs/DEVELOPMENT_ROADMAP.md (R) use (backticked tokens, the gdscript blocks, flags and setting paths anywhere
##   in the text, class names in prose) and checks that the builder's api_checks.md names each of them.
## PART_B (criterion 6): opens every "file.xml:line" citation of api_checks.md in the engine reference and checks
##   that the cited line declares the cited name; checks that cited class files exist (exact case).
## PART_C (criteria 5 and 7): searches every double-quoted passage of the three documents in the pack; checks the
##   05 table, the 16 living documents and the 21 systems of MASTER against the documents.
## PART_D (criterion 1): structure of the registers of the technical plan.
## It reads nothing outside res://.

const DOCUMENTS: Array[String] = [
	"res://docs/TECHNICAL_PLAN.md",
	"res://docs/ARCHITECTURE.md",
	"res://docs/DEVELOPMENT_ROADMAP.md",
]
const LETTERS: Array[String] = ["P", "A", "R"]
const API_CHECKS: String = "res://development/autonomy/evidence/00-technical-plan/api_checks.md"
const ENGINE_DOCS: String = "res://.godot/engine_docs/"
const PACK_DIR: String = "res://Fourward_Development_Pack_V5_3/"
const OTHER_SOURCES: Array[String] = [
	"res://CLAUDE.md",
	"res://docs/plans/PHASE_00.md",
	"res://docs/REPOSITORY_AUDIT.md",
	"res://docs/KNOWN_ISSUES.md",
	"res://docs/ART_ASSET_PLAN.md",
	"res://docs/VISUAL_REFERENCE_MAP.md",
	"res://development/autonomy/DECISIONS.md",
	"res://development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md",
]
const TD_LABELS: Array[String] = [
	"**Context.**", "**Decision.**", "**Alternatives.**", "**Consequences.**", "**Status.**", "**Links.**",
]
const RANK_LABELS: Array[String] = ["PACK_EXACT", "PACK_RELAXED", "OTHER_SOURCE", "NOT_FOUND"]

var _api_text: String = ""
var _whitespace: RegEx = null
var _xml_cache: Dictionary = {}
var _doc_class_files: Dictionary = {}
var _global_functions: Dictionary = {}
var _global_enums: Dictionary = {}
var _annotations: Dictionary = {}


func _initialize() -> void:
	_whitespace = RegEx.create_from_string("\\s+")
	_api_text = FileAccess.get_file_as_string(API_CHECKS).replace("\r", "")
	for file_name: String in DirAccess.get_files_at(ENGINE_DOCS + "doc/classes"):
		_doc_class_files[file_name] = true
	var parts: String = "abcd"
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.size() > 0:
		parts = arguments[0]
	var version: Dictionary = Engine.get_version_info()
	print("REV_DOCS_PROBE engine=", version["string"], " parts=", parts)
	if parts.contains("a"):
		_part_a()
	if parts.contains("b"):
		_part_b()
	if parts.contains("c"):
		_part_c()
	if parts.contains("d"):
		_part_d()
	print("REV_DOCS_PROBE_END")
	quit(0)


func _note(target: Dictionary, key: String, letter: String) -> void:
	var letters: String = target.get(key, "")
	if not letters.contains(letter):
		letters += letter
	target[key] = letters


func _normalise(text: String) -> String:
	return _whitespace.sub(text.replace("\r", ""), " ", true).strip_edges()


func _relax(text: String) -> String:
	return _normalise(text.replace("*", "").replace("`", ""))


func _names_in(relative: String, pattern: String) -> Dictionary:
	var result: Dictionary = {}
	var regex: RegEx = RegEx.create_from_string(pattern)
	var text: String = FileAccess.get_file_as_string(ENGINE_DOCS + relative)
	for found: RegExMatch in regex.search_all(text):
		result[found.get_string(1)] = true
	return result


func _xml_line(relative: String, number: int) -> String:
	if not _xml_cache.has(relative):
		_xml_cache[relative] = FileAccess.get_file_as_string(ENGINE_DOCS + relative).replace("\r", "").split("\n")
	var lines: PackedStringArray = _xml_cache[relative]
	if number < 1 or number > lines.size():
		return "<no such line>"
	return lines[number - 1].strip_edges()


func _member_kind(class_identifier: String, member: String) -> String:
	if ClassDB.class_has_method(class_identifier, member):
		return "method"
	if ClassDB.class_has_signal(class_identifier, member):
		return "signal"
	for info: Dictionary in ClassDB.class_get_property_list(class_identifier):
		var property_name: String = info["name"]
		if property_name == member:
			return "property"
	if ClassDB.class_has_integer_constant(class_identifier, member):
		return "constant"
	if ClassDB.class_has_enum(class_identifier, member):
		return "enum"
	return "MISSING"


func _own_member_kind(class_identifier: String, member: String) -> String:
	if ClassDB.class_has_method(class_identifier, member, true):
		return "method"
	for info: Dictionary in ClassDB.class_get_property_list(class_identifier, true):
		var property_name: String = info["name"]
		if property_name == member:
			return "property"
	for info: Dictionary in ClassDB.class_get_signal_list(class_identifier, true):
		var signal_name: String = info["name"]
		if signal_name == member:
			return "signal"
	return ""


func _classify(word: String) -> String:
	if word.begins_with("@"):
		if _annotations.has(word):
			return "annotation"
		return ""
	if word.contains("."):
		var owner_name: String = word.get_slice(".", 0)
		if ClassDB.class_exists(owner_name):
			return "member:" + _member_kind(owner_name, word.get_slice(".", 1))
		return ""
	if ClassDB.class_exists(word):
		return "class"
	if _doc_class_files.has(word + ".xml"):
		return "builtin_type"
	if _global_functions.has(word):
		return "global_function"
	if _global_enums.has(word):
		return "global_enum"
	return ""


func _note_engine_word(word: String, letter: String, names: Dictionary, where: Dictionary) -> void:
	var candidates: PackedStringArray = PackedStringArray([word])
	if word.contains("."):
		var owner_name: String = word.get_slice(".", 0)
		if ClassDB.class_exists(owner_name):
			candidates.append(owner_name)
		else:
			candidates = word.split(".")
	for candidate: String in candidates:
		var kind: String = _classify(candidate)
		if kind != "":
			names[candidate] = kind
			_note(where, candidate, letter)


func _covered(engine_name: String) -> String:
	if _api_text.contains("`" + engine_name + "`") or _api_text.contains("`" + engine_name + "()`"):
		return "listed"
	if _api_text.contains(engine_name):
		return "in_text"
	return "MISSING"


func _print_coverage(label: String, items: Dictionary, kinds: Dictionary) -> void:
	var keys: Array = items.keys()
	keys.sort()
	var parts: PackedStringArray = PackedStringArray()
	var missing: PackedStringArray = PackedStringArray()
	var only_in_text: PackedStringArray = PackedStringArray()
	for key: String in keys:
		var status: String = _covered(key)
		if status == "MISSING":
			missing.append(key)
		elif status == "in_text":
			only_in_text.append(key)
		var kind: String = kinds.get(key, "")
		var letters: String = items[key]
		if kind == "":
			parts.append(key + "{" + letters + "}")
		else:
			parts.append(key + "{" + kind + ";" + letters + "}")
	print(label, " count=", parts.size(), ": ", ", ".join(parts))
	print(label, "_NOT_BETWEEN_BACKTICKS_BUT_IN_TEXT_OF_API_CHECKS count=", only_in_text.size(), ": ",
			", ".join(only_in_text))
	print(label, "_MISSING_IN_API_CHECKS count=", missing.size(), ": ", ", ".join(missing))


func _part_a() -> void:
	print("PART_A engine names used by the three documents; is each one named in api_checks.md?")
	var known_settings: Dictionary = {}
	var setting_by_leaf: Dictionary = {}
	for info: Dictionary in ProjectSettings.get_property_list():
		var setting_name: String = info["name"]
		known_settings[setting_name] = true
		var segments: PackedStringArray = setting_name.split("/")
		if segments.size() >= 3:
			setting_by_leaf[segments[segments.size() - 1]] = setting_name
	_global_functions = _names_in("doc/classes/@GlobalScope.xml", "<method name=\"([a-z_0-9]+)\"")
	_global_functions.merge(_names_in("modules/gdscript/doc_classes/@GDScript.xml", "<method name=\"([a-z_0-9]+)\""))
	_annotations = _names_in("modules/gdscript/doc_classes/@GDScript.xml", "<annotation name=\"(@[a-z_]+)\"")
	_global_enums = _names_in("doc/classes/@GlobalScope.xml", "enum=\"([A-Za-z_.]+)\"")
	print("REFERENCE doc_class_files=", _doc_class_files.size(), " global_functions=", _global_functions.size(),
			" annotations=", _annotations.size(), " global_enums=", _global_enums.size(),
			" known_settings=", known_settings.size())

	var token_pattern: RegEx = RegEx.create_from_string("`([^`\\n]+)`")
	var word_pattern: RegEx = RegEx.create_from_string("@?[A-Za-z_][A-Za-z0-9_]*(?:\\.[A-Za-z_][A-Za-z0-9_]*)?")
	var plain_word_pattern: RegEx = RegEx.create_from_string("[A-Za-z_][A-Za-z0-9_]*")
	var path_pattern: RegEx = RegEx.create_from_string("[a-z_0-9]+(?:/[a-z_0-9.]+)+")
	var flag_pattern: RegEx = RegEx.create_from_string("(?<![A-Za-z0-9-])--?[a-z][a-z0-9-]*")
	var single_lower: RegEx = RegEx.create_from_string("^[a-z_][a-z0-9_]*(\\(\\))?$")

	var names: Dictionary = {}
	var where: Dictionary = {}
	var flags: Dictionary = {}
	var settings: Dictionary = {}
	var lower_tokens: Dictionary = {}
	var prose_classes: Dictionary = {}
	var token_count: int = 0
	var code_lines: int = 0

	for index: int in DOCUMENTS.size():
		var letter: String = LETTERS[index]
		var text: String = FileAccess.get_file_as_string(DOCUMENTS[index]).replace("\r", "")
		for found: RegExMatch in token_pattern.search_all(text):
			var token: String = found.get_string(1).strip_edges()
			token_count += 1
			for word_match: RegExMatch in word_pattern.search_all(token):
				_note_engine_word(word_match.get_string(0), letter, names, where)
			if single_lower.search(token) != null:
				_note(lower_tokens, token.trim_suffix("()"), letter)
		var inside: bool = false
		for line: String in text.split("\n"):
			var stripped: String = line.strip_edges()
			if not inside and stripped == "```gdscript":
				inside = true
			elif inside and stripped == "```":
				inside = false
			elif inside:
				code_lines += 1
				var code: String = line
				var hash_at: int = code.find("#")
				if hash_at >= 0:
					code = code.substr(0, hash_at)
				for word_match: RegExMatch in word_pattern.search_all(code):
					_note_engine_word(word_match.get_string(0), letter + "c", names, where)
		for word_match: RegExMatch in plain_word_pattern.search_all(text):
			var word: String = word_match.get_string(0)
			if ClassDB.class_exists(word):
				_note(prose_classes, word, letter)
		for flag_match: RegExMatch in flag_pattern.search_all(text):
			_note(flags, flag_match.get_string(0), letter)
		for path_match: RegExMatch in path_pattern.search_all(text):
			var clean: String = path_match.get_string(0).trim_suffix(".")
			if known_settings.has(clean):
				_note(settings, clean, letter)

	var named_classes: Array[String] = []
	for engine_name: String in names:
		var kind: String = names[engine_name]
		if kind == "class":
			named_classes.append(engine_name)
	named_classes.sort()
	for token: String in lower_tokens:
		if names.has(token):
			continue
		if token.contains("_") and setting_by_leaf.has(token):
			names[token] = "setting_leaf=" + String(setting_by_leaf[token])
			where[token] = lower_tokens[token]
			continue
		for class_identifier: String in named_classes:
			var own_kind: String = _own_member_kind(class_identifier, token)
			if own_kind != "":
				names[token] = own_kind + "_of_" + class_identifier
				where[token] = lower_tokens[token]
				break

	print("COLLECTED backticked_tokens=", token_count, " gdscript_block_lines=", code_lines)
	_print_coverage("ENGINE_NAMES", where, names)
	_print_coverage("SETTINGS", settings, {})
	_print_coverage("FLAGS", flags, {})
	var uncovered_prose: PackedStringArray = PackedStringArray()
	var prose_keys: Array = prose_classes.keys()
	prose_keys.sort()
	for word: String in prose_keys:
		if not _api_text.contains(word):
			uncovered_prose.append(word + "{" + String(prose_classes[word]) + "}")
	print("WORDS_THAT_ARE_ENGINE_CLASS_NAMES count=", prose_keys.size(), " not_in_api_checks=", uncovered_prose.size(),
			": ", ", ".join(uncovered_prose))


func _part_b() -> void:
	print("PART_B citations of api_checks.md opened in the engine reference")
	var ref_pattern: RegEx = RegEx.create_from_string("`([A-Za-z0-9_@/.]+\\.xml)?:(\\d+)`")
	var file_pattern: RegEx = RegEx.create_from_string("`([A-Za-z0-9_@/.]+\\.xml)`")
	var token_pattern: RegEx = RegEx.create_from_string("`([^`\\n]+)`")
	var setting_row: RegEx = RegEx.create_from_string("^\\| `([a-z_0-9/.]+)` \\| (.*?) \\| (.*?) \\| (\\d+) \\|")
	var default_pattern: RegEx = RegEx.create_from_string("default=\"([^\"]*)\"")
	var refs_total: int = 0
	var refs_ok: int = 0
	var files_total: int = 0
	var files_missing: PackedStringArray = PackedStringArray()
	var settings_total: int = 0
	var settings_ok: int = 0
	var line_number: int = 0
	for raw_line: String in _api_text.split("\n"):
		line_number += 1
		var row: RegExMatch = setting_row.search(raw_line)
		if row != null:
			settings_total += 1
			var setting: String = row.get_string(1)
			var cited_line: int = row.get_string(4).to_int()
			var setting_xml: String = _xml_line("doc/classes/ProjectSettings.xml", cited_line)
			var default_match: RegExMatch = default_pattern.search(setting_xml)
			var default_value: String = "<none>"
			if default_match != null:
				default_value = default_match.get_string(1)
			var name_on_line: bool = setting_xml.contains("name=\"" + setting + "\"")
			if name_on_line:
				settings_ok += 1
			print("SETTING_ROW ", setting, " cited_line=", cited_line, " declared_on_that_line=", name_on_line,
					" xml_default=", default_value.xml_unescape(), " cell_default=", row.get_string(2))
			continue

		for file_match: RegExMatch in file_pattern.search_all(raw_line):
			var cited_file: String = file_match.get_string(1)
			files_total += 1
			var exists: bool = false
			if cited_file.begins_with("modules/"):
				exists = FileAccess.file_exists(ENGINE_DOCS + cited_file)
			else:
				exists = _doc_class_files.has(cited_file.trim_prefix("doc/classes/"))
			if not exists:
				files_missing.append("L" + str(line_number) + ":" + cited_file)

		var ref_matches: Array[RegExMatch] = ref_pattern.search_all(raw_line)
		if ref_matches.is_empty():
			continue
		var row_names: PackedStringArray = PackedStringArray()
		var name_source: String = raw_line
		if raw_line.begins_with("|"):
			name_source = raw_line.get_slice("|", 1)
		for found: RegExMatch in token_pattern.search_all(name_source):
			var token: String = found.get_string(1)
			if not token.contains(".xml"):
				row_names.append(token)
		var paired: bool = row_names.size() == ref_matches.size()
		var current_file: String = ""
		for ref_index: int in ref_matches.size():
			var ref_match: RegExMatch = ref_matches[ref_index]
			var path: String = ref_match.get_string(1)
			if path != "":
				if path.begins_with("doc/") or path.begins_with("modules/"):
					current_file = path
				else:
					current_file = "doc/classes/" + path
			var cited: int = ref_match.get_string(2).to_int()
			var xml_line: String = _xml_line(current_file, cited)
			refs_total += 1
			var candidates: PackedStringArray = row_names
			if paired:
				candidates = PackedStringArray([row_names[ref_index]])
			var matched: String = ""
			for candidate: String in candidates:
				var leaf: String = candidate.trim_suffix("()")
				if not leaf.contains("/") and leaf.contains("."):
					leaf = leaf.get_slice(".", leaf.get_slice_count(".") - 1)
				if xml_line.contains("name=\"" + leaf + "\"") or xml_line.contains("enum=\"" + leaf + "\""):
					matched = candidate
					break
			if matched != "":
				refs_ok += 1
			else:
				matched = "NONE"
			print("REF L", line_number, " ", current_file.get_file(), ":", cited, " declares=", matched, " xml=",
					xml_line.left(84))
	print("PART_B_SUMMARY line_refs=", refs_total, " line_refs_declaring_the_cited_name=", refs_ok,
			" setting_rows=", settings_total, " setting_rows_declared_on_cited_line=", settings_ok,
			" cited_class_files=", files_total, " cited_class_files_missing=", files_missing.size(), ": ",
			", ".join(files_missing))


func _split_blocks(text: String) -> PackedStringArray:
	var blocks: PackedStringArray = PackedStringArray()
	var current: PackedStringArray = PackedStringArray()
	var in_fence: bool = false
	for line: String in text.split("\n"):
		var stripped: String = line.strip_edges()
		if stripped.begins_with("```"):
			in_fence = not in_fence
			continue
		if in_fence:
			continue
		if stripped == "":
			if not current.is_empty():
				blocks.append("\n".join(current))
				current = PackedStringArray()
		else:
			current.append(line)
	if not current.is_empty():
		blocks.append("\n".join(current))
	return blocks


func _files_containing(fragment: String, texts: Dictionary) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for file_name: String in texts:
		var text: String = texts[file_name]
		if text.contains(fragment):
			result.append(file_name)
	return result


func _list_after(text: String, marker: String) -> PackedStringArray:
	var items: PackedStringArray = PackedStringArray()
	var start: int = text.find(marker)
	if start < 0:
		return items
	var rest: String = text.substr(start + marker.length())
	var end: int = rest.find(". ")
	for item: String in rest.substr(0, end).split(", "):
		items.append(item.strip_edges())
	return items


func _part_c() -> void:
	print("PART_C quoted passages of the three documents searched in the pack")
	var pack: Dictionary = {}
	var pack_relaxed: Dictionary = {}
	for file_name: String in DirAccess.get_files_at(PACK_DIR):
		if file_name.ends_with(".md"):
			var pack_text: String = FileAccess.get_file_as_string(PACK_DIR + file_name)
			pack[file_name] = _normalise(pack_text)
			pack_relaxed[file_name] = _relax(pack_text)
	var others: Dictionary = {}
	for path: String in OTHER_SOURCES:
		others[path.get_file()] = _relax(FileAccess.get_file_as_string(path))
	print("SOURCES pack_files=", pack.size(), " other_files=", others.size())

	var quote_pattern: RegEx = RegEx.create_from_string("\"([^\"]{8,700})\"")
	var claim_pattern: RegEx = RegEx.create_from_string(
			"(MASTER|CLAUDE\\.md|(?<![0-9.])(?:0[1-9]|1[0-3]))`?(?: section)?(?: [0-9]+[A-Z]?)?$")
	for index: int in DOCUMENTS.size():
		var letter: String = LETTERS[index]
		var text: String = FileAccess.get_file_as_string(DOCUMENTS[index]).replace("\r", "")
		var counts: Dictionary = {}
		var by_file: Dictionary = {}
		var total: int = 0
		var claims: int = 0
		var claims_ok: int = 0
		for block: String in _split_blocks(text):
			var flat: String = _normalise(block)
			for found: RegExMatch in quote_pattern.search_all(flat):
				var quote: String = found.get_string(1)
				total += 1
				var worst: int = 0
				var checked: int = 0
				var files: PackedStringArray = PackedStringArray()
				for raw_fragment: String in quote.split("..."):
					var fragment: String = raw_fragment.strip_edges()
					if fragment.length() < 6:
						continue
					checked += 1
					var rank: int = 0
					var fragment_files: PackedStringArray = _files_containing(fragment, pack)
					if fragment_files.is_empty():
						rank = 1
						fragment_files = _files_containing(_relax(fragment), pack_relaxed)
					if fragment_files.is_empty():
						rank = 2
						fragment_files = _files_containing(_relax(fragment), others)
					if fragment_files.is_empty():
						rank = 3
					worst = maxi(worst, rank)
					for file_name: String in fragment_files:
						if not files.has(file_name):
							files.append(file_name)
				var label: String = "TOO_SHORT"
				if checked > 0:
					label = RANK_LABELS[worst]
				counts[label] = int(counts.get(label, 0)) + 1
				var start: int = found.get_start(0)
				var before: String = flat.substr(maxi(0, start - 30), mini(30, start))
				var trimmed: String = before.strip_edges().trim_suffix("(").strip_edges().trim_suffix(":")
				trimmed = trimmed.trim_suffix(",").strip_edges()
				var claim: String = ""
				var claim_match: RegExMatch = claim_pattern.search(trimmed)
				if claim_match != null:
					claim = claim_match.get_string(1)
				var claim_ok: bool = true
				if claim != "" and checked > 0:
					claims += 1
					claim_ok = false
					for file_name: String in files:
						if claim == "MASTER" and file_name == "MASTER_PROMPT.md":
							claim_ok = true
						elif claim == "CLAUDE.md" and file_name == "CLAUDE.md":
							claim_ok = true
						elif file_name.begins_with(claim + "_"):
							claim_ok = true
					if claim_ok:
						claims_ok += 1
				if label == "PACK_EXACT" and claim_ok:
					for file_name: String in files:
						by_file[file_name] = int(by_file.get(file_name, 0)) + 1
				else:
					print("QUOTE ", letter, " ", label, " files=", files, " claim=", claim, " claim_ok=", claim_ok,
							" <", before.right(24), "> \"", quote.left(96), "\"")
		print("QUOTES_SUMMARY ", letter, " total=", total, " ", counts, " source_named_before_quote=", claims,
				" of_which_found_in_that_source=", claims_ok, " exact_by_file=", by_file)

	# The table of 05: every deliverable and gate, cell for cell.
	var roadmap: String = FileAccess.get_file_as_string(DOCUMENTS[2]).replace("\r", "")
	var plan: String = FileAccess.get_file_as_string(DOCUMENTS[0]).replace("\r", "")
	var architecture: String = FileAccess.get_file_as_string(DOCUMENTS[1]).replace("\r", "")
	var phase_rows: int = 0
	var phase_rows_ok: int = 0
	var phases_text: String = FileAccess.get_file_as_string(PACK_DIR + "05_IMPLEMENTATION_PHASES.md").replace("\r", "")
	for line: String in phases_text.split("\n"):
		if line.begins_with("| 0") or line.begins_with("| 1"):
			var cells: PackedStringArray = line.split("|")
			if cells.size() < 4:
				continue
			phase_rows += 1
			var phase: String = cells[1].strip_edges()
			var deliverable: String = cells[2].strip_edges()
			var gate: String = cells[3].strip_edges()
			var in_roadmap: bool = roadmap.contains("| " + phase + " | \"" + deliverable + "\" | \"" + gate + "\" |")
			var in_plan: bool = plan.contains("| " + phase + " | \"" + gate + "\" |")
			if in_roadmap and in_plan:
				phase_rows_ok += 1
			print("PHASE_ROW ", phase, " roadmap_row_has_deliverable_and_gate_verbatim=", in_roadmap,
					" plan_row_has_gate_verbatim=", in_plan)
	print("PHASE_ROWS total=", phase_rows, " verbatim_in_both=", phase_rows_ok)

	var master: String = _normalise(FileAccess.get_file_as_string(PACK_DIR + "MASTER_PROMPT.md"))
	var living: PackedStringArray = _list_after(master, "Required living project docs: ")
	var living_found: int = 0
	var roadmap_lines: PackedStringArray = roadmap.split("\n")
	for document_name: String in living:
		var path_token: String = "`docs/" + document_name + "`"
		if document_name == "README.md":
			path_token = "`README.md`"
		var owning: String = "ROW_MISSING"
		for line: String in roadmap_lines:
			if line.begins_with("|") and line.contains("| " + path_token + " |"):
				var cells: PackedStringArray = line.split("|")
				if cells.size() >= 6:
					owning = cells[1].strip_edges() + " owning_phase=" + cells[4].strip_edges().left(50)
					living_found += 1
				break
		print("LIVING_DOC ", document_name, " row=", owning)
	print("LIVING_DOCS in_master=", living.size(), " rows_in_roadmap=", living_found)

	var systems: PackedStringArray = _list_after(master, "Suggested boundaries: ")
	var systems_found: int = 0
	var architecture_lines: PackedStringArray = architecture.split("\n")
	for system: String in systems:
		var cell: String = "| " + system.replace("/", " / ") + " |"
		var phase_cell: String = "ROW_MISSING"
		for line: String in architecture_lines:
			if line.begins_with(cell):
				var cells: PackedStringArray = line.split("|")
				phase_cell = "layer=" + cells[2].strip_edges().left(34) + " phase=" + cells[cells.size() - 2].strip_edges()
				systems_found += 1
				break
		print("SYSTEM ", system, " ", phase_cell)
	print("SYSTEMS in_master=", systems.size(), " rows_in_architecture_2_2=", systems_found)

	var layout_pattern: RegEx = RegEx.create_from_string("`([a-z_]+)/\\{([a-z_,]+)\\}`")
	var layout_start: int = master.find("Recommended layout: ")
	var layout_text: String = master.substr(layout_start, master.find("Suggested boundaries: ") - layout_start)
	var folders_total: int = 0
	var folders_missing: PackedStringArray = PackedStringArray()
	for found: RegExMatch in layout_pattern.search_all(layout_text):
		var parent: String = found.get_string(1)
		for leaf: String in found.get_string(2).split(","):
			folders_total += 1
			var present: bool = architecture.contains("`" + parent + "/" + leaf + "`")
			if not present:
				for line: String in architecture_lines:
					if line.begins_with("| `" + parent + "/") and line.get_slice("|", 1).contains("`" + leaf + "`"):
						present = true
						break
			if not present:
				folders_missing.append(parent + "/" + leaf)
	print("LAYOUT_FOLDERS in_master=", folders_total, " missing_in_architecture=", folders_missing.size(), ": ",
			", ".join(folders_missing))


func _part_d() -> void:
	print("PART_D registers of docs/TECHNICAL_PLAN.md")
	var lines: PackedStringArray = FileAccess.get_file_as_string(DOCUMENTS[0]).replace("\r", "").split("\n")
	var assumption_pattern: RegEx = RegEx.create_from_string("^\\| A-(\\d{3}) \\|")
	var risk_pattern: RegEx = RegEx.create_from_string("^\\| TR-(\\d{2}) \\|")
	var phase_pattern: RegEx = RegEx.create_from_string("^\\| (\\d{2}) [A-Z]")
	var assumptions: int = 0
	var assumptions_in_order: bool = true
	var verified: int = 0
	var unverified: int = 0
	var mixed: PackedStringArray = PackedStringArray()
	var neither: PackedStringArray = PackedStringArray()
	var empty_evidence: PackedStringArray = PackedStringArray()
	var risks: int = 0
	var risks_in_order: bool = true
	var phases: PackedStringArray = PackedStringArray()
	var section: String = ""
	var decision_id: String = ""
	var decision_body: String = ""
	var decisions: int = 0
	var decisions_complete: int = 0
	var prerequisites: int = 0
	for line: String in lines:
		if line.begins_with("## "):
			if decision_id != "":
				decisions += 1
				if _report_decision(decision_id, decision_body):
					decisions_complete += 1
				decision_id = ""
			section = line
		if line.begins_with("### TD-"):
			if decision_id != "":
				decisions += 1
				if _report_decision(decision_id, decision_body):
					decisions_complete += 1
			decision_id = line.trim_prefix("### ")
			decision_body = ""
		elif decision_id != "":
			decision_body += line + "\n"
		var found: RegExMatch = assumption_pattern.search(line)
		if found != null:
			assumptions += 1
			if found.get_string(1).to_int() != assumptions:
				assumptions_in_order = false
			var cells: PackedStringArray = line.split("|")
			var status: String = cells[3].strip_edges().to_lower().replace("*", "")
			var evidence: String = cells[4].strip_edges()
			var says_unverified: bool = status.contains("unverified")
			var says_verified: bool = status.replace("unverified", "").contains("verified")
			if says_verified and says_unverified:
				mixed.append("A-" + found.get_string(1))
			elif says_verified:
				verified += 1
			elif says_unverified:
				unverified += 1
			else:
				neither.append("A-" + found.get_string(1))
			if evidence.length() < 10:
				empty_evidence.append("A-" + found.get_string(1))
		found = risk_pattern.search(line)
		if found != null:
			risks += 1
			if found.get_string(1).to_int() != risks:
				risks_in_order = false
		if section.begins_with("## 3."):
			found = phase_pattern.search(line)
			if found != null:
				phases.append(found.get_string(1))
		if section.begins_with("## 6.") and line.begins_with("| ") and not line.begins_with("| Item") \
				and not line.begins_with("|---"):
			prerequisites += 1
	print("ASSUMPTIONS rows=", assumptions, " numbered_001_upward_without_gap=", assumptions_in_order,
			" verified_only=", verified, " unverified_only=", unverified, " verified_in_part=", mixed.size(), " ",
			mixed, " neither_word=", neither, " evidence_cell_shorter_than_10_chars=", empty_evidence)
	print("DECISIONS entries=", decisions, " with_all_six_fields=", decisions_complete)
	print("RISKS rows=", risks, " numbered_01_upward_without_gap=", risks_in_order)
	print("PHASE_APPROACH rows=", phases.size(), " phases=", ",".join(phases))
	print("EXTERNAL_PREREQUISITES rows=", prerequisites)


func _report_decision(decision_id: String, body: String) -> bool:
	var missing: PackedStringArray = PackedStringArray()
	for label: String in TD_LABELS:
		if not body.contains(label):
			missing.append(label)
	print("DECISION ", decision_id.left(74), " missing_fields=", missing)
	return missing.is_empty()
