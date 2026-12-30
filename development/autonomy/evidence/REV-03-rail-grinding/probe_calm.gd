extends "res://development/autonomy/evidence/REV-03-rail-grinding/probe.gd"
## The reviewer probe of REV-03-rail-grinding with calm inputs (same observer, same cases, same
## arguments as probe.gd). The first profile presses JUMP_CONTEXT twice a second, so its racers hop
## off a rail within a second and none reaches a designated end or completes a transfer; here the
## presses are rare, so racers ride rails to their ends and across the transfer.


func _random_bits(rng: RandomNumberGenerator, rate: int, boost: bool) -> int:
	var per_second: float = 1.0 / float(rate)
	var bits: int = 0
	if rng.randf() < 0.2 * per_second:
		bits |= InputFrame.JUMP_CONTEXT
	var lane: float = rng.randf()
	if lane < 0.3 * per_second:
		bits |= InputFrame.LANE_LEFT
	elif lane < 1.1 * per_second:
		bits |= InputFrame.LANE_RIGHT
	if boost and rng.randf() < 0.3 * per_second:
		bits |= InputFrame.BOOST
	return bits
