class_name HudConfig
extends Resource
## Presentation tunables of the race HUD (docs/TECHNICAL_PLAN.md TD-040). Data:
## resources/ui/hud_config.tres. Nothing here reaches the simulation (layer rule R7).

const CONFIG_PATH: String = "res://resources/ui/hud_config.tres"

## How long GO stays in the centre after the first racing tick (08 section 4: "big centred
## 3/2/1/GO appears briefly then clears"). One second, as the race screen showed it before the
## HUD: the capture fixtures of the camera and of the racer wait for GO to clear.
@export var go_seconds: float = 1.0
## Length of the rank swap animation of the rows: inside the 120 to 250 ms of 08 section 6, and
## at most the 250 ms of the task.
@export var swap_seconds: float = 0.18
## Digits of the speed readout; the pitch shows three ("087").
@export var speed_digits: int = 3
## How long a skill callout stays, in seconds of frame time (01: "Brief feedback, no giant
## notifications over hazards"; task 02-flow-hud-feedback). A plan value: at most
## `CALLOUT_SECONDS_MAX`, so that a callout is gone before the next hazard of the greybox course.
@export var callout_seconds: float = 1.2

## The longest callout that `problems` accepts.
const CALLOUT_SECONDS_MAX: float = 2.0


static func load_default() -> HudConfig:
	return load(CONFIG_PATH) as HudConfig


func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if not is_finite(go_seconds) or go_seconds <= 0.0:
		found.append("go_seconds must be positive")
	if not is_finite(swap_seconds) or swap_seconds < 0.0 or swap_seconds > 0.25:
		found.append("swap_seconds must be 0 to 0.25")
	if speed_digits < 1:
		found.append("speed_digits must be at least 1")
	if (not is_finite(callout_seconds) or callout_seconds <= 0.0
			or callout_seconds > CALLOUT_SECONDS_MAX):
		found.append("callout_seconds must be above 0 and at most %.1f" % CALLOUT_SECONDS_MAX)
	return found
