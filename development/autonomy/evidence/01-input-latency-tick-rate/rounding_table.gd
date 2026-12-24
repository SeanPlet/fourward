extends SceneTree
## Evidence script of task 01-input-latency-tick-rate (TD-002 items 5 and 7): the effect of
## rounding the durations of 01 to whole ticks at 60 and at 120 ticks per second. It loads the
## data that the shell loads (`GameManager.SIMULATION_CONFIG_PATH`, `MOVEMENT_CONFIG_PATH`),
## changes the rate on a copy only, builds `MovementParams` as a race does and prints one ROW per
## duration and rate: the seconds of the data, the effective ticks, the seconds that those ticks
## last and the error. The input settings (the lane repeat of `RaceInputSampler`) are rounded the
## same way (`SimulationConfig.seconds_to_ticks`). Reads, writes nothing.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/rounding_table.gd

const DURATIONS: Dictionary[String, String] = {
	"lane_change_seconds": "lane_change_ticks",
	"slide_seconds": "slide_ticks",
	"jump_buffer_seconds": "jump_buffer_ticks",
	"slide_buffer_seconds": "slide_buffer_ticks",
	"coyote_seconds": "coyote_ticks",
	"jump_air_seconds": "jump_air_ticks",
	"minor_recovery_seconds": "minor_recovery_ticks",
	"major_recovery_seconds": "major_recovery_ticks",
	"fall_recovery_seconds": "fall_recovery_ticks",
	"recovery_protection_seconds": "protection_ticks",
}
const RATES: Array[int] = [60, 120]


func _initialize() -> void:
	var data: SimulationConfig = load(GameManager.SIMULATION_CONFIG_PATH) as SimulationConfig
	var movement: MovementConfig = load(GameManager.MOVEMENT_CONFIG_PATH) as MovementConfig
	if data == null or movement == null:
		print("ROUNDING_ERROR the data does not load")
		quit(1)
		return
	print("DATA ticks_per_second=%d (not changed: each rate below is a copy)" % data.ticks_per_second)
	var input: InputSettings = InputSettings.new()
	for rate: int in RATES:
		var config: SimulationConfig = data.duplicate() as SimulationConfig
		config.ticks_per_second = rate
		var params: MovementParams = MovementParams.new(movement, config)
		for seconds_name: String in DURATIONS:
			var seconds: float = movement.get(seconds_name)
			_row(rate, "movement." + seconds_name, seconds, int(params.get(DURATIONS[seconds_name])))
		_row(rate, "input.lane_repeat_interval_seconds", input.lane_repeat_interval_seconds,
				config.seconds_to_ticks(input.lane_repeat_interval_seconds))
		print("ROW tps=%d input.lane_repeat_delay_seconds seconds=%s (0 = no repeat; not converted)"
				% [rate, str(input.lane_repeat_delay_seconds)])
	quit(0)


func _row(rate: int, name: String, seconds: float, ticks: int) -> void:
	var effective: float = float(ticks) / float(rate)
	var error_ms: float = (effective - seconds) * 1000.0
	print("ROW tps=%d %s seconds=%s ticks_exact=%s ticks=%d effective_s=%s error_ms=%s error_pct=%s"
			% [rate, name, str(seconds), str(snappedf(seconds * float(rate), 0.001)), ticks,
			str(snappedf(effective, 0.00001)), str(snappedf(error_ms, 0.001)),
			str(snappedf(100.0 * (effective - seconds) / seconds, 0.01)) if seconds > 0.0 else "-"])
