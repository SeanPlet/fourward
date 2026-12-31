extends SceneTree
## Reviewer probe of REV-03-slipstream (independent review of task 03-slipstream). It is no part
## of the test suite and changes no project file:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-slipstream/observer_probe.gd
##       -- --out=<file> [--seeds=<n>]
##
## Four racers race with seeded random inputs (no restore places them during a race). After
## every step an observer that knows only 01 "Slipstream / overtaking" and the states of the
## racers decides who drafts and what is due, and is compared with the race:
## 1. the draft points of every racer in every tick (`flow_granted` with the tag `draft`) are
##    those of the model: nothing in the first 0.5 s of a draft, then 3 FLOW per second, at most
##    12 per encounter, a new encounter only after 2 s in a row outside the range; the range is
##    a rival that still races 2 to 8 m ahead, at most 0.8 m beside, on the same route, at most
##    1.8 m higher or lower (the plan value of TD-059) and with no solid proxy on the straight
##    line between the two in plan view (own test against `HazardField.box_at`);
## 2. `RacerState.draft` holds the ticks, the encounter, the ticks outside and the total of the
##    model;
## 3. the meter of every racer is the sum of the magnitudes of its FLOW events; a draft point
##    pays 1, or 0 only at a full meter;
## 4. on a course without skill opportunities no racer ever has a combo or a grace (D4);
## 5. without BOOST presses the motion of every racer equals, to the byte and in every tick up
##    to its finish, its motion in a race of that racer alone with the same inputs (a draft
##    changes no speed and no position);
## 6. the same four roles (start lane, speed scale, inputs) assigned to other slots give every
##    role the same motion, meter and draft in every tick (D5).
## Exit code 0 if nothing differed, 1 otherwise, 2 if a race cannot be set up.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const SLOTS: PackedInt32Array = [0, 1, 2, 3]
const RATES: PackedInt32Array = [60, 120]
## The numbers of 01, written out; `LEVEL` is the plan value of TD-059.
const MIN_GAP: float = 2.0
const MAX_GAP: float = 8.0
const LATERAL: float = 0.8
const LEVEL: float = 1.8
const METER_MAX: int = 100
const TAG_DRAFT: StringName = &"draft"
## Three assignments of the four roles to the slots, four numbers each: the slot of each role.
const ASSIGNMENTS: PackedInt32Array = [0, 1, 2, 3, 2, 0, 3, 1, 3, 2, 1, 0]
const MAX_FAILURE_LINES: int = 20


## The slipstream of one racer as 01 words it, in ticks of one rate.
class Model extends RefCounted:
	const FLOW_PER_SECOND: int = 3
	const CAP: int = 12
	var draft_ticks: int = 0
	var draft_paid: int = 0
	var encounter: int = 0
	var outside: int = 0
	var total: int = 0
	var closed: int = 0
	var capped: int = 0

	func clear() -> void:
		draft_ticks = 0
		draft_paid = 0
		encounter = 0
		outside = 0

	## One racing tick. Returns the points that are due in it.
	func advance(in_range: bool, rate: int) -> int:
		@warning_ignore("integer_division")
		var delay: int = rate / 2
		var renewal: int = 2 * rate
		if not in_range:
			draft_ticks = 0
			draft_paid = 0
			if encounter > 0:
				outside += 1
				if outside >= renewal:
					encounter = 0
					outside = 0
					closed += 1
			return 0
		outside = 0
		draft_ticks += 1
		# 3 FLOW per second of the time that the draft has lasted beyond its first 0.5 s.
		@warning_ignore("integer_division")
		var due: int = maxi(0, FLOW_PER_SECOND * (draft_ticks - delay) / rate)
		var points: int = maxi(0, mini(due - draft_paid, CAP - encounter))
		draft_paid += points
		if points > 0 and encounter + points == CAP:
			capped += 1
		encounter += points
		total += points
		return points


