extends SceneTree
## Headless cost of one race set-up on the greybox course, and of its parts (task
## 03-segment-templates, docs/TESTING_GUIDE.md section 5: the default run makes several hundred
## set-ups):
##   tools/dev/godot --headless -s res://tests/race/setup_cost.gd
## Prints `SETUP_COST part=<name> usec_median=<n> runs=<n>` for the whole set-up
## (`RaceSimulation.setup`), for `RaceSetup.problems`, `RaceCourse.problems`,
## `RaceCourse.build_proxies` and `HazardField.new`. HEADLESS EDITOR-BINARY NUMBERS, NOT FRAME
## TIMES: they say where the time of a set-up goes in the test run, nothing else.

const Kit := preload("res://tests/race/race_kit.gd")

const RUNS: int = 200
const RATE: int = 60


func _initialize() -> void:
	var race_setup: RaceSetup = Kit.make_setup(RATE, PackedInt32Array([0]))
	var course: RaceCourse = race_setup.course
	var proxies: Array[CollisionProxy] = course.build_proxies()
	print("SETUP_COST_COURSE id=%s proxies=%d anchors=%d rows=%d opportunities=%d problems=%d" % [
			course.course_id, proxies.size(), course.anchors.size(), course.row_s.size(),
			course.opportunity_set.opportunities.size() if course.opportunity_set != null else 0,
			race_setup.problems().size()])
	_time("setup", func() -> void: Kit.make_race(race_setup))
	_time("setup_problems", func() -> void: race_setup.problems())
	_time("course_problems", func() -> void: course.problems())
	_time("build_proxies", func() -> void: course.build_proxies())
	_time("hazard_field", func() -> void: HazardField.new(proxies, race_setup.config))
	_time("make_setup", func() -> void: Kit.make_setup(RATE, PackedInt32Array([0])))
	quit(0)


func _time(part: String, work: Callable) -> void:
	var samples: PackedInt64Array = PackedInt64Array()
	for run: int in RUNS:
		var began: int = Time.get_ticks_usec()
		work.call()
		samples.append(Time.get_ticks_usec() - began)
	samples.sort()
	print("SETUP_COST part=%s usec_median=%d min=%d max=%d runs=%d" % [part,
			samples[samples.size() >> 1], samples[0], samples[samples.size() - 1], RUNS])
