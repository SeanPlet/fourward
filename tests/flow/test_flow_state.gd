extends "res://tests/harness/suite.gd"
## The FLOW state in the canonical bytes, the snapshot of version 8 (version 7 for a race of one
## racer), restore and replay, the events of a tick and the skill log (docs/FLOW_SYSTEM.md
## sections 8 to 10 and 15; TD-047 to TD-050, TD-057 to TD-059): every FLOW field, the Powerstep
## included, is part of `RacerState`, of its bytes and of the state hash; a restore and a replay
## reproduce every hash and pay no key twice; snapshots of versions 1 to 6 are refused (the
## slipstream and its two versions: tests/flow/test_slipstream_snapshots.gd);
## the events of a tick follow the catalogue with increasing ids; the skill log is bounded and
## part of no hash.

const FlowKit := preload("res://tests/flow/flow_kit.gd")

## The FLOW fields of a racer, each changed by `_change_field`.
const FIELDS: PackedStringArray = [
	"meter", "combo_count", "grace_ticks_left", "ledger key", "ledger group", "group id",
	"group kind", "group multiplier", "group base", "group credit", "boost kind", "boost ticks",
	"cooldown", "modifier held", "chain count", "charge", "last qualified tick",
	"last qualified id", "turbo tier", "turbo ticks", "lockout", "skid",
]
## States that no tick of the economy reaches, each made by `_break_flow`.
const UNREACHABLE: PackedStringArray = [
	"a negative meter", "a combo without grace", "grace without a combo", "a key that is no key",
	"a key twice", "a group without a key", "a key of a missing group", "a group twice",
	"a multiplier below 1", "a negative credit", "a boost without ticks",
	"ticks without a boost", "a cooldown during a boost", "a charge above the chain",
	"a chain without charge", "a chain without its last tick", "a last id without a chain",
	"a mini-turbo without ticks", "a lockout during a mini-turbo", "a negative skid",
]
## The bytes of an empty FLOW state and of a Powerstep state (TD-047, TD-049).
const EMPTY_FLOW_BYTES: int = 114
const POWERSTEP_BYTES: int = 65
## FLOW of a racer that does not belong to the race that restores it.
const FOREIGN: PackedStringArray = [
	"a meter above 100", "a key of another racer", "a key of another race",
]


func get_timeout_msec() -> int:
	return 20000


func test_every_flow_field_round_trips_through_the_canonical_bytes() -> void:
	for variant: int in 2:
		var racer: RacerState = RacerState.new()
		racer.slot = 2
		_fill_flow(racer.flow, 2, variant)
		var bytes: PackedByteArray = _bytes_of(racer)
		var copy: RacerState = RacerState.new()
		check(copy.read_from(CanonicalReader.new(bytes)),
				"the bytes are read, variant %d" % variant)
		check_eq(_bytes_of(copy), bytes, "equal bytes after the round trip, variant %d" % variant)
		check(_same_flow(copy.flow, racer.flow), "every field is back, variant %d" % variant)
		var copied: RacerState = RacerState.new()
		copied.copy_from(racer)
		check_eq(_bytes_of(copied), bytes, "copy_from copies every field, variant %d" % variant)
	# Each FLOW field changes the bytes: none is left out of them.
	var base: RacerState = RacerState.new()
	_fill_flow(base.flow, 0, 0)
	var reference: PackedByteArray = _bytes_of(base)
	for field: String in FIELDS:
		var changed: RacerState = RacerState.new()
		changed.copy_from(base)
		_change_field(changed.flow, field)
		check_ne(_bytes_of(changed), reference, "%s is part of the bytes" % field)


func test_the_flow_bytes_refuse_states_that_the_economy_cannot_reach() -> void:
	for problem: String in UNREACHABLE:
		var flow: FlowComponent = FlowComponent.new()
		_fill_flow(flow, 0, 0)
		_break_flow(flow, problem)
		var writer: CanonicalWriter = CanonicalWriter.new()
		flow.write_to(writer)
		check(not FlowComponent.new().read_from(CanonicalReader.new(writer.to_bytes())),
				"%s is refused" % problem)
	var writer: CanonicalWriter = CanonicalWriter.new()
	var valid: FlowComponent = FlowComponent.new()
	_fill_flow(valid, 0, 0)
	valid.write_to(writer)
	var bytes: PackedByteArray = writer.to_bytes()
	check(FlowComponent.new().read_from(CanonicalReader.new(bytes)), "the valid state is read")
	check(not FlowComponent.new().read_from(CanonicalReader.new(bytes.slice(0, bytes.size() - 1))),
			"bytes that end early are refused")


