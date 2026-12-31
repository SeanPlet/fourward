extends SceneTree
## Evidence probe of task 03-slipstream (not a suite, not part of any test run): where the time of
## a race test goes (a tick, the bytes of a state, the hash of those bytes), for a race of one
## racer and of four, and three forms of the FNV-1a 64 loop with the best of five timings each.
## Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/time_probe.gd

const Draft := preload("res://tests/flow/draft_kit.gd")

const MASK_24: int = 0xFFFFFF
const MASK_32: int = 0xFFFFFFFF
const MASK_40: int = 0xFFFFFFFFFF
const PRIME_LOW: int = 0x1B3
const ROUNDS: int = 1000


func _initialize() -> void:
	var failures: int = 0
	var no_inputs: Array[InputFrame] = []
	for slots: PackedInt32Array in [PackedInt32Array([0]), PackedInt32Array([0, 1, 2, 3])]:
		var simulation: RaceSimulation = Draft.race(60, slots)
		var started: int = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			simulation.step(no_inputs)
		var step_usec: int = Time.get_ticks_usec() - started
		var bytes: PackedByteArray = simulation.snapshot()
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			bytes = simulation.snapshot()
		var snapshot_usec: int = Time.get_ticks_usec() - started
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			simulation.state_hash()
		var state_hash_usec: int = Time.get_ticks_usec() - started
		var now_usec: int = 1 << 40
		var single_usec: int = 1 << 40
		var paired_usec: int = 1 << 40
		for attempt: int in 5:
			started = Time.get_ticks_usec()
			for round_index: int in ROUNDS:
				SimHash.fnv1a64_hex(bytes)
			now_usec = mini(now_usec, Time.get_ticks_usec() - started)
			started = Time.get_ticks_usec()
			for round_index: int in ROUNDS:
				single_hex(bytes)
			single_usec = mini(single_usec, Time.get_ticks_usec() - started)
			started = Time.get_ticks_usec()
			for round_index: int in ROUNDS:
				paired_hex(bytes)
			paired_usec = mini(paired_usec, Time.get_ticks_usec() - started)
		print("TIME_PROBE racers=%d bytes=%d rounds=%d step_usec=%d snapshot_usec=%d "
				% [slots.size(), bytes.size(), ROUNDS, step_usec, snapshot_usec]
				+ "state_hash_usec=%d fnv_now_usec=%d fnv_single_usec=%d fnv_paired_usec=%d"
				% [state_hash_usec, now_usec, single_usec, paired_usec])
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 20261231
	var compared: int = 0
	for length: int in 2101:
		var bytes: PackedByteArray = PackedByteArray()
		bytes.resize(length)
		for index: int in length:
			bytes[index] = random.randi_range(0, 255)
		compared += 1
		var expected: String = SimHash.fnv1a64_hex(bytes)
		if single_hex(bytes) != expected or paired_hex(bytes) != expected:
			failures += 1
			print("TIME_PROBE_FAIL length %d" % length)
	for value: int in [0, 255]:
		for length: int in [4095, 4096]:
			var bytes: PackedByteArray = PackedByteArray()
			bytes.resize(length)
			bytes.fill(value)
			compared += 1
			var expected: String = SimHash.fnv1a64_hex(bytes)
			if single_hex(bytes) != expected or paired_hex(bytes) != expected:
				failures += 1
				print("TIME_PROBE_FAIL fill %d length %d" % [value, length])
	print("TIME_PROBE compared=%d failures=%d" % [compared, failures])
	quit(0 if failures == 0 else 1)


## One byte per pass, the value split at bit 40 (the exponent of the FNV prime 2^40 + 0x1B3).
func single_hex(bytes: PackedByteArray) -> String:
	var high: int = 0xCBF29C
	var low: int = 0xE484222325
	for byte: int in bytes:
		low ^= byte
		var product: int = low * PRIME_LOW
		high = (low + high * PRIME_LOW + (product >> 40)) & MASK_24
		low = product & MASK_40
	return "%08x%08x" % [((high << 8) | (low >> 32)) & MASK_32, low & MASK_32]


## Two bytes per pass, the limbs reduced once per pass: no value reaches 2^58.
func paired_hex(bytes: PackedByteArray) -> String:
	var high: int = 0xCBF29C
	var low: int = 0xE484222325
	var size: int = bytes.size()
	var paired: int = size - (size & 1)
	for index: int in range(0, paired, 2):
		low ^= bytes[index]
		high = low + high * PRIME_LOW
		low = (low * PRIME_LOW) ^ bytes[index + 1]
		high = low + high * PRIME_LOW
		low *= PRIME_LOW
		high = (high + (low >> 40)) & MASK_24
		low &= MASK_40
	if paired < size:
		low ^= bytes[paired]
		var product: int = low * PRIME_LOW
		high = (low + high * PRIME_LOW + (product >> 40)) & MASK_24
		low = product & MASK_40
	return "%08x%08x" % [((high << 8) | (low >> 32)) & MASK_32, low & MASK_32]
