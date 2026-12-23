extends RefCounted
## Reads the `gdscript` blocks of docs/ARCHITECTURE.md section 4 and the declarations of a
## script, so that tests/architecture/test_interface_document.gd can compare the two.
## Bound by path: `preload("res://tests/architecture/interface_blocks.gd")`.
##
## A declaration is a statement that starts in the first column with `var`, `const`, `func`,
## `static func`, `signal` or `enum`, with or without annotations in front. Two declarations
## are compared as text after `normalised`: a statement that runs over several lines is one
## line, and the colon that opens a function body is dropped, because the document shows a
## function "by its signature only, without a body". Comments are not compared.

const FENCE: String = "```"
const BLOCK_START: String = "```gdscript"
const DECLARATION_PATTERN: String = (
		"^(@[a-z_]+(\\([^)]*\\))?\\s+)*(static\\s+)?(var|const|func|signal|enum)\\s")
const NAME_PATTERN: String = "\\b(?:var|const|func|signal|enum)\\s+([A-Za-z_][A-Za-z0-9_]*)"
const CLASS_NAME_PATTERN: String = "(?m)^class_name\\s+([A-Za-z_][A-Za-z0-9_]*)"
const CONSTRUCTOR: String = "_init"


## The text of every fenced `gdscript` block of a Markdown document, in order.
static func gdscript_blocks(markdown: String) -> PackedStringArray:
	var blocks: PackedStringArray = PackedStringArray()
	var current: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for raw_line: String in markdown.split("\n"):
		var line: String = raw_line.trim_suffix("\r")
		if not inside and line.strip_edges() == BLOCK_START:
			inside = true
			current = PackedStringArray()
		elif inside and line.strip_edges() == FENCE:
			inside = false
			blocks.append("\n".join(current))
		elif inside:
			current.append(line)
	return blocks


## The `class_name` that a block or a script declares, or "".
static func declared_class(source: String) -> String:
	var pattern: RegEx = RegEx.create_from_string(CLASS_NAME_PATTERN)
	var hit: RegExMatch = pattern.search(source)
	return "" if hit == null else hit.get_string(1)


## The declarations of GDScript source, normalised, in the order of the source.
static func declarations(source: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var pattern: RegEx = RegEx.create_from_string(DECLARATION_PATTERN)
	var lines: PackedStringArray = source.split("\n")
	var index: int = 0
	while index < lines.size():
		var line: String = lines[index].trim_suffix("\r")
		index += 1
		if pattern.search(line) == null:
			continue
		var statement: String = line
		while open_brackets(statement) > 0 and index < lines.size():
			statement += " " + lines[index].trim_suffix("\r").strip_edges()
			index += 1
		found.append(normalised(statement))
	return found


## One declaration as one line: single spaces, no space inside brackets, no comma before a
## closing bracket, no colon at the end.
static func normalised(statement: String) -> String:
	var text: String = " ".join(statement.replace("\t", " ").split(" ", false))
	for bracket: String in ["(", "[", "{"]:
		text = text.replace(bracket + " ", bracket)
	for bracket: String in [")", "]", "}"]:
		text = text.replace(" " + bracket, bracket).replace("," + bracket, bracket)
	return text.trim_suffix(":")


## Opening brackets of the text that are not closed in it.
static func open_brackets(text: String) -> int:
	var opened: int = text.count("(") + text.count("[") + text.count("{")
	var closed: int = text.count(")") + text.count("]") + text.count("}")
	return opened - closed


## The name that a declaration declares, or "".
static func declared_name(declaration: String) -> String:
	var pattern: RegEx = RegEx.create_from_string(NAME_PATTERN)
	var hit: RegExMatch = pattern.search(declaration)
	return "" if hit == null else hit.get_string(1)


## True if the declaration belongs to the interface of its class: its name does not start with
## an underscore, or it is the constructor.
static func is_public(declaration: String) -> bool:
	var name: String = declared_name(declaration)
	return name == CONSTRUCTOR or not name.begins_with("_")


## How a block of the document differs from the script of its class, as text; empty when
## every declaration of the block is in the script and every public declaration of the script
## is in the block.
static func differences(block: String, script_source: String) -> PackedStringArray:
	var documented: PackedStringArray = declarations(block)
	var actual: PackedStringArray = declarations(script_source)
	var found: PackedStringArray = PackedStringArray()
	for declaration: String in documented:
		if not actual.has(declaration):
			found.append("only in the document: %s" % declaration)
	for declaration: String in actual:
		if is_public(declaration) and not documented.has(declaration):
			found.append("only in the script: %s" % declaration)
	return found
