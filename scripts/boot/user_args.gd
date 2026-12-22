class_name UserArgs
extends RefCounted
## Command-line user arguments: everything after `--` on the engine command line, parsed once
## (docs/TECHNICAL_PLAN.md TD-014 item 3 and TD-021).
## Read them with `UserArgs.new(OS.get_cmdline_user_args())`.
##
## Forms:  `--name=value`  an option with a value;  `--name`  a flag (its value is the empty text).
## Any other token is a positional argument. A name given twice is a problem; the last value wins.
##
## This file is also loaded by path from `tests/run_all.gd`. It therefore never uses its own class
## name in an expression: that would not compile while the editor's class cache is out of date.

var _values: Dictionary[String, String] = {}
var _positional: PackedStringArray = PackedStringArray()
var _problems: PackedStringArray = PackedStringArray()


func _init(arguments: PackedStringArray = PackedStringArray()) -> void:
	for argument: String in arguments:
		if not argument.begins_with("--") or argument.length() <= 2:
			_positional.append(argument)
			continue
		var body: String = argument.substr(2)
		var separator: int = body.find("=")
		var option_name: String = body if separator < 0 else body.substr(0, separator)
		var value: String = "" if separator < 0 else body.substr(separator + 1)
		if option_name == "":
			_problems.append("argument without a name: %s" % argument)
			continue
		if _values.has(option_name):
			_problems.append("argument given twice: --%s" % option_name)
		_values[option_name] = value


func has(option_name: String) -> bool:
	return _values.has(option_name)


func get_text(option_name: String, fallback: String = "") -> String:
	return _values.get(option_name, fallback)


## The value as a whole number. A missing option gives `fallback`. A value that is not a whole
## number also gives `fallback` and is recorded as a problem.
func get_int(option_name: String, fallback: int = 0) -> int:
	if not _values.has(option_name):
		return fallback
	var value: String = _values[option_name]
	if not value.is_valid_int():
		_problems.append("--%s needs a whole number, got \"%s\"" % [option_name, value])
		return fallback
	return value.to_int()


## The value as a number. Rules as for `get_int`.
func get_float(option_name: String, fallback: float = 0.0) -> float:
	if not _values.has(option_name):
		return fallback
	var value: String = _values[option_name]
	if not value.is_valid_float():
		_problems.append("--%s needs a number, got \"%s\"" % [option_name, value])
		return fallback
	return value.to_float()


## Names of the options that are present, in the order given.
func names() -> PackedStringArray:
	return PackedStringArray(_values.keys())


## Options that are present but not in `known`. A caller reports them, so that a typing error on the
## command line is not ignored silently.
func unknown_names(known: PackedStringArray) -> PackedStringArray:
	var unknown: PackedStringArray = PackedStringArray()
	for option_name: String in _values:
		if not known.has(option_name):
			unknown.append(option_name)
	return unknown


func positional() -> PackedStringArray:
	return _positional.duplicate()


## Everything that was wrong with the arguments so far (malformed, repeated, not a number).
func problems() -> PackedStringArray:
	return _problems.duplicate()
