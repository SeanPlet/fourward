extends "res://tests/harness/suite.gd"
## Canonical bytes and hash of `MotionState` (docs/ARCHITECTURE.md sections 4.11 and 4.12;
## docs/TECHNICAL_PLAN.md TD-004 item 5): equal states give equal bytes, a change of any field
## changes the hash, a round trip restores every field, and a restored state goes on exactly as
## the original. `CHANGED` must hold every field: a field added to the state fails this suite
## until it is written, read, copied, reset and listed here.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const ScriptFields := preload("res://tests/core/script_fields.gd")

const SEED: int = 20261223
## One value per field that differs from the value after `reset_to_lane(2, 0.0)`.
const CHANGED: Dictionary[String, Variant] = {
	"route_id": 3,
	"s": 417.25,
	"lateral": -2.2,
	"height": 0.75,
	"forward_speed": 13.5,
	"vertical_speed": -4.0,
	"mode": MotionState.Mode.SLIDING,
	"low_profile": true,
	"lane_from": 1,
	"lane_to": 3,
	"lane_change_ticks_done": 4,
	"queued_shift_count": 1,
	"queued_shift_bits": 1,
	"jump_buffer_ticks_left": 5,
	"slide_buffer_ticks_left": 6,
	"coyote_ticks_left": 2,
	"slide_ticks_left": 17,
	"recovery": MotionState.Recovery.MAJOR,
	"recovery_ticks_left": 41,
	"protection_ticks_left": 23,
	"spent_proxy_id": 7,
	"ground_lost_proxy_id": 12,
	"ground_lost_s": 398.5,
}
## Where the two bytes that are not a number or a flag stand in the canonical bytes.
const MODE_OFFSET: int = 48
const RECOVERY_OFFSET: int = 122


func test_the_table_of_this_suite_holds_every_field() -> void:
	var fields: PackedStringArray = ScriptFields.names_of(MotionState.new())
	var listed: PackedStringArray = PackedStringArray(CHANGED.keys())
	check_eq(listed, fields, "fields of the table, in the order of the declaration")
	var base: MotionState = base_state()
	for field: String in fields:
		check(CHANGED.has(field) and CHANGED[field] != base.get(field),
				"the table changes %s" % field)


func test_the_bytes_have_the_documented_size_and_layout() -> void:
	check_eq(MotionState.new().to_bytes().size(), MotionState.BYTE_SIZE, "size of a new state")
	check_eq(MotionState.BYTE_SIZE, 163, "BYTE_SIZE")
	var state: MotionState = MotionState.new()
	state.route_id = 1
	state.s = 1.0
	state.lateral = -2.5
	state.height = 0.5
	state.forward_speed = 12.0
	state.vertical_speed = -1.0
	state.mode = MotionState.Mode.AIRBORNE
	state.low_profile = true
	state.lane_from = 2
	state.lane_to = 3
	state.lane_change_ticks_done = 4
	state.queued_shift_count = 5
	state.queued_shift_bits = 6
	state.jump_buffer_ticks_left = 7
	state.slide_buffer_ticks_left = 8
	state.coyote_ticks_left = 9
	state.slide_ticks_left = -1
	state.recovery = MotionState.Recovery.FALL
	state.recovery_ticks_left = 10
	state.protection_ticks_left = 11
	state.spent_proxy_id = 12
	state.ground_lost_proxy_id = MotionState.NO_PROXY
	state.ground_lost_s = 2.0
	var expected: String = ("0100000000000000" + "000000000000f03f" + "00000000000004c0"
			+ "000000000000e03f" + "0000000000002840" + "000000000000f0bf" + "01" + "01"
			+ "0200000000000000" + "0300000000000000" + "0400000000000000" + "0500000000000000"
			+ "0600000000000000" + "0700000000000000" + "0800000000000000" + "0900000000000000"
			+ "ffffffffffffffff" + "03" + "0a00000000000000" + "0b00000000000000"
			+ "0c00000000000000" + "ffffffffffffffff" + "0000000000000040")
	check_eq(state.to_bytes().hex_encode(), expected, "bytes of a state")
	# The fields of task 01-sim-core-movement keep their places: the new ones are appended.
	check_eq(expected.length(), 2 * MotionState.BYTE_SIZE, "bytes of the expected layout")
	check_eq(state.to_bytes()[MODE_OFFSET], MotionState.Mode.AIRBORNE, "the mode at its offset")
	check_eq(state.to_bytes()[RECOVERY_OFFSET], MotionState.Recovery.FALL,
			"the recovery at its offset")


