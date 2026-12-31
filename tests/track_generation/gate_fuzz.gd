extends RefCounted
## Rule C6 of docs/plans/PHASE_03.md section 4.2 over whole races (task 03-traversal-validation):
## four racers from the start grid press seeded random inputs from the first tick after the
## countdown until each has finished or the time limit of the race ends it: in each tick nothing
## (one tick in two), one action or two (`guard_fuzz_kit.gd` `random_press`: the lane presses,
## JUMP, JUMP_CONTEXT, SLIDE, Shift (BOOST) and E (POWERSTEP)), and the hold of E turned over one
## tick in ten; each racer draws from its own seeded stream. The gate judge
## (tests/track_generation/gate_judge.gd), which knows the course only as the gate positions, the
## connectors and the anchors of its data, observes every racer in every tick. Used by the tool
## tests/track_generation/traversal_guards.gd. Bound by path:
## `preload("res://tests/track_generation/gate_fuzz.gd")`.

const Judge := preload("res://tests/track_generation/gate_judge.gd")
const Windows := preload("res://tests/track_generation/gate_windows.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const Fuzz := preload("res://tests/flow/guard_fuzz_kit.gd")

const SLOTS: int = 4


## One racer's random sequence in one race, and what came of it.
class Sequence extends RefCounted:
	var seed_value: int = 0
	var slot: int = 0
	## Ticks in which it pressed (until it finished), and those with a press.
	var ticks: int = 0
	var presses: int = 0
	var flow_granted: int = 0
	var draft_starts: int = 0
	var hits: int = 0
	var falls: int = 0
	var route_changes: int = 0
	## Per route, the largest position it had there.
	var max_s: Dictionary[int, float] = {}
	var finished: bool = false
	var checkpoints_at_end: int = 0


## Runs one race per four seeds of `seeds` in `simulation` (a race of four racers after its
## countdown, not stepped since), each race from that same state, with `judge` watching every
## tick. A racer without a seed (the last race of a count that four does not divide) presses
## nothing and is judged as well. Returns the sequences in the order of the seeds; fewer if the
## race refuses its own state.
static func run_races(simulation: RaceSimulation, judge: Judge,
		seeds: PackedInt64Array) -> Array[Sequence]:
	var done: Array[Sequence] = []
	var pristine: PackedByteArray = Kit.snapshot_of(Kit.read_state(simulation))
	var limit: int = simulation.get_tick() + roundi(
			judge.get_course().time_limit_seconds / simulation.get_params().tick_seconds) + 2
	var inputs: Array[InputFrame] = []
	var randoms: Array[RandomNumberGenerator] = []
	for slot: int in SLOTS:
		inputs.append(InputFrame.new())
		randoms.append(RandomNumberGenerator.new())
	var held: PackedByteArray = PackedByteArray()
	held.resize(SLOTS)
	var before: RaceState = RaceState.new()
	var after: RaceState = RaceState.new()
	for first: int in range(0, seeds.size(), SLOTS):
		if simulation.restore(pristine) != OK:
			return done
		var race: Array[Sequence] = []
		for slot: int in mini(SLOTS, seeds.size() - first):
			var sequence: Sequence = Sequence.new()
			sequence.seed_value = seeds[first + slot]
			sequence.slot = slot
			race.append(sequence)
			randoms[slot].seed = sequence.seed_value
			held[slot] = 0
		simulation.copy_state_to(after)
		judge.start(after)
		while simulation.get_phase() != RaceState.Phase.ENDED and simulation.get_tick() < limit:
			var swap: RaceState = before
			before = after
			after = swap
			for slot: int in SLOTS:
				var frame: InputFrame = inputs[slot]
				frame.tick = simulation.get_tick()
				frame.pressed = 0
				frame.held = 0
				if slot >= race.size() or before.racers[slot].finished:
					continue
				frame.pressed = Fuzz.random_press(randoms[slot])
				if randoms[slot].randi_range(0, 9) == 0:
					held[slot] = 1 - held[slot]
				frame.held = InputFrame.POWERSTEP if held[slot] != 0 else 0
				race[slot].ticks += 1
				race[slot].presses += 1 if frame.pressed != 0 else 0
			var stepped: int = simulation.get_tick()
			var events: Array[RaceEvent] = simulation.step(inputs)
			simulation.copy_state_to(after)
			judge.observe(stepped, before, after, events)
			_record(race, events, before, after)
		for sequence: Sequence in race:
			var racer: RacerState = after.racers[sequence.slot]
			sequence.finished = racer.finished
			sequence.checkpoints_at_end = racer.checkpoints_passed
		done.append_array(race)
	return done


## What a tick did to the sequences of a race.
static func _record(race: Array[Sequence], events: Array[RaceEvent], before: RaceState,
		after: RaceState) -> void:
	for event: RaceEvent in events:
		if event.actor_slot < 0 or event.actor_slot >= race.size():
			continue
		var sequence: Sequence = race[event.actor_slot]
		if event.type == RaceEvents.FLOW_GRANTED:
			sequence.flow_granted += roundi(event.magnitude)
		elif event.type == RaceEvents.DRAFT_STARTED:
			sequence.draft_starts += 1
		elif event.type == RaceEvents.HIT:
			sequence.hits += 1
		elif event.type == RaceEvents.FELL:
			sequence.falls += 1
	for sequence: Sequence in race:
		var motion: MotionState = after.racers[sequence.slot].motion
		if motion.route_id != before.racers[sequence.slot].motion.route_id:
			sequence.route_changes += 1
		sequence.max_s[motion.route_id] = maxf(sequence.max_s.get(motion.route_id, -INF), motion.s)


## Why a sequence breaks rule C6 beyond the judge: a finish without every checkpoint, or more FLOW
## than the bound of the distinct opportunities that it reached (`Windows.flow_bound`). Empty if
## neither.
static func problems_of(sequence: Sequence, course: RaceCourse, draft_cap: int,
		speed_cap: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if sequence.finished and sequence.checkpoints_at_end != course.checkpoints.size():
		found.append("finished with %d of %d checkpoints" % [sequence.checkpoints_at_end,
				course.checkpoints.size()])
	var bound: int = Windows.flow_bound(course, sequence.max_s, sequence.draft_starts, draft_cap,
			speed_cap)
	if sequence.flow_granted > bound:
		found.append("FLOW %d over the bound %d" % [sequence.flow_granted, bound])
	return found
