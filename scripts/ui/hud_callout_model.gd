class_name HudCalloutModel
extends RefCounted
## The skill callouts of the live race (01 "HUD and audiovisual feedback": "Contextual text:
## PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GRIND, GOLD STEP ... Brief feedback, no
## giant notifications over hazards"; MASTER section 10: "Brief skill callouts ... use reserved
## safe regions"). It holds no node and writes no state (layer rule R6).
##
## A callout comes only from a confirmed event of the local racer (docs/FLOW_SYSTEM.md section
## 9): `perfect_action` with the tag `perfect_dodge`, `perfect_slide`, `trick` or
## `perfect_landing` (CLEAN LANDING), and `powerstep_qualified` with the tag `gold_step`. A
## refused grant publishes no event, so it never shows one. The rails of Phase 03 (task
## 03-traversal-feedback; TD-064): GRIND from `perfect_action` with the tag `rail_grind` (the
## grant of a rail grind); from `perfect_action` with the tag `route_transition` RAIL TRANSFER
## when its id (`magnitude`) is the id of a rail transfer of the course (`set_transfer_ids`), else
## ROUTE TRANSITION (the perfect transition of a technical connector; the ids of both lie apart).
## The FLOW of a callout is the FLOW that the `flow_granted` events of the local racer paid in
## the tick of its event: they come first in the order of the catalogue (`RaceEvents.ORDER`).
## The first callout of a tick takes that FLOW; a second one of the same tick (a Gold Step that
## shared the reward group of a perfect dodge) was paid nothing more and shows its label alone.
##
## A callout lasts `HudConfig.callout_seconds` of frame time; the newest is first. At most
## `capacity` are shown; a new one pushes out the oldest.

signal callouts_changed

enum Kind {
	PERFECT_DODGE, PERFECT_SLIDE, TRICK, CLEAN_LANDING, GOLD_STEP, GRIND, RAIL_TRANSFER,
	ROUTE_TRANSITION,
}

const KIND_COUNT: int = 8
## The text of each kind, in the order of `Kind`.
const TEXT_KEYS: Array[StringName] = [
	&"HUD_CALLOUT_PERFECT_DODGE", &"HUD_CALLOUT_PERFECT_SLIDE", &"HUD_CALLOUT_TRICK",
	&"HUD_CALLOUT_CLEAN_LANDING", &"HUD_CALLOUT_GOLD_STEP", &"HUD_CALLOUT_GRIND",
	&"HUD_CALLOUT_RAIL_TRANSFER", &"HUD_CALLOUT_ROUTE_TRANSITION",
]
## The tag of the confirmed event of each kind, in the order of `Kind`: tags of `perfect_action`,
## except that of GOLD STEP (`powerstep_qualified`); RAIL TRANSFER and ROUTE TRANSITION share
## theirs and are told apart by the id.
const EVENT_TAGS: Array[StringName] = [
	&"perfect_dodge", &"perfect_slide", &"trick", &"perfect_landing", &"gold_step",
	&"rail_grind", &"route_transition", &"route_transition",
]
const UNKNOWN: int = -2

var _capacity: int = 3
var _seconds: float = 1.2
var _local_slot: int = 0
var _race_id: int = UNKNOWN
var _kinds: PackedInt32Array = PackedInt32Array()
var _amounts: PackedInt32Array = PackedInt32Array()
var _left: PackedFloat64Array = PackedFloat64Array()
var _serials: PackedInt64Array = PackedInt64Array()
var _next_serial: int = 1
var _flow_tick: int = UNKNOWN
var _flow_paid: int = 0
## The ids of the rail transfers of the course, as keys.
var _transfer_ids: Dictionary = {}


## How long a callout lasts, in seconds, and how many are shown at most.
func configure(seconds: float, capacity: int) -> void:
	_seconds = seconds
	_capacity = maxi(1, capacity)
	_trim()


## The ids of the rail transfers of the course (`RailTransfer.id`): a perfect route transition
## with one of them shows RAIL TRANSFER.
func set_transfer_ids(ids: PackedInt32Array) -> void:
	_transfer_ids.clear()
	for id: int in ids:
		_transfer_ids[id] = true


