class_name SkillLogEntry
extends RefCounted
## One plain record of the skill log (`SkillLog`): a grant, a refused grant, a BOOST press, a
## crash, the expiry of a combo or an outcome of a perfect action, with its outcome, its reason
## and the amounts. Part of no state and of no hash.

var tick: int = 0
var slot: int = 0
## `SkillActionId.key()` of a grant or of a perfect action; `SkillActionId.INVALID_KEY` for every
## other record.
var key: int = SkillActionId.INVALID_KEY
## The reward group of a grant or of a perfect action; `FlowComponent.NO_GROUP` for every other
## record.
var group_id: int = FlowComponent.NO_GROUP
## One of the `OUTCOME_` values of `SkillLog` or of `SkillActionValidator`.
var outcome: StringName = &""
## One of the `REASON_` values of `SkillLog` or of `SkillActionValidator`.
var reason: StringName = &""
## The base FLOW of a grant, before the multiplier and the caps.
var base_flow: int = 0
## The combo multiplier that a skill grant used (also on the record of an accepted perfect
## action); 1 for a passive grant, 0 for other records.
var multiplier: int = 0
## FLOW that the record added (a grant) or took (a boost, an Overdrive, a crash); 0 otherwise.
var flow_change: int = 0
## The meter and the combo after the record.
var meter_after: int = 0
var combo_after: int = 0
## A record of `SkillActionValidator`: the opportunity, the race tick in which the action made
## its first move, and its last safe initiation (TD-048). -1 on every other record, and for a last
## safe initiation that does not exist or lies beyond the horizon.
var opportunity_id: int = -1
var start_tick: int = -1
var last_safe_tick: int = -1
## A Powerstep record (TD-049): the charge after a qualified transition, the tier of a release
## (the charge that it cashed out or consumed) or of an expired chain; 0 on every other record.
var tier: int = 0
## An accepted cashout of the variant `mini_turbo`: the multiplier of its mini-turbo and its
## ticks; 0 on every other record.
var turbo_multiplier: float = 0.0
var turbo_ticks: int = 0


func copy_from(other: SkillLogEntry) -> void:
	tick = other.tick
	slot = other.slot
	key = other.key
	group_id = other.group_id
	outcome = other.outcome
	reason = other.reason
	base_flow = other.base_flow
	multiplier = other.multiplier
	flow_change = other.flow_change
	meter_after = other.meter_after
	combo_after = other.combo_after
	opportunity_id = other.opportunity_id
	start_tick = other.start_tick
	last_safe_tick = other.last_safe_tick
	tier = other.tier
	turbo_multiplier = other.turbo_multiplier
	turbo_ticks = other.turbo_ticks
