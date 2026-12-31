extends "res://tests/harness/suite.gd"
## The layer rules R1, R2, R5, R6 (for scripts/racers), R9 and R10 of docs/ARCHITECTURE.md
## section 3, and the scene
## change that TD-008 forbids, checked on the project by text scans (docs/TECHNICAL_PLAN.md
## TD-001, TD-008, TD-013, TD-014, TD-018 and TD-030). What each scan finds is shown on fixtures
## by tests/architecture/test_architecture_scan.gd.
##
## `LAYERS` is the layer table of this suite: the layer of every folder under `scripts/`. It
## must equal the table of ARCHITECTURE section 1.2, and every folder that exists under
## `scripts/` must be in it. A task that adds a folder adds a row to the document and the same
## entry here; a folder can therefore not change its layer by an edit of one place alone.

const Scan := preload("res://tests/architecture/architecture_scan.gd")

const ROOT: String = "res://"
const ARCHITECTURE: String = "res://docs/ARCHITECTURE.md"
const PROJECT_FILE: String = "res://project.godot"
const LAYERS: Dictionary[String, String] = {
	"core": "S", "movement": "S", "flow": "S", "race": "S", "upgrades": "S",
	"track_generation": "S", "ai": "S",
	"networking": "N",
	"ui": "P", "audio": "P", "app": "P", "input": "P", "racers": "P", "camera": "P",
	"environment": "P", "broadcast": "P",
	"boot": "T", "benchmark": "T", "debug": "T", "capture": "T",
}
## R9: the one path into the tools layer that a presentation script holds, and the one script
## that may hold it: the application shell loads the debug module by this path (TD-014).
const R9_ALLOWED_PATHS: Dictionary[String, String] = {
	"res://scenes/debug/debug_tools.tscn": "scripts/app/game_manager.gd",
}
## R6: the presentation folders whose scripts the state-write scan reads, and the scripts whose
## top-level fields are the simulation state. `scripts/app` is not read: it fills the set-up of
## a race (`RaceSetup.match_id`), whose names are those of state fields but which is no state.
## `audio` since task 02-flow-audio-cues: the AudioManager reads state copies and events only.
const R6_FOLDERS: PackedStringArray = ["racers", "audio"]
const STATE_SCRIPTS: PackedStringArray = [
	"scripts/movement/motion_state.gd", "scripts/race/racer_state.gd", "scripts/race/race_state.gd",
]
## Simulation scripts that the tasks 01-sim-core-movement and 01-collision-recovery built: the
## scan must have read them.
const KNOWN_SIMULATION_SCRIPTS: PackedStringArray = [
	"res://scripts/core/random_streams.gd",
	"res://scripts/core/sim_hash.gd",
	"res://scripts/movement/movement_integrator.gd",
	"res://scripts/movement/motion_state.gd",
	"res://scripts/movement/proxy_schedule.gd",
	"res://scripts/movement/collision_proxy.gd",
	"res://scripts/movement/recovery_anchor.gd",
	"res://scripts/movement/step_report.gd",
	"res://scripts/movement/hazard_field.gd",
	"res://scripts/race/race_events.gd",
	"res://scripts/race/race_event_bus.gd",
	"res://scripts/race/race_course.gd",
	"res://scripts/race/racer_state.gd",
	"res://scripts/race/race_state.gd",
	"res://scripts/race/race_setup.gd",
	"res://scripts/race/race_progress_tracker.gd",
	"res://scripts/race/race_simulation.gd",
	"res://scripts/race/race_input_script.gd",
	"res://scripts/race/input_script_player.gd",
	"res://scripts/race/clean_finish_checker.gd",
	"res://scripts/flow/flow_config.gd",
	"res://scripts/flow/boost_state.gd",
	"res://scripts/flow/reward_group.gd",
	"res://scripts/flow/flow_component.gd",
	"res://scripts/flow/skill_event.gd",
	"res://scripts/flow/skill_log_entry.gd",
	"res://scripts/flow/skill_log.gd",
	"res://scripts/flow/flow_change.gd",
	"res://scripts/flow/flow_economy.gd",
	"res://scripts/track_generation/segment_track.gd",
	"res://scripts/track_generation/branch_preview.gd",
	"res://scripts/track_generation/segment_port.gd",
	"res://scripts/track_generation/track_segment_definition.gd",
	"res://scripts/track_generation/segment_registry.gd",
	"res://scripts/track_generation/segment_course_layout.gd",
	"res://scripts/track_generation/segment_placement.gd",
	"res://scripts/track_generation/course_assembly.gd",
	"res://scripts/track_generation/route_clearance.gd",
	"res://scripts/track_generation/track_assembler.gd",
	"res://scripts/track_generation/traversal_probe.gd",
	"res://scripts/track_generation/traversal_checker.gd",
	"res://scripts/track_generation/traversal_rules.gd",
]
## R12: the order of the simulation folders (ARCHITECTURE section 3.1); a folder refers only to
## the folders before it. `track_generation` stands after `race` since task 03-segment-templates
## (docs/TECHNICAL_PLAN.md TD-060): the assembler builds a `RaceCourse`.
const SIMULATION_ORDER: PackedStringArray = [
	"core", "movement", "flow", "race", "track_generation",
]


