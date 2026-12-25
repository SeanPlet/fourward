class_name FlowComponent
extends RefCounted
## The FLOW state of one racer after one tick (01 "FLOW economy", "Boost and Overdrive",
## "Powerstep"): the meter, the combo and its grace, the ledger of paid reward keys with the
## reward group of each, the reward groups paid from, the boost and the Powerstep. Part of
## `RacerState` and of the canonical bytes,
## so a restore or a replay can never pay a key twice. `FlowEconomy` changes it inside
## `RaceSimulation.step`; presentation reads a copy and never writes.

## Bound of the ledger and of the groups: a grant beyond it is refused, and `read_from` refuses
## more (TD-044).
const MAX_LEDGER_ENTRIES: int = 4096
## The group of a passive grant in the ledger: it belongs to no reward group.
const NO_GROUP: int = -1

## 0 to `FlowConfig.meter_max_flow`.
var meter: int = 0
## Qualifying events since the combo started: one per reward group.
var combo_count: int = 0
## Ticks until the combo expires: above 0 exactly while `combo_count` is.
var grace_ticks_left: int = 0
## The paid reward keys (`SkillActionId.key()`) in the order of payment, and the reward group of
## each (`NO_GROUP` for a passive grant).
var ledger_keys: PackedInt64Array = PackedInt64Array()
var ledger_groups: PackedInt64Array = PackedInt64Array()
## The reward groups of the ledger, in the order of their first grant.
var groups: Array[RewardGroup] = []
var boost: BoostState = BoostState.new()
## The chain, the mini-turbo, the lockout and the skid of 01 "Powerstep" (TD-049).
var powerstep: PowerstepState = PowerstepState.new()


## True if the reward of this key has been paid in this race.
func has_key(key: int) -> bool:
	return ledger_keys.has(key)


## The reward group with this id, or null if no grant of it has been paid.
func group_of(group_id: int) -> RewardGroup:
	for group: RewardGroup in groups:
		if group.group_id == group_id:
			return group
	return null


func copy_from(other: FlowComponent) -> void:
	meter = other.meter
	combo_count = other.combo_count
	grace_ticks_left = other.grace_ticks_left
	ledger_keys = other.ledger_keys.duplicate()
	ledger_groups = other.ledger_groups.duplicate()
	while groups.size() > other.groups.size():
		groups.pop_back()
	while groups.size() < other.groups.size():
		groups.append(RewardGroup.new())
	for index: int in groups.size():
		groups[index].copy_from(other.groups[index])
	boost.copy_from(other.boost)
	powerstep.copy_from(other.powerstep)


## Appends the state in the canonical byte layout: the meter, the combo, the grace, the ledger
## (its length, then each key with its group), the groups (their count, then each group), the
## boost and the Powerstep.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(meter)
	writer.write_s64(combo_count)
	writer.write_s64(grace_ticks_left)
	writer.write_s32(ledger_keys.size())
	for index: int in ledger_keys.size():
		writer.write_s64(ledger_keys[index])
		writer.write_s64(ledger_groups[index])
	writer.write_s32(groups.size())
	for group: RewardGroup in groups:
		group.write_to(writer)
	boost.write_to(writer)
	powerstep.write_to(writer)


## Takes every field from the reader. Returns false if the bytes end early or hold a state that
## the economy cannot reach: a negative meter or combo, a combo without grace or grace without a
## combo, more entries than `MAX_LEDGER_ENTRIES`, a key that is no `SkillActionId` key or stands
## twice, a group that stands twice or that no key of the ledger names, a ledger entry of a
## group that is missing, or a boost or Powerstep state that `BoostState.read_from` or
## `PowerstepState.read_from` refuses.
func read_from(reader: CanonicalReader) -> bool:
	meter = reader.read_s64()
	combo_count = reader.read_s64()
	grace_ticks_left = reader.read_s64()
	var entry_count: int = reader.read_s32()
	if (reader.has_error() or meter < 0 or combo_count < 0 or grace_ticks_left < 0
			or (combo_count > 0) != (grace_ticks_left > 0)
			or entry_count < 0 or entry_count > MAX_LEDGER_ENTRIES):
		return false
	ledger_keys = PackedInt64Array()
	ledger_groups = PackedInt64Array()
	for index: int in entry_count:
		var key: int = reader.read_s64()
		var group_id: int = reader.read_s64()
		if (reader.has_error() or SkillActionId.from_key(key) == null or ledger_keys.has(key)
				or group_id < NO_GROUP):
			return false
		ledger_keys.append(key)
		ledger_groups.append(group_id)
	var group_count: int = reader.read_s32()
	if reader.has_error() or group_count < 0 or group_count > entry_count:
		return false
	groups.clear()
	for index: int in group_count:
		var group: RewardGroup = RewardGroup.new()
		if not group.read_from(reader) or group_of(group.group_id) != null:
			return false
		if not ledger_groups.has(group.group_id):
			return false
		groups.append(group)
	for group_id: int in ledger_groups:
		if group_id != NO_GROUP and group_of(group_id) == null:
			return false
	return (boost.read_from(reader) and powerstep.read_from(reader)
			and not reader.has_error())
