extends "res://tests/harness/suite.gd"
## The traversal corridor of task 03-phase03-performance (docs/BENCHMARKING.md section 16.15): the
## preset `stress_traversal` has every count of `stress_flow` and names the traversal race, whose
## course is the stress course with the traversal items of Phase 03 (route 0 unchanged) and whose
## four scripts are the recorded runs of tests/benchmark/record_stress_traversal.gd; the check of
## the traversal items (`BenchTraversalCheck`) judges only what the switches of a run turn on; a
## corridor on the traversal course counts what Phase 03 adds (`phase03_additions`). The race
## itself (clean finishes, the split, grinds, transfers, drafts, the effects at their caps) is
## checked by the recorder and, per run, by `phase03_check` in every judged run of the campaign.

const FOLDER: String = "res://resources/maps/stress_traversal/"
const COURSE_PATH: String = FOLDER + "stress_traversal_course.tres"
const STRESS_COURSE_PATH: String = "res://resources/maps/stress_corridor_course.tres"
const EFFECTS_PATH: String = "res://resources/benchmark/stress_traversal_effects.tres"
const FLOW_EFFECTS_PATH: String = "res://resources/benchmark/stress_racer_effects.tres"
const SWITCHES: PackedStringArray = [
	"track", "simulation", "racers", "flow_effects", "hud", "audio",
]
## Route 0 of the traversal course is the stress course in these fields.
const ROUTE_0_FIELDS: PackedStringArray = [
	"lane_count", "lane_width_m", "route_length_m", "finish_s", "checkpoints", "start_lanes",
	"shape_keys", "row_s", "row_cells",
]
const SEED: int = 20261222
const FRAME_SECONDS: float = 1.0 / 60.0

var _owned: Array[Node] = []


func tear_down() -> void:
	for node: Node in _owned:
		if is_instance_valid(node):
			node.free()
	_owned.clear()


func test_the_traversal_preset_and_race_add_only_the_traversal_items() -> void:
	var traversal: BenchPreset = BenchPreset.load_named("stress_traversal")
	var flow: BenchPreset = BenchPreset.load_named("stress_flow")
	if not check_not_null(traversal, "the preset stress_traversal loads"):
		return
	check(traversal.is_stress() and traversal.flow_effects and traversal.audio_cues,
			"a stress preset with the FLOW effects and the cues on by default")
	var view: Dictionary = traversal.describe()
	var flow_view: Dictionary = flow.describe()
	var differing: PackedStringArray = PackedStringArray()
	for key: String in flow_view:
		if view.get(key) != flow_view[key]:
			differing.append(key)
	check_eq(differing, PackedStringArray(["name", "race_path"]),
			"every count of stress_flow; only the name and the race differ")
	var race: BenchStressRace = BenchStressRace.load_from(traversal.race_path)
	var flow_race: BenchStressRace = BenchStressRace.load_from(flow.race_path)
	if not check_not_null(race, "the traversal race loads"):
		return
	check_eq(race.problems(), PackedStringArray(), "the traversal race has no problem")
	check_eq([race.flow.resource_path, race.movement.resource_path,
			race.simulation.resource_path, race.local_slot], [flow_race.flow.resource_path,
			flow_race.movement.resource_path, flow_race.simulation.resource_path,
			flow_race.local_slot], "the tunables and the local racer of the FLOW race")
	check_eq(race.course.resource_path, COURSE_PATH, "the traversal course")
	var ids: PackedStringArray = PackedStringArray()
	for recording: RaceInputScript in race.scripts:
		ids.append(str(recording.script_id))
		check_eq(recording.course_id, race.course.course_id,
				"%s was recorded on the course" % recording.script_id)
	check_eq(ids, PackedStringArray(["stress_traversal_0", "stress_traversal_1",
			"stress_traversal_2", "stress_traversal_3"]), "the four traversal scripts")
	check_eq(race.slots(), PackedInt32Array([0, 1, 2, 3]), "slots 0 to 3")
	check_eq(race.previews.size(), 1, "one branch preview")
	if not race.previews.is_empty():
		check_eq(race.previews[0].connector, 0, "the preview of the fork")
	# The effects: the benchmark effects of the FLOW race with a faster grind-spark clock only,
	# so that the pool of each racer fills (the caps stay).
	var effects: RacerEffectsConfig = race.effects_config()
	check_eq(effects.resource_path, EFFECTS_PATH, "the traversal effects")
	check_eq(_differing(load(FLOW_EFFECTS_PATH) as RacerEffectsConfig, effects),
			PackedStringArray(["grind_spark_rate_hz"]), "only the grind-spark clock differs")
	check_eq(effects.problems(), PackedStringArray(), "the traversal effects are valid")
	check(effects.grind_spark_rate_hz * effects.spark_seconds >= float(effects.grind_spark_cap),
			"the grind sparks can fill their cap")
	_check_course(race.course)


