extends RefCounted
## The authoring table of the eight segment templates of Phase 03 and of the fixed Phase 03 course
## (docs/plans/PHASE_03.md section 4.6; docs/TRACK_SEGMENT_GUIDE.md section 4). The data files
## under resources/maps/ are written from this table by tests/track_generation/write_segments.gd,
## and tests/track_generation/test_segment_registry.gd compares the files with the table on every
## run: a value is changed here and the files are written again.
##
## What the table derives instead of stating: the exit transform (the end of the centreline), the
## collision bounds (`derived_bounds` grown by `BOUNDS_MARGIN_M`), the traversal time (length over
## the base speed) and the skill opportunities of track 0 (`derive_opportunities`: the rules of
## tests/flow/opportunity_author.gd, with local ids).

const Author := preload("res://tests/flow/opportunity_author.gd")

const SEGMENT_FOLDER: String = "res://resources/maps/segments/"
const REGISTRY_PATH: String = "res://resources/maps/segments/registry.tres"
const LAYOUT_PATH: String = "res://resources/maps/phase03_course.tres"
const MAJOR_SHAPE_PATH: String = "res://resources/maps/shapes/major_blocker.tres"
const OBSTACLE_FOLDER: String = "res://resources/obstacles/"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
## The file of each template, in the district order of 03.
const FILES: Dictionary[StringName, String] = {
	&"S01": "s01_start_platform.tres",
	&"U05": "u05_s_curve.tres",
	&"U06": "u06_viaduct_split.tres",
	&"R02": "r02_rail_entry.tres",
	&"R03": "r03_rail_transfer.tres",
	&"R04": "r04_drop_and_roll.tres",
	&"F01": "f01_skyline_fork.tres",
	&"F02": "f02_finish_straight.tres",
}
const COURSE_ID: StringName = &"metro_phase03"
## The keys of the hazard rows and the file of each shape; the shape of `MAJOR_KEY` is the full
## blocker with the tag `major`, standing still (KI-050), in a file of its own.
const SHAPE_KEYS: PackedStringArray = ["L", "O", "B", "G", "M"]
const SHAPE_FILES: PackedStringArray = [
	"low_barricade.tres", "overhead_sign.tres", "full_blocker.tres", "gap.tres",
]
const MAJOR_KEY: String = "M"
const MAJOR_SHAPE_ID: int = 6
const LANE_WIDTH_M: float = 2.2
const BOUNDS_MARGIN_M: float = 0.5
const ELEVATED: StringName = &"elevated"
const SHORTCUT: StringName = &"shortcut"
## The height of the deck of the elevated branch, and of the terrace of R04 that the marked drop
## ends, above the level of the main route.
const DECK_M: float = 3.2
## The elevated branch lies beside the main route wherever its height differs from it
## (`RouteClearance`; docs/TRACK_SEGMENT_GUIDE.md section 9): in the lanes 5 to 7 of the lane grid.
## The branch runs straight on. Behind the fork of U06 the main route swings `BRANCH_SHIFT` lanes
## away from it on the level, and before the merge of R04 it swings back on to it on the level of
## the terrace, each time over two arcs of `SWING_HALF_M`.
const BESIDE_OFFSET: int = 5
const BRANCH_SHIFT: int = 3
const SWING_HALF_M: float = 13.0
const RAIL_HEIGHT_M: float = 0.8
## The marked drop of R04: the deck that ends `DECK_M` above the surface, and its small hop.
const DROP_SPEED_MPS: float = 1.0
## F01: the main route between the fork and the merge, and the shortcut, the straight chord.
const DETOUR_M: float = 76.0
const SHORTCUT_M: float = 64.0
## The validation metadata: the version of the checks that the templates pass, and their speeds and
## tick rates. 1 was the safe-option check of task 03-segment-templates; 2 is the rules I1 to I7
## and C1 to C7 of task 03-traversal-validation (docs/TRACK_SEGMENT_GUIDE.md section 10).
const VALIDATION_VERSION: int = 2
const VALIDATED_SPEEDS_MPS: PackedFloat64Array = [12.0, 18.0]
const VALIDATED_TICK_RATES: PackedInt32Array = [60, 120]
## Local ids of what is no hazard opportunity (those have the local proxy id of their hazard).
const RAIL_A: int = 801
const RAIL_B: int = 802
const TRANSFER: int = 851
const TRANSITION: int = 871
const DROP_GROUP: int = 900
const DROP_TRICK: int = 901
const DROP_LANDING: int = 902


