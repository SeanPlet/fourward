extends "res://tests/harness/suite.gd"
## Determinism of the movement on a course (docs/TECHNICAL_PLAN.md TD-004 item 5 and TD-031): a
## scripted run over a course that holds every kind of proxy of Phase 01 is compared with
## hashes that are pinned per tick rate, the hashes of a run of an earlier process; the long run
## (`tools/dev/run_tests -- --long`) also makes it a second time in one process and compares the
## two (`LONG_TESTS`, task 02-test-time-budget). The run contains every hit type: minor hits,
## major hits and falls, with their recoveries and the protection after them.
##
## The course and the script are generated once from seeded streams and hold metres and
## seconds, not ticks (docs/plans/PHASE_01.md section 3, item 2): the same course and the same
## script are converted for each rate.
##
## The trace of a run holds, for every tick, the canonical bytes of the state and everything
## that the step reported (`StepReport`): the events, the proxy, the anchor and the contact.
##
## The suite also takes the canonical bytes of a state inside each of the three recoveries and
## inside the protection, reads them into a new state, and lets a second run go on from there:
## it must end in the same state and give the same trace as the run that the bytes came from.
##
## Re-pinning (docs/TESTING_GUIDE.md section 9.3): a pinned hash changes only when the rules of
## movement, collision or recovery, a tunable of resources/movement, a shape of
## resources/obstacles, the byte layout of `MotionState`, or the course or the script below
## changes on purpose. The task that makes such a change replaces the values of `PINNED` with
## the ones that the failing check prints, and says so in its evidence. A hash that changes for
## any other reason is a defect.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

const SCRIPT_SEED: int = 20261224
const COURSE_SEED: int = 20261225
const RUN_SECONDS: float = 45.0
## The script presses something about every quarter of a second, from this time on.
const FIRST_PRESS_SECONDS: float = 0.5
const PRESS_INTERVAL_SECONDS: float = 0.23
## A second lane press this long after a first one is queued behind it.
const QUEUE_DELAY_SECONDS: float = 0.06
## The strongest speed multiplier changes this often.
const MULTIPLIER_INTERVAL_SECONDS: float = 3.7
const MULTIPLIERS: PackedFloat64Array = [1.0, 1.5, 1.25, 0.5, 2.0, 1.0, 1.1, 1.5]

## The course: one proxy in the middle of each slot, from the shapes of resources/obstacles/.
const FIRST_SLOT_S: float = 30.0
const SLOT_LENGTH: float = 18.0
const SLOT_COUNT: int = 64
const FIRST_ID: int = 100
## What stands in the slots, in turn. `_wide`, `wall` and `tunnel` reach across the whole
## track, so no lane avoids them. `train` is the scheduled blocker of the data, which comes
## towards the racer and goes back; `crosser` is a blocker that moves across the track and
## back; `tunnel` is an overhead proxy that is longer than the way of one slide.
const PATTERN: PackedStringArray = [
	"low", "blocker", "gap_wide", "overhead", "train_wide", "gap", "low_wide", "blocker_major",
	"crosser", "tunnel", "train", "gap_wide", "wall", "overhead_wide", "gap", "wall_major",
]
## The hazard type of each entry of `PATTERN`.
const FAMILIES: Dictionary[String, String] = {
	"low": "low", "low_wide": "low",
	"overhead": "overhead", "overhead_wide": "overhead", "tunnel": "overhead",
	"blocker": "blocks", "blocker_major": "blocks", "wall": "blocks", "wall_major": "blocks",
	"train": "scheduled", "train_wide": "scheduled", "crosser": "scheduled",
	"gap": "gap", "gap_wide": "gap",
}
const FAMILY_NAMES: PackedStringArray = ["low", "overhead", "blocks", "scheduled", "gap"]
## Length of a tunnel along the route, in metres.
const TUNNEL_LENGTH: float = 14.0
## The anchor of a gap lies this far behind its near edge: halfway to the slot before it.
const ANCHOR_BACK: float = 5.5
## One way of a proxy that crosses the track, and the latest start of its motion, in seconds.
const CROSS_SECONDS: float = 1.1
const CROSS_LATEST_START_SECONDS: float = 2.0
## The proxy of the changed course is moved this far along the route.
const MOVED_BY: float = 0.5

