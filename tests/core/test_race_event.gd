extends "res://tests/harness/suite.gd"
## `RaceEvent` (docs/ARCHITECTURE.md section 4.5): default values, the canonical bytes of an
## event and the checks of `read_from`. No event is published yet: the first events come with
## task 01-race-simulation.

const ScriptFields := preload("res://tests/core/script_fields.gd")

## Offset of the number of tags in the bytes of an event whose `type` is empty: four ids of
## eight bytes, the length of the empty text, four more integers and the magnitude.
const TAG_COUNT_OFFSET: int = 32 + 4 + 32 + 8


func test_a_new_event_has_the_documented_defaults() -> void:
	var event: RaceEvent = RaceEvent.new()
	check_eq(event.event_id, 0, "event_id")
	check_eq(event.match_id, 0, "match_id")
	check_eq(event.race_id, 0, "race_id")
	check_eq(event.tick, 0, "tick")
	check_eq(event.type, &"", "type")
	check_eq(event.actor_slot, -1, "actor_slot: no actor")
	check_eq(event.target_slot, -1, "target_slot: no target")
	check_eq(event.place_before, 0, "place_before: no place")
	check_eq(event.place_after, 0, "place_after: no place")
	check_eq(event.magnitude, 0.0, "magnitude")
	check_eq(event.context_tags.size(), 0, "context tags")
	check_eq(event.validity, RaceEvent.Validity.CONFIRMED, "validity")
	check_eq(event.visibility, RaceEvent.Visibility.ALL, "visibility")


func test_the_enum_values_are_pinned() -> void:
	# The canonical bytes hold these numbers.
	check_eq(RaceEvent.Validity.CONFIRMED, 0, "CONFIRMED")
	check_eq(RaceEvent.Validity.PREDICTED, 1, "PREDICTED")
	check_eq(RaceEvent.Visibility.ALL, 0, "ALL")
	check_eq(RaceEvent.Visibility.ACTOR_ONLY, 1, "ACTOR_ONLY")
	check_eq(RaceEvent.Visibility.LOG_ONLY, 2, "LOG_ONLY")
	check_eq(RaceEvent.VALIDITY_COUNT, RaceEvent.Validity.size(), "VALIDITY_COUNT")
	check_eq(RaceEvent.VISIBILITY_COUNT, RaceEvent.Visibility.size(), "VISIBILITY_COUNT")


func test_the_sample_of_this_suite_changes_every_field() -> void:
	var unchanged: PackedStringArray = ScriptFields.equal_fields(sample_event(), RaceEvent.new())
	check_eq(unchanged, PackedStringArray(), "fields that the sample leaves at their default")
	check_eq(ScriptFields.names_of(RaceEvent.new()).size(), 13, "fields of RaceEvent")


func test_the_layout_of_the_bytes_is_pinned() -> void:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = 1
	event.match_id = 2
	event.race_id = 3
	event.tick = 4
	event.type = &"ab"
	event.actor_slot = 5
	event.place_before = 6
	event.place_after = 7
	event.magnitude = 1.0
	var tags: Array[StringName] = [&"c"]
	event.context_tags = tags
	event.validity = RaceEvent.Validity.PREDICTED
	event.visibility = RaceEvent.Visibility.LOG_ONLY
	var expected: String = ("0100000000000000" + "0200000000000000" + "0300000000000000"
			+ "0400000000000000" + "02000000" + "6162" + "0500000000000000" + "ffffffffffffffff"
			+ "0600000000000000" + "0700000000000000" + "000000000000f03f" + "01000000"
			+ "01000000" + "63" + "01" + "02")
	check_eq(bytes_of(event).hex_encode(), expected, "bytes of an event")


func test_a_round_trip_restores_every_field() -> void:
	var event: RaceEvent = sample_event()
	var restored: RaceEvent = RaceEvent.new()
	var reader: CanonicalReader = CanonicalReader.new(bytes_of(event))
	check(restored.read_from(reader), "the bytes are read")
	check(reader.is_at_end(), "to their end")
	check_eq(ScriptFields.different_fields(event, restored), PackedStringArray(),
			"fields that differ after the round trip")
	check_eq(bytes_of(restored), bytes_of(event), "bytes of the restored event")
	check_eq(restored.context_tags, event.context_tags, "the tags, in their order")


func test_equal_events_give_equal_bytes_and_each_field_changes_them() -> void:
	check_eq(bytes_of(sample_event()), bytes_of(sample_event()), "two equal events")
	var sample: RaceEvent = sample_event()
	var seen: Dictionary[String, String] = {bytes_of(RaceEvent.new()).hex_encode(): "<default>"}
	for field: String in ScriptFields.names_of(sample):
		var event: RaceEvent = RaceEvent.new()
		event.set(field, sample.get(field))
		var text: String = bytes_of(event).hex_encode()
		check(not seen.has(text), "a change of %s alone gives bytes of its own (same as %s)"
				% [field, seen.get(text, "")])
		seen[text] = field


