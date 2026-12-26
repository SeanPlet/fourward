extends SceneTree
## Triage tool of task 02-status-docs-fix3-1 (defect REV-02-SD3-1). The coverage tool of 02-status-docs-fix2-1 strips
## line ranges, so it cannot see a span that does not hold its value. This tool reads section 11 of the consistency
## check, resolves every backticked reference "path:a" or "path:a-b", checks that the span lies inside the file, and
## lists, per row, every token of the Tokens cell that is found in none of the cited spans (and not in a cited whole
## file either). A listed token is not an error by itself (a token can come from the document, not from the source);
## it is the list that is read by hand. Reads files of the repository only; writes only the file named by --out.
## Usage: tools/dev/godot --headless -s res://<this file> -- --check=res://<check> --out=res://<report>

const EV: String = "development/autonomy/evidence/"
const WORDS: PackedStringArray = [
	"one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "both",
	"once", "twice", "half"]

var _args: Dictionary[String, String] = {}
var _cache: Dictionary[String, PackedStringArray] = {}


func _init() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.find("=") > 0:
			_args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var check: String = _args.get("check", "res://" + EV + "02-status-docs/consistency_check.md")
	var lines: PackedStringArray = FileAccess.get_file_as_string(check).replace("\r", "").split("\n")
	var begin: int = -1
	var end: int = -1
	for i: int in lines.size():
		if lines[i].begins_with("<!-- ROWS-BEGIN"):
			begin = i
		elif lines[i].begins_with("<!-- ROWS-END"):
			end = i
	var report: PackedStringArray = PackedStringArray()
	var rows: int = 0
	var span_rows: int = 0
	var spans_total: int = 0
	var bad_spans: int = 0
	var rows_with_missing: int = 0
	var span_re: RegEx = RegEx.create_from_string(":(\\d+)(?:-(\\d+))?$")
	var tick_re: RegEx = RegEx.create_from_string("`([^`]+)`")
	for i: int in range(begin + 1, end):
		var cells: PackedStringArray = lines[i].split(" | ", true, 3)
		if cells.size() < 4:
			continue
		rows += 1
		var key: String = cells[0].trim_prefix("| ")
		var tokens: PackedStringArray = cells[2].split("; ", false)
		var span_text: String = ""
		var whole_text: String = ""
		var n_spans: int = 0
		var last_path: String = ""
		for m: RegExMatch in tick_re.search_all(cells[3]):
			var raw: String = m.get_string(1).strip_edges()
			var sm: RegExMatch = span_re.search(raw)
			var a: int = 0
			var b: int = 0
			var path: String = raw
			if sm != null:
				a = int(sm.get_string(1))
				b = int(sm.get_string(2)) if sm.get_string(2) != "" else a
				path = raw.substr(0, sm.get_start())
			if path == "" and sm != null:
				path = last_path  # a bare ":a-b" continues the file named before it in the same cell
			else:
				path = _resolve(path)
			if path != "":
				last_path = path
			if path == "" or not FileAccess.file_exists("res://" + path):
				continue
			var fl: PackedStringArray = _file_lines(path)
			if sm == null:
				whole_text += "\n".join(fl) + "\n"
				continue
			n_spans += 1
			spans_total += 1
			if a < 1 or b < a or b > fl.size():
				bad_spans += 1
				report.append("BAD_SPAN %s cites %s:%d-%d (file has %d lines)" % [key, path, a, b, fl.size()])
				continue
			span_text += "\n".join(fl.slice(a - 1, b)) + "\n"
		if n_spans == 0 and whole_text == "":
			continue
		span_rows += 1
		var miss: PackedStringArray = PackedStringArray()
		var miss_all: PackedStringArray = PackedStringArray()
		for t: String in tokens:
			var tk: String = t.strip_edges()
			if tk == "" or tk == "-" or WORDS.has(tk.to_lower()):
				continue
			if _has(span_text, tk):
				continue
			miss.append(tk)
			if not _has(whole_text, tk):
				miss_all.append(tk)
		if not miss.is_empty():
			rows_with_missing += 1
			report.append("%s spans=%d not_in_spans=[%s] not_in_spans_or_whole_files=[%s]" % [
				key, n_spans, "; ".join(miss), "; ".join(miss_all)])
	var summary: String = "SPAN_CHECK rows=%d rows_with_spans=%d spans=%d bad_spans=%d rows_with_tokens_not_in_spans=%d" % [
		rows, span_rows, spans_total, bad_spans, rows_with_missing]
	report.append(summary)
	print(summary)
	var out: String = _args.get("out", "")
	if out != "":
		var f: FileAccess = FileAccess.open(out, FileAccess.WRITE)
		f.store_string("\n".join(report) + "\n")
		f.close()
	quit(0)


func _has(hay: String, tok: String) -> bool:
	if hay.find(tok) >= 0:
		return true
	var h2: String = hay.replace(",", "")
	var t2: String = tok.replace(",", "")
	if h2.find(t2) >= 0:
		return true
	if t2.find(".") > 0 and t2.ends_with("0"):  # 0.20 may be written 0.2 in a resource
		var t3: String = t2.rstrip("0")
		if h2.find(t3) >= 0:
			return true
	var ms: RegEx = RegEx.create_from_string("^(\\d+)\\.(\\d{3})$")  # seconds with three decimals may be recorded as run_msec
	var mm: RegExMatch = ms.search(t2)
	if mm != null and h2.find(mm.get_string(1) + mm.get_string(2)) >= 0:
		return true
	return false


func _file_lines(path: String) -> PackedStringArray:
	if not _cache.has(path):
		_cache[path] = FileAccess.get_file_as_string("res://" + path).replace("\r", "").split("\n")
	return _cache[path]


func _resolve(p: String) -> String:
	var s: String = p.strip_edges()
	if s.begins_with("res://"):
		s = s.substr(6)
	for bad: String in [" ", "*", "<", ">", "{", "%", "$", "(", "...", "=", ",", "\"", "'", "[", "|"]:
		if s.find(bad) >= 0:
			return ""
	if s.begins_with("FX/"):
		s = EV + "02-status-docs-fix2-1/" + s.substr(3)
	elif s.begins_with("SD2/"):
		s = EV + "02-status-docs/" + s.substr(4)
	elif s.begins_with("EV/"):
		s = EV + s.substr(3)
	elif s.begins_with("reviews/"):
		s = "development/autonomy/" + s
	if s.find("/") < 0:
		return ""
	return s
