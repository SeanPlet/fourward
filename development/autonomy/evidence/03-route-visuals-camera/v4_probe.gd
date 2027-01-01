extends SceneTree
## Probe of task 03-route-visuals-camera (evidence only, not a test): where the irregular replay of
## the window merge_620 of route_technical leaves the path of the replay at 1/120 s. Prints the
## frames more than 0.03 m away (the arithmetic of `Kit._measure_path`) with the states they draw.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/v4_probe.gd

const Kit := preload("res://tests/camera/camera_kit.gd")
const View := preload("res://tests/camera/route_view_kit.gd")


func _initialize() -> void:
	var frames: Kit.Replay = View.replay(View.TECHNICAL, "merge_620", Kit.SEQUENCE_IRREGULAR)
	var reference: Kit.Replay = View.replay(View.TECHNICAL, "merge_620", Kit.SEQUENCE_120)
	var source: Kit.Recording = frames.source
	var start: float = reference.times[0]
	var last: int = reference.size() - 1
	var shown: int = 0
	for index: int in frames.size():
		var steps: float = (frames.times[index] - start) * 120.0
		var before: int = clampi(floori(steps + 0.000001), 0, last)
		var weight: float = steps - float(before)
		var wanted: Vector3 = reference.transforms[before].origin
		if weight > 0.000001 and before < last:
			wanted = wanted.lerp(reference.transforms[before + 1].origin, weight)
		var off: Vector3 = frames.transforms[index].origin - wanted
		if off.length() < 0.03 or shown > 12:
			continue
		shown += 1
		var tick: int = frames.ticks[index]
		var a: MotionState = source.states[tick - 1]
		var b: MotionState = source.states[tick]
		print("V4_PROBE t=%.4f off=%s tick=%d frac=%.3f dt=%.4f prev=[r%d %.3f m%d h%.3f l%.3f]"
				% [frames.times[index], off, tick, frames.fractions[index],
				frames.times[index] - frames.times[maxi(index - 1, 0)], a.route_id, a.s, a.mode,
				a.height, a.lateral] + " cur=[r%d %.3f m%d h%.3f l%.3f] lift=%.4f ref_lift=%.4f"
				% [b.route_id, b.s, b.mode, b.height, b.lateral, frames.lifts[index],
				reference.lifts[before]] + " lat=%.4f ref_lat=%.4f" % [frames.laterals[index],
				reference.laterals[before]])
	quit(0)
