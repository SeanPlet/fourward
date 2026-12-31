extends "res://tests/harness/suite.gd"
## The eight segment templates of Phase 03 as data, and the registry that holds them (task
## `03-segment-templates`; 03 "Segment data and assembly"; docs/plans/PHASE_03.md section 4.6;
## docs/TRACK_SEGMENT_GUIDE.md sections 3 to 5): each file loads as a `TrackSegmentDefinition` with
## the id of 03 and the role of the plan, the files hold exactly what the authoring table
## tests/track_generation/segment_table.gd builds, and the registry refuses an id that stands
## twice and a neighbour that it does not hold, each with its named reason.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Table := Segments.Table

## Id: the name of 03, the district of 03, the difficulty and the branches of its tracks.
const TEMPLATES: Dictionary[StringName, Array] = {
	&"S01": ["Start platform", &"station", 1, [&"main"]],
	&"U05": ["S-curve", &"railway", 2, [&"main"]],
	&"U06": ["Viaduct split", &"railway", 3, [&"main", &"elevated"]],
	&"R02": ["Rail entry", &"rooftop", 3, [&"main", &"elevated"]],
	&"R03": ["Rail transfer", &"rooftop", 4, [&"main", &"elevated"]],
	&"R04": ["Drop and roll", &"rooftop", 4, [&"main", &"elevated"]],
	&"F01": ["Skyline fork", &"finale", 4, [&"main", &"shortcut"]],
	&"F02": ["Finish straight", &"finale", 2, [&"main"]],
}
## 01 "Powerstep": a chain breaks after this many seconds without a qualified transition.
const CHAIN_GAP_SECONDS: float = 1.8


func template(id: StringName) -> TrackSegmentDefinition:
	return load(Table.SEGMENT_FOLDER + Table.FILES[id]) as TrackSegmentDefinition


func test_the_eight_files_load_with_the_ids_names_and_districts_of_03() -> void:
	check_eq(Table.FILES.size(), 8, "templates of plan section 4.6")
	check_eq(Table.FILES.keys(), TEMPLATES.keys(), "the ids, in the district order of 03")
	var files: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(Table.SEGMENT_FOLDER):
		if file.ends_with(".tres") and file != Table.REGISTRY_PATH.get_file():
			files.append(file)
	check_eq(files.size(), 8, "template files under %s: %s" % [Table.SEGMENT_FOLDER, files])
	var movement: MovementConfig = Segments.Kit.load_movement()
	for id: StringName in TEMPLATES:
		var expected: Array = TEMPLATES[id]
		var definition: TrackSegmentDefinition = template(id)
		if not check_not_null(definition, "%s is a TrackSegmentDefinition" % Table.FILES[id]):
			continue
		check_eq(definition.id, id, "the id of %s" % Table.FILES[id])
		check_eq(definition.title, expected[0], "the name of %s in 03" % id)
		check_eq(definition.district, expected[1], "the district of %s" % id)
		check_eq(definition.difficulty, expected[2], "the difficulty of %s" % id)
		var branches: Array[StringName] = []
		for track: SegmentTrack in definition.tracks:
			branches.append(track.branch)
		check_eq(branches, expected[3], "the routes of %s" % id)
		check_eq(definition.scene_path, "", "the scene of %s stays empty in Phase 03" % id)
		check_eq(definition.problems(Table.LANE_WIDTH_M), PackedStringArray(),
				"problems of %s" % id)
		check_eq(definition.main_track().lane_count, 5, "lanes of the main route in %s" % id)
		check_eq(definition.length_m, definition.main_track().length_m, "length of %s" % id)
		check_near(definition.traversal_seconds, definition.length_m / movement.base_speed_mps,
				0.000001, "the traversal time of %s at the base speed" % id)
		check_eq(definition.max_supported_speed_mps, movement.speed_cap_mps,
				"the supported speed of %s is the speed cap" % id)
		check_eq(definition.validated_speeds_mps, PackedFloat64Array([movement.base_speed_mps,
				movement.speed_cap_mps]), "the validated speeds of %s" % id)
		check_eq(definition.validated_tick_rates, Segments.Kit.RATES,
				"the validated tick rates of %s" % id)
		check_eq(definition.validation_version, Table.VALIDATION_VERSION,
				"the validation version of %s" % id)
		check(definition.collision_bounds.size.z >= definition.length_m * 0.85,
				"the bounds of %s span its length: %s" % [id, definition.collision_bounds])
		check(not definition.anchors.is_empty(), "%s has a recovery anchor" % id)
		var seen: Dictionary[int, bool] = {}
		for local_id: int in definition.local_ids():
			check(local_id >= 1 and local_id < TrackSegmentDefinition.LOCAL_ID_LIMIT
					and not seen.has(local_id), "the local id %d of %s stands once"
					% [local_id, id])
			seen[local_id] = true


