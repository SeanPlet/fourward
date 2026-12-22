extends SceneTree
## Evidence probe of task 00-technical-plan-fix1-1 (repair of review issue ISS-1). Not game code.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd
##
## It reads res://docs/ARCHITECTURE.md and compares the phase cells of its tables:
##   1. every row of sections 2.2 and 2.3 (a two-system row of 2.2 by each of its systems) with the one row of
##      section 5 whose column "Systems" names it: the list in brackets for that system or, without brackets,
##      the list of the module;
##   2. the list of each module of section 5 with the union of the lists of its systems, and with the phase
##      numbers that begin the entries of its column "What each phase adds";
##   3. the first phase of each folder of sections 1.2 and 1.3 with the first phase of the modules whose column
##      "Folder" lists it. A folder that no "Folder" cell lists is compared through CONTENT_FOLDERS.
## Three controls put one reviewed (wrong) cell back in memory; each must be found.
## Limits: it compares what the tables say with each other. It does not prove that a phase is the right one;
## that was read against 05 of the pack. CONTENT_FOLDERS is a choice of the author of this probe, because the
## document has no column that maps these folders to a module.
## It writes no file, reads nothing outside res:// and prints no path outside res://.
## Exit code 0 with PHASE_TABLES_PROBE_OK when nothing differs and every control is found; otherwise 1.

const DOCUMENT: String = "res://docs/ARCHITECTURE.md"
## Words of a phase cell that are compared besides the two-digit phase numbers.
const MARKERS: Array[String] = ["onward", "every phase", "boundary only"]
## Folders (and one file) of section 1.3 that no "Folder" cell of section 5 lists.
## Value: the module of section 5 that builds the content, and a word that names the content in the module's
## column "What each phase adds" ("" when that text has no entry per phase or no such word).
const CONTENT_FOLDERS: Dictionary = {
	"scenes/race": ["Application shell and driver", "race"],
	"scenes/obstacles": ["Movement and collision", "obstacle"],
	"scenes/pickups": ["Race", "pickups"],
	"scenes/menus": ["Interface", "menu"],
	"scenes/lobby": ["Interface", "lobby"],
	"scenes/results": ["Interface", "results"],
	"resources/movement": ["Movement and collision", ""],
	"resources/match_settings": ["Match", ""],
	"resources/characters": ["Racer visual", "athletes"],
	"resources/obstacles": ["Movement and collision", "obstacle"],
	"tests/run_all.gd": ["Test harness", ""],
	"tests/project": ["Test harness", ""],
	"tests/benchmark": ["Benchmark harness", ""],
}

## The three cells that the controls put back to their reviewed state (snapshot dfe532c).
const CAMERA_NOW: String = "collision avoidance through Jolt queries | TD-004 | 01, 03, 09 |"
const CAMERA_REVIEWED: String = "collision avoidance through Jolt queries | TD-004 | 01 |"
const INTERFACE_NOW: String = ("| 01, 02, 05, 06, 09, 10 | 01: theme skeleton and HUD shell. 02: FLOW panel. "
		+ "05: first working menu, lobby and results screens on the skeleton. 06:")
const INTERFACE_REVIEWED: String = ("| 01, 02, 06, 09, 10 | 01: theme skeleton and HUD shell. 02: FLOW panel. "
		+ "06:")
const PICKUPS_NOW: String = "The pickup rules are part of the simulation (section 5, Race) | 04 |"
const PICKUPS_REVIEWED: String = "The pickup rules are part of the simulation (section 5, Race) | 01 |"


class ModuleRow:
	var name: String = ""
	var systems: PackedStringArray = PackedStringArray()
	var folders: PackedStringArray = PackedStringArray()
	## The phases of the module: the phase cell without its brackets.
	var module_list: String = ""
	## System name -> its own list. Empty when the phase cell has no brackets.
	var bracket: Dictionary = {}
	var text: String = ""


class SystemCell:
	var section: String = ""
	var name: String = ""
	var cell: String = ""


