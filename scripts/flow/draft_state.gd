class_name DraftState
extends RefCounted
## The slipstream of one racer after one tick (01 "Slipstream / overtaking"; docs/FLOW_SYSTEM.md
## section 21; docs/TECHNICAL_PLAN.md TD-059): how long it has drafted a rival without a break,
## the FLOW of its open encounter and how long it has been outside the range since. Part of
## `RacerState`. `RaceState` writes it into the canonical bytes of a race with more than one
## racer, so a restore or a replay continues an encounter and pays no point of it twice.
## `SlipstreamJudge` changes it inside `RaceSimulation.step`; presentation reads a copy and never
## writes.

## What the last racing tick decided for the racer: no rival in the eligible range; a rival in
## it (the racer drafts); or a rival inside the gap and the lateral tolerance that pays nothing,
## because it is on another route, on another level, or behind a solid proxy. Appended to, never
## renumbered: the canonical bytes hold the value.
enum Verdict { NONE, IN_RANGE, OTHER_ROUTE, OTHER_LEVEL, WALL }

const VERDICT_COUNT: int = 5
## Size of the canonical bytes of one state.
const BYTE_SIZE: int = 41

## Racing ticks in a row, the last one included, in which the racer was in the eligible range of
## a rival: above 0 exactly while `verdict` is `IN_RANGE`.
var draft_ticks: int = 0
## The part of the next FLOW point that the draft has earned, in units of one point divided by
## the tick rate: from 0 to below the tick rate.
var accrual: int = 0
## The points of the open encounter, from 0 to `FlowConfig.draft_encounter_cap_flow`. A point
## that a full meter cut off counts.
var encounter_flow: int = 0
## Racing ticks in a row outside the eligible range since the open encounter earned its last
## point; counted only while `encounter_flow` is above 0. The encounter closes when it reaches
## the renewal time.
var outside_ticks: int = 0
## The draft points decided for the racer in this race: the number of the last one, which is the
## opportunity of its reward key.
var points_total: int = 0
var verdict: Verdict = Verdict.NONE


## True if the racer drafts nobody and has no open encounter (`points_total` is not looked at).
func is_idle() -> bool:
	return (draft_ticks == 0 and accrual == 0 and encounter_flow == 0 and outside_ticks == 0
			and verdict == Verdict.NONE)


## Ends the draft and the encounter of the racer; `points_total` keeps its value.
func clear() -> void:
	draft_ticks = 0
	accrual = 0
	encounter_flow = 0
	outside_ticks = 0
	verdict = Verdict.NONE


func copy_from(other: DraftState) -> void:
	draft_ticks = other.draft_ticks
	accrual = other.accrual
	encounter_flow = other.encounter_flow
	outside_ticks = other.outside_ticks
	points_total = other.points_total
	verdict = other.verdict


## Appends the state in the canonical byte layout: the fields in the order above, every `int` as
## `write_s64`, `verdict` as `write_u8`.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(draft_ticks)
	writer.write_s64(accrual)
	writer.write_s64(encounter_flow)
	writer.write_s64(outside_ticks)
	writer.write_s64(points_total)
	writer.write_u8(verdict)


## Takes every field from the reader. Returns false if the bytes end early or hold a state that
## no step can reach: a negative value, a verdict that does not exist, more points in the open
## encounter than in the race, a draft that runs without the verdict `IN_RANGE` or that verdict
## without a draft, ticks outside the range without an open encounter or during a draft, or a
## part of a point without a draft. The state is then not to be used. The bounds that depend on
## the tunables and the tick rate are those of `SlipstreamJudge.belongs`.
func read_from(reader: CanonicalReader) -> bool:
	draft_ticks = reader.read_s64()
	accrual = reader.read_s64()
	encounter_flow = reader.read_s64()
	outside_ticks = reader.read_s64()
	points_total = reader.read_s64()
	var new_verdict: int = reader.read_u8()
	if (reader.has_error() or new_verdict >= VERDICT_COUNT or draft_ticks < 0 or accrual < 0
			or encounter_flow < 0 or outside_ticks < 0 or points_total < encounter_flow):
		return false
	verdict = new_verdict as Verdict
	if (draft_ticks > 0) != (verdict == Verdict.IN_RANGE):
		return false
	if outside_ticks > 0 and (encounter_flow == 0 or draft_ticks > 0):
		return false
	return accrual == 0 or draft_ticks > 0