## The scans read every simulation script character by character.
func get_timeout_msec() -> int:
	return 20000


func test_the_layer_table_equals_the_folder_table_of_the_architecture() -> void:
	var document: String = FileAccess.get_file_as_string(ARCHITECTURE)
	var from_document: Dictionary[String, String] = Scan.folder_table_layers(document)
	check_eq(from_document.size(), LAYERS.size(), "rows of ARCHITECTURE section 1.2")
	check_eq(Scan.table_differences(from_document, LAYERS), PackedStringArray(),
			"ARCHITECTURE section 1.2 against the layer table of this suite")


func test_section_2_1_of_the_architecture_names_the_same_folders() -> void:
	var document: String = FileAccess.get_file_as_string(ARCHITECTURE)
	var from_document: Dictionary[String, String] = Scan.layer_table_layers(document)
	check_eq(Scan.table_differences(from_document, LAYERS), PackedStringArray(),
			"ARCHITECTURE section 2.1 against the layer table of this suite")


func test_every_folder_under_scripts_is_in_the_layer_table() -> void:
	var folders: PackedStringArray = Scan.existing_folders(ROOT)
	for folder: String in ["benchmark", "boot", "core", "movement"]:
		check(folders.has(folder), "scripts/%s exists and was seen" % folder)
	check_eq(Scan.unlisted_folders(ROOT, LAYERS), PackedStringArray(),
			"folders and scripts under scripts/ that have no layer")
	for folder: String in LAYERS:
		check(Scan.LAYER_LETTERS.has(LAYERS[folder]), "scripts/%s has the layer %s"
				% [folder, LAYERS[folder]])


func test_no_simulation_script_breaks_r1_or_r2() -> void:
	var scripts: PackedStringArray = Scan.layer_scripts(ROOT, LAYERS, Scan.SIMULATION)
	check(scripts.size() >= 30, "simulation scripts that were scanned: %d" % scripts.size())
	for path: String in KNOWN_SIMULATION_SCRIPTS:
		check(scripts.has(path), "%s was scanned" % path)
	var autoloads: PackedStringArray = Scan.autoload_names(
			FileAccess.get_file_as_string(PROJECT_FILE))
	var findings: PackedStringArray = Scan.simulation_findings(ROOT, LAYERS, autoloads)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "findings of R1 and R2 in %d simulation scripts"
			% scripts.size())


func test_no_simulation_folder_refers_to_a_later_one() -> void:
	# R12, task 02-flow-meter-boost: scripts/flow refers to core and movement only, and race may
	# refer to flow.
	for folder: String in SIMULATION_ORDER:
		check_eq(LAYERS.get(folder, ""), Scan.SIMULATION,
				"scripts/%s is a simulation folder" % folder)
	var findings: PackedStringArray = Scan.order_findings(ROOT, SIMULATION_ORDER)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "findings of R12 in %s" % ", ".join(SIMULATION_ORDER))


func test_no_script_of_the_racer_visuals_writes_simulation_state() -> void:
	# Task 01-placeholder-racer-rig: animation follows the simulation and never the reverse.
	var fields: PackedStringArray = Scan.state_fields(ROOT, STATE_SCRIPTS)
	for field: String in ["s", "mode", "recovery", "recovery_ticks_left", "motion", "finished",
			"tick", "racers"]:
		check(fields.has(field), "%s is a field of the simulation state" % field)
	var scripts: PackedStringArray = Scan.script_paths(ROOT.path_join("scripts/racers"))
	for path: String in ["res://scripts/racers/racer_stand_in.gd",
			"res://scripts/racers/racer_visual.gd", "res://scripts/racers/racer_clip_selector.gd"]:
		check(scripts.has(path), "%s was scanned" % path)
	var findings: PackedStringArray = Scan.state_write_findings(ROOT, R6_FOLDERS, STATE_SCRIPTS)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "findings of R6 in %d scripts of scripts/racers" % scripts.size())


