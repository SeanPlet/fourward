class_name CleanTypes
extends RefCounted
## Fixture: everything here is allowed in a simulation folder. A comment may name Node, Input,
## Time and randi() without being a finding.

const NOTE: String = "A string may name Node, OS.get_name() and res://resources/movement/a.tres"
const LONG_NOTE: String = """Even a long text
with Engine and $Path and # no comment
is only text."""

var frame: InputFrame = null
var generator: RandomNumberGenerator = null
var data: Resource = null
var input_count: int = 0  # Input in a trailing comment
var time_left: float = 0.0


func draw(source: RandomNumberGenerator) -> int:
	source.seed = 5
	var first: int = source.randi()
	var second: int = source.randi_range(0, 3)
	return first + second + input_count


func escaped() -> String:
	return "a quote \" then Node" + 'single \' Input' + r"raw \" OS" + &"Time"
