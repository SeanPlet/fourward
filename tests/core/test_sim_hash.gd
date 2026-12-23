extends "res://tests/harness/suite.gd"
## The project-owned integer hash (docs/TECHNICAL_PLAN.md TD-003 and TD-029). Its two stages are
## compared with published values: FNV-1a 64 with the test vectors of the FNV reference code, and
## the finalizer with the first outputs of splitmix64 for seed 0. The limb multiplication is
## compared with a second implementation and with the native product where that cannot overflow.

const SEED: int = 20261223
const MASK_32: int = 0xFFFFFFFF
## The increment of splitmix64, 0x9E3779B97F4A7C15, as two limbs.
const GOLDEN_HIGH: int = 0x9E3779B9
const GOLDEN_LOW: int = 0x7F4A7C15


func test_fnv1a64_gives_the_published_test_vectors() -> void:
	check_eq(SimHash.fnv1a64_hex(PackedByteArray()), "cbf29ce484222325", "the empty input")
	check_eq(SimHash.fnv1a64_hex("a".to_utf8_buffer()), "af63dc4c8601ec8c", "the text a")
	check_eq(SimHash.fnv1a64_hex("foobar".to_utf8_buffer()), "85944171f73967e8", "the text foobar")


func test_the_finalizer_gives_the_first_outputs_of_splitmix64_for_seed_0() -> void:
	# Output n of splitmix64 for seed 0 is the finalizer of n times the increment, modulo 2^64.
	var expected: PackedStringArray = [
		"e220a8397b1dcdaf", "6e789e6aa1b965f4", "06c45d188009454f", "f88bb8a8724c81ec"]
	var high: int = 0
	var low: int = 0
	for index: int in expected.size():
		low += GOLDEN_LOW
		high = (high + GOLDEN_HIGH + (low >> 32)) & MASK_32
		low &= MASK_32
		check_eq(SimHash.mix64_hex(high, low), expected[index], "output %d" % (index + 1))


func test_the_limb_product_equals_the_native_product_where_that_cannot_overflow() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED
	var mismatches: int = 0
	for index: int in 2000:
		# Below 2^31 times below 2^32 stays below 2^63.
		var a: int = generator.randi() >> 1
		var b: int = generator.randi()
		var product: int = a * b
		if SimHash.mul32_low(a, b) != product & MASK_32:
			mismatches += 1
		if SimHash.mul32_high(a, b) != product >> 32:
			mismatches += 1
		if SimHash.mul32_low(b, a) != product & MASK_32:
			mismatches += 1
		if SimHash.mul32_high(b, a) != product >> 32:
			mismatches += 1
	check_eq(mismatches, 0, "products that differ from the native product")


func test_the_limb_product_is_right_for_operands_up_to_32_bits() -> void:
	# Hand-computed: (2^32 - 1)^2 = 0xFFFFFFFE00000001, 2^31 * 2^31 = 2^62,
	# (2^32 - 1) * 2^31 = 0x7FFFFFFF80000000.
	check_eq(SimHash.mul32_high(0xFFFFFFFF, 0xFFFFFFFF), 0xFFFFFFFE, "high of (2^32 - 1)^2")
	check_eq(SimHash.mul32_low(0xFFFFFFFF, 0xFFFFFFFF), 1, "low of (2^32 - 1)^2")
	check_eq(SimHash.mul32_high(0x80000000, 0x80000000), 0x40000000, "high of 2^31 * 2^31")
	check_eq(SimHash.mul32_low(0x80000000, 0x80000000), 0, "low of 2^31 * 2^31")
	check_eq(SimHash.mul32_high(0xFFFFFFFF, 0x80000000), 0x7FFFFFFF, "high of (2^32 - 1) * 2^31")
	check_eq(SimHash.mul32_low(0xFFFFFFFF, 0x80000000), 0x80000000, "low of (2^32 - 1) * 2^31")
	check_eq(SimHash.mul32_high(0, 0xFFFFFFFF), 0, "high of 0 * (2^32 - 1)")
	check_eq(SimHash.mul32_low(1, 0xFFFFFFFF), 0xFFFFFFFF, "low of 1 * (2^32 - 1)")
	# Full-range operands against a second implementation that works on 16-bit digits.
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED + 1
	var mismatches: int = 0
	for index: int in 2000:
		var a: int = generator.randi()
		var b: int = generator.randi()
		var digits: PackedInt64Array = product_by_digits(a, b)
		if SimHash.mul32_high(a, b) != digits[0] or SimHash.mul32_low(a, b) != digits[1]:
			mismatches += 1
	check_eq(mismatches, 0, "products that differ from the product by 16-bit digits")