func test_an_empty_flow_state_and_a_snapshot_have_their_documented_sizes() -> void:
	# docs/ARCHITECTURE.md sections 4.4 and 4.22, TD-047: meter, combo and grace 8 bytes each, the
	# two counts 4 each, the boost 17; a paid key adds 16 bytes and a reward group 33. A racer was
	# 221 bytes in Phase 01, a snapshot 282 for one racer and 969 for four; version 2 (TD-047) was
	# 270, 331 and 1165. TD-048 adds the skill attempts: 4 bytes empty, 26 per attempt (version 3:
	# 274, 335, 1181). TD-049 adds the Powerstep state, 65 bytes (a bool and eight s64), and the
	# Powerstep flag of an attempt (27 bytes per attempt; version 4: 339, 400, 1441). TD-050 adds
	# the launch of a racer, six s64 (48 bytes; version 5: 387, 448, 1633). TD-057 adds the mapped
	# progress, one f64 (version 6: 395, 456, 1665). TD-058 adds the grind of a racer, seven s64
	# (56 bytes; version 7: 451, 512, 1889). TD-059 adds the slipstream of each racer of a race
	# with more than one racer, five s64 and a u8 (41 bytes each, after the ranking; version 8:
	# 2053 for four); a racer stays 451 bytes and a race of one racer 512 under version 7.
	var draft_writer: CanonicalWriter = CanonicalWriter.new()
	DraftState.new().write_to(draft_writer)
	check_eq(draft_writer.to_bytes().size(), DraftState.BYTE_SIZE, "bytes of a draft state")
	check_eq(DraftState.BYTE_SIZE, 41, "a draft is five s64 and a u8")
	var launch_writer: CanonicalWriter = CanonicalWriter.new()
	LaunchState.new().write_to(launch_writer)
	check_eq(launch_writer.to_bytes().size(), LaunchState.BYTES, "bytes of a launch state")
	check_eq(LaunchState.BYTES, 48, "a launch is six s64")
	var grind_writer: CanonicalWriter = CanonicalWriter.new()
	GrindState.new().write_to(grind_writer)
	check_eq(grind_writer.to_bytes().size(), GrindState.BYTES, "bytes of a grind state")
	check_eq(GrindState.BYTES, 56, "a grind is seven s64")
	var writer: CanonicalWriter = CanonicalWriter.new()
	FlowComponent.new().write_to(writer)
	check_eq(writer.to_bytes().size(), EMPTY_FLOW_BYTES, "bytes of an empty FLOW state")
	var powerstep_writer: CanonicalWriter = CanonicalWriter.new()
	PowerstepState.new().write_to(powerstep_writer)
	check_eq(powerstep_writer.to_bytes().size(), POWERSTEP_BYTES, "bytes of a Powerstep state")
	check_eq(EMPTY_FLOW_BYTES, 49 + POWERSTEP_BYTES, "the FLOW state of TD-047 and the Powerstep")
	var skills_writer: CanonicalWriter = CanonicalWriter.new()
	SkillState.new().write_to(skills_writer)
	check_eq(skills_writer.to_bytes().size(), SkillState.EMPTY_BYTES, "bytes of no skill attempt")
	check_eq(SkillState.EMPTY_BYTES, 4, "an empty skill state is its count")
	var attempted: SkillState = SkillState.new()
	attempted.add(191, 40, 44, SkillState.VERDICT_IN_WINDOW, true)
	var attempted_writer: CanonicalWriter = CanonicalWriter.new()
	attempted.write_to(attempted_writer)
	check_eq(attempted_writer.to_bytes().size(), 4 + SkillState.ENTRY_BYTES, "one attempt")
	check_eq(SkillState.ENTRY_BYTES, 27, "an attempt is three s64 and three u8")
	# 229: the slot, the motion and the progress fields, the mapped progress of TD-057 included.
	check_eq(_bytes_of(RacerState.new()).size(),
			229 + EMPTY_FLOW_BYTES + 4 + LaunchState.BYTES + GrindState.BYTES,
			"bytes of a racer without FLOW")
	check_eq(_bytes_of(RacerState.new()).size(), 451, "451 bytes")
	var filled: FlowComponent = FlowComponent.new()
	_fill_flow(filled, 0, 1)
	var filled_writer: CanonicalWriter = CanonicalWriter.new()
	filled.write_to(filled_writer)
	check_eq(filled_writer.to_bytes().size(), EMPTY_FLOW_BYTES + 3 * 16 + 2 * 33,
			"three keys and two groups")
	for rate: int in FlowKit.RATES:
		var one: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		var four: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0, 1, 2, 3]))
		check_eq(one.snapshot().size(), 512, "a snapshot of one racer at %d" % rate)
		check_eq(four.snapshot().size(), 1889 + 4 * DraftState.BYTE_SIZE,
				"a snapshot of four racers at %d" % rate)
		check_eq(four.snapshot().size(), 2053, "2053 bytes at %d" % rate)


