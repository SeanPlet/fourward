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
##
## The FLOW of a callout is the FLOW of its own grant (task 03-traversal-feedback-fix1-1; TD-064
## item 1, which narrows TD-054 item 5). Every accepted grant of a racer appends its reward key to
## `FlowComponent.ledger_keys` and publishes one `flow_granted`, in the order of payment: the k-th
## `flow_granted` of the racer in a race pays the k-th key of its ledger. The key holds the id and
## the action of the grant (`SkillActionId`). So the model keeps the `flow_granted` events and the
## callout events of the local racer, and `update` takes the state copy after their ticks: each
## callout takes the FLOW of the grant of its tick whose key has its id and the action of its kind
## (`action_code_of`); a GOLD STEP, whose event carries the charge, the grant of the Powerstep action
## that is as many before it in its tick as its `powerstep_qualified` is among those of the tick.
## A callout whose grant paid 0 (a Gold Step that shared the reward group of a perfect dodge, a full
## meter) shows its label alone. A grant of another action (a draft point, a cashout, a token, a
## Powerstep below GOLD STEP) is never added to a callout. The callouts of a frame appear when the HUD
## takes the state of the frame (`RaceHud.show_state`, before `advance`), in the order of their
## events; if the ledger keys of the ticks do not match the grants taken (a grant that was never
## published, a restored state), the callouts show their labels alone.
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
## The most `flow_granted` events kept between two states: more drop the oldest, whose callout then
## shows its label alone. A frame of the race screen holds a few.
const MAX_WAITING_GRANTS: int = 64

var _capacity: int = 3
var _seconds: float = 1.2
var _local_slot: int = 0
var _race_id: int = UNKNOWN
var _kinds: PackedInt32Array = PackedInt32Array()
var _amounts: PackedInt32Array = PackedInt32Array()
var _left: PackedFloat64Array = PackedFloat64Array()
var _serials: PackedInt64Array = PackedInt64Array()
var _next_serial: int = 1
## The ids of the rail transfers of the course, as keys.
var _transfer_ids: Dictionary = {}
## The `flow_granted` events of the local racer since the last state, in their order: the tick and
## the FLOW of each; and how many of them were dropped before the first one kept.
var _grant_ticks: PackedInt64Array = PackedInt64Array()
var _grant_amounts: PackedInt32Array = PackedInt32Array()
var _grants_dropped: int = 0
## The keys of the ledger of the local racer that belong to events taken before the last state.
var _ledger_seen: int = 0
## The callouts that wait for the state of their tick: the kind, the tick, and the id of the event
## (for GOLD STEP the number of its `powerstep_qualified` among those of its tick).
var _waiting_kinds: PackedInt32Array = PackedInt32Array()
var _waiting_ticks: PackedInt64Array = PackedInt64Array()
var _waiting_ids: PackedInt64Array = PackedInt64Array()
## The newest tick of a kept event; the tick of the last `powerstep_qualified` and how many of the
## local racer that tick had.
var _newest_tick: int = UNKNOWN
var _step_tick: int = UNKNOWN
var _step_count: int = 0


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
	_forget_waiting()
	_ledger_seen = 0
	_step_tick = UNKNOWN
	_step_count = 0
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


## The action of the reward key (`SkillActionId.action`) of the grant of a kind of callout: the
## action codes of the sources (docs/FLOW_SYSTEM.md sections 14 to 16 and 20); -1 for no kind.
static func action_code_of(kind: int) -> int:
	match kind:
		Kind.PERFECT_DODGE:
			return SkillOpportunity.ACTION_CODES[SkillOpportunity.Action.DODGE]
		Kind.PERFECT_SLIDE:
			return SkillOpportunity.ACTION_CODES[SkillOpportunity.Action.SLIDE]
		Kind.TRICK:
			return LaunchOpportunity.TRICK_ACTION_CODE
		Kind.CLEAN_LANDING:
			return LaunchOpportunity.LANDING_ACTION_CODE
		Kind.GOLD_STEP:
			return SkillOpportunity.POWERSTEP_ACTION_CODE
		Kind.GRIND:
			return GrindRail.ACTION_CODE
		Kind.RAIL_TRANSFER, Kind.ROUTE_TRANSITION:
			return RailTransfer.ACTION_CODE
	return -1


