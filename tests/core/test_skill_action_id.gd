extends "res://tests/harness/suite.gd"
## `SkillActionId` (docs/ARCHITECTURE.md section 4.8; 01 "FLOW economy": "skill reward events
## have stable `(race, player, opportunity, action)` IDs"). The key must be equal for equal
## identities and different for different ones, or a reward could be paid twice or withheld.
## The validator that uses it is Phase 02 work.

const SEED: int = 20261223
const RACE_ID_MAX: int = (1 << 20) - 1
const RACER_SLOT_MAX: int = 3
const OPPORTUNITY_ID_MAX: int = (1 << 32) - 1
const ACTION_MAX: int = 255


func test_the_key_packs_the_four_values_at_fixed_widths() -> void:
	# ((1 * 4 + 2) * 2^32 + 3) * 256 + 4
	check_eq(SkillActionId.create(1, 2, 3, 4).key(), 6597069767428, "key of (1, 2, 3, 4)")
	check_eq(SkillActionId.new().key(), 0, "key of a new identity")
	check_eq(SkillActionId.create(0, 0, 0, 1).key(), 1, "action is the lowest part")
	check_eq(SkillActionId.create(0, 0, 1, 0).key(), 1 << 8, "then the opportunity")
	check_eq(SkillActionId.create(0, 1, 0, 0).key(), 1 << 40, "then the racer slot")
	check_eq(SkillActionId.create(1, 0, 0, 0).key(), 1 << 42, "then the race")
	check_eq(SkillActionId.KEY_BITS, 62, "bits of a key")
	var largest: SkillActionId = SkillActionId.create(RACE_ID_MAX, RACER_SLOT_MAX,
			OPPORTUNITY_ID_MAX, ACTION_MAX)
	check_eq(largest.key(), (1 << 62) - 1, "key of the largest identity")


func test_equal_identities_have_equal_keys() -> void:
	var first: SkillActionId = SkillActionId.create(12, 3, 4005, 7)
	var second: SkillActionId = SkillActionId.create(12, 3, 4005, 7)
	check_eq(first.key(), second.key(), "keys of two equal identities")
	check(first.is_valid(), "the identity is valid")


func test_a_change_of_any_value_changes_the_key() -> void:
	var base: SkillActionId = SkillActionId.create(12, 3, 4005, 7)
	check_ne(SkillActionId.create(13, 3, 4005, 7).key(), base.key(), "another race")
	check_ne(SkillActionId.create(12, 2, 4005, 7).key(), base.key(), "another racer")
	check_ne(SkillActionId.create(12, 3, 4006, 7).key(), base.key(), "another opportunity")
	check_ne(SkillActionId.create(12, 3, 4005, 8).key(), base.key(), "another action")
	# Values that a careless packing would confuse.
	check_ne(SkillActionId.create(0, 1, 0, 0).key(), SkillActionId.create(1, 0, 0, 0).key(),
			"slot 1 of race 0 against slot 0 of race 1")
	check_ne(SkillActionId.create(0, 0, 1, 0).key(), SkillActionId.create(0, 0, 0, 1).key(),
			"opportunity 1 against action 1")
	check_ne(SkillActionId.create(0, 0, 256, 0).key(), SkillActionId.create(0, 1, 0, 0).key(),
			"opportunity 256 against slot 1")


func test_random_identities_have_keys_of_their_own_and_come_back_from_them() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED
	var seen: Dictionary[int, String] = {}
	var collisions: int = 0
	var wrong_round_trips: int = 0
	var negative: int = 0
	for index: int in 3000:
		# Small ranges for three of the values, so that near neighbours meet often.
		var id: SkillActionId = SkillActionId.create(generator.randi_range(0, 5),
				generator.randi_range(0, RACER_SLOT_MAX), generator.randi_range(0, 40),
				generator.randi_range(0, 6))
		var text: String = "%d/%d/%d/%d" % [id.race_id, id.racer_slot, id.opportunity_id,
				id.action]
		var key: int = id.key()
		if key < 0:
			negative += 1
		if seen.get(key, text) != text:
			collisions += 1
		seen[key] = text
		var back: SkillActionId = SkillActionId.from_key(key)
		if (back == null or back.race_id != id.race_id or back.racer_slot != id.racer_slot
				or back.opportunity_id != id.opportunity_id or back.action != id.action):
			wrong_round_trips += 1
	check_eq(collisions, 0, "different identities with one key")
	check_eq(wrong_round_trips, 0, "identities that did not come back from their key")
	check_eq(negative, 0, "negative keys")
	check(seen.size() > 1000, "different identities drawn: %d" % seen.size())


func test_the_largest_values_come_back_from_their_key() -> void:
	var largest: SkillActionId = SkillActionId.create(RACE_ID_MAX, RACER_SLOT_MAX,
			OPPORTUNITY_ID_MAX, ACTION_MAX)
	check(largest.is_valid(), "the largest identity is valid")
	var back: SkillActionId = SkillActionId.from_key(largest.key())
	if check_not_null(back, "an identity for the largest key"):
		check_eq(back.race_id, RACE_ID_MAX, "race_id")
		check_eq(back.racer_slot, RACER_SLOT_MAX, "racer_slot")
		check_eq(back.opportunity_id, OPPORTUNITY_ID_MAX, "opportunity_id")
		check_eq(back.action, ACTION_MAX, "action")


func test_a_value_outside_its_range_gives_the_invalid_key() -> void:
	var cases: Array[SkillActionId] = [
		SkillActionId.create(-1, 0, 0, 0),
		SkillActionId.create(RACE_ID_MAX + 1, 0, 0, 0),
		SkillActionId.create(0, -1, 0, 0),
		SkillActionId.create(0, RACER_SLOT_MAX + 1, 0, 0),
		SkillActionId.create(0, 0, -1, 0),
		SkillActionId.create(0, 0, OPPORTUNITY_ID_MAX + 1, 0),
		SkillActionId.create(0, 0, 0, -1),
		SkillActionId.create(0, 0, 0, ACTION_MAX + 1),
	]
	for index: int in cases.size():
		check(not cases[index].is_valid(), "case %d is not valid" % index)
		check_eq(cases[index].key(), SkillActionId.INVALID_KEY, "key of case %d" % index)
	check_eq(SkillActionId.INVALID_KEY, -1, "the invalid key is negative, so no identity has it")


func test_no_identity_comes_from_a_key_outside_the_range() -> void:
	check_null(SkillActionId.from_key(SkillActionId.INVALID_KEY), "the invalid key")
	check_null(SkillActionId.from_key(-2), "a negative key")
	check_null(SkillActionId.from_key(1 << 62), "the first key beyond the range")
	check_not_null(SkillActionId.from_key(0), "key 0")
	check_not_null(SkillActionId.from_key((1 << 62) - 1), "the largest key")
