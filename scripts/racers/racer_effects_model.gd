class_name RacerEffectsModel
extends RefCounted
## The FLOW effects of one racer as a plain object (task 02-flow-hud-feedback;
## docs/TECHNICAL_PLAN.md TD-053; 01 "HUD and audiovisual feedback": "Powerstep sparks show
## charge, small optional three-pip feedback ... Local character colour remains identity; tier
## colour plus shape/label
## communicates state"; 01 "Powerstep": "lean, shoe sparks, motion trail"; 01 "Boost and
## Overdrive": "distinctive gold/character-accent FX"). `RacerEffects` draws it.
##
## - **Sparks** leave the shoes while a skid runs (`PowerstepState.skid_ticks_left`), and more
##   slowly while a chain holds its charge. Their tier is the charge of the chain (at least 1 in a
##   skid): tier 1 Powerstep, a cyan square; tier 2 Hyperstep, a purple triangle; tier 3 Gold Step,
##   a gold diamond. Shape and colour both change with the tier.
## - **Pips**: three in a row behind the heels while a skid runs or the chain holds charge; as many
##   lit as the charge, in the shape and colour of its tier; the others are small dim dots.
## - **Trail**: two flat streaks behind the shoes while a trail source runs, by priority an
##   Overdrive (gold), a boost (cyan), a mini-turbo (the colour of its tier), a skid (the tier of
##   its sparks). An Overdrive adds the **accent** band beneath them in the colour of the athlete.
## - **Grind sparks** (task 03-traversal-feedback; TD-064) leave the shoes on the rail while the
##   racer grinds (`MotionState.Mode.GRINDING`), in a pool of their own (`grind_spark_cap`; with
##   reduced effects `reduced_grind_spark_cap`) on a clock of their own (`grind_spark_rate_hz`).
##   They live and fall as the sparks of the tiers; `RacerEffects` draws them in the layout
##   `MERGED` only, as pink stars. They are not one of `EFFECTS` (the effects of Phase 02).
##
## It reads copies of the FLOW and motion state of the drawn racer and writes nothing (R6). Each
## effect is a pool of a fixed size, its cap: a new particle replaces the oldest, so an effect never
## holds more than its cap (09: capped effects). Particles are born on clocks of drawn race time
## (one tick of the spark clock per 1 / `spark_rate_hz` s, one of the trail clock per
## `trail_interval_seconds`), and the direction of each spark comes from a generator seeded with
## the seed of the racer and the number of its tick: the same race drawn with other frame
## intervals gives the same sparks. With `reduced_effects` no trail and no accent are made and the
## sparks keep `reduced_spark_cap`; the pips stay, because they show the charge.

## The sources of a trail segment, which give its colour.
enum TrailSource { NONE, TIER_1, TIER_2, TIER_3, BOOST, OVERDRIVE }

## The effects whose particles are counted against a cap.
const EFFECT_SPARKS: StringName = &"sparks"
const EFFECT_PIPS: StringName = &"pips"
const EFFECT_TRAIL: StringName = &"trail"
const EFFECT_ACCENT: StringName = &"accent"
const EFFECTS: Array[StringName] = [EFFECT_SPARKS, EFFECT_PIPS, EFFECT_TRAIL, EFFECT_ACCENT]
## The sparks of a rail grind, counted against their own cap (not one of `EFFECTS`).
const EFFECT_GRIND_SPARKS: StringName = &"grind_sparks"
## The generator of a grind spark is seeded with the seed of the racer times this factor plus the
## tick of the grind clock (another factor than that of the tier sparks).
const GRIND_SEED_FACTOR: int = 1000033
## The streaks of one trail segment: one behind each shoe.
const STREAKS: int = 2
## A segment is at least this long, so that a racer that stands still leaves no gap of zero.
const MIN_SEGMENT_M: float = 0.05
## Segments overlap by this share of the way between two of them.
const SEGMENT_OVERLAP: float = 1.1
const NO_TIME: float = -INF
## Floats of one instance in the instance data (`write_instances`): a `Transform3D` in the layout
## of `MultiMesh.buffer` (basis.x.x, basis.y.x, basis.z.x, origin.x, then the same for y and z),
## then the colour, then the custom data.
const STRIDE: int = 20
## A pool is written again this long before its oldest particle dies (seconds of drawn time), so
## that no rounding keeps a dead particle drawn.
const DEATH_EARLY_SECONDS: float = 0.000001
## The age of a spark, as a share of its life, at which its instance places it
## (`spark_reference`; the drawing moves it from there).
const SPARK_REFERENCE_SHARE: float = 0.5

## True: no trail and no accent, and fewer sparks (MASTER 14: "reduced flashes/FX").
var reduced_effects: bool = false:
	set(value):
		if value != reduced_effects:
			reduced_effects = value
			_clear_pools()