const HIT_MINOR: int = MovementIntegrator.HIT_MINOR
const HIT_MAJOR: int = MovementIntegrator.HIT_MAJOR
const FELL: int = MovementIntegrator.FELL
const RECOVERY_ENDED: int = MovementIntegrator.RECOVERY_ENDED
const PROTECTION_ENDED: int = MovementIntegrator.PROTECTION_ENDED
const HARM: int = HIT_MINOR | HIT_MAJOR | FELL
const ENDINGS: int = RECOVERY_ENDED | PROTECTION_ENDED
## The events of `MovementIntegrator` are the bits 0 to 11.
const EVENT_BIT_COUNT: int = 12
## The states of which the suite takes the bytes: halfway through each recovery, and halfway
## through a protection.
const INSIDE: PackedStringArray = ["minor", "major", "fall", "protection"]
const INSIDE_RECOVERY: Dictionary[String, int] = {
	"minor": MotionState.Recovery.MINOR,
	"major": MotionState.Recovery.MAJOR,
	"fall": MotionState.Recovery.FALL,
	"protection": MotionState.Recovery.NONE,
}

## Per tick rate: the hash of the last state, and the hash of the trace of every tick.
const PINNED: Dictionary[int, Dictionary] = {
	60: {"final": "1883f842cd6b2891", "trace": "563e577739c89d0b"},
	120: {"final": "0c0e0251c7a581f8", "trace": "745abe7469193600"},
}

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
const LONG_TESTS: PackedStringArray = [
	"test_a_second_run_on_the_course_gives_the_same_hashes_and_trace",
]

## The plain run of each rate, made once for the tests of this suite that read it: every test
## runs on a new instance of the suite, so the runs are kept by the script (`static`).
static var _plain_runs: Dictionary[int, Dictionary] = {}


## A run of 5400 ticks on the course with a hash over its trace takes about a second.
func get_timeout_msec() -> int:
	return 60000


func test_every_rate_of_the_suites_has_pinned_hashes() -> void:
	check_eq(PackedInt32Array(PINNED.keys()), Fixture.RATES, "rates with pinned hashes")


func test_the_course_holds_every_kind_of_proxy_and_has_no_problem() -> void:
	var course: Dictionary = build_course()
	var proxies: Array[CollisionProxy] = course["proxies"]
	var anchors: Array[RecoveryAnchor] = course["anchors"]
	var labels: Dictionary = course["labels"]
	check_eq(proxies.size(), SLOT_COUNT, "proxies of the course")
	var per_label: Dictionary[String, int] = {}
	var scheduled: int = 0
	var gaps: int = 0
	var majors: int = 0
	for proxy: CollisionProxy in proxies:
		var label: String = labels[proxy.id]
		per_label[label] = int(per_label.get(label, 0)) + 1
		scheduled += 1 if proxy.schedule != null else 0
		gaps += 1 if proxy.is_gap() else 0
		majors += 1 if proxy.is_major() else 0
	for label: String in PATTERN:
		check(int(per_label.get(label, 0)) >= 4, "proxies of the kind '%s': %d"
				% [label, per_label.get(label, 0)])
		check(FAMILIES.has(label) and FAMILY_NAMES.has(FAMILIES[label]),
				"the kind '%s' has a hazard type" % label)
	for tag: StringName in CollisionProxy.KNOWN_TAGS:
		var with_tag: int = 0
		for proxy: CollisionProxy in proxies:
			with_tag += 1 if proxy.has_tag(tag) else 0
		check(with_tag >= 4, "proxies with the tag '%s': %d" % [tag, with_tag])
	check(scheduled >= 8, "proxies with a schedule: %d" % scheduled)
	check(majors >= 12, "proxies with a major impact: %d" % majors)
	check_eq(anchors.size(), gaps, "one anchor for each gap")
	var lane_count: int = Fixture.new(Fixture.RATES[0]).params.lane_count
	for anchor: RecoveryAnchor in anchors:
		check_eq(anchor.problems(lane_count), PackedStringArray(), "problems of an anchor")
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		fx.set_proxies(proxies)
		check_eq(fx.hazards.problems(), PackedStringArray(), "problems of the course, %s"
				% fx.label())
		check_eq(fx.hazards.size(), SLOT_COUNT, "proxies of the field, %s" % fx.label())
	# The run ends before a racer at the speed cap can reach the end of the course.
	var cap: float = Fixture.load_movement_config().speed_cap_mps
	check(cap * RUN_SECONDS < FIRST_SLOT_S + SLOT_LENGTH * float(SLOT_COUNT - 1),
			"the course is longer than the run")


func test_the_script_and_the_course_are_the_same_on_every_call() -> void:
	var first: Array[Dictionary] = build_script()
	check_eq(build_script(), first, "two builds of the script")
	check(first.size() > 180, "entries of the script: %d" % first.size())
	var last_seconds: float = first[first.size() - 1]["seconds"]
	check(last_seconds < RUN_SECONDS, "the last entry lies inside the run: %s s" % last_seconds)
	check_eq(course_text(build_course()), course_text(build_course()),
			"two builds of the course")