func test_a_snapshot_of_version_8_round_trips_with_every_flow_field() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0, 3]))
		var state: RaceState = FlowKit.Kit.read_state(simulation)
		_fill_flow(state.racers[0].flow, 0, 0)
		# The open course has no opportunity that a chain could name (tests/flow/
		# test_powerstep_rules.gd restores a chain on a course with opportunities).
		_without_chain(state.racers[0].flow)
		_fill_flow(state.racers[1].flow, 3, 1)
		check_eq(FlowKit.Kit.write_state(simulation, state), OK, "the state is accepted, %s" % note)
		var bytes: PackedByteArray = simulation.snapshot()
		# Two racers: the layout with the slipstream of each, version 8 (TD-059).
		check_eq(CanonicalReader.new(bytes).read_s32(), 8, "the snapshot has version 8, %s" % note)
		check_eq(RaceSimulation.SNAPSHOT_VERSION, 8, "the version of the layout")
		var fresh: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0, 3]))
		check_eq(fresh.restore(bytes), OK, "a race of the same set-up takes it, %s" % note)
		check_eq(fresh.snapshot(), bytes, "equal bytes, %s" % note)
		check_eq(fresh.state_hash(), simulation.state_hash(), "equal hashes, %s" % note)
		var back: RaceState = FlowKit.Kit.read_state(fresh)
		check(_same_flow(back.racers[0].flow, state.racers[0].flow)
				and _same_flow(back.racers[1].flow, state.racers[1].flow),
				"every FLOW field is restored, %s" % note)
		state.racers[1].flow.meter += 1
		check_eq(FlowKit.Kit.write_state(fresh, state), OK, "a changed meter, %s" % note)
		check_ne(fresh.state_hash(), simulation.state_hash(), "changes the hash, %s" % note)


func test_a_restore_and_a_replay_of_30_ticks_reproduce_every_hash_and_pay_no_key_twice() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0, 1]))
		FlowKit.set_flow(simulation, 0, 70, 2)
		var snapshots: Array[PackedByteArray] = []
		var hashes: PackedInt64Array = PackedInt64Array()
		var first: int = simulation.get_tick()
		for index: int in 30:
			snapshots.append(simulation.snapshot())
			_play_tick(simulation, index, false)
			hashes.append(simulation.state_hash())
		var paid: PackedInt64Array = FlowKit.racer(simulation, 1).flow.ledger_keys
		check_eq(paid.size(), 6, "six keys of slot 1 were paid, %s" % note)
		# The whole window again, then its second half with every grant of the first half sent
		# again: those keys are in the restored ledger and pay nothing.
		for from: int in [0, 15]:
			check_eq(simulation.restore(snapshots[from]), OK, "restore to %d, %s" % [from, note])
			var differences: int = 0
			for index: int in range(from, 30):
				_play_tick(simulation, index, from > 0 and index == from)
				differences += 1 if simulation.state_hash() != hashes[index] else 0
			check_eq(differences, 0, "ticks whose hash differs after a restore to %d, %s"
					% [from, note])
			check_eq(simulation.get_tick(), first + 30, "the window is replayed, %s" % note)
		var ledger: PackedInt64Array = FlowKit.racer(simulation, 1).flow.ledger_keys
		check_eq(ledger, paid, "the same ledger, no key twice, %s" % note)
		var duplicates: Array[SkillLogEntry] = FlowKit.records(simulation,
				SkillLog.OUTCOME_REFUSED, SkillLog.REASON_DUPLICATE)
		check_eq(duplicates.size(), 3, "the grants sent again are refused, %s" % note)


