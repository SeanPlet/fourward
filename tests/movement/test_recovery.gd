extends "res://tests/harness/suite.gd"
## The three recoveries and the protection after them (01 "Baseline movement": minor recovery
## 0.35 s, major recovery 1.2 s, fall recovery 1.5 s, recovery protection "0.75 s, until safe if
## needed"; MASTER 9: "Prevent repeated collision at the same recovery location"; rules in
## docs/TECHNICAL_PLAN.md TD-031). With a hit or a fall in tick t, a recovery of R ticks and a
## protection of P ticks:
##   the states after the ticks t to t + R - 1 are in the recovery, and no action starts in the
##   ticks t + 1 to t + R; the recovery ends in tick t + R (`RECOVERY_ENDED`);
##   the protection ends in tick t + R + P (`PROTECTION_ENDED`), or in the first later tick at
##   whose end the racer overlaps no proxy;
##   no proxy affects the racer in the ticks t + 1 to the tick in which the protection ends.
## Every case runs at both tick rates; R, P and every other tick count come from the tunables.
##
## The suite decides on its own whether a racer overlaps a proxy (`overlapped`): the box of the
## proxy from the fields of its resources, the volume of the racer from its state.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

const NONE: int = MotionState.Recovery.NONE
const MINOR: int = MotionState.Recovery.MINOR
const MAJOR: int = MotionState.Recovery.MAJOR
const FALL: int = MotionState.Recovery.FALL
const KINDS: PackedInt32Array = [MINOR, MAJOR, FALL]
## The durations of 01 "Baseline movement", in seconds.
const PACK_SECONDS: Dictionary[int, float] = {MINOR: 0.35, MAJOR: 1.2, FALL: 1.5}
const PACK_PROTECTION_SECONDS: float = 0.75
const KIND_NAMES: Dictionary[int, String] = {MINOR: "minor", MAJOR: "major", FALL: "fall"}
const KIND_EVENTS: Dictionary[int, int] = {
	MINOR: MovementIntegrator.HIT_MINOR,
	MAJOR: MovementIntegrator.HIT_MAJOR,
	FALL: MovementIntegrator.FELL,
}
const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
const RECOVERY_ENDED: int = MovementIntegrator.RECOVERY_ENDED
const PROTECTION_ENDED: int = MovementIntegrator.PROTECTION_ENDED
const BLOCKS: StringName = CollisionProxy.TAG_BLOCKS
const TAG_MAJOR: StringName = CollisionProxy.TAG_MAJOR
const TAG_GAP: StringName = CollisionProxy.TAG_GAP

## The racer runs this long before it reaches the proxy of a case.
const APPROACH_SECONDS: float = 1.0
## A case runs on for this long without input after its hit or fall.
const QUIET_SECONDS: float = 10.0
## The anchor of a fall case lies this far behind the gap: further than a racer runs from rest
## in the time of the protection.
const ANCHOR_BACK: float = 12.0
## A racer that starts from rest loses about a quarter of a second against one that runs at
## the base speed all the time; the checks of the forward progress allow this much.
const START_LOSS_SECONDS: float = 0.6
## The share of a lane change after which the racer reaches the wall, or loses the ground, in
## the cases that come from the side. Times the ticks of a lane change it is not near a whole
## tick at 60 or at 120 ticks per second; the suite checks that.
const SIDE_SHARE: float = 0.66
## Times of one way of the train that crosses the place of a crash again and again.
const TRAIN_TRAVEL_SECONDS: PackedFloat64Array = [0.3, 0.45, 0.6, 0.75, 0.9, 1.2]
const TRAIN_LENGTH: float = 6.0
## The fast train: faster than a racer, it runs one way of 30 m in a second and comes over a
## racer on its stretch again and again.
const SWEEPER_SPEED: float = 30.0
const SWEEPER_TRAVEL_SECONDS: float = 1.0
const SWEEPER_LENGTH: float = 2.0
## The head-on cases: the times of the approach, and the shares of a tick at which the racer
## reaches the blocker. They differ so that the rounding error of the place of the contact
## falls differently from case to case.
const HEAD_ON_APPROACH_SECONDS: PackedFloat64Array = [0.3, 0.6, 1.0]
const HEAD_ON_SHARES: PackedFloat64Array = [0.2, 0.35, 0.5, 0.65, 0.8]
## A head-on case runs on for this long after its recovery: longer than the protection.
const HEAD_ON_AFTER_SECONDS: float = 1.5
const EPSILON: float = 0.000001
const FIRST_ID: int = 40


func get_timeout_msec() -> int:
	return 60000


func test_the_durations_are_the_values_of_the_pack_in_ticks() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var note: String = fx.label()
		check_eq(fx.config.minor_recovery_seconds, PACK_SECONDS[MINOR], "minor recovery")
		check_eq(fx.config.major_recovery_seconds, PACK_SECONDS[MAJOR], "major recovery")
		check_eq(fx.config.fall_recovery_seconds, PACK_SECONDS[FALL], "fall recovery")
		check_eq(fx.config.recovery_protection_seconds, PACK_PROTECTION_SECONDS, "protection")
		check_eq(fx.params.minor_recovery_ticks, fx.simulation.seconds_to_ticks(0.35),
				"ticks of a minor recovery, %s" % note)
		check_eq(fx.params.major_recovery_ticks, fx.simulation.seconds_to_ticks(1.2),
				"ticks of a major recovery, %s" % note)
		check_eq(fx.params.fall_recovery_ticks, fx.simulation.seconds_to_ticks(1.5),
				"ticks of a fall recovery, %s" % note)
		check_eq(fx.params.protection_ticks, fx.simulation.seconds_to_ticks(0.75),
				"ticks of the protection, %s" % note)
		var change: float = SIDE_SHARE * float(fx.ticks(fx.config.lane_change_seconds))
		check(absf(change - roundf(change)) >= 0.15,
				"the side cases do not sit on a whole tick: %s, %s" % [change, note])


func test_each_recovery_lasts_its_ticks_and_the_protection_follows() -> void:
	for rate: int in Fixture.RATES:
		for kind: int in KINDS:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "%s recovery, %s" % [KIND_NAMES[kind], fx.label()]
			var proxies: Array[CollisionProxy] = [basic_proxy(fx, kind)]
			var run: Dictionary = watch(fx, proxies, {}, quiet_ticks(fx))
			var found: Dictionary = check_recovery(fx, run, kind, note)
			var hit_tick: int = found["hit_tick"]
			if hit_tick < 0:
				continue
			var lasts: int = fx.ticks(PACK_SECONDS[kind])
			check_eq(hit_tick, fx.ticks(APPROACH_SECONDS) + (fx.params.coyote_ticks
					if kind == FALL else 0), "tick of the hit or fall, %s" % note)
			check_eq(found["protection_end"], hit_tick + lasts + fx.ticks(PACK_PROTECTION_SECONDS),
					"the racer is clear, so the protection ends after its ticks, %s" % note)
			var speeds: PackedFloat64Array = run["speeds"]
			var places: PackedFloat64Array = run["s"]
			var modes: PackedInt32Array = run["modes"]
			var waited: int = 0
			var moved: int = 0
			for tick: int in range(hit_tick + 1, hit_tick + lasts + 1):
				if places[tick] == places[hit_tick] and speeds[tick] == 0.0:
					waited += 1
				if places[tick] > places[tick - 1]:
					moved += 1
			if kind == MINOR:
				# A stumble: the racer keeps running, with less speed.
				check_eq(speeds[hit_tick], fx.params.base_speed * fx.config.minor_hit_speed_factor,
						"speed after the tick of the hit, %s" % note)
				check_eq(moved, lasts, "ticks of the recovery in which the racer ran on, %s" % note)
				check_eq(modes[hit_tick], MotionState.Mode.GROUNDED, "mode in the stumble, %s"
						% note)
				check(speeds[hit_tick + lasts] > speeds[hit_tick]
						and speeds[hit_tick + lasts] < fx.params.base_speed,
						"the speed comes back during the stumble, %s" % note)
			else:
				# A crash or a respawn: the racer waits where it was put.
				check_eq(waited, lasts, "ticks of the recovery in which the racer waited, %s"
						% note)
				check_eq(modes[hit_tick + lasts - 1], MotionState.Mode.RECOVERING,
						"mode in the last state of the recovery, %s" % note)
				check_eq(modes[hit_tick + lasts], MotionState.Mode.GROUNDED,
						"mode when the recovery has ended, %s" % note)