var _number_pattern: RegEx = RegEx.create_from_string("\\b[0-9]{2}\\b")
var _entry_pattern: RegEx = RegEx.create_from_string("(?:^|\\. )([0-9]{2}): ")
var _token_pattern: RegEx = RegEx.create_from_string("`([^`]+)`")
var _letter_pattern: RegEx = RegEx.create_from_string("[A-Za-z]")
var _verbose: bool = true
var _failures: int = 0


func _initialize() -> void:
	var version: Dictionary = Engine.get_version_info()
	print("PHASE_TABLES_PROBE engine=", version["string"], " document=", DOCUMENT)
	var text: String = FileAccess.get_file_as_string(DOCUMENT)
	var failures: int = _check(text, true)
	var controls_missed: int = 0
	controls_missed += _control("camera_cell_of_2_3_back_to_01", text, CAMERA_NOW, CAMERA_REVIEWED)
	controls_missed += _control("interface_row_of_5_without_05", text, INTERFACE_NOW, INTERFACE_REVIEWED)
	controls_missed += _control("pickups_folder_of_1_3_back_to_01", text, PICKUPS_NOW, PICKUPS_REVIEWED)
	if failures == 0 and controls_missed == 0:
		print("PHASE_TABLES_PROBE_OK failures=0 controls_found=3")
		quit(0)
	else:
		print("PHASE_TABLES_PROBE_FAILED failures=", failures, " controls_missed=", controls_missed)
		quit(1)


func _say(line: String) -> void:
	if _verbose:
		print(line)


func _fail(line: String) -> void:
	_failures += 1
	if _verbose:
		print("MISMATCH ", line)


## Runs the whole comparison on a changed copy of the text, without output. Returns 0 when the change was found.
func _control(label: String, text: String, current: String, reviewed: String) -> int:
	var changed_text: String = text.replace(current, reviewed)
	var text_changed: bool = changed_text != text
	var failures: int = _check(changed_text, false)
	var found: bool = text_changed and failures > 0
	print("CONTROL ", label, " text_changed=", text_changed, " mismatches=", failures, " found=", found)
	return 0 if found else 1


