class_name FollowCameraConfig
extends Resource
## Tunables of the follow camera (docs/TECHNICAL_PLAN.md TD-007 and TD-038; MASTER section 6).
## Data: resources/camera/follow_camera_config.tres. Lengths are in metres, angles in degrees.
## The four pack values start inside the ranges of MASTER 6 (7 to 9 m behind, 4 to 5 m above,
## vertical field of view 60 to 65 degrees, pitch 15 to 22 degrees down); a value may leave
## its range only with a new entry in docs/TECHNICAL_PLAN.md.

@export_group("Pack values")
## How far the camera stands behind the racer along the route.
@export var distance_behind_m: float = 7.2
## How far it stands above the surface of the route.
@export var height_above_m: float = 4.5
## The vertical field of view. A data value: the boost change of Phase 02 starts from it.
@export var vertical_fov_degrees: float = 62.0
## How far the view axis points below the direction of the route.
@export var pitch_down_degrees: float = 15.5

@export_group("Plan values, not pack values")
## The share of the racer's distance from the centreline that the camera follows: 1 keeps the
## racer in the middle of the picture, less keeps the track steadier.
@export var lateral_follow_share: float = 0.7
## Rate of the critically damped lateral smoothing, per second.
@export var lateral_rate: float = 20.0
## The share of the racer's height above the surface that the camera follows in a jump.
@export var jump_follow_share: float = 0.35
## How far the camera sinks while the racer slides.
@export var slide_drop_m: float = 0.06
## Rate of the critically damped vertical smoothing, per second.
@export var vertical_rate: float = 10.0
## A racer that moves sideways faster than this within one tick was put somewhere (a safe
## placement after a crash): the camera cuts to its place there instead of gliding.
@export var placement_lateral_speed_mps: float = 40.0
## The height above the racer's feet of the point that the camera keeps in sight; the
## collision avoidance shortens the line from this point to the camera.
@export var focus_height_m: float = 1.5
## Radius of the sphere that the collision avoidance keeps free around the camera.
@export var avoidance_radius_m: float = 0.3
## Rate at which the camera moves back out after an obstacle has passed, per second.
@export var avoidance_release_rate: float = 4.0
## The physics layers of the tier A colliders that the camera avoids.
@export_flags_3d_physics var collision_mask: int = 2

@export_group("Feedback of Phase 02: plan values, not pack values")
## How much the vertical field of view widens while a boost or an Overdrive runs (MASTER 6:
## "slight boost FOV"; 01: Overdrive "FOV change"). With 62 degrees the Overdrive reaches 65, the
## top of the range of MASTER 6 (TD-052).
@export var boost_fov_degrees: float = 1.5
@export var overdrive_fov_degrees: float = 3.0
## Rate of the critically damped spring of the field of view, per second.
@export var fov_rate: float = 6.0
## The shake of a hit: the largest offset of the camera across and up, how long it lasts, and its
## two frequencies. A function of the drawn race time since the hit, so it does not depend on the
## frame interval; it ends at zero, and it starts at zero.
@export var shake_amplitude_m: float = 0.06
@export var shake_seconds: float = 0.35
@export var shake_frequency_hz: float = 17.0
@export var shake_vertical_frequency_hz: float = 23.0


## Reasons why no camera can run on these values. Empty when one can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var numbers: Dictionary[String, float] = {
		"distance_behind_m": distance_behind_m,
		"height_above_m": height_above_m,
		"vertical_fov_degrees": vertical_fov_degrees,
		"pitch_down_degrees": pitch_down_degrees,
		"lateral_follow_share": lateral_follow_share,
		"lateral_rate": lateral_rate,
		"jump_follow_share": jump_follow_share,
		"slide_drop_m": slide_drop_m,
		"vertical_rate": vertical_rate,
		"placement_lateral_speed_mps": placement_lateral_speed_mps,
		"focus_height_m": focus_height_m,
		"avoidance_radius_m": avoidance_radius_m,
		"avoidance_release_rate": avoidance_release_rate,
		"boost_fov_degrees": boost_fov_degrees,
		"overdrive_fov_degrees": overdrive_fov_degrees,
		"fov_rate": fov_rate,
		"shake_amplitude_m": shake_amplitude_m,
		"shake_seconds": shake_seconds,
		"shake_frequency_hz": shake_frequency_hz,
		"shake_vertical_frequency_hz": shake_vertical_frequency_hz,
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
	if not found.is_empty():
		return found
	for value_name: String in ["distance_behind_m", "height_above_m", "lateral_rate",
			"vertical_rate", "placement_lateral_speed_mps", "avoidance_radius_m",
			"avoidance_release_rate"]:
		if numbers[value_name] <= 0.0:
			found.append("%s must be positive" % value_name)
	if vertical_fov_degrees < 1.0 or vertical_fov_degrees > 179.0:
		found.append("vertical_fov_degrees must be 1 to 179")
	if pitch_down_degrees < 0.0 or pitch_down_degrees >= 90.0:
		found.append("pitch_down_degrees must be 0 to below 90")
	for value_name: String in ["lateral_follow_share", "jump_follow_share"]:
		if numbers[value_name] < 0.0 or numbers[value_name] > 1.0:
			found.append("%s must be 0 to 1" % value_name)
	if slide_drop_m < 0.0 or focus_height_m < 0.0:
		found.append("slide_drop_m and focus_height_m must not be negative")
	if collision_mask == 0:
		found.append("collision_mask must name a physics layer")
	for value_name: String in ["boost_fov_degrees", "overdrive_fov_degrees", "shake_amplitude_m"]:
		if numbers[value_name] < 0.0:
			found.append("%s must not be negative" % value_name)
	for value_name: String in ["fov_rate", "shake_seconds", "shake_frequency_hz",
			"shake_vertical_frequency_hz"]:
		if numbers[value_name] <= 0.0:
			found.append("%s must be positive" % value_name)
	if (vertical_fov_degrees <= 179.0
			and vertical_fov_degrees + maxf(boost_fov_degrees, overdrive_fov_degrees) > 179.0):
		found.append("boost_fov_degrees and overdrive_fov_degrees must keep the field of view at"
				+ " most 179 degrees")
	return found
