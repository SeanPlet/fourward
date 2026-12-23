class_name RandomStreams
extends RefCounted
## Fixture: the one simulation script that may make a generator. It sets the seed.


static func create_stream(stream_seed: int) -> RandomNumberGenerator:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = stream_seed
	return generator
