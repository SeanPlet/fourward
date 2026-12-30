class_name StepReport
extends RefCounted
## What one tick of `MovementIntegrator.step_on_course` did to one racer, as plain data
## (docs/ARCHITECTURE.md section 4.14). The step clears it and fills it; the race reads it and
## turns hits, falls and the ends of recoveries into race events. It is not part of the
## simulation state: nothing reads it in a later tick.

## The value of `proxy_id` and of `anchor_index` when the tick names none.
const NONE: int = -1

## The race tick that was stepped.
var tick: int = 0
## The events of the tick: the bits that the step returned.
var events: int = 0
## The proxy of the hit or fall of this tick; in the tick that ends a recovery or a protection,
## the proxy that caused it. `NONE`: no proxy (a fall where the course has no ground and no gap
## proxy, or a tick without such an event).
var proxy_id: int = NONE
## A hit: the share of the tick after which the volumes touched, 0 to 1, and the track-local
## position of the racer at that moment.
var contact_fraction: float = 0.0
var contact_s: float = 0.0
var contact_lateral: float = 0.0
var contact_height: float = 0.0
## A fall: the index of the anchor, in the list that the step was given, at which the racer
## was placed. `NONE`: no anchor of the list lies at or behind the place of the fall, and the
## racer was placed at that place.
var anchor_index: int = NONE
## A route change (TD-057): the index, in the connectors of the `RouteNetwork` of the movement, of
## the connector that moved the racer to another route in this tick, and how far along its route
## the racer was before the tick, on the scale of the route it is on now. `NONE`: no route change.
var connector_index: int = NONE
var mapped_start_s: float = 0.0
## Rails (TD-058; filled only for a racer whose `GrindState` the step was given). `rail_id`: the
## rail that the racer snapped on to in this tick, or the rail that it left (at its designated
## end, by a hop, by a completed transfer or by a hit); `NONE` in a tick without such an event.
var rail_id: int = NONE
## The transfer that the racer started or completed in this tick, or the one that a hop or a hit
## cut short; `NONE` otherwise.
var transfer_id: int = NONE
## The transfer whose window a lane press of this tick missed (`TRANSFER_MISSED`); `NONE`
## otherwise. It has a field of its own because the racer may leave its rail in the same tick (at
## the designated end, or by a hit): `transfer_id` is then the transfer that it was in, none.
var missed_transfer_id: int = NONE
## True if the racer was in the air during the move of this tick: a rail that it snapped on to
## it reached from a jump, and a connector that it crossed it crossed in the air.
var airborne: bool = false


## Back to the values of a tick in which nothing happened.
func clear() -> void:
	tick = 0
	events = 0
	proxy_id = NONE
	contact_fraction = 0.0
	contact_s = 0.0
	contact_lateral = 0.0
	contact_height = 0.0
	anchor_index = NONE
	connector_index = NONE
	mapped_start_s = 0.0
	rail_id = NONE
	transfer_id = NONE
	missed_transfer_id = NONE
	airborne = false
