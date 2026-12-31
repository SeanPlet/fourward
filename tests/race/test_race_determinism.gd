extends "res://tests/harness/suite.gd"
## Determinism of a race (docs/TECHNICAL_PLAN.md TD-004 item 5, TD-033 and TD-034): one race of
## four racers, each driven by a recorded input script, is run at each tick rate, and its state
## hash after every 60th tick and at the end and its end tick are pinned per rate. A second run in
## the same process must give the same hashes and end (the long run, `LONG_TESTS`; since task
## 03-test-time-budget the default run makes one run per rate). A snapshot that is restored into
## a new `RaceSimulation` and replayed for `SimulationConfig.max_replay_ticks` ticks must
## reproduce the hash and the events of every replayed tick: what a client does after a
## correction (TD-006). The replay test compares the bytes of the two states of a tick, which the
## hash is made of: equal bytes have equal hashes, and neither side is hashed (task 03-slipstream).
##
## Re-pinning (docs/TESTING_GUIDE.md section 9.3): a pinned hash changes only when the rules of
## the movement or of the race, a tunable of resources/movement, a shape of
## resources/obstacles, the greybox course, one of the four recorded scripts or the byte layout
## of the state changes on purpose. The task that makes such a change replaces the values of
## `PINNED` with the ones that the failing check prints, and says so in its evidence. A hash
## that changes for any other reason is a defect.

const Kit := preload("res://tests/race/race_kit.gd")

const SLOTS: PackedInt32Array = [0, 1, 2, 3]
## The recorded script of each slot.
const SCRIPTS: PackedStringArray = ["clean_01", "clean_05", "clean_07", "clean_09"]
## "Every 60th tick" of the definition of docs/plans/PHASE_01.md section 4.1.
const HASH_INTERVAL_TICKS: int = CleanFinishChecker.HASH_INTERVAL_TICKS
## How long the short races of the last test run: past the first rows of the course.
const SHORT_RACE_SECONDS: float = 4.5

## Per tick rate: the hash of the last state, and the hash over the hashes of every sample.
## Re-pinned by task 02-flow-meter-boost: the state holds the FLOW fields and the snapshot
## version is 2 (TD-047). Re-pinned by task 02-perfect-dodge-slide: the state holds the skill
## attempts and the snapshot version is 3 (TD-048); the four scripts earn no FLOW (old and new
## values in the COMMANDS.md of each evidence folder). Re-pinned by task 02-powerstep-chain: the
## state holds the Powerstep state and the Powerstep flag of each attempt, and the snapshot
## version is 4 (TD-049); the scripts never hold E (before: 60 final "1953cd22b9107822", samples
## "555b4913676235a7"; 120 final "48055af67df86fc6", samples "5dff3716694844e6"). Re-pinned by
## task 02-trick-landing: the state holds the launch of each racer and the snapshot version is 5
## (TD-050); no script reaches the ramp of the course (before: 60 final "13040578ed74065b",
## samples "3c49c081bbdca051"; 120 final "791d8473e4535e9d", samples "3a81e42ec39242c8").
## Re-pinned by task 03-route-graph: the state holds the mapped progress of each racer and the
## snapshot version is 6 (TD-057); on route 0 it is the position, so no movement changes (before:
## 60 final "2c53afe19aa7a652", samples "313e816bb3c3b5db"; 120 final "73c960e5bffd1a59",
## samples "556adcd369a635bc"). Re-pinned by task 03-rail-grinding: the state holds the grind of
## each racer and the snapshot version is 7 (TD-058); the course has no rail, so no movement
## changes (before: 60 final "53685d6595170aad", samples "4fde1421efb2f5a7"; 120 final
## "35b055abd49b656c", samples "4f142ddc96082859"). Re-pinned by task 03-slipstream: the bytes of
## a race with rivals hold the slipstream of each racer and their version is 8 (TD-059); the end
## tick and the four clean finishes are the same (before: 60 final "25ea6927bd11a702", samples
## "1b5edbdaf01d9d5c"; 120 final "3134b5c6635a4a9e", samples "0ba689f426150d4c").
const PINNED: Dictionary[int, Dictionary] = {
	60: {"final": "1f58328b814cf10e", "samples": "3a55d4f8ad2af7e4"},
	120: {"final": "6671992cda86baf3", "samples": "0571c7e7857367d2"},
}

