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
## The streaks of one trail segment: one behind each shoe.
const STREAKS: int = 2
## A segment is at least this long, so that a racer that stands still leaves no gap of zero.
const MIN_SEGMENT_M: float = 0.05
## Segments overlap by this share of the way between two of them.
const SEGMENT_OVERLAP: float = 1.1
const NO_TIME: float = -INF
## Floats of one instance in the instance data (`write_instances`): a `Transform3D` in the layout
## of `MultiMesh.buffer` (basis.x.x, basis.y.x, basis.z.x, origin.x, then the same for y and z),
## then the colour.
const STRIDE: int = 16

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
## The instance data of the frame drawn last (`write_instances`; KI-071): one buffer per tier of
## the sparks, one for the streaks and one for the bands, each with the cap of its pool, and how
## many instances of each were written.
var _spark_data: Array[PackedFloat32Array] = []
var _trail_data: PackedFloat32Array = PackedFloat32Array()
var _accent_data: PackedFloat32Array = PackedFloat32Array()
var _spark_written: PackedInt32Array = PackedInt32Array([0, 0, 0])
var _trail_written: int = 0
var _accent_written: int = 0
## The particle (pool index and birth) that each written streak or band instance holds: one that
## holds the same instance as in the frame before keeps its transform and colour and only gets its
## fade again. Cleared with the pools.
var _trail_held_index: PackedInt32Array = PackedInt32Array()
var _trail_held_birth: PackedFloat64Array = PackedFloat64Array()
var _accent_held_index: PackedInt32Array = PackedInt32Array()
var _accent_held_birth: PackedFloat64Array = PackedFloat64Array()
## The colour index of each band (all 0) and its one colour, the athlete colour.
var _accent_source: PackedInt32Array = PackedInt32Array()
var _accent_colors: Array[Color] = []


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
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		var data: PackedFloat32Array = PackedFloat32Array()
		data.resize(config.spark_cap * STRIDE)
		_spark_data[tier] = data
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
	_now = drawn_seconds
	var powerstep: PowerstepState = flow.powerstep
	var charge: int = clampi(powerstep.charge, 0, RacerEffectsConfig.TIER_COUNT)
	var skidding: bool = powerstep.skid_ticks_left > 0
	_spark_tier_now = maxi(charge, 1) if skidding else charge
	_trail_now = trail_source_of(flow)
	_pips_shown = skidding or charge > 0
	_pips_lit = charge
	_emit_sparks(place, motion, skidding)
	_emit_trail(place, motion.forward_speed)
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
		_spark_birth[slot] = minf(float(clock) / rate, _now)
		_spark_newest = maxf(_spark_newest, _spark_birth[slot])
		_spark_origin[slot] = place * Vector3(shoe, _config.shoe_height_m, 0.0)
		_spark_velocity[slot] = place.basis * (direction * speed)
		_spark_tier[slot] = _spark_tier_now


func _emit_trail(place: Transform3D, forward_speed: float) -> void:
	var interval: float = _config.trail_interval_seconds
	var target: int = floori(_now / interval)
	var first: int = maxi(_trail_clock + 1, target - _config.trail_cap + 1)
	_trail_clock = target
	if _trail_now == TrailSource.NONE or reduced_effects:
		return
	var length: float = maxf(absf(forward_speed) * interval * SEGMENT_OVERLAP, MIN_SEGMENT_M)
	var streak: Basis = place.basis * Basis.from_scale(Vector3(_config.trail_width_m, 1.0,
			length))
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
		if _trail_now == TrailSource.OVERDRIVE:
			var slot: int = _accent_next
			_accent_next = (slot + 1) % _config.accent_cap
			_accent_birth[slot] = born
			_accent_newest = maxf(_accent_newest, born)
			_accent_place[slot] = Transform3D(place.basis * Basis.from_scale(Vector3(
					_config.accent_width_m, 1.0, length)), place * Vector3(0.0,
					_config.accent_height_m, 0.0))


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
	_trail_held_index.fill(-1)
	_accent_held_index.fill(-1)