func test_a_scripted_run_gives_the_pinned_hashes_at_60_ticks_per_second() -> void:
	check_run(60)


func test_a_scripted_run_gives_the_pinned_hashes_at_120_ticks_per_second() -> void:
	check_run(120)


## The long run (`LONG_TESTS`): a second run of the unchanged script on the unchanged course in
## this process gives the last state and the trace of the first one, at both rates.
func test_a_second_run_on_the_course_gives_the_same_hashes_and_trace() -> void:
	for rate: int in Fixture.RATES:
		var first: Dictionary = plain_run(rate)
		var second: Dictionary = run_once(rate, build_script(), build_course())
		var note: String = "at %d ticks per second" % rate
		var first_trace: PackedByteArray = first["trace_bytes"]
		var second_trace: PackedByteArray = second["trace_bytes"]
		check_eq(second["final"], first["final"], "hash of the last state, second run, %s" % note)
		check(second_trace == first_trace, "trace of all ticks, second run, %s" % note)
		check_eq(SimHash.to_hex(SimHash.hash_bytes(second_trace)),
				SimHash.to_hex(SimHash.hash_bytes(first_trace)),
				"hash of all ticks, second run, %s" % note)


func test_the_bytes_of_a_state_inside_each_recovery_carry_the_run_on() -> void:
	var script: Array[Dictionary] = build_script()
	# The runs from the bytes of each state are made here, each with a fixture and a course of
	# its own, stepped side by side (`side_by_side`; task 03-traversal-validation: the time of
	# the default run) and judged below, one by one.
	var resumed_runs: Dictionary[String, Dictionary] = {}
	var jobs: Array[Dictionary] = []
	for rate: int in Fixture.RATES:
		var found: Dictionary = plain_run(rate)["snapshots"]
		for label: String in INSIDE:
			if found.has(label):
				var job: Dictionary = {"prepared": prepare_run(rate, script, build_course(),
						found[label]), "result": {}}
				jobs.append(job)
				resumed_runs["%d %s" % [rate, label]] = job
	side_by_side(func(index: int) -> void:
			var job: Dictionary = jobs[index]
			job["result"] = step_run(job["prepared"]), jobs.size())
	for rate: int in Fixture.RATES:
		var whole: Dictionary = plain_run(rate)
		var whole_trace: PackedByteArray = whole["trace_bytes"]
		var snapshots: Dictionary = whole["snapshots"]
		for label: String in INSIDE:
			var note: String = "inside '%s', at %d ticks per second" % [label, rate]
			if not check(snapshots.has(label), "the run has a state %s" % note):
				continue
			var snapshot: Dictionary = snapshots[label]
			var bytes: PackedByteArray = snapshot["bytes"]
			check_eq(bytes.size(), MotionState.BYTE_SIZE, "bytes of the state %s" % note)
			# The canonical bytes round-trip: read into a new state, written again.
			var reader: CanonicalReader = CanonicalReader.new(bytes)
			var restored: MotionState = MotionState.new()
			if not check(restored.read_from(reader), "the bytes are read, state %s" % note):
				continue
			check(reader.is_at_end() and not reader.has_error(),
					"the bytes are read to their end, state %s" % note)
			check(restored.to_bytes() == bytes, "the same bytes again, state %s" % note)
			check_eq(restored.state_hash(), SimHash.hash_bytes(bytes),
					"the hash of the restored state, state %s" % note)
			check_eq(int(restored.recovery), INSIDE_RECOVERY[label],
					"recovery of the restored state %s" % note)
			check(restored.is_protected(), "the restored state is protected, state %s" % note)
			if label == "protection":
				check(restored.recovery_ticks_left == 0 and restored.protection_ticks_left > 0,
						"ticks of the restored state %s" % note)
			else:
				check(restored.recovery_ticks_left > 0 and restored.protection_ticks_left == 0,
						"ticks of the restored state %s" % note)
			check(restored.spent_proxy_id >= FIRST_ID, "the spent proxy is kept: %d, state %s"
					% [restored.spent_proxy_id, note])
			# A run that starts from these bytes goes on exactly as the first one did.
			var resumed: Dictionary = resumed_runs["%d %s" % [rate, label]]["result"]
			var resumed_trace: PackedByteArray = resumed["trace_bytes"]
			var tail: PackedByteArray = whole_trace.slice(int(snapshot["trace_size"]))
			check(tail.size() > 0 and int(snapshot["tick"]) < int(whole["ticks"]),
					"the run goes on after the state %s" % note)
			check_eq(resumed["ticks"], whole["ticks"], "last tick of the run from the state %s"
					% note)
			check_eq(resumed["final"], whole["final"],
					"hash of the last state of the run from the state %s" % note)
			check(resumed_trace == tail,
					"trace of the run from the state %s: %d bytes, the first run %d bytes"
					% [note, resumed_trace.size(), tail.size()])