## The tick in which the race of each rate ends (`race_ended`, in the tick in which the last of the
## four racers finishes), pinned by task 03-test-time-budget so that the one run of the default
## run plans the windows of the replay test before it starts. It changes with `PINNED` when the
## course, a rule, a tunable or a script changes on purpose (docs/TESTING_GUIDE.md section 9.3).
const END_TICKS: Dictionary[int, int] = {60: 3794, 120: 7589}

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5):
## the second run of the race in one process. The default run checks the one run of each rate
## against the hashes pinned from the runs of earlier processes; the replay test shows in this
## process that a restored race gives the hash of every replayed tick of that run, and
## tests/app/test_scripted_race_runs.gd that a second run of a script gives the hash of the first.
const LONG_TESTS: PackedStringArray = [
	"test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates",
]

## The run of each rate, made once for the tests of this suite: every test runs on a new instance
## of the suite, and a run of four racers takes about half a second.
static var _runs: Dictionary[int, Dictionary] = {}


## Races of four racers over the whole course at each rate.
func get_timeout_msec() -> int:
	return 60000


func test_every_rate_of_the_suites_has_pinned_hashes() -> void:
	check_eq(PackedInt32Array(PINNED.keys()), Kit.RATES, "rates with pinned hashes")
	check_eq(PackedInt32Array(END_TICKS.keys()), Kit.RATES, "rates with a pinned end tick")


func test_one_run_gives_the_pinned_hashes_and_end_tick_at_60_ticks_per_second() -> void:
	check_run(60)


func test_one_run_gives_the_pinned_hashes_and_end_tick_at_120_ticks_per_second() -> void:
	check_run(120)


## The long run (`LONG_TESTS`): a second run of the race in the same process gives the hash after
## every 60th tick, the hash at the end and the end tick of the first run, at both rates.
func test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var first: Dictionary = run_of(rate)
		var second: Dictionary = run_race(rate, -1)
		var first_samples: PackedInt64Array = first["samples"]
		var second_samples: PackedInt64Array = second["samples"]
		check(first_samples.size() >= 2, "samples of a run: %d, %s" % [first_samples.size(), note])
		check_eq(second_samples.size(), first_samples.size(), "samples of the second run, %s"
				% note)
		var differing: int = 0
		for index: int in mini(first_samples.size(), second_samples.size()):
			if first_samples[index] != second_samples[index]:
				differing += 1
		check_eq(differing, 0, "samples of every 60th tick that differ in the second run, %s"
				% note)
		check_eq(second["final"], first["final"], "hash at the end, second run, %s" % note)
		check_eq(second["end_tick"], first["end_tick"], "last tick, second run, %s" % note)


