class_name RaceEvents
extends RefCounted
## The event catalogue of Phase 01 (docs/TECHNICAL_PLAN.md TD-033): the first values of
## `RaceEvent.type` and the tags of their `context_tags`, as data of the simulation layer. The
## catalogue of 07 is completed in Phase 09; a later phase appends its types and never renames
## one, because logs and commentary rules hold these keys.
##
## What each type carries (every event has `event_id`, `match_id`, `race_id` and `tick`):
## - `race_started`: no actor. Published by the first racing tick.
## - `checkpoint_passed`: the actor; `magnitude` is the number of the checkpoint, from 1;
##   `place_after` is its live place after the tick.
## - `hit`: the actor; `magnitude` is the id of the proxy; tags `minor` or `major`, then the kind
##   tag of the proxy (`low`, `overhead` or `blocks`).
## - `fell`: the actor; `magnitude` is the id of the gap.
## - `recovered`: the actor, in the tick in which its recovery ended; `magnitude` is the id of
##   the proxy that caused it; one tag of `minor`, `major` and `fall`.
## - `finished`: the actor; `place_after` is its finishing place; `magnitude` is its race time
##   in seconds, counted from the first racing tick, with the crossing fraction.
## - `race_ended`: no actor; one tag of `all_finished` and `time_limit`.

const RACE_STARTED: StringName = &"race_started"
const CHECKPOINT_PASSED: StringName = &"checkpoint_passed"
const HIT: StringName = &"hit"
const FELL: StringName = &"fell"
const RECOVERED: StringName = &"recovered"
const FINISHED: StringName = &"finished"
const RACE_ENDED: StringName = &"race_ended"
## Every type of Phase 01, in the order in which the events of one tick are published. Inside
## one type the events follow the racer slot; `finished` follows the finish order.
const ORDER: Array[StringName] = [
	RACE_STARTED, CHECKPOINT_PASSED, HIT, FELL, RECOVERED, FINISHED, RACE_ENDED,
]

const TAG_MINOR: StringName = &"minor"
const TAG_MAJOR: StringName = &"major"
const TAG_FALL: StringName = &"fall"
const TAG_ALL_FINISHED: StringName = &"all_finished"
const TAG_TIME_LIMIT: StringName = &"time_limit"


## The place of a type in `ORDER`, or -1 for a type that the catalogue does not hold.
static func order_of(type: StringName) -> int:
	return ORDER.find(type)
