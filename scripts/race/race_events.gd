class_name RaceEvents
extends RefCounted
## The event catalogue (docs/TECHNICAL_PLAN.md TD-033, TD-047): the values of `RaceEvent.type`
## and the tags of their `context_tags`, as data of the simulation layer. The catalogue of 07 is
## completed in Phase 09; a later phase appends its types and never renames one, because logs
## and commentary rules hold these keys.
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
## The types of Phase 02 (task 02-flow-meter-boost; docs/FLOW_SYSTEM.md), each with the actor:
## - `flow_granted`: a grant was accepted; `magnitude` is the FLOW paid (0 at a full meter); one
##   tag, the reason: `paid`, `shared`, `capped` or `meter_full`.
## - `combo_changed`: `magnitude` is the combo after the change; one tag: `step`, a crash
##   (`minor`, `major`, `fall`), `overdrive` or `finished`.
## - `combo_expired`: the grace ran out; `magnitude` is the combo that expired; tag `expired`.
## - `boost_started`, `overdrive_started`: `magnitude` is the FLOW spent; tag `boost` or
##   `overdrive`.
## - `boost_ended`, `overdrive_ended`: `magnitude` 0; one tag: `expired`, a crash or `finished`.
## - `flow_lost`: a crash took FLOW; `magnitude` is the FLOW lost; one tag of `minor`, `major`
##   and `fall`.
## The type of task 02-perfect-dodge-slide (docs/FLOW_SYSTEM.md section 14), with the actor:
## - `perfect_action`: the grant of a perfect action was accepted in this tick, its clearance
##   tick; `magnitude` is the id of the skill opportunity; one tag, its kind: `perfect_dodge` or
##   `perfect_slide` (since task 02-trick-landing also `trick` and `perfect_landing`, in the tick
##   of the landing). The `flow_granted` of the same grant carries the FLOW paid.
## The types of task 02-powerstep-chain (docs/FLOW_SYSTEM.md section 15), with the actor:
## - `skid_started`: a lane change on the ground started with E held; `magnitude` is the lane
##   that it changes into; one tag: `pressed`, or `queued` (its first move is in the next tick).
## - `powerstep_qualified`: a transition qualified; `magnitude` is the charge after it, the tier
##   of a release now; one tag, the tier: `powerstep`, `hyperstep` or `gold_step`.
## - `powerstep_cashout`: a release of E cashed out a chain; `magnitude` is the tier; two tags:
##   `mini_turbo` or `flow_only`, then the tier. The multiplier and the ticks of the mini-turbo
##   are those of the tier (`FlowEconomy.turbo_multiplier`, `turbo_ticks`) and stand in its
##   record of the skill log; a `flow_only` cashout has the `flow_granted` of its FLOW.
## - `chain_expired`: a chain and its charge were discarded; `magnitude` is the charge; one tag:
##   `gap`, a crash (`minor`, `major`, `fall`), `finished`, or `lockout` or `mini_turbo_active`
##   (a release that was refused consumed it).
## - `mini_turbo_ended`: `magnitude` is the tier; one tag: `expired`, a crash or `finished`.
## The types of task 02-trick-landing (docs/FLOW_SYSTEM.md section 16), with the actor; the grants
## of a trick and of a perfect landing are `perfect_action` events with the tag `trick` or
## `perfect_landing` and the id of the trick or of the landing surface as `magnitude`:
## - `skill_missed`: a JUMP_CONTEXT press of an open launch came outside both of its windows;
##   `magnitude` is the id of the opportunity whose window it missed; one tag: `trick` (it came up
##   to the end of the trick window) or `perfect_landing` (after it).
## - `landing_penalty`: a racer came down on the eligible landing surface of a launch without a
##   perfect landing and lost speed (`FlowConfig.landing_penalty_speed_factor`); `magnitude` is
##   the id of the landing surface; one tag: `no_press`, or `outside_window` if a press came
##   before the landing window.
## The types of task 03-rail-grinding (docs/FLOW_SYSTEM.md section 20; TD-058), with the actor; the
## grants of a rail grind and of a perfect route transition are `perfect_action` events with the
## tag `rail_grind` or `route_transition` and the id of the rail, or of the rail transfer or the
## technical connector, as `magnitude`:
## - `transfer_started`: a lane press inside the window of a rail transfer started the move to the
##   neighbouring rail; `magnitude` is the id of the transfer; one tag: `left` or `right`.
## - `grind_ended`: the racer left a rail; `magnitude` is the id of the rail; one tag: `completed`
##   (at the designated end), `hop`, `transfer`, or the hit that knocked it off, `minor` or `major`.
## - `grind_started`: the racer came on to a rail; `magnitude` is the id of the rail; one tag:
##   `jump` (it snapped on from the air), `route` (from the ground) or `transfer` (a rail
##   transfer brought it there).
## The types of task 03-slipstream (docs/FLOW_SYSTEM.md section 21; TD-059), with the actor, the
## racer that drafts; `magnitude` is the FLOW points of its open encounter. Each point of a draft
## is a `flow_granted` event with two tags: its reason (`paid` or `meter_full`), then `draft`.
## - `draft_started`: the racer has drafted a rival for the delay without a break and earns from
##   the next tick on; one tag: `started`.
## - `draft_ended`: a draft that had started earns no more; one tag: `capped` (the encounter holds
##   its cap), `out_of_range`, `other_route`, `other_level`, `wall` or `finished`.

