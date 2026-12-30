class_name FlowChange
extends RefCounted
## One change of the FLOW state of a racer in the current tick, which the race publishes as an
## event (`RaceEvents`, docs/ARCHITECTURE.md section 4.16). `FlowEconomy` lists them in the
## order in which they happen, and `SkillActionValidator` its accepted perfect actions; the race
## sorts them by the order of the catalogue.

## The kinds in the order of their event types in `RaceEvents.ORDER`. Appended to, never
## renumbered.
enum Kind {
	GRANTED, COMBO_CHANGED, COMBO_EXPIRED, BOOST_STARTED, BOOST_ENDED, OVERDRIVE_STARTED,
	OVERDRIVE_ENDED, FLOW_LOST, PERFECT_ACTION, SKID_STARTED, POWERSTEP_QUALIFIED,
	POWERSTEP_CASHOUT, CHAIN_EXPIRED, MINI_TURBO_ENDED, SKILL_MISSED, LANDING_PENALTY,
	TRANSFER_STARTED, GRIND_ENDED, GRIND_STARTED, DRAFT_STARTED, DRAFT_ENDED,
}

var kind: Kind = Kind.GRANTED
## `GRANTED`: the FLOW paid. `COMBO_CHANGED`: the combo after the change. `COMBO_EXPIRED`: the
## combo that expired. `BOOST_STARTED`, `OVERDRIVE_STARTED`: the FLOW spent. `FLOW_LOST`: the
## FLOW that a crash removed. The two ends: 0. `PERFECT_ACTION`: the id of the opportunity.
## `SKID_STARTED`: the lane that the skid changes into. `POWERSTEP_QUALIFIED`: the charge after
## the transition. `POWERSTEP_CASHOUT`: the tier cashed out. `CHAIN_EXPIRED`: the charge that was
## discarded. `MINI_TURBO_ENDED`: the tier of the mini-turbo that ended. `SKILL_MISSED`: the id of
## the opportunity whose window a press missed (the trick or the landing of a launch).
## `LANDING_PENALTY`: the id of the eligible landing surface. `GRIND_STARTED`, `GRIND_ENDED`: the
## id of the rail. `TRANSFER_STARTED`: the id of the rail transfer. `DRAFT_STARTED`,
## `DRAFT_ENDED`: the points of the open encounter of the racer.
var amount: int = 0
## Why: a reason of `SkillLog` (for a grant its `REASON_` value; for a crash its recovery; for
## an end `expired`, a crash recovery or `finished`; for a combo change `step`, a crash
## recovery, `overdrive` or `finished`). `PERFECT_ACTION`: its kind, `perfect_dodge`,
## `perfect_slide`, `trick` or `perfect_landing`. `SKID_STARTED`: `pressed` or `queued`.
## `POWERSTEP_QUALIFIED`: the tag of the tier. `POWERSTEP_CASHOUT`: `mini_turbo` or `flow_only`.
## `CHAIN_EXPIRED`: `gap`, a crash recovery, `finished`, or the refusal of the release that
## consumed it. `SKILL_MISSED`: the window that the press missed, `trick` or `perfect_landing`.
## `LANDING_PENALTY`: `no_press`, or `outside_window` if a press came before the landing window.
## `PERFECT_ACTION` since TD-058 also `rail_grind` and `route_transition`. `GRIND_STARTED`: how the
## racer came on to the rail, `jump`, `route` or `transfer`. `GRIND_ENDED`: how it left,
## `completed`, `hop`, `transfer`, `minor` or `major`. `TRANSFER_STARTED`: `left` or `right`.
## `DRAFT_STARTED`: `started`. `DRAFT_ENDED`: `capped`, `out_of_range`, `other_route`,
## `other_level`, `wall` or `finished` (TD-059).
var cause: StringName = &""
## `SkillActionId.key()` of a grant; `SkillActionId.INVALID_KEY` otherwise.
var key: int = SkillActionId.INVALID_KEY
## A second tag of the event, or "": `POWERSTEP_CASHOUT` carries the tag of its tier, and the
## `GRANTED` of a draft point the tag `draft`.
var detail: StringName = &""


static func create(change_kind: Kind, change_amount: int, change_cause: StringName,
		reward_key: int = SkillActionId.INVALID_KEY, change_detail: StringName = &"") -> FlowChange:
	var change: FlowChange = FlowChange.new()
	change.kind = change_kind
	change.amount = change_amount
	change.cause = change_cause
	change.key = reward_key
	change.detail = change_detail
	return change