func test_another_script_or_another_course_gives_another_trace() -> void:
	# The pinned hashes would be worthless if the run ignored its inputs or its proxies.
	var changed_script: Array[Dictionary] = build_script()
	var changed_entries: int = 0
	for entry: Dictionary in changed_script:
		if entry.has("pressed"):
			# The first press of the script gains or loses a slide.
			entry["pressed"] = int(entry["pressed"]) ^ InputFrame.SLIDE
			changed_entries += 1
			break
	check_eq(changed_entries, 1, "presses of the script that were changed")
	# The first wall across the whole track stands half a metre further on: no input avoids it.
	# (Only the traces are compared: two runs that differ for a while can meet again, because
	# a fall puts the racer at an anchor at rest, whatever happened before it.) The runs of both
	# rates are made here, each on a course of its own (the changed course is built for each
	# rate), stepped side by side (`side_by_side`; task 03-traversal-validation: the time of the
	# default run) and judged after that.
	var runs: Array[Dictionary] = []
	for rate: int in Fixture.RATES:
		var changed_course: Dictionary = build_course()
		var changed_labels: Dictionary = changed_course["labels"]
		var changed_proxies: Array[CollisionProxy] = changed_course["proxies"]
		var moved: int = 0
		for proxy: CollisionProxy in changed_proxies:
			if changed_labels[proxy.id] == "wall":
				proxy.s_min += MOVED_BY
				proxy.s_max += MOVED_BY
				moved += 1
				break
		check_eq(moved, 1, "proxies of the course that were moved, at %d ticks per second"
				% rate)
		runs.append({"prepared": prepare_run(rate, changed_script, build_course()),
				"result": {}})
		runs.append({"prepared": prepare_run(rate, build_script(), changed_course),
				"result": {}})
	side_by_side(func(index: int) -> void:
			var run: Dictionary = runs[index]
			run["result"] = step_run(run["prepared"]), runs.size())
	for rate_index: int in Fixture.RATES.size():
		var rate: int = Fixture.RATES[rate_index]
		var plain: Dictionary = plain_run(rate)
		var plain_trace: PackedByteArray = plain["trace_bytes"]
		var other_script: Dictionary = runs[2 * rate_index]["result"]
		var other_course: Dictionary = runs[2 * rate_index + 1]["result"]
		var script_trace: PackedByteArray = other_script["trace_bytes"]
		var course_trace: PackedByteArray = other_course["trace_bytes"]
		check_eq(script_trace.size(), plain_trace.size(), "bytes of the traces")
		check(script_trace != plain_trace,
				"trace after one press was changed, at %d ticks per second" % rate)
		check_eq(course_trace.size(), plain_trace.size(), "bytes of the traces")
		check(course_trace != plain_trace,
				"trace after one proxy was moved, at %d ticks per second" % rate)