func test_the_mode_values_are_pinned() -> void:
	# The canonical bytes hold these numbers: a later task appends, it never renumbers.
	check_eq(MotionState.Mode.GROUNDED, 0, "GROUNDED")
	check_eq(MotionState.Mode.AIRBORNE, 1, "AIRBORNE")
	check_eq(MotionState.Mode.SLIDING, 2, "SLIDING")
	check_eq(MotionState.Mode.RECOVERING, 3, "RECOVERING")
	check_eq(MotionState.Mode.GRINDING, 4, "GRINDING (TD-058)")
	check_eq(MotionState.MODE_COUNT, MotionState.Mode.size(), "MODE_COUNT")


func test_the_recovery_values_are_pinned() -> void:
	check_eq(MotionState.Recovery.NONE, 0, "NONE")
	check_eq(MotionState.Recovery.MINOR, 1, "MINOR")
	check_eq(MotionState.Recovery.MAJOR, 2, "MAJOR")
	check_eq(MotionState.Recovery.FALL, 3, "FALL")
	check_eq(MotionState.RECOVERY_COUNT, MotionState.Recovery.size(), "RECOVERY_COUNT")
	check_eq(MotionState.NO_PROXY, -1, "NO_PROXY")
	var state: MotionState = MotionState.new()
	check_eq(state.spent_proxy_id, MotionState.NO_PROXY, "spent proxy of a new state")
	check_eq(state.ground_lost_proxy_id, MotionState.NO_PROXY, "gap proxy of a new state")


func test_is_protected_in_a_recovery_and_in_the_protection_after_it() -> void:
	var state: MotionState = MotionState.new()
	check(not state.is_protected(), "a new state")
	state.recovery_ticks_left = 1
	check(state.is_protected(), "in a recovery")
	state.recovery_ticks_left = 0
	state.protection_ticks_left = 1
	check(state.is_protected(), "in the protection after it")
	state.protection_ticks_left = 0
	check(not state.is_protected(), "after both")


func test_equal_states_give_equal_bytes_and_equal_hashes() -> void:
	var first: MotionState = changed_state()
	var second: MotionState = changed_state()
	check_eq(first.to_bytes(), second.to_bytes(), "bytes of two equal states")
	check_eq(first.state_hash(), second.state_hash(), "hashes of two equal states")
	check_eq(first.to_bytes(), first.to_bytes(), "bytes of one state, asked twice")
	var copy: MotionState = MotionState.new()
	copy.copy_from(first)
	check_eq(ScriptFields.different_fields(first, copy), PackedStringArray(),
			"fields that copy_from left different")
	check_eq(copy.to_bytes(), first.to_bytes(), "bytes of a copy")
	check_eq(copy.state_hash(), first.state_hash(), "hash of a copy")


func test_a_change_of_any_field_changes_bytes_and_hash() -> void:
	var base: MotionState = base_state()
	var seen: Dictionary[int, String] = {base.state_hash(): "<base>"}
	for field: String in CHANGED:
		var state: MotionState = base_state()
		state.set(field, CHANGED[field])
		check_ne(state.to_bytes(), base.to_bytes(), "bytes after a change of %s" % field)
		var hash_value: int = state.state_hash()
		check(not seen.has(hash_value), "a change of %s alone gives a hash of its own (same as %s)"
				% [field, seen.get(hash_value, "")])
		seen[hash_value] = field
	check_eq(seen.size(), CHANGED.size() + 1, "different hashes")