## The ids of the rail transfers of a course.
static func transfer_ids_of(course: RaceCourse) -> PackedInt32Array:
	var ids: PackedInt32Array = PackedInt32Array()
	if course != null:
		for transfer: RailTransfer in course.rail_transfers:
			ids.append(transfer.id)
	return ids


## Forgets the callouts of the race before. Events of another race than `race_id` or of another
## racer are ignored.
func begin_race(local_slot: int, race_id: int) -> void:
	_local_slot = local_slot
	_race_id = race_id
	_flow_tick = UNKNOWN
	_flow_paid = 0
	if not _kinds.is_empty():
		_clear()
		callouts_changed.emit()


## The kind of callout of a confirmed event, or -1 if it shows none; `transfer_ids` holds the ids
## of the rail transfers of the course as keys (`set_transfer_ids`).
static func kind_of(event: RaceEvent, transfer_ids: Dictionary = {}) -> int:
	if event == null or event.context_tags.is_empty():
		return -1
	var tag: StringName = event.context_tags[0]
	if event.type == RaceEvents.PERFECT_ACTION:
		if tag == EVENT_TAGS[Kind.ROUTE_TRANSITION]:
			return (Kind.RAIL_TRANSFER if transfer_ids.has(roundi(event.magnitude))
					else Kind.ROUTE_TRANSITION)
		var index: int = EVENT_TAGS.find(tag)
		return index if index >= 0 and index != Kind.GOLD_STEP else -1
	if event.type == RaceEvents.POWERSTEP_QUALIFIED and tag == EVENT_TAGS[Kind.GOLD_STEP]:
		return Kind.GOLD_STEP
	return -1


## Takes a confirmed event of the race.
func observe_event(event: RaceEvent) -> void:
	if event == null or event.race_id != _race_id or event.actor_slot != _local_slot:
		return
	if event.type == RaceEvents.FLOW_GRANTED:
		if event.tick != _flow_tick:
			_flow_tick = event.tick
			_flow_paid = 0
		_flow_paid += maxi(0, roundi(event.magnitude))
		return
	var kind: int = kind_of(event, _transfer_ids)
	if kind < 0:
		return
	var amount: int = 0
	if event.tick == _flow_tick:
		amount = _flow_paid
		_flow_paid = 0
	_kinds.insert(0, kind)
	_amounts.insert(0, amount)
	_left.insert(0, _seconds)
	_serials.insert(0, _next_serial)
	_next_serial += 1
	_trim()
	callouts_changed.emit()


## One frame of `frame_seconds`: a callout whose time ran out disappears.
func advance(frame_seconds: float) -> void:
	if not is_finite(frame_seconds) or frame_seconds <= 0.0 or _kinds.is_empty():
		return
	var removed: bool = false
	for index: int in range(_kinds.size() - 1, -1, -1):
		_left[index] -= frame_seconds
		if _left[index] <= 0.0:
			_remove(index)
			removed = true
	if removed:
		callouts_changed.emit()


func get_seconds() -> float:
	return _seconds


func get_capacity() -> int:
	return _capacity


## The callouts shown, newest first.
func get_count() -> int:
	return _kinds.size()


func get_kind(index: int) -> int:
	return _kinds[index]


## The FLOW paid with the callout at `index`; 0 if it was paid nothing more.
func get_amount(index: int) -> int:
	return _amounts[index]


## A number that no other callout of this model has: a callout keeps it while it is shown.
func get_serial(index: int) -> int:
	return _serials[index]


func get_seconds_left(index: int) -> float:
	return _left[index]


static func text_of(kind: int) -> String:
	return UiText.text(TEXT_KEYS[kind])


## "+15 FLOW", or empty for a callout that was paid nothing.
static func amount_text_of(amount: int) -> String:
	return "" if amount <= 0 else UiText.format(&"HUD_CALLOUT_FLOW", {"flow": amount})


func _trim() -> void:
	while _kinds.size() > _capacity:
		_remove(_kinds.size() - 1)


func _remove(index: int) -> void:
	_kinds.remove_at(index)
	_amounts.remove_at(index)
	_left.remove_at(index)
	_serials.remove_at(index)


func _clear() -> void:
	_kinds.clear()
	_amounts.clear()
	_left.clear()
	_serials.clear()
