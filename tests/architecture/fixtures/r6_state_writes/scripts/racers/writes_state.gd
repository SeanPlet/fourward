extends Node3D
## Fixture of R6: a presentation script that writes simulation state, and lines that do not.

var _speed: float = 0.0
var mode: int = 0


func draw(motion: Object, racer: Object, state: Object) -> void:
	motion.s = 1.0
	racer.motion.mode += 1
	state.racers[0] = null
	racer . finished = true
	motion.copy_from(racer)
	motion.set("s", 2.0)
	if motion.s == 1.0 and motion.mode != 2 and motion.s <= 3.0 and motion.s >= 0.0:
		_speed = motion.s
	var read_only: float = motion.s
	mode = 3
	visible = racer.finished
	position.x = read_only
	# motion.s = 5.0 in a comment
	print("motion.s = 5.0 in a string")
	motion.local_only = 1
	motion.s -= _speed
	state.racers[1].finished = false
