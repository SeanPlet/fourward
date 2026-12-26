class_name AudioCueRouter
extends RefCounted
## Which cue answers what (task 02-flow-audio-cues; TD-056; docs/FLOW_SYSTEM.md, the events of
## Phase 02). It reads confirmed events of the local racer and copies of the race state and writes
## no state (layer rule R6). A cue comes only from a fact that the simulation confirmed: a refused
## grant publishes no event and plays nothing, and an event whose id is not above the last one it
## took (a repeat) plays nothing. Nothing here reaches an input: the cue of a press comes after
## the tick that confirmed it, so no cue can set the timing of an input (MASTER section 13).
##
## The cues and the confirmed facts of the local racer that play them:
## - `perfect_dodge`, `perfect_slide`, `trick`, `clean_landing`: `perfect_action` with the tag
##   `perfect_dodge`, `perfect_slide`, `trick` or `perfect_landing`;
## - `powerstep`, `hyperstep`, `gold_step`: `powerstep_qualified` with that tag (tiers 1 to 3);
## - `cashout`: `powerstep_cashout`;
## - `combo_tier` at tier N: `combo_changed` with the tag `step` that raises the tier of the
##   combo to N (tier 0 is no combo; tier 1 begins at combo 1);
## - `boost`, `overdrive`: `boost_started`, `overdrive_started`;
## - `hit`: `hit`;
## - `ready`, `overdrive_ready`: a state copy whose readiness (`FlowViewModel.status_of`) became
##   READY (not from OVERDRIVE READY) or OVERDRIVE READY.

## One cue to play: the key of its cue and its combo tier (0 for every cue but the combo cue).
class Play:
	extends RefCounted
	var cue_id: StringName = &""
	var tier: int = 0

	func _init(id: StringName, combo_tier: int = 0) -> void:
		cue_id = id
		tier = combo_tier


const NO_EVENT: int = -1
const TAG_STEP: StringName = &"step"
const ACTION_CUES: Dictionary[StringName, StringName] = {
	&"perfect_dodge": &"perfect_dodge", &"perfect_slide": &"perfect_slide", &"trick": &"trick",
	&"perfect_landing": &"clean_landing",
}
const POWERSTEP_CUES: Dictionary[StringName, StringName] = {
	&"powerstep": &"powerstep", &"hyperstep": &"hyperstep", &"gold_step": &"gold_step",
}

var _local_slot: int = 0
var _race_id: int = -2
var _last_event_id: int = NO_EVENT
var _combo: int = 0
var _status_known: bool = false
var _status: FlowViewModel.Status = FlowViewModel.Status.NONE
var _boost_threshold: int = 40
var _overdrive_threshold: int = 100
var _tier_starts: PackedInt32Array = PackedInt32Array([0])
var _tier_cap: int = 1
var _tier_count: int = 1


## The FLOW tunables of the race and the number of combo tiers that have a pitch.
func configure(flow: FlowConfig, combo_tiers: int) -> void:
	_boost_threshold = flow.boost_threshold_flow
	_overdrive_threshold = flow.overdrive_threshold_flow
	_tier_starts = flow.combo_tier_starts.duplicate()
	_tier_cap = flow.combo_multiplier_cap
	_tier_count = maxi(1, combo_tiers)


## Forgets the race before. Events of another race or another racer are ignored.
func begin_race(local_slot: int, race_id: int) -> void:
	_local_slot = local_slot
	_race_id = race_id
	_last_event_id = NO_EVENT
	_combo = 0
	_status_known = false
	_status = FlowViewModel.Status.NONE


## The cue of a confirmed event, or null.
func play_for_event(event: RaceEvent) -> Play:
	if event == null or event.validity != RaceEvent.Validity.CONFIRMED:
		return null
	if event.race_id != _race_id or event.actor_slot != _local_slot:
		return null
	if event.event_id <= _last_event_id:
		return null
	_last_event_id = event.event_id
	var tag: StringName = event.context_tags[0] if not event.context_tags.is_empty() else &""
	match event.type:
		RaceEvents.PERFECT_ACTION:
			return Play.new(ACTION_CUES[tag]) if ACTION_CUES.has(tag) else null
		RaceEvents.POWERSTEP_QUALIFIED:
			return Play.new(POWERSTEP_CUES[tag]) if POWERSTEP_CUES.has(tag) else null
		RaceEvents.POWERSTEP_CASHOUT:
			return Play.new(&"cashout")
		RaceEvents.BOOST_STARTED:
			return Play.new(&"boost")
		RaceEvents.OVERDRIVE_STARTED:
			return Play.new(&"overdrive")
		RaceEvents.HIT:
			return Play.new(&"hit")
		RaceEvents.COMBO_CHANGED:
			var before: int = tier_level(_combo)
			_combo = maxi(0, roundi(event.magnitude))
			var after: int = tier_level(_combo)
			if tag == TAG_STEP and after > before:
				return Play.new(AudioCueSet.COMBO_CUE, after)
			return null
		RaceEvents.COMBO_EXPIRED:
			_combo = 0
			return null
	return null


## The readiness cue of a state copy, or null. The first copy of a race is taken as it is.
func play_for_state(state: RaceState) -> Play:
	if state == null or state.race_id != _race_id:
		return null
	var racer: RacerState = state.racer_of_slot(_local_slot)
	if racer == null:
		return null
	var status: FlowViewModel.Status = FlowViewModel.status_of(racer.flow.meter,
			racer.flow.boost.kind, _boost_threshold, _overdrive_threshold)
	if not _status_known:
		_status_known = true
		_status = status
		return null
	if status == _status:
		return null
	var before: FlowViewModel.Status = _status
	_status = status
	if status == FlowViewModel.Status.OVERDRIVE_READY:
		return Play.new(&"overdrive_ready")
	if status == FlowViewModel.Status.READY and before != FlowViewModel.Status.OVERDRIVE_READY:
		return Play.new(&"ready")
	return null


## The tier of a combo: 0 without a combo, else the multiplier of its next qualifying event
## (`FlowViewModel.tier_of`), at most the number of tiers that have a pitch.
func tier_level(combo: int) -> int:
	if combo <= 0:
		return 0
	return mini(FlowViewModel.tier_of(combo, _tier_starts, _tier_cap), _tier_count)


## The combo of the local racer as the confirmed events gave it.
func get_combo() -> int:
	return _combo
