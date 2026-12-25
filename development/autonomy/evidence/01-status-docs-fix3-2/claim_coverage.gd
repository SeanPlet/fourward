extends SceneTree
## Claim-coverage tool of task 01-status-docs-fix3-2 (lineage 01-status-docs, defect
## consistency-check-incomplete-and-indirect). It reads the four documents of the status-docs task,
## computes the population of their lines that the check must cover, and compares it with
## section 9 ("Coverage index") of consistency_check.md. It renders nothing, reads files of the
## repository only and writes only the file named by --out.
##
## Population (fixed by rule): README.md and docs/GAME_DESIGN.md, every line; docs/DEVELOPMENT_STATUS.md
## from line 1 to the line before "## Phase 00 task log" plus every line that the diff adds after it;
## docs/KNOWN_ISSUES.md, every line that the diff adds. The diff is made by
##   git diff 71e8c7a -U0 --output=<diff file> -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md
## A unit is a non-blank line that is not a table separator line.
##
## Modes (arguments after --):
##   --mode=skeleton --diff=res://<diff> [--sources=res://<keyed sources>] [--check=res://<check>] --out=res://<file>
##       Writes the rows "| DOC:line | H | Tokens | Source |". A source comes from the sources file
##       (lines "DOC:a-b | text"), else from a row of the check whose H still matches, else TODO
##       (headings and table headers: "no claim: ..."). If --out holds the markers
##       <!-- ROWS-BEGIN --> and <!-- ROWS-END --> only the text between them is replaced.
##   --mode=verify --diff=res://<diff> [--check=res://<check>] [--out=res://<report>]
##       Prints COVERAGE units= rows= ... and each gap; prints COVERAGE_OK and exits 0 only when every
##       gap is 0, else exits 1.
##   --mode=control --check=res://<check> --out=res://<copy>
##       Writes a copy of the check without one row of section 9 (negative control: verify must fail).
## Default check: res://development/autonomy/evidence/01-status-docs/consistency_check.md

const DOCS: Array[String] = ["RM", "GD", "ST", "KI"]
const DOC_PATHS: Dictionary[String, String] = {
	"RM": "README.md",
	"GD": "docs/GAME_DESIGN.md",
	"ST": "docs/DEVELOPMENT_STATUS.md",
	"KI": "docs/KNOWN_ISSUES.md",
}
const DEFAULT_CHECK: String = "res://development/autonomy/evidence/01-status-docs/consistency_check.md"
const ST_HEAD_END: String = "## Phase 00 task log"
const SEC9: String = "## 9. Coverage index"
const BEGIN: String = "<!-- ROWS-BEGIN -->"
const END: String = "<!-- ROWS-END -->"
const EV: String = "development/autonomy/evidence/"
const AUTONOMY_FILES: PackedStringArray = [
	"tasks.json", "QUALITY_ISSUES.json", "BLOCKERS.md", "DECISIONS.md", "HANDOVER.md", "RUN_LOG.jsonl"]
const ROOT_FILES: PackedStringArray = [
	"project.godot", "export_presets.cfg", "README.md", "CLAUDE.md", ".gitignore", ".gitattributes",
	"icon.svg", ".editorconfig"]
const NUMBER_WORDS: String = (
	"(?i)\\b(?:one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|thirteen|fourteen"
	+ "|fifteen|sixteen|seventeen|eighteen|nineteen|twenty|both|once|twice|half)\\b")

var _args: Dictionary[String, String] = {}
var _lines: Dictionary[String, PackedStringArray] = {}
var _units: Dictionary[String, PackedInt32Array] = {}
var _diff_stale: int = 0
var _re_cache: Dictionary[String, RegEx] = {}


func _init() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.find("=") > 0:
			var k: String = a.substr(2, a.find("=") - 2)
			_args[k] = a.substr(a.find("=") + 1)
	var mode: String = _args.get("mode", "")
	var code: int = 2
	if mode == "skeleton":
		code = _run_skeleton()
	elif mode == "verify":
		code = _run_verify()
	elif mode == "control":
		code = _run_control()
	else:
		printerr("COVERAGE_USAGE --mode=<skeleton|verify|control> ...")
	quit(code)


# ---------------------------------------------------------------- helpers

