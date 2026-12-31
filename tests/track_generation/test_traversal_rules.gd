extends "res://tests/harness/suite.gd"
## Rules I3, I4, I5 and I6 of docs/plans/PHASE_03.md section 4.3 (task 03-traversal-validation)
## on the Phase 03 course and on each template alone, at 60 and 120 ticks per second and at 12 and
## 18 m/s: `TraversalRules` (window widths, rail entries, transfers, rail exits, clearances,
## technical connectors, anchors) with the reachability checker of the same configuration, the
## branch previews of rule I4, and every lane of every marked launch, which takes off without a
## press and lands without a hit (the run of the deck lanes that the safe-option check of task
## 03-segment-templates made with the pilot).

const Traversal := preload("res://tests/track_generation/traversal_kit.gd")
const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

## The rails, transfers and technical connectors of the course (docs/TRACK_SEGMENT_GUIDE.md
## section 8).
const COURSE_RAILS: int = 3
const COURSE_TRANSFERS: int = 1
const COURSE_TECHNICAL: int = 1

static var _rules: Dictionary[String, TraversalRules] = {}


func get_timeout_msec() -> int:
	return 30000


## Every configuration's rules after `check()`, by `Traversal.config_key`, made side by side once.
static func rules() -> Dictionary[String, TraversalRules]:
	if not _rules.is_empty():
		return _rules
	var checked: Dictionary[String, TraversalChecker] = Traversal.checked()
	var keys: PackedStringArray = PackedStringArray()
	var setups: Array[Array] = []
	var made: Array[Array] = []
	for name: String in Traversal.course_names():
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				var key: String = Traversal.config_key(name, rate, speed)
				keys.append(key)
				setups.append([Traversal.course_of(name), Kit.load_movement(speed),
						Kit.load_simulation(rate), checked[key]])
				made.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			var found: TraversalRules = TraversalRules.new(setups[index][0], setups[index][1],
					setups[index][2])
			found.check(setups[index][3])
			made[index].append(found), keys.size())
	for index: int in keys.size():
		_rules[keys[index]] = made[index][0]
	return _rules


func test_every_rule_holds_on_every_configuration() -> void:
	var all: Dictionary[String, TraversalRules] = rules()
	check_eq(all.size(), 36, "configurations")
	for key: String in all:
		for problem: String in all[key].problems:
			fail("%s: %s" % [key, problem])
		check_eq(all[key].problems.size(), 0, "problems of %s" % key)


func test_the_rails_transfers_connectors_and_gaps_of_the_course_are_checked() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Traversal.SPEEDS:
			var key: String = Traversal.config_key(Traversal.COURSE, rate, speed)
			var counts: Dictionary[String, int] = {}
			for fact: Dictionary in rules()[key].facts:
				var kind: String = "%s %s" % [fact["rule"], fact["kind"]]
				counts[kind] = int(counts.get(kind, 0)) + 1
				if kind == "I5 entry":
					check(bool(fact["reached"]), "%s reached by a jump, %s" % [fact["name"], key])
				if kind == "I5 transfer":
					check_eq(fact["outcomes"], PackedStringArray(["transferred", "transferred",
							"missed", "missed"]), "%s, first and last tick inside and the ticks "
							% fact["name"] + "beside the window, %s" % key)
				if kind == "I5 exit":
					check(String(fact["outcome"]) in ["lands", "falls"], "%s %s, %s"
							% [fact["name"], fact["outcome"], key])
				if kind == "I5 technical":
					check(bool(fact["alternative"]), "%s has a baseline alternative, %s"
							% [fact["name"], key])
			check_eq(int(counts.get("I5 entry", 0)), COURSE_RAILS, "rail entries of %s" % key)
			check_eq(int(counts.get("I5 exit", 0)), COURSE_RAILS, "rail exits of %s" % key)
			check_eq(int(counts.get("I5 clearance", 0)), COURSE_RAILS, "clearances of %s" % key)
			check_eq(int(counts.get("I5 transfer", 0)), COURSE_TRANSFERS, "transfers of %s" % key)
			check_eq(int(counts.get("I5 technical", 0)), COURSE_TECHNICAL,
					"technical connectors of %s" % key)
			check(int(counts.get("I6 gap", 0)) > 0, "gaps served by an anchor, %s" % key)
			for kind: String in ["perfect", "trick", "landing", "transition", "transfer"]:
				var widths: int = 0
				for fact: Dictionary in rules()[key].facts:
					if String(fact["kind"]) == kind and int(fact.get("ticks", 0)) >= 1:
						widths += 1
				check(widths > 0, "the %s window is at least one tick wide, %s" % [kind, key])