## The shapes of `SHAPE_KEYS`, in order: the four files of resources/obstacles and the major
## blocker (`major_shape`, or the file of it once it is written).
static func load_shapes(major: CollisionProxy) -> Array[CollisionProxy]:
	var shapes: Array[CollisionProxy] = []
	for file: String in SHAPE_FILES:
		shapes.append(load(OBSTACLE_FOLDER + file) as CollisionProxy)
	shapes.append(major)
	return shapes


## The standing major blocker: the full blocker with the tag `major` and an id of its own.
static func major_shape() -> CollisionProxy:
	var blocker: CollisionProxy = load(OBSTACLE_FOLDER + "full_blocker.tres") as CollisionProxy
	var major: CollisionProxy = blocker.duplicate() as CollisionProxy
	var tags: Array[StringName] = [CollisionProxy.TAG_BLOCKS, CollisionProxy.TAG_MAJOR]
	major.tags = tags
	major.id = MAJOR_SHAPE_ID
	return major


## The layout of the fixed Phase 03 course.
static func build_layout(shapes: Array[CollisionProxy]) -> SegmentCourseLayout:
	var layout: SegmentCourseLayout = SegmentCourseLayout.new()
	layout.course_id = COURSE_ID
	var ids: Array[StringName] = FILES.keys()
	layout.segment_ids = ids
	layout.lane_width_m = LANE_WIDTH_M
	layout.shape_keys = SHAPE_KEYS.duplicate()
	layout.shapes = shapes
	return layout


## The eight templates in the district order of 03. `shapes` are the shapes of `SHAPE_KEYS`;
## `base_speed_mps` is the base speed of the movement tunables.
static func build_all(shapes: Array[CollisionProxy],
		base_speed_mps: float) -> Array[TrackSegmentDefinition]:
	var all: Array[TrackSegmentDefinition] = [
		_s01(), _u05(), _u06(), _r02(), _r03(), _r04(), _f01(), _f02(),
	]
	for definition: TrackSegmentDefinition in all:
		definition.length_m = definition.tracks[0].length_m
		definition.traversal_seconds = definition.length_m / base_speed_mps
		definition.validation_version = VALIDATION_VERSION
		definition.validated_speeds_mps = VALIDATED_SPEEDS_MPS.duplicate()
		definition.validated_tick_rates = VALIDATED_TICK_RATES.duplicate()
		definition.exit_transform = definition.centerline_transform(definition.length_m)
		definition.collision_bounds = definition.derived_bounds(LANE_WIDTH_M).grow(
				BOUNDS_MARGIN_M)
		definition.opportunities = derive_opportunities(definition.tracks[0], shapes)
	return all


