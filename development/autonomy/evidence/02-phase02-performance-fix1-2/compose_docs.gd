extends SceneTree
## Evidence tool of task 02-phase02-performance (session 7), copied for its repairs; this copy of task
## 02-phase02-performance-fix1-2 (the third repair campaign, R22) was written by `make_tools3.gd` of this
## folder from that of 02-phase02-performance-fix1-1 with the edits of `tools3_edits.txt`. Composes the
## entry 3 addendum of docs/PERFORMANCE_REPORT.md and section 9 of docs/PERFORMANCE_BUDGETS.md from a
## template of prose and the tables of `tables3.md`, so that every table row of both stands there exactly
## as `check_runs.gd` wrote it. A template line `{{TABLE <title>}}` is replaced by the table under the
## heading `## <title>` of `tables3.md` (header, separator and rows, unchanged); every other line is
## copied. The part of a document before the first line that begins with its heading stays byte for
## byte (checked by SHA-256 after the write): so entry 3 and everything before it stay as they are. The
## composed part replaces everything from that line to the end of the file, or is appended after one
## empty line when the heading is not there yet. It writes nothing but the two documents.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/compose_docs.gd
## The earlier repair campaigns' `tables.md`, `tables2.md` and templates stay in
## `../02-phase02-performance-fix1-1/`, as they were composed there.

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
const TABLES: String = EV + "/tables3.md"
## [document, heading of the composed part, template].
const JOBS: Array = [
	["res://docs/PERFORMANCE_REPORT.md", "# Entry 3 addendum", EV + "/entry3_addendum_template.md"],
	["res://docs/PERFORMANCE_BUDGETS.md", "## 9.", EV + "/budgets9_template3.md"],
]
const TABLE_OPEN: String = "{{TABLE "
const TABLE_CLOSE: String = "}}"


func _init() -> void:
	var tables: Dictionary = _tables(FileAccess.get_file_as_string(TABLES))
	var failed: int = 0
	for job: Array in JOBS:
		failed += _compose(str(job[0]), str(job[1]), str(job[2]), tables)
	print("COMPOSE_DOCS jobs=%d failed=%d tables_available=%d" % [JOBS.size(), failed, tables.size()])
	quit(1 if failed > 0 else 0)


## The tables of `tables.md` by the title of their `## ` heading: the lines that begin with `|`.
static func _tables(text: String) -> Dictionary:
	var found: Dictionary = {}
	var title: String = ""
	for raw: String in text.split("\n"):
		var line: String = raw.strip_edges(false, true)
		if line.begins_with("## "):
			title = line.substr(3)
			found[title] = PackedStringArray()
		elif title != "" and line.begins_with("|"):
			# A packed array is a value: append to the stored one and store it back.
			var rows: PackedStringArray = found[title]
			rows.append(line)
			found[title] = rows
	return found


func _compose(document: String, heading: String, template: String, tables: Dictionary) -> int:
	if not FileAccess.file_exists(template):
		print("COMPOSE_SKIPPED document=%s reason=\"no template %s\"" % [document, template])
		return 0
	var text: String = FileAccess.get_file_as_string(document)
	var eol: String = "\r\n" if text.contains("\r\n") else "\n"
	var at: int = text.find(eol + heading)
	var keep: String = text.substr(0, at + eol.length()) if at >= 0 else text + eol
	var ended_with_eol: bool = text.ends_with(eol)
	var lines: PackedStringArray = PackedStringArray()
	var used: int = 0
	var problems: PackedStringArray = PackedStringArray()
	for raw: String in FileAccess.get_file_as_string(template).split("\n"):
		var line: String = raw.strip_edges(false, true)
		if line.begins_with(TABLE_OPEN) and line.ends_with(TABLE_CLOSE):
			var title: String = line.substr(TABLE_OPEN.length(),
					line.length() - TABLE_OPEN.length() - TABLE_CLOSE.length())
			if not tables.has(title) or (tables[title] as PackedStringArray).is_empty():
				problems.append("no table \"%s\"" % title)
				continue
			lines.append_array(tables[title])
			used += 1
		else:
			lines.append(line)
	while not lines.is_empty() and lines[lines.size() - 1] == "":
		lines.remove_at(lines.size() - 1)
	if lines.is_empty() or not lines[0].begins_with(heading):
		problems.append("the template does not begin with %s" % heading)
	if not problems.is_empty():
		print("COMPOSE_FAILED document=%s problems=%s" % [document, "; ".join(problems)])
		return 1
	var composed: String = keep + eol.join(lines) + eol
	var file: FileAccess = FileAccess.open(document, FileAccess.WRITE)
	if file == null:
		print("COMPOSE_FAILED document=%s problems=cannot write" % document)
		return 1
	file.store_string(composed)
	file.close()
	var back: String = FileAccess.get_file_as_string(document)
	var kept_part: String = text.substr(0, at + eol.length()) if at >= 0 else text
	var kept_equal: bool = (back.begins_with(kept_part)
			and back.substr(0, kept_part.length()).sha256_text() == kept_part.sha256_text())
	print(("COMPOSED document=%s heading_found_before=%s kept_chars=%d kept_sha256=%s kept_equal=%s"
			+ " original_ended_with_newline=%s composed_lines=%d tables_inserted=%d readback_equal=%s")
			% [document, str(at >= 0), kept_part.length(), kept_part.sha256_text().left(16),
			str(kept_equal), str(ended_with_eol), lines.size(), used, str(back == composed)])
	return 0 if kept_equal and back == composed else 1
