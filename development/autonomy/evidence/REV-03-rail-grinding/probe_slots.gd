extends SceneTree
## Reviewer probe of REV-03-rail-grinding (independent review of task 03-rail-grinding): four
## racers in one race against the same four racers alone. It is no part of the test suite and
## changes no project file:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-rail-grinding/probe_slots.gd
##       -- --out=<file> --seeds=<n>
## The rail suites and the other reviewer probes run one racer (slot 0). Here, on the fixture
## course of tests/race/rail_kit.gd, at 60 and 120 ticks per second and at 12 and 18 m/s, the
## slots 0 to 3 start on rail A (31 m and 46 m), on rail B (41 m) and on the ground before the
## surface rail C (140 m, lane 0) and take seeded random inputs to the finish. Each racer is also
## run alone, in a race of its slot only, with the same start and the same inputs. No rule of
## Phase 03 so far couples two racers, so for every slot and every tick up to its finish the
## canonical bytes of its `RacerState` must be equal in both races, and so must its records of
## the skill log.
## Exit code 0 if nothing differed, 1 otherwise, 2 if the arguments are wrong or a race cannot
## be set up.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const NONE: int = -1
const SLOTS: PackedInt32Array = [0, 1, 2, 3]
## Per slot: the rail that it starts on (`NONE`: the ground of lane 0) and its place.
const START_RAILS: PackedInt32Array = [Rails.RAIL_A, Rails.RAIL_A, Rails.RAIL_B, NONE]
const START_S: PackedFloat64Array = [31.0, 46.0, 41.0, 140.0]
const RUN_SECONDS: float = 25.0
const MAX_FAILURE_LINES: int = 12

