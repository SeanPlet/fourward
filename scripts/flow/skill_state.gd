class_name SkillState
extends RefCounted
## The skill attempts of one racer (TD-048): one entry per skill opportunity whose action the
## racer has started in this race, with the tick of the start, the last safe initiation and the
## verdict of `SkillActionValidator`, whether it is resolved and whether its Powerstep is open
## (TD-049). Part of `RacerState` and of the
## canonical bytes, so a restore or a replay judges and resolves every attempt exactly once. The
## entries are kept for the whole race: a second action on an opportunity is a `duplicate`.

## Bound of the entries; `read_from` refuses more.
const MAX_ENTRIES: int = 4096
## The verdicts of `SkillActionValidator.Verdict`: their number, and the two that `read_from`
## checks against the last safe tick. (Plain numbers: `scripts/flow` keeps the state apart from
## the rules.)
const VERDICT_COUNT: int = 3
const VERDICT_IN_WINDOW: int = 0
const VERDICT_LATE: int = 2
## The bytes of one entry and of an empty state.
const ENTRY_BYTES: int = 27
const EMPTY_BYTES: int = 4

## Per entry, in the order in which the attempts started: the opportunity id, the race tick of the
## first move of the action, the last safe initiation (-1 if none), the verdict, 1 once the
## attempt is resolved, and 1 if E was held when it started and has not been released since (its
## Powerstep is open, TD-049; the validator sets 0 when E is released before the attempt resolves).
var opportunity_ids: PackedInt64Array = PackedInt64Array()
var start_ticks: PackedInt64Array = PackedInt64Array()
var last_safe_ticks: PackedInt64Array = PackedInt64Array()
var verdicts: PackedByteArray = PackedByteArray()
var resolved: PackedByteArray = PackedByteArray()
var powerstep: PackedByteArray = PackedByteArray()


func size() -> int:
	return opportunity_ids.size()


## The entry of an opportunity, or -1.
func index_of(opportunity_id: int) -> int:
	return opportunity_ids.find(opportunity_id)


## Appends an unresolved attempt; `with_powerstep` if E was held when it started. Returns its
## index, or -1 if the state is full.
func add(opportunity_id: int, start_tick: int, last_safe_tick: int, verdict: int,
		with_powerstep: bool = false) -> int:
	if opportunity_ids.size() >= MAX_ENTRIES:
		return -1
	opportunity_ids.append(opportunity_id)
	start_ticks.append(start_tick)
	last_safe_ticks.append(last_safe_tick)
	verdicts.append(verdict)
	resolved.append(0)
	powerstep.append(1 if with_powerstep else 0)
	return opportunity_ids.size() - 1


func is_resolved(index: int) -> bool:
	return resolved[index] != 0


## True if E was held when the attempt at `index` started and has not been released since.
func is_powerstep(index: int) -> bool:
	return powerstep[index] != 0


func copy_from(other: SkillState) -> void:
	opportunity_ids = other.opportunity_ids.duplicate()
	start_ticks = other.start_ticks.duplicate()
	last_safe_ticks = other.last_safe_ticks.duplicate()
	verdicts = other.verdicts.duplicate()
	resolved = other.resolved.duplicate()
	powerstep = other.powerstep.duplicate()


## Appends the state in the canonical byte layout: the number of entries (s32), then per entry the
## opportunity id, the start tick and the last safe tick (s64 each), the verdict, the resolved
## flag and the Powerstep flag (u8 each).
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s32(opportunity_ids.size())
	for index: int in opportunity_ids.size():
		writer.write_s64(opportunity_ids[index])
		writer.write_s64(start_ticks[index])
		writer.write_s64(last_safe_ticks[index])
		writer.write_u8(verdicts[index])
		writer.write_u8(resolved[index])
		writer.write_u8(powerstep[index])


## Takes every field from the reader. Returns false if the bytes end early or hold a state that
## the validator cannot reach: more than `MAX_ENTRIES` entries, a negative opportunity id or start
## tick, an opportunity that stands twice, a last safe tick that is neither -1 nor at or after the
## start, a verdict that does not exist, a late verdict with a last safe tick, an in-window one
## without, or a resolved or Powerstep flag other than 0 and 1.
func read_from(reader: CanonicalReader) -> bool:
	var count: int = reader.read_s32()
	if reader.has_error() or count < 0 or count > MAX_ENTRIES:
		return false
	var ids: PackedInt64Array = PackedInt64Array()
	var starts: PackedInt64Array = PackedInt64Array()
	var safes: PackedInt64Array = PackedInt64Array()
	var kinds: PackedByteArray = PackedByteArray()
	var flags: PackedByteArray = PackedByteArray()
	var steps: PackedByteArray = PackedByteArray()
	for index: int in count:
		var id: int = reader.read_s64()
		var start: int = reader.read_s64()
		var safe: int = reader.read_s64()
		var verdict: int = reader.read_u8()
		var flag: int = reader.read_u8()
		var step: int = reader.read_u8()
		if (reader.has_error() or id < 0 or start < 0 or (safe != -1 and safe < start)
				or ids.has(id) or verdict >= VERDICT_COUNT or flag > 1 or step > 1):
			return false
		if ((verdict == VERDICT_LATE and safe != -1)
				or (verdict == VERDICT_IN_WINDOW and safe == -1)):
			return false
		ids.append(id)
		starts.append(start)
		safes.append(safe)
		kinds.append(verdict)
		flags.append(flag)
		steps.append(step)
	opportunity_ids = ids
	start_ticks = starts
	last_safe_ticks = safes
	verdicts = kinds
	resolved = flags
	powerstep = steps
	return true