func test_several_events_are_read_one_after_the_other() -> void:
	var first: RaceEvent = sample_event()
	var second: RaceEvent = RaceEvent.new()
	second.event_id = first.event_id + 1
	second.type = &"finish"
	var writer: CanonicalWriter = CanonicalWriter.new()
	first.write_to(writer)
	second.write_to(writer)
	var reader: CanonicalReader = CanonicalReader.new(writer.to_bytes())
	var read_first: RaceEvent = RaceEvent.new()
	var read_second: RaceEvent = RaceEvent.new()
	check(read_first.read_from(reader), "the first event is read")
	check(read_second.read_from(reader), "the second event is read")
	check(reader.is_at_end(), "nothing is left")
	check_eq(bytes_of(read_first), bytes_of(first), "the first event")
	check_eq(bytes_of(read_second), bytes_of(second), "the second event")


func test_shortened_bytes_are_rejected_and_change_nothing() -> void:
	var bytes: PackedByteArray = bytes_of(sample_event())
	var target: RaceEvent = RaceEvent.new()
	target.event_id = 55
	var before: PackedByteArray = bytes_of(target)
	var accepted: int = 0
	for length: int in bytes.size():
		if target.read_from(CanonicalReader.new(bytes.slice(0, length))):
			accepted += 1
	check_eq(accepted, 0, "shortened inputs that were accepted, of %d" % bytes.size())
	check_eq(bytes_of(target), before, "the event after the rejected reads")
	check_eq(take_engine_errors().size(), 0, "engine errors logged by the rejected reads")


func test_an_enum_value_that_does_not_exist_is_rejected() -> void:
	var bytes: PackedByteArray = bytes_of(sample_event())
	var wrong_validity: PackedByteArray = bytes.duplicate()
	wrong_validity[bytes.size() - 2] = RaceEvent.VALIDITY_COUNT
	check(not RaceEvent.new().read_from(CanonicalReader.new(wrong_validity)),
			"a validity beyond the last value is rejected")
	var wrong_visibility: PackedByteArray = bytes.duplicate()
	wrong_visibility[bytes.size() - 1] = RaceEvent.VISIBILITY_COUNT
	var target: RaceEvent = RaceEvent.new()
	check(not target.read_from(CanonicalReader.new(wrong_visibility)),
			"a visibility beyond the last value is rejected")
	check_eq(bytes_of(target), bytes_of(RaceEvent.new()), "the event after the rejected read")


func test_the_number_of_tags_is_bounded() -> void:
	var event: RaceEvent = RaceEvent.new()
	for index: int in RaceEvent.MAX_CONTEXT_TAGS:
		event.context_tags.append(StringName("tag_%d" % index))
	var restored: RaceEvent = RaceEvent.new()
	check(restored.read_from(CanonicalReader.new(bytes_of(event))), "the largest number is read")
	check_eq(restored.context_tags, event.context_tags, "its tags")
	event.context_tags.append(&"one_too_many")
	check(not RaceEvent.new().read_from(CanonicalReader.new(bytes_of(event))),
			"one tag more is rejected")
	var negative: PackedByteArray = bytes_of(RaceEvent.new())
	check_eq(negative.decode_s32(TAG_COUNT_OFFSET), 0, "the number of tags is at its offset")
	negative.encode_s32(TAG_COUNT_OFFSET, -1)
	check(not RaceEvent.new().read_from(CanonicalReader.new(negative)),
			"a negative number of tags is rejected")
	var huge: PackedByteArray = bytes_of(RaceEvent.new())
	huge.encode_s32(TAG_COUNT_OFFSET, 2147483647)
	check(not RaceEvent.new().read_from(CanonicalReader.new(huge)),
			"the largest number of tags is rejected without reading them")


func sample_event() -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = 9001
	event.match_id = 77
	event.race_id = 3
	event.tick = 4500
	event.type = &"overtake"
	event.actor_slot = 2
	event.target_slot = 0
	event.place_before = 3
	event.place_after = 2
	event.magnitude = 1.25
	var tags: Array[StringName] = [&"final_stretch", &"photo_finish"]
	event.context_tags = tags
	event.validity = RaceEvent.Validity.PREDICTED
	event.visibility = RaceEvent.Visibility.ACTOR_ONLY
	return event


func bytes_of(event: RaceEvent) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	event.write_to(writer)
	return writer.to_bytes()