func test_the_protection_lasts_while_the_racer_overlaps_a_proxy() -> void:
	for rate: int in Fixture.RATES:
		# A minor wall of 40 m in the lane of the racer: it stumbles into it and runs through.
		var fx: Fixture = Fixture.new(rate)
		var note: String = "long wall, %s" % fx.label()
		var face: float = front_place(fx, float(fx.ticks(APPROACH_SECONDS)) + 0.5)
		var wall: CollisionProxy = Kit.box(FIRST_ID, [BLOCKS], [face, face + 40.0,
				lane_lateral(fx) - 1.0, lane_lateral(fx) + 1.0, 0.0, 3.0])
		var found: Dictionary = check_recovery(fx, watch(fx, [wall], {}, quiet_ticks(fx)), MINOR,
				note)
		var planned: int = (int(found["hit_tick"]) + fx.ticks(PACK_SECONDS[MINOR])
				+ fx.ticks(PACK_PROTECTION_SECONDS))
		check(int(found["protection_end"]) > planned + fx.ticks(1.0),
				"the protection lasts more than a second longer: to tick %d, planned %d, %s"
				% [found["protection_end"], planned, note])
		# A fall with the anchor on the edge of a gap of 12 m: the racer runs from the anchor
		# across the gap that it fell into, and is protected until it is across.
		fx = Fixture.new(rate)
		note = "long gap, %s" % fx.label()
		var edge: float = step_of(fx) * (float(fx.ticks(APPROACH_SECONDS)) + 0.5)
		var gap: CollisionProxy = Kit.box(FIRST_ID, [TAG_GAP], [edge, edge + 12.0,
				lane_lateral(fx) - 1.1, lane_lateral(fx) + 1.1, 0.0, 0.0])
		fx.anchors = [RecoveryAnchor.create(0, edge, fx.params.middle_lane())]
		var run: Dictionary = watch(fx, [gap], {}, quiet_ticks(fx))
		found = check_recovery(fx, run, FALL, note)
		planned = (int(found["hit_tick"]) + fx.ticks(PACK_SECONDS[FALL])
				+ fx.ticks(PACK_PROTECTION_SECONDS))
		check(int(found["protection_end"]) > planned,
				"the protection lasts until the racer is across: to tick %d, planned %d, %s"
				% [found["protection_end"], planned, note])
		check_eq(ticks_with(run, MovementIntegrator.LEFT_GROUND).size(), 1,
				"times that the racer lost the ground, %s" % note)


func test_a_proxy_that_is_overlapped_when_the_protection_would_end_does_not_hit() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var note: String = fx.label()
		# A low barricade, 6 m behind it an overhead proxy of 15 m, and 20 m behind that a
		# second barricade. The racer stumbles over the first, is under the long proxy when
		# its protection would end, and is unprotected again when it reaches the last one.
		var first: CollisionProxy = basic_proxy(fx, MINOR)
		var tunnel: CollisionProxy = Kit.box(FIRST_ID + 1, [CollisionProxy.TAG_OVERHEAD],
				[first.s_max + 6.0, first.s_max + 21.0, lane_lateral(fx) - 1.0,
				lane_lateral(fx) + 1.0, 1.0, 3.0])
		var last: CollisionProxy = Kit.shape(Kit.LOW_BARRICADE).placed(FIRST_ID + 2,
				tunnel.s_max + 20.0, lane_lateral(fx))
		var proxies: Array[CollisionProxy] = [first, tunnel, last]
		var run: Dictionary = watch(fx, proxies, {}, quiet_ticks(fx))
		var harms: PackedInt32Array = ticks_with(run, HARM)
		var ids: PackedInt32Array = run["ids"]
		if not check_eq(harms.size(), 2, "hits of the run, %s" % note):
			continue
		check_eq([ids[harms[0]], ids[harms[1]]], [FIRST_ID, FIRST_ID + 2],
				"the proxies that hit: the long one in the middle never does, %s" % note)
		var overlaps: PackedInt32Array = run["overlaps"]
		var planned: int = (harms[0] + fx.ticks(PACK_SECONDS[MINOR])
				+ fx.ticks(PACK_PROTECTION_SECONDS))
		check(overlaps[planned] > 0, "the racer is under the long proxy in tick %d, %s"
				% [planned, note])
		var ends: PackedInt32Array = ticks_with(run, PROTECTION_ENDED)
		check_eq(ends.size(), 2, "times that a protection ended, %s" % note)
		if ends.size() == 2:
			check(ends[0] > planned and ends[0] < harms[1],
					"the first protection ends late, and before the last barricade, %s" % note)
			check_eq(overlaps[ends[0]], 0, "proxies overlapped when it ends, %s" % note)
			check_eq(overlaps[ends[0] - 1], 1, "proxies overlapped one tick before, %s" % note)
			check_eq(overlaps[ends[1]], 0, "proxies overlapped when the second ends, %s" % note)


func test_no_action_starts_in_a_recovery_and_a_kept_press_acts_after_it() -> void:
	var lane_start: int = MovementIntegrator.LANE_CHANGE_STARTED
	var jump_start: int = MovementIntegrator.JUMP_STARTED
	var slide_start: int = MovementIntegrator.SLIDE_STARTED
	for rate: int in Fixture.RATES:
		for kind: int in KINDS:
			var probe: Fixture = Fixture.new(rate)
			var note: String = "%s recovery, %s" % [KIND_NAMES[kind], probe.label()]
			var hit: int = probe.ticks(APPROACH_SECONDS) + (probe.params.coyote_ticks
					if kind == FALL else 0)
			var free: int = hit + probe.ticks(PACK_SECONDS[kind]) + 1
			var jump_buffer: int = probe.ticks(probe.config.jump_buffer_seconds)
			var slide_buffer: int = probe.ticks(probe.config.slide_buffer_seconds)
			var total: int = free + probe.ticks(2.0)
			check(free - jump_buffer > hit + 1 and free - slide_buffer > hit + 1,
					"the kept presses of this test come after the hit, %s" % note)
			# A lane press in the first tick of the recovery, and one in its last, are dropped.
			var run: Dictionary = watch_kind(rate, kind, {hit + 1: InputFrame.LANE_RIGHT,
					free - 1: InputFrame.LANE_LEFT}, total)
			check_eq(ticks_with(run, HARM), PackedInt32Array([hit]), "tick of the hit, %s" % note)
			check_eq(ticks_with(run, lane_start), PackedInt32Array(),
					"lane changes after lane presses in the recovery, %s" % note)
			# A jump press that is still kept in the first tick after the recovery jumps there.
			run = watch_kind(rate, kind, {free - jump_buffer: InputFrame.JUMP}, total)
			check_eq(ticks_with(run, jump_start), PackedInt32Array([free]),
					"jump after a press %d ticks before the recovery is over, %s"
					% [jump_buffer, note])
			run = watch_kind(rate, kind, {free - jump_buffer - 1: InputFrame.JUMP}, total)
			check_eq(ticks_with(run, jump_start), PackedInt32Array(),
					"jumps after a press one tick earlier, %s" % note)
			# The same for a slide press.
			run = watch_kind(rate, kind, {free - slide_buffer: InputFrame.SLIDE}, total)
			check_eq(ticks_with(run, slide_start), PackedInt32Array([free]),
					"slide after a press %d ticks before the recovery is over, %s"
					% [slide_buffer, note])
			run = watch_kind(rate, kind, {free - slide_buffer - 1: InputFrame.SLIDE}, total)
			check_eq(ticks_with(run, slide_start), PackedInt32Array(),
					"slides after a press one tick earlier, %s" % note)
			# In the protection every action starts as usual.
			run = watch_kind(rate, kind, {free: InputFrame.LANE_LEFT}, total)
			check_eq(ticks_with(run, lane_start), PackedInt32Array([free]),
					"lane change after a press in the first tick of the protection, %s" % note)
			var left: PackedInt32Array = run["protection_left"]
			check(left[free] > 0, "the racer is protected in that tick, %s" % note)


