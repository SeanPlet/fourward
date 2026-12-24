class_name InputContextState
extends RefCounted
## Which input context is active (docs/TECHNICAL_PLAN.md TD-037; risk TR-15; KI-017). The
## application shell owns one and hands it to its screens through the typed context.
##
## `MENU`: the interface has the devices. The race sampler takes no event and produces no
## action, so Space activates a focused control and never starts a jump.
## `RACE`: the race sampler takes the events of its actions and marks them as handled, so a
## jump never activates a control.

signal changed(context: Context)

enum Context { MENU, RACE }

var _current: Context = Context.MENU


func get_context() -> Context:
	return _current


func is_race() -> bool:
	return _current == Context.RACE


## Makes a context the active one. `changed` is emitted only when it really changes.
func set_context(context: Context) -> void:
	if context == _current:
		return
	_current = context
	changed.emit(context)
