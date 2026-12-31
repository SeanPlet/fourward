extends SceneTree
## Evidence probe of task 03-slipstream (not a suite, not part of any test run). It compares the
## FNV-1a 64 of `SimHash` (two limbs of 32 bits) with a candidate that splits the value at bit 40,
## the exponent of the FNV prime 2^40 + 0x1B3: equal results on the published vectors and on
## random bytes of every length from 0 to 2100, and the time of both for the bytes of a state.
## No intermediate value of the candidate exceeds 2^49 (TD-003: nothing may depend on overflow).
## Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/hash_probe.gd

const MASK_24: int = 0xFFFFFF
const MASK_32: int = 0xFFFFFFFF
const MASK_40: int = 0xFFFFFFFFFF
const PRIME_LOW: int = 0x1B3


func _initialize() -> void:
	var failures: int = 0
	var vectors: Dictionary[String, String] = {
		"": "cbf29ce484222325",
		"a": "af63dc4c8601ec8c",
		"foobar": "85944171f73967e8",
	}
	for text: String in vectors:
		var bytes: PackedByteArray = text.to_utf8_buffer()
		if candidate_hex(bytes) != vectors[text] or SimHash.fnv1a64_hex(bytes) != vectors[text]:
			failures += 1
			print("HASH_PROBE_FAIL vector '%s': %s and %s, expected %s"
					% [text, candidate_hex(bytes), SimHash.fnv1a64_hex(bytes), vectors[text]])
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 20261231
	var compared: int = 0
	for length: int in 2101:
		var bytes: PackedByteArray = PackedByteArray()
		bytes.resize(length)
		for index: int in length:
			bytes[index] = random.randi_range(0, 255)
		compared += 1
		if candidate_hex(bytes) != SimHash.fnv1a64_hex(bytes):
			failures += 1
			print("HASH_PROBE_FAIL length %d" % length)
	# Extreme bytes: all 0x00 and all 0xFF keep the limbs at their bounds.
	for value: int in [0, 255]:
		var bytes: PackedByteArray = PackedByteArray()
		bytes.resize(4096)
		bytes.fill(value)
		compared += 1
		if candidate_hex(bytes) != SimHash.fnv1a64_hex(bytes):
			failures += 1
			print("HASH_PROBE_FAIL fill %d" % value)
	for size: int in [512, 1053, 2053]:
		var bytes: PackedByteArray = PackedByteArray()
		bytes.resize(size)
		for index: int in size:
			bytes[index] = random.randi_range(0, 255)
		var rounds: int = 2000
		var started: int = Time.get_ticks_usec()
		for round_index: int in rounds:
			SimHash.fnv1a64_hex(bytes)
		var current_usec: int = Time.get_ticks_usec() - started
		started = Time.get_ticks_usec()
		for round_index: int in rounds:
			candidate_hex(bytes)
		var candidate_usec: int = Time.get_ticks_usec() - started
		started = Time.get_ticks_usec()
		for round_index: int in rounds:
			SimHash.hash_bytes(bytes)
		var whole_usec: int = Time.get_ticks_usec() - started
		print("HASH_PROBE_TIME bytes=%d rounds=%d fnv_now_usec=%d candidate_usec=%d hash_bytes_usec=%d"
				% [size, rounds, current_usec, candidate_usec, whole_usec])
	print("HASH_PROBE compared=%d failures=%d" % [compared + vectors.size(), failures])
	quit(0 if failures == 0 else 1)


## The candidate: the value is `high * 2^40 + low` with `low` below 2^40 and `high` below 2^24.
## Times 2^40 + 0x1B3 modulo 2^64: `low` moves into `high` whole, and `high * 2^80` is gone.
func candidate_hex(bytes: PackedByteArray) -> String:
	var high: int = 0xCBF29C
	var low: int = 0xE484222325
	for byte: int in bytes:
		low ^= byte
		var product: int = low * PRIME_LOW
		high = (low + high * PRIME_LOW + (product >> 40)) & MASK_24
		low = product & MASK_40
	return "%08x%08x" % [((high << 8) | (low >> 32)) & MASK_32, low & MASK_32]