func test_ten_quiet_seconds_after_every_hazard_and_recovery() -> void:
	var cases: Array[Dictionary] = [
		{"name": "low barricade", "path": Kit.LOW_BARRICADE, "major": false},
		{"name": "low barricade, major", "path": Kit.LOW_BARRICADE, "major": true},
		{"name": "overhead sign", "path": Kit.OVERHEAD_SIGN, "major": false},
		{"name": "overhead sign, major", "path": Kit.OVERHEAD_SIGN, "major": true},
		{"name": "full blocker", "path": Kit.FULL_BLOCKER, "major": false},
		{"name": "full blocker, major", "path": Kit.FULL_BLOCKER, "major": true},
		{"name": "blocker on a schedule, minor", "path": Kit.SCHEDULED_BLOCKER, "major": false},
		{"name": "blocker on a schedule", "path": Kit.SCHEDULED_BLOCKER, "major": true},
		{"name": "gap", "path": Kit.GAP, "major": false},
	]
	# Every run of both rates is made here and stepped side by side (`watch_side_by_side`), then
	# judged here in the order of the runs (task 03-traversal-validation: the time of the default
	# run); a run is the run that it is alone.
	var plain: Array[Dictionary] = []
	var sides: Array[Dictionary] = []
	var runs: Array[Dictionary] = []
	for rate: int in Fixture.RATES:
		for case: Dictionary in cases:
			var fx: Fixture = Fixture.new(rate)
			var shape: CollisionProxy = Kit.shape(case["path"])
			shape.tags.erase(TAG_MAJOR)
			if case["major"]:
				shape.tags.append(TAG_MAJOR)
			var proxy: CollisionProxy = placed_ahead(fx, shape, FIRST_ID)
			var kind: int = MAJOR if case["major"] else MINOR
			if proxy.is_gap():
				kind = FALL
				fx.anchors = [RecoveryAnchor.create(0, proxy.s_min - ANCHOR_BACK,
						fx.params.middle_lane())]
			var run: Dictionary = {"fx": fx, "proxies": [proxy] as Array[CollisionProxy],
					"presses": {}, "count": quiet_ticks(fx)}
			runs.append(run)
			plain.append({"fx": fx, "run": run, "proxy": proxy, "kind": kind,
					"note": "%s, %s" % [case["name"], fx.label()]})
		# A full blocker that is hit from the side, in a lane change, minor and major.
		for major: bool in [false, true]:
			for direction: int in [-1, 1]:
				var fx: Fixture = Fixture.new(rate)
				var tags: Array[StringName] = [BLOCKS]
				if major:
					tags.append(TAG_MAJOR)
				var near: float = lane_lateral(fx) + float(direction) * (
						0.5 * fx.config.racer_width_m + SIDE_SHARE * fx.config.lane_width_m)
				var far: float = near + float(direction) * 2.0
				var wall: CollisionProxy = Kit.box(FIRST_ID, tags, [-10.0, 60.0, minf(near, far),
						maxf(near, far), 0.0, 3.0])
				var press_tick: int = fx.ticks(APPROACH_SECONDS)
				var press: int = InputFrame.LANE_RIGHT if direction > 0 else InputFrame.LANE_LEFT
				var run: Dictionary = {"fx": fx, "proxies": [wall] as Array[CollisionProxy],
						"presses": {press_tick: press}, "count": quiet_ticks(fx)}
				runs.append(run)
				sides.append({"fx": fx, "run": run, "wall": wall, "major": major,
						"direction": direction, "press_tick": press_tick,
						"note": "blocker beside the racer, %s, to the %s, %s" % [
						"major" if major else "minor", "right" if direction > 0 else "left",
						fx.label()]})
	watch_side_by_side(runs)
	for entry: Dictionary in plain:
		var fx: Fixture = entry["fx"]
		var note: String = entry["note"]
		var proxy: CollisionProxy = entry["proxy"]
		check_eq(proxy.problems(), PackedStringArray(), "problems of the proxy, %s" % note)
		var run: Dictionary = entry["run"]["result"]
		var found: Dictionary = check_recovery(fx, run, entry["kind"], note)
		var ids: PackedInt32Array = run["ids"]
		if int(found["hit_tick"]) >= 0:
			check_eq(ids[found["hit_tick"]], FIRST_ID, "proxy of the hit, %s" % note)
			check_eq(ids[found["recovery_end"]], FIRST_ID,
					"proxy named when the recovery ends, %s" % note)
	for entry: Dictionary in sides:
		var fx: Fixture = entry["fx"]
		var note: String = entry["note"]
		var wall: CollisionProxy = entry["wall"]
		var major: bool = entry["major"]
		var direction: int = entry["direction"]
		var press_tick: int = entry["press_tick"]
		var run: Dictionary = entry["run"]["result"]
		var found: Dictionary = check_recovery(fx, run, MAJOR if major else MINOR, note)
		var change: int = fx.ticks(fx.config.lane_change_seconds)
		check_eq(found["hit_tick"], press_tick + floori(SIDE_SHARE * float(change)),
				"tick of the hit: during the lane change, %s" % note)
		if int(found["hit_tick"]) < 0:
			continue
		# The racer ends on its own side of the wall, to the left as to the right: a stumble
		# turns the change back, and after a crash the racer lies between two lanes and stands
		# up in the free lane on its side of the lane of the wall, not in the lane beyond the
		# wall, which is free as well.
		var places: PackedFloat64Array = run["s"]
		var beyond: int = fx.params.middle_lane() + 2 * direction
		var there: PackedFloat64Array = Kit.volume([places[found["hit_tick"]],
				fx.lane_center(beyond), 0.0], fx.params, false)
		check(fx.params.is_lane(beyond) and not Kit.boxes_overlap(there,
				Kit.own_box(wall, fx.simulation, 0)),
				"the lane beyond the wall exists and is free, %s" % note)
		check_eq(fx.state.lane_from, fx.params.middle_lane(),
				"lane at the end: the one that the racer came from, %s" % note)
		check_eq(fx.state.lateral, lane_lateral(fx), "lateral at the end, %s" % note)


func test_a_blocker_that_is_back_at_the_crash_place_sends_the_racer_to_a_free_lane() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var note: String = fx.label()
		# One way of the blocker takes half the time of a major recovery: when the recovery
		# ends, the blocker is where it was when it hit, and moves the same way.
		var travel: float = 0.5 * PACK_SECONDS[MAJOR]
		check_eq(2 * fx.ticks(travel), fx.ticks(PACK_SECONDS[MAJOR]),
				"the blocker is back after the ticks of the recovery, %s" % note)
		var lane: int = fx.params.middle_lane()
		var made: Dictionary = returning_blocker(fx, travel, 1.0, lane_lateral(fx) - 1.0,
				lane_lateral(fx) + 1.0, [BLOCKS, TAG_MAJOR])
		var blocker: CollisionProxy = made["proxy"]
		var hit_tick: int = made["hit_tick"]
		var lasts: int = fx.ticks(PACK_SECONDS[MAJOR])
		fx.set_proxies([blocker])
		fx.run_to(hit_tick)
		fx.step()
		check(fx.happened(MovementIntegrator.HIT_MAJOR), "the crash is in tick %d, %s"
				% [hit_tick, note])
		check_near(fx.report.contact_fraction, 0.5, EPSILON, "share of that tick, %s" % note)
		var crash_s: float = fx.state.s
		fx.run_to(hit_tick + lasts)
		fx.step()
		check(fx.happened(RECOVERY_ENDED), "the recovery ends in tick %d, %s"
				% [hit_tick + lasts, note])
		check_eq(fx.report.proxy_id, FIRST_ID, "proxy named by that tick, %s" % note)
		# This suite's own look at the place of the crash, now that the recovery has ended.
		var box: PackedFloat64Array = Kit.own_box(blocker, fx.simulation, fx.tick)
		var old_place: PackedFloat64Array = Kit.volume([crash_s, fx.lane_center(lane), 0.0],
				fx.params, false)
		check(Kit.boxes_overlap(old_place, box),
				"the blocker covers the place of the crash again, %s" % note)
		check_eq(fx.state.s, crash_s, "the racer was not moved along the route, %s" % note)
		check_eq(fx.state.lane_from, lane - 1, "the racer stands up one lane to the left, %s"
				% note)
		check_eq(fx.state.lateral, fx.lane_center(lane - 1), "in the centre of that lane, %s"
				% note)
		check_eq(overlapped(fx, [blocker]), 0, "proxies that it overlaps there, %s" % note)
		# The whole run again, with the checks of every recovery: one hit in ten seconds.
		var again: Fixture = Fixture.new(rate)
		var found: Dictionary = check_recovery(again, watch(again, [blocker], {},
				quiet_ticks(again)), MAJOR, note)
		check_eq(found["hit_tick"], hit_tick, "tick of the crash in the second run, %s" % note)
		check_eq(again.state.lane_from, lane - 1, "lane at the end, %s" % note)


