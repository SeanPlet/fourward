extends "res://tests/race/recording_pilot.gd"
## The recording pilot of the stress corridor (tests/benchmark/record_stress_scripts.gd): the pilot
## of the race suites, which also keeps its racer out of the lanes of the racers recorded before
## it. The four racers run at the same speed and do not touch each other, so two racers in one
## lane are drawn in one place and one of them is hidden. `held` names, per tick, the lanes that
## the earlier racers hold (the lane they leave and the lane they enter). A lane that is held in
## the coming window is not entered (it may be crossed); when the own lane will be held, the
## pilot moves aside. Only when a hazard leaves no other way does it share a lane, so every
## finish stays clean.

## Per tick of the race (index = tick): a bit per lane that a racer recorded before holds.
var held: PackedInt32Array = PackedInt32Array()
## Ticks per second of the recording, to turn metres ahead into ticks.
var ticks_per_second: int = 120
## The tick that the pilot decides for; set by the recording tool before each `decide`.
var tick: int = 0
## The speed that turns metres into ticks inside `_is_free` (which has no speed argument): the
## speed of the race, the same for every racer.
var speed_hint: float = 18.0


func decide(motion: MotionState) -> int:
	var bits: int = super.decide(motion)
	if bits != 0:
		return bits
	if (motion.recovery_ticks_left > 0 or motion.mode != MotionState.Mode.GROUNDED
			or motion.is_changing_lane()):
		return 0
	var speed: float = maxf(motion.forward_speed, MIN_SPEED_MPS)
	var lane: int = motion.lane_to
	if not is_held(lane, speed * ENTER_SECONDS, speed):
		return 0
	var target: int = _nearest_lane(lane, motion.s, speed, true)
	if target < 0 or target == lane:
		return 0
	return _lane_bits(lane, target)


## True if a racer recorded before holds `lane` from `BEHIND_M` behind the racer to `ahead`
## metres ahead of it, at `speed`.
func is_held(lane: int, ahead: float, speed: float) -> bool:
	if lane < 0 or lane >= 31 or held.is_empty():
		return false
	var rate: float = float(ticks_per_second) / maxf(speed, MIN_SPEED_MPS)
	var first: int = maxi(tick - ceili(BEHIND_M * rate), 0)
	var last: int = mini(tick + ceili(ahead * rate), held.size() - 1)
	for at: int in range(first, last + 1):
		if held[at] & (1 << lane) != 0:
			return true
	return false


## A lane free of hazards that no earlier racer holds; a held one only when no other lane is
## free (a shared lane is better than a hit).
func _nearest_free_lane(lane: int, s: float, speed: float) -> int:
	var found: int = _nearest_lane(lane, s, speed, true)
	return found if found >= 0 else _nearest_lane(lane, s, speed, false)


## The search of the base pilot, with held lanes left out as targets when `apart` is true;
## a held lane may still be crossed on the way.
func _nearest_lane(lane: int, s: float, speed: float, apart: bool) -> int:
	var first_side: int = 1 if _generator.randi_range(0, 1) == 1 else -1
	if home_lane >= 0 and home_lane != lane:
		first_side = 1 if home_lane > lane else -1
	for distance: int in range(1, _params.lane_count):
		for side: int in [first_side, -first_side]:
			var candidate: int = lane + side * distance
			if not super._is_free(candidate, s, speed * ENTER_SECONDS):
				continue
			if apart and is_held(candidate, speed * ENTER_SECONDS, speed):
				continue
			var crossable: bool = true
			for between: int in range(1, distance):
				crossable = crossable and super._is_free(lane + side * between, s,
						speed * CROSS_SECONDS)
			if crossable:
				return candidate
	return -1


## Used by the base pilot to return home and to wander: a held lane is not free.
func _is_free(lane: int, s: float, ahead: float) -> bool:
	return super._is_free(lane, s, ahead) and not is_held(lane, ahead, speed_hint)
