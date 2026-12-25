extends RefCounted
## The open fixture course of the skill guards (docs/plans/PHASE_02.md section 4.1): open track
## from the start line to `OPEN_UNTIL_M`, then a full blocker, an overhead sign and the scheduled
## blocker of the greybox course, each with the skill opportunity that the authoring rules of
## tests/flow/opportunity_author.gd derive for it, a marked launch, and a gap in the middle lane
## beyond its landing surface whose recovery anchor lies before the ramp: a fall into the gap
## respawns the racer before the launch, which it then approaches again (plan sections 4.1 E3 and
## 4.3; a respawn can come back to a ramp only, since no proxy may lie between a gap and its
## anchor, KI-042). Every opportunity, proxy and ramp lies beyond the reach of a run of 10 s at
## the speed cap of 18 m/s from the start line, so the validator and the launch judge of the race
## have their data and no window can be reached.
## Bound by path: `preload("res://tests/flow/fixtures/guard_course.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")
const Author := preload("res://tests/flow/opportunity_author.gd")

const COURSE_ID: StringName = &"guard_fixture_course"
const FINISH_S: float = 760.0
const CHECKPOINTS: PackedFloat64Array = [250.0, 500.0]
## The hazard rows (beyond the reach of 10 s at 18 m/s: 180 m from the start line). Proxy ids are
## (row + 1) * 10 + lane: 12 the blocker, 22 the sign, 32 the scheduled blocker, 42 the gap.
const ROW_S: PackedFloat64Array = [400.0, 460.0, 520.0, 700.0]
const ROW_CELLS: PackedStringArray = ["..B..", "..O..", "..T..", "..G.."]
const BLOCKER_ID: int = 12
const SIGN_ID: int = 22
const SCHEDULED_ID: int = 32
const GAP_ID: int = 42
## The recovery anchor of the gap: in the middle lane, before the ramp.
const ANCHOR_S: float = 590.0
const ANCHOR_LANE: int = 2
## The marked launch: a ramp in the middle lane and its landing surface over every lane.
const TRICK_ID: int = 901
const LANDING_ID: int = 902
const LAUNCH_GROUP: int = 900
const RAMP_LANE: int = 2
const RAMP_START_S: float = 600.0
const RAMP_LIP_S: float = 606.0
const LANDING_END_S: float = 660.0
## No opportunity, proxy or ramp lies before this place (`tests/flow/test_skill_guard_weave.gd`
## checks it against the data).
const OPEN_UNTIL_M: float = 300.0


static func build() -> RaceCourse:
	var course: RaceCourse = Kit.load_open_course(CHECKPOINTS.duplicate(), FINISH_S)
	course.course_id = COURSE_ID
	course.row_s = ROW_S.duplicate()
	course.row_cells = ROW_CELLS.duplicate()
	var anchors: Array[RecoveryAnchor] = [RecoveryAnchor.create(0, ANCHOR_S, ANCHOR_LANE)]
	course.anchors = anchors
	var opportunity_set: SkillOpportunitySet = SkillOpportunitySet.new()
	opportunity_set.course_id = course.course_id
	opportunity_set.opportunities = Author.derive(course)
	var ramp: LaunchRamp = LaunchRamp.new()
	ramp.id = TRICK_ID
	ramp.lanes = PackedInt32Array([RAMP_LANE])
	ramp.start_s = RAMP_START_S
	ramp.lip_s = RAMP_LIP_S
	ramp.lip_height_m = 0.8
	ramp.launch_speed_mps = 10.0
	var launch: LaunchOpportunity = LaunchOpportunity.new()
	launch.ramp = ramp
	launch.landing_id = LANDING_ID
	launch.landing_lanes = PackedInt32Array([0, 1, 2, 3, 4])
	launch.landing_start_s = RAMP_LIP_S
	launch.landing_end_s = LANDING_END_S
	launch.trick_offset_seconds = 0.05
	launch.group_id = LAUNCH_GROUP
	var launches: Array[LaunchOpportunity] = [launch]
	opportunity_set.launches = launches
	course.opportunity_set = opportunity_set
	return course
