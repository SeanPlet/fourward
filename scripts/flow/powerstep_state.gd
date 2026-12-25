class_name PowerstepState
extends RefCounted
## The Powerstep of one racer (01 "Powerstep — signature drift mechanic"; docs/FLOW_SYSTEM.md
## section 15; TD-049): whether E was down in the last tick, the chain of qualified transitions
## and its charge, the running mini-turbo, the lockout of the next cashout and the running skid
## with its speed commitment. Part of `FlowComponent` and of the canonical bytes. `FlowEconomy`
## changes it inside `RaceSimulation.step`; presentation reads a copy and never writes.

## The value of `last_qualified_tick` and `last_qualified_id` without a chain.
const NONE: int = -1
## Bound of the chain; `read_from` refuses more. A chain needs one opportunity per transition.
const MAX_CHAIN: int = 4096

## True if E (`InputFrame.POWERSTEP`) was down in the last tick of the racer: a release is the
## step from down to up.
var modifier_held: bool = false
## Qualified transitions of the running chain; 0 without a chain.
var chain_count: int = 0
## The tier that a cashout gives now: `chain_count`, at most
## `FlowConfig.powerstep_max_transitions`.
var charge: int = 0
## The race tick of the last qualified transition of the chain, and its opportunity; `NONE`
## without a chain.
var last_qualified_tick: int = NONE
var last_qualified_id: int = NONE
## The tier of the running mini-turbo (1 Powerstep, 2 Hyperstep, 3 Gold Step), 0 without one, and
## its ticks still to come, the current one included.
var turbo_tier: int = 0
var turbo_ticks_left: int = 0
## Ticks at whose start a cashout is still refused because a mini-turbo ended; 0 when none remain.
var lockout_ticks_left: int = 0
## Ticks of the running skid: those of its lane change up to the tick that completes it, then
## those of its speed commitment. The commitment applies while 0 < `skid_ticks_left` <=
## `FlowEconomy.commitment_ticks()`.
var skid_ticks_left: int = 0


## True while a chain holds charge.
func has_chain() -> bool:
	return chain_count > 0


func copy_from(other: PowerstepState) -> void:
	modifier_held = other.modifier_held
	chain_count = other.chain_count
	charge = other.charge
	last_qualified_tick = other.last_qualified_tick
	last_qualified_id = other.last_qualified_id
	turbo_tier = other.turbo_tier
	turbo_ticks_left = other.turbo_ticks_left
	lockout_ticks_left = other.lockout_ticks_left
	skid_ticks_left = other.skid_ticks_left


## Appends the state in the canonical byte layout: `modifier_held` (bool), then the eight counts
## in the order above (s64 each).
func write_to(writer: CanonicalWriter) -> void:
	writer.write_bool(modifier_held)
	writer.write_s64(chain_count)
	writer.write_s64(charge)
	writer.write_s64(last_qualified_tick)
	writer.write_s64(last_qualified_id)
	writer.write_s64(turbo_tier)
	writer.write_s64(turbo_ticks_left)
	writer.write_s64(lockout_ticks_left)
	writer.write_s64(skid_ticks_left)


## Takes every field from the reader. Returns false if the bytes end early or hold a state that
## the economy cannot reach: a negative count, a chain longer than `MAX_CHAIN`, a charge above the
## chain or a chain without charge, a chain without its last tick and opportunity or those without
## a chain, a mini-turbo without ticks or ticks without one, or a lockout while a mini-turbo runs.
## The bound of the charge and of the tier is the race's (`RaceSimulation.restore`).
func read_from(reader: CanonicalReader) -> bool:
	modifier_held = reader.read_bool()
	chain_count = reader.read_s64()
	charge = reader.read_s64()
	last_qualified_tick = reader.read_s64()
	last_qualified_id = reader.read_s64()
	turbo_tier = reader.read_s64()
	turbo_ticks_left = reader.read_s64()
	lockout_ticks_left = reader.read_s64()
	skid_ticks_left = reader.read_s64()
	if reader.has_error():
		return false
	if (chain_count < 0 or chain_count > MAX_CHAIN or charge < 0 or charge > chain_count
			or (chain_count > 0) != (charge > 0)):
		return false
	var chained: bool = chain_count > 0
	if ((last_qualified_tick >= 0) != chained or (last_qualified_id >= 0) != chained
			or last_qualified_tick < NONE or last_qualified_id < NONE):
		return false
	if turbo_tier < 0 or turbo_ticks_left < 0 or (turbo_tier > 0) != (turbo_ticks_left > 0):
		return false
	if lockout_ticks_left < 0 or (turbo_tier > 0 and lockout_ticks_left > 0):
		return false
	return skid_ticks_left >= 0
