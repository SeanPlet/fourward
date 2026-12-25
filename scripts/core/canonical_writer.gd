class_name CanonicalWriter
extends RefCounted
## Writes values in the canonical byte layout: fixed width, little-endian, in the order of the
## calls. Equal sequences of values give equal bytes, so the bytes can be hashed and compared
## (docs/ARCHITECTURE.md section 4). `CanonicalReader` reads them back.
##
## Every snapshot and every state hash writes the whole state through these functions: each one
## grows the bytes and encodes its value itself, without a further call.

var _bytes: PackedByteArray = PackedByteArray()


## One byte: 0 or 1.
func write_bool(value: bool) -> void:
	var offset: int = _bytes.size()
	_bytes.resize(offset + 1)
	_bytes.encode_u8(offset, 1 if value else 0)


## One byte, 0 to 255.
func write_u8(value: int) -> void:
	var offset: int = _bytes.size()
	_bytes.resize(offset + 1)
	_bytes.encode_u8(offset, value & 0xFF)


## Four bytes, two's complement, for lengths and counts: -2147483648 to 2147483647. A value
## outside that range would lose its high bits, so a field of type `int` is written with
## `write_s64`.
func write_s32(value: int) -> void:
	var offset: int = _bytes.size()
	_bytes.resize(offset + 4)
	_bytes.encode_s32(offset, value)


## Eight bytes, two's complement.
func write_s64(value: int) -> void:
	var offset: int = _bytes.size()
	_bytes.resize(offset + 8)
	_bytes.encode_s64(offset, value)


## Eight bytes, IEEE 754 binary64. The bit pattern is kept as it is.
func write_f64(value: float) -> void:
	var offset: int = _bytes.size()
	_bytes.resize(offset + 8)
	_bytes.encode_double(offset, value)


## The number of bytes as `write_s32`, then the bytes.
func write_bytes(value: PackedByteArray) -> void:
	write_s32(value.size())
	_bytes.append_array(value)


## UTF-8, written like `write_bytes`.
func write_string(value: String) -> void:
	write_bytes(value.to_utf8_buffer())


func size() -> int:
	return _bytes.size()


## A copy of the bytes written so far.
func to_bytes() -> PackedByteArray:
	return _bytes.duplicate()