func test_a_racer_that_crashed_head_on_stands_up_beside_the_blocker() -> void:
	# After a head-on crash the front of the racer rests on the face of the blocker, give or
	# take a rounding error. Whichever way that error falls, the lane of a blocker that still
	# stands there is not free: the racer stands up in the nearest lane that is, the left one of
	# two at the same distance, and in its own lane only if no lane is free.
	check(HEAD_ON_AFTER_SECONDS > PACK_PROTECTION_SECONDS,
			"a head-on case runs on for longer than the protection")
	# Every case of both rates on a fixture of its own with its own proxies, made here (the shapes
	# come from the files); the crashes then run side by side (`side_by_side`: a case keeps its
	# whole state in its fixture and its result) and are judged here, rate by rate, when all of
	# them are there (task 03-traversal-validation: the time of the default run). A case is the
	# run that it is alone.
	var fixtures: Array[Fixture] = []
	var all_cases: Array[Dictionary] = []
	var all_proxies: Array[Array] = []
	var results: Array[Dictionary] = []
	for rate: int in Fixture.RATES:
		for case: Dictionary in head_on_cases(Fixture.new(rate)):
			var fx: Fixture = Fixture.new(rate)
			fixtures.append(fx)
			all_cases.append(case)
			all_proxies.append(head_on_proxies(fx, case))
			results.append({"crashed": false, "ended": false})
	side_by_side(func(index: int) -> void:
			head_on_crash(fixtures[index], all_cases[index], all_proxies[index], results[index]),
			fixtures.size())
	for rate: int in Fixture.RATES:
		var note: String = Fixture.new(rate).label()
		var cases: Array[Dictionary] = []
		var no_crash: int = 0
		var off_the_face: int = 0
		var wrong_lane: int = 0
		var in_front: int = 0
		var stays: int = 0
		var harmed: int = 0
		var not_clear: int = 0
		var first_wrong: String = ""
		for index: int in fixtures.size():
			var fx: Fixture = fixtures[index]
			if fx.simulation.ticks_per_second != rate:
				continue
			var case: Dictionary = all_cases[index]
			cases.append(case)
			var result: Dictionary = results[index]
			if not result["crashed"] or not result["ended"]:
				no_crash += 1
				continue
			if absf(result["front_error"]) > EPSILON:
				off_the_face += 1
			var lane: int = case["lane"]
			var wanted: int = expected_lane(fx.params.lane_count, lane, case["taken"])
			if wanted == lane:
				stays += 1
			# Beside the blockers the racer overlaps none of them, however the error fell.
			if (result["lane"] != wanted or not result["centred"]
					or (wanted != lane and result["overlaps"] != 0)):
				wrong_lane += 1
				if result["lane"] == lane:
					in_front += 1
				if first_wrong.is_empty():
					first_wrong = "lane %d and not %d in the case %s" % [result["lane"], wanted,
							case]
			if result["harms_after"] != 0:
				harmed += 1
			if not result["clear"]:
				not_clear += 1
		check_eq(no_crash, 0, "cases without the crash in the tick of the formula, of %d, %s"
				% [cases.size(), note])
		check_eq(off_the_face, 0, "crashes after which the front of the racer does not rest on "
				+ "the face of the blocker, %s" % note)
		check_eq(wrong_lane, 0, "cases in which the racer did not stand up in the centre of the "
				+ "nearest free lane, of %d; %d of them in front of the blocker; the first: %s; %s"
				% [cases.size(), in_front, first_wrong, note])
		check(stays >= cases.size() / 8 and stays <= cases.size() / 2,
				"cases in which no lane is free and the racer must keep its own: %d of %d, %s"
				% [stays, cases.size(), note])
		check_eq(harmed, 0, "cases with a hit or a fall after the recovery, %s" % note)
		check_eq(not_clear, 0, "cases in which the racer is not beyond the blocker, unprotected "
				+ "and clear of every proxy at the end, %s" % note)


func test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once() -> void:
	for rate: int in Fixture.RATES:
		for major: bool in [true, false]:
			var covered: int = 0
			var extended: int = 0
			for travel: float in TRAIN_TRAVEL_SECONDS:
				var fx: Fixture = Fixture.new(rate)
				var note: String = "%s train with ways of %s s, %s" % [
						"major" if major else "minor", travel, fx.label()]
				var tags: Array[StringName] = [BLOCKS]
				if major:
					tags.append(TAG_MAJOR)
				# The train is as wide as the track: no lane is free of it.
				var half_track: float = 0.5 * float(fx.params.lane_count) * fx.config.lane_width_m
				var made: Dictionary = returning_blocker(fx, travel, TRAIN_LENGTH, -half_track,
						half_track, tags)
				var train: CollisionProxy = made["proxy"]
				var kind: int = MAJOR if major else MINOR
				var run: Dictionary = watch(fx, [train], {}, quiet_ticks(fx))
				var found: Dictionary = check_recovery(fx, run, kind, note)
				if int(found["hit_tick"]) < 0:
					continue
				check_eq(found["hit_tick"], made["hit_tick"], "tick of the hit, %s" % note)
				check_eq(fx.state.lane_from, fx.params.middle_lane(),
						"the racer keeps its lane: no other is free, %s" % note)
				var overlaps: PackedInt32Array = run["overlaps"]
				if overlaps[found["recovery_end"]] > 0:
					covered += 1
				var planned: int = (int(found["hit_tick"]) + fx.ticks(PACK_SECONDS[kind])
						+ fx.ticks(PACK_PROTECTION_SECONDS))
				if int(found["protection_end"]) > planned:
					extended += 1
			var which: String = "%s trains at %d ticks per second" % [
					"major" if major else "minor", rate]
			check(covered >= 1, "%s that covered the racer when its recovery ended: %d"
					% [which, covered])
			# A racer that stumbles runs on and leaves the train behind; only one that waits
			# after a crash is sure to be under some train when its protection would end.
			if major:
				check(extended >= 1, "%s that covered the racer when its protection would have "
						% which + "ended: %d" % extended)
		# A train that is faster than a racer and sweeps its stretch once in two seconds. The
		# racer meets it near the far end of that stretch, so the train comes over the racer
		# again, from behind or head-on, after the protection has ended and before the racer has
		# left the stretch. Neither the protection nor the safe placement helps there: only the
		# rule of the spent proxy keeps the train from hitting a second time (TD-031 item 8).
		for major: bool in [true, false]:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "%s train at %s m/s, %s" % ["major" if major else "minor",
					SWEEPER_SPEED, fx.label()]
			var tags: Array[StringName] = [BLOCKS]
			if major:
				tags.append(TAG_MAJOR)
			var half_track: float = 0.5 * float(fx.params.lane_count) * fx.config.lane_width_m
			var way: int = fx.ticks(SWEEPER_TRAVEL_SECONDS)
			var per_tick: float = SWEEPER_SPEED * fx.simulation.tick_seconds()
			# The front of the racer meets the near face in the middle of a tick, an eighth of
			# a way before the train turns at the far end of its first way.
			var wanted: float = float(way - way / 8) + 0.5
			var face: float = front_place(fx, wanted) + per_tick * wanted
			var sweeper: CollisionProxy = Kit.box(FIRST_ID, tags, [face, face + SWEEPER_LENGTH,
					-half_track, half_track, 0.0, 3.0])
			sweeper.schedule = Kit.schedule(0.0, SWEEPER_TRAVEL_SECONDS,
					[-per_tick * float(way), 0.0, 0.0], true)
			check_eq(sweeper.problems(), PackedStringArray(), "problems of the train, %s" % note)
			var run: Dictionary = watch(fx, [sweeper], {}, quiet_ticks(fx))
			var found: Dictionary = check_recovery(fx, run, MAJOR if major else MINOR, note)
			if int(found["hit_tick"]) < 0:
				continue
			check_eq(found["hit_tick"], floori(wanted), "tick of the hit, %s" % note)
			var meetings: int = meetings_after(run, found["protection_end"])
			check(meetings >= 1, "times that the train came over the racer again after the "
					+ "protection had ended: %d, %s" % [meetings, note])


