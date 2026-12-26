class_name UiTheme
extends RefCounted
## The names under which the one `Theme` of the game (resources/ui/fourward_theme.tres;
## docs/TECHNICAL_PLAN.md TD-009 and TD-040) holds the shared visual language: the starting
## palette of 08 section 3, the layout measures at the 1920x1080 base (32 px margin, 8/16/24
## rhythm), the two fonts and the type scale, and the slanted panel styles. Components read
## colours, fonts and styles from the theme by these names and hold no colour of their own; the
## athlete colours reach the HUD as data (`HudRoster`).

const THEME_PATH: String = "res://resources/ui/fourward_theme.tres"

const PALETTE: StringName = &"FourwardPalette"
const LAYOUT: StringName = &"FourwardLayout"
const FONTS: StringName = &"FourwardFonts"
const STYLES: StringName = &"FourwardStyles"

## The names of the nine colours of 08 section 3 (their values are in the theme only).
const PALETTE_NAMES: Array[StringName] = [
	&"ink", &"panel", &"white", &"secondary", &"pink", &"cyan", &"purple", &"yellow", &"red",
]

## The type scale: Label variations of the theme. Display is the bold italic style of rank,
## speed and countdown; plain is the style of small text. The rank ordinal, the row names and
## the names of the local row are display types with a colour of their own.
const TYPE_COUNTDOWN: StringName = &"HudCountdown"
const TYPE_DISPLAY_XL: StringName = &"HudDisplayXL"
const TYPE_DISPLAY_L: StringName = &"HudDisplayL"
const TYPE_DISPLAY_M: StringName = &"HudDisplayM"
const TYPE_DISPLAY_S: StringName = &"HudDisplayS"
const TYPE_PLAIN_M: StringName = &"HudPlainM"
const TYPE_PLAIN_S: StringName = &"HudPlainS"
const TYPE_RANK_ORDINAL: StringName = &"HudRankOrdinal"
const TYPE_ROW_NAME: StringName = &"HudRowName"
const TYPE_ROW_NAME_LOCAL: StringName = &"HudRowNameLocal"
## The readiness texts of the FLOW panel (task 02-flow-hud-feedback): READY and BOOST in cyan,
## OVERDRIVE READY and OVERDRIVE in the gold of the full meter; and the skill callouts with the
## FLOW that they paid.
const TYPE_FLOW_READY: StringName = &"HudFlowReady"
const TYPE_FLOW_GOLD: StringName = &"HudFlowGold"
const TYPE_CALLOUT: StringName = &"HudCallout"
const TYPE_CALLOUT_VALUE: StringName = &"HudCalloutValue"
## The names of the rivals beside their offscreen indicators: small, white with an ink outline.
const TYPE_MARKER: StringName = &"HudMarker"
const TYPE_SCALE: Array[StringName] = [
	TYPE_COUNTDOWN, TYPE_DISPLAY_XL, TYPE_DISPLAY_L, TYPE_DISPLAY_M, TYPE_DISPLAY_S,
	TYPE_PLAIN_M, TYPE_PLAIN_S, TYPE_RANK_ORDINAL, TYPE_ROW_NAME, TYPE_ROW_NAME_LOCAL,
	TYPE_FLOW_READY, TYPE_FLOW_GOLD, TYPE_CALLOUT, TYPE_CALLOUT_VALUE, TYPE_MARKER,
]
## Panel variations of the theme.
const PANEL: StringName = &"HudPanel"
const PANEL_RANK_PLATE: StringName = &"HudRankPlate"
const PANEL_FLOW: StringName = &"HudFlowPanel"
const PANEL_SPEED: StringName = &"HudSpeedPanel"
const PANEL_END: StringName = &"HudEndPanel"
const PANEL_CALLOUT: StringName = &"HudCalloutPanel"

static var _theme: Theme = null


## The theme of the game, loaded once.
static func get_theme() -> Theme:
	if _theme == null:
		_theme = load(THEME_PATH) as Theme
	return _theme


static func color(name: StringName) -> Color:
	return get_theme().get_color(name, PALETTE)


static func measure(name: StringName) -> int:
	return get_theme().get_constant(name, LAYOUT)


static func font(name: StringName) -> Font:
	return get_theme().get_font(name, FONTS)


static func style(name: StringName) -> StyleBox:
	return get_theme().get_stylebox(name, STYLES)


## The font size of a type of the type scale.
static func font_size(type: StringName) -> int:
	return get_theme().get_font_size(&"font_size", type)


static func type_font(type: StringName) -> Font:
	return get_theme().get_font(&"font", type)


## How far a slanted style box reaches beyond the left and the right edge of a rect of the given
## height once it is drawn: its skew moves the top and the bottom edge by half the height, and
## its expand margins (negative here) pull the box in. Never below zero.
static func overhang(box: StyleBox, height: float) -> float:
	var flat: StyleBoxFlat = box as StyleBoxFlat
	if flat == null:
		return 0.0
	var reach: float = absf(flat.skew.x) * 0.5 * height
	return maxf(0.0, reach + maxf(flat.expand_margin_left, flat.expand_margin_right))


## The label settings that every HUD text shares: a type of the type scale, no automatic
## translation (the texts are translated where they are made, `UiText`), no mouse input.
static func prepare_label(label: Label, type: StringName) -> void:
	label.theme_type_variation = type
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
