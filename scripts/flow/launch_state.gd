class_name LaunchState
extends RefCounted
## The launch of one racer (docs/FLOW_SYSTEM.md section 16; docs/TECHNICAL_PLAN.md TD-050): the
## marked launch that it flies from, the race tick of its take-off, the race tick in which it comes
## down on the route surface, and the presses that the trick window and the landing window took.
## Part of `RacerState` and of the canonical bytes, so a restore or a replay decides every launch
## exactly once. `SkillActionValidator` changes it inside `RaceSimulation.step`; presentation reads
## a copy and never writes. A launch is open from its take-off up to its landing, a hit or a fall,
## or the finish.

## The value of every field while no launch is open, and of a press that no window took.
const NONE: int = -1
## The bytes of the state in the canonical layout.
const BYTES: int = 48

## The trick id of the open launch (`LaunchOpportunity.trick_id()`), or `NONE`.
var launch_id: int = NONE
## The race tick in which the racer took off, and the race tick in which the parabola of the
## movement brings it down on the route surface (`NONE` if it does not within the bound of the
## prediction).
var take_off_tick: int = NONE
var contact_tick: int = NONE
## The race tick of the press that the trick window took, and of the press that the landing
## window took; `NONE` while none has.
var trick_tick: int = NONE
var landing_tick: int = NONE
## The race tick of the last press of the launch that no window took (a missed window), or
## `NONE`.
var missed_tick: int = NONE


## True while a launch is open.
func is_open() -> bool:
	return launch_id != NONE


## Closes the launch: every field `NONE`.
func clear() -> void:
	launch_id = NONE
	take_off_tick = NONE
	contact_tick = NONE
	trick_tick = NONE
	landing_tick = NONE
	missed_tick = NONE


func copy_from(other: LaunchState) -> void:
	launch_id = other.launch_id
	take_off_tick = other.take_off_tick
	contact_tick = other.contact_tick
	trick_tick = other.trick_tick
	landing_tick = other.landing_tick
	missed_tick = other.missed_tick


## Appends the state in the canonical byte layout: the six fields in the order above (s64 each).
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(launch_id)
	writer.write_s64(take_off_tick)
	writer.write_s64(contact_tick)
	writer.write_s64(trick_tick)
	writer.write_s64(landing_tick)
	writer.write_s64(missed_tick)


## Takes every field from the reader. Returns false if the bytes end early or hold a state that
## the validator cannot reach: a field below `NONE`; a field set while no launch is open, or an
## open launch without its take-off tick; a contact, press or missed tick at or before the
## take-off; a press after the contact; a landing press without a contact; or one press taken by
## both windows. The launch id and the ticks are checked against the race by
## `RaceSimulation.restore`.
func read_from(reader: CanonicalReader) -> bool:
	var values: PackedInt64Array = PackedInt64Array()
	for index: int in 6:
		values.append(reader.read_s64())
	if reader.has_error():
		return false
	for value: int in values:
		if value < NONE:
			return false
	var id: int = values[0]
	var take_off: int = values[1]
	var contact: int = values[2]
	var trick: int = values[3]
	var landing: int = values[4]
	var missed: int = values[5]
	if id == NONE:
		for value: int in values:
			if value != NONE:
				return false
	elif take_off == NONE:
		return false
	for tick: int in [contact, trick, landing, missed]:
		if tick != NONE and tick <= take_off:
			return false
	if contact != NONE and (trick > contact or landing > contact):
		return false
	if landing != NONE and (contact == NONE or landing == trick):
		return false
	launch_id = id
	take_off_tick = take_off
	contact_tick = contact
	trick_tick = trick
	landing_tick = landing
	missed_tick = missed
	return true