func test_the_check_judges_only_what_the_switches_of_the_run_turn_on() -> void:
	var slots: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
	var idle: Dictionary = _check_of(slots, []).record({}, 3)
	check(bool(idle["holds"]), "no switch: nothing applies, so the check holds")
	check_eq(_applying(idle), PackedStringArray(), "no item applies without a switch")
	var empty: Dictionary = _check_of(slots, SWITCHES).record({}, 3)
	check_eq(_applying(empty).size(), (empty["items"] as Dictionary).size(),
			"every item applies with every switch")
	check(not bool(empty["holds"]), "an interval that showed nothing does not hold")
	for key: String in empty["items"]:
		check(not bool(empty["items"][key]["holds"]), "%s does not hold on nothing" % key)
	check_eq(_applying(_check_of(slots, ["track"]).record({}, 3)),
			PackedStringArray(["pieces_in_view"]), "the track alone: the pieces in view")
	check_eq(_applying(_check_of(slots, ["track", "simulation", "audio"]).record({}, 3)),
			PackedStringArray(["pieces_in_view", "preview_arrows_in_view", "route_split",
			"four_grinding", "cues"]), "the arrows need the race; the cues the race and the audio")
	check_eq(_applying(_check_of(slots, ["racers", "flow_effects", "hud"]).record({}, 3)),
			PackedStringArray(), "the lean, the effects and the HUD items need the race")
	check_eq(_applying(_check_of(slots, ["simulation", "racers", "flow_effects", "hud"]).record(
			{}, 3)), PackedStringArray(["route_split", "four_grinding", "lean", "effects_at_cap",
			"callouts", "draft_indicator"]), "with the race, the racers, the effects and the HUD")
	# The race alone: two and two on the routes, all four grinding, and a grind and a transfer of
	# every racer in the interval.
	var race: BenchTraversalCheck = _check_of(slots, ["simulation"])
	var none: Array[RacerVisual] = []
	race.observe_frame(_state([0, 0, 0, 1], true), none, null, null, null, null, 0)
	race.observe_frame(_state([0, 1, 0, 1], false), none, null, null, null, null, 0)
	for slot: int in slots:
		race.observe_event(_event(slot, RaceEvents.GRIND_STARTED))
		if slot != 2:
			race.observe_event(_event(slot, RaceEvents.TRANSFER_STARTED))
	var partial: Dictionary = race.record({}, 3)
	check(bool(partial["items"]["route_split"]["holds"]), "two and two in the second frame")
	check_eq(partial["items"]["route_split"]["seen"]["measured_frames_two_and_two"], 1,
			"one frame of two and two")
	check(not bool(partial["items"]["four_grinding"]["holds"]),
			"racer 2 made no transfer, so the grinding item does not hold")
	race.observe_event(_event(2, RaceEvents.TRANSFER_STARTED))
	race.observe_event(_event(7, RaceEvents.TRANSFER_STARTED))
	var whole: Dictionary = race.record({}, 3)
	check(bool(whole["items"]["four_grinding"]["holds"]) and bool(whole["holds"]),
			"all four grinding in a frame and every racer grinding and transferring")
	check_eq(whole["measured_frames"], 2, "two measured frames")
	check_eq(whole["items"]["route_split"]["seen"]["routes_per_slot"], {0: [0], 1: [0, 1],
			2: [0], 3: [1]}, "the routes of each racer")
	# The effects: every part at its cap in a measured frame, or the item does not hold.
	var effects: BenchTraversalCheck = _check_of(slots, ["simulation", "flow_effects"])
	var parts: Dictionary = {"A": {"at_cap": true, "measured_frames_at_cap_all_racers": 3},
			"B": {"at_cap": true, "measured_frames_at_cap_all_racers": 0}}
	check(not bool(effects.record(parts, 3)["items"]["effects_at_cap"]["holds"]),
			"a part never at its cap in a measured frame")
	parts["B"]["measured_frames_at_cap_all_racers"] = 1
	check(bool(effects.record(parts, 3)["items"]["effects_at_cap"]["holds"]), "every part at cap")
	# The cues: only those of Phase 03 are counted, and one of them alone does not hold.
	var heard: BenchTraversalCheck = _check_of(slots, ["simulation", "audio"])
	heard.observe_cue(&"rail_transfer")
	heard.observe_cue(&"boost_start")
	var cues: Dictionary = heard.record({}, 3)["items"]["cues"]
	var played: Dictionary = cues["seen"]["played_in_measured_interval"]
	check_eq(played.keys(), Array(BenchTraversalCheck.CUES), "the cues of Phase 03 are counted")
	check_eq(played["rail_transfer"], 1, "the transfer cue played once")
	check(not bool(cues["holds"]), "one cue of the five does not hold")


