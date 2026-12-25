class_name BoostState
extends RefCounted
## The boost of one racer (01 "Boost and Overdrive"): which boost runs, how many ticks it still
## lasts, and how many ticks of the common cooldown after it remain. Part of `FlowComponent` and
## of the canonical bytes. `FlowEconomy` changes it; docs/FLOW_SYSTEM.md gives the timeline.

## `NONE`: no boost runs. Appended to, never renumbered: the canonical bytes hold the value.
enum Kind { NONE, BOOST, OVERDRIVE }

const KIND_COUNT: int = 3

var kind: Kind = Kind.NONE
## Ticks of the running boost still to come, the current one included; 0 without a boost.
var ticks_left: int = 0
## Ticks at whose start a press is still refused because a boost ended; 0 when none remain.
var cooldown_ticks_left: int = 0


## True while a boost or an Overdrive runs.
func is_active() -> bool:
	return kind != Kind.NONE


func copy_from(other: BoostState) -> void:
	kind = other.kind
	ticks_left = other.ticks_left
	cooldown_ticks_left = other.cooldown_ticks_left


## Appends the state in the canonical byte layout: the fields in the order above.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_u8(kind)
	writer.write_s64(ticks_left)
	writer.write_s64(cooldown_ticks_left)


## Takes every field from the reader. Returns false if the bytes end early or hold a state that
## the economy cannot reach: a kind that does not exist, a negative count, a running boost
## without ticks or ticks without a boost, or a cooldown while a boost runs.
func read_from(reader: CanonicalReader) -> bool:
	var new_kind: int = reader.read_u8()
	ticks_left = reader.read_s64()
	cooldown_ticks_left = reader.read_s64()
	if reader.has_error() or new_kind >= KIND_COUNT:
		return false
	kind = new_kind as Kind
	if ticks_left < 0 or cooldown_ticks_left < 0:
		return false
	if (kind == Kind.NONE) != (ticks_left == 0):
		return false
	return kind == Kind.NONE or cooldown_ticks_left == 0