var _config: RacerEffectsConfig = null
var _seed: int = 0
var _accent: Color = Color.WHITE
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Race seconds of the moment drawn last; `NO_TIME` before the first frame of a race.
var _now: float = NO_TIME
## The last tick of each clock that was handled.
var _spark_clock: int = 0
var _trail_clock: int = 0
## The spark pool.
var _spark_birth: PackedFloat64Array = PackedFloat64Array()
var _spark_origin: PackedVector3Array = PackedVector3Array()
var _spark_velocity: PackedVector3Array = PackedVector3Array()
var _spark_tier: PackedInt32Array = PackedInt32Array()
var _spark_next: int = 0
## The trail pool (one entry per streak) and the accent pool.
var _trail_birth: PackedFloat64Array = PackedFloat64Array()
var _trail_place: Array[Transform3D] = []
var _trail_source: PackedInt32Array = PackedInt32Array()
var _trail_next: int = 0
var _accent_birth: PackedFloat64Array = PackedFloat64Array()
var _accent_place: Array[Transform3D] = []
var _accent_next: int = 0
## The birth of the newest particle of each pool (`NO_TIME`: none): when it is dead, every older
## one is too, and a frame skips the pool (09: no work for an effect that shows nothing).
var _spark_newest: float = NO_TIME
var _trail_newest: float = NO_TIME
var _accent_newest: float = NO_TIME
## What the last frame showed.
var _spark_tier_now: int = 0
var _trail_now: TrailSource = TrailSource.NONE
var _pips_shown: bool = false
var _pips_lit: int = 0
var _pip_place: Array[Transform3D] = []
## The instance data of the live particles (`write_instances`; KI-071): one buffer per tier of
## the sparks, one for the streaks and one for the bands, each with the cap of its pool, and how
## many instances of each were written. An instance holds its particle as it was born; the drawing
## moves and fades it (assets/effects/racer_effect_spark.gdshader, racer_effect_fade.gdshader).
var _spark_data: Array[PackedFloat32Array] = []
var _trail_data: PackedFloat32Array = PackedFloat32Array()
var _accent_data: PackedFloat32Array = PackedFloat32Array()
var _spark_written: PackedInt32Array = PackedInt32Array([0, 0, 0])
var _trail_written: int = 0
var _accent_written: int = 0
## The particle (pool index and birth) that each written instance holds, per tier for the sparks:
## one that holds the same instance as at the write before keeps its data. Cleared with the pools.
var _spark_held_index: Array[PackedInt32Array] = []
var _spark_held_birth: Array[PackedFloat64Array] = []
var _trail_held_index: PackedInt32Array = PackedInt32Array()
var _trail_held_birth: PackedFloat64Array = PackedFloat64Array()
var _accent_held_index: PackedInt32Array = PackedInt32Array()
var _accent_held_birth: PackedFloat64Array = PackedFloat64Array()
## The colour index of each band (all 0) and its one colour, the athlete colour.
var _accent_source: PackedInt32Array = PackedInt32Array()
var _accent_colors: Array[Color] = []
## What makes a pool to be written again: a birth or a clear since its last write (`dirty`), the
## moment its oldest live particle dies (`next_change`; INF: none), or other colours.
var _spark_dirty: bool = true
var _trail_dirty: bool = true
var _accent_dirty: bool = true
var _spark_next_change: float = INF
var _trail_next_change: float = INF
var _accent_next_change: float = INF
var _written_tier_colors: Array[Color] = []
var _written_source_colors: Array[Color] = []
## One more each time the data or the count of a buffer changed: the drawing hands a buffer over
## only when its version moved.
var _spark_version: PackedInt32Array = PackedInt32Array([0, 0, 0])
var _trail_version: int = 0
var _accent_version: int = 0
## Outputs of `_write_flat`: whether an instance changed, and the next change of the pool.
var _flat_changed: bool = false
var _flat_next_change: float = INF
## The slots of each pool born since its last write (at most its cap), and whether that write
## found the ring full: every slot of the ring alive (the sparks all of one tier, 0 to 2, in
## `_spark_full_tier`; -1: not full), so that each instance held the particle of its own slot. A
## write after births then writes the born slots alone (`_write_born_sparks`, `_write_born_flat`;
## KI-071: the passes over the whole pools of four racers fell into the same frames).
var _spark_born: PackedInt32Array = PackedInt32Array()
var _trail_born: PackedInt32Array = PackedInt32Array()
var _accent_born: PackedInt32Array = PackedInt32Array()
var _spark_full_tier: int = -1
var _trail_full: bool = false
var _accent_full: bool = false
## How many writes of a pool wrote its born particles alone (`get_born_writes`).
var _born_writes: int = 0
## The grind sparks: their pool, their clock, whether the racer ground in the last frame, and
## their instance data (written by `write_grind_instances` as the sparks of a tier).
var _grind_birth: PackedFloat64Array = PackedFloat64Array()
var _grind_origin: PackedVector3Array = PackedVector3Array()
var _grind_velocity: PackedVector3Array = PackedVector3Array()
var _grind_next: int = 0
var _grind_clock: int = 0
var _grind_newest: float = NO_TIME
var _grinding_now: bool = false
var _grind_data: PackedFloat32Array = PackedFloat32Array()
var _grind_written: int = 0
var _grind_version: int = 0
var _grind_held_index: PackedInt32Array = PackedInt32Array()
var _grind_held_birth: PackedFloat64Array = PackedFloat64Array()
var _grind_dirty: bool = true
var _grind_next_change: float = INF
var _written_grind_color: Color = Color(0.0, 0.0, 0.0, 0.0)