func test_snapshots_of_versions_1_to_6_are_refused() -> void:
	# TD-047 to TD-050, TD-057 and TD-058: a snapshot is never kept beyond the build that made it,
	# so no conversion exists; the layout of version 1 (Phase 01, without FLOW), of version 2 (FLOW
	# without the skill attempts), of version 3 (without the Powerstep), of version 4 (without the
	# launch), of version 5 (without the mapped progress) and of version 6 (without the grind) are
	# refused under any label and change nothing.
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		FlowKit.set_flow(simulation, 0, 55, 3)
		var hash_before: int = simulation.state_hash()
		var state: RaceState = FlowKit.Kit.read_state(simulation)
		# The layout of version 6 written here is the one of the build before TD-058: with the
		# grind left off the current layout it has the 456 bytes that version 6 had.
		check_eq(_old_layout_bytes(state, 6, 6).size(), simulation.snapshot().size()
				- GrindState.BYTES, "the layout of version 6 is 56 bytes shorter, %s" % note)
		for layout: int in [1, 2, 3, 4, 5, 6]:
			for label: int in [1, 2, 3, 4, 5, 6, 7, 8]:
				check_eq(simulation.restore(_old_layout_bytes(state, layout, label)),
						ERR_INVALID_DATA, "the layout of version %d labelled %d is refused, %s"
						% [layout, label, note])
		# A race of one racer writes and takes version 7 (TD-059): every other label is refused,
		# the 8 of a race with rivals included.
		for label: int in [1, 2, 3, 4, 5, 6, 8]:
			var relabelled: PackedByteArray = simulation.snapshot()
			relabelled.encode_s32(0, label)
			check_eq(CanonicalReader.new(relabelled).read_s32(), label, "the label is %d" % label)
			check_eq(simulation.restore(relabelled), ERR_INVALID_DATA,
					"the layout of version 7 labelled as version %d, %s" % [label, note])
		check_eq(simulation.state_hash(), hash_before, "the state is unchanged, %s" % note)


func test_restore_refuses_flow_that_does_not_belong_to_the_race() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0, 1]))
		var hash_before: int = simulation.state_hash()
		for problem: String in FOREIGN:
			var state: RaceState = FlowKit.Kit.read_state(simulation)
			var flow: FlowComponent = state.racers[0].flow
			_fill_flow(flow, 0, 0)
			_without_chain(flow)
			match problem:
				"a meter above 100":
					flow.meter = 101
				"a key of another racer":
					flow.ledger_keys[0] = FlowKit.key(1, 1)
				"a key of another race":
					flow.ledger_keys[0] = SkillActionId.create(FlowKit.Kit.RACE_ID + 1, 0, 1,
							1).key()
			check_eq(FlowKit.Kit.write_state(simulation, state), ERR_INVALID_DATA,
					"%s is refused, %s" % [problem, note])
		check_eq(simulation.state_hash(), hash_before, "the state is unchanged, %s" % note)