func test_the_smallest_change_of_a_position_changes_the_hash() -> void:
	var base: MotionState = changed_state()
	for field: String in ["s", "lateral", "height", "forward_speed", "vertical_speed"]:
		var state: MotionState = changed_state()
		var value: float = state.get(field)
		# One step of the float away: the next number that a float can hold.
		state.set(field, value * (1.0 + 2.220446049250313e-16))
		check_ne(float(state.get(field)), value, "%s moved by one float step" % field)
		check_ne(state.state_hash(), base.state_hash(), "hash after that step of %s" % field)


func test_the_hash_is_the_project_hash_of_the_bytes_and_never_negative() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED
	var negative: int = 0
	for index: int in 200:
		var state: MotionState = MotionState.new()
		state.s = generator.randf_range(0.0, 2000.0)
		state.lateral = generator.randf_range(-4.4, 4.4)
		state.lane_from = generator.randi_range(0, 4)
		var hash_value: int = state.state_hash()
		negative += 1 if hash_value < 0 else 0
		if hash_value != SimHash.hash_bytes(state.to_bytes()):
			fail("state %d: the hash is not the hash of the bytes" % index)
	check_eq(negative, 0, "negative hashes")


func test_a_round_trip_restores_every_field() -> void:
	var state: MotionState = changed_state()
	var restored: MotionState = MotionState.new()
	var reader: CanonicalReader = CanonicalReader.new(state.to_bytes())
	check(restored.read_from(reader), "the bytes are read")
	check(reader.is_at_end(), "to their end")
	check_eq(ScriptFields.different_fields(state, restored), PackedStringArray(),
			"fields that differ after the round trip")
	check_eq(restored.to_bytes(), state.to_bytes(), "bytes of the restored state")
	check_eq(restored.state_hash(), state.state_hash(), "hash of the restored state")
	# The reverse direction: the default values over a changed state.
	var back: MotionState = changed_state()
	check(back.read_from(CanonicalReader.new(MotionState.new().to_bytes())), "defaults are read")
	check_eq(ScriptFields.different_fields(back, MotionState.new()), PackedStringArray(),
			"fields that differ from a new state")


func test_bytes_that_are_too_short_or_hold_no_mode_are_rejected() -> void:
	var bytes: PackedByteArray = changed_state().to_bytes()
	var target: MotionState = base_state()
	var before: PackedByteArray = target.to_bytes()
	var accepted: int = 0
	for length: int in bytes.size():
		if target.read_from(CanonicalReader.new(bytes.slice(0, length))):
			accepted += 1
	check_eq(accepted, 0, "shortened inputs that were accepted, of %d" % bytes.size())
	var wrong_mode: PackedByteArray = bytes.duplicate()
	# The mode follows the route id and five floats.
	check_eq(wrong_mode[MODE_OFFSET], MotionState.Mode.SLIDING, "the mode is at its offset")
	wrong_mode[MODE_OFFSET] = MotionState.MODE_COUNT
	check(not target.read_from(CanonicalReader.new(wrong_mode)), "a mode beyond the last")
	var wrong_flag: PackedByteArray = bytes.duplicate()
	wrong_flag[MODE_OFFSET + 1] = 2
	check(not target.read_from(CanonicalReader.new(wrong_flag)), "a flag byte of 2")
	var wrong_recovery: PackedByteArray = bytes.duplicate()
	# The recovery follows the fields of the free movement.
	check_eq(wrong_recovery[RECOVERY_OFFSET], MotionState.Recovery.MAJOR,
			"the recovery is at its offset")
	wrong_recovery[RECOVERY_OFFSET] = MotionState.RECOVERY_COUNT
	check(not target.read_from(CanonicalReader.new(wrong_recovery)),
			"a recovery beyond the last")
	for value: int in MotionState.MODE_COUNT:
		var with_mode: PackedByteArray = bytes.duplicate()
		with_mode[MODE_OFFSET] = value
		check(MotionState.new().read_from(CanonicalReader.new(with_mode)),
				"the mode %d is read" % value)
	for value: int in MotionState.RECOVERY_COUNT:
		var with_recovery: PackedByteArray = bytes.duplicate()
		with_recovery[RECOVERY_OFFSET] = value
		check(MotionState.new().read_from(CanonicalReader.new(with_recovery)),
				"the recovery %d is read" % value)
	check_eq(target.to_bytes(), before, "the state after the rejected reads")
	check_eq(take_engine_errors().size(), 0, "engine errors logged by the rejected reads")