## The perfect dodges and slides of a track, with local ids: a slide under every overhead sign
## and a dodge of every blocker that has a free lane beside it in its row; the id and the reward
## group of each are the local proxy id of its hazard.
static func derive_opportunities(track: SegmentTrack,
		shapes: Array[CollisionProxy]) -> Array[SkillOpportunity]:
	var found: Array[SkillOpportunity] = []
	for row: int in track.row_s.size():
		var cells: String = track.row_cells[row]
		for lane: int in cells.length():
			var key: int = SHAPE_KEYS.find(cells[lane])
			if key < 0 or shapes[key].is_gap() or shapes[key].has_tag(CollisionProxy.TAG_LOW):
				continue
			var opportunity: SkillOpportunity = SkillOpportunity.new()
			if shapes[key].has_tag(CollisionProxy.TAG_OVERHEAD):
				opportunity.action = SkillOpportunity.Action.SLIDE
			else:
				opportunity.action = SkillOpportunity.Action.DODGE
				for beside: int in [lane - 1, lane + 1]:
					if (beside >= 0 and beside < cells.length()
							and cells[beside] == RaceCourse.FREE_CELL):
						opportunity.target_lanes.append(beside)
				if opportunity.target_lanes.is_empty():
					continue
			opportunity.id = (row + 1) * RaceCourse.ROW_ID_STEP + lane
			opportunity.group_id = opportunity.id
			opportunity.lanes = PackedInt32Array([lane])
			opportunity.proxy_ids = PackedInt32Array([opportunity.id])
			opportunity.approach_s = track.row_s[row] + shapes[key].s_min - Author.APPROACH_M
			opportunity.clearance_s = track.row_s[row] + shapes[key].s_max
			found.append(opportunity)
	return found


## The peak heading, in degrees, of the detour of F01: the main route turns out by it and back in
## four equal pieces, so that the straight chord of the `DETOUR_M` metres is `SHORTCUT_M` long
## (sin(x) / x = SHORTCUT_M / DETOUR_M, by bisection).
static func detour_heading_deg() -> float:
	var low: float = 0.01
	var high: float = 1.5
	for step: int in 80:
		var middle: float = 0.5 * (low + high)
		if sin(middle) / middle > SHORTCUT_M / DETOUR_M:
			low = middle
		else:
			high = middle
	return rad_to_deg(0.5 * (low + high))


## The peak heading, in degrees, of the swing that moves the main route `BRANCH_SHIFT` lanes across
## (`SegmentTrack.swing_heading_rad`).
static func swing_heading_deg() -> float:
	return rad_to_deg(SegmentTrack.swing_heading_rad(float(BRANCH_SHIFT) * LANE_WIDTH_M,
			SWING_HALF_M))


## The metres that the swing travels forward, of the `2 * SWING_HALF_M` metres of its length: the
## straight branch beside it is shorter than the main route by the difference.
static func swing_forward_m() -> float:
	return SegmentTrack.swing_forward_m(SegmentTrack.swing_heading_rad(
			float(BRANCH_SHIFT) * LANE_WIDTH_M, SWING_HALF_M), SWING_HALF_M)


static func _definition(id: StringName, title: String, district: StringName, difficulty: int,
		next: Array[StringName]) -> TrackSegmentDefinition:
	var definition: TrackSegmentDefinition = TrackSegmentDefinition.new()
	definition.id = id
	definition.title = title
	definition.district = district
	definition.difficulty = difficulty
	definition.allowed_next = next
	return definition


static func _track(branch: StringName, lanes: int, offset: int, length: float,
		row_s: Array[float], row_cells: Array[String]) -> SegmentTrack:
	var track: SegmentTrack = SegmentTrack.new()
	track.branch = branch
	track.lane_count = lanes
	track.lane_offset = offset
	track.length_m = length
	track.row_s = PackedFloat64Array(row_s)
	track.row_cells = PackedStringArray(row_cells)
	return track


static func _main(length: float, row_s: Array[float], row_cells: Array[String]) -> SegmentTrack:
	return _track(SegmentTrack.MAIN, 5, 0, length, row_s, row_cells)


## S01 Start platform: five lanes, the start grid, two warm-up rows (a jump, then a slide).
static func _s01() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"S01", "Start platform", &"station", 1,
			[&"U05"])
	segment.start_lanes = PackedInt32Array([2, 1, 3, 0])
	segment.tracks = [_main(60.0, [28.0, 46.0], ["..L..", ".O.O."])]
	segment.anchors = [RecoveryAnchor.create(0, 8.0, 2)]
	return segment


