class_name RewardGroup
extends RefCounted
## One reward group of 01 "Prevent double-dipping": the grants of one hazard clear or of one
## launch share it. The combo steps once per group, and every grant of the group is multiplied
## by the tier of its first grant. Part of `FlowComponent` and of the canonical bytes.

## `HAZARD`: the grants of one hazard clear (Powerstep and a perfect dodge or slide); the group
## pays its highest base once. `LAUNCH`: a ramp trick and its landing; the group pays the sum of
## their bases up to `FlowConfig.launch_group_base_cap_flow`. Every group pays at most
## `FlowConfig.group_cap_flow` after the multiplier. Appended to, never renumbered.
enum Kind { HAZARD, LAUNCH }

const KIND_COUNT: int = 2

## The id that the course gives the opportunity family, from 0.
var group_id: int = 0
var kind: Kind = Kind.HAZARD
## The combo multiplier of the first grant: the tier before the combo stepped for this group.
var multiplier: int = 1
## `HAZARD`: the highest base of its grants. `LAUNCH`: the sum of their bases, before the cap.
var base_flow: int = 0
## FLOW that the group has credited after the multiplier and the caps: what it paid, and what
## a full meter cut off. A later grant of the group pays only what exceeds it.
var credited_flow: int = 0


static func create(id: int, group_kind: Kind, tier: int) -> RewardGroup:
	var group: RewardGroup = RewardGroup.new()
	group.group_id = id
	group.kind = group_kind
	group.multiplier = tier
	return group


func copy_from(other: RewardGroup) -> void:
	group_id = other.group_id
	kind = other.kind
	multiplier = other.multiplier
	base_flow = other.base_flow
	credited_flow = other.credited_flow


## Appends the group in the canonical byte layout: the fields in the order above.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(group_id)
	writer.write_u8(kind)
	writer.write_s64(multiplier)
	writer.write_s64(base_flow)
	writer.write_s64(credited_flow)


## Takes every field from the reader. Returns false if the bytes end early or hold a value that
## a field cannot have: a kind that does not exist, a negative id or amount, a multiplier
## below 1.
func read_from(reader: CanonicalReader) -> bool:
	group_id = reader.read_s64()
	var new_kind: int = reader.read_u8()
	multiplier = reader.read_s64()
	base_flow = reader.read_s64()
	credited_flow = reader.read_s64()
	if reader.has_error() or new_kind >= KIND_COUNT:
		return false
	kind = new_kind as Kind
	return group_id >= 0 and multiplier >= 1 and base_flow >= 0 and credited_flow >= 0
