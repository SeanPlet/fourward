class_name RaceState
extends RefCounted
## What the presentation may read about a race after one tick (docs/ARCHITECTURE.md section
## 4.4), and the whole state that a snapshot holds. Every field is part of the canonical bytes.

## `COUNTDOWN`: the ticks before `start_tick`, in which nobody moves. `RACING`: from the first
## racing tick on. `ENDED`: every racer has finished, or the hard limit was reached; a step
## changes nothing any more. Appended to, never renumbered: the canonical bytes hold the value.
enum Phase { COUNTDOWN, RACING, ENDED }

const PHASE_COUNT: int = 3
## The racers of a match (04).
const MAX_RACERS: int = 4

var match_id: int = 0
var race_id: int = 0
## The number of ticks stepped so far: the next step simulates the tick with this number.
## Tick 0 is the first tick of the countdown (TD-033).
var tick: int = 0
var phase: Phase = Phase.COUNTDOWN
## The first racing tick: the length of the countdown in ticks. The race time of a tick is
## `tick - start_tick`.
var start_tick: int = 0
## The id that the next confirmed event of the race gets.
var next_event_id: int = 0
## One entry per racer, in the order of `RaceSetup.racer_slots`.
var racers: Array[RacerState] = []
## Racer slots in rank order. An estimate until the finish; the finish order is authoritative.
var ranking: PackedInt32Array = PackedInt32Array()


## The racer of a slot, or null if the race has none.
func racer_of_slot(slot: int) -> RacerState:
	for racer: RacerState in racers:
		if racer.slot == slot:
			return racer
	return null


## The place of a slot in the ranking, from 1; 0 if the race has no such racer.
func place_of(slot: int) -> int:
	return ranking.find(slot) + 1


func copy_from(other: RaceState) -> void:
	match_id = other.match_id
	race_id = other.race_id
	tick = other.tick
	phase = other.phase
	start_tick = other.start_tick
	next_event_id = other.next_event_id
	while racers.size() > other.racers.size():
		racers.pop_back()
	while racers.size() < other.racers.size():
		racers.append(RacerState.new())
	for index: int in racers.size():
		racers[index].copy_from(other.racers[index])
	ranking = other.ranking.duplicate()


## True if the canonical bytes of a race of this many racers hold the slipstream of each racer
## (TD-059): a race with rivals. A race of one racer has no rival to draft, and its bytes are the
## ones that they were before the slipstream.
static func writes_drafts(racer_count: int) -> bool:
	return racer_count > 1


## Appends the state in the canonical byte layout: the fields in the order above; the racers
## and the ranking each after their count; then, for a race with more than one racer
## (`writes_drafts`), the `DraftState` of each racer in the order of the racers.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(match_id)
	writer.write_s64(race_id)
	writer.write_s64(tick)
	writer.write_u8(phase)
	writer.write_s64(start_tick)
	writer.write_s64(next_event_id)
	writer.write_s32(racers.size())
	for racer: RacerState in racers:
		racer.write_to(writer)
	writer.write_s32(ranking.size())
	for slot: int in ranking:
		writer.write_s64(slot)
	if writes_drafts(racers.size()):
		for racer: RacerState in racers:
			racer.draft.write_to(writer)


## Takes every field from the reader. Returns false if the bytes end early or hold a value
## that a field cannot have; the state is then not to be used. The drafts are read for a race
## with more than one racer and are idle otherwise.
func read_from(reader: CanonicalReader) -> bool:
	match_id = reader.read_s64()
	race_id = reader.read_s64()
	tick = reader.read_s64()
	var new_phase: int = reader.read_u8()
	start_tick = reader.read_s64()
	next_event_id = reader.read_s64()
	var racer_count: int = reader.read_s32()
	if (reader.has_error() or new_phase >= PHASE_COUNT or racer_count < 0
			or racer_count > MAX_RACERS):
		return false
	phase = new_phase as Phase
	racers.clear()
	for index: int in racer_count:
		var racer: RacerState = RacerState.new()
		if not racer.read_from(reader):
			return false
		racers.append(racer)
	var ranking_count: int = reader.read_s32()
	if reader.has_error() or ranking_count != racer_count:
		return false
	ranking = PackedInt32Array()
	for index: int in ranking_count:
		ranking.append(reader.read_s64())
	if writes_drafts(racer_count):
		for racer: RacerState in racers:
			if not racer.draft.read_from(reader):
				return false
	return not reader.has_error()


## The canonical bytes of this state alone: equal states give equal bytes.
func to_bytes() -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	write_to(writer)
	return writer.to_bytes()