func test_the_station_and_railway_templates_have_the_roles_of_the_plan() -> void:
	# S01: five lanes, the start grid, warm-up rows.
	var start: TrackSegmentDefinition = template(&"S01")
	check(start.is_start(), "S01 starts a course")
	check_eq(start.start_lanes, PackedInt32Array([2, 1, 3, 0]), "the start grid of S01")
	check(start.main_track().row_s.size() >= 2, "S01 has warm-up rows")
	check_eq(start.connectors.size(), 0, "S01 has no branch")
	# U05: a curved centreline; three rows of dodges one Powerstep gap apart beside a free lane.
	var curve: TrackSegmentDefinition = template(&"U05")
	var turn: float = 0.0
	for heading: float in curve.centerline_heading_deg:
		turn = maxf(turn, absf(heading))
	check_eq(turn, 24.0, "the centreline of U05 turns")
	check(absf(curve.exit_transform.origin.x) > 5.0, "the exit of U05 lies beside its entrance: %s"
			% curve.exit_transform.origin)
	var rows: SegmentTrack = curve.main_track()
	var base_speed: float = Segments.Kit.load_movement().base_speed_mps
	check_eq(rows.row_s.size(), 3, "rows of the Powerstep sequence of U05")
	for row: int in rows.row_s.size():
		check_eq(rows.row_cells[row][4], RaceCourse.FREE_CELL,
				"row %d of U05 leaves lane 4 free" % row)
		if row > 0:
			var gap: float = (rows.row_s[row] - rows.row_s[row - 1]) / base_speed
			check(gap > 0.0 and gap <= CHAIN_GAP_SECONDS,
					"rows %d and %d of U05 are %s s apart, inside the chain gap"
					% [row - 1, row, gap])
	var dodges: int = 0
	for opportunity: SkillOpportunity in curve.opportunities:
		dodges += 1 if opportunity.action == SkillOpportunity.Action.DODGE else 0
	check_eq(dodges, 6, "dodge opportunities of U05: two per row")
	check_eq(curve.gate_count(), 1, "gates of U05")
	# U06: the fork with its preview on to the elevated branch of three lanes, technical.
	var split: TrackSegmentDefinition = template(&"U06")
	check_eq(split.connectors.size(), 1, "connectors of U06")
	var fork: RouteConnector = split.connectors[0]
	check(fork.kind == RouteConnector.Kind.FORK and fork.technical, "U06 has a technical fork")
	check_eq(fork.from_lanes, PackedInt32Array([2, 3, 4]), "the lanes that the fork of U06 takes")
	check_eq(fork.transition_id, Table.TRANSITION, "the local id of its route transition")
	var elevated: SegmentTrack = split.tracks[1]
	check(not elevated.enters and elevated.leaves, "the branch starts inside U06 and leaves it")
	check(elevated.lane_count == 3 and elevated.lane_offset == 2, "its three lanes are 2 to 4")
	check_eq(elevated.height_at(elevated.length_m), Table.DECK_M, "it leaves U06 on the deck")
	check_eq(split.previews.size(), 1, "branch previews of U06")
	check(split.previews[0].connector == 0 and split.previews[0].marker_s < fork.from_s,
			"the marker of the preview stands before the fork")


