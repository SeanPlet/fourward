extends RefCounted
## What the traversal suites and the tool tests/track_generation/traversal_guards.gd share (task
## 03-traversal-validation; docs/plans/PHASE_03.md section 4.3): the reachability checker of every
## configuration, that is the Phase 03 course and each template alone at 60 and 120 ticks per
## second and at 12 and 18 m/s, checked once per run with the 36 checks side by side
## (`Kit.run_side_by_side`: a checker keeps its whole state in its own objects and only reads the
## course); and the replay of the safe paths of a checker in `RaceSimulation`.
##
## A replay places four paths at a time into a race of four racers: from the state of the race
## after its countdown, each racer gets the motion of the start of its path (a racer on a rail also
## its rail, entered one tick before), and the race is stepped with the presses of the paths. A
## path is replayed when its racer meets no hit and no fall during its presses and ends in the
## motion that the checker gave, byte for byte. The racers of one race do not touch each other.
## Every batch starts from the same state after the countdown, so no batch inherits the FLOW, the
## stage or the finish of another, and no replay comes near the time limit of the race.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const SPEEDS: PackedFloat64Array = [12.0, 18.0]
## The name of the Phase 03 course among the configurations; the others are the template ids.
const COURSE: String = "course"
const SLOTS: PackedInt32Array = [0, 1, 2, 3]

static var _checked: Dictionary[String, TraversalChecker] = {}
static var _ruled: Dictionary[String, TraversalRules] = {}


## "course" and the ids of the eight templates, in the order of the registry.
static func course_names() -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray([COURSE])
	for id: StringName in Segments.registry().ids():
		names.append(String(id))
	return names


## The course of a configuration name.
static func course_of(name: String) -> RaceCourse:
	if name == COURSE:
		return Segments.course().course
	return Segments.alone(StringName(name)).course


static func config_key(name: String, rate: int, speed: float) -> String:
	return "%s %d %s" % [name, rate, speed]


## Every configuration's checker after `check()`, by `config_key`. Read only.
static func checked() -> Dictionary[String, TraversalChecker]:
	if not _checked.is_empty():
		return _checked
	# The courses and the tunables are loaded here; each job builds and runs its own checker and
	# puts it into its own list.
	var keys: PackedStringArray = PackedStringArray()
	var setups: Array[Array] = []
	var made: Array[Array] = []
	for name: String in course_names():
		var course: RaceCourse = course_of(name)
		for rate: int in Kit.RATES:
			for speed: float in SPEEDS:
				keys.append(config_key(name, rate, speed))
				setups.append([course, Kit.load_movement(speed), Kit.load_simulation(rate)])
				made.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			var checker: TraversalChecker = TraversalChecker.new(setups[index][0],
					setups[index][1], setups[index][2])
			checker.check()
			made[index].append(checker), keys.size())
	for index: int in keys.size():
		_checked[keys[index]] = made[index][0]
	return _checked


## Every configuration's `TraversalRules` after `check()` with the checker of the same
## configuration, by `config_key`, made side by side once per run. Read only.
static func ruled() -> Dictionary[String, TraversalRules]:
	if not _ruled.is_empty():
		return _ruled
	var all_checked: Dictionary[String, TraversalChecker] = checked()
	var keys: PackedStringArray = PackedStringArray()
	var setups: Array[Array] = []
	var made: Array[Array] = []
	for name: String in course_names():
		for rate: int in Kit.RATES:
			for speed: float in SPEEDS:
				var key: String = config_key(name, rate, speed)
				keys.append(key)
				setups.append([course_of(name), Kit.load_movement(speed),
						Kit.load_simulation(rate), all_checked[key]])
				made.append([])
	Kit.run_side_by_side(func(index: int) -> void:
			var found: TraversalRules = TraversalRules.new(setups[index][0], setups[index][1],
					setups[index][2])
			found.check(setups[index][3])
			made[index].append(found), keys.size())
	for index: int in keys.size():
		_ruled[keys[index]] = made[index][0]
	return _ruled


## The rail entries that the rules of a configuration found: by rail id, the start of the free
## racer and the position from which it presses JUMP (NAN if no snap was found).
static func rail_entries(rules: TraversalRules) -> Dictionary[int, PackedFloat64Array]:
	var entries: Dictionary[int, PackedFloat64Array] = {}
	for fact: Dictionary in rules.facts:
		if String(fact["rule"]) == "I5" and String(fact["kind"]) == "entry":
			var id: int = int(String(fact["name"]).get_slice(" ", 4))
			entries[id] = PackedFloat64Array([float(fact["from_s"]), float(fact["trigger_s"])])
	return entries