func test_the_events_of_a_tick_follow_the_catalogue_with_increasing_ids() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0, 1]))
		var state: RaceState = FlowKit.Kit.read_state(simulation)
		# Slot 0: a full meter and a combo of 3; it presses BOOST (Overdrive) and gets a grant.
		state.racers[0].flow.meter = 100
		state.racers[0].flow.combo_count = 3
		state.racers[0].flow.grace_ticks_left = 100
		# Slot 1: its combo expires and its boost ends in this tick.
		state.racers[1].flow.meter = 10
		state.racers[1].flow.combo_count = 2
		state.racers[1].flow.grace_ticks_left = 1
		state.racers[1].flow.boost.kind = BoostState.Kind.BOOST
		state.racers[1].flow.boost.ticks_left = 1
		check_eq(FlowKit.Kit.write_state(simulation, state), OK, "the state is accepted")
		simulation.submit_skill_event(0, FlowKit.hazard(0, 1, 15))
		var events: Array[RaceEvent] = FlowKit.step_pressed(simulation, 0, InputFrame.BOOST)
		check_eq(FlowKit.types(events), PackedStringArray(["flow_granted", "combo_changed",
				"combo_changed", "combo_expired", "boost_ended", "overdrive_started"]),
				"the order of the catalogue, %s" % note)
		var expected: Array[Array] = [[0, 15.0, &"paid"], [0, 0.0, &"overdrive"],
				[0, 1.0, &"step"], [1, 2.0, &"expired"], [1, 0.0, &"expired"],
				[0, 100.0, &"overdrive"]]
		for index: int in mini(events.size(), expected.size()):
			var event: RaceEvent = events[index]
			check(event.actor_slot == expected[index][0]
					and event.magnitude == expected[index][1]
					and event.context_tags == [expected[index][2]],
					"event %d is %s, %s" % [index, expected[index], note])
			if index > 0:
				check_eq(event.event_id, events[index - 1].event_id + 1, "increasing ids")
		var after: RaceState = FlowKit.Kit.read_state(simulation)
		check(after.racers[0].flow.meter == 15 and after.racers[0].flow.combo_count == 1,
				"Overdrive spent 100 before the grant, which starts a new combo, %s" % note)


func test_the_skill_log_holds_a_record_for_every_grant_and_refusal_and_is_bounded() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		var events: Array[SkillEvent] = [FlowKit.hazard(0, 1, 10), FlowKit.hazard(0, 1, 10),
				FlowKit.hazard(1, 2, 10), FlowKit.hazard(0, 3, -4), FlowKit.passive(0, 4, 2), null]
		for event: SkillEvent in events:
			simulation.submit_skill_event(0, event)
		FlowKit.step_pressed(simulation, 0, InputFrame.BOOST)
		var outcomes: PackedStringArray = PackedStringArray()
		for entry: SkillLogEntry in simulation.get_skill_log():
			outcomes.append("%s/%s" % [entry.outcome, entry.reason])
			check(entry.reason != &"" and entry.tick == simulation.get_tick() - 1,
					"every record has a reason and its tick, %s" % note)
		check_eq(outcomes, PackedStringArray(["refused/not_enough_flow", "granted/paid",
				"refused/duplicate", "refused/wrong_racer", "refused/invalid", "granted/paid",
				"refused/invalid"]), "one record per press and per grant, in order, %s" % note)
	# A log of four records keeps the newest four, and the log is part of no hash.
	var small: FlowConfig = FlowKit.config()
	small.skill_log_capacity = 4
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var logged: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]), small)
		var quiet: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]), small)
		for index: int in 6:
			FlowKit.step_pressed(logged, 0, InputFrame.BOOST)
			FlowKit.Kit.step_idle(quiet, 1)
		var kept: Array[SkillLogEntry] = logged.get_skill_log()
		check_eq(kept.size(), 4, "four records kept, %s" % note)
		check_eq(logged.get_skill_log_dropped(), 2, "two dropped, %s" % note)
		if kept.size() == 4:
			check_eq(kept[0].tick, logged.get_tick() - 4, "the oldest kept is the third, %s" % note)
		check_eq(quiet.get_skill_log().size(), 0, "no record without a press, %s" % note)
		check_eq(logged.state_hash(), quiet.state_hash(), "the log is part of no hash, %s" % note)
		check_eq(logged.snapshot(), quiet.snapshot(), "nor of the snapshot, %s" % note)
		# A restore discards the records of the ticks that it undoes.
		var back: PackedByteArray = quiet.snapshot()
		var tick: int = logged.get_tick()
		FlowKit.step_pressed(logged, 0, InputFrame.BOOST)
		check_eq(logged.restore(back), OK, "restore, %s" % note)
		for entry: SkillLogEntry in logged.get_skill_log():
			check(entry.tick < tick, "no record of an undone tick, %s" % note)