func test_the_rooftop_templates_have_the_roles_of_the_plan() -> void:
	# R02: on the elevated branch a rail to grind and the lanes beside it; rows on the main route.
	var entry: TrackSegmentDefinition = template(&"R02")
	check_eq(entry.rails.size(), 1, "rails of R02")
	var rail: GrindRail = entry.rails[0]
	check(rail.route_id == 1 and rail.id == Table.RAIL_A, "the rail of R02 lies on the branch")
	check(rail.entry_s > rail.start_s and rail.entry_s < rail.end_s, "it has an entry volume")
	for cells: String in entry.tracks[1].row_cells:
		check_eq(cells[rail.lane], RaceCourse.FREE_CELL, "no hazard stands under the rail")
	check_eq(entry.tracks[1].lane_count, 3, "two lanes beside the rail are the normal path")
	check(entry.main_track().row_s.size() >= 2, "ordinary rows on the main route of R02")
	check_eq(entry.rail_transfers.size(), 0, "R02 has no transfer")
	# R03: two rails in adjacent lanes and the one transfer between them; a gate on both routes.
	var transfer_segment: TrackSegmentDefinition = template(&"R03")
	check_eq(transfer_segment.rails.size(), 2, "rails of R03")
	check_eq(transfer_segment.rail_transfers.size(), 1, "transfers of R03")
	var first: GrindRail = transfer_segment.rails[0]
	var second: GrindRail = transfer_segment.rails[1]
	check(first.route_id == 1 and second.route_id == 1 and absi(first.lane - second.lane) == 1,
			"the rails of R03 lie in adjacent lanes of the branch")
	var transfer: RailTransfer = transfer_segment.rail_transfers[0]
	check(transfer.from_rail_id == first.id and transfer.to_rail_id == second.id,
			"the transfer joins the two rails")
	check(transfer.at_s > maxf(first.start_s, second.start_s)
			and transfer.at_s < minf(first.end_s, second.end_s), "where both rails run")
	check_eq(transfer_segment.gate_count(), 1, "gates of R03")
	for track: SegmentTrack in transfer_segment.tracks:
		check(track.gate_s[0] != SegmentTrack.NO_GATE, "the gate of R03 lies on the route '%s'"
				% track.branch)
	# R04: the merge, the standing major hazard, the marked drop with its landing surface.
	var drop: TrackSegmentDefinition = template(&"R04")
	check_eq(drop.connectors.size(), 1, "connectors of R04")
	var merge: RouteConnector = drop.connectors[0]
	check(merge.kind == RouteConnector.Kind.MERGE and merge.from_route == 1 and merge.to_route == 0,
			"the elevated branch merges into the main route in R04")
	check(not drop.tracks[1].leaves, "the branch ends in R04")
	check_eq(drop.main_track().height_at(merge.to_s), Table.DECK_M, "it joins level, on the deck")
	check_eq(drop.main_track().row_cells, PackedStringArray(["..M.."]), "the major hazard of R04")
	check_eq(drop.launches.size(), 1, "marked drops of R04")
	var launch: LaunchOpportunity = drop.launches[0]
	check_eq(launch.ramp.lip_height_m, Table.DECK_M, "the deck ends this far above the surface")
	check_eq(drop.main_track().height_at(launch.ramp.lip_s), 0.0, "the surface below the lip")
	check_eq(drop.main_track().height_at(launch.ramp.start_s), Table.DECK_M,
			"the deck starts level")
	check(launch.landing_start_s >= launch.ramp.lip_s
			and launch.landing_end_s > launch.landing_start_s, "the landing surface lies beyond it")
	check_eq(launch.ramp.lanes, PackedInt32Array([1, 2, 3]),
			"the drop takes the middle lanes; the outer lanes are the baseline")
	check_eq(drop.exit_ports().size(), 1, "the main route alone leaves R04")


