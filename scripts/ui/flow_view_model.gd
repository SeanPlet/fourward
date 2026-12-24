class_name FlowViewModel
extends RefCounted
## The view model of the FLOW panel (08 section 5, bottom left). FLOW is built by Phase 02
## (01_FLOW_AND_MOVEMENT.md); until then the model has no source, holds no value and the panel
## shows its empty state. It never shows an invented number (MASTER section 10: "Use actual
## host-confirmed race state, not the example numbers from the images").
##
## Phase 02 hands over a source: a callable `source(state: RaceState, slot: int) -> float` that
## reads the FLOW of a racer from a state copy. From then on `update` takes the value from it.

signal changed

var _source: Callable = Callable()
var _value: float = 0.0
var _has_value: bool = false


## Sets the source of the value, or removes it with an empty callable. The value is taken at
## the next `update`.
func set_source(source: Callable) -> void:
	_source = source
	if not _source.is_valid() and _has_value:
		_has_value = false
		changed.emit()


func has_source() -> bool:
	return _source.is_valid()


## True once a source gave a value.
func has_value() -> bool:
	return _has_value


## The FLOW value of the local racer; null while the model has none.
func get_value() -> Variant:
	return _value if _has_value else null


## Forgets the value of the race before.
func clear() -> void:
	if _has_value:
		_has_value = false
		changed.emit()


func update(state: RaceState, slot: int) -> void:
	if state == null or not _source.is_valid():
		return
	var value: float = float(_source.call(state, slot))
	if not _has_value or value != _value:
		_value = value
		_has_value = true
		changed.emit()
