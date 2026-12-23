class_name SkillActionId
extends RefCounted
## The stable `(race, player, opportunity, action)` identity of 01 "FLOW economy". A reward is
## paid at most once per identity. First used by the validator of Phase 02.

## Width of each value inside `key()`: 62 bits in all, so a key is never negative.
const RACE_ID_BITS: int = 20
const RACER_SLOT_BITS: int = 2
const OPPORTUNITY_ID_BITS: int = 32
const ACTION_BITS: int = 8
const KEY_BITS: int = RACE_ID_BITS + RACER_SLOT_BITS + OPPORTUNITY_ID_BITS + ACTION_BITS
## The key of an identity with a value outside its range.
const INVALID_KEY: int = -1

var race_id: int = 0
var racer_slot: int = 0
var opportunity_id: int = 0
var action: int = 0


static func create(race: int, slot: int, opportunity: int, action_code: int) -> SkillActionId:
	var id: SkillActionId = SkillActionId.new()
	id.race_id = race
	id.racer_slot = slot
	id.opportunity_id = opportunity
	id.action = action_code
	return id


## The identity that has the given key, or null if no identity has it.
static func from_key(packed: int) -> SkillActionId:
	if packed < 0 or packed >= (1 << KEY_BITS):
		return null
	var id: SkillActionId = SkillActionId.new()
	id.action = packed & ((1 << ACTION_BITS) - 1)
	packed >>= ACTION_BITS
	id.opportunity_id = packed & ((1 << OPPORTUNITY_ID_BITS) - 1)
	packed >>= OPPORTUNITY_ID_BITS
	id.racer_slot = packed & ((1 << RACER_SLOT_BITS) - 1)
	packed >>= RACER_SLOT_BITS
	id.race_id = packed
	return id


## True if every value is inside the range that its bit width allows, from 0 upward.
func is_valid() -> bool:
	return (_fits(race_id, RACE_ID_BITS) and _fits(racer_slot, RACER_SLOT_BITS)
			and _fits(opportunity_id, OPPORTUNITY_ID_BITS) and _fits(action, ACTION_BITS))


## One integer that identifies the four values; used as a key of the paid rewards. Two valid
## identities have the same key only if their four values are equal. `INVALID_KEY` if a value
## is outside its range.
func key() -> int:
	if not is_valid():
		return INVALID_KEY
	var packed: int = race_id
	packed = (packed << RACER_SLOT_BITS) | racer_slot
	packed = (packed << OPPORTUNITY_ID_BITS) | opportunity_id
	packed = (packed << ACTION_BITS) | action
	return packed


static func _fits(value: int, bits: int) -> bool:
	return value >= 0 and value < (1 << bits)
