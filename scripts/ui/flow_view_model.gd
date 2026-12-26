class_name FlowViewModel
extends RefCounted
## The view model of the FLOW panel (08 section 5, bottom left: "segmented cyan-to-purple meter,
## combo xN, real value and readiness text, gold accent at full Overdrive. One meter only"; 01
## "HUD and audiovisual feedback"). It takes the FLOW of the local racer from copies of the race
## state (`RaceState`, as `SimulationDriver` keeps them) and from confirmed events
## (`RaceEventBus.event_confirmed`). It holds no node and writes no state (layer rule R6).
##
## Each group of values has a signal that is emitted only when a value of the group changed, so
## that the panel assigns a text only then and never per frame (09: the HUD is updated "on
## relevant events, not by recreating nodes every frame"):
## - `meter_changed`: the empty state, the value, the lit segments and the full meter;
## - `status_changed`: READY, OVERDRIVE READY, or a running boost or Overdrive;
## - `combo_changed`: the combo count and its tier.
##
## The panel shows its empty state (the title and unlit segments, no number) until the first
## grant of the race: a confirmed `flow_granted` event of the local racer, or a state copy that
## holds FLOW, a combo or a running boost. It never shows a value that the state does not hold
## (MASTER section 10: "Use actual host-confirmed race state, not the example numbers").

signal meter_changed
signal status_changed
signal combo_changed

## The readiness line. A running boost or Overdrive is shown instead of the readiness.
enum Status { NONE, READY, OVERDRIVE_READY, BOOST, OVERDRIVE }

## The value of a group before the first update of a race: every real value differs from it.
const UNKNOWN: int = -2
## The text key of each `Status`, in the order of the enum; NONE shows no text.
const STATUS_KEYS: Array[StringName] = [
	&"", &"HUD_FLOW_READY", &"HUD_FLOW_OVERDRIVE_READY", &"HUD_FLOW_BOOST", &"HUD_FLOW_OVERDRIVE",
]

var _meter_max: int = 100
var _boost_threshold: int = 40
var _overdrive_threshold: int = 100
var _tier_starts: PackedInt32Array = PackedInt32Array([0])
var _tier_cap: int = 1
var _segment_count: int = 10
var _local_slot: int = 0
var _race_id: int = UNKNOWN

var _granted: bool = false
var _meter_known: bool = false
var _empty: bool = true
var _meter: int = 0
var _status: Status = Status.NONE
var _status_known: bool = false
var _combo: int = UNKNOWN


func _init() -> void:
	configure(FlowConfig.new(), 10)


## The FLOW tunables of the race (thresholds, meter size, combo tiers) and the number of
## segments of the meter (`flow_segments` of the theme).
func configure(flow: FlowConfig, segment_count: int) -> void:
	_meter_max = maxi(1, flow.meter_max_flow)
	_boost_threshold = flow.boost_threshold_flow
	_overdrive_threshold = flow.overdrive_threshold_flow
	_tier_starts = flow.combo_tier_starts.duplicate()
	_tier_cap = flow.combo_multiplier_cap
	_segment_count = maxi(1, segment_count)


## Forgets the race before: the panel shows its empty state, and the next `update` emits every
## signal once. Events of another race than `race_id` or of another racer are ignored.
func begin_race(local_slot: int, race_id: int) -> void:
	_local_slot = local_slot
	_race_id = race_id
	_granted = false
	_meter_known = false
	_empty = true
	_meter = 0
	_status_known = false
	_status = Status.NONE
	_combo = UNKNOWN


## Takes the FLOW of the local racer from a state copy. Emits the signal of each group whose
## values changed.
func update(state: RaceState) -> void:
	if state == null:
		return
	var racer: RacerState = state.racer_of_slot(_local_slot)
	var meter: int = 0
	var combo: int = 0
	var kind: BoostState.Kind = BoostState.Kind.NONE
	if racer != null:
		meter = racer.flow.meter
		combo = racer.flow.combo_count
		kind = racer.flow.boost.kind
	if meter > 0 or combo > 0 or kind != BoostState.Kind.NONE:
		_granted = true
	var empty: bool = not _granted
	var status: Status = status_of(meter, kind, _boost_threshold, _overdrive_threshold)
	var meter_moved: bool = not _meter_known or empty != _empty or meter != _meter
	var status_moved: bool = not _status_known or status != _status
	var combo_moved: bool = combo != _combo
	# Every value of the state first, then the signals: a listener sees one consistent state.
	_meter_known = true
	_empty = empty
	_meter = meter
	_status_known = true
	_status = status
	_combo = combo
	if meter_moved:
		meter_changed.emit()
	if status_moved:
		status_changed.emit()
	if combo_moved:
		combo_changed.emit()


