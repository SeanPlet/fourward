extends "res://tests/harness/suite.gd"
## The scanner of the architecture suite, tried on the small trees under
## tests/architecture/fixtures. Each check of tests/architecture/test_layer_rules.gd is shown
## here to find what it is there to find: a clean tree gives no finding, and each other tree
## gives exactly the findings listed below, with file and line. The fixture folder holds a
## `.gdignore` file, so the engine and the hygiene suite never load the fixture scripts.

const Scan := preload("res://tests/architecture/architecture_scan.gd")

const FIXTURES: String = "res://tests/architecture/fixtures"
## The layer table of the fixture trees. `mystery` is missing on purpose.
const LAYERS: Dictionary[String, String] = {
	"core": "S", "movement": "S", "networking": "N", "ui": "P", "boot": "T",
}


func test_comments_and_strings_are_taken_out_of_the_code() -> void:
	var source: String = "\n".join(PackedStringArray([
		"var a: int = 1  # Node in a comment",
		"var b: String = \"Input in a string\"",
		"var c: String = 'Time \\' still inside'",
		"var d: String = \"\"\"Engine",
		"# not a comment, OS\"\"\"",
		"var e: int = 2",
	]))
	var parts: Dictionary = Scan.split_source(source)
	var code: String = parts["code"]
	check_eq(code.count("\n"), source.count("\n"), "line breaks of the code")
	for word: String in ["Node", "Input", "Time", "still", "Engine", "OS", "comment"]:
		check(not code.contains(word), "'%s' is no longer in the code" % word)
	for word: String in ["var a: int = 1", "var b: String = \"", "var e: int = 2"]:
		check_contains(code, word, "the code is kept")
	check_eq(code.split("\n")[5], "var e: int = 2", "the line after a string of two lines")
	var strings: Array[Dictionary] = parts["strings"]
	check_eq(strings.size(), 3, "string literals")
	if strings.size() == 3:
		check_eq(strings[0], {"line": 2, "text": "Input in a string"}, "first literal")
		check_eq(strings[1], {"line": 3, "text": "Time \\' still inside"}, "second literal")
		check_eq(strings[2], {"line": 4, "text": "Engine\n# not a comment, OS"},
				"third literal")


func test_an_unclosed_string_ends_with_its_line() -> void:
	var parts: Dictionary = Scan.split_source("var a: String = \"open\nvar node: Node = null")
	var code: String = parts["code"]
	check_contains(code, "var node: Node = null", "the next line is code again")
	check(not code.contains("open"), "the open literal is taken out")


func test_identifiers_are_whole_words_with_their_line() -> void:
	var code: String = ("var frame: InputFrame = source.randi()\n"
			+ "x = 0x1F + input_count\n\ty .\n\t\tz")
	var names: PackedStringArray = PackedStringArray()
	var lines: PackedInt32Array = PackedInt32Array()
	var after_dot: PackedStringArray = PackedStringArray()
	for token: Dictionary in Scan.identifiers(code):
		names.append(token["name"])
		lines.append(token["line"])
		if token["after_dot"]:
			after_dot.append(token["name"])
	check_eq(names, PackedStringArray(["var", "frame", "InputFrame", "source", "randi", "x",
			"input_count", "y", "z"]), "identifiers; the number 0x1F is none")
	check_eq(lines, PackedInt32Array([1, 1, 1, 1, 1, 2, 2, 3, 4]), "their lines")
	check_eq(after_dot, PackedStringArray(["randi", "z"]),
			"identifiers that follow a dot, also across a line break")


func test_a_clean_tree_has_no_finding() -> void:
	var root: String = FIXTURES.path_join("clean")
	check_eq(Scan.layer_scripts(root, LAYERS, Scan.SIMULATION).size(), 3,
			"simulation scripts of the clean tree")
	check_eq(Scan.layer_scripts(root, LAYERS, Scan.NETWORK).size(), 1,
			"networking scripts of the clean tree")
	check_eq(Scan.simulation_findings(root, LAYERS), PackedStringArray(), "R1 and R2")
	check_eq(Scan.network_findings(root, LAYERS), PackedStringArray(), "R5")
	check_eq(Scan.unlisted_folders(root, LAYERS), PackedStringArray(), "folders without a layer")
	check_eq(Scan.existing_folders(root), PackedStringArray(["boot", "core", "movement",
			"networking", "ui"]), "folders of the clean tree")
	var classes: Dictionary[String, String] = Scan.declared_classes(root, LAYERS,
			[Scan.PRESENTATION, Scan.TOOLS])
	var expected_classes: Dictionary[String, String] = {
		"HudPanel": "scripts/ui/hud_panel.gd", "BootTool": "scripts/boot/boot_tool.gd",
	}
	check_eq(classes, expected_classes, "classes of the presentation and tools folders")