func test_a_racer_that_runs_into_a_gap_falls_when_the_coyote_time_is_over() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var note: String = fx.label()
		var lane: int = fx.params.middle_lane()
		var gap: CollisionProxy = basic_proxy(fx, FALL)
		var anchor: RecoveryAnchor = fx.anchors[0]
		fx.set_proxies([gap])
		var lost: int = fx.ticks(APPROACH_SECONDS)
		var coyote: int = fx.ticks(fx.config.coyote_seconds)
		fx.run_to(lost)
		var s_before: float = fx.state.s
		fx.step()
		check_eq(fx.events, MovementIntegrator.LEFT_GROUND, "events of tick %d, %s" % [lost, note])
		check(s_before < gap.s_min and fx.state.s > gap.s_min,
				"the racer crossed the edge of the gap in that tick, %s" % note)
		check_eq(fx.state.mode, MotionState.Mode.AIRBORNE, "mode over the gap, %s" % note)
		check_eq(fx.state.coyote_ticks_left, coyote, "coyote ticks, %s" % note)
		check_eq(fx.state.ground_lost_proxy_id, FIRST_ID, "gap that took the ground, %s" % note)
		check_eq(fx.state.ground_lost_s, s_before, "place where the ground was lost, %s" % note)
		var seen: int = fx.run_to(lost + coyote)
		check_eq(seen, 0, "events while the coyote time runs, %s" % note)
		check(fx.state.height < 0.0 and fx.state.s > gap.s_min and fx.state.s < gap.s_max,
				"the racer sinks inside the gap, %s" % note)
		check_eq(fx.state.recovery, NONE, "no recovery runs yet, %s" % note)
		fx.step()
		check_eq(fx.events, MovementIntegrator.FELL, "events of tick %d, %s"
				% [lost + coyote, note])
		check_eq(fx.report.proxy_id, FIRST_ID, "proxy of the fall, %s" % note)
		check_eq(fx.report.anchor_index, 0, "anchor of the fall, %s" % note)
		check_eq(fx.report.tick, lost + coyote, "tick of the report, %s" % note)
		check_eq(fx.state.s, anchor.s, "the racer is at the anchor, %s" % note)
		check(fx.state.s <= gap.s_min and fx.state.s <= s_before,
				"the anchor is not ahead of the gap or of the place of the fall, %s" % note)
		check_eq(fx.state.lateral, fx.lane_center(anchor.lane), "in the lane of the anchor, %s"
				% note)
		check_eq([fx.state.lane_from, fx.state.lane_to], [anchor.lane, anchor.lane],
				"lanes of the state, %s" % note)
		check_eq([fx.state.height, fx.state.forward_speed, fx.state.vertical_speed],
				[0.0, 0.0, 0.0], "height and speeds, %s" % note)
		check_eq(fx.state.mode, MotionState.Mode.RECOVERING, "mode, %s" % note)
		check_eq(fx.state.recovery, FALL, "recovery, %s" % note)
		check_eq(fx.state.recovery_ticks_left, fx.ticks(PACK_SECONDS[FALL]),
				"ticks of the recovery, %s" % note)
		check_eq(fx.state.spent_proxy_id, FIRST_ID, "proxy that the state remembers, %s" % note)
		check(anchor.lane != lane, "the anchor of this test lies in another lane, %s" % note)
		# A jump in the last tick of the coyote time carries the racer across.
		var saved: Dictionary = watch_kind(rate, FALL, {lost + coyote: InputFrame.JUMP},
				quiet_ticks(fx))
		check_eq(ticks_with(saved, MovementIntegrator.JUMP_STARTED),
				PackedInt32Array([lost + coyote]), "jump in the last coyote tick, %s" % note)
		check_eq(ticks_with(saved, HARM), PackedInt32Array(), "falls after that jump, %s" % note)
		check_eq(ticks_with(saved, MovementIntegrator.LANDED).size(), 1, "landings, %s" % note)


func test_the_anchor_of_a_fall_is_the_last_one_that_is_not_ahead() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var lane: int = probe.params.middle_lane()
		var last_lane: int = probe.params.lane_count - 1
		var gap: CollisionProxy = basic_proxy(probe, FALL)
		var edge: float = gap.s_min
		# Each case: the anchors as route, place and lane; the index that the fall must report;
		# the place and the lane in which the racer must stand.
		var cases: Array[Dictionary] = [
			{"name": "several anchors", "anchors": [[0, edge - 30.0, 1], [0, edge - 8.0, 3],
					[1, edge - 2.0, 0], [0, edge + 1.0, 2], [0, edge + 20.0, 2],
					[0, edge - 8.0, 4]], "index": 1, "s": edge - 8.0, "lane": 3},
			{"name": "an anchor on the edge of the gap", "anchors": [[0, edge - 8.0, 2],
					[0, edge, 1]], "index": 1, "s": edge, "lane": 1},
			{"name": "anchors ahead and on another route only", "anchors": [[0, edge + 0.5, 1],
					[1, edge - 5.0, 1]], "index": -1, "s": edge, "lane": lane},
			{"name": "no anchor", "anchors": [], "index": -1, "s": edge, "lane": lane},
			{"name": "an anchor whose lane is right of the track", "anchors":
					[[0, edge - 8.0, 99]], "index": 0, "s": edge - 8.0, "lane": last_lane},
			{"name": "an anchor whose lane is left of the track", "anchors":
					[[0, edge - 8.0, -3]], "index": 0, "s": edge - 8.0, "lane": 0},
		]
		for case: Dictionary in cases:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "%s, %s" % [case["name"], fx.label()]
			var anchors: Array[RecoveryAnchor] = [null]
			for values: Array in case["anchors"]:
				anchors.append(RecoveryAnchor.create(values[0], values[1], values[2]))
			fx.anchors = anchors
			var run: Dictionary = watch(fx, [gap], {}, quiet_ticks(fx))
			var found: Dictionary = check_recovery(fx, run, FALL, note)
			var fall_tick: int = found["hit_tick"]
			if fall_tick < 0:
				continue
			var reported: PackedInt32Array = run["anchor_indices"]
			var places: PackedFloat64Array = run["s"]
			# The list of this test starts with an empty entry, which is passed over.
			var expected: int = int(case["index"]) + 1 if int(case["index"]) >= 0 else -1
			check_eq(reported[fall_tick], expected, "anchor that the fall reports, %s" % note)
			check_eq(places[fall_tick], case["s"], "place of the racer after the fall, %s" % note)
			check(places[fall_tick] <= edge and places[fall_tick] < places[fall_tick - 1],
					"it is not ahead of the gap or of the place of the fall, %s" % note)
			var lanes: PackedInt32Array = run["lanes"]
			check_eq(lanes[fall_tick], case["lane"], "lane of the racer after the fall, %s" % note)
			# The gap is spent: the racer runs across it and on.
			check_eq(ticks_with(run, MovementIntegrator.LEFT_GROUND).size(), 1,
					"times that the racer lost the ground in ten seconds, %s" % note)
			check(fx.state.s > gap.s_max + 20.0, "the racer is far beyond the gap, %s" % note)


func test_a_jump_across_a_gap_clears_it_and_one_that_lands_in_it_falls() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var note: String = probe.label()
		var gap: CollisionProxy = basic_proxy(probe, FALL)
		var air: int = probe.ticks(probe.config.jump_air_seconds)
		# A jump pressed in tick p lands at the end of tick p + N - 1, where the racer has run
		# d * (p + N). The first jump that clears the gap lands on its far edge or behind it.
		var first_clear: int = ceili(gap.s_max / step_of(probe) - float(air))
		var landing: float = gap.s_max / step_of(probe) - float(air)
		check(absf(landing - roundf(landing)) >= 0.15,
				"the case does not sit on a whole tick: %s, %s" % [landing, note])
		check(float(first_clear) * step_of(probe) < gap.s_min,
				"that jump starts before the gap, %s" % note)
		var clear: Dictionary = watch_kind(rate, FALL, {first_clear: InputFrame.JUMP},
				quiet_ticks(probe))
		check_eq(ticks_with(clear, HARM), PackedInt32Array(),
				"falls after a jump in tick %d, %s" % [first_clear, note])
		check_eq(ticks_with(clear, MovementIntegrator.LANDED),
				PackedInt32Array([first_clear + air - 1]), "tick of the landing, %s" % note)
		check_eq(ticks_with(clear, MovementIntegrator.LEFT_GROUND), PackedInt32Array(),
				"ticks in which the racer ran off the ground, %s" % note)
		var short: Dictionary = watch_kind(rate, FALL, {first_clear - 1: InputFrame.JUMP},
				quiet_ticks(probe))
		var falls: PackedInt32Array = ticks_with(short, MovementIntegrator.FELL)
		check_eq(ticks_with(short, HARM), falls, "the only harm is a fall, %s" % note)
		if check_eq(falls.size(), 1, "falls after a jump one tick earlier, %s" % note):
			# The racer comes down in tick p + N - 1, and the fall is declared in that tick: it
			# does not wait for the racer to sink, or the racer could reach the far edge.
			var down: int = first_clear - 1 + air - 1
			check_eq(falls[0], down, "tick of the fall: the tick in which the jump comes down, %s"
					% note)
			var places: PackedFloat64Array = short["s"]
			check_eq(places[falls[0]], gap.s_min - ANCHOR_BACK, "the racer is at the anchor, %s"
					% note)
			check(places[falls[0] - 1] > gap.s_min and places[falls[0] - 1] < gap.s_max,
					"it came down inside the gap, %s" % note)
		check_eq(ticks_with(short, MovementIntegrator.LANDED), PackedInt32Array(),
				"landings of the short jump, %s" % note)