## Takes the tunables, the seed of the racer and the colour of its athlete (the accent of an
## Overdrive), and forgets every particle.
func configure(config: RacerEffectsConfig, racer_seed: int, accent: Color) -> void:
	_config = config
	_seed = racer_seed
	_accent = accent
	_spark_birth.resize(config.spark_cap)
	_spark_origin.resize(config.spark_cap)
	_spark_velocity.resize(config.spark_cap)
	_spark_tier.resize(config.spark_cap)
	_trail_birth.resize(config.trail_cap)
	_trail_place.resize(config.trail_cap)
	_trail_source.resize(config.trail_cap)
	_accent_birth.resize(config.accent_cap)
	_accent_place.resize(config.accent_cap)
	_pip_place.resize(RacerEffectsConfig.PIP_COUNT)
	_spark_data.resize(RacerEffectsConfig.TIER_COUNT)
	_spark_held_index.resize(RacerEffectsConfig.TIER_COUNT)
	_spark_held_birth.resize(RacerEffectsConfig.TIER_COUNT)
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		var data: PackedFloat32Array = PackedFloat32Array()
		data.resize(config.spark_cap * STRIDE)
		_spark_data[tier] = data
		var held_index: PackedInt32Array = PackedInt32Array()
		held_index.resize(config.spark_cap)
		_spark_held_index[tier] = held_index
		var held_birth: PackedFloat64Array = PackedFloat64Array()
		held_birth.resize(config.spark_cap)
		_spark_held_birth[tier] = held_birth
	_trail_data.resize(config.trail_cap * STRIDE)
	_accent_data.resize(config.accent_cap * STRIDE)
	_trail_held_index.resize(config.trail_cap)
	_trail_held_birth.resize(config.trail_cap)
	_accent_held_index.resize(config.accent_cap)
	_accent_held_birth.resize(config.accent_cap)
	_accent_source.resize(config.accent_cap)
	_accent_source.fill(0)
	_accent_colors.clear()
	_accent_colors.append(accent)
	_grind_birth.resize(config.grind_spark_cap)
	_grind_origin.resize(config.grind_spark_cap)
	_grind_velocity.resize(config.grind_spark_cap)
	_grind_data.resize(config.grind_spark_cap * STRIDE)
	_grind_held_index.resize(config.grind_spark_cap)
	_grind_held_birth.resize(config.grind_spark_cap)
	reset()


func get_config() -> RacerEffectsConfig:
	return _config


## A new race: no particle, and the clocks start again with the next frame.
func reset() -> void:
	_now = NO_TIME
	_clear_pools()
	_spark_tier_now = 0
	_trail_now = TrailSource.NONE
	_pips_shown = false
	_pips_lit = 0
	_grinding_now = false


## One frame: `drawn_seconds` is the race time of the drawn moment, `place` the transform of the
## drawn racer (its feet; it looks against its own z axis), `motion` and `flow` copies of the state
## of the tick that the frame draws towards. A moment before the one drawn last (a new race, a
## replay) starts the effects again.
func advance(drawn_seconds: float, place: Transform3D, motion: MotionState,
		flow: FlowComponent) -> void:
	if _config == null or not is_finite(drawn_seconds):
		return
	if _now == NO_TIME or drawn_seconds < _now:
		_clear_pools()
		_now = drawn_seconds
		_spark_clock = floori(drawn_seconds * _config.spark_rate_hz)
		_trail_clock = floori(drawn_seconds / _config.trail_interval_seconds)
		_grind_clock = floori(drawn_seconds * _config.grind_spark_rate_hz)
	_now = drawn_seconds
	var powerstep: PowerstepState = flow.powerstep
	var charge: int = clampi(powerstep.charge, 0, RacerEffectsConfig.TIER_COUNT)
	var skidding: bool = powerstep.skid_ticks_left > 0
	_spark_tier_now = maxi(charge, 1) if skidding else charge
	_trail_now = trail_source_of(flow)
	_pips_shown = skidding or charge > 0
	_pips_lit = charge
	_grinding_now = motion.mode == MotionState.Mode.GRINDING
	_emit_sparks(place, motion, skidding)
	_emit_trail(place, motion.forward_speed)
	_emit_grind_sparks(place)
	if not _pips_shown:
		return
	for index: int in RacerEffectsConfig.PIP_COUNT:
		_pip_place[index] = Transform3D(place.basis, place * Vector3(
				(float(index) - 1.0) * _config.pip_spacing_m, _config.pip_height_m,
				_config.pip_behind_m))


## The trail source of a FLOW state: an Overdrive, a boost, a mini-turbo of its tier, a skid of the
## tier of the chain (at least 1), or none.
static func trail_source_of(flow: FlowComponent) -> TrailSource:
	if flow.boost.kind == BoostState.Kind.OVERDRIVE:
		return TrailSource.OVERDRIVE
	if flow.boost.kind == BoostState.Kind.BOOST:
		return TrailSource.BOOST
	var powerstep: PowerstepState = flow.powerstep
	if powerstep.turbo_tier > 0:
		return tier_source(powerstep.turbo_tier)
	if powerstep.skid_ticks_left > 0:
		return tier_source(maxi(powerstep.charge, 1))
	return TrailSource.NONE


## The trail source of a tier of the chain (1 to 3; others are clamped).
static func tier_source(tier: int) -> TrailSource:
	return (TrailSource.TIER_1 + clampi(tier, 1, RacerEffectsConfig.TIER_COUNT) - 1) as TrailSource


## Race seconds of the moment drawn last.
func get_now() -> float:
	return _now


## The tier of the sparks of the last frame (0: no sparks are made).
func get_spark_tier() -> int:
	return _spark_tier_now


func get_trail_source() -> TrailSource:
	return _trail_now


## True while the pips are shown; how many of the three are lit.
func are_pips_shown() -> bool:
	return _pips_shown


func get_lit_pips() -> int:
	return _pips_lit


## The place of pip 0, 1 or 2 (from the left) in the last frame that showed the pips.
func get_pip_place(index: int) -> Transform3D:
	return _pip_place[index]