func test_no_script_of_the_audio_writes_simulation_state() -> void:
	# Task 02-flow-audio-cues: scripts/audio is a presentation folder (layer P of LAYERS) whose
	# scripts the R6 scan reads; the scan of every folder of R6_FOLDERS is the test above.
	check_eq(LAYERS.get("audio", ""), Scan.PRESENTATION, "scripts/audio is a presentation folder")
	check(R6_FOLDERS.has("audio"), "scripts/audio is scanned for writes of simulation state")
	var scripts: PackedStringArray = Scan.script_paths(ROOT.path_join("scripts/audio"))
	for path: String in ["res://scripts/audio/audio_manager.gd",
			"res://scripts/audio/audio_cue_router.gd", "res://scripts/audio/audio_voice_pool.gd",
			"res://scripts/audio/audio_cue_synth.gd", "res://scripts/audio/audio_cue_bank.gd",
			"res://scripts/audio/audio_cue.gd", "res://scripts/audio/audio_cue_set.gd"]:
		check(scripts.has(path), "%s was scanned" % path)
	var findings: PackedStringArray = Scan.state_write_findings(ROOT, ["audio"], STATE_SCRIPTS)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "findings of R6 in %d scripts of scripts/audio" % scripts.size())


func test_no_networking_script_breaks_r5() -> void:
	# No networking folder exists before Phase 05; the scan then reads nothing and passes.
	var scripts: PackedStringArray = Scan.layer_scripts(ROOT, LAYERS, Scan.NETWORK)
	var findings: PackedStringArray = Scan.network_findings(ROOT, LAYERS)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "findings of R5 in %d networking scripts" % scripts.size())


func test_nothing_refers_to_the_tools_layer_and_nothing_outside_names_a_debug_class() -> void:
	var findings: PackedStringArray = Scan.tools_findings(ROOT, LAYERS, R9_ALLOWED_PATHS)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "findings of R9")
	# The scan can only find a class whose declaration it has read.
	var classes: Dictionary[String, String] = Scan.raw_declared_classes(ROOT, LAYERS,
			[Scan.TOOLS])
	check_eq(classes.get("DebugTools", ""), "scripts/debug/debug_tools.gd", "class DebugTools")
	check_eq(classes.get("CollisionDisplay", ""), "scripts/debug/collision_display.gd",
			"class CollisionDisplay")
	check(classes.has("BenchStats"), "the classes of the other tools folders are read too")
	check(Scan.script_paths(ROOT.path_join(Scan.TESTS_FOLDER), [Scan.FIXTURES_FOLDER]).has(
			"res://tests/debug/test_collision_display.gd"), "the suites were read")
	# The exception of TD-014 is used: without it the path in the shell is the one finding.
	var without: PackedStringArray = Scan.tools_findings(ROOT, LAYERS)
	if check_eq(without.size(), 1, "findings without the exception: %s" % str(without)):
		check(without[0].begins_with("scripts/app/game_manager.gd:"), "script of that finding")
		check(without[0].ends_with(" R9: names a path under scenes/debug (tools)"),
				"that finding: %s" % without[0])


func test_the_project_declares_no_autoload() -> void:
	var names: PackedStringArray = Scan.autoload_names(
			FileAccess.get_file_as_string(PROJECT_FILE))
	check_eq(names, PackedStringArray(), "autoloads of project.godot (R10, TD-008)")


func test_no_script_changes_the_scene_through_the_scene_tree() -> void:
	var scripts: PackedStringArray = Scan.script_paths(ROOT.path_join("scripts"))
	for path: String in ["res://scripts/app/scene_transition_manager.gd",
			"res://scripts/app/game_manager.gd", "res://scripts/boot/boot.gd"]:
		check(scripts.has(path), "%s was scanned" % path)
	var findings: PackedStringArray = Scan.scene_change_findings(ROOT)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "scene changes through the scene tree in %d scripts (TD-008)"
			% scripts.size())


func test_the_classes_of_the_tools_folders_are_known_to_the_scan() -> void:
	# R1 can only find a class of another layer if the scan has read its declaration.
	var classes: Dictionary[String, String] = Scan.declared_classes(ROOT, LAYERS,
			[Scan.NETWORK, Scan.PRESENTATION, Scan.TOOLS])
	check_eq(classes.get("UserArgs", ""), "scripts/app/user_args.gd", "class UserArgs (KI-040)")
	check_eq(classes.get("BenchStats", ""), "scripts/benchmark/bench_stats.gd",
			"class BenchStats")
	for global_class: String in ["SimHash", "MotionState", "InputFrame"]:
		check(not classes.has(global_class), "%s is a simulation class" % global_class)
	var registered: Dictionary[String, String] = {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		registered[str(entry["class"])] = str(entry["path"]).trim_prefix(ROOT)
	for global_class: String in classes:
		check_eq(registered.get(global_class, "<not registered>"), classes[global_class],
				"the class cache agrees on %s" % global_class)