var _lines: PackedStringArray = PackedStringArray()
var _failures: int = 0
var _errors: int = 0
var _counts: Dictionary[String, int] = {}


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text("out")
	var seeds: int = arguments.get_int("seeds", 10)
	if out_path == "" or not arguments.unknown_names(PackedStringArray(["out",
			"seeds"])).is_empty():
		print("SLOTS_ERROR usage: -- --out=<file> [--seeds=<n>]")
		quit(2)
		return
	_say("# Reviewer probe: four racers together against the same four alone")
	_say("")
	_say("Seeds per block: %d." % seeds)
	_say("")
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var before: int = _failures
			var ticks: int = 0
			for run_seed: int in seeds:
				ticks += _run(rate, speed, run_seed)
			_say("- %d ticks/s, %s m/s: %d runs, %d ticks of the race of four, %d differences" % [
					rate, speed, seeds, ticks, _failures - before])
	_say("")
	_say("## What the races of four met (all blocks)")
	var keys: Array = _counts.keys()
	keys.sort()
	for key: String in keys:
		_say("- %s: %d" % [key, _counts[key]])
	_say("")
	_say("SLOTS_SUMMARY differences=%d errors=%d" % [_failures, _errors])
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("SLOTS_ERROR cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	if _errors > 0:
		quit(2)
		return
	quit(0 if _failures == 0 else 1)


func _say(line: String) -> void:
	_lines.append(line)
	print(line)


func _fail(what: String) -> void:
	_failures += 1
	if _failures <= MAX_FAILURE_LINES:
		_say("SLOTS_DIFFERENCE %s" % what)


func _count(key: String, amount: int = 1) -> void:
	_counts[key] = _counts.get(key, 0) + amount


## A race of the given slots on the fixture course after its countdown and its first racing
## tick, with every racer at the start of its slot; null if that cannot be made.
func _make(rate: int, speed: float, slots: PackedInt32Array) -> RaceSimulation:
	var race_setup: RaceSetup = Kit.make_setup(rate, slots, speed)
	race_setup.course = Rails.build()
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if simulation == null:
		return null
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	var state: RaceState = Kit.read_state(simulation)
	for placed: RacerState in state.racers:
		var rail_id: int = START_RAILS[placed.slot]
		var lane: int = Rails.rail_lane(rail_id) if rail_id != NONE else 0
		placed.motion.reset_to_lane(lane, Rails.lane_center(0, lane))
		placed.motion.route_id = 0
		placed.motion.s = START_S[placed.slot]
		placed.motion.forward_speed = speed
		placed.stage_index = Rails.stage_at(placed.motion.s)
		placed.checkpoints_passed = placed.stage_index
		placed.grind.clear()
		placed.launch.clear()
		if rail_id != NONE:
			placed.motion.mode = MotionState.Mode.GRINDING
			placed.motion.height = Rails.rail_height(rail_id)
			placed.grind.rail_id = rail_id
			placed.grind.entry_tick = state.tick - 1
	if Kit.write_state(simulation, state) != OK:
		return null
	return simulation


## One run: the race of four and the four races of one, with the same inputs per slot. Returns
## the ticks of the race of four.
func _run(rate: int, speed: float, run_seed: int) -> int:
	var context: String = "%d ticks/s, %s m/s, seed %d" % [rate, speed, run_seed]
	var together: RaceSimulation = _make(rate, speed, SLOTS)
	var alone: Array[RaceSimulation] = []
	var generators: Array[RandomNumberGenerator] = []
	for slot: int in SLOTS:
		alone.append(_make(rate, speed, PackedInt32Array([slot])))
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 7919 * (run_seed + 1) + slot
		generators.append(rng)
	if together == null or alone.has(null):
		_errors += 1
		_say("SLOTS_ERROR a race cannot be set up, %s" % context)
		return 0
	var compared: Array[bool] = [true, true, true, true]
	var ticks: int = 0
	for _tick: int in int(RUN_SECONDS * float(rate)):
		if together.get_phase() == RaceState.Phase.ENDED:
			break
		var tick: int = together.get_tick()
		var frames: Array[InputFrame] = []
		for slot: int in SLOTS:
			var bits: int = _random_bits(generators[slot], rate)
			frames.append(InputFrame.create(tick, bits))
			if compared[slot]:
				var single: Array[InputFrame] = []
				single.resize(slot + 1)
				single[slot] = InputFrame.create(alone[slot].get_tick(), bits)
				alone[slot].step(single)
		var events: Array[RaceEvent] = together.step(frames)
		ticks += 1
		for event: RaceEvent in events:
			if (event.type == RaceEvents.GRIND_STARTED or event.type == RaceEvents.GRIND_ENDED
					or event.type == RaceEvents.TRANSFER_STARTED
					or event.type == RaceEvents.PERFECT_ACTION):
				_count("event %s %s" % [event.type,
						event.context_tags[0] if not event.context_tags.is_empty() else &""])
		var state: RaceState = Kit.read_state(together)
		for slot: int in SLOTS:
			if not compared[slot]:
				continue
			var mine: RacerState = state.racers[slot]
			var twin: RacerState = Kit.read_state(alone[slot]).racers[0]
			if _bytes(mine) != _bytes(twin):
				_fail("%s, tick %d, slot %d: the state of the racer differs (s %.6f and %.6f,"
						% [context, tick, slot, mine.motion.s, twin.motion.s]
						+ " meter %d and %d, rail %d and %d)" % [mine.flow.meter,
						twin.flow.meter, mine.grind.rail_id, twin.grind.rail_id])
				compared[slot] = false
			elif mine.finished:
				compared[slot] = false
				_count("racer finished with equal states in every tick")
	if together.get_skill_log_dropped() != 0:
		_count("race of four whose skill log dropped records (records not compared)")
		return ticks
	var log: Array[SkillLogEntry] = together.get_skill_log()
	for slot: int in SLOTS:
		var mine: PackedStringArray = _texts(log, slot)
		var twin: PackedStringArray = _texts(alone[slot].get_skill_log(), slot)
		_count("record of the skill log compared", mine.size())
		if mine != twin:
			_fail("%s, slot %d: the records differ: together %s, alone %s" % [context, slot,
					str(mine), str(twin)])
	return ticks


func _bytes(racer: RacerState) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	racer.write_to(writer)
	return writer.to_bytes()


## The records of a slot, each as one text with every value that a judge writes.
func _texts(log: Array[SkillLogEntry], slot: int) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for entry: SkillLogEntry in log:
		if entry.slot != slot:
			continue
		texts.append("%d %s %s id %d key %d group %d base %d x%d paid %d meter %d combo %d"
				% [entry.tick, entry.outcome, entry.reason, entry.opportunity_id, entry.key,
				entry.group_id, entry.base_flow, entry.multiplier, entry.flow_change,
				entry.meter_after, entry.combo_after] + " start %d" % entry.start_tick)
	return texts


func _random_bits(rng: RandomNumberGenerator, rate: int) -> int:
	var per_second: float = 1.0 / float(rate)
	var bits: int = 0
	if rng.randf() < 0.4 * per_second:
		bits |= InputFrame.JUMP_CONTEXT
	var lane: float = rng.randf()
	if lane < 0.4 * per_second:
		bits |= InputFrame.LANE_LEFT
	elif lane < 1.6 * per_second:
		bits |= InputFrame.LANE_RIGHT
	if rng.randf() < 0.3 * per_second:
		bits |= InputFrame.BOOST
	return bits