## False when no particle of the effect can be alive at the moment drawn last: its newest one is
## dead (or there is none), so every older one is too. True for the pips while they are shown.
func has_live(effect: StringName) -> bool:
	match effect:
		EFFECT_SPARKS:
			return _fade(_spark_newest, _config.spark_seconds) > 0.0
		EFFECT_TRAIL:
			return _fade(_trail_newest, _config.trail_seconds) > 0.0
		EFFECT_ACCENT:
			return _fade(_accent_newest, _config.trail_seconds) > 0.0
		EFFECT_PIPS:
			return _pips_shown
		EFFECT_GRIND_SPARKS:
			return _fade(_grind_newest, _config.spark_seconds) > 0.0
	return false


## The particles of an effect alive at the moment drawn last.
func count_alive(effect: StringName) -> int:
	match effect:
		EFFECT_SPARKS:
			return _count(_spark_birth, _config.spark_seconds)
		EFFECT_TRAIL:
			return _count(_trail_birth, _config.trail_seconds)
		EFFECT_ACCENT:
			return _count(_accent_birth, _config.trail_seconds)
		EFFECT_PIPS:
			return RacerEffectsConfig.PIP_COUNT if _pips_shown else 0
		EFFECT_GRIND_SPARKS:
			return _count(_grind_birth, _config.spark_seconds)
	return 0


## The cap of an effect under the flag of the moment.
func cap_of(effect: StringName) -> int:
	match effect:
		EFFECT_SPARKS:
			return _config.spark_cap_for(reduced_effects)
		EFFECT_TRAIL:
			return _config.trail_cap
		EFFECT_ACCENT:
			return _config.accent_cap
		EFFECT_PIPS:
			return RacerEffectsConfig.PIP_COUNT
		EFFECT_GRIND_SPARKS:
			return _config.grind_spark_cap_for(reduced_effects)
	return 0


## The size of the spark pool; `spark_fade` is 0 for an index that holds no live spark.
func get_spark_capacity() -> int:
	return _spark_birth.size()


## How much of a spark is left: 1 when it is born, 0 at the end of its life or for no spark.
func spark_fade(index: int) -> float:
	return _fade(_spark_birth[index], _config.spark_seconds)


func spark_tier(index: int) -> int:
	return _spark_tier[index]


## Where a spark is at the moment drawn last.
func spark_position(index: int) -> Vector3:
	var age: float = maxf(_now - _spark_birth[index], 0.0)
	return (_spark_origin[index] + _spark_velocity[index] * age
			+ Vector3.DOWN * (0.5 * _config.spark_gravity_mps2 * age * age))


func get_trail_capacity() -> int:
	return _trail_birth.size()


func trail_fade(index: int) -> float:
	return _fade(_trail_birth[index], _config.trail_seconds)


func trail_source(index: int) -> TrailSource:
	return _trail_source[index] as TrailSource


## The transform of a streak: a flat unit square scaled to its width and length.
func trail_place(index: int) -> Transform3D:
	return _trail_place[index]


func get_accent_capacity() -> int:
	return _accent_birth.size()


func accent_fade(index: int) -> float:
	return _fade(_accent_birth[index], _config.trail_seconds)


func accent_place(index: int) -> Transform3D:
	return _accent_place[index]


## The colour of the accent band: the colour of the athlete.
func get_accent_color() -> Color:
	return _accent


func _emit_sparks(place: Transform3D, motion: MotionState, skidding: bool) -> void:
	var rate: float = _config.spark_rate_hz
	var target: int = floori(_now * rate)
	var cap: int = _config.spark_cap_for(reduced_effects)
	var every: int = 1
	if not skidding:
		every = maxi(1, roundi(rate / _config.spark_idle_rate_hz))
	var first: int = maxi(_spark_clock + 1, target - cap * every + 1)
	_spark_clock = target
	if _spark_tier_now == 0:
		return
	var side: float = 0.0
	if motion.is_changing_lane():
		side = signf(float(motion.lane_to - motion.lane_from))
	for clock: int in range(first, target + 1):
		if posmod(clock, every) != 0:
			continue
		_rng.seed = _seed * 1000003 + clock
		var shoe: float = _config.shoe_offset_m * (1.0 if posmod(clock, 2) == 0 else -1.0)
		# Back along the route (+z), up, and away from the side of the lane change.
		var direction: Vector3 = Vector3(-side * _rng.randf_range(0.3, 1.0)
				+ _rng.randf_range(-0.5, 0.5), _rng.randf_range(0.4, 1.0),
				_rng.randf_range(0.3, 1.0)).normalized()
		var speed: float = _config.spark_speed_mps * _rng.randf_range(0.6, 1.0)
		var slot: int = _spark_next % cap
		_spark_next = (slot + 1) % cap
		_spark_dirty = true
		_spark_birth[slot] = minf(float(clock) / rate, _now)
		_spark_newest = maxf(_spark_newest, _spark_birth[slot])
		_spark_origin[slot] = place * Vector3(shoe, _config.shoe_height_m, 0.0)
		_spark_velocity[slot] = place.basis * (direction * speed)
		_spark_tier[slot] = _spark_tier_now
		if _spark_born.size() < cap:
			_spark_born.append(slot)


