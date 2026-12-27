extends "res://tests/harness/suite.gd"
## The holder of the data files of a run (tests/harness/data_hold.gd, task 03-test-time-budget):
## it finds the data files and scenes, holds them so that a `load` returns the held instance,
## finds a held file that was changed in place, and a run that holds files says so in its
## `TESTS_HELD` line and fails for a file that changed.

const DataHold := preload("res://tests/harness/data_hold.gd")
const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")

const CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const HUD_SCENE_PATH: String = "res://scenes/ui/race_hud.tscn"
const PASSING_FIXTURE: String = "res://tests/harness/fixtures/fixture_passing.gd"
const CHANGING_FIXTURE: String = "res://tests/harness/fixtures/fixture_changes_held_file.gd"


func test_the_files_are_the_data_files_and_scenes_of_the_project() -> void:
	var found: PackedStringArray = DataHold.find_files()
	check(found.has(CONFIG_PATH) and found.has(COURSE_PATH) and found.has(HUD_SCENE_PATH),
			"the course, a tunable file and the HUD scene are held: %d files" % found.size())
	for path: String in found:
		check(DataHold.EXTENSIONS.has(path.get_extension()), "%s is a data file or a scene" % path)
		check(path.begins_with(DataHold.ROOTS[0]) or path.begins_with(DataHold.ROOTS[1]),
				"%s lies below a held folder" % path)
	var sorted: PackedStringArray = found.duplicate()
	sorted.sort()
	check_eq(found, sorted, "the files in their order")
	check_eq(DataHold.find_files(["res://no_such_folder"]).size(), 0, "files of a missing folder")


func test_a_held_file_is_the_instance_that_every_load_returns() -> void:
	var holder: DataHold = DataHold.new()
	var missing: PackedStringArray = holder.hold(PackedStringArray([CONFIG_PATH, HUD_SCENE_PATH]))
	check_eq(missing, PackedStringArray(), "files that did not load")
	check_eq(holder.held_count(), 2, "files held")
	check(load(CONFIG_PATH) == load(CONFIG_PATH), "two loads of a held file give one instance")
	check_eq(holder.changed_paths(), PackedStringArray(), "nothing changed")
	holder.release()
	check_eq(holder.held_count(), 0, "files held after the release")


func test_a_change_in_place_is_found_and_a_change_undone_is_not() -> void:
	var holder: DataHold = DataHold.new()
	holder.hold(PackedStringArray([CONFIG_PATH, COURSE_PATH]))
	var config: SimulationConfig = load(CONFIG_PATH) as SimulationConfig
	var course: RaceCourse = load(COURSE_PATH) as RaceCourse
	var rate: int = config.ticks_per_second
	var limit: float = course.time_limit_seconds
	# Changed and put back in this test, before anything else can load the files.
	config.ticks_per_second = rate + 1
	check_eq(holder.changed_paths(), PackedStringArray([CONFIG_PATH]), "a changed value")
	config.ticks_per_second = rate
	check_eq(holder.changed_paths(), PackedStringArray(), "the value put back")
	course.time_limit_seconds = limit + 1.0
	check_eq(holder.changed_paths(), PackedStringArray([COURSE_PATH]), "a changed course")
	course.time_limit_seconds = limit
	var shape: CollisionProxy = course.shapes[0] as CollisionProxy
	var height: float = shape.height_max
	shape.height_max = height + 1.0
	check_eq(holder.changed_paths(), PackedStringArray([COURSE_PATH]),
			"a changed resource inside the course")
	shape.height_max = height
	check_eq(holder.changed_paths(), PackedStringArray(), "everything put back")
	holder.release()


func test_a_run_that_holds_files_prints_them_and_fails_for_a_changed_one() -> void:
	var runner: Runner = Runner.new(scene_tree())
	runner.quiet = true
	runner.drain_frames = 0
	runner.hold_paths = PackedStringArray([CONFIG_PATH])
	var report: Report = await runner.run([PASSING_FIXTURE])
	check(runner.lines.has("TESTS_HELD files=1 changed=0"), "the line of the held files")
	check_eq(report.exit_code(), 0, "exit code of a run that changed nothing")
	var plain: Runner = Runner.new(scene_tree())
	plain.quiet = true
	plain.drain_frames = 0
	await plain.run([PASSING_FIXTURE])
	for line: String in plain.lines:
		check(not line.begins_with("TESTS_HELD"), "a run without files to hold prints no such line")
	# A test that changes a held file in place fails the run; this test holds the instance and
	# puts the value back as soon as that run is over.
	var config: SimulationConfig = load(CONFIG_PATH) as SimulationConfig
	var rate: int = config.ticks_per_second
	var changing: Runner = Runner.new(scene_tree())
	changing.quiet = true
	changing.drain_frames = 0
	changing.hold_paths = PackedStringArray([CONFIG_PATH])
	var failed: Report = await changing.run([CHANGING_FIXTURE])
	var changed_rate: int = config.ticks_per_second
	config.ticks_per_second = rate
	check_eq(changed_rate, rate + 1, "the fixture changed the held instance")
	check(changing.lines.has("TESTS_HELD files=1 changed=1"), "the line of the held files")
	check_eq(failed.run_problems, PackedStringArray([
			"the held data file %s was changed in place during the run" % CONFIG_PATH]),
			"the problem of the run")
	check_eq(failed.exit_code(), 1, "exit code of a run that changed a held file")