## The lines between the heading that begins with `heading` and the next heading of level 2 or 3.
func _section(lines: PackedStringArray, heading: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for line: String in lines:
		if inside and (line.begins_with("## ") or line.begins_with("### ")):
			break
		if inside:
			result.append(line)
		elif line.begins_with(heading):
			inside = true
	return result


## The cells of every table row of a section, without the header row and the separator row.
func _rows(section_lines: PackedStringArray) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	var header_seen: bool = false
	for line: String in section_lines:
		if not line.begins_with("|") or line.begins_with("|---"):
			continue
		if not header_seen:
			header_seen = true
			continue
		var parts: PackedStringArray = line.split("|")
		var cells: PackedStringArray = PackedStringArray()
		for index: int in range(1, parts.size() - 1):
			cells.append(parts[index].strip_edges())
		rows.append(cells)
	return rows


## The two-digit numbers of a phase cell, each once, sorted.
func _numbers(text: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for hit: RegExMatch in _number_pattern.search_all(text):
		var number: String = hit.get_string(0)
		if not found.has(number):
			found.append(number)
	found.sort()
	return found


## What is compared of a phase cell: its numbers and its marker words; for a cell without both, its text.
func _normal(text: String) -> String:
	var result: String = ",".join(_numbers(text))
	for marker: String in MARKERS:
		if text.contains(marker):
			result += "+" + marker
	if result == "":
		result = "(" + text.strip_edges() + ")"
	return result


## "A: 01, 10; B: 01, 03" -> {"A": "01, 10", "B": "01, 03"}
func _split_named(cell: String) -> Dictionary:
	var result: Dictionary = {}
	for part: String in cell.split(";"):
		var colon: int = part.find(":")
		if colon >= 0:
			result[part.substr(0, colon).strip_edges()] = part.substr(colon + 1).strip_edges()
	return result


## "01: a. 03: b" -> {"01": "a", "03": "b"}. Empty when the text has no entry that begins with a phase number.
func _text_entries(text: String) -> Dictionary:
	var result: Dictionary = {}
	var hits: Array[RegExMatch] = _entry_pattern.search_all(text)
	for index: int in hits.size():
		var from: int = hits[index].get_end(0)
		var to: int = text.length()
		if index + 1 < hits.size():
			to = hits[index + 1].get_start(0)
		result[hits[index].get_string(1)] = text.substr(from, to - from)
	return result


func _read_module(cells: PackedStringArray) -> ModuleRow:
	var row: ModuleRow = ModuleRow.new()
	row.name = cells[0]
	if _letter_pattern.search(cells[1]) != null:
		for system: String in cells[1].split(","):
			row.systems.append(system.strip_edges())
	for hit: RegExMatch in _token_pattern.search_all(cells[2]):
		row.folders.append(hit.get_string(1))
	row.module_list = cells[3]
	var open_at: int = cells[3].find("(")
	var close_at: int = cells[3].rfind(")")
	if open_at >= 0 and close_at > open_at:
		row.module_list = cells[3].substr(0, open_at).strip_edges()
		row.bracket = _split_named(cells[3].substr(open_at + 1, close_at - open_at - 1))
	row.text = cells[4]
	return row


func _read_systems(lines: PackedStringArray, heading: String, section: String) -> Array[SystemCell]:
	var result: Array[SystemCell] = []
	for cells: PackedStringArray in _rows(_section(lines, heading)):
		if cells.size() != 5:
			_fail("section " + section + ": row \"" + cells[0] + "\" has " + str(cells.size()) + " cells")
			continue
		var phase_cell: String = cells[4]
		if not phase_cell.contains(":"):
			var single: SystemCell = SystemCell.new()
			single.section = section
			single.name = cells[0]
			single.cell = phase_cell
			result.append(single)
			continue
		var row_parts: PackedStringArray = PackedStringArray()
		for part: String in cells[0].split("/"):
			row_parts.append(part.strip_edges())
		var named: Dictionary = _split_named(phase_cell)
		if named.size() != row_parts.size():
			_fail("section " + section + ": row \"" + cells[0] + "\" names " + str(row_parts.size())
					+ " systems, its phase cell " + str(named.size()))
		for system_name: String in named:
			if not row_parts.has(system_name):
				_fail("section " + section + ": row \"" + cells[0] + "\" does not name \"" + system_name + "\"")
			var entry: SystemCell = SystemCell.new()
			entry.section = section
			entry.name = system_name
			entry.cell = named[system_name]
			result.append(entry)
	return result


func _find_module(modules: Array[ModuleRow], module_name: String) -> ModuleRow:
	for module: ModuleRow in modules:
		if module.name == module_name:
			return module
	return null


func _check(text: String, verbose: bool) -> int:
	_verbose = verbose
	_failures = 0
	var lines: PackedStringArray = text.replace("\r", "").split("\n")

	var modules: Array[ModuleRow] = []
	for cells: PackedStringArray in _rows(_section(lines, "## 5. ")):
		if cells.size() != 6:
			_fail("section 5: row \"" + cells[0] + "\" has " + str(cells.size()) + " cells")
			continue
		modules.append(_read_module(cells))

	var systems_2_2: Array[SystemCell] = _read_systems(lines, "### 2.2 ", "2.2")
	var systems_2_3: Array[SystemCell] = _read_systems(lines, "### 2.3 ", "2.3")
	var systems: Array[SystemCell] = []
	systems.append_array(systems_2_2)
	systems.append_array(systems_2_3)

	# 1. Sections 2.2 and 2.3 against section 5.
	var seen: Dictionary = {}
	var systems_equal: int = 0
	for entry: SystemCell in systems:
		if seen.has(entry.name):
			_fail("\"" + entry.name + "\" is a row of sections 2.2 and 2.3 more than once")
		seen[entry.name] = true
		var homes: Array[ModuleRow] = []
		for module: ModuleRow in modules:
			if module.systems.has(entry.name):
				homes.append(module)
		if homes.size() != 1:
			_fail("\"" + entry.name + "\" (section " + entry.section + ") is named by " + str(homes.size())
					+ " rows of section 5")
			continue
		var home: ModuleRow = homes[0]
		var expected: String = home.module_list
		if not home.bracket.is_empty():
			expected = home.bracket.get(entry.name, "")
		var equal: bool = expected != "" and _normal(entry.cell) == _normal(expected)
		_say("SYSTEM section=" + entry.section + " name=\"" + entry.name + "\" cell=\"" + entry.cell
				+ "\" module=\"" + home.name + "\" section_5=\"" + expected + "\" equal=" + str(equal))
		if equal:
			systems_equal += 1
		else:
			_fail("\"" + entry.name + "\": section " + entry.section + " says \"" + entry.cell
					+ "\", section 5 says \"" + expected + "\"")
	for module: ModuleRow in modules:
		for system: String in module.systems:
			if not seen.has(system):
				_fail("section 5, row \"" + module.name + "\" names \"" + system
						+ "\", which is no row of sections 2.2 and 2.3")
	_say("SYSTEMS in_2_2=" + str(systems_2_2.size()) + " in_2_3=" + str(systems_2_3.size())
			+ " compared=" + str(systems.size()) + " equal=" + str(systems_equal))

	# 2. Each module of section 5: brackets and text against its own list.
	var bracket_rows: int = 0
	var bracket_equal: int = 0
	var text_rows: int = 0
	var text_equal: int = 0
	for module: ModuleRow in modules:
		var module_numbers: String = ",".join(_numbers(module.module_list))
		if not module.bracket.is_empty():
			bracket_rows += 1
			var complete: bool = module.bracket.size() == module.systems.size()
			var union: PackedStringArray = PackedStringArray()
			for system: String in module.systems:
				if not module.bracket.has(system):
					complete = false
					continue
				var own_list: String = module.bracket[system]
				for number: String in _numbers(own_list):
					if not union.has(number):
						union.append(number)
			union.sort()
			var union_equal: bool = complete and ",".join(union) == module_numbers
			_say("MODULE_UNION module=\"" + module.name + "\" list=\"" + module.module_list
					+ "\" union_of_its_systems=\"" + ", ".join(union) + "\" every_system_has_a_list="
					+ str(complete) + " equal=" + str(union_equal))
			if union_equal:
				bracket_equal += 1
			else:
				_fail("section 5, row \"" + module.name + "\": the lists in brackets do not add up to \""
						+ module.module_list + "\"")
		var entries: Dictionary = _text_entries(module.text)
		if entries.is_empty():
			if _numbers(module.module_list).size() > 1:
				_fail("section 5, row \"" + module.name + "\" has several phases but no entry per phase")
			continue
		text_rows += 1
		var entry_phases: PackedStringArray = PackedStringArray()
		for phase: String in entries:
			entry_phases.append(phase)
		entry_phases.sort()
		var entries_equal: bool = ",".join(entry_phases) == module_numbers
		_say("MODULE_TEXT module=\"" + module.name + "\" list=\"" + module.module_list
				+ "\" phases_that_begin_an_entry=\"" + ", ".join(entry_phases) + "\" equal=" + str(entries_equal))
		if entries_equal:
			text_equal += 1
		else:
			_fail("section 5, row \"" + module.name + "\": the text has entries for \""
					+ ", ".join(entry_phases) + "\", the list is \"" + module.module_list + "\"")
	_say("MODULES rows=" + str(modules.size()) + " with_brackets=" + str(bracket_rows) + " union_equal="
			+ str(bracket_equal) + " with_an_entry_per_phase=" + str(text_rows) + " entries_equal="
			+ str(text_equal))

	# 3. First phases of the folders of sections 1.2 and 1.3.
	var first_of_folder: Dictionary = {}
	var modules_of_folder: Dictionary = {}
	for module: ModuleRow in modules:
		var numbers: PackedStringArray = _numbers(module.module_list)
		if numbers.is_empty():
			continue
		for folder: String in module.folders:
			var known: String = first_of_folder.get(folder, "")
			if known == "" or numbers[0] < known:
				first_of_folder[folder] = numbers[0]
			var names: String = modules_of_folder.get(folder, "")
			modules_of_folder[folder] = module.name if names == "" else names + ", " + module.name
	var by_column: int = 0
	var by_column_equal: int = 0
	var by_content: int = 0
	var by_content_equal: int = 0
	var text_cells: int = 0
	var not_compared: PackedStringArray = PackedStringArray()
	for section: String in ["1.2", "1.3"]:
		for cells: PackedStringArray in _rows(_section(lines, "### " + section + " ")):
			var folders: PackedStringArray = PackedStringArray()
			for hit: RegExMatch in _token_pattern.search_all(cells[0]):
				folders.append(hit.get_string(1))
			var first_cell: String = cells[cells.size() - 1]
			var firsts: PackedStringArray = _first_phases(first_cell, folders.size())
			if firsts.is_empty():
				text_cells += 1
				_say("FOLDER_TEXT section=" + section + " row=\"" + cells[0].replace("`", "")
						+ "\" first_phase=\"" + first_cell + "\" (words, read by a person)")
				continue
			for index: int in folders.size():
				var folder: String = folders[index]
				var first: String = firsts[index]
				if first_of_folder.has(folder):
					by_column += 1
					var in_five: String = first_of_folder[folder]
					var same: bool = first == in_five
					var listed_by: String = modules_of_folder[folder]
					_say("FOLDER section=" + section + " folder=" + folder + " first_phase=" + first
							+ " listed_by=\"" + listed_by + "\" first_phase_in_section_5=" + in_five
							+ " equal=" + str(same))
					if same:
						by_column_equal += 1
					else:
						_fail(folder + ": first phase " + first + " in section " + section + ", " + in_five
								+ " in section 5")
				elif CONTENT_FOLDERS.has(folder):
					by_content += 1
					if _check_content_folder(modules, section, folder, first):
						by_content_equal += 1
				else:
					not_compared.append(folder + "=" + first)
	_say("FOLDERS by_folder_column=" + str(by_column) + " equal=" + str(by_column_equal) + " by_content="
			+ str(by_content) + " equal=" + str(by_content_equal) + " cells_in_words=" + str(text_cells)
			+ " not_compared=" + str(not_compared.size()) + " " + ", ".join(not_compared))
	if not not_compared.is_empty():
		_fail("folders that nothing was compared with: " + ", ".join(not_compared))
	return _failures


## One two-digit number for all folders of the row, or one per folder divided by ";". Empty for words.
func _first_phases(cell: String, count: int) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var parts: PackedStringArray = cell.split(";")
	if parts.size() != 1 and parts.size() != count:
		return result
	for part: String in parts:
		var value: String = part.strip_edges()
		if value.length() != 2 or _numbers(value).size() != 1:
			return PackedStringArray()
		result.append(value)
	while result.size() < count:
		result.append(result[0])
	return result


## The first phase of the folder must be a phase of the module that builds its content. If a word is given,
## the first entry of the module's text that holds the word must begin with the same phase.
func _check_content_folder(modules: Array[ModuleRow], section: String, folder: String, first: String) -> bool:
	var pair: Array = CONTENT_FOLDERS[folder]
	var module_name: String = pair[0]
	var word: String = pair[1]
	var module: ModuleRow = _find_module(modules, module_name)
	if module == null:
		_fail(folder + ": section 5 has no row \"" + module_name + "\"")
		return false
	var in_list: bool = _numbers(module.module_list).has(first)
	var line: String = ("FOLDER_BY_CONTENT section=" + section + " folder=" + folder + " first_phase=" + first
			+ " module=\"" + module_name + "\" list=\"" + module.module_list + "\" in_list=" + str(in_list))
	var word_equal: bool = true
	if word != "":
		var entries: Dictionary = _text_entries(module.text)
		var phases: PackedStringArray = PackedStringArray()
		for phase: String in entries:
			phases.append(phase)
		phases.sort()
		var first_with_word: String = "none"
		for phase: String in phases:
			var entry_text: String = entries[phase]
			if entry_text.to_lower().contains(word):
				first_with_word = phase
				break
		word_equal = first_with_word == first
		line += " word=\"" + word + "\" first_entry_with_the_word=" + first_with_word + " equal=" + str(word_equal)
	_say(line)
	if in_list and word_equal:
		return true
	_fail(folder + ": first phase " + first + " in section " + section + " does not fit row \"" + module_name
			+ "\" of section 5")
	return false