func test_a_box_is_in_view_unless_it_lies_outside_one_plane_of_the_frustum() -> void:
	# A box-shaped view: |x| <= 1, |y| <= 1, -10 <= z <= -1, a point inside at z = -5.
	var outward: Array[Plane] = [Plane(Vector3.RIGHT, 1.0), Plane(Vector3.LEFT, 1.0),
			Plane(Vector3.UP, 1.0), Plane(Vector3.DOWN, 1.0), Plane(Vector3.BACK, -1.0),
			Plane(Vector3.FORWARD, 10.0)]
	var inward: Array[Plane] = []
	for plane: Plane in outward:
		inward.append(Plane(-plane.normal, -plane.d))
	var inside: Vector3 = Vector3(0.0, 0.0, -5.0)
	var cases: Array = [
		[AABB(Vector3(-0.5, -0.5, -5.5), Vector3.ONE), true, "inside"],
		[AABB(Vector3(0.5, -0.5, -5.5), Vector3.ONE), true, "across a side"],
		[AABB(Vector3(-20.0, -20.0, -20.0), Vector3(40.0, 40.0, 40.0)), true, "around the view"],
		[AABB(Vector3(2.0, -0.5, -5.5), Vector3.ONE), false, "beside the view"],
		[AABB(Vector3(-0.5, -0.5, 0.0), Vector3(1.0, 1.0, 0.5)), false, "behind the camera"],
		[AABB(Vector3(-0.5, -0.5, -30.0), Vector3.ONE), false, "beyond the far plane"],
	]
	for row: Array in cases:
		var box: AABB = row[0]
		check_eq(BenchTraversalCheck.box_in_view(outward, inside, box), row[1],
				"a box %s (planes facing out)" % row[2])
		check_eq(BenchTraversalCheck.box_in_view(inward, inside, box), row[1],
				"a box %s (planes facing in)" % row[2])


func test_a_traversal_corridor_counts_what_phase_03_adds() -> void:
	var corridor: BenchStressCorridor = BenchStressCorridor.new()
	corridor.simulation_enabled = true
	corridor.hud_enabled = true
	corridor.flow_effects_enabled = true
	corridor.audio_enabled = false
	scene_tree().root.add_child(corridor)
	_owned.append(corridor)
	corridor.build(BenchPreset.load_named("stress_traversal"), PackedStringArray(["track",
			"racers"]), 1.0, SEED)
	corridor.advance_to(FRAME_SECONDS)
	var record: Dictionary = corridor.extra_record()
	check(corridor.stress_actors.is_traversal(), "a course with rails and a branch")
	var additions: Dictionary = record["phase03_additions"]
	check(bool(additions["colliders_matched"]), "one camera collider per solid piece")
	check_eq(additions["route_pieces"]["nodes"], BenchTraversalCheck.REQUIRED_BATCHES.size(),
			"one node per batch of the traversal items: %s" % str(additions["route_pieces"]))
	check_eq(additions["preview_arrows"]["nodes"], 5, "an arrow per lane of the fork's route")
	check_eq(additions["hud_draft_indicator"]["nodes"],
			BenchCensus.count(corridor.stress_actors.hud.get_draft_indicator())["nodes"],
			"the draft indicator of the HUD")
	var grind_cap: int = corridor.race.effects_config().grind_spark_cap
	check_eq(additions["grind_spark_instances"], 4 * grind_cap,
			"the grind sparks of four racers at their cap")
	var rows: PackedStringArray = ["route_pieces", "preview_arrows", "hud_draft_indicator",
			"traversal_colliders"]
	for row: String in ["nodes", "mesh_surfaces", "collision_shapes"]:
		var sum: int = 0
		for part: String in rows:
			sum += int(additions[part][row])
		check_eq(additions["total"][row], sum, "the total of %s is the sum of its parts" % row)
	check_eq(int(additions["traversal_colliders"]["collision_shapes"])
			+ int(additions["route_0_colliders"]["collision_shapes"]),
			additions["camera_colliders"]["collision_shapes"],
			"the colliders of the track are those of the traversal items and of route 0")
	check(int(additions["traversal_colliders"]["collision_shapes"]) > 0
			and int(additions["scene_new"]["distinct_materials"]) > 0,
			"the supports and the deck collide, the items have materials of their own")
	var judged: Dictionary = record["phase03_check"]
	check_eq(_applying(judged), PackedStringArray(["pieces_in_view", "preview_arrows_in_view",
			"route_split", "four_grinding", "lean", "effects_at_cap", "callouts",
			"draft_indicator"]), "without the audio every item but the cues applies")


