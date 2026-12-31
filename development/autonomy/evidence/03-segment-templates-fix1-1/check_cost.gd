extends SceneTree
## Timing probe of task 03-segment-templates-fix1-1 (no part of the test suite; it writes nothing):
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/03-segment-templates-fix1-1/check_cost.gd
## What an assembly of the Phase 03 course and of each template alone costs, and how much of it is
## the clearance check of `RouteClearance` (the default test run has about 1 s of room under 60 s).

const Segments := preload("res://tests/track_generation/segment_kit.gd")

const REPEATS: int = 20
const CALLS: int = 2000


func _initialize() -> void:
	var layout: SegmentCourseLayout = Segments.layout()
	var registry: SegmentRegistry = Segments.registry()
	var course: RaceCourse = Segments.course().course
	var began: int = Time.get_ticks_usec()
	for repeat: int in REPEATS:
		TrackAssembler.assemble(layout, registry)
	_say("assemble the course", began, REPEATS)
	began = Time.get_ticks_usec()
	for repeat: int in REPEATS:
		RouteClearance.problems(course, layout.headroom_m)
	_say("RouteClearance.problems of the course", began, REPEATS)
	began = Time.get_ticks_usec()
	for repeat: int in REPEATS:
		course.problems()
	_say("RaceCourse.problems of the course", began, REPEATS)
	began = Time.get_ticks_usec()
	for repeat: int in REPEATS:
		course.build_proxies()
	_say("RaceCourse.build_proxies of the course", began, REPEATS)
	began = Time.get_ticks_usec()
	for call: int in CALLS:
		course.plan_at(0, 650.0)
	_say("plan_at(0, 650 m)", began, CALLS)
	began = Time.get_ticks_usec()
	for call: int in CALLS:
		course.plan_at(1, 100.0)
	_say("plan_at(1, 100 m)", began, CALLS)
	# The phases of the check on the course (the probe alone calls them one by one).
	var phases: PackedInt64Array = PackedInt64Array([0, 0, 0, 0, 0])
	var pairs: int = 0
	for repeat: int in REPEATS:
		var check: RouteClearance = RouteClearance.new()
		check._course = course
		check._headroom_m = layout.headroom_m
		var marks: PackedInt64Array = PackedInt64Array([Time.get_ticks_usec()])
		check._closure_problems()
		marks.append(Time.get_ticks_usec())
		check._measure()
		marks.append(Time.get_ticks_usec())
		check._pair_up()
		marks.append(Time.get_ticks_usec())
		check._surface_problems()
		marks.append(Time.get_ticks_usec())
		check._proxy_problems()
		marks.append(Time.get_ticks_usec())
		for phase: int in phases.size():
			phases[phase] += marks[phase + 1] - marks[phase]
		pairs = check._pairs.size() / 4
	print("CHECK_COST phases of the course usec_each: closure=%d measure=%d pair_up=%d surface=%d proxy=%d pairs=%d"
			% [phases[0] / REPEATS, phases[1] / REPEATS, phases[2] / REPEATS, phases[3] / REPEATS,
			phases[4] / REPEATS, pairs])
	var alone_usec: int = 0
	var check_usec: int = 0
	for id: StringName in registry.ids():
		began = Time.get_ticks_usec()
		for repeat: int in REPEATS:
			TrackAssembler.assemble_alone(id, layout, registry)
		alone_usec += Time.get_ticks_usec() - began
		var alone: RaceCourse = Segments.alone(id).course
		began = Time.get_ticks_usec()
		for repeat: int in REPEATS:
			RouteClearance.problems(alone, layout.headroom_m)
		check_usec += Time.get_ticks_usec() - began
	print("CHECK_COST what=assemble the eight templates alone usec_each_set=%d" % (alone_usec / REPEATS))
	print("CHECK_COST what=RouteClearance.problems of the eight usec_each_set=%d" % (check_usec / REPEATS))
	quit(0)


func _say(what: String, began: int, count: int) -> void:
	print("CHECK_COST what=%s usec_each=%.1f" % [what, float(Time.get_ticks_usec() - began) / float(count)])