func test_an_r2_identifier_in_a_simulation_folder_is_found() -> void:
	var root: String = FIXTURES.path_join("r2_engine_use")
	var file: String = "scripts/core/uses_engine.gd"
	var expected: PackedStringArray = PackedStringArray([
		"%s:2 R2: names Node" % file,
		"%s:5 R2: names Time" % file,
		"%s:6 R2: uses the global random function randi" % file,
		"%s:7 R2: names Input" % file,
		"%s:8 R2: makes a generator outside scripts/core/random_streams.gd" % file,
		"%s:13 R2: uses shuffle" % file,
		"%s:14 R2: uses pick_random" % file,
		"%s:15 R2: names Engine" % file,
		"%s:16 R2: names OS" % file,
		"%s:17 R2: names ProjectSettings" % file,
		"%s:18 R2: uses get_tree" % file,
		"%s:19 R2: uses the global random function seed" % file,
		"%s:20 R2: names the engine class Timer" % file,
		"%s:20 R2: names the engine class Timer" % file,
		"%s:20 R2: uses a node path ($)" % file,
		"%s:21 R2: names the engine class FileAccess" % file,
		"%s:22 R2: names the autoload GameState" % file,
	])
	var findings: PackedStringArray = Scan.simulation_findings(root, LAYERS, ["GameState"])
	check_eq(sorted(findings), sorted(expected), "findings with the autoload GameState")
	# Without the autoload list the name on line 22 is an identifier like any other.
	var without_autoloads: PackedStringArray = Scan.simulation_findings(root, LAYERS)
	check_eq(without_autoloads.size(), expected.size() - 1, "findings without an autoload list")
	# The method calls on a generator in lines 23 and 24 are draws from a seeded stream.
	for finding: String in findings:
		var on_a_generator_line: bool = (finding.begins_with("%s:23 " % file)
				or finding.begins_with("%s:24 " % file))
		check(not on_a_generator_line, "no finding for a method of a generator: %s" % finding)


func test_a_simulation_script_that_names_another_layer_is_found() -> void:
	var root: String = FIXTURES.path_join("r1_other_layers")
	var file: String = "scripts/movement/names_other_layers.gd"
	var expected: PackedStringArray = PackedStringArray([
		"%s:5 R1: names a path under scenes (presentation)" % file,
		"%s:6 R1: names a path under scripts/ui (layer P)" % file,
		"%s:7 R1: names a path under tests (tools)" % file,
		"%s:8 R1: names a path under scripts/mystery, which is in no layer" % file,
		"%s:9 R1: a uid path hides the layer of its target" % file,
		"%s:12 R1: names HudPanel, declared in scripts/ui/hud_panel.gd" % file,
		"%s:13 R1: names BootTool, declared in scripts/boot/boot_tool.gd" % file,
		"%s:14 R1: names NetSession, declared in scripts/networking/net_session.gd" % file,
	])
	check_eq(sorted(Scan.simulation_findings(root, LAYERS)), sorted(expected), "findings")
	# The networking script of this tree names nothing of P or T.
	check_eq(Scan.network_findings(root, LAYERS), PackedStringArray(), "R5 in the same tree")