func _emit_trail(place: Transform3D, forward_speed: float) -> void:
	var interval: float = _config.trail_interval_seconds
	var target: int = floori(_now / interval)
	var first: int = maxi(_trail_clock + 1, target - _config.trail_cap + 1)
	_trail_clock = target
	if _trail_now == TrailSource.NONE or reduced_effects or first > target:
		return
	var length: float = maxf(absf(forward_speed) * interval * SEGMENT_OVERLAP, MIN_SEGMENT_M)
	var streak: Basis = place.basis * Basis.from_scale(Vector3(_config.trail_width_m, 1.0,
			length))
	_trail_dirty = true
	if _trail_now == TrailSource.OVERDRIVE:
		_accent_dirty = true
	for clock: int in range(first, target + 1):
		var born: float = minf(float(clock) * interval, _now)
		_trail_newest = maxf(_trail_newest, born)
		for side: int in STREAKS:
			var offset: float = _config.trail_spacing_m * (0.5 if side == 0 else -0.5)
			var slot: int = _trail_next
			_trail_next = (slot + 1) % _config.trail_cap
			_trail_birth[slot] = born
			_trail_place[slot] = Transform3D(streak, place * Vector3(offset,
					_config.trail_height_m, 0.0))
			_trail_source[slot] = _trail_now
			if _trail_born.size() < _config.trail_cap:
				_trail_born.append(slot)
		if _trail_now == TrailSource.OVERDRIVE:
			var slot: int = _accent_next
			_accent_next = (slot + 1) % _config.accent_cap
			_accent_birth[slot] = born
			_accent_newest = maxf(_accent_newest, born)
			_accent_place[slot] = Transform3D(place.basis * Basis.from_scale(Vector3(
					_config.accent_width_m, 1.0, length)), place * Vector3(0.0,
					_config.accent_height_m, 0.0))
			if _accent_born.size() < _config.accent_cap:
				_accent_born.append(slot)


## The grind sparks of the frame: one per tick of the grind clock while the racer grinds, from the
## shoes on the rail (in turn the left and the right one), back along the rail, up and to both
## sides; at most a cap of them per frame, as the sparks of the tiers.
func _emit_grind_sparks(place: Transform3D) -> void:
	var rate: float = _config.grind_spark_rate_hz
	var target: int = floori(_now * rate)
	var cap: int = _config.grind_spark_cap_for(reduced_effects)
	var first: int = maxi(_grind_clock + 1, target - cap + 1)
	_grind_clock = target
	if not _grinding_now:
		return
	for clock: int in range(first, target + 1):
		_rng.seed = _seed * GRIND_SEED_FACTOR + clock
		var shoe: float = 0.5 * _config.shoe_offset_m * (1.0 if posmod(clock, 2) == 0 else -1.0)
		var direction: Vector3 = Vector3(_rng.randf_range(-0.9, 0.9), _rng.randf_range(0.3, 1.0),
				_rng.randf_range(0.4, 1.0)).normalized()
		var speed: float = _config.grind_spark_speed_mps * _rng.randf_range(0.6, 1.0)
		var slot: int = _grind_next % cap
		_grind_next = (slot + 1) % cap
		_grind_dirty = true
		_grind_birth[slot] = minf(float(clock) / rate, _now)
		_grind_newest = maxf(_grind_newest, _grind_birth[slot])
		_grind_origin[slot] = place * Vector3(shoe, _config.grind_spark_height_m, 0.0)
		_grind_velocity[slot] = place.basis * (direction * speed)


## True when the racer ground a rail in the frame drawn last.
func is_grinding() -> bool:
	return _grinding_now


## The size of the pool of the grind sparks; `grind_fade` is 0 for an index that holds none.
func get_grind_capacity() -> int:
	return _grind_birth.size()


func grind_fade(index: int) -> float:
	return _fade(_grind_birth[index], _config.spark_seconds)


func grind_birth(index: int) -> float:
	return _grind_birth[index]


func grind_velocity(index: int) -> Vector3:
	return _grind_velocity[index]


## Where a grind spark is at the reference age (`get_spark_reference_age`), as `spark_reference`.
func grind_reference(index: int) -> Vector3:
	var age: float = get_spark_reference_age()
	return (_grind_origin[index] + _grind_velocity[index] * age
			+ Vector3.DOWN * (0.5 * _config.spark_gravity_mps2 * age * age))


## Writes the instance data of the live grind sparks into `get_grind_data()` in the order of their
## pool, as a spark of a tier (the scale `grind_spark_size_m` at `grind_reference`, `color` with
## alpha 1, the custom data velocity and birth), when a grind spark was born or died since the last
## write (or the colour changed); an instance that holds the same spark as before keeps its data.
## The version (`get_grind_version`) moves whenever the data or the count changed.
func write_grind_instances(color: Color) -> void:
	if color != _written_grind_color:
		_written_grind_color = color
		_grind_held_index.fill(-1)
		_grind_dirty = true
	if not _grind_dirty and _now < _grind_next_change:
		return
	_grind_dirty = false
	var life: float = _config.spark_seconds
	var next_change: float = INF
	var written: int = 0
	var changed: bool = false
	for index: int in _grind_birth.size():
		var birth: float = _grind_birth[index]
		# Dead or not yet born: the predicate of `_fade(birth, life) <= 0`.
		if birth == NO_TIME or birth > _now or 1.0 - (_now - birth) / life <= 0.0:
			if birth != NO_TIME and birth > _now:
				next_change = minf(next_change, birth)
			continue
		next_change = minf(next_change, birth + life - DEATH_EARLY_SECONDS)
		var at: int = written
		written += 1
		if _grind_held_index[at] == index and _grind_held_birth[at] == birth:
			continue
		_grind_held_index[at] = index
		_grind_held_birth[at] = birth
		changed = true
		var size: float = _config.grind_spark_size_m
		var origin: Vector3 = grind_reference(index)
		var velocity: Vector3 = _grind_velocity[index]
		var base: int = at * STRIDE
		_grind_data[base] = size
		_grind_data[base + 3] = origin.x
		_grind_data[base + 5] = size
		_grind_data[base + 7] = origin.y
		_grind_data[base + 10] = size
		_grind_data[base + 11] = origin.z
		_grind_data[base + 12] = color.r
		_grind_data[base + 13] = color.g
		_grind_data[base + 14] = color.b
		_grind_data[base + 15] = 1.0
		_grind_data[base + 16] = velocity.x
		_grind_data[base + 17] = velocity.y
		_grind_data[base + 18] = velocity.z
		_grind_data[base + 19] = birth
	_grind_next_change = next_change
	if changed or written != _grind_written:
		_grind_version += 1
	_grind_written = written


