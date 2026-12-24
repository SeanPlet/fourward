extends "res://tests/harness/suite.gd"
## The layer rules R1, R2 and R5 of docs/ARCHITECTURE.md section 3, checked on the project by
## text scans (docs/TECHNICAL_PLAN.md TD-001, TD-013, TD-018 and TD-030). What each scan finds
## is shown on fixtures by tests/architecture/test_architecture_scan.gd.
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


func test_no_networking_script_breaks_r5() -> void:
	# No networking folder exists before Phase 05; the scan then reads nothing and passes.
	var scripts: PackedStringArray = Scan.layer_scripts(ROOT, LAYERS, Scan.NETWORK)
	var findings: PackedStringArray = Scan.network_findings(ROOT, LAYERS)
	for finding: String in findings:
		fail(finding)
	check_eq(findings.size(), 0, "findings of R5 in %d networking scripts" % scripts.size())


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