func _re(pattern: String) -> RegEx:
	if _re_cache.has(pattern):
		return _re_cache[pattern]
	var r: RegEx = RegEx.new()
	if r.compile(pattern) != OK:
		printerr("COVERAGE_BAD_REGEX " + pattern)
	_re_cache[pattern] = r
	return r


func _read_lines(res_path: String) -> PackedStringArray:
	var text: String = FileAccess.get_file_as_string(res_path)
	return text.replace("\r", "").split("\n")


func _is_separator(line: String) -> bool:
	return _re("^\\s*\\|[\\s:\\-|]+\\|\\s*$").search(line) != null


func _doc_for_path(path: String) -> String:
	for d: String in DOCS:
		if DOC_PATHS[d] == path:
			return d
	return ""


func _check_path() -> String:
	return _args.get("check", DEFAULT_CHECK)


func _h(text: String) -> String:
	return text.md5_text().substr(0, 8)


# ---------------------------------------------------------------- population

func _parse_diff(path: String) -> Dictionary:
	var added: Dictionary = {}
	var doc: String = ""
	var plus_left: int = 0
	var next_n: int = 0
	for raw: String in _read_lines(path):
		if raw.begins_with("@@"):
			var m: RegExMatch = _re("^@@ -\\d+(?:,\\d+)? \\+(\\d+)(?:,(\\d+))? @@").search(raw)
			if m != null:
				next_n = int(m.get_string(1))
				plus_left = 1 if m.get_string(2) == "" else int(m.get_string(2))
			continue
		if plus_left > 0 and raw.begins_with("+"):
			if doc != "":
				if not added.has(doc):
					added[doc] = {}
				var per: Dictionary = added[doc]
				per[next_n] = raw.substr(1)
			next_n += 1
			plus_left -= 1
			continue
		if plus_left <= 0:
			if raw.begins_with("diff --git"):
				doc = ""
			elif raw.begins_with("+++ b/"):
				doc = _doc_for_path(raw.substr(6))
	return added


func _build_units() -> void:
	var added: Dictionary = _parse_diff(_args.get("diff", ""))
	for doc: String in DOCS:
		var lines: PackedStringArray = _read_lines("res://" + DOC_PATHS[doc])
		_lines[doc] = lines
		var chosen: Dictionary = {}
		var per: Dictionary = added.get(doc, {})
		if doc == "RM" or doc == "GD":
			for i: int in range(1, lines.size() + 1):
				chosen[i] = true
		elif doc == "ST":
			var head_end: int = lines.size() + 1
			for i: int in range(1, lines.size() + 1):
				if lines[i - 1].begins_with(ST_HEAD_END):
					head_end = i
					break
			for i: int in range(1, head_end):
				chosen[i] = true
			for n: int in per.keys():
				chosen[n] = true
		else:
			for n: int in per.keys():
				chosen[n] = true
		for n: int in per.keys():
			if n > lines.size() or lines[n - 1] != str(per[n]):
				_diff_stale += 1
				print("DIFF_STALE %s:%d" % [doc, n])
		var arr: PackedInt32Array = PackedInt32Array()
		var keys: Array = chosen.keys()
		keys.sort()
		for n: int in keys:
			if n < 1 or n > lines.size():
				continue
			var line: String = lines[n - 1]
			if line.strip_edges() == "" or _is_separator(line):
				continue
			arr.append(n)
		_units[doc] = arr


func _unit_line(doc: String, n: int) -> String:
	return _lines[doc][n - 1]


