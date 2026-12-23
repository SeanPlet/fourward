class_name RandomStreams
extends RefCounted
## Seeded random streams (docs/TECHNICAL_PLAN.md TD-003). Each purpose draws from its own
## `RandomNumberGenerator`, whose seed is derived from the match seed, the race index and the
## name of the stream by the project-owned hash. An extra draw from one stream therefore never
## shifts another. Simulation and generation code makes its generators here and nowhere else.


## The seed of one stream, 0 to 2^63 - 1. Equal values give the same seed on every run.
static func derive_seed(match_seed: int, race_index: int, stream_name: StringName) -> int:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s64(match_seed)
	writer.write_s64(race_index)
	writer.write_string(String(stream_name))
	return SimHash.hash_bytes(writer.to_bytes())


## A generator whose `seed` is set explicitly. Its `state` can be stored and restored.
static func create_stream(match_seed: int, race_index: int,
		stream_name: StringName) -> RandomNumberGenerator:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = derive_seed(match_seed, race_index, stream_name)
	return generator
