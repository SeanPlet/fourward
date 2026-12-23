extends "res://tests/harness/suite.gd"
## Golden values of the random sources (docs/TECHNICAL_PLAN.md TD-003 and assumption A-046, which
## supersedes A-021). `test_a_seeded_generator_gives_the_pinned_values` pins what the pinned
## engine draws for a fixed seed; the other tests pin and check the derivation of stream seeds
## from match seed, race index and stream name (`RandomStreams`).
##
## If a pinned value fails after an engine change, the engine draws other numbers: every pinned
## state hash, recorded input script and reproduced course is then in question. Do not re-pin
## without a new assumption entry.

## The seed of the PROBE line of task 00-technical-plan (its COMMANDS.md, line `RNG seed=...`),
## printed by another process on 2026-12-22.
const PROBE_SEED: int = 20261219
const PROBE_RANDI: PackedInt64Array = [3284266460, 1371474074, 905945173, 1969867918]
const PROBE_STATE_AFTER: int = 1517357229686383613

const MATCH_SEED: int = 20261223
## The streams that TD-003 names: course manifest, hazard variants, module offers, AI.
const STREAM_NAMES: Array[StringName] = [&"course", &"hazards", &"offers", &"ai"]


func test_a_seeded_generator_gives_the_pinned_values() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = PROBE_SEED
	for index: int in PROBE_RANDI.size():
		check_eq(generator.randi(), PROBE_RANDI[index], "randi value %d" % (index + 1))
	check_eq(generator.state, PROBE_STATE_AFTER, "state after four values")
	# The other draw functions that simulation code may use, continued from that state.
	# Pinned as the bytes of the float (`float_hex`), so that no digit is lost in a decimal text.
	check_eq(float_hex(generator.randf()), "000000606cfee63f", "randf value 1")
	check_eq(float_hex(generator.randf()), "00000060132caf3f", "randf value 2")
	var ranged: PackedInt64Array = PackedInt64Array()
	for index: int in 4:
		ranged.append(generator.randi_range(0, 99))
	check_eq(ranged, PackedInt64Array([88, 5, 6, 86]), "four values of randi_range(0, 99)")
	check_eq(float_hex(generator.randf_range(0.5, 1.5)), "0000000054d9f33f",
			"randf_range(0.5, 1.5)")


func test_a_stored_state_continues_the_sequence() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = PROBE_SEED
	generator.randi()
	var stored: int = generator.state
	var expected: PackedInt64Array = PackedInt64Array()
	for index: int in 3:
		expected.append(generator.randi())
	check_eq(expected, PROBE_RANDI.slice(1), "values 2 to 4")
	var other: RandomNumberGenerator = RandomNumberGenerator.new()
	other.state = stored
	for index: int in 3:
		check_eq(other.randi(), expected[index], "value %d after restoring the state" % index)


func test_the_stream_derivation_gives_the_pinned_seeds() -> void:
	check_eq(SimHash.to_hex(RandomStreams.derive_seed(MATCH_SEED, 0, &"course")),
			"7e6a8db170f4e038", "match %d, race 0, course" % MATCH_SEED)
	check_eq(SimHash.to_hex(RandomStreams.derive_seed(MATCH_SEED, 1, &"course")),
			"2281fec84bbaa147", "match %d, race 1, course" % MATCH_SEED)
	check_eq(SimHash.to_hex(RandomStreams.derive_seed(MATCH_SEED, 0, &"hazards")),
			"69d4b41293884565", "match %d, race 0, hazards" % MATCH_SEED)
	check_eq(SimHash.to_hex(RandomStreams.derive_seed(0, 0, &"")), "2345b0541daab1c1",
			"match 0, race 0, no name")
	check_eq(SimHash.to_hex(RandomStreams.derive_seed(-1, 3, &"offers")), "1e0f779c1e36606a",
			"match -1, race 3, offers")


func test_a_derived_stream_gives_the_pinned_values() -> void:
	var stream: RandomNumberGenerator = RandomStreams.create_stream(MATCH_SEED, 0, &"course")
	check_eq(stream.seed, RandomStreams.derive_seed(MATCH_SEED, 0, &"course"),
			"the seed of the stream is the derived seed")
	var values: PackedInt64Array = PackedInt64Array()
	for index: int in 4:
		values.append(stream.randi())
	check_eq(values, PackedInt64Array([1819049221, 1366828516, 2321188209, 2162042102]),
			"first four randi values")


func test_the_seed_is_the_hash_of_the_canonical_bytes_of_the_three_values() -> void:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s64(MATCH_SEED)
	writer.write_s64(2)
	writer.write_string("hazards")
	check_eq(RandomStreams.derive_seed(MATCH_SEED, 2, &"hazards"),
			SimHash.hash_bytes(writer.to_bytes()), "derived seed")


func test_equal_values_give_equal_seeds_and_equal_streams() -> void:
	var first: RandomNumberGenerator = RandomStreams.create_stream(MATCH_SEED, 4, &"ai")
	var second: RandomNumberGenerator = RandomStreams.create_stream(MATCH_SEED, 4, &"ai")
	check_eq(first.seed, second.seed, "seeds of two equal derivations")
	for index: int in 8:
		check_eq(first.randi(), second.randi(), "value %d of the two streams" % index)


func test_every_match_seed_race_index_and_name_gives_its_own_seed() -> void:
	var seen: Dictionary[int, bool] = {}
	var negative: int = 0
	var count: int = 0
	for match_seed: int in 50:
		for race_index: int in 10:
			for stream_name: StringName in STREAM_NAMES:
				var derived: int = RandomStreams.derive_seed(match_seed, race_index, stream_name)
				seen[derived] = true
				count += 1
				if derived < 0:
					negative += 1
	check_eq(count, 2000, "derivations")
	check_eq(seen.size(), count, "different seeds")
	check_eq(negative, 0, "negative seeds")
	# Values that could be confused if the three were not written at fixed widths.
	check_ne(RandomStreams.derive_seed(1, 0, &"course"), RandomStreams.derive_seed(0, 1, &"course"),
			"match 1 race 0 against match 0 race 1")
	check_ne(RandomStreams.derive_seed(256, 0, &"ai"), RandomStreams.derive_seed(1, 0, &"ai"),
			"match 256 against match 1")
	check_ne(RandomStreams.derive_seed(7, 0, &"ai"), RandomStreams.derive_seed(7, 0, &"ai2"),
			"a name against a longer name")


func test_a_draw_from_one_stream_does_not_shift_another() -> void:
	var undisturbed: RandomNumberGenerator = RandomStreams.create_stream(MATCH_SEED, 0, &"offers")
	var expected: PackedInt64Array = PackedInt64Array()
	for index: int in 4:
		expected.append(undisturbed.randi())
	var course: RandomNumberGenerator = RandomStreams.create_stream(MATCH_SEED, 0, &"course")
	var offers: RandomNumberGenerator = RandomStreams.create_stream(MATCH_SEED, 0, &"offers")
	var values: PackedInt64Array = PackedInt64Array()
	for index: int in 4:
		course.randi()
		course.randf()
		values.append(offers.randi())
	check_eq(values, expected, "the offers stream while the course stream is drawn from")


## The sixteen hexadecimal digits of the canonical bytes of a float: its exact bit pattern.
func float_hex(value: float) -> String:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_f64(value)
	return writer.to_bytes().hex_encode()