func get_grind_data() -> PackedFloat32Array:
	return _grind_data


func get_grind_written() -> int:
	return _grind_written


func get_grind_version() -> int:
	return _grind_version


func _clear_pools() -> void:
	_spark_birth.fill(NO_TIME)
	_trail_birth.fill(NO_TIME)
	_accent_birth.fill(NO_TIME)
	_spark_next = 0
	_trail_next = 0
	_accent_next = 0
	_spark_newest = NO_TIME
	_trail_newest = NO_TIME
	_accent_newest = NO_TIME
	_spark_born.clear()
	_trail_born.clear()
	_accent_born.clear()
	_spark_full_tier = -1
	_trail_full = false
	_accent_full = false
	for held_index: PackedInt32Array in _spark_held_index:
		held_index.fill(-1)
	_trail_held_index.fill(-1)
	_accent_held_index.fill(-1)
	_spark_dirty = true
	_trail_dirty = true
	_accent_dirty = true
	_grind_birth.fill(NO_TIME)
	_grind_next = 0
	_grind_newest = NO_TIME
	_grind_held_index.fill(-1)
	_grind_dirty = true


## Writes the instance data of the live particles of the moment drawn last (KI-071): the sparks of
## tier N into `get_spark_data(N)`, the streaks into `get_trail_data()`, the bands into
## `get_accent_data()`, each in the order of its pool, `STRIDE` floats per instance. An instance
## holds its particle as it was born; the drawing moves and fades it by the race time of the drawn
## moment (assets/effects/racer_effect_spark.gdshader and racer_effect_fade.gdshader, with the
## arithmetic of `spark_fade`, `spark_position`, `trail_fade` and `accent_fade`):
## - a spark: the scale `spark_size_m` at `spark_reference`, the colour of its tier (`tier_colors`,
##   tiers 1 to 3) with alpha 1, the custom data `spark_velocity` and `spark_birth`;
## - a streak: `trail_place`, the colour of its source (`source_colors` by `TrailSource`) with
##   alpha 1, the custom data (0, 0, 0, `trail_birth`);
## - a band: `accent_place`, the athlete colour with alpha 0.8, the custom data
##   (0, 0, 0, `accent_birth`).
## So a pool is written only when a particle of it was born or died since its last write (or the
## colours changed), and then only the instances that hold another particle than before; when its
## ring was full at its last write and is still, only the born particles are visited (the same
## data as the pass over the pool). The version of a buffer (`get_spark_version`, ...) moves
## whenever its data or its count changed.
func write_instances(tier_colors: Array[Color], source_colors: Array[Color]) -> void:
	_write_sparks(tier_colors)
	if source_colors != _written_source_colors:
		_written_source_colors = source_colors.duplicate()
		_trail_held_index.fill(-1)
		_trail_full = false
		_trail_dirty = true
	if _trail_dirty or _now >= _trail_next_change:
		_trail_dirty = false
		var streaks: int = _trail_written
		if not (_trail_full and _write_born_flat(_trail_birth, _trail_place, _trail_source,
				source_colors, 1.0, _trail_data, _trail_held_index, _trail_held_birth,
				_trail_born, _trail_next)):
			streaks = _write_flat(_trail_birth, _trail_place, _trail_source, source_colors,
					1.0, _trail_data, _trail_held_index, _trail_held_birth)
			_trail_full = streaks > 0 and streaks == _trail_birth.size()
		_trail_born.clear()
		_trail_next_change = _flat_next_change
		if _flat_changed or streaks != _trail_written:
			_trail_version += 1
		_trail_written = streaks
	if _accent_dirty or _now >= _accent_next_change:
		_accent_dirty = false
		var bands: int = _accent_written
		if not (_accent_full and _write_born_flat(_accent_birth, _accent_place, _accent_source,
				_accent_colors, 0.8, _accent_data, _accent_held_index, _accent_held_birth,
				_accent_born, _accent_next)):
			bands = _write_flat(_accent_birth, _accent_place, _accent_source, _accent_colors,
					0.8, _accent_data, _accent_held_index, _accent_held_birth)
			_accent_full = bands > 0 and bands == _accent_birth.size()
		_accent_born.clear()
		_accent_next_change = _flat_next_change
		if _flat_changed or bands != _accent_written:
			_accent_version += 1
		_accent_written = bands


## How many writes of a pool, since the model was made, visited its born particles alone.
func get_born_writes() -> int:
	return _born_writes


## The instance data of the sparks of a tier (1 to 3), and how many `write_instances` wrote.
func get_spark_data(tier: int) -> PackedFloat32Array:
	return _spark_data[clampi(tier, 1, RacerEffectsConfig.TIER_COUNT) - 1]


