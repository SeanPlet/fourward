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

@export_group("Boost feedback of Phase 02: plan values")
## The speed lines of a boost and of an Overdrive (`HudBoostOverlay`; TD-053): their fixed number,
## the shares of the inscribed ellipse of the picture between which they run (from 0.8 on they
## stay outside the centre corridor), the share of that span that one line is long, the seconds
## in which a line runs from the inner to the outer share, and the opacity in a boost and in an
## Overdrive.
@export var speed_line_count: int = 16
@export var speed_line_inner: float = 0.85
@export var speed_line_outer: float = 1.45
@export var speed_line_length: float = 0.3
@export var speed_line_seconds: float = 0.5
@export var boost_line_alpha: float = 0.35
@export var overdrive_line_alpha: float = 0.5
## The gold edge flash at the start of an Overdrive: its seconds and its opacity at the start.
@export var flash_seconds: float = 0.3
@export var flash_alpha: float = 0.55

## The longest callout that `problems` accepts.
const CALLOUT_SECONDS_MAX: float = 2.0
## The cap of the speed lines, the smallest inner share that keeps them out of the centre corridor
## (x 0.25 to 0.75, y 0.20 to 0.80; inside it only below 0.781) and the longest flash.
const SPEED_LINES_MAX: int = 32
const SPEED_LINE_INNER_MIN: float = 0.8
const FLASH_SECONDS_MAX: float = 0.5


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
	if speed_line_count < 0 or speed_line_count > SPEED_LINES_MAX:
		found.append("speed_line_count must be 0 to %d" % SPEED_LINES_MAX)
	if (not is_finite(speed_line_inner) or not is_finite(speed_line_outer)
			or speed_line_inner < SPEED_LINE_INNER_MIN or speed_line_outer <= speed_line_inner):
		found.append("speed_line_inner must be at least %.1f and below speed_line_outer"
				% SPEED_LINE_INNER_MIN)
	if not is_finite(speed_line_length) or speed_line_length <= 0.0 or speed_line_length > 1.0:
		found.append("speed_line_length must be above 0 and at most 1")
	if not is_finite(speed_line_seconds) or speed_line_seconds <= 0.0:
		found.append("speed_line_seconds must be positive")
	for alpha_name: String in ["boost_line_alpha", "overdrive_line_alpha", "flash_alpha"]:
		var alpha: float = get(alpha_name)
		if not is_finite(alpha) or alpha < 0.0 or alpha > 1.0:
			found.append("%s must be 0 to 1" % alpha_name)
	if not is_finite(flash_seconds) or flash_seconds < 0.0 or flash_seconds > FLASH_SECONDS_MAX:
		found.append("flash_seconds must be 0 to %.1f" % FLASH_SECONDS_MAX)
	return found