## U05 S-curve: the centreline turns 24 degrees to the right and back; three rows of blockers 18 m
## apart are a Powerstep sequence (2 to 1, 1 to 2, 2 to 1, or its mirror) beside lane 4, which
## stays free; gate 0.
static func _u05() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"U05", "S-curve", &"railway", 2, [&"U06"])
	var main: SegmentTrack = _main(90.0, [24.0, 42.0, 60.0], ["B.B..", ".B.B.", "B.B.."])
	main.gate_s = PackedFloat64Array([78.0])
	segment.tracks = [main]
	segment.stage_range = Vector2i(0, 1)
	segment.centerline_s = PackedFloat64Array([15.0, 45.0, 75.0])
	segment.centerline_heading_deg = PackedFloat64Array([0.0, 24.0, 0.0])
	segment.anchors = [RecoveryAnchor.create(0, 6.0, 4), RecoveryAnchor.create(0, 68.0, 4)]
	return segment


## U06 Viaduct split: the marker at 8 m, the technical fork of the lanes 2 to 4 at 40 m on to the
## elevated branch of three lanes. Behind the fork the main route swings three lanes to the left
## on the level; the branch runs straight on and climbs to the deck where it lies beside the main
## route, from 26 m on.
static func _u06() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"U06", "Viaduct split", &"railway", 3,
			[&"R02"])
	var fork_s: float = 40.0
	var swing_m: float = 2.0 * SWING_HALF_M
	# The straight branch reaches the exit line, which the swing brings nearer, sooner.
	var elevated: SegmentTrack = _track(ELEVATED, 3, 2,
			80.0 - fork_s - swing_m + swing_forward_m(), [], [])
	elevated.enters = false
	elevated.lane_shift = BRANCH_SHIFT
	elevated.elevation_s = PackedFloat64Array([26.0, 38.0])
	elevated.elevation_m = PackedFloat64Array([0.0, DECK_M])
	segment.tracks = [_main(80.0, [24.0, 68.0], [".O.O.", "B...B"]), elevated]
	segment.centerline_s = PackedFloat64Array([fork_s, fork_s + SWING_HALF_M, fork_s + swing_m])
	segment.centerline_heading_deg = PackedFloat64Array([0.0, -swing_heading_deg(), 0.0])
	var fork: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, fork_s, 1, 0.0,
			PackedInt32Array([2, 3, 4]), PackedInt32Array([0, 1, 2]))
	fork.technical = true
	fork.transition_id = TRANSITION
	fork.transition_group_id = TRANSITION
	segment.connectors = [fork]
	segment.previews = [BranchPreview.create(0, 8.0)]
	segment.anchors = [RecoveryAnchor.create(0, 4.0, 0), RecoveryAnchor.create(0, 56.0, 1),
			RecoveryAnchor.create(1, 3.0, 1)]
	return segment


## R02 Rail entry: on the elevated branch a rail over lane 1, entered by a jump, with a normal
## path in the lanes beside it; ordinary rows on the main route.
static func _r02() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"R02", "Rail entry", &"rooftop", 3,
			[&"R03"])
	segment.tracks = [
		_main(90.0, [20.0, 42.0, 64.0], [".B.B.", "O.L.O", "B...B"]),
		_deck(90.0, [38.0, 60.0], ["L.O", "O.L"]),
	]
	segment.rails = [GrindRail.create(RAIL_A, RAIL_A, 1, 1, 20.0, 70.0, 22.0, RAIL_HEIGHT_M)]
	segment.anchors = [RecoveryAnchor.create(0, 6.0, 2), RecoveryAnchor.create(1, 8.0, 1)]
	return segment