func _check_course(course: RaceCourse) -> void:
	var stress: RaceCourse = load(STRESS_COURSE_PATH) as RaceCourse
	for field: String in ROUTE_0_FIELDS:
		check_eq(course.get(field), stress.get(field), "route 0 keeps %s" % field)
	check(course.course_id != stress.course_id, "a course id of its own")
	check_eq(course.opportunity_set.course_id, course.course_id, "its own opportunity set")
	if not check_eq(course.routes.size(), 1, "one branch"):
		return
	var branch: CourseRoute = course.routes[0]
	check_eq(branch.lane_count, 3, "three lanes: dividers at the fork and the merge")
	var highest: float = 0.0
	for height: float in branch.elevation_m:
		highest = maxf(highest, height)
	check_near(highest, 3.6, 0.0001, "the branch rises to 3.6 m on supports")
	var turns: bool = false
	for heading: float in branch.centerline_heading_deg:
		turns = turns or absf(heading) > 0.0
	check(turns, "the branch curves")
	if not check_eq(course.connectors.size(), 2, "a fork and a merge"):
		return
	var fork: RouteConnector = course.connectors[0]
	var merge: RouteConnector = course.connectors[1]
	check_eq([fork.kind, fork.technical, fork.from_route, fork.to_route, fork.from_lanes,
			fork.to_lanes], [RouteConnector.Kind.FORK, true, 0, 1, PackedInt32Array([1, 2, 3]),
			PackedInt32Array([0, 1, 2])], "a technical fork of three lanes into the branch")
	check_eq([merge.kind, merge.from_route, merge.to_route, merge.from_lanes, merge.to_lanes],
			[RouteConnector.Kind.MERGE, 1, 0, PackedInt32Array([0, 1, 2]),
			PackedInt32Array([1, 2, 3])], "the merge back into the same lanes")
	var rails_per_route: Dictionary = {}
	var rail_routes: Dictionary = {}
	for rail: GrindRail in course.rails:
		rails_per_route[rail.route_id] = int(rails_per_route.get(rail.route_id, 0)) + 1
		rail_routes[rail.id] = rail.route_id
	check_eq(rails_per_route, {0: 2, 1: 2}, "two rails on each route")
	var transfers_per_route: Dictionary = {}
	for transfer: RailTransfer in course.rail_transfers:
		var route: int = int(rail_routes.get(transfer.from_rail_id, -1))
		transfers_per_route[route] = int(transfers_per_route.get(route, 0)) + 1
	check_eq(transfers_per_route, {0: 2, 1: 1}, "two transfers on route 0, one on the branch")


func _check_of(slots: PackedInt32Array, on: Array) -> BenchTraversalCheck:
	var switches: Dictionary = {}
	for name_of: String in SWITCHES:
		switches[name_of] = on.has(name_of)
	var judged: BenchTraversalCheck = BenchTraversalCheck.new()
	judged.configure(slots, switches)
	return judged


## The items of a check record that apply, in the order of the record.
func _applying(record: Dictionary) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for key: String in record["items"]:
		if bool(record["items"][key]["applies"]):
			found.append(key)
	return found


## A state of four racers (slots 0 to 3) on the given routes, all grinding or all on the ground.
func _state(routes: Array, grinding: bool) -> RaceState:
	var state: RaceState = RaceState.new()
	for slot: int in routes.size():
		var racer: RacerState = RacerState.new()
		racer.slot = slot
		racer.motion.route_id = int(routes[slot])
		racer.motion.mode = MotionState.Mode.GRINDING if grinding else MotionState.Mode.GROUNDED
		state.racers.append(racer)
	return state


func _event(slot: int, type: StringName) -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.actor_slot = slot
	event.type = type
	return event


## The stored script variables whose values differ between two resources of one class.
static func _differing(first: Resource, second: Resource) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for property: Dictionary in first.get_property_list():
		var usage: int = int(property["usage"])
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE == 0 or usage & PROPERTY_USAGE_STORAGE == 0:
			continue
		var key: String = property["name"]
		if first.get(key) != second.get(key):
			found.append(key)
	return found
