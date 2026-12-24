class_name HudRoster
extends Resource
## Who races in each slot, as the HUD shows it: a display name and the athlete colour (08
## section 3: "Athlete colours identify people"). Data, never a literal of a HUD script. Phase 01
## has no athlete selection: resources/ui/hud_roster_placeholder.tres names the four athletes of
## MASTER section 5 in the slot colours of the placeholder racer (`RacerVisual.VARIANT_COLORS`).
## Phase 07 replaces it with the athlete definitions, Phase 05 with the lobby roster.

const PLACEHOLDER_PATH: String = "res://resources/ui/hud_roster_placeholder.tres"

## `names[slot]` and `colors[slot]` for the slots 0 to 3.
@export var names: PackedStringArray = PackedStringArray()
@export var colors: PackedColorArray = PackedColorArray()


func name_of(slot: int) -> String:
	return names[slot] if slot >= 0 and slot < names.size() else ""


## The colour of a slot; the secondary text colour of the theme for a slot without one.
func color_of(slot: int) -> Color:
	return colors[slot] if slot >= 0 and slot < colors.size() else UiTheme.color(&"secondary")


## A copy with the name of one slot replaced (capture fixtures and tests of long names). The
## roster that is copied stays as it is: a packed array is shared by `duplicate()` (packed
## arrays are passed by reference), so the copy gets arrays of its own.
func with_name(slot: int, display_name: String) -> HudRoster:
	var copy: HudRoster = duplicate() as HudRoster
	var copied_names: PackedStringArray = names.duplicate()
	if slot >= 0 and slot < copied_names.size():
		copied_names[slot] = display_name
	copy.names = copied_names
	copy.colors = colors.duplicate()
	return copy