## Fills a FLOW state with every field set. Variant 0: a hazard group of two keys, a passive key
## and an Overdrive; variant 1: a launch group, a hazard group and a cooldown.
func _fill_flow(flow: FlowComponent, slot: int, variant: int) -> void:
	flow.meter = 57 if variant == 0 else 12
	flow.combo_count = 7 if variant == 0 else 1
	flow.grace_ticks_left = 123 if variant == 0 else 9
	flow.ledger_keys = PackedInt64Array([FlowKit.key(slot, 10), FlowKit.key(slot, 11),
			FlowKit.key(slot, 12)])
	flow.groups.clear()
	if variant == 0:
		flow.ledger_groups = PackedInt64Array([4, 4, FlowComponent.NO_GROUP])
		var group: RewardGroup = RewardGroup.create(4, RewardGroup.Kind.HAZARD, 3)
		group.base_flow = 15
		group.credited_flow = 40
		flow.groups.append(group)
		flow.boost.kind = BoostState.Kind.OVERDRIVE
		flow.boost.ticks_left = 33
		flow.boost.cooldown_ticks_left = 0
	else:
		flow.ledger_groups = PackedInt64Array([6, 6, 2])
		var launch: RewardGroup = RewardGroup.create(6, RewardGroup.Kind.LAUNCH, 1)
		launch.base_flow = 25
		launch.credited_flow = 25
		var hazard: RewardGroup = RewardGroup.create(2, RewardGroup.Kind.HAZARD, 1)
		hazard.base_flow = 10
		hazard.credited_flow = 0
		flow.groups.append(launch)
		flow.groups.append(hazard)
		flow.boost.kind = BoostState.Kind.NONE
		flow.boost.ticks_left = 0
		flow.boost.cooldown_ticks_left = 12
	var powerstep: PowerstepState = flow.powerstep
	powerstep.modifier_held = variant == 0
	powerstep.chain_count = 4 if variant == 0 else 0
	powerstep.charge = 3 if variant == 0 else 0
	powerstep.last_qualified_tick = 9 if variant == 0 else PowerstepState.NONE
	powerstep.last_qualified_id = 11 if variant == 0 else PowerstepState.NONE
	powerstep.turbo_tier = 0 if variant == 0 else 2
	powerstep.turbo_ticks_left = 0 if variant == 0 else 30
	powerstep.lockout_ticks_left = 7 if variant == 0 else 0
	powerstep.skid_ticks_left = 5 if variant == 0 else 0


## Changes one field of a state of `_fill_flow` variant 0 to another reachable value.
func _change_field(flow: FlowComponent, field: String) -> void:
	match field:
		"meter":
			flow.meter += 1
		"combo_count":
			flow.combo_count += 1
		"grace_ticks_left":
			flow.grace_ticks_left += 1
		"ledger key":
			flow.ledger_keys[2] = FlowKit.key(0, 77)
		"ledger group":
			flow.ledger_groups[1] = FlowComponent.NO_GROUP
		"group id":
			flow.groups[0].group_id = 5
			flow.ledger_groups = PackedInt64Array([5, 5, FlowComponent.NO_GROUP])
		"group kind":
			flow.groups[0].kind = RewardGroup.Kind.LAUNCH
		"group multiplier":
			flow.groups[0].multiplier += 1
		"group base":
			flow.groups[0].base_flow += 1
		"group credit":
			flow.groups[0].credited_flow += 1
		"boost kind":
			flow.boost.kind = BoostState.Kind.BOOST
		"boost ticks":
			flow.boost.ticks_left += 1
		"cooldown":
			flow.boost.cooldown_ticks_left += 1
		"modifier held":
			flow.powerstep.modifier_held = false
		"chain count":
			flow.powerstep.chain_count += 1
		"charge":
			flow.powerstep.charge -= 1
		"last qualified tick":
			flow.powerstep.last_qualified_tick += 1
		"last qualified id":
			flow.powerstep.last_qualified_id += 1
		"turbo tier":
			flow.powerstep.turbo_tier = 1
			flow.powerstep.turbo_ticks_left = 3
			flow.powerstep.lockout_ticks_left = 0
		"turbo ticks":
			flow.powerstep.turbo_ticks_left += 1
		"lockout":
			flow.powerstep.lockout_ticks_left += 1
		"skid":
			flow.powerstep.skid_ticks_left += 1