## The first run of one rate against its pins and against what it must exercise. Its second run
## in this process is the test of the long run.
func check_run(rate: int) -> void:
	var first: Dictionary = plain_run(rate)
	var note: String = "at %d ticks per second" % rate
	var first_trace: PackedByteArray = first["trace_bytes"]
	var trace_hash: String = SimHash.to_hex(SimHash.hash_bytes(first_trace))
	var pinned: Dictionary = PINNED.get(rate, {})
	check_eq(first["final"], pinned.get("final", "<no pin>"), "pinned final hash, %s" % note)
	check_eq(trace_hash, pinned.get("trace", "<no pin>"), "pinned trace hash, %s" % note)
	# Every tick reported what its events say.
	check_eq(first["wrong_reports"], PackedStringArray(), "reports that do not fit, %s" % note)
	# The run must have exercised what it pins: every hit type, every hazard type.
	var counts: Dictionary = first["counts"]
	check(int(counts[HIT_MINOR]) >= 3, "minor hits: %d, %s" % [counts[HIT_MINOR], note])
	check(int(counts[HIT_MAJOR]) >= 3, "major hits: %d, %s" % [counts[HIT_MAJOR], note])
	check(int(counts[FELL]) >= 2, "falls: %d, %s" % [counts[FELL], note])
	var harms: int = int(counts[HIT_MINOR]) + int(counts[HIT_MAJOR]) + int(counts[FELL])
	check(int(counts[RECOVERY_ENDED]) >= harms - 1 and int(counts[RECOVERY_ENDED]) <= harms,
			"recoveries that ended: %d of %d, %s" % [counts[RECOVERY_ENDED], harms, note])
	check(int(counts[PROTECTION_ENDED]) >= 3 and int(counts[PROTECTION_ENDED]) <= harms,
			"protections that ended: %d, %s" % [counts[PROTECTION_ENDED], note])
	var by_family: Dictionary = first["harms"]
	for family: String in FAMILY_NAMES:
		check(int(by_family[family]) >= 1, "hits or falls of the hazard type '%s': %d, %s"
				% [family, by_family[family], note])
	check(int(counts[MovementIntegrator.JUMP_STARTED]) >= 10, "jumps: %d, %s"
			% [counts[MovementIntegrator.JUMP_STARTED], note])
	check(int(counts[MovementIntegrator.SLIDE_STARTED]) >= 8, "slides: %d, %s"
			% [counts[MovementIntegrator.SLIDE_STARTED], note])
	check(int(counts[MovementIntegrator.LANE_CHANGE_STARTED]) >= 30, "lane changes: %d, %s"
			% [counts[MovementIntegrator.LANE_CHANGE_STARTED], note])
	check_eq(first["ticks"], Fixture.new(rate).ticks(RUN_SECONDS), "ticks of the run, %s" % note)
	check(int(first["protected_ticks"]) * 10 > int(first["ticks"])
			and int(first["protected_ticks"]) * 10 < int(first["ticks"]) * 9,
			"ticks in a recovery or protected: %d of %d, %s"
			% [first["protected_ticks"], first["ticks"], note])
	check_eq(first["highest_speed"], Fixture.load_movement_config().speed_cap_mps,
			"the speed cap was reached and not exceeded, %s" % note)
	var metres: float = first["s"]
	check(metres > 200.0 and metres < 18.0 * RUN_SECONDS, "metres covered: %s, %s"
			% [metres, note])

## The run of the unchanged script on the unchanged course, made once per rate.
func plain_run(rate: int) -> Dictionary:
	if not _plain_runs.has(rate):
		_plain_runs[rate] = run_once(rate, build_script(), build_course())
	return _plain_runs[rate]


## The script of the run: entries `{seconds, pressed}` and `{seconds, multiplier}`, in order of
## time. Nothing in it depends on a tick rate.
func build_script() -> Array[Dictionary]:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SCRIPT_SEED
	var entries: Array[Dictionary] = []
	var seconds: float = FIRST_PRESS_SECONDS
	while seconds < RUN_SECONDS - 0.2:
		var pressed: int = random_press(generator)
		if pressed != 0:
			entries.append({"seconds": seconds, "pressed": pressed})
		var lane_bits: int = pressed & (InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT)
		if lane_bits != 0 and generator.randi_range(0, 3) == 0:
			entries.append({"seconds": seconds + QUEUE_DELAY_SECONDS, "pressed": lane_bits})
		seconds += PRESS_INTERVAL_SECONDS
	seconds = MULTIPLIER_INTERVAL_SECONDS
	while seconds < RUN_SECONDS:
		var multiplier: float = MULTIPLIERS[generator.randi_range(0, MULTIPLIERS.size() - 1)]
		entries.append({"seconds": seconds, "multiplier": multiplier})
		seconds += MULTIPLIER_INTERVAL_SECONDS
	return entries


func random_press(generator: RandomNumberGenerator) -> int:
	var draw: int = generator.randi_range(0, 99)
	if draw < 20:
		return InputFrame.LANE_LEFT
	if draw < 40:
		return InputFrame.LANE_RIGHT
	if draw < 56:
		return InputFrame.JUMP
	if draw < 62:
		return InputFrame.JUMP_CONTEXT
	if draw < 78:
		return InputFrame.SLIDE
	if draw < 80:
		return InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT
	if draw < 83:
		return InputFrame.JUMP | InputFrame.SLIDE
	if draw < 88:
		return InputFrame.JUMP | InputFrame.LANE_RIGHT
	if draw < 93:
		return InputFrame.SLIDE | InputFrame.LANE_LEFT
	return 0


