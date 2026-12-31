extends "res://tests/harness/suite.gd"
## docs/ARCHITECTURE.md section 4 against the code. Each `gdscript` block of the document whose
## class exists is compared with the script of that class: every declaration of the block must
## be in the script, and every public declaration of the script (and its constructor) must be
## in the block. A refinement of an interface is therefore recorded in the document by the task
## that makes it, or this suite fails.
##
## `IMPLEMENTED` lists the classes that must have a block. A task that builds a class of an
## interface appends it here and marks its block "Implemented by task ...".

const Blocks := preload("res://tests/architecture/interface_blocks.gd")

const ARCHITECTURE: String = "res://docs/ARCHITECTURE.md"
const IMPLEMENTED: PackedStringArray = [
	"SimulationConfig", "InputFrame", "RaceEvent", "MatchRequest", "SkillActionId",
	"CanonicalWriter", "CanonicalReader", "SimHash", "RandomStreams",
	"MovementConfig", "MovementParams", "MotionState", "GroundProfile", "LaunchRamp",
	"MovementIntegrator",
	"ProxySchedule", "CollisionProxy", "RecoveryAnchor", "StepReport", "HazardField",
	"RaceEvents", "RaceEventBus", "RaceCourse", "RacerState", "RaceState", "RaceSetup",
	"RaceProgressTracker", "RaceSimulation", "RaceInputScript", "InputScriptPlayer",
	"CleanFinishChecker", "SimulationDriver",
	"FlowConfig", "BoostState", "RewardGroup", "FlowComponent", "SkillEvent", "SkillLogEntry",
	"SkillLog", "FlowChange", "FlowEconomy",
	"SkillOpportunity", "SkillOpportunitySet", "SkillState", "SkillActionValidator",
	"PowerstepState", "LaunchOpportunity", "LaunchState", "LaunchJudge",
	"RouteConnector", "RouteNetwork", "CourseRoute", "RouteGraph",
	"GrindRail", "RailTransfer", "GrindState", "RailField", "GrindJudge",
	"DraftState", "SlipstreamJudge",
	"SegmentTrack", "BranchPreview", "SegmentPort", "TrackSegmentDefinition", "SegmentRegistry",
	"SegmentCourseLayout", "SegmentPlacement", "CourseAssembly", "RouteClearance", "TrackAssembler",
	"TraversalProbe", "TraversalChecker", "TraversalRules",
]
## How the document marks the block of a class that exists, and of one that does not yet.
const IMPLEMENTED_MARK: String = "Implemented by task"
const PROPOSED_MARK: String = "Proposed"
const PROPOSED_PHRASES: PackedStringArray = [
	"Proposed, implemented from", "Proposed; implemented in",
]


func test_every_block_of_an_existing_class_equals_its_script() -> void:
	var scripts: Dictionary[String, String] = registered_scripts()
	var compared: int = 0
	for block: String in document_blocks():
		var global_class: String = Blocks.declared_class(block)
		if not scripts.has(global_class):
			continue
		compared += 1
		var source: String = FileAccess.get_file_as_string(scripts[global_class])
		for difference: String in Blocks.differences(block, source):
			fail("%s (%s): %s" % [global_class, scripts[global_class], difference])
		check(Blocks.declarations(block).size() >= 1,
				"the block of %s declares something" % global_class)
	check(compared >= IMPLEMENTED.size(), "blocks compared with a script: %d" % compared)


func test_every_implemented_class_has_one_block() -> void:
	var scripts: Dictionary[String, String] = registered_scripts()
	var counts: Dictionary[String, int] = {}
	for block: String in document_blocks():
		var global_class: String = Blocks.declared_class(block)
		check(global_class != "", "every block declares a class_name")
		counts[global_class] = counts.get(global_class, 0) + 1
	for global_class: String in counts:
		check_eq(counts[global_class], 1, "blocks of %s" % global_class)
	for global_class: String in IMPLEMENTED:
		check(counts.has(global_class), "%s has a block in section 4" % global_class)
		check(scripts.has(global_class), "%s is a registered class" % global_class)


func test_a_block_says_whether_its_class_exists() -> void:
	var scripts: Dictionary[String, String] = registered_scripts()
	for block: String in document_blocks():
		var global_class: String = Blocks.declared_class(block)
		if scripts.has(global_class):
			check_contains(block, IMPLEMENTED_MARK, "block of the existing class %s"
					% global_class)
			for phrase: String in PROPOSED_PHRASES:
				check(not block.contains(phrase), "the block of %s no longer says '%s'"
						% [global_class, phrase])
		else:
			check_contains(block, PROPOSED_MARK, "block of %s, which does not exist yet"
					% global_class)
			check(not block.contains(IMPLEMENTED_MARK),
					"the block of %s does not claim an implementation" % global_class)