func test_every_fork_preview_holds_rule_i4_on_the_course_and_every_template_alone() -> void:
	var movement: MovementConfig = Kit.load_movement()
	var assemblies: Dictionary[String, CourseAssembly] = {Traversal.COURSE: Segments.course()}
	for id: StringName in Segments.registry().ids():
		assemblies[String(id)] = Segments.alone(id)
	var previews: int = 0
	for name: String in assemblies:
		var assembly: CourseAssembly = assemblies[name]
		previews += assembly.previews.size()
		check_eq(assembly.preview_problems(movement.speed_cap_mps, movement.lane_change_seconds),
				PackedStringArray(), "rule I4 of the previews of %s" % name)
	check(previews >= 2 * 2, "previews checked: %d" % previews)


func test_every_lane_of_every_launch_takes_off_without_a_press_and_lands_without_a_hit() -> void:
	var lanes: int = 0
	for name: String in Traversal.course_names():
		for rate: int in Kit.RATES:
			for speed: float in Traversal.SPEEDS:
				var key: String = Traversal.config_key(name, rate, speed)
				var probe: TraversalProbe = rules()[key].get_probe()
				var simulation: SimulationConfig = Kit.load_simulation(rate)
				var flow: FlowConfig = FlowConfig.new()
				for launch: LaunchOpportunity in probe.launches:
					for lane: int in launch.ramp.lanes:
						lanes += 1
						var note: String = "launch %d in lane %d, %s" % [launch.ramp.id, lane, key]
						var flight: PackedInt32Array = _fly(probe, launch, lane)
						if not check_eq(flight.size(), 2, "take-off and landing, %s" % note):
							continue
						var trick_end: int = (flight[0]
								+ simulation.seconds_to_ticks(launch.trick_offset_seconds)
								+ simulation.seconds_to_ticks(flow.trick_window_seconds))
						check(trick_end <= flight[1], "the trick window ends at tick %d, no later "
								% trick_end + "than the landing at tick %d, %s" % [flight[1], note])
	# The deck of the marked drop of R04: three lanes, on the course and alone, in four
	# configurations each.
	check_eq(lanes, 3 * 2 * 4, "launch lanes flown")


## The ticks of the take-off and of the landing of a racer that runs over the ramp of `launch` in
## `lane` without a press; fewer if it does not take off, does not land, or is harmed.
func _fly(probe: TraversalProbe, launch: LaunchOpportunity, lane: int) -> PackedInt32Array:
	var ramp: LaunchRamp = launch.ramp
	var racer: TraversalProbe.Racer = probe.free_racer(ramp.route_id, lane,
			maxf(0.0, ramp.start_s - 2.0), probe.params.base_speed)
	var found: PackedInt32Array = PackedInt32Array()
	var limit: int = ceili((launch.landing_end_s + 4.0 - racer.motion.s) / probe.travel()) * 2
	for tick: int in limit:
		var events: int = probe.step(racer, 0)
		if (events & TraversalProbe.HARM) != 0:
			return PackedInt32Array()
		if (events & MovementIntegrator.LAUNCHED) != 0 and found.is_empty():
			found.append(tick)
		elif (events & MovementIntegrator.LANDED) != 0 and found.size() == 1:
			found.append(tick)
		if found.size() == 2 and racer.motion.s > launch.landing_end_s:
			return found
	return found
