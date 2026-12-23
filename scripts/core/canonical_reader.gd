class_name CanonicalReader
extends RefCounted
## Reads what `CanonicalWriter` wrote, with bounds checks. A read past the end, a length that
## does not fit and a boolean byte other than 0 or 1 set the error flag and give a zero value;
## every later read fails too. The caller checks `has_error()` once, after its last read.
## The reader does not copy the bytes: they must not change while it reads.

var _bytes: PackedByteArray = PackedByteArray()
var _offset: int = 0
var _failed: bool = false


func _init(bytes: PackedByteArray) -> void:
	_bytes = bytes


func read_bool() -> bool:
	var value: int = read_u8()
	if value > 1:
		_failed = true
		return false
	return value == 1


func read_u8() -> int:
	var offset: int = _take(1)
	return 0 if offset < 0 else _bytes.decode_u8(offset)


func read_s32() -> int:
	var offset: int = _take(4)
	return 0 if offset < 0 else _bytes.decode_s32(offset)


func read_s64() -> int:
	var offset: int = _take(8)
	return 0 if offset < 0 else _bytes.decode_s64(offset)


func read_f64() -> float:
	var offset: int = _take(8)
	return 0.0 if offset < 0 else _bytes.decode_double(offset)


func read_bytes() -> PackedByteArray:
	var count: int = read_s32()
	var offset: int = _take(count)
	if offset < 0:
		return PackedByteArray()
	return _bytes.slice(offset, offset + count)


func read_string() -> String:
	return read_bytes().get_string_from_utf8()


## True once any read has failed.
func has_error() -> bool:
	return _failed


## Bytes that have not been read yet.
func remaining() -> int:
	return _bytes.size() - _offset


## True if every byte has been read and no read has failed.
func is_at_end() -> bool:
	return not _failed and _offset == _bytes.size()


## The offset of `count` readable bytes, or -1 after marking the reader as failed.
func _take(count: int) -> int:
	if _failed or count < 0 or count > _bytes.size() - _offset:
		_failed = true
		return -1
	var offset: int = _offset
	_offset += count
	return offset
