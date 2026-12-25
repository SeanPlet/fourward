class_name SkillEvent
extends RefCounted
## One grant that a FLOW source hands to the economy (01 "Implementation contracts"): the stable
## identity of the reward, its reward group and its base FLOW. Plain data, decided inside
## `RaceSimulation.step` by a source of the simulation; `FlowEconomy.grant` decides what it pays.

## `SKILL`: a qualifying skill action; it is multiplied by the combo tier and steps the combo
## once per reward group. `PASSIVE`: a token or draft gain; never multiplied and never a change of
## the combo (01). Appended to, never renumbered.
enum Kind { SKILL, PASSIVE }

const KIND_COUNT: int = 2

## `SkillActionId.key()` of the reward: race, racer, opportunity and action.
var key: int = SkillActionId.INVALID_KEY
## The reward group of the opportunity, from 0; `FlowComponent.NO_GROUP` for a passive grant.
var group_id: int = FlowComponent.NO_GROUP
var group_kind: RewardGroup.Kind = RewardGroup.Kind.HAZARD
## FLOW before the multiplier and the caps.
var base_flow: int = 0
var kind: Kind = Kind.SKILL


## A qualifying skill action of a reward group.
static func skill(reward_key: int, group: int, kind_of_group: RewardGroup.Kind,
		base: int) -> SkillEvent:
	var event: SkillEvent = SkillEvent.new()
	event.key = reward_key
	event.group_id = group
	event.group_kind = kind_of_group
	event.base_flow = base
	event.kind = Kind.SKILL
	return event


## A passive gain, such as a token: no group, no multiplier, no combo.
static func passive(reward_key: int, base: int) -> SkillEvent:
	var event: SkillEvent = SkillEvent.new()
	event.key = reward_key
	event.group_id = FlowComponent.NO_GROUP
	event.base_flow = base
	event.kind = Kind.PASSIVE
	return event
