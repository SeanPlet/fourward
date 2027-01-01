class_name HudCalloutRow
extends PanelContainer
## One skill callout of the live HUD (`HudCalloutStack`): a shape, the label of the skill and the
## FLOW that it paid ("+15 FLOW"). Each kind has its own label and its own shape (a style of the
## theme: slanted bar, flat bar, disc, grounded box, outlined bar the other way; for the rails of
## Phase 03 a rounded rail that climbs, two rails side by side, and a turning corner), as well as
## its colour (01: "tier colour plus shape/label communicates state"). The athlete colour is not
## used: it stays the identity of the racer.

## The style of the shape of each kind, in the order of `HudCalloutModel.Kind`.
const ICON_STYLES: Array[StringName] = [
	&"callout_dodge", &"callout_slide", &"callout_trick", &"callout_landing", &"callout_gold",
	&"callout_grind", &"callout_transfer", &"callout_route",
]

var _icon: Panel = null
var _label: Label = null
var _amount: Label = null
var _kind: int = -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme_type_variation = UiTheme.PANEL_CALLOUT
	custom_minimum_size.x = UiTheme.measure(&"callout_width")
	visible = false
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", UiTheme.measure(&"space_m"))
	add_child(line)
	_icon = Panel.new()
	_icon.name = "Shape"
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side: float = float(UiTheme.measure(&"callout_icon_size"))
	_icon.custom_minimum_size = Vector2(side, side)
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.add_theme_stylebox_override(&"panel", UiTheme.style(ICON_STYLES[0]))
	line.add_child(_icon)
	var texts: VBoxContainer = VBoxContainer.new()
	texts.name = "Texts"
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_theme_constant_override(&"separation", 0)
	line.add_child(texts)
	_label = Label.new()
	_label.name = "Label"
	UiTheme.prepare_label(_label, UiTheme.TYPE_CALLOUT)
	texts.add_child(_label)
	_amount = Label.new()
	_amount.name = "Amount"
	UiTheme.prepare_label(_amount, UiTheme.TYPE_CALLOUT_VALUE)
	texts.add_child(_amount)


## Shows a callout of `kind` (`HudCalloutModel.Kind`) with the FLOW it paid; 0 shows no amount.
func show_callout(kind: int, amount: int) -> void:
	if kind != _kind:
		_kind = kind
		_icon.add_theme_stylebox_override(&"panel", UiTheme.style(ICON_STYLES[kind]))
		_label.text = HudCalloutModel.text_of(kind)
	_amount.text = HudCalloutModel.amount_text_of(amount)
	_amount.visible = _amount.text != ""
	visible = true


func clear() -> void:
	visible = false


func get_kind() -> int:
	return _kind if visible else -1


func get_label_text() -> String:
	return _label.text


func get_amount_text() -> String:
	return _amount.text


func get_shape() -> Panel:
	return _icon


func get_label() -> Label:
	return _label