const RACE_STARTED: StringName = &"race_started"
const CHECKPOINT_PASSED: StringName = &"checkpoint_passed"
const HIT: StringName = &"hit"
const FELL: StringName = &"fell"
const RECOVERED: StringName = &"recovered"
const FINISHED: StringName = &"finished"
const RACE_ENDED: StringName = &"race_ended"
const FLOW_GRANTED: StringName = &"flow_granted"
const COMBO_CHANGED: StringName = &"combo_changed"
const COMBO_EXPIRED: StringName = &"combo_expired"
const BOOST_STARTED: StringName = &"boost_started"
const BOOST_ENDED: StringName = &"boost_ended"
const OVERDRIVE_STARTED: StringName = &"overdrive_started"
const OVERDRIVE_ENDED: StringName = &"overdrive_ended"
const FLOW_LOST: StringName = &"flow_lost"
const PERFECT_ACTION: StringName = &"perfect_action"
const SKID_STARTED: StringName = &"skid_started"
const POWERSTEP_QUALIFIED: StringName = &"powerstep_qualified"
const POWERSTEP_CASHOUT: StringName = &"powerstep_cashout"
const CHAIN_EXPIRED: StringName = &"chain_expired"
const MINI_TURBO_ENDED: StringName = &"mini_turbo_ended"
const SKILL_MISSED: StringName = &"skill_missed"
const LANDING_PENALTY: StringName = &"landing_penalty"
const TRANSFER_STARTED: StringName = &"transfer_started"
const GRIND_ENDED: StringName = &"grind_ended"
const GRIND_STARTED: StringName = &"grind_started"
const DRAFT_STARTED: StringName = &"draft_started"
const DRAFT_ENDED: StringName = &"draft_ended"
## Every type, in the order in which the events of one tick are published: the seven of Phase
## 01, then the sixteen of Phase 02, then the three of task 03-rail-grinding, which stand in the
## order in which they happen in a tick: a completed rail transfer is the `grind_ended` of the
## rail that the racer left and then the `grind_started` of the rail that it came on to; then the
## two of task 03-slipstream. Inside one type the events follow the racer slot, and the events of
## one racer the order in which they happened; `finished` follows the finish order.
const ORDER: Array[StringName] = [
	RACE_STARTED, CHECKPOINT_PASSED, HIT, FELL, RECOVERED, FINISHED, RACE_ENDED,
	FLOW_GRANTED, COMBO_CHANGED, COMBO_EXPIRED, BOOST_STARTED, BOOST_ENDED, OVERDRIVE_STARTED,
	OVERDRIVE_ENDED, FLOW_LOST, PERFECT_ACTION, SKID_STARTED, POWERSTEP_QUALIFIED,
	POWERSTEP_CASHOUT, CHAIN_EXPIRED, MINI_TURBO_ENDED, SKILL_MISSED, LANDING_PENALTY,
	TRANSFER_STARTED, GRIND_ENDED, GRIND_STARTED, DRAFT_STARTED, DRAFT_ENDED,
]
## The type of each `FlowChange.Kind`, in the order of that enum.
const FLOW_TYPES: Array[StringName] = [
	FLOW_GRANTED, COMBO_CHANGED, COMBO_EXPIRED, BOOST_STARTED, BOOST_ENDED, OVERDRIVE_STARTED,
	OVERDRIVE_ENDED, FLOW_LOST, PERFECT_ACTION, SKID_STARTED, POWERSTEP_QUALIFIED,
	POWERSTEP_CASHOUT, CHAIN_EXPIRED, MINI_TURBO_ENDED, SKILL_MISSED, LANDING_PENALTY,
	TRANSFER_STARTED, GRIND_ENDED, GRIND_STARTED, DRAFT_STARTED, DRAFT_ENDED,
]

const TAG_MINOR: StringName = &"minor"
const TAG_MAJOR: StringName = &"major"
const TAG_FALL: StringName = &"fall"
const TAG_ALL_FINISHED: StringName = &"all_finished"
const TAG_TIME_LIMIT: StringName = &"time_limit"


## The place of a type in `ORDER`, or -1 for a type that the catalogue does not hold.
static func order_of(type: StringName) -> int:
	return ORDER.find(type)
