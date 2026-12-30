class_name GrindState
extends RefCounted
## The grind of one racer (01 "Implementation contracts": `GrindState`; docs/FLOW_SYSTEM.md section
## 20; docs/TECHNICAL_PLAN.md TD-058): the rail that it grinds on and the transfer that it is
## making, and what the judge of the rail rewards still has to decide for it. Part of `RacerState`
## and of the canonical bytes, so a restore or a replay decides every grind and every route
## transition exactly once. It lives in scripts/movement because `MovementIntegrator` writes
## `rail_id` and `transfer_id` (layer rule R12); `GrindJudge` writes the other fields inside
## `RaceSimulation.step`. Presentation reads a copy and never writes.

## The value of every field that names nothing.
const NONE: int = -1
## The bytes of the state in the canonical layout.
const BYTES: int = 56
## The values of `exit_kind`: the racer left `exit_rail_id` at its designated end, or by a hop.
const EXIT_NONE: int = 0
const EXIT_END: int = 1
const EXIT_HOP: int = 2

## The rail that the racer grinds on (`GrindRail.id`), or `NONE`. Set exactly while the mode of
## its motion is `MotionState.Mode.GRINDING`.
var rail_id: int = NONE
## The transfer that the racer is making from that rail (`RailTransfer.id`), or `NONE`.
var transfer_id: int = NONE
## The race tick in which the racer came on to the rail that it is on, or on to the rail that it
## left while the exit from it is undecided (`exit_rail_id`); `NONE` otherwise.
var entry_tick: int = NONE
## A rail that the racer left in the air, at an end above the surface or by a hop, while its rail
## grind is not decided: it is paid when the racer lands unharmed (a clean exit).
var exit_rail_id: int = NONE
var exit_kind: int = EXIT_NONE
## The race tick of the last take-off of the racer: a jump or a grind hop. `NONE` before the first.
var jump_tick: int = NONE
## The route transition of a technical connector that the racer crossed in the air inside its
## window (`RouteConnector.transition_id`), until it lands; `NONE` otherwise.
var transition_id: int = NONE


## True while the racer is on a rail.
func is_grinding() -> bool:
	return rail_id != NONE


## True if nothing of a rail or a route transition is open: every field but `jump_tick` is `NONE`.
func is_idle() -> bool:
	return (rail_id == NONE and transfer_id == NONE and entry_tick == NONE
			and exit_rail_id == NONE and exit_kind == EXIT_NONE and transition_id == NONE)


## Back to the state of a racer that has met no rail.
func clear() -> void:
	rail_id = NONE
	transfer_id = NONE
	entry_tick = NONE
	exit_rail_id = NONE
	exit_kind = EXIT_NONE
	jump_tick = NONE
	transition_id = NONE


func copy_from(other: GrindState) -> void:
	rail_id = other.rail_id
	transfer_id = other.transfer_id
	entry_tick = other.entry_tick
	exit_rail_id = other.exit_rail_id
	exit_kind = other.exit_kind
	jump_tick = other.jump_tick
	transition_id = other.transition_id


## Appends the state in the canonical byte layout: the seven fields in the order above (s64 each).
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(rail_id)
	writer.write_s64(transfer_id)
	writer.write_s64(entry_tick)
	writer.write_s64(exit_rail_id)
	writer.write_s64(exit_kind)
	writer.write_s64(jump_tick)
	writer.write_s64(transition_id)


## Takes every field from the reader. Returns false, and changes nothing, if the bytes end early
## or hold a state that the simulation cannot reach: a field below `NONE`; a transfer without a
## rail; an exit kind that does not exist; a rail that was left without the kind of the exit, or
## the reverse; a racer that is on a rail while the exit from another is undecided; or an entry
## tick without a rail that the racer is on or has left undecided, or such a rail without its
## entry tick. The ids and the ticks are checked against the race by `RaceSimulation.restore`.
func read_from(reader: CanonicalReader) -> bool:
	var values: PackedInt64Array = PackedInt64Array()
	for index: int in 7:
		values.append(reader.read_s64())
	if reader.has_error():
		return false
	for value: int in values:
		if value < NONE:
			return false
	var rail: int = values[0]
	var exit_rail: int = values[3]
	var kind: int = values[4]
	if rail == NONE and values[1] != NONE:
		return false
	if kind < EXIT_NONE or kind > EXIT_HOP or (exit_rail == NONE) != (kind == EXIT_NONE):
		return false
	if rail != NONE and exit_rail != NONE:
		return false
	if (values[2] == NONE) != (rail == NONE and exit_rail == NONE):
		return false
	rail_id = rail
	transfer_id = values[1]
	entry_tick = values[2]
	exit_rail_id = exit_rail
	exit_kind = kind
	jump_tick = values[5]
	transition_id = values[6]
	return true