func test_a_hash_is_never_negative_and_has_sixteen_hexadecimal_digits() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED + 2
	var negative: int = 0
	var wrong_text: int = 0
	for length: int in 200:
		var value: int = SimHash.hash_bytes(random_bytes(generator, length))
		if value < 0:
			negative += 1
		var text: String = SimHash.to_hex(value)
		if text.length() != 16 or not text.is_valid_hex_number() or text.hex_to_int() != value:
			wrong_text += 1
	check_eq(negative, 0, "negative hashes")
	check_eq(wrong_text, 0, "hashes whose text is not sixteen digits that give the value back")
	check_eq(SimHash.to_hex(0), "0000000000000000", "text of 0")
	check_eq(SimHash.to_hex(0x7FFFFFFFFFFFFFFF), "7fffffffffffffff", "text of the largest hash")
	check_eq(SimHash.to_hex(0x0123456789ABCDEF), "0123456789abcdef", "text of a mixed value")


func test_hash_bytes_is_the_finalizer_of_fnv1a64_without_the_top_bit() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED + 3
	for length: int in [0, 1, 7, 8, 9, 86, 300]:
		var bytes: PackedByteArray = random_bytes(generator, length)
		var fnv: String = SimHash.fnv1a64_hex(bytes)
		var mixed: String = SimHash.mix64_hex(fnv.substr(0, 8).hex_to_int(),
				fnv.substr(8, 8).hex_to_int())
		var expected: int = ((mixed.substr(0, 8).hex_to_int() & 0x7FFFFFFF) << 32
				| mixed.substr(8, 8).hex_to_int())
		check_eq(SimHash.hash_bytes(bytes), expected, "hash of %d bytes" % length)


func test_pinned_hashes() -> void:
	# Regression pins: a change of the hash would change every seed derived from it and every
	# pinned state hash. The values were printed by this implementation after its two stages
	# had passed the published vectors above.
	check_eq(SimHash.to_hex(SimHash.hash_bytes(PackedByteArray())), "752a15e9a9b5e89b", "no byte")
	check_eq(SimHash.to_hex(SimHash.hash_bytes("a".to_utf8_buffer())), "02c0bdbf481420f8",
			"the text a")
	check_eq(SimHash.to_hex(SimHash.hash_bytes("fourward".to_utf8_buffer())),
			"19e2f3d2f5e272ad", "the text fourward")


func test_equal_bytes_give_equal_hashes_and_the_input_is_not_changed() -> void:
	var bytes: PackedByteArray = "metro madness".to_utf8_buffer()
	var copy: PackedByteArray = bytes.duplicate()
	var first: int = SimHash.hash_bytes(bytes)
	check_eq(SimHash.hash_bytes(copy), first, "hash of an equal array")
	check_eq(SimHash.hash_bytes(bytes), first, "hash of the same array, second call")
	check_eq(bytes, copy, "the array after hashing")


func test_a_change_of_any_single_bit_changes_the_hash() -> void:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED + 4
	var bytes: PackedByteArray = random_bytes(generator, 48)
	var seen: Dictionary[int, bool] = {SimHash.hash_bytes(bytes): true}
	for index: int in bytes.size():
		for bit: int in 8:
			var changed: PackedByteArray = bytes.duplicate()
			changed[index] = changed[index] ^ (1 << bit)
			seen[SimHash.hash_bytes(changed)] = true
	check_eq(seen.size(), 1 + bytes.size() * 8, "different hashes of the array and its variants")


func test_the_hash_depends_on_length_and_order() -> void:
	var empty: int = SimHash.hash_bytes(PackedByteArray())
	var one_zero: int = SimHash.hash_bytes(PackedByteArray([0]))
	var two_zeros: int = SimHash.hash_bytes(PackedByteArray([0, 0]))
	check_ne(one_zero, empty, "one zero byte against no byte")
	check_ne(two_zeros, one_zero, "two zero bytes against one")
	var forward: int = SimHash.hash_bytes(PackedByteArray([1, 2]))
	var backward: int = SimHash.hash_bytes(PackedByteArray([2, 1]))
	check_ne(forward, backward, "the same bytes in another order")


func random_bytes(generator: RandomNumberGenerator, length: int) -> PackedByteArray:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(length)
	for index: int in length:
		bytes[index] = generator.randi() & 0xFF
	return bytes


## The 64-bit product of two values below 2^32 as [high limb, low limb], by schoolbook
## multiplication on 16-bit digits. No intermediate value exceeds 32 bits.
func product_by_digits(a: int, b: int) -> PackedInt64Array:
	var a_digits: PackedInt64Array = PackedInt64Array([a & 0xFFFF, a >> 16])
	var b_digits: PackedInt64Array = PackedInt64Array([b & 0xFFFF, b >> 16])
	var digits: PackedInt64Array = PackedInt64Array([0, 0, 0, 0])
	for i: int in 2:
		var carry: int = 0
		for j: int in 2:
			var value: int = digits[i + j] + a_digits[i] * b_digits[j] + carry
			digits[i + j] = value & 0xFFFF
			carry = value >> 16
		digits[i + 2] = carry
	return PackedInt64Array([(digits[3] << 16) | digits[2], (digits[1] << 16) | digits[0]])
