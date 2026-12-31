class_name SimHash
extends RefCounted
## Project-owned integer hash (docs/TECHNICAL_PLAN.md TD-003): FNV-1a 64 over the bytes, then the
## finalizer of splitmix64. It hashes the canonical bytes of a state and derives the seeds of the
## random streams. No engine hash function is used.
##
## All arithmetic is done on 32-bit limbs: no intermediate value exceeds 63 bits, so the result
## does not depend on how the engine treats integer overflow. The result keeps the low 63 bits
## and is never negative. Write it to a log with `to_hex`: a JSON number cannot hold it exactly.

const MASK_16: int = 0xFFFF
const MASK_31: int = 0x7FFFFFFF
const MASK_32: int = 0xFFFFFFFF
## FNV-1a 64 offset basis 0xCBF29CE484222325, as two limbs.
const FNV_OFFSET_HIGH: int = 0xCBF29CE4
const FNV_OFFSET_LOW: int = 0x84222325
## The FNV-1a 64 prime 0x100000001B3 is 2^40 plus this value.
const FNV_PRIME_LOW: int = 0x1B3
## The two multipliers of the splitmix64 finalizer, as limbs.
const MIX_A_HIGH: int = 0xBF58476D
const MIX_A_LOW: int = 0x1CE4E5B9
const MIX_B_HIGH: int = 0x94D049BB
const MIX_B_LOW: int = 0x133111EB


static var probe: PackedInt64Array = _probe_slots()  # MUTATION PROBE


static func _probe_slots() -> PackedInt64Array:  # MUTATION PROBE
	var slots: PackedInt64Array = PackedInt64Array()
	slots.resize(24)
	return slots


static func hash_bytes(bytes: PackedByteArray) -> int:  # MUTATION PROBE
	var started: int = Time.get_ticks_usec()
	var value: int = _probed_hash_bytes(bytes)
	probe[0] += 1
	probe[1] += bytes.size()
	probe[2] += Time.get_ticks_usec() - started
	return value


## The hash of the bytes: 0 to 2^63 - 1. Equal bytes give equal hashes on every run.
static func _probed_hash_bytes(bytes: PackedByteArray) -> int:  # MUTATION PROBE
	var limbs: PackedInt64Array = _fnv1a64(bytes)
	limbs = _mix64(limbs[0], limbs[1])
	return ((limbs[0] & MASK_31) << 32) | limbs[1]


## Sixteen hexadecimal digits of a hash.
static func to_hex(hash_value: int) -> String:
	return "%08x%08x" % [(hash_value >> 32) & MASK_32, hash_value & MASK_32]


## The plain FNV-1a 64 of the bytes as sixteen hexadecimal digits: the first stage of
## `hash_bytes`, exposed so that a test can compare it with the published test vectors.
static func fnv1a64_hex(bytes: PackedByteArray) -> String:
	var limbs: PackedInt64Array = _fnv1a64(bytes)
	return "%08x%08x" % [limbs[0], limbs[1]]


## The splitmix64 finalizer of the 64-bit value `high * 2^32 + low` as sixteen hexadecimal
## digits: the second stage of `hash_bytes`, exposed for the same reason.
static func mix64_hex(high: int, low: int) -> String:
	var limbs: PackedInt64Array = _mix64(high & MASK_32, low & MASK_32)
	return "%08x%08x" % [limbs[0], limbs[1]]


## The low 32 bits of the product of two values below 2^32.
static func mul32_low(a: int, b: int) -> int:
	return ((a & MASK_16) * b + ((((a >> 16) * b) & MASK_16) << 16)) & MASK_32


## The high 32 bits of the 64-bit product of two values below 2^32.
static func mul32_high(a: int, b: int) -> int:
	return ((((a & MASK_16) * b) >> 16) + (a >> 16) * b) >> 16


static func _fnv1a64(bytes: PackedByteArray) -> PackedInt64Array:
	var high: int = FNV_OFFSET_HIGH
	var low: int = FNV_OFFSET_LOW
	for byte: int in bytes:
		low ^= byte
		# Times 2^40 + FNV_PRIME_LOW, modulo 2^64: the shifted part reaches the high limb only.
		var low_product: int = low * FNV_PRIME_LOW
		high = (high * FNV_PRIME_LOW + (low_product >> 32) + ((low << 8) & MASK_32)) & MASK_32
		low = low_product & MASK_32
	return PackedInt64Array([high, low])


static func _mix64(high: int, low: int) -> PackedInt64Array:
	# z ^= z >> 30
	low ^= (low >> 30) | ((high << 2) & MASK_32)
	high ^= high >> 30
	# z *= 0xBF58476D1CE4E5B9
	var next_high: int = (mul32_high(low, MIX_A_LOW) + mul32_low(high, MIX_A_LOW)
			+ mul32_low(low, MIX_A_HIGH)) & MASK_32
	low = mul32_low(low, MIX_A_LOW)
	high = next_high
	# z ^= z >> 27
	low ^= (low >> 27) | ((high << 5) & MASK_32)
	high ^= high >> 27
	# z *= 0x94D049BB133111EB
	next_high = (mul32_high(low, MIX_B_LOW) + mul32_low(high, MIX_B_LOW)
			+ mul32_low(low, MIX_B_HIGH)) & MASK_32
	low = mul32_low(low, MIX_B_LOW)
	high = next_high
	# z ^= z >> 31
	low ^= (low >> 31) | ((high << 1) & MASK_32)
	high ^= high >> 31
	return PackedInt64Array([high, low])