func test_a_lane_change_into_a_gap_falls_and_the_anchor_is_behind_the_gap() -> void:
	for rate: int in Fixture.RATES:
		for direction: int in [-1, 1]:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "to the %s, %s" % ["right" if direction > 0 else "left", fx.label()]
			var lane: int = fx.params.middle_lane()
			# A gap beside the racer: its near side lies the share `SIDE_SHARE` of a lane
			# width from the racer, its far side at the far side of the next lane.
			var near: float = lane_lateral(fx) + float(direction) * SIDE_SHARE * (
					fx.config.lane_width_m)
			var far: float = lane_lateral(fx) + float(direction) * 1.5 * fx.config.lane_width_m
			var gap: CollisionProxy = Kit.box(FIRST_ID, [TAG_GAP], [5.0, 45.0, minf(near, far),
					maxf(near, far), 0.0, 0.0])
			# One anchor behind the gap, and one beside it: behind the racer, but not behind
			# the edge of the gap.
			fx.anchors = [RecoveryAnchor.create(0, 2.0, lane), RecoveryAnchor.create(0, 10.0, lane)]
			var press_tick: int = fx.ticks(APPROACH_SECONDS)
			var press: int = InputFrame.LANE_RIGHT if direction > 0 else InputFrame.LANE_LEFT
			var run: Dictionary = watch(fx, [gap], {press_tick: press}, quiet_ticks(fx))
			var found: Dictionary = check_recovery(fx, run, FALL, note)
			var change: int = fx.ticks(fx.config.lane_change_seconds)
			var lost: int = press_tick + floori(SIDE_SHARE * float(change))
			check_eq(ticks_with(run, MovementIntegrator.LEFT_GROUND), PackedInt32Array([lost]),
					"tick in which the racer lost the ground: during the change, %s" % note)
			check_eq(found["hit_tick"], lost + fx.params.coyote_ticks, "tick of the fall, %s"
					% note)
			if int(found["hit_tick"]) < 0:
				continue
			var places: PackedFloat64Array = run["s"]
			var reported: PackedInt32Array = run["anchor_indices"]
			check(places[lost] > 10.0, "the racer was beside the gap, beyond both anchors, %s"
					% note)
			check_eq(reported[found["hit_tick"]], 0, "anchor of the fall, %s" % note)
			check_eq(places[found["hit_tick"]], 2.0, "place after the fall, %s" % note)
			check_eq(fx.state.lane_from, lane, "the racer runs on in the lane of the anchor, %s"
					% note)


func test_two_racers_at_one_place_do_not_change_each_other() -> void:
	for rate: int in Fixture.RATES:
		var pair: Fixture = Fixture.new(rate)
		var note: String = pair.label()
		var course: Array[CollisionProxy] = pair_course(pair)
		# The anchor of the gap lies in the lane of the gap, behind the blocker of the crash.
		var anchors: Array[RecoveryAnchor] = [RecoveryAnchor.create(0, 30.0,
				pair.params.middle_lane() - 1)]
		pair.set_proxies(course)
		pair.anchors = anchors
		# The second racer of the pair: its own state and report, everything else shared.
		var other: MotionState = MotionState.new()
		other.copy_from(pair.state)
		var other_report: StepReport = StepReport.new()
		var solo_first: Fixture = Fixture.new(rate)
		var solo_second: Fixture = Fixture.new(rate)
		for solo: Fixture in [solo_first, solo_second]:
			solo.set_proxies(course)
			solo.anchors = anchors
		var jump_tick: int = pair.ticks(APPROACH_SECONDS) - pair.ticks(0.2)
		var differences: int = 0
		var together: int = 0
		var harms_first: int = 0
		var harms_second: int = 0
		for tick: int in pair.ticks(15.0):
			# The first racer jumps the first barricade; the second one does nothing at all.
			var pressed: int = InputFrame.JUMP if tick == jump_tick else 0
			var first_events: int = pair.step(pressed)
			var second_events: int = pair.integrator.step_on_course(other,
					InputFrame.create(tick, 0, 0), pair.multiplier, tick, pair.hazards,
					pair.anchors, other_report)
			if (solo_first.step(pressed) != first_events
					or solo_first.state.to_bytes() != pair.state.to_bytes()):
				differences += 1
			if (solo_second.step() != second_events
					or solo_second.state.to_bytes() != other.to_bytes()
					or solo_second.report.proxy_id != other_report.proxy_id):
				differences += 1
			harms_first += 1 if (first_events & HARM) != 0 else 0
			harms_second += 1 if (second_events & HARM) != 0 else 0
			var first_volume: PackedFloat64Array = Kit.volume([pair.state.s, pair.state.lateral,
					pair.state.height], pair.params, pair.state.low_profile)
			var second_volume: PackedFloat64Array = Kit.volume([other.s, other.lateral,
					other.height], pair.params, other.low_profile)
			if Kit.boxes_overlap(first_volume, second_volume):
				together += 1
		check_eq(differences, 0, "ticks in which a racer of the pair differs from its run "
				+ "alone, %s" % note)
		check(together >= pair.ticks(0.5), "ticks in which the two volumes overlapped: %d, %s"
				% [together, note])
		check(harms_first >= 2 and harms_second >= 3 and harms_first != harms_second,
				"hits and falls of the two: %d and %d, %s" % [harms_first, harms_second, note])
		check(pair.state.s != other.s, "the two are at different places at the end, %s" % note)


## Ticks of one run: the approach and the quiet seconds after the hit.
func quiet_ticks(fx: Fixture) -> int:
	return fx.ticks(APPROACH_SECONDS + QUIET_SECONDS)


func step_of(fx: Fixture) -> float:
	return fx.config.base_speed_mps * fx.simulation.tick_seconds()


func lane_lateral(fx: Fixture) -> float:
	return fx.lane_center(fx.params.middle_lane())


## Where the front of a racer that runs at the base speed from s = 0 is after `ticks` ticks.
func front_place(fx: Fixture, ticks: float) -> float:
	return 0.5 * fx.config.racer_length_m + step_of(fx) * ticks


## A shape of resources/obstacles/ in the lane of the racer, so far ahead that the racer meets
## it `APPROACH_SECONDS` and half a tick after the start: the front of the racer the near face
## of a solid proxy, the racer itself the near edge of a gap. A proxy on a schedule is then on
## its first way, towards the racer.
func placed_ahead(fx: Fixture, shape: CollisionProxy, id: int) -> CollisionProxy:
	var wanted: float = float(fx.ticks(APPROACH_SECONDS)) + 0.5
	var face: float = front_place(fx, wanted)
	if shape.is_gap():
		face = step_of(fx) * wanted
	elif shape.schedule != null:
		var rate: float = float(fx.simulation.ticks_per_second)
		var first: int = roundi(shape.schedule.start_seconds * rate)
		var way: int = fx.ticks(shape.schedule.travel_seconds)
		face += -shape.schedule.delta_s / float(way) * (wanted - float(first))
	return shape.placed(id, face - shape.s_min, lane_lateral(fx))


## The proxy of the plain case of each recovery: a low barricade, a full blocker that is a
## major impact, or the gap, with an anchor `ANCHOR_BACK` behind it in the lane left of the
## racer's (set on the fixture).
func basic_proxy(fx: Fixture, kind: int) -> CollisionProxy:
	if kind == MINOR:
		return placed_ahead(fx, Kit.shape(Kit.LOW_BARRICADE), FIRST_ID)
	if kind == MAJOR:
		var shape: CollisionProxy = Kit.shape(Kit.FULL_BLOCKER)
		shape.tags.append(TAG_MAJOR)
		return placed_ahead(fx, shape, FIRST_ID)
	var gap: CollisionProxy = placed_ahead(fx, Kit.shape(Kit.GAP), FIRST_ID)
	fx.anchors = [RecoveryAnchor.create(0, gap.s_min - ANCHOR_BACK, fx.params.middle_lane() - 1)]
	return gap


## A run of the plain case of a recovery on a new fixture, with the given presses.
func watch_kind(rate: int, kind: int, presses: Dictionary, count: int) -> Dictionary:
	var fx: Fixture = Fixture.new(rate)
	return watch(fx, [basic_proxy(fx, kind)], presses, count)