func test_a_snapshot_restored_into_a_new_race_replays_every_tick_with_the_same_hash() -> void:
	for rate: int in Kit.RATES:
		var record: Dictionary = run_of(rate)
		var snapshots: Dictionary = record["snapshots"]
		var states_after: Dictionary[int, PackedByteArray] = record["states_after"]
		var event_texts: Dictionary = record["event_texts"]
		var end_tick: int = record["end_tick"]
		var windows: PackedInt32Array = record["windows"]
		check_eq(snapshots.size(), windows.size(), "snapshots of the run at %d ticks per second"
				% rate)
		var race_setup: RaceSetup = Kit.make_setup(rate, SLOTS)
		var replay_ticks: int = race_setup.config.max_replay_ticks
		var presses: int = 0
		var events_replayed: int = 0
		for from: int in windows:
			var note: String = "from tick %d at %d ticks per second" % [from, rate]
			var bytes: PackedByteArray = snapshots[from]
			# A new race with the same set-up takes the state and goes on from it.
			var fresh: RaceSimulation = Kit.make_race(Kit.make_setup(rate, SLOTS))
			var players: Array[InputScriptPlayer] = players_for(race_setup, fresh.get_start_tick())
			var inputs: Array[InputFrame] = []
			check_eq(fresh.restore(bytes), OK, "the snapshot is taken, %s" % note)
			check_eq(fresh.get_tick(), from, "the tick of the restored race, %s" % note)
			check_eq(fresh.state_hash(), SimHash.hash_bytes(bytes), "its hash, %s" % note)
			for pass_index: int in 2:
				var wrong_states: int = 0
				var wrong_events: int = 0
				var replayed: int = 0
				for index: int in replay_ticks:
					var tick: int = fresh.get_tick()
					if tick > end_tick:
						break
					for player: InputScriptPlayer in players:
						player.write_frame(tick, inputs)
						presses += 1 if player.pressed_at(tick) != 0 else 0
					var events: Array[RaceEvent] = fresh.step(inputs)
					events_replayed += events.size()
					# The bytes of the two states are compared: equal bytes have equal hashes, and
					# neither side has to be hashed (task 03-slipstream).
					if fresh.snapshot() != states_after[tick]:
						wrong_states += 1
					if events_text(events) != str(event_texts[tick]):
						wrong_events += 1
					replayed += 1
				check_eq(wrong_states, 0, "replayed ticks with other bytes, pass %d, %s"
						% [pass_index, note])
				check_eq(wrong_events, 0, "replayed ticks with other events, pass %d, %s"
						% [pass_index, note])
				check(replayed == replay_ticks or fresh.get_tick() == end_tick + 1,
						"ticks replayed: %d, %s" % [replayed, note])
				# The same race takes the same snapshot again: a second correction.
				check_eq(fresh.restore(bytes), OK, "the snapshot is taken again, %s" % note)
		check(presses >= 4, "presses inside the replayed windows: %d, at %d ticks per second"
				% [presses, rate])
		check(events_replayed >= 12, "events inside the replayed windows: %d" % events_replayed)


func test_other_inputs_or_another_course_give_another_state() -> void:
	# The pinned hashes would be worthless if a race ignored its inputs or its course.
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var scripted: int = short_race_hash(rate, true, false)
		var idle: int = short_race_hash(rate, false, false)
		check_ne(idle, scripted, "the race without the presses of the scripts, %s" % note)
		check_ne(short_race_hash(rate, false, true), idle,
				"the race without input on a course without hazards, %s" % note)


## The one run of a rate against its pins. The second run in one process is the long test
## `test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates`.
func check_run(rate: int) -> void:
	var note: String = "at %d ticks per second" % rate
	var first: Dictionary = run_of(rate)
	var first_samples: PackedInt64Array = first["samples"]
	check(first_samples.size() >= 2, "samples of a run: %d, %s" % [first_samples.size(), note])
	# The windows of the replay test were planned for the pinned end tick.
	check_eq(first["end_tick"], END_TICKS.get(rate, -1), "pinned end tick of the race, %s" % note)
	# One sample after every 60th tick of the race, and one at its end.
	var ticks: int = int(first["end_tick"]) + 1
	var expected_samples: int = floori(float(ticks) / float(HASH_INTERVAL_TICKS))
	if ticks % HASH_INTERVAL_TICKS != 0:
		expected_samples += 1
	check_eq(first_samples.size(), expected_samples, "samples of %d ticks, %s" % [ticks, note])
	var pinned: Dictionary = PINNED.get(rate, {})
	check_eq(first["final"], pinned.get("final", "<no pin>"), "pinned final hash, %s" % note)
	check_eq(first["sample_hash"], pinned.get("samples", "<no pin>"),
			"pinned hash of the samples, %s" % note)
	# The race must have been what it pins: four clean finishes in one race.
	check_eq(first["finished"], SLOTS.size(), "racers that finished, %s" % note)
	check_eq(first["harm_events"], 0, "hits and falls of the race, %s" % note)
	check(int(first["presses"]) >= 80, "presses of the four scripts: %d, %s"
			% [first["presses"], note])


