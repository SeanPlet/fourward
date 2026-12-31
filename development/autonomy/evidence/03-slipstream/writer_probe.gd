extends SceneTree
## Evidence probe of task 03-slipstream, session 10 (not a suite, not part of any test run): would
## a `CanonicalWriter` with a write cursor be faster than the one that resizes its bytes per value?
## The same 330 values (2100 bytes, about the snapshot of a race of four) are written by
## `CursorWriter` below (the form that was tried in `scripts/core/canonical_writer.gd` and NOT
## kept) and by `ResizingWriter` (the write functions of the writer of the tree, HEAD fc17aa1),
## the best of nine timings of 1000 rounds each, and the bytes of the two are compared. The
## snapshot of a race of one racer and of four is timed the same way with the writer of the tree.
## Started with
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/writer_probe.gd

const Draft := preload("res://tests/flow/draft_kit.gd")

const ROUNDS: int = 1000
const ATTEMPTS: int = 9


## The form that was tried: a buffer that doubles, and a cursor.
class CursorWriter:
	extends RefCounted

	var _bytes: PackedByteArray = PackedByteArray()
	var _size: int = 0
	var _capacity: int = 0

	func write_bool(value: bool) -> void:
		if _size >= _capacity:
			_grow(1)
		_bytes.encode_u8(_size, 1 if value else 0)
		_size += 1

	func write_s32(value: int) -> void:
		if _size + 4 > _capacity:
			_grow(4)
		_bytes.encode_s32(_size, value)
		_size += 4

	func write_s64(value: int) -> void:
		if _size + 8 > _capacity:
			_grow(8)
		_bytes.encode_s64(_size, value)
		_size += 8

	func write_f64(value: float) -> void:
		if _size + 8 > _capacity:
			_grow(8)
		_bytes.encode_double(_size, value)
		_size += 8

	func to_bytes() -> PackedByteArray:
		return _bytes.slice(0, _size)

	func _grow(needed: int) -> void:
		_capacity = maxi(maxi(_capacity * 2, 256), _size + needed)
		_bytes.resize(_capacity)


## The write functions of the writer of the tree (HEAD fc17aa1), value for value.
class ResizingWriter:
	extends RefCounted

	var _bytes: PackedByteArray = PackedByteArray()

	func write_bool(value: bool) -> void:
		var offset: int = _bytes.size()
		_bytes.resize(offset + 1)
		_bytes.encode_u8(offset, 1 if value else 0)

	func write_s32(value: int) -> void:
		var offset: int = _bytes.size()
		_bytes.resize(offset + 4)
		_bytes.encode_s32(offset, value)

	func write_s64(value: int) -> void:
		var offset: int = _bytes.size()
		_bytes.resize(offset + 8)
		_bytes.encode_s64(offset, value)

	func write_f64(value: float) -> void:
		var offset: int = _bytes.size()
		_bytes.resize(offset + 8)
		_bytes.encode_double(offset, value)

	func to_bytes() -> PackedByteArray:
		return _bytes.duplicate()


func _initialize() -> void:
	var failures: int = 0
	var cursor_usec: int = 1 << 40
	var resizing_usec: int = 1 << 40
	var cursor_bytes: PackedByteArray = PackedByteArray()
	var resizing_bytes: PackedByteArray = PackedByteArray()
	for attempt: int in ATTEMPTS:
		var started: int = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			var writer: CursorWriter = CursorWriter.new()
			for index: int in 30:
				writer.write_s32(index)
				writer.write_s64(index * 77)
				writer.write_s64(-index)
				for inner: int in 6:
					writer.write_f64(float(index) * 0.25 + float(inner))
				writer.write_bool(index % 2 == 0)
				writer.write_bool(index % 3 == 0)
			cursor_bytes = writer.to_bytes()
		cursor_usec = mini(cursor_usec, Time.get_ticks_usec() - started)
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			var writer: ResizingWriter = ResizingWriter.new()
			for index: int in 30:
				writer.write_s32(index)
				writer.write_s64(index * 77)
				writer.write_s64(-index)
				for inner: int in 6:
					writer.write_f64(float(index) * 0.25 + float(inner))
				writer.write_bool(index % 2 == 0)
				writer.write_bool(index % 3 == 0)
			resizing_bytes = writer.to_bytes()
		resizing_usec = mini(resizing_usec, Time.get_ticks_usec() - started)
	if cursor_bytes != resizing_bytes or cursor_bytes.size() != 2100:
		failures += 1
		print("WRITER_PROBE_FAIL the bytes of the two writers differ, or their length is not 2100")
	print("WRITER_PROBE values=330 bytes=%d rounds=%d best_of=%d cursor_usec=%d resizing_usec=%d"
			% [cursor_bytes.size(), ROUNDS, ATTEMPTS, cursor_usec, resizing_usec])
	var no_inputs: Array[InputFrame] = []
	for slots: PackedInt32Array in [PackedInt32Array([0]), PackedInt32Array([0, 1, 2, 3])]:
		var simulation: RaceSimulation = Draft.race(60, slots)
		for tick: int in 120:
			simulation.step(no_inputs)
		var bytes: PackedByteArray = simulation.snapshot()
		var snapshot_usec: int = 1 << 40
		for attempt: int in ATTEMPTS:
			var started: int = Time.get_ticks_usec()
			for round_index: int in ROUNDS:
				bytes = simulation.snapshot()
			snapshot_usec = mini(snapshot_usec, Time.get_ticks_usec() - started)
		print("WRITER_PROBE racers=%d bytes=%d rounds=%d best_of=%d snapshot_usec=%d hash=%s"
				% [slots.size(), bytes.size(), ROUNDS, ATTEMPTS, snapshot_usec,
				SimHash.fnv1a64_hex(bytes)])
	print("WRITER_PROBE failures=%d" % failures)
	quit(0 if failures == 0 else 1)