func test_the_flow_layer_is_scanned_as_simulation_and_r12_finds_a_later_folder() -> void:
	# Task 02-flow-meter-boost: scripts/flow is an S folder between movement and race.
	var root: String = FIXTURES.path_join("flow_layer")
	var layers: Dictionary[String, String] = {
		"core": "S", "movement": "S", "flow": "S", "race": "S", "networking": "N", "ui": "P",
	}
	var flow: String = "scripts/flow/flow_thing.gd"
	check_eq(sorted(Scan.simulation_findings(root, layers)), sorted(PackedStringArray([
		"%s:9 R1: names HudPanel, declared in scripts/ui/hud_panel.gd" % flow,
		"%s:10 R1: names NetSession, declared in scripts/networking/net_session.gd" % flow,
		"%s:11 R1: names a path under scripts/ui (layer P)" % flow,
		"%s:12 R2: names Node" % flow,
		"%s:16 R2: names Time" % flow,
		"%s:16 R2: uses the global random function randi" % flow,
	])), "R1 and R2 in the flow folder; core, movement and race break neither")
	var order: PackedStringArray = ["core", "movement", "flow", "race"]
	check_eq(sorted(Scan.order_findings(root, order)), sorted(PackedStringArray([
		"scripts/core/core_type.gd:5 R12: names FlowThing, declared in %s" % flow,
		"scripts/movement/motion_thing.gd:6 R12: names FlowThing, declared in %s" % flow,
		"scripts/movement/motion_thing.gd:7 R12: names RaceThing, declared in "
				+ "scripts/race/race_thing.gd",
		"%s:7 R12: names RaceThing, declared in scripts/race/race_thing.gd" % flow,
		"%s:8 R12: names a path under scripts/race (after flow)" % flow,
	])), "R12: each folder names only the folders before it; race names all of them")
	check_eq(Scan.network_findings(root, layers), PackedStringArray(),
			"R5: a networking script may name a class of the flow layer")
	check_eq(Scan.order_findings(FIXTURES.path_join("clean"), order), PackedStringArray(),
			"R12 in the clean tree")


func test_the_track_generation_layer_is_scanned_as_simulation_and_stands_after_race() -> void:
	# Task 03-segment-templates (TD-060): scripts/track_generation is an S folder after race.
	var root: String = FIXTURES.path_join("track_layer")
	var layers: Dictionary[String, String] = {
		"core": "S", "movement": "S", "flow": "S", "race": "S", "track_generation": "S",
	}
	var track: String = "scripts/track_generation/track_thing.gd"
	var race: String = "scripts/race/race_thing.gd"
	check_eq(sorted(Scan.simulation_findings(root, layers)), sorted(PackedStringArray([
		"%s:7 R2: names Node" % track,
		"%s:11 R2: names Time" % track,
		"%s:11 R2: uses the global random function randi" % track,
	])), "R2 in the track generation folder: no node, no clock, no unseeded random call")
	var order: PackedStringArray = ["core", "movement", "flow", "race", "track_generation"]
	check_eq(sorted(Scan.order_findings(root, order)), sorted(PackedStringArray([
		"%s:5 R12: names TrackThing, declared in %s" % [race, track],
		"%s:6 R12: names a path under scripts/track_generation (after race)" % race,
	])), "R12: race names nothing of track_generation; track_generation may name race")
	# With the order of Phase 02 the folder is outside the rule: nothing is found.
	check_eq(Scan.order_findings(root, PackedStringArray(["core", "movement", "flow", "race"])),
			PackedStringArray(), "a folder that is not in the order is not judged by R12")


func test_a_networking_script_that_breaks_r5_is_found() -> void:
	var root: String = FIXTURES.path_join("r5_network")
	var file: String = "scripts/networking/bad_session.gd"
	var expected: PackedStringArray = PackedStringArray([
		"%s:2 R5: names the node class Node" % file,
		"%s:5 R5: names a path under scripts/ui (layer P)" % file,
		"%s:8 R5: names HudPanel, declared in scripts/ui/hud_panel.gd" % file,
		"%s:9 R5: names BootTool, declared in scripts/boot/boot_tool.gd" % file,
		"%s:10 R5: names the node class Timer" % file,
		"%s:15 R5: uses get_tree" % file,
		"%s:16 R5: names the node class Node3D" % file,
		"%s:16 R5: uses a node path ($)" % file,
		"%s:17 R5: names Time" % file,
	])
	check_eq(sorted(Scan.network_findings(root, LAYERS)), sorted(expected), "findings")
	# The tree has no simulation script, so R1 and R2 have nothing to find in it.
	check_eq(Scan.simulation_findings(root, LAYERS), PackedStringArray(), "R1 and R2")