## The course of the run: `proxies` and `anchors` as the integrator takes them, and `labels`,
## the entry of `PATTERN` of each proxy id. Nothing in it depends on a tick rate.
func build_course() -> Dictionary:
	var params: MovementParams = Fixture.new(Fixture.RATES[0]).params
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = COURSE_SEED
	var half_track: float = 0.5 * float(params.lane_count) * params.lane_width
	var first_center: float = params.lane_center(0)
	var across: float = params.lane_center(params.lane_count - 1) - first_center
	var proxies: Array[CollisionProxy] = []
	var anchors: Array[RecoveryAnchor] = []
	var labels: Dictionary[int, String] = {}
	for slot: int in SLOT_COUNT:
		var label: String = PATTERN[slot % PATTERN.size()]
		var id: int = FIRST_ID + slot
		var at_s: float = FIRST_SLOT_S + SLOT_LENGTH * float(slot)
		# Both values are drawn for every slot, so a change of one kind moves no other slot.
		var lane: int = generator.randi_range(0, params.lane_count - 1)
		var start_seconds: float = generator.randf_range(0.0, CROSS_LATEST_START_SECONDS)
		var lateral: float = params.lane_center(lane)
		var proxy: CollisionProxy = null
		match label:
			"low":
				proxy = Kit.shape(Kit.LOW_BARRICADE).placed(id, at_s, lateral)
			"low_wide":
				proxy = widened(Kit.shape(Kit.LOW_BARRICADE).placed(id, at_s, 0.0), half_track)
			"overhead":
				proxy = Kit.shape(Kit.OVERHEAD_SIGN).placed(id, at_s, lateral)
			"overhead_wide":
				proxy = widened(Kit.shape(Kit.OVERHEAD_SIGN).placed(id, at_s, 0.0), half_track)
			"blocker":
				proxy = Kit.shape(Kit.FULL_BLOCKER).placed(id, at_s, lateral)
			"blocker_major":
				proxy = Kit.shape(Kit.FULL_BLOCKER).placed(id, at_s, lateral)
				proxy.tags.append(CollisionProxy.TAG_MAJOR)
			"wall":
				proxy = widened(Kit.shape(Kit.FULL_BLOCKER).placed(id, at_s, 0.0), half_track)
			"wall_major":
				proxy = widened(Kit.shape(Kit.FULL_BLOCKER).placed(id, at_s, 0.0), half_track)
				proxy.tags.append(CollisionProxy.TAG_MAJOR)
			"tunnel":
				proxy = widened(Kit.shape(Kit.OVERHEAD_SIGN).placed(id, at_s, 0.0), half_track)
				proxy.s_max = proxy.s_min + TUNNEL_LENGTH
			"train":
				proxy = Kit.shape(Kit.SCHEDULED_BLOCKER).placed(id, at_s, lateral)
			"train_wide":
				proxy = widened(Kit.shape(Kit.SCHEDULED_BLOCKER).placed(id, at_s, 0.0),
						half_track)
			"crosser":
				proxy = Kit.shape(Kit.FULL_BLOCKER).placed(id, at_s, first_center)
				proxy.schedule = Kit.schedule(start_seconds, CROSS_SECONDS, [0.0, across, 0.0],
						true)
			"gap":
				proxy = Kit.shape(Kit.GAP).placed(id, at_s, lateral)
				anchors.append(RecoveryAnchor.create(0, proxy.s_min - ANCHOR_BACK, lane))
			"gap_wide":
				proxy = widened(Kit.shape(Kit.GAP).placed(id, at_s, 0.0), half_track)
				anchors.append(RecoveryAnchor.create(0, proxy.s_min - ANCHOR_BACK, lane))
		proxies.append(proxy)
		labels[id] = label
	return {"proxies": proxies, "anchors": anchors, "labels": labels}


## The proxy, reaching across the whole track.
func widened(proxy: CollisionProxy, half_track: float) -> CollisionProxy:
	proxy.lateral_min = -half_track
	proxy.lateral_max = half_track
	return proxy


