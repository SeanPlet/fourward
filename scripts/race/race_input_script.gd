class_name RaceInputScript
extends Resource
## A recorded input script (docs/plans/PHASE_01.md sections 3 and 4.4): the presses of one
## racer for one race on one course, as data beside that course under resources/maps/. Times
## are seconds of race time, counted from the first racing tick, and become ticks when a race
## loads the script (`InputScriptPlayer`), so one script serves every tick rate.
## The scripts of the greybox course are written by the recording tool
## tests/race/record_scripts.gd and committed.

@export var script_id: StringName = &""
@export var description: String = ""
## The course that the script was recorded on.
@export var course_id: StringName = &""
## The slot of the racer; its start lane follows from the course.
@export var slot: int = 0
## The seed of the race that the script was recorded in.
@export var race_seed: int = 0
## The base speed of the movement tunables that the script was recorded with.
@export var recorded_speed_mps: float = 12.0
## One entry per press: its race time in seconds, in rising order, and the action bits of
## `InputFrame` that are pressed then.
@export var times_seconds: PackedFloat64Array = PackedFloat64Array()
@export var pressed: PackedInt32Array = PackedInt32Array()
## One entry per hold of action bits that matter while they are down (the Powerstep modifier E,
## `InputFrame.POWERSTEP`; task 02-skilled-vs-safe): the race time in seconds at which the bits go
## down and the one at which they go up again, and the bits. In a race the bits are down in the
## ticks from the tick of `hold_from_seconds` up to, not including, the tick of
## `hold_until_seconds`, and pressed in the first of them, as the input sampler gives a key that
## goes down; a hold whose two times fall into one tick at a rate is a press shorter than one
## tick there (pressed, never down). The holds are in rising order and do not overlap. A script
## without holds holds nothing, as every script of Phase 01.
@export var hold_from_seconds: PackedFloat64Array = PackedFloat64Array()
@export var hold_until_seconds: PackedFloat64Array = PackedFloat64Array()
@export var hold_bits: PackedInt32Array = PackedInt32Array()


func entry_count() -> int:
	return times_seconds.size()


func hold_count() -> int:
	return hold_from_seconds.size()


## Reasons why a race cannot play this script. Empty when it can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if slot < 0 or slot >= RaceState.MAX_RACERS:
		found.append("the racer slot %d does not exist" % slot)
	if not is_finite(recorded_speed_mps) or recorded_speed_mps <= 0.0:
		found.append("recorded_speed_mps must be a positive number")
	if times_seconds.size() != pressed.size():
		found.append("times_seconds and pressed must have the same number of entries")
		return found
	for index: int in times_seconds.size():
		var seconds: float = times_seconds[index]
		if not is_finite(seconds) or seconds < 0.0:
			found.append("entry %d: the time must be a finite number, not negative" % index)
		elif index > 0 and seconds < times_seconds[index - 1]:
			found.append("entry %d: the times must be in rising order" % index)
		if pressed[index] <= 0 or (pressed[index] & ~InputFrame.ALL_ACTIONS) != 0:
			found.append("entry %d: the pressed bits must be action bits of InputFrame" % index)
	found.append_array(_hold_problems())
	return found


## The problems of the holds alone.
func _hold_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if (hold_from_seconds.size() != hold_until_seconds.size()
			or hold_from_seconds.size() != hold_bits.size()):
		found.append("hold_from_seconds, hold_until_seconds and hold_bits must have the same"
				+ " number of entries")
		return found
	for index: int in hold_from_seconds.size():
		var from: float = hold_from_seconds[index]
		var until: float = hold_until_seconds[index]
		if not is_finite(from) or not is_finite(until) or from < 0.0 or until <= from:
			found.append("hold %d: finite times, not negative, the end after the start"
					% index)
		elif index > 0 and from < hold_until_seconds[index - 1]:
			found.append("hold %d: the holds must be in rising order and must not overlap"
					% index)
		if hold_bits[index] <= 0 or (hold_bits[index] & ~InputFrame.ALL_ACTIONS) != 0:
			found.append("hold %d: the held bits must be action bits of InputFrame" % index)
	return found