## The run of a rate, made once: it keeps the snapshots and the bytes of the states that the replay
## test needs, in windows planned for the pinned end tick (`END_TICKS`). At the first call the runs
## of both rates are made side by side (task 03-traversal-validation: the time of the default run):
## each race is set up on the calling thread and keeps its whole state in its own objects, and a
## race stepped beside another is the race that it is alone, tick for tick (its pins say so).
func run_of(rate: int) -> Dictionary:
	if _runs.is_empty():
		var prepared: Array[Dictionary] = []
		for each: int in Kit.RATES:
			prepared.append(prepare_race(each, END_TICKS.get(each, -1)))
		Kit.run_side_by_side(func(index: int) -> void:
				prepared[index]["result"] = step_race(prepared[index]), prepared.size())
		for index: int in Kit.RATES.size():
			_runs[Kit.RATES[index]] = prepared[index]["result"]
	if not _runs.has(rate):
		_runs[rate] = run_race(rate, END_TICKS.get(rate, -1))
	return _runs[rate]


## The ticks before which the run keeps a snapshot, for a race that ends in `end_tick`: before
## the first tick; in the countdown, so that the replay crosses the start; just before the first
## press of slot 0; in the middle of the race; just before the last press of slot 0; and so that
## the replay crosses the finish and the end.
func windows_of(race_setup: RaceSetup, start_tick: int, end_tick: int) -> PackedInt32Array:
	var half: int = race_setup.config.max_replay_ticks >> 1
	var lead: InputScriptPlayer = players_for(race_setup, start_tick)[0]
	var first_press: int = start_tick
	while lead.pressed_at(first_press) == 0 and first_press < end_tick:
		first_press += 1
	return PackedInt32Array([
		0, start_tick - half, first_press - 2, start_tick + ((end_tick - start_tick) >> 1),
		lead.last_tick() - 2, end_tick - half,
	])


func players_for(race_setup: RaceSetup, start_tick: int) -> Array[InputScriptPlayer]:
	var players: Array[InputScriptPlayer] = []
	for script_name: String in SCRIPTS:
		players.append(InputScriptPlayer.new(Kit.load_recording(script_name), race_setup.config,
				start_tick))
	return players


## One race of the four scripts from tick 0 to its end. Returns the hash after every 60th tick
## and at the end (`samples`), the last of them as text (`final`), the hash over all of them
## (`sample_hash`), the first racing tick and the last tick, the number of racers that finished,
## of hits and falls, and of presses; and, with `planned_end` of 0 or more, for every tick of
## `windows_of` for that end tick the snapshot before that tick, with the bytes of the state after
## each of the `max_replay_ticks` ticks from it on and the events of that tick.
func run_race(rate: int, planned_end: int) -> Dictionary:
	return step_race(prepare_race(rate, planned_end))


## The race of `run_race`, set up and not yet stepped: `setup`, `simulation`, `start_tick`,
## `windows` (the ticks before which it keeps a snapshot) and `players` (of the four scripts).
func prepare_race(rate: int, planned_end: int) -> Dictionary:
	var race_setup: RaceSetup = Kit.make_setup(rate, SLOTS)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var start_tick: int = simulation.get_start_tick()
	var windows: PackedInt32Array = PackedInt32Array()
	if planned_end >= 0:
		windows = windows_of(race_setup, start_tick, planned_end)
	return {"setup": race_setup, "simulation": simulation, "start_tick": start_tick,
			"windows": windows, "players": players_for(race_setup, start_tick)}