## Takes a confirmed event of the race: a `flow_granted` or a callout event of the local racer
## waits for the state of its tick (`update`).
func observe_event(event: RaceEvent) -> void:
	if event == null or event.race_id != _race_id or event.actor_slot != _local_slot:
		return
	if event.type == RaceEvents.FLOW_GRANTED:
		if _grant_ticks.size() >= MAX_WAITING_GRANTS:
			_grant_ticks.remove_at(0)
			_grant_amounts.remove_at(0)
			_grants_dropped += 1
		_grant_ticks.append(event.tick)
		_grant_amounts.append(maxi(0, roundi(event.magnitude)))
		_newest_tick = maxi(_newest_tick, event.tick)
		return
	var number: int = 0
	if event.type == RaceEvents.POWERSTEP_QUALIFIED:
		if event.tick != _step_tick:
			_step_tick = event.tick
			_step_count = 0
		number = _step_count
		_step_count += 1
	var kind: int = kind_of(event, _transfer_ids)
	if kind < 0:
		return
	if _waiting_kinds.size() >= _capacity:
		# It would push out the oldest when shown.
		_waiting_kinds.remove_at(0)
		_waiting_ticks.remove_at(0)
		_waiting_ids.remove_at(0)
	_waiting_kinds.append(kind)
	_waiting_ticks.append(event.tick)
	_waiting_ids.append(number if kind == Kind.GOLD_STEP else roundi(event.magnitude))
	_newest_tick = maxi(_newest_tick, event.tick)


## A state copy of the race after the ticks of the events taken (the race screen hands the state of
## the frame after the driver has published its ticks): the waiting callouts take the FLOW of their
## own grants from the ledger of the local racer and are shown, in the order of their events. A
## state of another race, or of a tick not after every event taken, changes nothing.
func update(state: RaceState) -> void:
	if state == null or state.race_id != _race_id or _newest_tick == UNKNOWN:
		return
	if state.tick <= _newest_tick:
		return
	var racer: RacerState = state.racer_of_slot(_local_slot)
	var keys: PackedInt64Array = (racer.flow.ledger_keys if racer != null
			else PackedInt64Array())
	# The keys of the grants taken since the last state: exactly the new keys of the ledger.
	var first: int = _ledger_seen + _grants_dropped
	var matched: bool = keys.size() - first == _grant_ticks.size()
	var shown: bool = not _waiting_kinds.is_empty()
	for index: int in _waiting_kinds.size():
		var amount: int = _amount_of(index, keys, first) if matched else 0
		_kinds.insert(0, _waiting_kinds[index])
		_amounts.insert(0, amount)
		_left.insert(0, _seconds)
		_serials.insert(0, _next_serial)
		_next_serial += 1
	_ledger_seen = keys.size()
	_forget_waiting()
	if shown:
		_trim()
		callouts_changed.emit()


## The callouts that wait for the state of their tick (`update`).
func get_waiting_count() -> int:
	return _waiting_kinds.size()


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


## The FLOW paid by the own grant of the callout at `index`; 0 if it paid nothing.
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


## The FLOW of the own grant of the waiting callout at `index`: the kept grant of its tick whose
## ledger key (`keys[first + grant]`) has the action of its kind and its id, or for GOLD STEP the
## one of the Powerstep action as many before it in the tick; 0 without one.
func _amount_of(index: int, keys: PackedInt64Array, first: int) -> int:
	var kind: int = _waiting_kinds[index]
	var tick: int = _waiting_ticks[index]
	var wanted: int = _waiting_ids[index]
	var action: int = action_code_of(kind)
	var before: int = 0
	for grant: int in _grant_ticks.size():
		if _grant_ticks[grant] != tick:
			continue
		var id: SkillActionId = SkillActionId.from_key(keys[first + grant])
		if id == null or id.action != action:
			continue
		if kind != Kind.GOLD_STEP:
			if id.opportunity_id == wanted:
				return _grant_amounts[grant]
		elif before == wanted:
			return _grant_amounts[grant]
		else:
			before += 1
	return 0


func _forget_waiting() -> void:
	_grant_ticks.clear()
	_grant_amounts.clear()
	_grants_dropped = 0
	_waiting_kinds.clear()
	_waiting_ticks.clear()
	_waiting_ids.clear()
	_newest_tick = UNKNOWN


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
