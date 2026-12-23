class_name RaceEvent
extends RefCounted
## One fact about the race, published by the gameplay authority (docs/ARCHITECTURE.md
## section 4.5; 07 "RaceEvent fields"; 04 "race event stream").

## `CONFIRMED` is a fact from the host. `PREDICTED` is feedback that a client derived from its
## own prediction: it stays on that client and gives way to the host's event.
enum Validity { CONFIRMED, PREDICTED }
## Who presents the event: every client, the client of the acting racer, or the debug log.
enum Visibility { ALL, ACTOR_ONLY, LOG_ONLY }

const VALIDITY_COUNT: int = 2
const VISIBILITY_COUNT: int = 3
## Bound that `read_from` applies to the number of context tags.
const MAX_CONTEXT_TAGS: int = 16

var event_id: int = 0
var match_id: int = 0
var race_id: int = 0
## Authoritative tick of the fact.
var tick: int = 0
## Key of the event catalogue, which is data.
var type: StringName = &""
## Racer slots; -1 when the event has no actor or no target.
var actor_slot: int = -1
var target_slot: int = -1
## Places 1 to 4; 0 when the event does not concern a place.
var place_before: int = 0
var place_after: int = 0
var magnitude: float = 0.0
var context_tags: Array[StringName] = []
var validity: Validity = Validity.CONFIRMED
var visibility: Visibility = Visibility.ALL


## Appends the event in the canonical byte layout: the fields in the order declared above;
## every `int` as `write_s64`, the two texts as `write_string`, `magnitude` as `write_f64`, the
## number of tags as `write_s32`, the two enums as `write_u8`. An event with more than
## `MAX_CONTEXT_TAGS` tags is written, but `read_from` rejects its bytes.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(event_id)
	writer.write_s64(match_id)
	writer.write_s64(race_id)
	writer.write_s64(tick)
	writer.write_string(String(type))
	writer.write_s64(actor_slot)
	writer.write_s64(target_slot)
	writer.write_s64(place_before)
	writer.write_s64(place_after)
	writer.write_f64(magnitude)
	writer.write_s32(context_tags.size())
	for tag: StringName in context_tags:
		writer.write_string(String(tag))
	writer.write_u8(validity)
	writer.write_u8(visibility)


## Takes every field from the reader. Returns false and changes nothing if the bytes end early
## or hold a value that a field cannot have.
func read_from(reader: CanonicalReader) -> bool:
	var new_event_id: int = reader.read_s64()
	var new_match_id: int = reader.read_s64()
	var new_race_id: int = reader.read_s64()
	var new_tick: int = reader.read_s64()
	var new_type: String = reader.read_string()
	var new_actor_slot: int = reader.read_s64()
	var new_target_slot: int = reader.read_s64()
	var new_place_before: int = reader.read_s64()
	var new_place_after: int = reader.read_s64()
	var new_magnitude: float = reader.read_f64()
	var tag_count: int = reader.read_s32()
	if reader.has_error() or tag_count < 0 or tag_count > MAX_CONTEXT_TAGS:
		return false
	var new_tags: Array[StringName] = []
	for index: int in tag_count:
		new_tags.append(StringName(reader.read_string()))
	var new_validity: int = reader.read_u8()
	var new_visibility: int = reader.read_u8()
	if reader.has_error():
		return false
	if new_validity >= VALIDITY_COUNT or new_visibility >= VISIBILITY_COUNT:
		return false
	event_id = new_event_id
	match_id = new_match_id
	race_id = new_race_id
	tick = new_tick
	type = StringName(new_type)
	actor_slot = new_actor_slot
	target_slot = new_target_slot
	place_before = new_place_before
	place_after = new_place_after
	magnitude = new_magnitude
	context_tags = new_tags
	validity = new_validity as Validity
	visibility = new_visibility as Visibility
	return true
