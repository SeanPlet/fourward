extends Node
## Fixture of R6 for scripts/audio: an audio script that writes simulation state, and lines that
## only read it or set the members of a player.

var _level: float = 0.0


func on_state(state: Object, racer: Object, player: Object) -> void:
	racer.finished = true
	state.racers[0].mode = 2
	racer.motion.s += 1.0
	racer.set_deferred("finished", false)
	player.volume_db = -6.0
	player.pitch_scale = 1.5
	if racer.finished and racer.motion.s >= 0.0:
		_level = racer.motion.s
	# racer.finished = false in a comment