## Steps a race of `prepare_race` to its end and returns what `run_race` describes. It loads no
## file and calls no check, so it may run beside another.
func step_race(prepared: Dictionary) -> Dictionary:
	var race_setup: RaceSetup = prepared["setup"]
	var simulation: RaceSimulation = prepared["simulation"]
	var start_tick: int = prepared["start_tick"]
	var windows: PackedInt32Array = prepared["windows"]
	var players: Array[InputScriptPlayer] = prepared["players"]
	var replay_ticks: int = race_setup.config.max_replay_ticks
	var samples: PackedInt64Array = PackedInt64Array()
	var snapshots: Dictionary[int, PackedByteArray] = {}
	var states_after: Dictionary[int, PackedByteArray] = {}
	var event_texts: Dictionary[int, String] = {}
	var inputs: Array[InputFrame] = []
	var last_tick: int = start_tick + simulation.get_limit_ticks()
	var end_tick: int = -1
	var window_end: int = -1
	var harm_events: int = 0
	var presses: int = 0
	while end_tick < 0 and simulation.get_tick() < last_tick:
		var tick: int = simulation.get_tick()
		if windows.has(tick):
			snapshots[tick] = simulation.snapshot()
			window_end = tick + replay_ticks
		for player: InputScriptPlayer in players:
			player.write_frame(tick, inputs)
			presses += 1 if player.pressed_at(tick) != 0 else 0
		var events: Array[RaceEvent] = simulation.step(inputs)
		for event: RaceEvent in events:
			if event.type == RaceEvents.RACE_ENDED:
				end_tick = tick
			elif event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
				harm_events += 1
		if tick < window_end:
			states_after[tick] = simulation.snapshot()
			event_texts[tick] = events_text(events)
		if end_tick >= 0 or simulation.get_tick() % HASH_INTERVAL_TICKS == 0:
			samples.append(simulation.state_hash())
	var writer: CanonicalWriter = CanonicalWriter.new()
	for sample: int in samples:
		writer.write_s64(sample)
	var finished: int = 0
	for racer: RacerState in Kit.read_state(simulation).racers:
		finished += 1 if racer.finished else 0
	return {
		"samples": samples,
		"final": SimHash.to_hex(samples[samples.size() - 1]) if not samples.is_empty() else "",
		"sample_hash": SimHash.to_hex(SimHash.hash_bytes(writer.to_bytes())),
		"start_tick": start_tick,
		"end_tick": end_tick,
		"finished": finished,
		"harm_events": harm_events,
		"presses": presses,
		"windows": windows,
		"snapshots": snapshots,
		"states_after": states_after,
		"event_texts": event_texts,
	}


## The events of one tick as text: id, type, actor and place of each.
func events_text(events: Array[RaceEvent]) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for event: RaceEvent in events:
		parts.append("%d %s %d %d %s" % [event.event_id, event.type, event.actor_slot,
				event.place_after, event.magnitude])
	return "; ".join(parts)


## The state hash of a race of four after `SHORT_RACE_SECONDS` of race time: with the presses
## of the scripts or without any, on the greybox course or on a copy without hazards.
func short_race_hash(rate: int, with_scripts: bool, without_hazards: bool) -> int:
	var race_setup: RaceSetup = Kit.make_setup(rate, SLOTS)
	if without_hazards:
		race_setup.course.row_s = PackedFloat64Array()
		race_setup.course.row_cells = PackedStringArray()
		# Without the hazards their opportunities name proxies that do not exist.
		race_setup.course.opportunity_set = null
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var players: Array[InputScriptPlayer] = []
	if with_scripts:
		players = players_for(race_setup, simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var ticks: int = (simulation.get_start_tick()
			+ race_setup.config.seconds_to_ticks(SHORT_RACE_SECONDS))
	for index: int in ticks:
		for player: InputScriptPlayer in players:
			player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
	return simulation.state_hash()