## A box that moves back and forth along the route at the base speed of the racer, with ways of
## `travel_seconds`, placed so that the front of the racer meets its near face in the middle of
## a tick of its third way, which leads towards the racer. Returns the proxy and that tick.
func returning_blocker(fx: Fixture, travel_seconds: float, length: float, lateral_min: float,
		lateral_max: float, tags: Array[StringName]) -> Dictionary:
	var way: int = fx.ticks(travel_seconds)
	var wanted: float = float(2 * way + way / 4) + 0.5
	var face: float = front_place(fx, wanted) + step_of(fx) * (wanted - float(2 * way))
	var proxy: CollisionProxy = Kit.box(FIRST_ID, tags, [face, face + length, lateral_min,
			lateral_max, 0.0, 3.0])
	proxy.schedule = Kit.schedule(0.0, travel_seconds, [-step_of(fx) * float(way), 0.0, 0.0],
			true)
	return {"proxy": proxy, "hit_tick": floori(wanted)}


## The head-on cases of one tick rate: every combination of the lane of the racer and the other
## lanes that hold a blocker of their own (the middle lane with none, with the lane on its
## left, with the lanes on both sides and with every other lane; the two outer lanes with
## none), the speed (base speed, speed cap), the time of the approach and the share of a tick
## at which the racer reaches the blocker.
func head_on_cases(fx: Fixture) -> Array[Dictionary]:
	var cases: Array[Dictionary] = []
	var count: int = fx.params.lane_count
	var middle: int = fx.params.middle_lane()
	var every_other: PackedInt32Array = PackedInt32Array()
	for other: int in count:
		if other != middle:
			every_other.append(other)
	var settings: Array[Dictionary] = [
		{"lane": middle, "taken": PackedInt32Array()},
		{"lane": middle, "taken": PackedInt32Array([middle - 1])},
		{"lane": middle, "taken": PackedInt32Array([middle - 1, middle + 1])},
		{"lane": middle, "taken": every_other},
		{"lane": 0, "taken": PackedInt32Array()},
		{"lane": count - 1, "taken": PackedInt32Array()},
	]
	for setting: Dictionary in settings:
		for speed: float in [fx.config.base_speed_mps, fx.config.speed_cap_mps]:
			for seconds: float in HEAD_ON_APPROACH_SECONDS:
				for share: float in HEAD_ON_SHARES:
					cases.append({"lane": setting["lane"], "taken": setting["taken"],
							"speed": speed, "arrival": float(fx.ticks(seconds)) + share})
	return cases


## The proxies of one head-on case: a full blocker that is a major impact in the lane of the
## racer, first, and a full blocker of its own at the same place in each lane of `taken`; the
## racer that holds the speed of the case reaches them `arrival` ticks after the start.
func head_on_proxies(fx: Fixture, case: Dictionary) -> Array[CollisionProxy]:
	var speed: float = case["speed"]
	var arrival: float = case["arrival"]
	var taken: PackedInt32Array = case["taken"]
	var half_length: float = 0.5 * fx.config.racer_length_m
	var face: float = half_length + speed * fx.simulation.tick_seconds() * arrival
	var shape: CollisionProxy = Kit.shape(Kit.FULL_BLOCKER)
	var crash: CollisionProxy = shape.placed(FIRST_ID, face - shape.s_min,
			fx.lane_center(case["lane"]))
	crash.tags.append(TAG_MAJOR)
	var proxies: Array[CollisionProxy] = [crash]
	for other: int in taken:
		if fx.params.is_lane(other):
			proxies.append(shape.placed(FIRST_ID + 1 + other, face - shape.s_min,
					fx.lane_center(other)))
	return proxies


## Runs one head-on case on a new fixture with the proxies of `head_on_proxies`: the racer holds
## the speed of the case and reaches the blocker `arrival` ticks after the start. The run ends
## `HEAD_ON_AFTER_SECONDS` after the recovery. Writes into `result` whether the crash came in
## the tick of the formula, how far the front of the racer then rested from the face of the
## blocker, where the racer stood when the recovery ended, and how the run went on. Loads no
## file and calls no check: the cases run side by side.
func head_on_crash(fx: Fixture, case: Dictionary, proxies: Array[CollisionProxy],
		result: Dictionary) -> void:
	var lane: int = case["lane"]
	var speed: float = case["speed"]
	var arrival: float = case["arrival"]
	var half_length: float = 0.5 * fx.config.racer_length_m
	var face: float = half_length + speed * fx.simulation.tick_seconds() * arrival
	var crash: CollisionProxy = proxies[0]
	fx.place(lane, false)
	fx.hold_speed(speed)
	fx.set_proxies(proxies)
	fx.run_to(floori(arrival))
	fx.step()
	if not fx.happened(MovementIntegrator.HIT_MAJOR) or fx.report.proxy_id != FIRST_ID:
		return
	result["crashed"] = true
	result["front_error"] = fx.state.s + half_length - face
	fx.run(fx.ticks(PACK_SECONDS[MAJOR]) - 1)
	fx.step()
	result["ended"] = fx.happened(RECOVERY_ENDED)
	result["lane"] = fx.state.lane_from
	result["centred"] = (not fx.state.is_changing_lane()
			and fx.state.lateral == fx.lane_center(fx.state.lane_from))
	result["overlaps"] = overlapped(fx, proxies)
	result["harms_after"] = fx.run(fx.ticks(HEAD_ON_AFTER_SECONDS)) & HARM
	result["clear"] = (not fx.state.is_protected() and overlapped(fx, proxies) == 0
			and fx.state.s - half_length > crash.s_max)


## `watch` for every run of `runs` (`fx`, `proxies`, `presses`, `count`, each run on a fixture of
## its own), side by side; the result of each goes into its `result`.
func watch_side_by_side(runs: Array[Dictionary]) -> void:
	side_by_side(func(index: int) -> void:
			var run: Dictionary = runs[index]
			run["result"] = watch(run["fx"], run["proxies"], run["presses"], run["count"]),
			runs.size())


## Calls `job` once with each number from 0 to `count - 1`, side by side on the worker threads of
## the engine, and returns when every call has returned (as in test_no_tunnelling.gd: a job reads
## and writes the objects of its own number alone, loads no file and calls no check).
func side_by_side(job: Callable, count: int) -> void:
	if count <= 0:
		return
	var group: int = WorkerThreadPool.add_group_task(job, count)
	WorkerThreadPool.wait_for_group_task_completion(group)


## The lane in which a racer that lies in the centre of `lane` must stand up after a crash when
## its own lane and the lanes of `taken` are not free: the nearest other lane, the left one of
## two at the same distance; its own lane if there is none. This suite's own reading of TD-031
## item 4 for a head-on crash (a racer that lies between two lanes: the side cases of
## `test_ten_quiet_seconds_after_every_hazard_and_recovery`).
func expected_lane(lane_count: int, lane: int, taken: PackedInt32Array) -> int:
	for distance: int in range(1, lane_count):
		for candidate: int in [lane - distance, lane + distance]:
			if candidate >= 0 and candidate < lane_count and not taken.has(candidate):
				return candidate
	return lane


## A course for two racers: a low barricade and a major blocker in the lane of the racers, and
## a gap and a blocker on a schedule in the lane on its left, in which the racers stand up
## after their crash.
func pair_course(fx: Fixture) -> Array[CollisionProxy]:
	var lateral: float = lane_lateral(fx)
	var beside: float = fx.lane_center(fx.params.middle_lane() - 1)
	var start: float = front_place(fx, float(fx.ticks(APPROACH_SECONDS)) + 0.5)
	var crash: CollisionProxy = Kit.shape(Kit.FULL_BLOCKER)
	crash.tags.append(TAG_MAJOR)
	return [
		Kit.shape(Kit.LOW_BARRICADE).placed(FIRST_ID, start + 0.2, lateral),
		crash.placed(FIRST_ID + 1, start + 25.0, lateral),
		Kit.shape(Kit.GAP).placed(FIRST_ID + 2, start + 50.0, beside),
		Kit.shape(Kit.SCHEDULED_BLOCKER).placed(FIRST_ID + 3, start + 90.0, beside),
	]