func test_a_presentation_script_that_writes_simulation_state_is_found() -> void:
	var root: String = FIXTURES.path_join("r6_state_writes")
	var state_scripts: PackedStringArray = ["scripts/race/fixture_state.gd"]
	check_eq(Scan.state_fields(root, state_scripts),
			PackedStringArray(["finished", "mode", "racers", "s"]),
			"the fields are the top-level declarations; a local of a function is none")
	var file: String = "scripts/racers/writes_state.gd"
	var expected: PackedStringArray = PackedStringArray([
		"%s:9 R6: assigns to s, a field of the simulation state" % file,
		"%s:10 R6: assigns to mode, a field of the simulation state" % file,
		"%s:11 R6: assigns to racers, a field of the simulation state" % file,
		"%s:12 R6: assigns to finished, a field of the simulation state" % file,
		"%s:13 R6: calls copy_from, which writes state" % file,
		"%s:14 R6: calls set, which writes state" % file,
		"%s:24 R6: assigns to s, a field of the simulation state" % file,
		"%s:25 R6: assigns to finished, a field of the simulation state" % file,
	])
	# Lines 15 to 23 compare, declare, write the script's own members, read, or hold the text in
	# a comment or a string: no finding.
	check_eq(sorted(Scan.state_write_findings(root, ["racers"], state_scripts)), sorted(expected),
			"findings")
	# Task 02-flow-audio-cues: the same scan on an audio folder. Lines 13 to 17 set members of a
	# player, read state or hold the text in a comment: no finding.
	var audio_file: String = "scripts/audio/plays_cues.gd"
	var audio_expected: PackedStringArray = PackedStringArray([
		"%s:9 R6: assigns to finished, a field of the simulation state" % audio_file,
		"%s:10 R6: assigns to mode, a field of the simulation state" % audio_file,
		"%s:11 R6: assigns to s, a field of the simulation state" % audio_file,
		"%s:12 R6: calls set_deferred, which writes state" % audio_file,
	])
	check_eq(sorted(Scan.state_write_findings(root, ["audio"], state_scripts)),
			sorted(audio_expected), "findings in the audio fixture")
	check_eq(sorted(Scan.state_write_findings(root, ["racers", "audio"], state_scripts)),
			sorted(expected + audio_expected), "findings of both folders")
	check_eq(Scan.state_write_findings(root, ["ui"], state_scripts), PackedStringArray(),
			"a folder that does not exist is read as empty")
	check_eq(Scan.state_write_findings(FIXTURES.path_join("clean"), ["ui"],
			["scripts/movement/clean_motion.gd"]), PackedStringArray(), "R6 in the clean tree")


func test_a_folder_missing_from_the_layer_table_is_found() -> void:
	var root: String = FIXTURES.path_join("unlisted_folder")
	check_eq(Scan.unlisted_folders(root, LAYERS), PackedStringArray([
		"scripts/mystery is not in the layer table",
		"scripts/stray.gd lies in no layer folder",
	]), "what lies outside the layer table")
	var with_mystery: Dictionary[String, String] = LAYERS.duplicate()
	with_mystery["mystery"] = Scan.TOOLS
	check_eq(Scan.unlisted_folders(root, with_mystery), PackedStringArray([
		"scripts/stray.gd lies in no layer folder",
	]), "with the folder in the table, the stray script stays a finding")
	# The script of the unlisted folder extends Node. No rule scan reads it: the folder itself
	# must be the finding.
	check_eq(Scan.simulation_findings(root, LAYERS), PackedStringArray(),
			"findings of the rule scans in this tree")


