extends "res://tests/harness/suite.gd"
## `CanonicalWriter` and `CanonicalReader` (docs/ARCHITECTURE.md section 4.11): the byte layout is
## pinned, every value comes back as it was written, and a reader never reads past its bytes.
## A read that fails must not log an engine error: the harness would fail the test on one.

const S32_MIN: int = -2147483648
const S32_MAX: int = 2147483647
const S64_MIN: int = -9223372036854775807 - 1
const S64_MAX: int = 9223372036854775807


func test_the_layout_is_fixed_width_and_little_endian() -> void:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_bool(true)
	check_eq(writer.to_bytes().hex_encode(), "01", "a true flag")
	writer.write_bool(false)
	writer.write_u8(0xAB)
	check_eq(writer.to_bytes().hex_encode(), "0100ab", "then a false flag and one byte")
	writer = CanonicalWriter.new()
	writer.write_s32(-2)
	writer.write_s32(0x01020304)
	check_eq(writer.to_bytes().hex_encode(), "feffffff04030201", "two 32-bit values")
	writer = CanonicalWriter.new()
	writer.write_s64(0x0102030405060708)
	writer.write_s64(-1)
	check_eq(writer.to_bytes().hex_encode(), "0807060504030201ffffffffffffffff",
			"two 64-bit values")
	writer = CanonicalWriter.new()
	writer.write_f64(1.0)
	writer.write_f64(-2.5)
	# IEEE 754 binary64: 1.0 is 0x3FF0000000000000 and -2.5 is 0xC004000000000000.
	check_eq(writer.to_bytes().hex_encode(), "000000000000f03f00000000000004c0", "two floats")
	writer = CanonicalWriter.new()
	writer.write_string("hé")
	check_eq(writer.to_bytes().hex_encode(), "0300000068c3a9", "a text: length, then UTF-8")
	writer = CanonicalWriter.new()
	writer.write_bytes(PackedByteArray([9, 8]))
	writer.write_bytes(PackedByteArray())
	check_eq(writer.to_bytes().hex_encode(), "02000000090800000000", "two byte arrays")


func test_size_counts_the_bytes_written() -> void:
	var writer: CanonicalWriter = CanonicalWriter.new()
	check_eq(writer.size(), 0, "size of a new writer")
	check_eq(writer.to_bytes().size(), 0, "bytes of a new writer")
	writer.write_bool(true)
	check_eq(writer.size(), 1, "after a flag")
	writer.write_u8(7)
	check_eq(writer.size(), 2, "after a byte")
	writer.write_s32(7)
	check_eq(writer.size(), 6, "after a 32-bit value")
	writer.write_s64(7)
	check_eq(writer.size(), 14, "after a 64-bit value")
	writer.write_f64(7.0)
	check_eq(writer.size(), 22, "after a float")
	writer.write_string("abc")
	check_eq(writer.size(), 29, "after a text of three bytes")
	writer.write_bytes(PackedByteArray([1, 2, 3, 4, 5]))
	check_eq(writer.size(), 38, "after five bytes")


func test_every_value_comes_back_as_written() -> void:
	var integers_32: PackedInt64Array = PackedInt64Array([0, 1, -1, 42, S32_MIN, S32_MAX])
	var integers_64: PackedInt64Array = PackedInt64Array(
			[0, 1, -1, 4294967296, -4294967297, S64_MIN, S64_MAX])
	var floats: PackedFloat64Array = PackedFloat64Array(
			[0.0, 1.0, -1.0, 0.1, PI, -12.75, 1.7976931348623157e308, 5e-324, 2.2, 0.16])
	var texts: PackedStringArray = ["", "a", "lane 3", "héllo wörld", "走る", "a\nb\tc"]
	var writer: CanonicalWriter = CanonicalWriter.new()
	for value: int in integers_32:
		writer.write_s32(value)
	for value: int in integers_64:
		writer.write_s64(value)
	for value: float in floats:
		writer.write_f64(value)
	for value: String in texts:
		writer.write_string(value)
	for value: int in [0, 1, 127, 128, 255]:
		writer.write_u8(value)
	writer.write_bool(false)
	writer.write_bool(true)
	writer.write_bytes(PackedByteArray([0, 255, 3]))
	var reader: CanonicalReader = CanonicalReader.new(writer.to_bytes())
	check_eq(reader.remaining(), writer.size(), "bytes to read at the start")
	for value: int in integers_32:
		check_eq(reader.read_s32(), value, "32-bit value")
	for value: int in integers_64:
		check_eq(reader.read_s64(), value, "64-bit value")
	for value: float in floats:
		check_eq(reader.read_f64(), value, "float")
	for value: String in texts:
		check_eq(reader.read_string(), value, "text")
	for value: int in [0, 1, 127, 128, 255]:
		check_eq(reader.read_u8(), value, "byte")
	check_eq(reader.read_bool(), false, "false flag")
	check_eq(reader.read_bool(), true, "true flag")
	check_eq(reader.read_bytes(), PackedByteArray([0, 255, 3]), "byte array")
	check(not reader.has_error(), "no read has failed")
	check(reader.is_at_end(), "every byte has been read")
	check_eq(reader.remaining(), 0, "bytes left")


