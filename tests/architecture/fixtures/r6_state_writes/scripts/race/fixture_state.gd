class_name FixtureState
extends RefCounted
## Fixture of R6: the fields of a simulation state are its top-level `var` declarations.

var s: float = 0.0
var mode: int = 0
var racers: Array = []
var finished: bool = false


func helper() -> void:
	var local_only: int = 0
	print(local_only)