## The number of proxies that the racer of the fixture overlaps where it is now, at the end of
## the last tick: a solid proxy with its volume, a gap with its place alone.
##
## Written out by task 03-test-time-budget, with the arithmetic of hazard_kit.gd: the volume of
## the racer as `Kit.volume` gives it, the box of a proxy as `Kit.own_box` gives it (its authored
## bounds plus its share of the displacement of each axis), and the comparisons of
## `Kit.footprint_holds` and `Kit.boxes_overlap`, without building the lists of six bounds.
func overlapped(fx: Fixture, proxies: Array[CollisionProxy]) -> int:
	var s: float = fx.state.s
	var lateral: float = fx.state.lateral
	var height: float = fx.state.height
	var half_length: float = 0.5 * fx.params.racer_length
	var half_width: float = 0.5 * fx.params.racer_width
	var rear: float = s - half_length
	var front: float = s + half_length
	var side_low: float = lateral - half_width
	var side_high: float = lateral + half_width
	var top: float = height + fx.params.body_height(fx.state.low_profile)
	var count: int = 0
	for proxy: CollisionProxy in proxies:
		var s_min: float = proxy.s_min
		var s_max: float = proxy.s_max
		var lateral_min: float = proxy.lateral_min
		var lateral_max: float = proxy.lateral_max
		var height_min: float = proxy.height_min
		var height_max: float = proxy.height_max
		var plan: ProxySchedule = proxy.schedule
		if plan != null:
			var share: float = Kit.own_share(plan, fx.simulation, fx.tick)
			var along: float = plan.delta_s * share
			var across: float = plan.delta_lateral * share
			var upward: float = plan.delta_height * share
			s_min += along
			s_max += along
			lateral_min += across
			lateral_max += across
			height_min += upward
			height_max += upward
		if proxy.has_tag(TAG_GAP):
			if s > s_min and s < s_max and lateral > lateral_min and lateral < lateral_max:
				count += 1
		elif not (rear >= s_max or s_min >= front or side_low >= lateral_max
				or lateral_min >= side_high or height >= height_max or height_min >= top):
			count += 1
	return count


## Runs `count` ticks from tick 0 on a course of the given proxies, with the given presses per
## tick. Returns one value per tick: the events, the proxy and the anchor that the report
## named, and of the state after the tick the place, the lane, the speed, the mode, the
## recovery, the two counters and the number of proxies that the racer overlaps.
func watch(fx: Fixture, proxies: Array[CollisionProxy], presses: Dictionary,
		count: int) -> Dictionary:
	fx.set_proxies(proxies)
	var events: PackedInt32Array = PackedInt32Array()
	var ids: PackedInt32Array = PackedInt32Array()
	var anchor_indices: PackedInt32Array = PackedInt32Array()
	var places: PackedFloat64Array = PackedFloat64Array()
	var lanes: PackedInt32Array = PackedInt32Array()
	var speeds: PackedFloat64Array = PackedFloat64Array()
	var modes: PackedInt32Array = PackedInt32Array()
	var recoveries: PackedInt32Array = PackedInt32Array()
	var recovery_left: PackedInt32Array = PackedInt32Array()
	var protection_left: PackedInt32Array = PackedInt32Array()
	var overlaps: PackedInt32Array = PackedInt32Array()
	for tick: int in count:
		events.append(fx.step(presses.get(tick, 0)))
		ids.append(fx.report.proxy_id)
		anchor_indices.append(fx.report.anchor_index)
		places.append(fx.state.s)
		lanes.append(fx.state.lane_to)
		speeds.append(fx.state.forward_speed)
		modes.append(fx.state.mode)
		recoveries.append(fx.state.recovery)
		recovery_left.append(fx.state.recovery_ticks_left)
		protection_left.append(fx.state.protection_ticks_left)
		overlaps.append(overlapped(fx, proxies))
	return {"events": events, "ids": ids, "anchor_indices": anchor_indices, "s": places,
			"lanes": lanes, "speeds": speeds, "modes": modes, "recoveries": recoveries,
			"recovery_left": recovery_left, "protection_left": protection_left,
			"overlaps": overlaps}


## How often a proxy came over the racer after tick `from` of a run: the ticks at whose end the
## racer overlaps a proxy and did not at the end of the tick before.
func meetings_after(run: Dictionary, from: int) -> int:
	var overlaps: PackedInt32Array = run["overlaps"]
	var count: int = 0
	for tick: int in range(from + 1, overlaps.size()):
		if overlaps[tick] > 0 and overlaps[tick - 1] == 0:
			count += 1
	return count


## The ticks of a run whose events hold at least one of the given bits.
func ticks_with(run: Dictionary, bits: int) -> PackedInt32Array:
	var events: PackedInt32Array = run["events"]
	var ticks: PackedInt32Array = PackedInt32Array()
	for tick: int in events.size():
		if (events[tick] & bits) != 0:
			ticks.append(tick)
	return ticks


## What every run with one hit or fall must show: the kind of the hit, the recovery for its
## ticks, then the protection for its ticks and for as long as the racer overlaps a proxy, no
## second hit, and forward progress to the end of the run. Returns the ticks of the hit, of the
## end of the recovery and of the end of the protection; -1 for each if the run has not
## exactly one hit.
func check_recovery(fx: Fixture, run: Dictionary, kind: int, note: String) -> Dictionary:
	var found: Dictionary = {"hit_tick": -1, "recovery_end": -1, "protection_end": -1}
	var events: PackedInt32Array = run["events"]
	var harms: PackedInt32Array = ticks_with(run, HARM)
	if not check_eq(harms.size(), 1, "hits and falls in the run: each proxy at most once, %s"
			% note):
		return found
	var hit_tick: int = harms[0]
	var lasts: int = fx.ticks(PACK_SECONDS[kind])
	var protects: int = fx.ticks(PACK_PROTECTION_SECONDS)
	var last: int = events.size() - 1
	check_eq(events[hit_tick] & HARM, KIND_EVENTS[kind], "kind of the hit, %s" % note)
	check_eq(ticks_with(run, RECOVERY_ENDED), PackedInt32Array([hit_tick + lasts]),
			"tick in which the recovery ends: %d ticks after tick %d, %s"
			% [lasts, hit_tick, note])
	# The recovery: its counter falls by one per tick, and its kind stays until it is over.
	var recovery_left: PackedInt32Array = run["recovery_left"]
	var recoveries: PackedInt32Array = run["recoveries"]
	var wrong: int = 0
	for index: int in lasts + 1:
		if recovery_left[hit_tick + index] != lasts - index:
			wrong += 1
		if recoveries[hit_tick + index] != (kind if index < lasts else NONE):
			wrong += 1
	check_eq(wrong, 0, "states of the recovery with another counter or kind, %s" % note)
	# The protection: the first tick from its planned end on at whose end this suite finds
	# the racer clear of every proxy.
	var overlaps: PackedInt32Array = run["overlaps"]
	var planned: int = hit_tick + lasts + protects
	var end_tick: int = planned
	while end_tick < last and overlaps[end_tick] > 0:
		end_tick += 1
	check_eq(ticks_with(run, PROTECTION_ENDED), PackedInt32Array([end_tick]),
			"tick in which the protection ends: the first from tick %d on at whose end the "
			% planned + "racer overlaps no proxy, %s" % note)
	check_eq(overlaps[end_tick], 0, "proxies that the racer overlaps when the protection ends, %s"
			% note)
	var protection_left: PackedInt32Array = run["protection_left"]
	wrong = 0
	for tick: int in range(hit_tick, end_tick + 1):
		var expected: int = 0
		if tick >= hit_tick + lasts and tick < end_tick:
			expected = maxi(1, protects - (tick - hit_tick - lasts))
		if protection_left[tick] != expected:
			wrong += 1
	check_eq(wrong, 0, "states of the protection with another counter, %s" % note)
	# Forward progress: from the end of the recovery on the racer moves forward in every
	# tick, and covers what the base speed gives, less the loss of a start from rest.
	var places: PackedFloat64Array = run["s"]
	var stalled: int = 0
	for tick: int in range(hit_tick + lasts + 1, last + 1):
		if places[tick] <= places[tick - 1]:
			stalled += 1
	check_eq(stalled, 0, "ticks after the recovery without forward progress, %s" % note)
	var seconds: float = float(last - hit_tick - lasts) * fx.simulation.tick_seconds()
	var covered: float = places[last] - places[hit_tick + lasts]
	check(covered > fx.params.base_speed * (seconds - START_LOSS_SECONDS)
			and covered <= fx.params.base_speed * seconds + EPSILON,
			"metres covered in the %s s after the recovery: %s, %s" % [seconds, covered, note])
	check_eq(fx.state.forward_speed, fx.params.base_speed, "speed at the end, %s" % note)
	check_eq(fx.state.mode, MotionState.Mode.GROUNDED, "mode at the end, %s" % note)
	check_eq(fx.state.recovery, NONE, "recovery at the end, %s" % note)
	check(not fx.state.is_protected(), "the racer is not protected at the end, %s" % note)
	check_eq(overlaps[last], 0, "proxies overlapped at the end, %s" % note)
	found["hit_tick"] = hit_tick
	found["recovery_end"] = hit_tick + lasts
	found["protection_end"] = end_tick
	return found