func test_the_bit_pattern_of_a_float_is_kept() -> void:
	# 0.0 and -0.0 compare as equal but are different states: a restored state must go on
	# exactly as the original would. The negative zero is computed at run time: written as a
	# literal beside 0.0 in one function, the compiler stores the two as one constant.
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_f64(0.0)
	writer.write_f64(negated(0.0))
	var bytes: PackedByteArray = writer.to_bytes()
	check_eq(bytes.hex_encode(), "00000000000000000000000000000080", "0.0, then -0.0")
	var reader: CanonicalReader = CanonicalReader.new(bytes)
	var again: CanonicalWriter = CanonicalWriter.new()
	again.write_f64(reader.read_f64())
	again.write_f64(reader.read_f64())
	check_eq(again.to_bytes(), bytes, "the two zeros after a round trip")


func test_equal_values_give_equal_bytes_and_any_change_gives_other_bytes() -> void:
	check_eq(sample_bytes(7, 1.5, "x", true), sample_bytes(7, 1.5, "x", true), "equal values")
	var base: PackedByteArray = sample_bytes(7, 1.5, "x", true)
	check_ne(sample_bytes(8, 1.5, "x", true), base, "another integer")
	check_ne(sample_bytes(7, 1.5000000000000002, "x", true), base, "a float one step away")
	check_ne(sample_bytes(7, 1.5, "y", true), base, "another text")
	check_ne(sample_bytes(7, 1.5, "x", false), base, "another flag")


func test_to_bytes_gives_a_copy() -> void:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_u8(5)
	var first: PackedByteArray = writer.to_bytes()
	first[0] = 9
	check_eq(writer.to_bytes(), PackedByteArray([5]), "the writer after its copy was changed")
	writer.write_u8(6)
	check_eq(first, PackedByteArray([9]), "the copy after the writer went on")


func test_a_read_past_the_end_fails_without_an_engine_error() -> void:
	var reader: CanonicalReader = CanonicalReader.new(PackedByteArray([1, 2, 3]))
	check_eq(reader.read_s32(), 0, "a 32-bit value from three bytes")
	check(reader.has_error(), "the reader has failed")
	check(not reader.is_at_end(), "a failed reader is not at its end")
	check_eq(reader.read_u8(), 0, "a later read that would have fitted")
	check_eq(reader.remaining(), 3, "bytes that the failed reader did not take")
	var empty: CanonicalReader = CanonicalReader.new(PackedByteArray())
	check(empty.is_at_end(), "a reader of no bytes is at its end")
	check_eq(empty.read_s64(), 0, "a 64-bit value from no bytes")
	check_eq(empty.read_f64(), 0.0, "a float from no bytes")
	check_eq(empty.read_bool(), false, "a flag from no bytes")
	check_eq(empty.read_string(), "", "a text from no bytes")
	check_eq(empty.read_bytes(), PackedByteArray(), "a byte array from no bytes")
	check(empty.has_error(), "the empty reader has failed")
	check_eq(take_engine_errors().size(), 0, "engine errors logged by the failed reads")


func test_a_length_that_does_not_fit_fails() -> void:
	var too_long: CanonicalWriter = CanonicalWriter.new()
	too_long.write_s32(5)
	too_long.write_u8(1)
	var reader: CanonicalReader = CanonicalReader.new(too_long.to_bytes())
	check_eq(reader.read_bytes(), PackedByteArray(), "five bytes announced, one present")
	check(reader.has_error(), "the reader has failed")
	var negative: CanonicalWriter = CanonicalWriter.new()
	negative.write_s32(-1)
	negative.write_s64(0)
	reader = CanonicalReader.new(negative.to_bytes())
	check_eq(reader.read_string(), "", "a negative length")
	check(reader.has_error(), "the reader has failed")
	var huge: CanonicalWriter = CanonicalWriter.new()
	huge.write_s32(S32_MAX)
	reader = CanonicalReader.new(huge.to_bytes())
	check_eq(reader.read_bytes(), PackedByteArray(), "the largest length")
	check(reader.has_error(), "the reader has failed")
	check_eq(take_engine_errors().size(), 0, "engine errors logged by the failed reads")


func test_a_flag_byte_other_than_0_or_1_fails() -> void:
	var reader: CanonicalReader = CanonicalReader.new(PackedByteArray([0, 1, 2]))
	check_eq(reader.read_bool(), false, "byte 0")
	check_eq(reader.read_bool(), true, "byte 1")
	check(not reader.has_error(), "no failure so far")
	check_eq(reader.read_bool(), false, "byte 2")
	check(reader.has_error(), "the reader has failed")


func test_every_shortened_input_fails_and_the_full_input_does_not() -> void:
	var bytes: PackedByteArray = sample_bytes(-3, 0.16, "lane", true)
	for length: int in bytes.size():
		var reader: CanonicalReader = CanonicalReader.new(bytes.slice(0, length))
		read_sample(reader)
		if not reader.has_error():
			fail("the first %d of %d bytes were read without a failure" % [length, bytes.size()])
	var full: CanonicalReader = CanonicalReader.new(bytes)
	read_sample(full)
	check(not full.has_error(), "the full input is read without a failure")
	check(full.is_at_end(), "and to its end")


func negated(value: float) -> float:
	return -value


func sample_bytes(number: int, metres: float, text: String, flag: bool) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s64(number)
	writer.write_f64(metres)
	writer.write_string(text)
	writer.write_bool(flag)
	writer.write_s32(number)
	writer.write_u8(3)
	return writer.to_bytes()


func read_sample(reader: CanonicalReader) -> void:
	reader.read_s64()
	reader.read_f64()
	reader.read_string()
	reader.read_bool()
	reader.read_s32()
	reader.read_u8()
