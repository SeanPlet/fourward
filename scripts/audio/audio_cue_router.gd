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
## Since task 03-traversal-audio-cues (TD-065; docs/FLOW_SYSTEM.md sections 20 and 21):
## - `grind_start` and the start of the loop `grind_loop`: `grind_started` with the tag `jump` or
##   `route`; `grind_started` with the tag `transfer` keeps the loop (it starts it only if none
##   plays) and plays no one-shot;
## - the loop stops (while the racer grinds by the events) at `grind_ended` with the tag
##   `completed` (the exit), `hop`, `minor` or `major`, not `transfer`; at `fell`, `hit` and
##   `finished` of the local racer; at `race_ended` of the race; and at a state copy in which the
##   local racer is not in the mode `GRINDING` (`loop_for_state`); a copy in which it grinds renews
##   the hold of the loop;
## - `rail_transfer`: `perfect_action` with the tag `route_transition` whose id (the magnitude) is a
##   rail transfer that the local racer started in this race (`transfer_started`);
##   `route_transition`: the same tag with any other id, the technical connector of a route;
## - `draft_start`: `draft_started`.
## A `perfect_action` with the tag `rail_grind` plays no cue: the task names none for it.

## What a cue does to the grind loop.
enum Loop { KEEP, START, STOP, RENEW }

## One cue to play: the key of its cue (&"" for none) and its combo tier (0 for every cue but the
## combo cue), and what it does to the grind loop (`Loop`; `KEEP` for every cue of Phase 02).
class Play:
	extends RefCounted
	var cue_id: StringName = &""
	var tier: int = 0
	var loop_change: int = 0

	func _init(id: StringName, combo_tier: int = 0, change: int = 0) -> void:
		cue_id = id
		tier = combo_tier
		loop_change = change


const NO_EVENT: int = -1
const TAG_STEP: StringName = &"step"
## The tags of the rail events of task 03-rail-grinding (RaceEvents) that the loop reads.
const TAG_TRANSFER: StringName = &"transfer"
const TAG_ROUTE_TRANSITION: StringName = &"route_transition"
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
var _grinding: bool = false
var _transfer_ids: Dictionary[int, bool] = {}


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
	_grinding = false
	_transfer_ids.clear()


## The cue of a confirmed event, or null.
func play_for_event(event: RaceEvent) -> Play:
	if event == null or event.validity != RaceEvent.Validity.CONFIRMED:
		return null
	if event.race_id != _race_id:
		return null
	# The end of the race has no actor: it ends the grind of the local racer.
	if event.type == RaceEvents.RACE_ENDED:
		if event.event_id <= _last_event_id:
			return null
		_last_event_id = event.event_id
		return _end_grind()
	if event.actor_slot != _local_slot:
		return null
	if event.event_id <= _last_event_id:
		return null
	_last_event_id = event.event_id
	var tag: StringName = event.context_tags[0] if not event.context_tags.is_empty() else &""
	match event.type:
		RaceEvents.PERFECT_ACTION:
			if tag == TAG_ROUTE_TRANSITION:
				return Play.new(AudioCueSet.RAIL_TRANSFER_CUE
						if _transfer_ids.has(roundi(event.magnitude))
						else AudioCueSet.ROUTE_TRANSITION_CUE)
			return Play.new(ACTION_CUES[tag]) if ACTION_CUES.has(tag) else null
		RaceEvents.TRANSFER_STARTED:
			_transfer_ids[roundi(event.magnitude)] = true
			return null
		RaceEvents.GRIND_STARTED:
			_grinding = true
			if tag == TAG_TRANSFER:
				return Play.new(&"", 0, Loop.START)
			return Play.new(AudioCueSet.GRIND_START_CUE, 0, Loop.START)
		RaceEvents.GRIND_ENDED:
			return null if tag == TAG_TRANSFER else _end_grind()
		RaceEvents.FELL, RaceEvents.FINISHED:
			return _end_grind()
		RaceEvents.DRAFT_STARTED:
			return Play.new(AudioCueSet.DRAFT_START_CUE)
		RaceEvents.POWERSTEP_QUALIFIED:
			return Play.new(POWERSTEP_CUES[tag]) if POWERSTEP_CUES.has(tag) else null
		RaceEvents.POWERSTEP_CASHOUT:
			return Play.new(&"cashout")
		RaceEvents.BOOST_STARTED:
			return Play.new(&"boost")
		RaceEvents.OVERDRIVE_STARTED:
			return Play.new(&"overdrive")
		RaceEvents.HIT:
			var change: int = Loop.STOP if _grinding else Loop.KEEP
			_grinding = false
			return Play.new(&"hit", 0, change)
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


## What a state copy does to the grind loop: `RENEW` while the racer grinds by the events and the
## copy shows it in the mode `GRINDING`; `STOP` (and the grind is over) if the copy shows it off its
## rail; else `KEEP`. A copy never starts a loop: only a confirmed `grind_started` does.
func loop_for_state(state: RaceState) -> Loop:
	if not _grinding or state == null or state.race_id != _race_id:
		return Loop.KEEP
	var racer: RacerState = state.racer_of_slot(_local_slot)
	if racer == null:
		return Loop.KEEP
	if racer.motion.mode == MotionState.Mode.GRINDING:
		return Loop.RENEW
	_grinding = false
	return Loop.STOP


## Whether the local racer grinds, as the confirmed events and the state copies gave it.
func is_grinding() -> bool:
	return _grinding


## The rail transfers that the local racer started in this race, by id.
func transfer_ids() -> PackedInt32Array:
	var ids: PackedInt32Array = PackedInt32Array()
	for id: int in _transfer_ids:
		ids.append(id)
	return ids


## The end of a grind: the loop stops if the racer grinds by the events.
func _end_grind() -> Play:
	if not _grinding:
		return null
	_grinding = false
	return Play.new(&"", 0, Loop.STOP)
