extends "res://tests/harness/suite.gd"
## The follow camera over the marked launch of the greybox course (docs/TECHNICAL_PLAN.md TD-050;
## task 02-trick-landing item 5): the criteria V2 and V3 of docs/plans/PHASE_01.md section 4.3 for
## the launch arc, measured on the camera model as in test_stable_view.gd, at 12 and 18 m/s with
## the frame intervals 1/60, 1/120 and 1/165 s and the seeded irregular sequence.
##
## tests/camera/camera_kit.gd records per speed one racer that a restore puts 10 m before the
## ramp; it runs without a press up the ramp, takes off at the lip, flies to an apex of about
## 2.3 m above the route surface (higher than the 1.5 m of a normal jump) and lands on the
## eligible landing surface. The window `launch` runs from the placement to 1 s after the landing.
## The readings of the plan's terms are the ones of test_stable_view.gd:
## - V2 "at the apex ... on screen with a margin of at least 10 % of the height": all eight corners
##   of the racer volume keep 10 % of the viewport height from every edge in every frame in the
##   air, the frames around the apex among them, and the racer is inside in every frame.
## - V3 "moves vertically by at most half of the racer's height change": the camera's largest
##   distance from its rest height over the window (ramp, flight, landing) is at most half of the
##   apex; "settles within 0.5 s of landing with at most 0.05 m of overshoot": below its rest height
##   by at most 0.05 m after the landing and no further than `Kit.SETTLED_M` from it from 0.5 s
##   after the landing.
## The limits are the plan's; a builder may not change them.

const Kit := preload("res://tests/camera/camera_kit.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")

## V2: the margin of a racer in the air as a share of the viewport height.
const AIR_MARGIN: float = 0.1
## V3: the share of the racer's height change that the camera may move, and the overshoot after
## the landing in metres.
const JUMP_SHARE_LIMIT: float = 0.5
const LANDING_OVERSHOOT_M: float = 0.05
## The apex of the recording may differ from the continuous arc by this much (the take-off lies
## inside a tick).
const APEX_TOLERANCE_M: float = 0.05


func get_timeout_msec() -> int:
	return 20000


func test_the_launch_recordings_fly_from_the_ramp_onto_the_landing_surface() -> void:
	for speed: float in Kit.SPEEDS:
		var source: Kit.Recording = Kit.launch_recording(speed)
		var note: String = "%s m/s" % speed
		if not check_eq(source.problems, PackedStringArray(), "%s: problems" % note):
			continue
		var launch: LaunchOpportunity = LaunchKit.launch_of(source.course)
		var ramp: LaunchRamp = launch.ramp
		var marks: Dictionary[String, int] = source.marks
		var states: Array[MotionState] = source.states
		check(marks[Kit.MARK_RAMP] < marks[Kit.MARK_TAKE_OFF]
				and marks[Kit.MARK_TAKE_OFF] <= marks[Kit.MARK_APEX]
				and marks[Kit.MARK_APEX] < marks[Kit.MARK_LAUNCH_LAND],
				"%s: ramp, take-off, apex and landing follow each other: %s" % [note, str(marks)])
		var before: MotionState = states[marks[Kit.MARK_TAKE_OFF] - 1]
		check(before.mode == MotionState.Mode.GROUNDED and before.height > 0.0
				and before.s < ramp.lip_s and states[marks[Kit.MARK_TAKE_OFF]].s >= ramp.lip_s,
				"%s: the racer takes off from the ramp at its lip" % note)
		var gravity: float = source.params.gravity_speed_step / source.params.tick_seconds
		var arc_apex: float = (ramp.lip_height_m
				+ ramp.launch_speed_mps * ramp.launch_speed_mps / (2.0 * gravity))
		check_near(states[marks[Kit.MARK_APEX]].height, arc_apex, APEX_TOLERANCE_M,
				"%s: apex of the launch" % note)
		check(states[marks[Kit.MARK_APEX]].height > RaceKit.load_movement().jump_apex_m + 0.5,
				"%s: the launch flies higher than a normal jump" % note)
		var landed: MotionState = states[marks[Kit.MARK_LAUNCH_LAND]]
		check(landed.mode == MotionState.Mode.GROUNDED and landed.height == 0.0
				and launch.lands_on(landed.route_id, landed.s, landed.lane_to),
				"%s: the racer lands on the eligible landing surface at %s m" % [note, landed.s])
		var slowest: float = INF
		for index: int in marks[Kit.MARK_TAKE_OFF]:
			slowest = minf(slowest, states[index].forward_speed)
		check_near(slowest, speed, 0.000001, "%s: steady speed up to the take-off" % note)
		check(source.windows.has(Kit.WINDOW_LAUNCH) and not Kit.WINDOWS.has(Kit.WINDOW_LAUNCH),
				"%s: the window launch exists and is not one of the windows of Phase 01" % note)


func test_v2_the_racer_keeps_its_margin_at_the_apex_of_the_launch() -> void:
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var note: String = "%s m/s, %s" % [speed, sequence]
			var facts: Kit.ViewFacts = Kit.view_facts(speed, Kit.WINDOW_LAUNCH, sequence)
			var flight: Kit.LaunchFacts = Kit.launch_facts(speed, sequence)
			check(facts.air_frames > 0 and flight.apex_frames > 0,
					"%s: %d frames in the air, %d of them at the apex"
					% [note, facts.air_frames, flight.apex_frames])
			check(facts.air_margin >= AIR_MARGIN,
					"%s: in the air the racer keeps %.3f of the height from the nearest edge"
					% [note, facts.air_margin])
			check(facts.frames > 0 and facts.racer_outside_frames == 0,
					"%s: racer outside in %d of %d frames (margin %.3f)"
					% [note, facts.racer_outside_frames, facts.frames, facts.racer_margin])


func test_v3_the_camera_damps_the_launch_and_settles_after_its_landing() -> void:
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var note: String = "%s m/s, %s" % [speed, sequence]
			var facts: Kit.LaunchFacts = Kit.launch_facts(speed, sequence)
			check(facts.rise > 0.0 and facts.rise <= JUMP_SHARE_LIMIT * facts.apex,
					"%s: the camera moves %.4f m for a launch of %.4f m, at most half is allowed"
					% [note, facts.rise, facts.apex])
			check(facts.landing_overshoot <= LANDING_OVERSHOOT_M,
					"%s: overshoot after the landing %.4f m" % [note, facts.landing_overshoot])
			check(facts.landing_rest_frames > 0 and facts.landing_rest <= Kit.SETTLED_M,
					"%s: %.4f m from the rest height 0.5 s after the landing (%d frames)"
					% [note, facts.landing_rest, facts.landing_rest_frames])