var _lines: PackedStringArray = PackedStringArray()
var _failures: int = 0
var _errors: int = 0
var _counts: Dictionary[String, int] = {}


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text("out")
	var seeds: int = arguments.get_int("seeds", 2)
	if out_path == "" or not arguments.unknown_names(PackedStringArray(["out",
			"seeds"])).is_empty():
		print("OBSERVER_ERROR usage: -- --out=<file> [--seeds=<n>]")
		quit(2)
		return
	_say("# Reviewer probe: an observer of 01 against the slipstream of the race")
	_say("")
	_say("Seeds per block: %d. Assignments of the roles to the slots per seed: %d."
			% [seeds, ASSIGNMENTS.size() / 4])
	_say("")
	for scenario: Dictionary in _scenarios():
		for rate: int in RATES:
			var before: int = _failures
			var points_before: int = _counts.get("draft point (event)", 0)
			var ticks: int = 0
			for run_seed: int in seeds:
				ticks += _run_assignments(scenario, rate, run_seed)
			_say("- %s, %d ticks/s: %d ticks of the first assignment, %d draft points, %d differences"
					% [scenario["name"], rate, ticks,
					_counts.get("draft point (event)", 0) - points_before, _failures - before])
	_say("")
	_say("## What the races met (all blocks, all assignments)")
	var keys: Array = _counts.keys()
	keys.sort()
	for key: String in keys:
		_say("- %s: %d" % [key, _counts[key]])
	_say("")
	_say("OBSERVER_SUMMARY differences=%d errors=%d" % [_failures, _errors])
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("OBSERVER_ERROR cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	if _errors > 0:
		quit(2)
		return
	quit(0 if _failures == 0 else 1)


## The races: the course, the start lane and the speed scale of each role, the limit of the race
## time (0: that of the course), the FLOW that every racer starts with, presses per second of a
## lane change to each side, of a jump, a slide and BOOST, whether each racer is also run alone
## (only without BOOST), and whether the course has no skill opportunity.
func _scenarios() -> Array[Dictionary]:
	var line: PackedInt32Array = PackedInt32Array([2, 2, 2, 2])
	var own: PackedInt32Array = PackedInt32Array()
	var steps: PackedFloat64Array = PackedFloat64Array([1.0, 1.01, 1.02, 1.03])
	return [
		{"name": "train on the open course", "course": "open", "lanes": line, "scales": steps,
			"limit": 70.0, "meter": 0, "lane": 0.05, "jump": 0.1, "slide": 0.05, "boost": 0.0,
			"solo": true, "plain": true},
		{"name": "pack with boosts on the open course", "course": "open", "lanes": own,
			"scales": PackedFloat64Array([1.0, 1.005, 1.01, 1.015]), "limit": 70.0, "meter": 60,
			"lane": 0.12, "jump": 0.1, "slide": 0.05, "boost": 0.25, "solo": false,
			"plain": true},
		{"name": "train with meters of 97", "course": "open", "lanes": line, "scales": steps,
			"limit": 40.0, "meter": 97, "lane": 0.03, "jump": 0.0, "slide": 0.0, "boost": 0.0,
			"solo": true, "plain": true},
		{"name": "greybox course", "course": "greybox", "lanes": own, "scales": steps,
			"limit": 0.0, "meter": 0, "lane": 0.5, "jump": 0.5, "slide": 0.3, "boost": 0.0,
			"solo": true, "plain": false},
		{"name": "train on the greybox course", "course": "greybox", "lanes": line,
			"scales": steps, "limit": 0.0, "meter": 0, "lane": 0.08, "jump": 0.6, "slide": 0.4,
			"boost": 0.0, "solo": true, "plain": false},
		{"name": "route fixture", "course": "routes", "lanes": own,
			"scales": PackedFloat64Array([1.0, 1.03, 1.06, 1.09]), "limit": 0.0, "meter": 0,
			"lane": 0.4, "jump": 0.3, "slide": 0.0, "boost": 0.0, "solo": true, "plain": true},
	]


func _say(line: String) -> void:
	_lines.append(line)
	print(line)


func _fail(what: String) -> void:
	_failures += 1
	if _failures <= MAX_FAILURE_LINES:
		_say("OBSERVER_DIFFERENCE %s" % what)


func _count(key: String, amount: int = 1) -> void:
	_counts[key] = _counts.get(key, 0) + amount


## One seed under every assignment of the roles to the slots. Returns the ticks of the first.
func _run_assignments(scenario: Dictionary, rate: int, run_seed: int) -> int:
	var reference: Array[PackedInt64Array] = []
	var ticks: int = 0
	@warning_ignore("integer_division")
	var cases: int = ASSIGNMENTS.size() / 4
	for case: int in cases:
		var slot_of_role: PackedInt32Array = ASSIGNMENTS.slice(4 * case, 4 * case + 4)
		var context: String = "%s, %d ticks/s, seed %d, roles in the slots %s" % [
				scenario["name"], rate, run_seed, str(slot_of_role)]
		var traces: Array[PackedInt64Array] = _run(scenario, rate, run_seed, slot_of_role,
				case == 0, context)
		if traces.is_empty():
			return ticks
		if case == 0:
			reference = traces
			ticks = traces[0].size()
			continue
		for role: int in 4:
			if traces[role] == reference[role]:
				_count("role whose every tick is equal under another assignment of the slots")
				continue
			var first: int = 0
			var shorter: int = mini(traces[role].size(), reference[role].size())
			while first < shorter and traces[role][first] == reference[role][first]:
				first += 1
			_fail("%s: role %d differs from the first assignment from racing tick %d on"
					% [context, role, first] + " (%d and %d ticks)" % [traces[role].size(),
					reference[role].size()])
	return ticks


func _setup(scenario: Dictionary, rate: int, slots: PackedInt32Array) -> RaceSetup:
	var kind: String = scenario["course"]
	var race_setup: RaceSetup = null
	if kind == "routes":
		race_setup = Routes.make_setup(rate, 12.0, slots)
	else:
		race_setup = Kit.make_setup(rate, slots)
		if kind == "open":
			race_setup.course = Kit.load_open_course(PackedFloat64Array([2000.0, 4000.0]),
					6000.0)
	var limit: float = scenario["limit"]
	if limit > 0.0:
		race_setup.course.time_limit_seconds = limit
	return race_setup


func _race(race_setup: RaceSetup, context: String) -> RaceSimulation:
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		_errors += 1
		_say("OBSERVER_ERROR %s: %s" % [context, str(simulation.get_setup_problems())])
		return null
	Kit.skip_countdown(simulation)
	return simulation


## One race of four. Returns, per role, one number per racing tick that stands for the motion,
## the meter, the combo and the draft of its racer after that tick; empty if no race was made.
func _run(scenario: Dictionary, rate: int, run_seed: int, slot_of_role: PackedInt32Array,
		with_solo: bool, context: String) -> Array[PackedInt64Array]:
	var none: Array[PackedInt64Array] = []
	var role_scales: PackedFloat64Array = scenario["scales"]
	var wanted: PackedInt32Array = scenario["lanes"]
	var pack_setup: RaceSetup = _setup(scenario, rate, SLOTS)
	var base_lanes: PackedInt32Array = pack_setup.course.start_lanes.duplicate()
	var lanes: PackedInt32Array = base_lanes.duplicate()
	var scales: PackedFloat64Array = PackedFloat64Array([1.0, 1.0, 1.0, 1.0])
	var role_of_slot: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
	for role: int in 4:
		var slot: int = slot_of_role[role]
		lanes[slot] = base_lanes[role] if wanted.is_empty() else wanted[role]
		scales[slot] = role_scales[role]
		role_of_slot[slot] = role
	pack_setup.course.start_lanes = lanes
	pack_setup.speed_scales = scales
	var pack: RaceSimulation = _race(pack_setup, context)
	if pack == null:
		return none
	var proxies: Array[CollisionProxy] = pack_setup.course.build_proxies()
	var field: HazardField = HazardField.new(proxies, pack_setup.config)
	var meters: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
	var start_meter: int = scenario["meter"]
	if start_meter > 0:
		var placed: RaceState = Kit.read_state(pack)
		for racer: RacerState in placed.racers:
			racer.flow.meter = start_meter
		if Kit.write_state(pack, placed) != OK:
			_errors += 1
			_say("OBSERVER_ERROR %s: the start meters are refused" % context)
			return none
		meters.fill(start_meter)
	var twins: Array[RaceSimulation] = []
	var twin_live: Array[bool] = []
	var solo: bool = scenario["solo"]
	if with_solo and solo:
		for slot: int in SLOTS:
			var solo_setup: RaceSetup = _setup(scenario, rate, PackedInt32Array([slot]))
			solo_setup.course.start_lanes = lanes.duplicate()
			solo_setup.speed_scales = PackedFloat64Array([scales[slot]])
			var twin: RaceSimulation = _race(solo_setup, context + ", alone")
			if twin == null:
				return none
			twins.append(twin)
			twin_live.append(true)
	var generators: Array[RandomNumberGenerator] = []
	var models: Array[Model] = []
	var traces: Array[PackedInt64Array] = []
	for role: int in 4:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 104729 * (run_seed + 1) + 31 * role + rate
		generators.append(rng)
		models.append(Model.new())
		traces.append(PackedInt64Array())
	var plain: bool = scenario["plain"]
	var state: RaceState = RaceState.new()
	var alone: RacerState = RacerState.new()
	var last_tick: int = pack.get_start_tick() + pack.get_limit_ticks() + 2
	while pack.get_phase() != RaceState.Phase.ENDED and pack.get_tick() < last_tick:
		var tick: int = pack.get_tick()
		var frames: Array[InputFrame] = [null, null, null, null]
		for role: int in 4:
			frames[slot_of_role[role]] = InputFrame.create(tick,
					_random_bits(generators[role], rate, scenario))
		for index: int in twins.size():
			if twin_live[index]:
				var single: Array[InputFrame] = []
				single.resize(index + 1)
				single[index] = InputFrame.create(tick, frames[index].pressed)
				twins[index].step(single)
		var events: Array[RaceEvent] = pack.step(frames)
		pack.copy_state_to(state)
		# The race time at the end of the tick that was stepped.
		var end_time: int = tick - state.start_tick + 1
		var points: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
		var empty_points: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
		var change: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
		for event: RaceEvent in events:
			var slot: int = event.actor_slot
			if slot < 0:
				continue
			var amount: int = int(event.magnitude)
			if event.type == &"flow_granted":
				change[slot] += amount
				if event.context_tags.has(TAG_DRAFT):
					points[slot] += 1
					_count("draft point (event)")
					if amount == 0:
						empty_points[slot] += 1
						_count("draft point of 0 FLOW (event)")
					elif amount != 1:
						_fail("%s, tick %d, slot %d: a draft point of %d FLOW" % [context, tick,
								slot, amount])
						return traces
				else:
					_count("grant that is no draft point (event)")
			elif (event.type == &"boost_started" or event.type == &"overdrive_started"
					or event.type == &"flow_lost"):
				change[slot] -= amount
				_count("event %s" % event.type)
			elif event.type == &"draft_started":
				_count("event draft_started")
			elif event.type == &"draft_ended":
				_count("event draft_ended %s" % event.context_tags[0])
			elif event.type == &"hit" or event.type == &"fell" or event.type == &"finished":
				_count("event %s" % event.type)
		for index: int in state.racers.size():
			var racer: RacerState = state.racers[index]
			var slot: int = racer.slot
			var model: Model = models[slot]
			var expected: int = 0
			if racer.finished:
				model.clear()
			else:
				var in_range: bool = _drafts(index, state, proxies, field, end_time)
				if in_range:
					_count("tick of a racer in the eligible range (model)")
				var closed: int = model.closed
				var capped: int = model.capped
				expected = model.advance(in_range, rate)
				_count("encounter closed after 2 s outside the range (model)",
						model.closed - closed)
				_count("encounter that reached 12 FLOW (model)", model.capped - capped)
			var draft: DraftState = racer.draft
			if expected != points[slot]:
				_fail("%s, tick %d, slot %d: the model expects %d draft points, the race gave %d"
						% [context, tick, slot, expected, points[slot]]
						+ " (model ticks %d encounter %d outside %d; race ticks %d encounter %d"
						% [model.draft_ticks, model.encounter, model.outside, draft.draft_ticks,
						draft.encounter_flow] + " outside %d verdict %d)" % [draft.outside_ticks,
						int(draft.verdict)])
				return traces
			if (draft.draft_ticks != model.draft_ticks or draft.encounter_flow != model.encounter
					or draft.outside_ticks != model.outside or draft.points_total != model.total):
				_fail("%s, tick %d, slot %d: the draft state differs: model ticks %d encounter %d"
						% [context, tick, slot, model.draft_ticks, model.encounter]
						+ " outside %d total %d; race ticks %d encounter %d outside %d total %d"
						% [model.outside, model.total, draft.draft_ticks, draft.encounter_flow,
						draft.outside_ticks, draft.points_total] + " verdict %d"
						% int(draft.verdict))
				return traces
			meters[slot] += change[slot]
			if racer.flow.meter != meters[slot]:
				_fail("%s, tick %d, slot %d: the meter is %d, its events give %d" % [context,
						tick, slot, racer.flow.meter, meters[slot]])
				return traces
			if empty_points[slot] > 0 and racer.flow.meter != METER_MAX:
				_fail("%s, tick %d, slot %d: a draft point of 0 FLOW at a meter of %d"
						% [context, tick, slot, racer.flow.meter])
				return traces
			if plain and (racer.flow.combo_count != 0 or racer.flow.grace_ticks_left != 0):
				_fail("%s, tick %d, slot %d: a combo of %d with a grace of %d ticks on a course"
						% [context, tick, slot, racer.flow.combo_count,
						racer.flow.grace_ticks_left] + " without skill opportunities")
				return traces
			var motion_bytes: PackedByteArray = racer.motion.to_bytes()
			traces[role_of_slot[slot]].append(hash([motion_bytes, racer.flow.meter,
					racer.flow.combo_count, draft.draft_ticks, draft.encounter_flow,
					draft.outside_ticks, draft.points_total, racer.finished, points[slot]]))
			if index < twins.size() and twin_live[index]:
				if not twins[index].copy_racer_to(slot, alone):
					_fail("%s, slot %d: the race alone has no such racer" % [context, slot])
					return traces
				if alone.motion.to_bytes() != motion_bytes:
					_fail("%s, tick %d, slot %d: the motion differs from the race alone (s %.9f"
							% [context, tick, slot, racer.motion.s] + " and %.9f, speed %.9f and %.9f)"
							% [alone.motion.s, racer.motion.forward_speed,
							alone.motion.forward_speed])
					return traces
				_count("tick of a racer whose motion equals that of its race alone")
				if racer.finished:
					twin_live[index] = false
	return traces


## True if the racer at `index` has a rival in the eligible range of 01 after the tick.
func _drafts(index: int, state: RaceState, proxies: Array[CollisionProxy], field: HazardField,
		end_time: int) -> bool:
	var me: MotionState = state.racers[index].motion
	for other: int in state.racers.size():
		if other == index or state.racers[other].finished:
			continue
		var rival: MotionState = state.racers[other].motion
		var gap: float = rival.s - me.s
		if gap < MIN_GAP or gap > MAX_GAP or absf(rival.lateral - me.lateral) > LATERAL:
			continue
		if rival.route_id != me.route_id:
			_count("tick of a pair inside gap and lateral on two routes (model)")
			continue
		if absf(rival.height - me.height) > LEVEL:
			_count("tick of a pair inside gap and lateral on two levels (model)")
			continue
		if _wall(me, rival, proxies, field, end_time):
			_count("tick of a pair inside gap and lateral with a solid proxy between (model)")
			continue
		return true
	return false


## True if the straight line from `me` to `rival` in plan view passes through the open box of a
## solid proxy of their route, where the box is at the race time `end_time`. The line is cut to
## the range of the box along the route first; then the lateral range of that piece is compared
## with the lateral range of the box.
func _wall(me: MotionState, rival: MotionState, proxies: Array[CollisionProxy],
		field: HazardField, end_time: int) -> bool:
	var along: float = rival.s - me.s
	var across: float = rival.lateral - me.lateral
	for index: int in proxies.size():
		var proxy: CollisionProxy = proxies[index]
		if proxy.has_tag(&"gap") or proxy.route_id != me.route_id:
			continue
		var box: PackedFloat64Array = field.box_at(index, end_time)
		var from: float = maxf(0.0, (box[0] - me.s) / along)
		var to: float = minf(1.0, (box[1] - me.s) / along)
		if from >= to:
			continue
		var first: float = me.lateral + from * across
		var second: float = me.lateral + to * across
		if minf(first, second) < box[3] and maxf(first, second) > box[2]:
			return true
	return false


func _random_bits(rng: RandomNumberGenerator, rate: int, scenario: Dictionary) -> int:
	var per_tick: float = 1.0 / float(rate)
	var lane_rate: float = scenario["lane"]
	var jump_rate: float = scenario["jump"]
	var slide_rate: float = scenario["slide"]
	var boost_rate: float = scenario["boost"]
	var bits: int = 0
	var lane: float = rng.randf()
	if lane < lane_rate * per_tick:
		bits |= InputFrame.LANE_LEFT
	elif lane < 2.0 * lane_rate * per_tick:
		bits |= InputFrame.LANE_RIGHT
	if rng.randf() < jump_rate * per_tick:
		bits |= InputFrame.JUMP
	if rng.randf() < slide_rate * per_tick:
		bits |= InputFrame.SLIDE
	if rng.randf() < boost_rate * per_tick:
		bits |= InputFrame.BOOST
	return bits