## Takes a confirmed event: the first `flow_granted` of the local racer ends the empty state at
## the next `update`, also if the FLOW was spent again before the frame was drawn.
func observe_event(event: RaceEvent) -> void:
	if event == null or event.race_id != _race_id or event.actor_slot != _local_slot:
		return
	if event.type == RaceEvents.FLOW_GRANTED:
		_granted = true


## The readiness of a meter and a boost kind: a running boost or Overdrive first, then OVERDRIVE
## READY from `overdrive_threshold` on, READY from `boost_threshold` on.
static func status_of(meter: int, kind: BoostState.Kind, boost_threshold: int,
		overdrive_threshold: int) -> Status:
	if kind == BoostState.Kind.OVERDRIVE:
		return Status.OVERDRIVE
	if kind == BoostState.Kind.BOOST:
		return Status.BOOST
	if meter >= overdrive_threshold:
		return Status.OVERDRIVE_READY
	if meter >= boost_threshold:
		return Status.READY
	return Status.NONE


## The combo multiplier of the next qualifying event at this combo: the entries of
## `combo_tier_starts` at or below it, at least 1 and at most the cap (the rule of
## `FlowEconomy.tier_multiplier`; docs/FLOW_SYSTEM.md section 2).
static func tier_of(combo: int, tier_starts: PackedInt32Array, tier_cap: int) -> int:
	var tier: int = 0
	for start: int in tier_starts:
		if combo >= start:
			tier += 1
	return clampi(tier, 1, maxi(1, tier_cap))


## The segments that a value lights: one per whole share of the meter, never more than the value
## holds (39 of 100 on 10 segments lights 3).
static func lit_of(meter: int, meter_max: int, segment_count: int) -> int:
	@warning_ignore("integer_division")
	var lit: int = meter * segment_count / maxi(1, meter_max)
	return clampi(lit, 0, segment_count)


## True while the panel shows its empty state.
func is_empty() -> bool:
	return _empty


## The FLOW value of the local racer; null in the empty state.
func get_value() -> Variant:
	return null if _empty else _meter


## "64 / 100"; empty in the empty state.
func get_value_text() -> String:
	if _empty:
		return ""
	return UiText.format(&"HUD_FLOW_VALUE", {"value": _meter, "max": _meter_max})


func get_segment_count() -> int:
	return _segment_count


## The lit segments: 0 in the empty state.
func get_lit_segments() -> int:
	return 0 if _empty else lit_of(_meter, _meter_max, _segment_count)


## The segments that the boost threshold fills (4 of 10 at 40 of 100): the meter marks the
## boundary after them.
func get_threshold_segments() -> int:
	return lit_of(_boost_threshold, _meter_max, _segment_count)


## True if both thresholds lie on a boundary between segments, so that READY and OVERDRIVE
## READY appear exactly when a segment lights (docs/VISUAL_REFERENCE_MAP.md section 5 item 8).
func segments_fit_thresholds() -> bool:
	return (_boost_threshold * _segment_count % _meter_max == 0
			and _overdrive_threshold * _segment_count % _meter_max == 0)


## True at a full meter (the gold accent of 08 section 5).
func is_full() -> bool:
	return not _empty and _meter >= _overdrive_threshold


func get_status() -> Status:
	return _status


func get_status_text() -> String:
	var key: StringName = STATUS_KEYS[_status]
	return "" if key == &"" else UiText.text(key)


## The combo count: qualifying events since the combo started.
func get_combo_count() -> int:
	return maxi(0, _combo)


## The tier of the combo: the multiplier of its next qualifying event.
func get_tier() -> int:
	return tier_of(get_combo_count(), _tier_starts, _tier_cap)


## "COMBO 4"; empty without a combo.
func get_combo_text() -> String:
	if get_combo_count() == 0:
		return ""
	return UiText.format(&"HUD_FLOW_COMBO", {"count": get_combo_count()})


## The tier beside the title, "×2"; empty without a combo.
func get_tier_text() -> String:
	if get_combo_count() == 0:
		return ""
	return UiText.format(&"HUD_FLOW_TIER", {"tier": get_tier()})


func get_local_slot() -> int:
	return _local_slot