## Every value of a course as text, to compare two builds.
func course_text(course: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var proxies: Array[CollisionProxy] = course["proxies"]
	var anchors: Array[RecoveryAnchor] = course["anchors"]
	for proxy: CollisionProxy in proxies:
		var line: String = "%d %d %s %s" % [proxy.id, proxy.route_id, proxy.tags,
				Kit.own_box(proxy, Fixture.load_simulation_config(), 0)]
		var plan: ProxySchedule = proxy.schedule
		if plan != null:
			line += " %s %s %s %s %s %s" % [plan.start_seconds, plan.travel_seconds,
					plan.delta_s, plan.delta_lateral, plan.delta_height, plan.returns]
		lines.append(line)
	for anchor: RecoveryAnchor in anchors:
		lines.append("anchor %d %s %d" % [anchor.route_id, anchor.s, anchor.lane])
	return lines


## One run from rest, or with `from` (an entry of the `snapshots` of another run) from the
## bytes of a state of that run. Returns the hash of the last state as text, the trace, the
## number of the last tick, how often each event happened, the hits and falls per hazard type,
## the reports that do not fit their events, the first state halfway through each recovery and
## through a protection, the ticks in a recovery or protected, the highest speed and the
## metres covered.
func run_once(rate: int, script: Array[Dictionary], course: Dictionary,
		from: Dictionary = {}) -> Dictionary:
	return step_run(prepare_run(rate, script, course, from))


## What `step_run` needs for the run of `run_once`, made on the calling thread (the fixture reads
## the tunables from their files): the fixture, placed and with the course or the state of
## `from`, the presses and multipliers by tick, the proxies by id and the labels of the course.
## Empty if the bytes of `from` cannot be read. Task 03-traversal-validation split `run_once`
## into this and `step_run`, with the same steps, so that runs can be stepped side by side.
func prepare_run(rate: int, script: Array[Dictionary], course: Dictionary,
		from: Dictionary = {}) -> Dictionary:
	var fx: Fixture = Fixture.new(rate)
	fx.place(fx.params.middle_lane(), false)
	var proxies: Array[CollisionProxy] = course["proxies"]
	var anchors: Array[RecoveryAnchor] = course["anchors"]
	var labels: Dictionary = course["labels"]
	fx.set_proxies(proxies)
	fx.anchors = anchors
	var by_id: Dictionary[int, CollisionProxy] = {}
	for proxy: CollisionProxy in proxies:
		by_id[proxy.id] = proxy
	# Seconds become ticks here, once, for this rate.
	var presses: Dictionary[int, int] = {}
	var multipliers: Dictionary[int, float] = {}
	for entry: Dictionary in script:
		var at_tick: int = fx.ticks(entry["seconds"])
		if entry.has("pressed"):
			presses[at_tick] = presses.get(at_tick, 0) | int(entry["pressed"])
		else:
			multipliers[at_tick] = entry["multiplier"]
	if not from.is_empty():
		var bytes: PackedByteArray = from["bytes"]
		if not fx.state.read_from(CanonicalReader.new(bytes)):
			return {}
		fx.tick = from["tick"]
		fx.multiplier = from["multiplier"]
	return {"fx": fx, "presses": presses, "multipliers": multipliers, "by_id": by_id,
			"labels": labels}


## Steps a run that `prepare_run` made to the end of `RUN_SECONDS` and returns what `run_once`
## returns (empty for an empty `prepared`). It loads no file and calls no check: each run keeps
## its whole state in its own fixture.
func step_run(prepared: Dictionary) -> Dictionary:
	if prepared.is_empty():
		return {}
	var fx: Fixture = prepared["fx"]
	var presses: Dictionary[int, int] = prepared["presses"]
	var multipliers: Dictionary[int, float] = prepared["multipliers"]
	var by_id: Dictionary[int, CollisionProxy] = prepared["by_id"]
	var labels: Dictionary = prepared["labels"]
	# Written out by task 03-test-time-budget, with the same values: the events of each bit are
	# counted in a list and put into `counts` after the run, every tick writes its trace into one
	# writer for the whole run (the bytes of the trace are the same as when each tick wrote its
	# own and appended them), and the states halfway inside are looked for until all are found.
	var bit_counts: PackedInt32Array = PackedInt32Array()
	bit_counts.resize(EVENT_BIT_COUNT)
	var harms: Dictionary[String, int] = {}
	for family: String in FAMILY_NAMES:
		harms[family] = 0
	var wrong_reports: PackedStringArray = PackedStringArray()
	var snapshots: Dictionary[String, Dictionary] = {}
	var writer: CanonicalWriter = CanonicalWriter.new()
	var protected_ticks: int = 0
	var highest_speed: float = 0.0
	var total: int = fx.ticks(RUN_SECONDS)
	var report: StepReport = fx.report
	for index: int in range(fx.tick, total):
		if multipliers.has(index):
			fx.multiplier = multipliers[index]
		var events: int = fx.step(presses.get(index, 0))
		if events != 0:
			for bit_index: int in EVENT_BIT_COUNT:
				if (events & (1 << bit_index)) != 0:
					bit_counts[bit_index] += 1
		var problem: String = report_problem(fx, index, events, by_id)
		if problem != "":
			wrong_reports.append("tick %d: %s" % [index, problem])
		elif (events & HARM) != 0:
			harms[FAMILIES[labels[report.proxy_id]]] += 1
		if fx.state.is_protected():
			protected_ticks += 1
		highest_speed = maxf(highest_speed, fx.state.forward_speed)
		# Per tick: the bytes of the state, then everything that the step reported.
		fx.state.write_to(writer)
		writer.write_s32(events)
		writer.write_s32(report.proxy_id)
		writer.write_s32(report.anchor_index)
		writer.write_f64(report.contact_fraction)
		writer.write_f64(report.contact_s)
		writer.write_f64(report.contact_lateral)
		writer.write_f64(report.contact_height)
		if snapshots.size() < INSIDE.size():
			for label: String in INSIDE:
				if not snapshots.has(label) and is_halfway_inside(fx, label):
					snapshots[label] = {
						"tick": fx.tick,
						"multiplier": fx.multiplier,
						"bytes": fx.state.to_bytes(),
						"trace_size": writer.size(),
					}
	var counts: Dictionary[int, int] = {}
	for bit_index: int in EVENT_BIT_COUNT:
		counts[1 << bit_index] = bit_counts[bit_index]
	return {
		"final": SimHash.to_hex(fx.state.state_hash()),
		"trace_bytes": writer.to_bytes(),
		"ticks": fx.tick,
		"counts": counts,
		"harms": harms,
		"wrong_reports": wrong_reports,
		"snapshots": snapshots,
		"protected_ticks": protected_ticks,
		"highest_speed": highest_speed,
		"s": fx.state.s,
	}


## Calls `job` once with each number from 0 to `count - 1`, side by side on the worker threads of
## the engine, and returns when every call has returned (as in tests/movement/test_recovery.gd:
## a job reads and writes the objects of its own number alone, loads no file and calls no check).
func side_by_side(job: Callable, count: int) -> void:
	if count <= 0:
		return
	var group: int = WorkerThreadPool.add_group_task(job, count)
	WorkerThreadPool.wait_for_group_task_completion(group)


## True if the racer is in the second half of the recovery `label`, or of a protection.
func is_halfway_inside(fx: Fixture, label: String) -> bool:
	var state: MotionState = fx.state
	if int(state.recovery) != INSIDE_RECOVERY[label]:
		return false
	match label:
		"minor":
			return 2 * state.recovery_ticks_left <= fx.params.minor_recovery_ticks
		"major":
			return 2 * state.recovery_ticks_left <= fx.params.major_recovery_ticks
		"fall":
			return 2 * state.recovery_ticks_left <= fx.params.fall_recovery_ticks
	return (state.protection_ticks_left > 0
			and 2 * state.protection_ticks_left <= fx.params.protection_ticks)


## What is wrong with the report of the tick that was just stepped; empty if nothing is. A
## minor hit names a solid proxy without the tag `major`, a major hit one with it, a fall a gap
## and an anchor at which the racer now is; the end of a recovery or of a protection names the
## proxy that caused it; any other tick names nothing.
func report_problem(fx: Fixture, tick: int, events: int,
		by_id: Dictionary[int, CollisionProxy]) -> String:
	var report: StepReport = fx.report
	if report.tick != tick or report.events != events:
		return "tick %d and events %d in the report" % [report.tick, report.events]
	var harm: int = events & HARM
	if harm == 0:
		if report.anchor_index != StepReport.NONE:
			return "an anchor without a fall"
		if (events & ENDINGS) != 0:
			if report.proxy_id != fx.state.spent_proxy_id or not by_id.has(report.proxy_id):
				return "the end of a recovery or protection names proxy %d" % report.proxy_id
		elif report.proxy_id != StepReport.NONE:
			return "proxy %d without an event" % report.proxy_id
		return ""
	if harm != HIT_MINOR and harm != HIT_MAJOR and harm != FELL:
		return "more than one hit or fall in a tick"
	if (events & ENDINGS) != 0:
		return "a recovery starts and ends in one tick"
	var proxy: CollisionProxy = by_id.get(report.proxy_id, null)
	if proxy == null:
		return "a hit or fall that names proxy %d" % report.proxy_id
	if report.proxy_id != fx.state.spent_proxy_id:
		return "the proxy %d of the hit or fall is not the spent one" % report.proxy_id
	if harm == FELL:
		if not proxy.is_gap():
			return "a fall that names the solid proxy %d" % proxy.id
		if report.anchor_index < 0 or report.anchor_index >= fx.anchors.size():
			return "a fall without an anchor"
		var anchor: RecoveryAnchor = fx.anchors[report.anchor_index]
		if fx.state.s != anchor.s or fx.state.lateral != fx.lane_center(anchor.lane):
			return "the racer is not at the anchor of its fall"
		if anchor.s > proxy.s_min or fx.state.recovery != MotionState.Recovery.FALL:
			return "the anchor lies ahead of the gap, or the recovery is not a fall"
		return ""
	if report.anchor_index != StepReport.NONE:
		return "an anchor without a fall"
	if proxy.is_gap():
		return "a hit that names the gap %d" % proxy.id
	if proxy.is_major() != (harm == HIT_MAJOR):
		return "the impact of proxy %d does not fit its tags" % proxy.id
	if report.contact_fraction < 0.0 or report.contact_fraction >= 1.0:
		return "contact at the share %s of the tick" % report.contact_fraction
	return ""
