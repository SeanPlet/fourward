extends SceneTree
## Tool of task 03-traversal-validation: runs `TraversalChecker` on the Phase 03 course and on each
## template alone at 60 and 120 ticks per second and at 12 and 18 m/s, and prints per run the rows,
## the start classes, the integrator steps, the problems and the time.
## `tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd`

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const SPEEDS: PackedFloat64Array = [12.0, 18.0]


func _init() -> void:
	var courses: Dictionary[String, RaceCourse] = {"course": Segments.course().course}
	for id: StringName in Segments.registry().ids():
		courses[String(id)] = Segments.alone(id).course
	var total_usec: int = 0
	var failures: int = 0
	for name: String in courses:
		for rate: int in Kit.RATES:
			for speed: float in SPEEDS:
				var begin: int = Time.get_ticks_usec()
				var checker: TraversalChecker = TraversalChecker.new(courses[name],
						Kit.load_movement(speed), Kit.load_simulation(rate))
				checker.check()
				var usec: int = Time.get_ticks_usec() - begin
				total_usec += usec
				failures += checker.problems.size()
				print("TRAVERSAL_COST course=%s rate=%d speed=%s rows=%d classes=%d steps=%d"
						% [name, rate, speed, checker.rows_checked, checker.classes_checked,
						checker.steps()] + " problems=%d msec=%.1f" % [checker.problems.size(),
						usec / 1000.0])
				for problem: String in checker.problems.slice(0, 6):
					print("TRAVERSAL_PROBLEM %s %d %s: %s" % [name, rate, speed, problem])
	print("TRAVERSAL_COST_SUMMARY problems=%d msec=%.1f" % [failures, total_usec / 1000.0])
	quit(0 if failures == 0 else 1)