func test_the_finale_templates_have_the_roles_of_the_plan() -> void:
	# F01: a shortcut of two lanes that forks off, is shorter and riskier, and rejoins.
	var skyline: TrackSegmentDefinition = template(&"F01")
	var shortcut: SegmentTrack = skyline.tracks[1]
	check(shortcut.lane_count == 2 and not shortcut.enters and not shortcut.leaves,
			"the shortcut of F01 has two lanes and lies inside the segment")
	check_eq(skyline.connectors.size(), 2, "connectors of F01")
	var fork: RouteConnector = skyline.connectors[0]
	var merge: RouteConnector = skyline.connectors[1]
	check(fork.kind == RouteConnector.Kind.FORK and not fork.technical and fork.to_route == 1,
			"a plain fork on to the shortcut")
	check(merge.kind == RouteConnector.Kind.MERGE and merge.from_route == 1 and merge.to_route == 0,
			"the shortcut rejoins the main route")
	check(shortcut.length_m < merge.to_s - fork.from_s, "the shortcut is shorter: %s m against %s m"
			% [shortcut.length_m, merge.to_s - fork.from_s])
	check("".join(shortcut.row_cells).contains("G") and "".join(shortcut.row_cells).contains("B"),
			"the shortcut holds a gap and blockers: %s" % shortcut.row_cells)
	check_eq(skyline.previews.size(), 1, "branch previews of F01")
	check_eq(skyline.gate_count(), 1, "gates of F01")
	check(shortcut.gate_s[0] != SegmentTrack.NO_GATE, "the gate of F01 lies on the shortcut too")
	check_eq(skyline.exit_ports().size(), 1, "the main route alone leaves F01")
	# F02: the last opportunities and the finish gate.
	var finish: TrackSegmentDefinition = template(&"F02")
	check(finish.finish_gate and finish.gate_count() == 1, "F02 holds the finish gate")
	check_eq(finish.tracks.size(), 1, "the finish gate of F02 spans the one route that reaches it")
	check(finish.opportunities.size() >= 4, "final boost opportunities of F02: %d"
			% finish.opportunities.size())
	check(finish.main_track().row_s[finish.main_track().row_s.size() - 1]
			< finish.main_track().gate_s[0], "they lie before the finish gate")
	check_eq(finish.allowed_next.size(), 0, "nothing follows F02")


func test_the_files_hold_what_the_authoring_table_builds() -> void:
	var built: Array[TrackSegmentDefinition] = Segments.table_definitions()
	check_eq(built.size(), 8, "templates of the table")
	for definition: TrackSegmentDefinition in built:
		check_eq(Segments.differences(template(definition.id), definition, String(definition.id)),
				PackedStringArray(), "the file of %s against the table" % definition.id)
	var major: CollisionProxy = load(Table.MAJOR_SHAPE_PATH) as CollisionProxy
	check_eq(Segments.differences(major, Table.major_shape(), "major"), PackedStringArray(),
			"the shape of the standing major blocker against the table")
	check_eq(Segments.differences(Segments.layout(), Table.build_layout(Table.load_shapes(major)),
			"layout"), PackedStringArray(), "the layout of the Phase 03 course against the table")
	# The comparison finds a difference where there is one.
	var changed: TrackSegmentDefinition = Segments.copy_with_track(built[1], 0)
	changed.tracks[0].row_s[1] += 0.5
	check_eq(Segments.differences(template(&"U05"), changed, "U05").size(), 1,
			"a row that was moved is found")


func test_the_registry_of_the_data_holds_the_eight_templates_without_a_problem() -> void:
	var registry: SegmentRegistry = Segments.registry()
	if not check_not_null(registry, "%s is a SegmentRegistry" % Table.REGISTRY_PATH):
		return
	check_eq(registry.ids(), TEMPLATES.keys(), "the ids of the registry, in the order of 03")
	check_eq(registry.problems(Table.LANE_WIDTH_M), PackedStringArray(), "problems of the registry")
	for id: StringName in TEMPLATES:
		check(registry.has_id(id) and registry.find(id) == template(id),
				"the registry names the file of %s" % id)
	check(not registry.has_id(&"X99") and registry.find(&"X99") == null, "and no other template")
	# Each template names the one that follows it in the Phase 03 course, and only templates
	# that the registry holds.
	var ids: Array[StringName] = registry.ids()
	for index: int in ids.size():
		var next: Array[StringName] = []
		if index + 1 < ids.size():
			next.append(ids[index + 1])
		check_eq(registry.find(ids[index]).allowed_next, next, "what may follow %s" % ids[index])


func test_a_registry_refuses_an_id_that_stands_twice() -> void:
	var registry: SegmentRegistry = SegmentRegistry.new()
	var first: TrackSegmentDefinition = template(&"S01")
	check_eq(registry.add(first), "", "the first template is added")
	var again: TrackSegmentDefinition = first.duplicate() as TrackSegmentDefinition
	again.title = "Another start"
	check_eq(registry.add(again),
			"duplicate id: the registry already holds the segment 'S01'", "a second 'S01'")
	check_eq(registry.add(first), "duplicate id: the registry already holds the segment 'S01'",
			"the same template again")
	check_eq(registry.definitions.size(), 1, "the registry still holds one template")
	check(registry.find(&"S01") == first, "the one that was added first")
	check_eq(registry.add(null), "a registry holds definitions, not an empty entry", "no template")
	check_eq(registry.add(TrackSegmentDefinition.new()), "a definition needs an id", "no id")
	check_eq(registry.add(template(&"U05")), "", "another id is added")
	check_eq(registry.ids(), [&"S01", &"U05"] as Array[StringName], "ids of the registry")
	# A data file can hold what `add` refuses: `problems` names it.
	var from_data: SegmentRegistry = SegmentRegistry.new()
	var twice: Array[TrackSegmentDefinition] = [first, template(&"F02"), again, null]
	from_data.definitions = twice
	var problems: PackedStringArray = from_data.problems(Table.LANE_WIDTH_M)
	check(problems.has("duplicate id: the segment 'S01' stands twice in the registry"),
			"a list with two 'S01': %s" % problems)
	check(problems.has("entry 3 of the registry is empty"), "an empty entry: %s" % problems)


