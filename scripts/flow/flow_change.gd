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
	OVERDRIVE_ENDED, FLOW_LOST, PERFECT_ACTION,
}

var kind: Kind = Kind.GRANTED
## `GRANTED`: the FLOW paid. `COMBO_CHANGED`: the combo after the change. `COMBO_EXPIRED`: the
## combo that expired. `BOOST_STARTED`, `OVERDRIVE_STARTED`: the FLOW spent. `FLOW_LOST`: the
## FLOW that a crash removed. The two ends: 0. `PERFECT_ACTION`: the id of the opportunity.
var amount: int = 0
## Why: a reason of `SkillLog` (for a grant its `REASON_` value; for a crash its recovery; for
## an end `expired`, a crash recovery or `finished`; for a combo change `step`, a crash
## recovery, `overdrive` or `finished`). `PERFECT_ACTION`: its kind, `perfect_dodge` or
## `perfect_slide`.
var cause: StringName = &""
## `SkillActionId.key()` of a grant; `SkillActionId.INVALID_KEY` otherwise.
var key: int = SkillActionId.INVALID_KEY


static func create(change_kind: Kind, change_amount: int, change_cause: StringName,
		reward_key: int = SkillActionId.INVALID_KEY) -> FlowChange:
	var change: FlowChange = FlowChange.new()
	change.kind = change_kind
	change.amount = change_amount
	change.cause = change_cause
	change.key = reward_key
	return change