func test_a_script_that_refers_to_the_tools_layer_or_names_a_debug_class_is_found() -> void:
	var root: String = FIXTURES.path_join("r9_tools")
	var layers: Dictionary[String, String] = LAYERS.duplicate()
	layers["debug"] = Scan.TOOLS
	var hud: String = "scripts/ui/hud_panel.gd"
	var panel: String = "declared in scripts/debug/debug_panel.gd"
	var boot_tool: String = "declared in scripts/boot/boot_tool.gd"
	var module_path: String = "res://scenes/debug/debug_tools.tscn"
	var allowed: Dictionary[String, String] = {module_path: "scripts/ui/shell.gd"}
	var expected: PackedStringArray = PackedStringArray([
		"%s:5 R9: names a path under scenes/debug (tools)" % hud,
		"%s:6 R9: names a path under scripts/boot (tools)" % hud,
		"%s:7 R9: names a path under tests (tools)" % hud,
		"%s:8 R9: a uid path hides the layer of its target" % hud,
		"%s:12 R9: names BootTool, %s" % [hud, boot_tool],
		"%s:13 R9: names DebugPanel, %s" % [hud, panel],
		"scripts/networking/net_session.gd:5 R9: names BootTool, %s" % boot_tool,
		"scripts/core/sim_thing.gd:5 R9: names DebugPanel, %s" % panel,
		"scripts/boot/boot_tool.gd:6 R9: names the debug class DebugPanel, %s" % panel,
		"tests/some/test_names_debug.gd:4 R9: names the debug class DebugPanel, %s" % panel,
	])
	check_eq(sorted(Scan.tools_findings(root, layers, allowed)), sorted(expected),
			"findings; the script in tests/some/fixtures and the debug folder itself give none")
	# The exception holds for one script: without it, and in another script, the path is found.
	var shell_finding: String = "scripts/ui/shell.gd:5 R9: names a path under scenes/debug (tools)"
	var without: PackedStringArray = Scan.tools_findings(root, layers)
	check(without.has(shell_finding), "the path of the shell without the exception")
	check_eq(without.size(), expected.size() + 1, "findings without the exception")
	var elsewhere: Dictionary[String, String] = {module_path: hud}
	check(Scan.tools_findings(root, layers, elsewhere).has(shell_finding),
			"the path of the shell when another script has the exception")
	check_eq(Scan.raw_declared_classes(root, layers, [Scan.TOOLS]).size(), 3,
			"classes of the tools folders of this tree")
	check_eq(Scan.tools_findings(FIXTURES.path_join("clean"), layers), PackedStringArray(),
			"R9 in the clean tree")
	# TD-008: a change of the scene through the scene tree.
	check_eq(Scan.scene_change_findings(root), PackedStringArray([
		"%s:19 TD-008: uses change_scene_to_file" % hud,
	]), "scripts that change the scene")
	check_eq(Scan.scene_change_findings(FIXTURES.path_join("clean")), PackedStringArray(),
			"scene changes in the clean tree")
	var tool_folders: PackedStringArray = ["boot", "debug"]
	check_eq(Scan.tools_path_problem("res://scenes/ui/hud.tscn", tool_folders), "", "P to P")
	check_eq(Scan.tools_path_problem("res://scripts/core/a.gd", tool_folders), "", "P to S")
	check_eq(Scan.tools_path_problem("res://resources/maps/a.tres", tool_folders), "", "data")
	check_ne(Scan.tools_path_problem("res://scenes/boot/boot.tscn", tool_folders), "",
			"a scene of a tools folder")
	check_ne(Scan.tools_path_problem("load res://tests/x.gd now", tool_folders), "",
			"a test path inside a longer text")
	check_eq(Scan.script_paths(root.path_join("tests"), ["fixtures"]), PackedStringArray([
		root.path_join("tests/some/test_names_debug.gd"),
	]), "a folder named fixtures is not entered")
	check_eq(Scan.script_paths(root.path_join("tests")).size(), 2, "entered without the name")


func test_a_path_in_a_string_is_judged_by_its_layer() -> void:
	var simulation: PackedStringArray = [Scan.SIMULATION]
	var both: PackedStringArray = [Scan.SIMULATION, Scan.NETWORK]
	check_eq(Scan.path_problem("res://scripts/core/a.gd", LAYERS, simulation), "", "S to S")
	check_eq(Scan.path_problem("res://resources/movement/a.tres", LAYERS, simulation), "",
			"S to data")
	check_eq(Scan.path_problem("no path at all", LAYERS, simulation), "", "plain text")
	check_ne(Scan.path_problem("res://scripts/networking/a.gd", LAYERS, simulation), "",
			"S to N")
	check_eq(Scan.path_problem("res://scripts/networking/a.gd", LAYERS, both), "", "N to N")
	check_ne(Scan.path_problem("res://scripts/ui/a.gd", LAYERS, both), "", "N to P")
	check_ne(Scan.path_problem("res://scripts/boot/a.gd", LAYERS, both), "", "N to T")
	check_ne(Scan.path_problem("load res://scenes/race/race.tscn now", LAYERS, both), "",
			"a scene path inside a longer text")
	check_ne(Scan.path_problem("res://tests/run_all.gd", LAYERS, both), "", "a test path")
	check_ne(Scan.path_problem("uid://abc", LAYERS, both), "", "a uid path")