## Puts one unreachable value into a state of `_fill_flow` variant 0.
func _break_flow(flow: FlowComponent, problem: String) -> void:
	match problem:
		"a negative meter":
			flow.meter = -1
		"a combo without grace":
			flow.grace_ticks_left = 0
		"grace without a combo":
			flow.combo_count = 0
		"a key that is no key":
			flow.ledger_keys[0] = -5
		"a key twice":
			flow.ledger_keys[1] = flow.ledger_keys[0]
		"a group without a key":
			flow.groups.append(RewardGroup.create(9, RewardGroup.Kind.HAZARD, 1))
		"a key of a missing group":
			flow.groups.clear()
		"a group twice":
			flow.groups.append(RewardGroup.create(4, RewardGroup.Kind.HAZARD, 1))
		"a multiplier below 1":
			flow.groups[0].multiplier = 0
		"a negative credit":
			flow.groups[0].credited_flow = -1
		"a boost without ticks":
			flow.boost.ticks_left = 0
		"ticks without a boost":
			flow.boost.kind = BoostState.Kind.NONE
		"a cooldown during a boost":
			flow.boost.cooldown_ticks_left = 3
		"a charge above the chain":
			flow.powerstep.charge = flow.powerstep.chain_count + 1
		"a chain without charge":
			flow.powerstep.charge = 0
		"a chain without its last tick":
			flow.powerstep.last_qualified_tick = PowerstepState.NONE
		"a last id without a chain":
			flow.powerstep.chain_count = 0
			flow.powerstep.charge = 0
			flow.powerstep.last_qualified_tick = PowerstepState.NONE
		"a mini-turbo without ticks":
			flow.powerstep.turbo_tier = 2
			flow.powerstep.lockout_ticks_left = 0
		"a lockout during a mini-turbo":
			flow.powerstep.turbo_tier = 2
			flow.powerstep.turbo_ticks_left = 5
		"a negative skid":
			flow.powerstep.skid_ticks_left = -1


func _same_flow(first: FlowComponent, second: FlowComponent) -> bool:
	var first_writer: CanonicalWriter = CanonicalWriter.new()
	first.powerstep.write_to(first_writer)
	var second_writer: CanonicalWriter = CanonicalWriter.new()
	second.powerstep.write_to(second_writer)
	if first_writer.to_bytes() != second_writer.to_bytes():
		return false
	if (first.meter != second.meter or first.combo_count != second.combo_count
			or first.grace_ticks_left != second.grace_ticks_left
			or first.ledger_keys != second.ledger_keys
			or first.ledger_groups != second.ledger_groups
			or first.groups.size() != second.groups.size()
			or first.boost.kind != second.boost.kind
			or first.boost.ticks_left != second.boost.ticks_left
			or first.boost.cooldown_ticks_left != second.boost.cooldown_ticks_left):
		return false
	for index: int in first.groups.size():
		var one: RewardGroup = first.groups[index]
		var two: RewardGroup = second.groups[index]
		if (one.group_id != two.group_id or one.kind != two.kind
				or one.multiplier != two.multiplier or one.base_flow != two.base_flow
				or one.credited_flow != two.credited_flow):
			return false
	return true


## Takes the chain out of a state of `_fill_flow` variant 0, which keeps its mini-turbo lockout.
func _without_chain(flow: FlowComponent) -> void:
	flow.powerstep.chain_count = 0
	flow.powerstep.charge = 0
	flow.powerstep.last_qualified_tick = PowerstepState.NONE
	flow.powerstep.last_qualified_id = PowerstepState.NONE