func test_a_registry_refuses_a_neighbour_that_it_does_not_hold() -> void:
	var stranger: TrackSegmentDefinition = template(&"U05").duplicate() as TrackSegmentDefinition
	var next: Array[StringName] = [&"U06", &"X99"]
	stranger.allowed_next = next
	check_eq(Segments.registry_with(stranger).problems(Table.LANE_WIDTH_M), PackedStringArray([
			"unknown neighbour: the segment 'U05' allows 'X99', which the registry does not hold"]),
			"a neighbour that is no template")
	# A registry of two templates does not hold the neighbour of the second.
	var small: SegmentRegistry = SegmentRegistry.new()
	small.add(template(&"S01"))
	small.add(template(&"U05"))
	check_eq(small.problems(Table.LANE_WIDTH_M), PackedStringArray([
			"unknown neighbour: the segment 'U05' allows 'U06', which the registry does not hold"]),
			"a registry without U06")


func test_a_template_with_a_problem_names_it() -> void:
	var twice: TrackSegmentDefinition = template(&"R03").duplicate() as TrackSegmentDefinition
	var rails: Array[GrindRail] = [twice.rails[0], twice.rails[0]]
	twice.rails = rails
	check(twice.problems(Table.LANE_WIDTH_M).has("the local id %d stands twice" % Table.RAIL_A),
			"a local id that stands twice: %s" % twice.problems(Table.LANE_WIDTH_M))
	var blind: TrackSegmentDefinition = template(&"U06").duplicate() as TrackSegmentDefinition
	var no_previews: Array[BranchPreview] = []
	blind.previews = no_previews
	check_eq(blind.problems(Table.LANE_WIDTH_M), PackedStringArray([
			"the fork 0 has no branch preview"]), "a fork without a preview")
	var boxless: TrackSegmentDefinition = template(&"S01").duplicate() as TrackSegmentDefinition
	boxless.collision_bounds = AABB()
	check_contains("".join(boxless.problems(Table.LANE_WIDTH_M)),
			"collision_bounds does not hold every track", "bounds that hold nothing")
	var bent: TrackSegmentDefinition = template(&"U05").duplicate() as TrackSegmentDefinition
	bent.exit_transform = Transform3D.IDENTITY
	check_contains("".join(bent.problems(Table.LANE_WIDTH_M)),
			"exit_transform is not the end of the centreline", "an exit that is not the end")
	var gateless: TrackSegmentDefinition = Segments.copy_with_track(template(&"R03"), 0)
	gateless.tracks[0].gate_s = PackedFloat64Array([SegmentTrack.NO_GATE])
	check_eq(gateless.problems(Table.LANE_WIDTH_M), PackedStringArray([
			"the main route needs a position for every gate of the segment"]),
			"a gate that the main route does not have")
	var nameless: TrackSegmentDefinition = template(&"F02").duplicate() as TrackSegmentDefinition
	nameless.id = &""
	nameless.district = &""
	check_eq(nameless.problems(Table.LANE_WIDTH_M), PackedStringArray(["it needs an id",
			"it needs a district"]), "a template without an id and a district")


