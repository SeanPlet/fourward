extends "res://tests/harness/suite.gd"
## `MatchRequest` (docs/ARCHITECTURE.md section 4.8): the envelope, its canonical bytes and the
## check of the three identifiers. No request is sent yet: the host and its request types come
## with Phase 05.

const ScriptFields := preload("res://tests/core/script_fields.gd")


func test_a_new_request_is_empty() -> void:
	var request: MatchRequest = MatchRequest.new()
	check_eq(request.match_id, 0, "match_id")
	check_eq(request.race_id, 0, "race_id")
	check_eq(request.phase_epoch, 0, "phase_epoch")
	check_eq(request.request_id, 0, "request_id")
	check_eq(request.sender_slot, 0, "sender_slot")
	check_eq(request.type, &"", "type")
	check_eq(request.payload.size(), 0, "payload")


func test_a_request_targets_only_its_own_match_race_and_phase() -> void:
	var request: MatchRequest = sample_request()
	check(request.targets(77, 3, 12), "the three current values")
	check(not request.targets(78, 3, 12), "another match")
	check(not request.targets(77, 4, 12), "another race")
	check(not request.targets(77, 3, 11), "an earlier phase")
	check(not request.targets(77, 3, 13), "a later phase")
	check(not request.targets(3, 77, 12), "match and race exchanged")


func test_the_sample_of_this_suite_changes_every_field() -> void:
	var unchanged: PackedStringArray = ScriptFields.equal_fields(sample_request(),
			MatchRequest.new())
	check_eq(unchanged, PackedStringArray(), "fields that the sample leaves at their default")
	check_eq(ScriptFields.names_of(MatchRequest.new()).size(), 7, "fields of MatchRequest")


func test_the_layout_of_the_bytes_is_pinned() -> void:
	var request: MatchRequest = MatchRequest.new()
	request.match_id = 1
	request.race_id = 2
	request.phase_epoch = 3
	request.request_id = 4
	request.sender_slot = 5
	request.type = &"go"
	request.payload = PackedByteArray([0xAA, 0xBB, 0xCC])
	var expected: String = ("0100000000000000" + "0200000000000000" + "0300000000000000"
			+ "0400000000000000" + "0500000000000000" + "02000000" + "676f" + "03000000"
			+ "aabbcc")
	check_eq(bytes_of(request).hex_encode(), expected, "bytes of a request")


func test_a_round_trip_restores_every_field() -> void:
	var request: MatchRequest = sample_request()
	var restored: MatchRequest = MatchRequest.new()
	var reader: CanonicalReader = CanonicalReader.new(bytes_of(request))
	check(restored.read_from(reader), "the bytes are read")
	check(reader.is_at_end(), "to their end")
	check_eq(ScriptFields.different_fields(request, restored), PackedStringArray(),
			"fields that differ after the round trip")
	check_eq(restored.payload, request.payload, "the payload, byte for byte")


func test_equal_requests_give_equal_bytes_and_each_field_changes_them() -> void:
	check_eq(bytes_of(sample_request()), bytes_of(sample_request()), "two equal requests")
	var sample: MatchRequest = sample_request()
	var seen: Dictionary[String, String] = {
		bytes_of(MatchRequest.new()).hex_encode(): "<default>"}
	for field: String in ScriptFields.names_of(sample):
		var request: MatchRequest = MatchRequest.new()
		request.set(field, sample.get(field))
		var text: String = bytes_of(request).hex_encode()
		check(not seen.has(text), "a change of %s alone gives bytes of its own (same as %s)"
				% [field, seen.get(text, "")])
		seen[text] = field


func test_shortened_bytes_are_rejected_and_change_nothing() -> void:
	var bytes: PackedByteArray = bytes_of(sample_request())
	var target: MatchRequest = MatchRequest.new()
	target.request_id = 55
	var before: PackedByteArray = bytes_of(target)
	var accepted: int = 0
	for length: int in bytes.size():
		if target.read_from(CanonicalReader.new(bytes.slice(0, length))):
			accepted += 1
	check_eq(accepted, 0, "shortened inputs that were accepted, of %d" % bytes.size())
	check_eq(bytes_of(target), before, "the request after the rejected reads")
	check_eq(take_engine_errors().size(), 0, "engine errors logged by the rejected reads")


func test_the_payload_that_was_read_is_independent_of_the_input() -> void:
	var bytes: PackedByteArray = bytes_of(sample_request())
	var restored: MatchRequest = MatchRequest.new()
	check(restored.read_from(CanonicalReader.new(bytes)), "the bytes are read")
	var payload_before: PackedByteArray = restored.payload.duplicate()
	bytes.fill(0)
	check_eq(restored.payload, payload_before, "the payload after the input was overwritten")


func sample_request() -> MatchRequest:
	var request: MatchRequest = MatchRequest.new()
	request.match_id = 77
	request.race_id = 3
	request.phase_epoch = 12
	request.request_id = 4001
	request.sender_slot = 2
	request.type = &"draft_pick"
	request.payload = PackedByteArray([1, 0, 255, 16])
	return request


func bytes_of(request: MatchRequest) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	request.write_to(writer)
	return writer.to_bytes()