func get_sparks_written(tier: int) -> int:
	return _spark_written[clampi(tier, 1, RacerEffectsConfig.TIER_COUNT) - 1]


func get_trail_data() -> PackedFloat32Array:
	return _trail_data


func get_trail_written() -> int:
	return _trail_written


func get_accent_data() -> PackedFloat32Array:
	return _accent_data


func get_accent_written() -> int:
	return _accent_written


## The version of the instance data of the sparks of a tier (1 to 3), of the streaks and of the
## bands (`write_instances`).
func get_spark_version(tier: int) -> int:
	return _spark_version[clampi(tier, 1, RacerEffectsConfig.TIER_COUNT) - 1]


func get_trail_version() -> int:
	return _trail_version


func get_accent_version() -> int:
	return _accent_version


## What a spark was born with: where it left the shoe, its velocity, its birth (race seconds;
## `NO_TIME` for an index that holds none).
func spark_origin(index: int) -> Vector3:
	return _spark_origin[index]


func spark_velocity(index: int) -> Vector3:
	return _spark_velocity[index]


func spark_birth(index: int) -> float:
	return _spark_birth[index]


## The age at which the instance of a spark places it (seconds), and that place: where the spark
## is at that age (as `spark_position`).
func get_spark_reference_age() -> float:
	return SPARK_REFERENCE_SHARE * _config.spark_seconds


func spark_reference(index: int) -> Vector3:
	var age: float = get_spark_reference_age()
	return (_spark_origin[index] + _spark_velocity[index] * age
			+ Vector3.DOWN * (0.5 * _config.spark_gravity_mps2 * age * age))


## The birth of a streak and of a band (race seconds; `NO_TIME` for none).
func trail_birth(index: int) -> float:
	return _trail_birth[index]


func accent_birth(index: int) -> float:
	return _accent_birth[index]


## The pass over the spark pool, when a spark was born or dies, or the colours changed: the live
## sparks of each tier in the order of the pool, each written only when its instance held another
## spark before.
func _write_sparks(tier_colors: Array[Color]) -> void:
	if tier_colors != _written_tier_colors:
		_written_tier_colors = tier_colors.duplicate()
		for held_index: PackedInt32Array in _spark_held_index:
			held_index.fill(-1)
		_spark_full_tier = -1
		_spark_dirty = true
	if not _spark_dirty and _now < _spark_next_change:
		return
	_spark_dirty = false
	if _write_born_sparks(tier_colors):
		return
	var life: float = _config.spark_seconds
	var next_change: float = INF
	var written: PackedInt32Array = PackedInt32Array([0, 0, 0])
	var changed: PackedInt32Array = PackedInt32Array([0, 0, 0])
	for index: int in _spark_birth.size():
		var birth: float = _spark_birth[index]
		# Dead or not yet born: the predicate of `_fade(birth, life) <= 0`.
		if birth == NO_TIME or birth > _now or 1.0 - (_now - birth) / life <= 0.0:
			if birth != NO_TIME and birth > _now:
				next_change = minf(next_change, birth)
			continue
		next_change = minf(next_change, birth + life - DEATH_EARLY_SECONDS)
		var tier: int = clampi(_spark_tier[index], 1, RacerEffectsConfig.TIER_COUNT) - 1
		var at: int = written[tier]
		written[tier] = at + 1
		var held_index: PackedInt32Array = _spark_held_index[tier]
		var held_birth: PackedFloat64Array = _spark_held_birth[tier]
		if held_index[at] == index and held_birth[at] == birth:
			continue
		held_index[at] = index
		held_birth[at] = birth
		changed[tier] = 1
		_put_spark(_spark_data[tier], at, index, tier_colors[tier])
	_spark_next_change = next_change
	var cap: int = _config.spark_cap_for(reduced_effects)
	_spark_full_tier = -1
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		if changed[tier] != 0 or written[tier] != _spark_written[tier]:
			_spark_version[tier] += 1
		if cap > 0 and written[tier] == cap:
			_spark_full_tier = tier
	_spark_written = written
	_spark_born.clear()


## The write of the born sparks alone (KI-071), when the last write found the ring full of sparks
## of one tier (`_spark_full_tier`): each instance then holds the spark of its own slot, and when
## every spark born since is alive and of that tier, as is the oldest one (the next slot to be
## replaced, `_spark_next`; the births of a ring follow its slots), the pass over the pool would
## rewrite the born slots alone and find its next change at the death of that oldest spark.
## Returns false, having written nothing, when that does not hold.
func _write_born_sparks(tier_colors: Array[Color]) -> bool:
	var tier: int = _spark_full_tier
	var born: int = _spark_born.size()
	if tier < 0 or born == 0 or born >= _config.spark_cap_for(reduced_effects):
		return false
	var life: float = _config.spark_seconds
	var oldest: float = _spark_birth[_spark_next]
	if oldest == NO_TIME or oldest > _now or 1.0 - (_now - oldest) / life <= 0.0:
		return false
	for slot: int in _spark_born:
		var birth: float = _spark_birth[slot]
		if (birth == NO_TIME or birth > _now or 1.0 - (_now - birth) / life <= 0.0
				or clampi(_spark_tier[slot], 1, RacerEffectsConfig.TIER_COUNT) - 1 != tier):
			return false
	var held_index: PackedInt32Array = _spark_held_index[tier]
	var held_birth: PackedFloat64Array = _spark_held_birth[tier]
	var data: PackedFloat32Array = _spark_data[tier]
	var color: Color = tier_colors[tier]
	for slot: int in _spark_born:
		held_index[slot] = slot
		held_birth[slot] = _spark_birth[slot]
		_put_spark(data, slot, slot, color)
	_spark_born.clear()
	_spark_next_change = oldest + life - DEATH_EARLY_SECONDS
	_spark_version[tier] += 1
	_born_writes += 1
	return true