## Writes the instance data of the live particles of the moment drawn last (KI-071): the sparks of
## tier N into `get_spark_data(N)`, the streaks into `get_trail_data()`, the bands into
## `get_accent_data()`, each in the order of its pool, `STRIDE` floats per instance, with the
## values that the getters of each particle give (`spark_position`, `trail_place`, ...): a spark is
## a cube of `spark_size_m` times 0.5 + 0.5 x its fade in the colour of its tier (`tier_colors`,
## tiers 1 to 3), a streak has the colour of its source (`source_colors` by `TrailSource`), a
## band the athlete colour at 0.8 of its fade; the fade is the alpha.
func write_instances(tier_colors: Array[Color], source_colors: Array[Color]) -> void:
	_write_sparks(tier_colors)
	_trail_written = 0
	if has_live(EFFECT_TRAIL):
		_trail_written = _write_flat(_trail_birth, _trail_place, _trail_source, source_colors,
				1.0, _trail_data, _trail_held_index, _trail_held_birth)
	_accent_written = 0
	if has_live(EFFECT_ACCENT):
		_accent_written = _write_flat(_accent_birth, _accent_place, _accent_source,
				_accent_colors, 0.8, _accent_data, _accent_held_index, _accent_held_birth)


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


func _write_sparks(tier_colors: Array[Color]) -> void:
	_spark_written.fill(0)
	if not has_live(EFFECT_SPARKS):
		return
	var size: float = _config.spark_size_m
	var life: float = _config.spark_seconds
	for index: int in _spark_birth.size():
		var birth: float = _spark_birth[index]
		if birth == NO_TIME or birth > _now:
			continue
		var fade: float = maxf(0.0, 1.0 - (_now - birth) / life)
		if fade <= 0.0:
			continue
		var tier: int = clampi(_spark_tier[index], 1, RacerEffectsConfig.TIER_COUNT) - 1
		var spark_scale: float = size * (0.5 + 0.5 * fade)
		# As `spark_position`.
		var age: float = maxf(_now - birth, 0.0)
		var position: Vector3 = (_spark_origin[index] + _spark_velocity[index] * age
				+ Vector3.DOWN * (0.5 * _config.spark_gravity_mps2 * age * age))
		var color: Color = tier_colors[tier]
		var data: PackedFloat32Array = _spark_data[tier]
		var base: int = _spark_written[tier] * STRIDE
		# The basis is the scale alone: the other six floats stay 0 from `configure`.
		data[base] = spark_scale
		data[base + 3] = position.x
		data[base + 5] = spark_scale
		data[base + 7] = position.y
		data[base + 10] = spark_scale
		data[base + 11] = position.z
		data[base + 12] = color.r
		data[base + 13] = color.g
		data[base + 14] = color.b
		data[base + 15] = clampf(fade, 0.0, 1.0)
		_spark_written[tier] += 1


## Writes the live particles of a pool of flat streaks or bands into `data` and returns how many.
## A particle that holds the same instance as in the frame before (`held_index`, `held_birth`)
## keeps its transform and colour; every instance gets its alpha.
func _write_flat(births: PackedFloat64Array, places: Array[Transform3D],
		sources: PackedInt32Array, colors: Array[Color], alpha_scale: float,
		data: PackedFloat32Array, held_index: PackedInt32Array,
		held_birth: PackedFloat64Array) -> int:
	var life: float = _config.trail_seconds
	var written: int = 0
	for index: int in births.size():
		var birth: float = births[index]
		if birth == NO_TIME or birth > _now:
			continue
		var fade: float = maxf(0.0, 1.0 - (_now - birth) / life)
		if fade <= 0.0:
			continue
		var base: int = written * STRIDE
		if held_index[written] != index or held_birth[written] != birth:
			held_index[written] = index
			held_birth[written] = birth
			var place: Transform3D = places[index]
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
			var color: Color = colors[sources[index]]
			data[base + 12] = color.r
			data[base + 13] = color.g
			data[base + 14] = color.b
		data[base + 15] = clampf(alpha_scale * fade, 0.0, 1.0)
		written += 1
	return written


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