## The FLOW state in the layout of versions 2 and 3: without the Powerstep state.
func _write_flow_without_powerstep(writer: CanonicalWriter, flow: FlowComponent) -> void:
	writer.write_s64(flow.meter)
	writer.write_s64(flow.combo_count)
	writer.write_s64(flow.grace_ticks_left)
	writer.write_s32(flow.ledger_keys.size())
	for index: int in flow.ledger_keys.size():
		writer.write_s64(flow.ledger_keys[index])
		writer.write_s64(flow.ledger_groups[index])
	writer.write_s32(flow.groups.size())
	for group: RewardGroup in flow.groups:
		group.write_to(writer)
	flow.boost.write_to(writer)


func _bytes_of(racer: RacerState) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	racer.write_to(writer)
	return writer.to_bytes()


## One tick of the replay window: BOOST presses of slot 0 at ticks 3 and 20 (a boost, then a
## refusal while it runs), grants for slot 1 at ticks 2, 5, 9, 16, 22 and 27 (two of them in one
## group), and, if `resend`, every grant of slot 1 of ticks before 15 again.
func _play_tick(simulation: RaceSimulation, index: int, resend: bool) -> void:
	var grants: Dictionary[int, SkillEvent] = {
		2: FlowKit.hazard(1, 2, 10, 1), 5: FlowKit.hazard(1, 5, 15, 1),
		9: FlowKit.launch(1, 9, 10, 2), 16: FlowKit.hazard(1, 16, 15),
		22: FlowKit.passive(1, 22, 2), 27: FlowKit.hazard(1, 27, 10),
	}
	if resend:
		for earlier: int in grants:
			if earlier < 15:
				simulation.submit_skill_event(1, grants[earlier])
	if grants.has(index):
		simulation.submit_skill_event(1, grants[index])
	var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(),
			InputFrame.BOOST if index == 3 or index == 20 else 0), null]
	simulation.step(inputs)


## The bytes of a snapshot in an old layout with the version field `label`: version 1 (Phase 01),
## the racers without their FLOW state; version 2 (TD-047), with FLOW without the Powerstep and
## without the skill attempts; version 3 (TD-048), with FLOW without the Powerstep and the skill
## attempts of 26 bytes; versions 4 to 6 as the comment in the loop says.
func _old_layout_bytes(state: RaceState, layout: int, label: int) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(label)
	writer.write_s64(state.match_id)
	writer.write_s64(state.race_id)
	writer.write_s64(state.tick)
	writer.write_u8(state.phase)
	writer.write_s64(state.start_tick)
	writer.write_s64(state.next_event_id)
	writer.write_s32(state.racers.size())
	for racer: RacerState in state.racers:
		writer.write_s64(racer.slot)
		racer.motion.write_to(writer)
		writer.write_s64(racer.stage_index)
		writer.write_f64(racer.stage_progress)
		if layout >= 6:
			writer.write_f64(racer.mapped_progress)
		writer.write_s64(racer.stage_entry_tick)
		writer.write_s64(racer.checkpoints_passed)
		writer.write_bool(racer.finished)
		writer.write_s64(racer.finish_tick)
		writer.write_f64(racer.finish_fraction)
		writer.write_bool(racer.did_not_finish)
		if layout >= 4:
			# Version 4: the FLOW state and the attempts as now, without the launch (TD-050).
			# Version 5: with the launch, without the mapped progress after `stage_progress`
			# (TD-057). Version 6: with the mapped progress, without the grind after the launch
			# (TD-058).
			racer.flow.write_to(writer)
			racer.skills.write_to(writer)
			if layout >= 5:
				racer.launch.write_to(writer)
			continue
		if layout >= 2:
			_write_flow_without_powerstep(writer, racer.flow)
		if layout >= 3:
			var skills: SkillState = racer.skills
			writer.write_s32(skills.size())
			for index: int in skills.size():
				writer.write_s64(skills.opportunity_ids[index])
				writer.write_s64(skills.start_ticks[index])
				writer.write_s64(skills.last_safe_ticks[index])
				writer.write_u8(skills.verdicts[index])
				writer.write_u8(skills.resolved[index])
	writer.write_s32(state.ranking.size())
	for slot: int in state.ranking:
		writer.write_s64(slot)
	return writer.to_bytes()