## The instance `at` of a buffer of sparks, from the spark of the pool index `index`.
func _put_spark(data: PackedFloat32Array, at: int, index: int, color: Color) -> void:
	var size: float = _config.spark_size_m
	var origin: Vector3 = spark_reference(index)
	var velocity: Vector3 = _spark_velocity[index]
	var base: int = at * STRIDE
	# The basis is the scale alone: the other six floats stay 0 from `configure`.
	data[base] = size
	data[base + 3] = origin.x
	data[base + 5] = size
	data[base + 7] = origin.y
	data[base + 10] = size
	data[base + 11] = origin.z
	data[base + 12] = color.r
	data[base + 13] = color.g
	data[base + 14] = color.b
	data[base + 15] = 1.0
	data[base + 16] = velocity.x
	data[base + 17] = velocity.y
	data[base + 18] = velocity.z
	data[base + 19] = _spark_birth[index]


## Writes the live particles of a pool of flat streaks or bands into `data` in the order of the
## pool and returns how many: an instance that holds the same particle as at the write before
## (`held_index`, `held_birth`) keeps its data. Sets `_flat_changed` and `_flat_next_change`.
func _write_flat(births: PackedFloat64Array, places: Array[Transform3D],
		sources: PackedInt32Array, colors: Array[Color], alpha: float,
		data: PackedFloat32Array, held_index: PackedInt32Array,
		held_birth: PackedFloat64Array) -> int:
	var life: float = _config.trail_seconds
	var written: int = 0
	_flat_changed = false
	_flat_next_change = INF
	for index: int in births.size():
		var birth: float = births[index]
		# Dead or not yet born: the predicate of `_fade(birth, life) <= 0`.
		if birth == NO_TIME or birth > _now or 1.0 - (_now - birth) / life <= 0.0:
			if birth != NO_TIME and birth > _now:
				_flat_next_change = minf(_flat_next_change, birth)
			continue
		_flat_next_change = minf(_flat_next_change, birth + life - DEATH_EARLY_SECONDS)
		var at: int = written
		written += 1
		if held_index[at] == index and held_birth[at] == birth:
			continue
		held_index[at] = index
		held_birth[at] = birth
		_flat_changed = true
		_put_flat(data, at, places[index], colors[sources[index]], alpha, birth)
	return written


## The write of the born streaks or bands alone (KI-071), when the last write found the ring full:
## the flat counterpart of `_write_born_sparks` (`oldest_slot`: the next slot to be replaced).
## Sets `_flat_changed` and `_flat_next_change` as `_write_flat` would; returns false, having
## written nothing, when the born particles, or the oldest one, are not all alive.
func _write_born_flat(births: PackedFloat64Array, places: Array[Transform3D],
		sources: PackedInt32Array, colors: Array[Color], alpha: float,
		data: PackedFloat32Array, held_index: PackedInt32Array,
		held_birth: PackedFloat64Array, born: PackedInt32Array, oldest_slot: int) -> bool:
	if born.is_empty() or born.size() >= births.size():
		return false
	var life: float = _config.trail_seconds
	var oldest: float = births[oldest_slot]
	if oldest == NO_TIME or oldest > _now or 1.0 - (_now - oldest) / life <= 0.0:
		return false
	for slot: int in born:
		var birth: float = births[slot]
		if birth == NO_TIME or birth > _now or 1.0 - (_now - birth) / life <= 0.0:
			return false
	for slot: int in born:
		held_index[slot] = slot
		held_birth[slot] = births[slot]
		_put_flat(data, slot, places[slot], colors[sources[slot]], alpha, births[slot])
	_flat_changed = true
	_flat_next_change = oldest + life - DEATH_EARLY_SECONDS
	_born_writes += 1
	return true


## The instance `at` of a buffer of streaks or bands: `place`, the colour with `alpha`, and the
## custom data (0, 0, 0, `birth`).
static func _put_flat(data: PackedFloat32Array, at: int, place: Transform3D, color: Color,
		alpha: float, birth: float) -> void:
	var base: int = at * STRIDE
	var column_x: Vector3 = place.basis.x
	var column_y: Vector3 = place.basis.y
	var column_z: Vector3 = place.basis.z
	data[base] = column_x.x
	data[base + 1] = column_y.x
	data[base + 2] = column_z.x
	data[base + 3] = place.origin.x
	data[base + 4] = column_x.y
	data[base + 5] = column_y.y
	data[base + 6] = column_z.y
	data[base + 7] = place.origin.y
	data[base + 8] = column_x.z
	data[base + 9] = column_y.z
	data[base + 10] = column_z.z
	data[base + 11] = place.origin.z
	data[base + 12] = color.r
	data[base + 13] = color.g
	data[base + 14] = color.b
	data[base + 15] = alpha
	data[base + 19] = birth


func _fade(birth: float, life: float) -> float:
	if birth == NO_TIME or birth > _now:
		return 0.0
	return maxf(0.0, 1.0 - (_now - birth) / life)


func _count(births: PackedFloat64Array, life: float) -> int:
	var alive: int = 0
	for birth: float in births:
		if birth != NO_TIME and birth <= _now and _now - birth < life:
			alive += 1
	return alive
