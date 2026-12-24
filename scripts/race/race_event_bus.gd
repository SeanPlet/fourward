class_name RaceEventBus
extends RefCounted
## Hands each confirmed event to its subscribers once and in id order (docs/ARCHITECTURE.md
## sections 2.2 and 4.7). The local authority publishes the events that `RaceSimulation.step`
## returned; from Phase 05 a client session publishes the events that its host sent.
##
## An event is delivered only if its id is above the id of the last delivered event. So a
## repeated id is dropped, and so is an event that arrives after a later one: ids are handed
## out in increasing order (07), and nothing is ever delivered out of that order. An event
## that is not `CONFIRMED` is dropped too: predicted feedback never reaches the subscribers of
## this bus.

signal event_confirmed(event: RaceEvent)

## The value of `last_event_id()` before the first delivery. Event ids are never negative.
const NO_EVENT: int = -1

var _last_event_id: int = NO_EVENT


## Called by the local authority, or by the client session for an event received from the
## host. A repeated `event_id` is dropped.
func publish(event: RaceEvent) -> void:
	if event == null or event.validity != RaceEvent.Validity.CONFIRMED:
		return
	if event.event_id <= _last_event_id:
		return
	_last_event_id = event.event_id
	event_confirmed.emit(event)


## The events of one tick, in the order in which the simulation returned them.
func publish_all(events: Array[RaceEvent]) -> void:
	for event: RaceEvent in events:
		publish(event)


## The id of the last event that was delivered, or `NO_EVENT`.
func last_event_id() -> int:
	return _last_event_id