## The race of a replay: four racers on `course` at `rate`, at the base speed `speed`.
static func replay_race(course: RaceCourse, rate: int, speed: float) -> RaceSimulation:
	var race_setup: RaceSetup = Segments.setup_on(course, rate)
	race_setup.movement = Kit.load_movement(speed)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if simulation != null:
		Kit.skip_countdown(simulation)
	return simulation


## Replays `paths` in `simulation` (a race of `replay_race`, not stepped since). Returns one text
## per path that met a hit or a fall, or ended in another motion than its own; empty if none did.
static func replay_failures(simulation: RaceSimulation,
		paths: Array[Dictionary]) -> PackedStringArray:
	var failures: PackedStringArray = PackedStringArray()
	var pristine: PackedByteArray = Kit.snapshot_of(Kit.read_state(simulation))
	var inputs: Array[InputFrame] = []
	for slot: int in SLOTS:
		inputs.append(InputFrame.new())
	var racer: RacerState = RacerState.new()
	# Paths of about the same length share a race: a batch lasts as long as its longest path.
	var ordered: Array[Dictionary] = paths.duplicate()
	ordered.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
			return ((first["presses"] as PackedInt32Array).size()
					< (second["presses"] as PackedInt32Array).size()))
	for first: int in range(0, ordered.size(), SLOTS.size()):
		var batch: Array[Dictionary] = ordered.slice(first, first + SLOTS.size())
		if simulation.restore(pristine) != OK:
			failures.append("the state after the countdown is refused")
			return failures
		var state: RaceState = Kit.read_state(simulation)
		var tick: int = simulation.get_tick()
		var longest: int = 0
		for index: int in batch.size():
			var path: Dictionary = batch[index]
			var placed: RacerState = state.racers[index]
			placed.motion.read_from(CanonicalReader.new(path["start"]))
			placed.grind.clear()
			if int(path["rail"]) != GrindState.NONE:
				placed.grind.rail_id = int(path["rail"])
				placed.grind.entry_tick = tick - int(path["tick"])
			longest = maxi(longest, (path["presses"] as PackedInt32Array).size())
		if Kit.write_state(simulation, state) != OK:
			for path: Dictionary in batch:
				failures.append("%s: the race refuses its start" % describe(path))
			continue
		for index: int in batch.size():
			if (batch[index]["presses"] as PackedInt32Array).is_empty():
				_compare_end(simulation, index, batch[index], racer, failures)
		for step: int in longest:
			for index: int in SLOTS.size():
				var presses: PackedInt32Array = PackedInt32Array()
				if index < batch.size():
					presses = batch[index]["presses"]
				inputs[index].tick = simulation.get_tick()
				inputs[index].pressed = presses[step] if step < presses.size() else 0
			for event: RaceEvent in simulation.step(inputs):
				if ((event.type == RaceEvents.HIT or event.type == RaceEvents.FELL)
						and event.actor_slot < batch.size()
						and step < (batch[event.actor_slot]["presses"] as PackedInt32Array).size()):
					failures.append("%s: %s in tick %d of %d" % [describe(batch[event.actor_slot]),
							event.type, step, (batch[event.actor_slot]["presses"]
							as PackedInt32Array).size()])
			for index: int in batch.size():
				if step + 1 == (batch[index]["presses"] as PackedInt32Array).size():
					_compare_end(simulation, index, batch[index], racer, failures)
	return failures


static func _compare_end(simulation: RaceSimulation, slot: int, path: Dictionary,
		racer: RacerState, failures: PackedStringArray) -> void:
	simulation.copy_racer_to(slot, racer)
	if racer.motion.to_bytes() != path["end"]:
		failures.append("%s: the race ends it at %.4f m of route %d, the checker at %.4f m"
				% [describe(path), racer.motion.s, racer.motion.route_id, float(path["end_s"])])


## The name of a path in a failure: its row, its start and its plan.
static func describe(path: Dictionary) -> String:
	return "%s, start kind %d in lane %d, target %d, action %d, %d ticks" % [path["row"],
			int(path["start_kind"]), int(path["lane"]), int(path["target"]), int(path["action"]),
			(path["presses"] as PackedInt32Array).size()]
