class_name CanonicalReader
extends RefCounted
## Reads what `CanonicalWriter` wrote, with bounds checks. A read past the end, a length that
## does not fit, a boolean byte other than 0 or 1 and a text that the writer could not have
## written set the error flag and give a zero value; every later read fails too. The caller
## checks `has_error()` once, after its last read. The reader does not copy the bytes: they
## must not change while it reads.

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


## A text is read only from the one byte form that `write_string` gives it
## (`is_canonical_text`). Anything else fails: two different byte sequences never give the same
## text, and the engine's decoder, which reports every malformed byte on the error output and
## replaces it, never sees such bytes.
func read_string() -> String:
	var bytes: PackedByteArray = read_bytes()
	if _failed or not is_canonical_text(bytes):
		_failed = true
		return ""
	var text: String = bytes.get_string_from_utf8()
	# A last guard that no known input reaches: whatever the engine's decoder does, a text is
	# returned only if `write_string` gives back exactly the bytes it was read from.
	if text.to_utf8_buffer() != bytes:
		_failed = true
		return ""
	return text


## True once any read has failed.
func has_error() -> bool:
	return _failed


## Bytes that have not been read yet.
func remaining() -> int:
	return _bytes.size() - _offset


## True if every byte has been read and no read has failed.
func is_at_end() -> bool:
	return not _failed and _offset == _bytes.size()


## True if the bytes are the byte form of a text: well-formed UTF-8 as the Unicode Standard
## defines it (shortest forms only, no surrogate, nothing above U+10FFFF), without a NUL byte
## and without a byte order mark at the start. The engine's decoder would cut a text at the
## first and drop the second, so neither can come from `write_string`.
static func is_canonical_text(bytes: PackedByteArray) -> bool:
	var count: int = bytes.size()
	if count >= 3 and bytes[0] == 0xEF and bytes[1] == 0xBB and bytes[2] == 0xBF:
		return false
	var index: int = 0
	while index < count:
		var lead: int = bytes[index]
		index += 1
		if lead == 0x00:
			return false
		if lead < 0x80:
			continue
		# The number of bytes that follow, and the range of the first of them. It is narrower
		# after four lead bytes: that excludes the longer forms of a short code, the
		# surrogates and the codes above U+10FFFF.
		var following: int = 0
		var lowest: int = 0x80
		var highest: int = 0xBF
		if lead >= 0xC2 and lead <= 0xDF:
			following = 1
		elif lead >= 0xE0 and lead <= 0xEF:
			following = 2
			if lead == 0xE0:
				lowest = 0xA0
			elif lead == 0xED:
				highest = 0x9F
		elif lead >= 0xF0 and lead <= 0xF4:
			following = 3
			if lead == 0xF0:
				lowest = 0x90
			elif lead == 0xF4:
				highest = 0x8F
		else:
			return false
		if following > count - index:
			return false
		for position: int in following:
			var byte: int = bytes[index]
			index += 1
			if byte < lowest or byte > highest:
				return false
			lowest = 0x80
			highest = 0xBF
	return true


## The offset of `count` readable bytes, or -1 after marking the reader as failed.
func _take(count: int) -> int:
	if _failed or count < 0 or count > _bytes.size() - _offset:
		_failed = true
		return -1
	var offset: int = _offset
	_offset += count
	return offset