func test_declarations_are_read_as_single_lines() -> void:
	var source: String = "\n".join(PackedStringArray([
		"class_name Sample",
		"extends RefCounted",
		"## A comment that names var and func.",
		"enum Mode { ONE, TWO }",
		"const LIMIT: int = 3",
		"@export var speed: float = 12.0",
		"@export_range(0, 4) var lanes: int = 5",
		"var _hidden: int = 0",
		"signal changed(value: int)",
		"",
		"static func create(first: int,",
		"\t\tsecond: int) -> Sample:",
		"\tvar local: int = first + second",
		"\treturn null",
		"",
		"func _init(start: int) -> void:",
		"\tpass",
		"",
		"func _helper() -> void:",
		"\tpass",
	]))
	check_eq(Blocks.declared_class(source), "Sample", "class of the source")
	check_eq(Blocks.declarations(source), PackedStringArray([
		"enum Mode {ONE, TWO}",
		"const LIMIT: int = 3",
		"@export var speed: float = 12.0",
		"@export_range(0, 4) var lanes: int = 5",
		"var _hidden: int = 0",
		"signal changed(value: int)",
		"static func create(first: int, second: int) -> Sample",
		"func _init(start: int) -> void",
		"func _helper() -> void",
	]), "declarations; the indented `var local` is none")
	check_eq(Blocks.declared_name("static func create(first: int) -> Sample"), "create", "name")
	check_eq(Blocks.declared_name("@export var speed: float = 12.0"), "speed", "name")
	check(Blocks.is_public("func _init(start: int) -> void"), "the constructor is public")
	check(not Blocks.is_public("func _helper() -> void"), "an underscore name is not")
	check(not Blocks.is_public("var _hidden: int = 0"), "nor is an underscore variable")


func test_the_comparison_finds_what_differs() -> void:
	var script_source: String = "\n".join(PackedStringArray([
		"class_name Sample",
		"const LIMIT: int = 3",
		"var speed: float = 12.0",
		"var _hidden: int = 0",
		"func _init(start: int) -> void:",
		"\tpass",
		"func step(count: int,",
		"\t\tscale: float) -> int:",
		"\treturn 0",
		"func _helper() -> void:",
		"\tpass",
	]))
	var same: String = "\n".join(PackedStringArray([
		"class_name Sample",
		"## The document shows signatures without bodies.",
		"const LIMIT: int = 3",
		"var speed: float = 12.0",
		"func _init(start: int) -> void",
		"func step(count: int, scale: float) -> int",
	]))
	check_eq(Blocks.differences(same, script_source), PackedStringArray(),
			"a block with every public declaration and the constructor")
	check_eq(Blocks.differences(same.replace("12.0", "18.0"), script_source), PackedStringArray([
		"only in the document: var speed: float = 18.0",
		"only in the script: var speed: float = 12.0",
	]), "a default value that differs")
	check_eq(Blocks.differences(same.replace("scale: float", "scale: int"), script_source),
			PackedStringArray([
				"only in the document: func step(count: int, scale: int) -> int",
				"only in the script: func step(count: int, scale: float) -> int",
			]), "a parameter type that differs")
	check_eq(Blocks.differences(same.replace("const LIMIT: int = 3\n", ""), script_source),
			PackedStringArray(["only in the script: const LIMIT: int = 3"]),
			"a public constant that the document lacks")
	var without_constructor: String = same.replace("func _init(start: int) -> void\n", "")
	check_eq(Blocks.differences(without_constructor, script_source),
			PackedStringArray(["only in the script: func _init(start: int) -> void"]),
			"a constructor that the document lacks")
	check_eq(Blocks.differences(same + "\nfunc reset() -> void", script_source),
			PackedStringArray(["only in the document: func reset() -> void"]),
			"a function that the script lacks")
	check_eq(Blocks.differences(same + "\nvar _hidden: int = 1", script_source),
			PackedStringArray(["only in the document: var _hidden: int = 1"]),
			"a private declaration is compared once the document shows it")


func test_blocks_are_read_from_a_document() -> void:
	var document: String = "\n".join(PackedStringArray([
		"Text before.",
		"```gdscript",
		"class_name First",
		"var a: int = 0",
		"```",
		"```text",
		"class_name NotGdscript",
		"```",
		"  ```gdscript",
		"class_name Second",
		"  ```",
	]))
	var blocks: PackedStringArray = Blocks.gdscript_blocks(document)
	check_eq(blocks.size(), 2, "gdscript blocks")
	if blocks.size() == 2:
		check_eq(blocks[0], "class_name First\nvar a: int = 0", "first block")
		check_eq(Blocks.declared_class(blocks[1]), "Second", "class of the second block")
	check_eq(Blocks.declared_class("var a: int = 0"), "", "a source without a class_name")


func document_blocks() -> PackedStringArray:
	return Blocks.gdscript_blocks(FileAccess.get_file_as_string(ARCHITECTURE))


## Path of the script of every global class of the project.
func registered_scripts() -> Dictionary[String, String]:
	var scripts: Dictionary[String, String] = {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		scripts[str(entry["class"])] = str(entry["path"])
	return scripts