## R03 Rail transfer: two rails over the lanes 0 and 1 of the elevated branch and the one transfer
## between them; gate 1 on both routes, under the rails; a gap on the main route.
static func _r03() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"R03", "Rail transfer", &"rooftop", 4,
			[&"R04"])
	var main: SegmentTrack = _main(90.0, [22.0, 66.0], ["O.B.O", "..G.."])
	main.gate_s = PackedFloat64Array([45.0])
	var elevated: SegmentTrack = _deck(90.0, [24.0, 62.0], ["..L", "L.O"])
	elevated.gate_s = PackedFloat64Array([45.0])
	segment.tracks = [main, elevated]
	segment.stage_range = Vector2i(0, 1)
	segment.rails = [
		GrindRail.create(RAIL_A, RAIL_A, 1, 0, 12.0, 52.0, 14.0, RAIL_HEIGHT_M),
		GrindRail.create(RAIL_B, RAIL_B, 1, 1, 30.0, 80.0, 32.0, RAIL_HEIGHT_M),
	]
	segment.rail_transfers = [RailTransfer.create(TRANSFER, TRANSFER, RAIL_A, RAIL_B, 36.0)]
	segment.anchors = [RecoveryAnchor.create(0, 6.0, 1), RecoveryAnchor.create(0, 56.0, 2),
			RecoveryAnchor.create(1, 6.0, 2), RecoveryAnchor.create(1, 54.0, 2)]
	return segment


## R04 Drop and roll: the main route climbs to the level of the deck beside the elevated branch
## (4 to 16 m) and swings three lanes to the right on that level, on to the branch, which runs
## straight on and merges level at 44 m; the standing major blocker stands on the terrace
## (KI-050), and the marked drop ends the terrace: over 68 to 84 m the surface falls by `DECK_M`
## while the ramp of the launch rises by it, a level deck in the lanes 1 to 3 with its landing
## surface below; the lanes 0 and 4 follow the slope.
static func _r04() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"R04", "Drop and roll", &"rooftop", 4,
			[&"F01"])
	var merge_s: float = 44.0
	var swing_m: float = 2.0 * SWING_HALF_M
	var main: SegmentTrack = _main(100.0, [60.0], ["..%s.." % MAJOR_KEY])
	main.elevation_s = PackedFloat64Array([4.0, 16.0, 68.0, 84.0])
	main.elevation_m = PackedFloat64Array([0.0, DECK_M, DECK_M, 0.0])
	# The straight branch reaches the merge, which the swing brings nearer, sooner.
	var elevated: SegmentTrack = _deck(merge_s - swing_m + swing_forward_m(), [], [])
	elevated.leaves = false
	elevated.lane_shift = -BRANCH_SHIFT
	segment.tracks = [main, elevated]
	segment.centerline_s = PackedFloat64Array([merge_s - swing_m, merge_s - SWING_HALF_M, merge_s])
	segment.centerline_heading_deg = PackedFloat64Array([0.0, swing_heading_deg(), 0.0])
	segment.connectors = [RouteConnector.create(RouteConnector.Kind.MERGE, 1, elevated.length_m,
			0, merge_s, PackedInt32Array([0, 1, 2]), PackedInt32Array([2, 3, 4]))]
	var ramp: LaunchRamp = LaunchRamp.new()
	ramp.id = DROP_TRICK
	ramp.lanes = PackedInt32Array([1, 2, 3])
	ramp.start_s = 68.0
	ramp.lip_s = 84.0
	ramp.lip_height_m = DECK_M
	ramp.launch_speed_mps = DROP_SPEED_MPS
	var drop: LaunchOpportunity = LaunchOpportunity.new()
	drop.ramp = ramp
	drop.landing_id = DROP_LANDING
	drop.landing_lanes = PackedInt32Array([1, 2, 3])
	drop.landing_start_s = 84.0
	drop.landing_end_s = 98.0
	drop.group_id = DROP_GROUP
	segment.launches = [drop]
	segment.anchors = [RecoveryAnchor.create(0, 4.0, 0), RecoveryAnchor.create(0, 50.0, 0),
			RecoveryAnchor.create(1, 4.0, 1)]
	return segment