func _range_units(doc: String, a: int, b: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for n: int in _units[doc]:
		if n >= a and n <= b:
			out.append(n)
	return out


func _range_hash(doc: String, us: PackedInt32Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for n: int in us:
		parts.append(_unit_line(doc, n))
	return _h("\n".join(parts))


# ---------------------------------------------------------------- tokens

func _strip_paths(text: String) -> String:
	var s: String = text
	var rx: RegEx = _re("(?<![A-Za-z0-9_\\-.])[A-Za-z0-9_][A-Za-z0-9_.\\-]*(?:/[A-Za-z0-9_.\\-<>*{}%$]+)+/?")
	var ms: Array[RegExMatch] = rx.search_all(s)
	for i: int in range(ms.size() - 1, -1, -1):
		var t: String = ms[i].get_string()
		if _re("^[\\d.]+(?:/[\\d.]+)+/?$").search(t) != null:
			continue
		s = s.substr(0, ms[i].get_start()) + " " + s.substr(ms[i].get_end())
	return s


func _tokens(line: String) -> PackedStringArray:
	var s: String = line
	s = _re("\\]\\([^)]*\\)").sub(s, "] ", true)
	s = _strip_paths(s)
	s = _re("\\b(?:REV-)?\\d\\d-[A-Za-z][A-Za-z0-9\\-]*").sub(s, " ", true)
	s = _re("\\b(?:PLAN|GATE)-\\d\\d\\b").sub(s, " ", true)
	s = _re("\\b[A-Z][A-Z0-9]{0,4}-[A-Z]?\\d+(?:-\\d+)?\\b").sub(s, " ", true)
	s = _re("\\b[A-Z]{1,3}\\d+\\b").sub(s, " ", true)
	var out: PackedStringArray = PackedStringArray()
	var passes: Array[Array] = [
		["(?<![A-Za-z0-9_])(?=[0-9a-f]*\\d)(?=[0-9a-f]*[a-f])[0-9a-f]{7,40}(?![A-Za-z0-9_])", "0"],
		["\\d{4}-\\d{2}-\\d{2}", "0"],
		["\\d+x\\d+", "0"],
		["(?<![A-Za-z0-9_])\\d+(?:,\\d{3})*(?:\\.\\d+)?", "0"],
		[NUMBER_WORDS, "1"],
	]
	for p: Array in passes:
		var rx: RegEx = _re(str(p[0]))
		var lower: bool = str(p[1]) == "1"
		for m: RegExMatch in rx.search_all(s):
			var t: String = m.get_string()
			if lower:
				t = t.to_lower()
			if not out.has(t):
				out.append(t)
		s = rx.sub(s, " ", true)
	return out


func _range_tokens(doc: String, us: PackedInt32Array) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for n: int in us:
		for t: String in _tokens(_unit_line(doc, n)):
			if not out.has(t):
				out.append(t)
	return out


# ---------------------------------------------------------------- section 9 rows

func _parse_key(key: String) -> Dictionary:
	var m: RegExMatch = _re("^(RM|GD|ST|KI):(\\d+)(?:-(\\d+))?$").search(key)
	if m == null:
		return {}
	var a: int = int(m.get_string(2))
	var b: int = a if m.get_string(3) == "" else int(m.get_string(3))
	return {"doc": m.get_string(1), "a": a, "b": b}


func _section_lines(text_lines: PackedStringArray) -> Dictionary:
	var start: int = -1
	for i: int in text_lines.size():
		if text_lines[i].begins_with(SEC9):
			start = i
			break
	return {"start": start}


func _parse_rows(text_lines: PackedStringArray) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var start: int = int(_section_lines(text_lines)["start"])
	if start < 0:
		return rows
	for i: int in range(start + 1, text_lines.size()):
		var line: String = text_lines[i]
		if not line.begins_with("|"):
			continue
		var cells: PackedStringArray = line.split("|")
		if cells.size() < 6:
			continue
		var key: String = cells[1].strip_edges()
		var pk: Dictionary = _parse_key(key)
		if pk.is_empty():
			continue
		var tok_cell: String = cells[3].strip_edges()
		var toks: PackedStringArray = PackedStringArray()
		if tok_cell != "-" and tok_cell != "":
			for t: String in tok_cell.split("; "):
				toks.append(t.strip_edges())
		rows.append({
			"key": key, "doc": pk["doc"], "a": pk["a"], "b": pk["b"],
			"h": cells[2].strip_edges(), "tokens": toks,
			"source": cells[4].strip_edges(), "line": i + 1})
	return rows


func _row_text(key: String, h: String, toks: PackedStringArray, source: String) -> String:
	var tcell: String = "-" if toks.is_empty() else "; ".join(toks)
	return "| %s | %s | %s | %s |" % [key, h, tcell, source]


# ---------------------------------------------------------------- skeleton

func _read_sources(path: String) -> Dictionary:
	var out: Dictionary = {}
	if path == "":
		return out
	## --sources may name several files, separated by commas.
	for one_path: String in path.split(","):
		for raw: String in _read_lines(one_path.strip_edges()):
			var line: String = raw.strip_edges()
			if line == "" or line.begins_with("#"):
				continue
			var cut: int = line.find(" | ")
			if cut < 0:
				printerr("SOURCES_BAD_LINE " + line.substr(0, 60))
				continue
			var key: String = line.substr(0, cut).strip_edges()
			var src: String = line.substr(cut + 3).strip_edges()
			if src.find("|") >= 0:
				printerr("SOURCES_PIPE_IN_SOURCE " + key)
				src = src.replace("|", "/")
			out[key] = src
	return out


func _run_skeleton() -> int:
	_build_units()
	var sources: Dictionary = _read_sources(_args.get("sources", ""))
	var existing: Array[Dictionary] = []
	var check_path: String = _check_path()
	if FileAccess.file_exists(check_path):
		existing = _parse_rows(_read_lines(check_path))
	var rows: Array[Dictionary] = []
	var covered: Dictionary = {}
	var bad_keys: int = 0
	for key: String in sources.keys():
		var pk: Dictionary = _parse_key(key)
		if pk.is_empty():
			bad_keys += 1
			printerr("SOURCES_BAD_KEY " + key)
			continue
		var us: PackedInt32Array = _range_units(str(pk["doc"]), int(pk["a"]), int(pk["b"]))
		if us.is_empty():
			bad_keys += 1
			printerr("SOURCES_KEY_WITHOUT_UNIT " + key)
			continue
		var clash: bool = false
		for n: int in us:
			if covered.has("%s:%d" % [pk["doc"], n]):
				clash = true
		if clash:
			bad_keys += 1
			printerr("SOURCES_KEY_OVERLAP " + key)
			continue
		for n: int in us:
			covered["%s:%d" % [pk["doc"], n]] = true
		rows.append({"doc": pk["doc"], "a": us[0], "us": us, "source": sources[key]})
	for ex: Dictionary in existing:
		var us: PackedInt32Array = _range_units(str(ex["doc"]), int(ex["a"]), int(ex["b"]))
		if us.is_empty() or str(ex["source"]).find("TODO") >= 0:
			continue
		var free: bool = true
		for n: int in us:
			if covered.has("%s:%d" % [ex["doc"], n]):
				free = false
		if not free or _range_hash(str(ex["doc"]), us) != str(ex["h"]):
			continue
		for n: int in us:
			covered["%s:%d" % [ex["doc"], n]] = true
		rows.append({"doc": ex["doc"], "a": us[0], "us": us, "source": ex["source"]})
	var todo: int = 0
	for doc: String in DOCS:
		var lines: PackedStringArray = _lines[doc]
		for n: int in _units[doc]:
			if covered.has("%s:%d" % [doc, n]):
				continue
			var line: String = lines[n - 1]
			var src: String = "TODO"
			if line.begins_with("#"):
				src = "no claim: heading"
			elif n < lines.size() and _is_separator(lines[n]):
				src = "no claim: table header"
			else:
				todo += 1
			var one: PackedInt32Array = PackedInt32Array([n])
			rows.append({"doc": doc, "a": n, "us": one, "source": src})
	rows.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		var dx: int = DOCS.find(str(x["doc"]))
		var dy: int = DOCS.find(str(y["doc"]))
		if dx != dy:
			return dx < dy
		return int(x["a"]) < int(y["a"]))
	var out_lines: PackedStringArray = PackedStringArray()
	for r: Dictionary in rows:
		var us: PackedInt32Array = r["us"]
		var key: String = "%s:%d" % [r["doc"], us[0]]
		if us.size() > 1:
			key = "%s:%d-%d" % [r["doc"], us[0], us[us.size() - 1]]
		out_lines.append(_row_text(key, _range_hash(str(r["doc"]), us),
			_range_tokens(str(r["doc"]), us), str(r["source"])))
	_write_rows(_args.get("out", ""), out_lines)
	var unit_total: int = 0
	for doc: String in DOCS:
		unit_total += _units[doc].size()
	print("SKELETON units=%d rows=%d todo=%d bad_keys=%d diff_stale=%d" % [
		unit_total, rows.size(), todo, bad_keys, _diff_stale])
	return 0 if bad_keys == 0 else 1


func _write_rows(out_path: String, out_lines: PackedStringArray) -> void:
	if out_path == "":
		return
	var body: String = "\n".join(out_lines) + "\n"
	var old: String = ""
	if FileAccess.file_exists(out_path):
		old = FileAccess.get_file_as_string(out_path).replace("\r", "")
	var content: String = body
	var b: int = old.find(BEGIN)
	var e: int = old.find(END)
	if b >= 0 and e > b:
		content = old.substr(0, b + BEGIN.length()) + "\n" + body + old.substr(e)
	var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		printerr("COVERAGE_CANNOT_WRITE " + out_path)
		return
	f.store_string(content)
	f.close()


# ---------------------------------------------------------------- path and source checks

func _resolve_ref(span: String) -> String:
	var s: String = span.strip_edges()
	if s.begins_with("res://"):
		s = s.substr(6)
	for bad: String in [" ", "*", "<", ">", "{", "%", "$", "(", "...", "=", ",", "\"", "'", "[", "|"]:
		if s.find(bad) >= 0:
			return ""
	s = _re(":\\d+(?:-\\d+)?$").sub(s, "")
	if s.begins_with("SD/"):
		s = EV + "01-status-docs/" + s.substr(3)
	elif s.begins_with("EV/"):
		s = EV + s.substr(3)
	elif s.begins_with("reviews/"):
		s = "development/autonomy/" + s
	elif AUTONOMY_FILES.has(s):
		s = "development/autonomy/" + s
	elif s.begins_with(".godot/"):
		return ""
	if s.find("/") < 0 and not ROOT_FILES.has(s):
		return ""
	return s


func _ref_exists(p: String) -> bool:
	if FileAccess.file_exists("res://" + p):
		return true
	var trimmed: String = p.trim_suffix("/")
	return DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://" + trimmed))


func _refs_of(cell: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for m: RegExMatch in _re("`([^`]+)`").search_all(cell):
		var r: String = _resolve_ref(m.get_string(1))
		if r != "":
			out.append(r)
	return out


func _is_direct(cell: String) -> bool:
	if _re("\\bCMD \\d").search(cell) != null or _re("\\bSD section \\d").search(cell) != null:
		return true
	for m: RegExMatch in _re("`([^`]+)`").search_all(cell):
		var span: String = m.get_string(1).strip_edges()
		if span.begins_with("git "):
			return true
		var r: String = _resolve_ref(span)
		if r == "":
			continue
		if r.begins_with("docs/") or r == "README.md" or r.ends_with("consistency_check.md"):
			continue
		return true
	return false


func _source_gap(source: String) -> String:
	## "" when fine, else "bad_ref" or "indirect" (bad_ref is tested by the caller first).
	if source.begins_with("no claim"):
		return ""
	if source.find("(about the document)") >= 0:
		return ""
	return "" if _is_direct(source) else "indirect"


# ---------------------------------------------------------------- verify

func _run_verify() -> int:
	_build_units()
	var check_path: String = _check_path()
	var text_lines: PackedStringArray = _read_lines(check_path)
	var rows: Array[Dictionary] = _parse_rows(text_lines)
	var report: PackedStringArray = PackedStringArray()
	var covered: Dictionary = {}
	var stale: int = 0
	var token_gaps: int = 0
	var todo: int = 0
	var bad_ref: int = 0
	var indirect: int = 0
	var no_claim: int = 0
	var dup: int = 0
	for r: Dictionary in rows:
		var doc: String = str(r["doc"])
		var us: PackedInt32Array = _range_units(doc, int(r["a"]), int(r["b"]))
		var key: String = str(r["key"])
		if us.is_empty():
			stale += 1
			report.append("STALE %s (no unit in range)" % key)
			continue
		for n: int in us:
			var uk: String = "%s:%d" % [doc, n]
			if covered.has(uk):
				dup += 1
				report.append("DUP %s" % uk)
			covered[uk] = true
		if _range_hash(doc, us) != str(r["h"]):
			stale += 1
			report.append("STALE %s (hash differs)" % key)
		var want: PackedStringArray = _range_tokens(doc, us)
		var have: PackedStringArray = r["tokens"]
		var missing_tokens: PackedStringArray = PackedStringArray()
		for t: String in want:
			if not have.has(t):
				missing_tokens.append(t)
		if not missing_tokens.is_empty():
			token_gaps += 1
			report.append("TOKEN_GAP %s: %s" % [key, "; ".join(missing_tokens)])
		var source: String = str(r["source"])
		if source.find("TODO") >= 0 or source == "":
			todo += 1
			report.append("TODO %s" % key)
			continue
		if source.begins_with("no claim"):
			no_claim += 1
			if not want.is_empty():
				report.append("NO_CLAIM_WITH_TOKENS %s [%s] %s" % [key, "; ".join(want), source])
			continue
		var refs: PackedStringArray = _refs_of(source)
		var bad: PackedStringArray = PackedStringArray()
		for p: String in refs:
			if not _ref_exists(p):
				bad.append(p)
		if not bad.is_empty():
			bad_ref += 1
			report.append("BAD_REF %s: %s" % [key, "; ".join(bad)])
		if _source_gap(source) == "indirect":
			indirect += 1
			report.append("INDIRECT %s" % key)
	var missing: int = 0
	for doc: String in DOCS:
		for n: int in _units[doc]:
			if not covered.has("%s:%d" % [doc, n]):
				missing += 1
				report.append("MISSING %s:%d" % [doc, n])
	# Sections 1 to 5 of the check: references must exist and sources must be direct.
	var section: int = 0
	var s_rows: int = 0
	for i: int in text_lines.size():
		var line: String = text_lines[i]
		var hm: RegExMatch = _re("^## (\\d)\\.").search(line)
		if hm != null:
			section = int(hm.get_string(1))
			if line.begins_with(SEC9):
				break
			continue
		if section < 1 or section > 5 or not line.begins_with("|") or _is_separator(line):
			continue
		if i + 1 < text_lines.size() and _is_separator(text_lines[i + 1]):
			continue
		var cells: PackedStringArray = line.split("|")
		if cells.size() < 4:
			continue
		s_rows += 1
		var src_cell: String = cells[cells.size() - 2]
		if section == 4:
			src_cell = cells[2]
		var tag: String = "S%d:line %d" % [section, i + 1]
		var sbad: PackedStringArray = PackedStringArray()
		for p: String in _refs_of(line):
			if not _ref_exists(p):
				sbad.append(p)
		if not sbad.is_empty():
			bad_ref += 1
			report.append("BAD_REF %s: %s" % [tag, "; ".join(sbad)])
		if _source_gap(src_cell) == "indirect":
			indirect += 1
			report.append("INDIRECT %s" % tag)
	var unit_total: int = 0
	var per_doc: PackedStringArray = PackedStringArray()
	for doc: String in DOCS:
		unit_total += _units[doc].size()
		per_doc.append("%s=%d" % [doc, _units[doc].size()])
	for l: String in report:
		print(l)
	print("UNITS_PER_DOC " + " ".join(per_doc) + " section_1_to_5_rows=%d" % s_rows)
	var gaps: int = _diff_stale + missing + stale + token_gaps + todo + bad_ref + indirect + dup
	var summary: String = (
		"COVERAGE units=%d rows=%d diff_stale=%d missing=%d stale=%d token_gaps=%d todo=%d "
		+ "bad_ref=%d indirect=%d no_claim=%d dup=%d") % [
		unit_total, rows.size(), _diff_stale, missing, stale, token_gaps, todo, bad_ref, indirect,
		no_claim, dup]
	print(summary)
	if gaps == 0:
		print("COVERAGE_OK")
	var out_path: String = _args.get("out", "")
	if out_path != "":
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		if f != null:
			report.append("UNITS_PER_DOC " + " ".join(per_doc))
			report.append(summary)
			report.append("COVERAGE_OK" if gaps == 0 else "COVERAGE_FAILED")
			f.store_string("\n".join(report) + "\n")
			f.close()
	return 0 if gaps == 0 else 1


# ---------------------------------------------------------------- negative control

func _run_control() -> int:
	var text_lines: PackedStringArray = _read_lines(_check_path())
	var rows: Array[Dictionary] = _parse_rows(text_lines)
	if rows.size() < 6:
		printerr("CONTROL_TOO_FEW_ROWS")
		return 1
	var drop: int = int(rows[5]["line"]) - 1
	var kept: PackedStringArray = PackedStringArray()
	for i: int in text_lines.size():
		if i != drop:
			kept.append(text_lines[i])
	var f: FileAccess = FileAccess.open(_args.get("out", ""), FileAccess.WRITE)
	if f == null:
		printerr("CONTROL_CANNOT_WRITE")
		return 1
	f.store_string("\n".join(kept))
	f.close()
	print("CONTROL_WROTE dropped=%s" % str(rows[5]["key"]))
	return 0