func test_a_branch_track_whose_shape_does_not_fit_its_lanes_names_it() -> void:
	# The swing of the authored templates: three lanes over two arcs of 13 m.
	var across: float = float(Table.BRANCH_SHIFT) * Table.LANE_WIDTH_M
	var peak: float = SegmentTrack.swing_heading_rad(across, Table.SWING_HALF_M)
	var forward: float = SegmentTrack.swing_forward_m(peak, Table.SWING_HALF_M)
	var swing: PackedFloat64Array = CourseRoute.plan_at(
			PackedFloat64Array([0.0, Table.SWING_HALF_M, 2.0 * Table.SWING_HALF_M]),
			PackedFloat64Array([0.0, rad_to_deg(peak), 0.0]), 2.0 * Table.SWING_HALF_M)
	check_near(swing[0], across, 0.000000001, "the swing moves the track three lanes across")
	check_near(swing[1], forward, 0.000000001, "and travels swing_forward_m forward")
	check_eq(swing[2], 0.0, "it ends in the direction in which it started")
	check(forward > 24.0 and forward < 2.0 * Table.SWING_HALF_M,
			"a swing travels less forward than it is long: %s m of 26 m" % forward)
	check_eq(SegmentTrack.swing_heading_rad(-across, Table.SWING_HALF_M), -peak,
			"a swing to the left is the mirror")
	check_eq([SegmentTrack.swing_heading_rad(0.0, Table.SWING_HALF_M),
			SegmentTrack.swing_forward_m(0.0, Table.SWING_HALF_M)], [0.0, 26.0],
			"no move across: no turn, and the whole length forward")
	# U06: the main route swings three lanes to the left behind the fork and the branch runs
	# straight on, so the branch leaves three lanes to the right of where it started.
	var u06: TrackSegmentDefinition = template(&"U06")
	check_eq([u06.tracks[1].lane_offset, u06.tracks[1].lane_shift], [2, Table.BRANCH_SHIFT],
			"the branch of U06 starts in the grid lanes 2 to 4 and leaves in 5 to 7")
	check_eq(u06.exit_ports()[1].lane_offset, Table.BESIDE_OFFSET, "its exit port")
	var unmoved: TrackSegmentDefinition = Segments.copy_with_track(u06, 1)
	unmoved.tracks[1].lane_shift = 0
	check_eq(unmoved.problems(Table.LANE_WIDTH_M), PackedStringArray([
		"track 1 does not end on its lanes of the exit, lane 2 of the lane grid: its centreline"
				+ " ends 6.600 m from there"]), "a branch whose lane_shift forgets the swing")
	# R04: the branch is shorter than the main route beside it, by what the swing loses.
	var r04: TrackSegmentDefinition = template(&"R04")
	var too_long: TrackSegmentDefinition = Segments.copy_with_track(r04, 1)
	too_long.tracks[1].length_m = r04.connectors[0].to_s
	check_eq(too_long.problems(Table.LANE_WIDTH_M), PackedStringArray([
		"track 1 does not end on where connector 0 joins track 0: its centreline ends %.3f m"
				% (2.0 * Table.SWING_HALF_M - forward) + " from there"]),
			"a branch as long as the main route up to the merge: 44 m")
	# A branch with knots of its own must start and end in the directions of its neighbours.
	var turned: TrackSegmentDefinition = Segments.copy_with_track(u06, 1)
	turned.tracks[1].centerline_s = PackedFloat64Array([0.0, 10.0])
	turned.tracks[1].centerline_heading_deg = PackedFloat64Array([0.0, 5.0])
	var found: String = "\n".join(turned.problems(Table.LANE_WIDTH_M))
	check_contains(found, "track 1 does not end on its lanes of the exit, lane 5 of the lane grid",
			"a branch that turns away and does not come back: its place")
	check_contains(found, "track 1 does not end in the direction of its lanes of the exit",
			"and its direction")
	turned.tracks[1].centerline_heading_deg = PackedFloat64Array([5.0, 0.0])
	found = "\n".join(turned.problems(Table.LANE_WIDTH_M))
	check_contains(found, "track 1 must start in the direction of the entrance or of the track"
			+ " that it leaves", "a branch that starts askew")
	# The knots themselves: on the track, in rising order, one heading each.
	turned.tracks[1].centerline_s = PackedFloat64Array([10.0, 5.0])
	check_eq(turned.problems(Table.LANE_WIDTH_M), PackedStringArray([
		"track 1: the knots of its centreline must lie on the track, each beyond the one before it",
	]), "knots that go backwards")
	turned.tracks[1].centerline_s = PackedFloat64Array([10.0])
	check_eq(turned.problems(Table.LANE_WIDTH_M), PackedStringArray([
		"track 1: its centreline needs one heading per knot"]), "a knot without a heading")