## F01 Skyline fork: the marker at 2 m, the plain fork of the lanes 0 and 1 at 34 m on to the
## shortcut of two lanes, which runs straight on, on the level of the main route, holds two
## blockers 11 m apart and a gap, and merges at 110 m. The main route swings out to the right and
## back between the two (`DETOUR_M`), clear of the shortcut about 14 m behind the fork; the
## shortcut is the chord (`SHORTCUT_M`). Gate 2 on both routes. The blockers stood 9 m apart
## until the reachability checker of task 03-traversal-validation found that a racer that leaves
## the first in lane 1 with a lane change and the queued one back cannot reach lane 0 before the
## second at 18 m/s (`TraversalChecker`, docs/TRACK_SEGMENT_GUIDE.md section 10).
static func _f01() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"F01", "Skyline fork", &"finale", 4,
			[&"F02"])
	var main: SegmentTrack = _main(120.0, [16.0, 50.0, 80.0, 96.0],
			["..L..", ".B.B.", "O.L.O", "B...B"])
	main.gate_s = PackedFloat64Array([70.0])
	var shortcut: SegmentTrack = _track(SHORTCUT, 2, 0, SHORTCUT_M, [20.0, 31.0, 42.0],
			["B.", ".B", "G."])
	shortcut.enters = false
	shortcut.leaves = false
	shortcut.gate_s = PackedFloat64Array([24.0])
	segment.tracks = [main, shortcut]
	segment.stage_range = Vector2i(0, 1)
	segment.connectors = [
		RouteConnector.create(RouteConnector.Kind.FORK, 0, 34.0, 1, 0.0,
				PackedInt32Array([0, 1]), PackedInt32Array([0, 1])),
		RouteConnector.create(RouteConnector.Kind.MERGE, 1, SHORTCUT_M, 0, 34.0 + DETOUR_M,
				PackedInt32Array([0, 1]), PackedInt32Array([0, 1])),
	]
	segment.previews = [BranchPreview.create(0, 2.0)]
	var turn: float = detour_heading_deg()
	var quarter: float = 0.25 * DETOUR_M
	segment.centerline_s = PackedFloat64Array([34.0, 34.0 + quarter, 34.0 + 2.0 * quarter,
			34.0 + 3.0 * quarter, 34.0 + DETOUR_M])
	segment.centerline_heading_deg = PackedFloat64Array([0.0, turn, 0.0, -turn, 0.0])
	segment.anchors = [RecoveryAnchor.create(0, 6.0, 2), RecoveryAnchor.create(0, 60.0, 0),
			RecoveryAnchor.create(1, 4.0, 0), RecoveryAnchor.create(1, 34.0, 0)]
	return segment


## F02 Finish straight: a row of slides and a row of dodges for the last boost, then the finish
## gate at 50 m and the run-out.
static func _f02() -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = _definition(&"F02", "Finish straight", &"finale", 2,
			[])
	var main: SegmentTrack = _main(70.0, [14.0, 32.0], [".O.O.", "B.B.B"])
	main.gate_s = PackedFloat64Array([50.0])
	segment.tracks = [main]
	segment.stage_range = Vector2i(0, 1)
	segment.finish_gate = true
	segment.anchors = [RecoveryAnchor.create(0, 4.0, 2)]
	return segment


## A piece of the elevated branch on the deck, beside the main route from its start.
static func _deck(length: float, row_s: Array[float], row_cells: Array[String]) -> SegmentTrack:
	var track: SegmentTrack = _track(ELEVATED, 3, BESIDE_OFFSET, length, row_s, row_cells)
	track.elevation_s = PackedFloat64Array([0.0])
	track.elevation_m = PackedFloat64Array([DECK_M])
	return track
