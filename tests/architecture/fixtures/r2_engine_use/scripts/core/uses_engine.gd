class_name UsesEngine
extends Node
## Fixture: the lines listed in tests/architecture/test_architecture_scan.gd break rule R2.

var started_msec: int = Time.get_ticks_msec()
var roll: int = randi()
var pressed: bool = Input.is_action_pressed("ui_accept")
var generator: RandomNumberGenerator = RandomNumberGenerator.new()
var order: Array[int] = [1, 2, 3]


func mix() -> void:
	order.shuffle()
	var _one: int = order.pick_random()
	var _frames: int = Engine.get_process_frames()
	var _name: String = OS.get_name()
	var _value: Variant = ProjectSettings.get_setting("a/b")
	get_tree().quit()
	seed(5)
	var _timer: Timer = $Timer
	var _file: FileAccess = null
	GameState.reset()
	var _drawn: int = generator.randi() + generator.randi_range(0, 3)
	generator.seed = 7
