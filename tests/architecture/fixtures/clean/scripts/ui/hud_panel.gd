class_name HudPanel
extends Control
## Fixture: a presentation script may use everything.


func _process(_delta: float) -> void:
	if Input.is_action_pressed("ui_accept"):
		get_tree().quit()
	var _now: int = Time.get_ticks_msec() + randi()