func test_autoload_names_are_read_from_a_project_file() -> void:
	var text: String = "\n".join(PackedStringArray([
		"[application]",
		"config/name=\"Fixture\"",
		"",
		"[autoload]",
		"; a comment",
		"GameState=\"*res://scripts/app/game_state.gd\"",
		"Music = \"res://scripts/audio/music.gd\"",
		"",
		"[rendering]",
		"Renderer=\"x\"",
	]))
	check_eq(Scan.autoload_names(text), PackedStringArray(["GameState", "Music"]), "autoloads")
	check_eq(Scan.autoload_names("[application]\nconfig/name=\"x\""), PackedStringArray(),
			"a project file without the section")


func test_the_layer_tables_are_read_from_a_document() -> void:
	var document: String = "\n".join(PackedStringArray([
		"## 1. Directory layout",
		"### 1.1 Top level",
		"| `scripts/wrong_section` | x | T | y | 00 |",
		"### 1.2 `scripts/`, by layer",
		"| Folder | Source | Layer | Holds | First phase |",
		"|---|---|---|---|---|",
		"| `scripts/core` | MASTER 15 | S | Types | 01 |",
		"| `scripts/networking` | MASTER 15 | N | Transport | 05 |",
		"| `scripts/ui` | MASTER 15 | P | Theme | 01 |",
		"| `scripts/boot` | Plan 7.1 | T | `boot.gd` | 00 |",
		"| `scripts/odd` | Plan 7.1 | simulation | no letter | 00 |",
		"### 1.3 Other folders",
		"| `scripts/too_late` | x | S | y | 01 |",
		"## 2. Module boundaries",
		"### 2.1 The four layers",
		"| Layer | Folders | What it is | Engine |",
		"|---|---|---|---|",
		"| **S: simulation and rules** | `scripts/core`, `movement` | Rules | `RefCounted` |",
		"| **N: session** | `scripts/networking` | Session | What S may use |",
		"| **P: presentation** | `scripts/ui`, `audio`; the scenes of the game | Shown | All |",
		"| **T: tools** | `scripts/boot`; `tests/` | Tools | Everything |",
		"### 2.2 Systems",
	]))
	var by_folder: Dictionary[String, String] = Scan.folder_table_layers(document)
	var expected_by_folder: Dictionary[String, String] = {
		"core": "S", "networking": "N", "ui": "P", "boot": "T", "odd": "?",
	}
	check_eq(by_folder, expected_by_folder, "rows of section 1.2 only")
	var by_layer: Dictionary[String, String] = Scan.layer_table_layers(document)
	var expected_by_layer: Dictionary[String, String] = {
		"core": "S", "movement": "S", "networking": "N", "ui": "P", "audio": "P", "boot": "T",
	}
	check_eq(by_layer, expected_by_layer,
			"folders of section 2.1; what follows a semicolon is no folder")
	check_eq(Scan.table_differences(by_layer, by_folder), PackedStringArray([
		"audio is not expected", "movement is not expected", "odd is missing",
	]), "differences between the two tables of this document")
	var moved: Dictionary[String, String] = by_folder.duplicate()
	moved["core"] = "P"
	check_eq(Scan.table_differences(moved, by_folder), PackedStringArray([
		"core is P, expected S",
	]), "a folder with another layer")
	check_eq(Scan.table_differences(by_folder, by_folder), PackedStringArray(), "equal tables")
	check_eq(Scan.folder_table_layers("# No such section").size(), 0,
			"a document without the section")


func sorted(lines: PackedStringArray) -> PackedStringArray:
	var copy: PackedStringArray = lines.duplicate()
	copy.sort()
	return copy