func test_reset_to_lane_resets_every_field() -> void:
	var state: MotionState = changed_state()
	state.reset_to_lane(4, 4.4)
	var expected: MotionState = MotionState.new()
	expected.lane_from = 4
	expected.lane_to = 4
	expected.lateral = 4.4
	check_eq(ScriptFields.different_fields(state, expected), PackedStringArray(),
			"fields that the reset left changed")
	check_eq(state.to_bytes(), expected.to_bytes(), "bytes after the reset")
	check(not state.is_changing_lane(), "no lane change is running after the reset")


func test_is_changing_lane() -> void:
	var state: MotionState = MotionState.new()
	check(not state.is_changing_lane(), "a new state")
	state.lane_to = 1
	check(state.is_changing_lane(), "with another target lane")
	state.lane_from = 1
	check(not state.is_changing_lane(), "with the target reached")


func test_a_restored_state_goes_on_exactly_as_the_original() -> void:
	# The integrator keeps nothing between two ticks: the state is all there is.
	for rate: int in Fixture.RATES:
		var original: Fixture = Fixture.new(rate)
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = SEED + rate
		var presses: PackedInt64Array = PackedInt64Array()
		for index: int in original.ticks(12.0):
			presses.append(random_press(generator))
		var restore_every: int = original.ticks(0.35)
		var restored: Fixture = Fixture.new(rate)
		var differences: int = 0
		var restores: int = 0
		for index: int in presses.size():
			if index % restore_every == 0:
				# A new racer and a new integrator, from the bytes alone.
				restored = Fixture.new(rate)
				var reader: CanonicalReader = CanonicalReader.new(original.state.to_bytes())
				if not restored.state.read_from(reader):
					fail("tick %d: the bytes of the state were rejected" % index)
				restores += 1
			var events: int = original.step(presses[index])
			if restored.step(presses[index]) != events:
				differences += 1
			if restored.state.to_bytes() != original.state.to_bytes():
				differences += 1
		check_eq(differences, 0, "ticks in which the restored racer differs, %s" % original.label())
		check(restores > 10, "restores made: %d, %s" % [restores, original.label()])


## The state that `CHANGED` is compared with.
func base_state() -> MotionState:
	var state: MotionState = MotionState.new()
	state.reset_to_lane(2, 0.0)
	return state


## A state in which every field has its value of `CHANGED`.
func changed_state() -> MotionState:
	var state: MotionState = MotionState.new()
	for field: String in CHANGED:
		state.set(field, CHANGED[field])
	return state


func random_press(generator: RandomNumberGenerator) -> int:
	var draw: int = generator.randi_range(0, 99)
	if draw < 6:
		return InputFrame.LANE_LEFT
	if draw < 12:
		return InputFrame.LANE_RIGHT
	if draw < 16:
		return InputFrame.JUMP
	if draw < 18:
		return InputFrame.JUMP_CONTEXT
	if draw < 22:
		return InputFrame.SLIDE
	if draw < 23:
		return InputFrame.JUMP | InputFrame.SLIDE
	return 0
