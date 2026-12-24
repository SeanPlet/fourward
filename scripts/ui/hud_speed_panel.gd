class_name HudSpeedPanel
extends VBoxContainer
## The bottom-right panel of the live HUD (08 section 5): the large italic speed number with a
## small KM/H label, calculated from real motion (forward speed in m/s x 3.6), on a slanted
## plate. Above it the slot of the active module, hidden: Phase 01 has no module (Phase 06),
## and "passive-only builds hide empty slots".

const WIDEST_SPEED_DIGIT: String = "0"

var _module_slot: Control = null
var _plate: PanelContainer = null
var _speed: Label = null
var _unit: Label = null
var _model: HudViewModel = null
var _log: HudAssignmentLog = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	custom_minimum_size.x = UiTheme.measure(&"speed_panel_width")
	_module_slot = Control.new()
	_module_slot.name = "ModuleSlot"
	_module_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side: float = float(UiTheme.measure(&"module_slot_size"))
	_module_slot.custom_minimum_size = Vector2(side, side)
	_module_slot.size_flags_horizontal = Control.SIZE_SHRINK_END
	_module_slot.visible = false
	add_child(_module_slot)
	_plate = PanelContainer.new()
	_plate.name = "Plate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.theme_type_variation = UiTheme.PANEL_SPEED
	add_child(_plate)
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.alignment = BoxContainer.ALIGNMENT_END
	line.add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	_plate.add_child(line)
	_speed = Label.new()
	_speed.name = "Speed"
	UiTheme.prepare_label(_speed, UiTheme.TYPE_DISPLAY_XL)
	_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_child(_speed)
	_unit = Label.new()
	_unit.name = "Unit"
	UiTheme.prepare_label(_unit, UiTheme.TYPE_PLAIN_M)
	_unit.size_flags_vertical = Control.SIZE_SHRINK_END
	_unit.text = UiText.text(&"HUD_KMH")
	line.add_child(_unit)


func bind(model: HudViewModel, log: HudAssignmentLog, config: HudConfig) -> void:
	_model = model
	_log = log
	var font: Font = UiTheme.type_font(UiTheme.TYPE_DISPLAY_XL)
	_speed.custom_minimum_size.x = ceilf(HudRankRow.text_width(
			WIDEST_SPEED_DIGIT.repeat(maxi(1, config.speed_digits)), font,
			UiTheme.font_size(UiTheme.TYPE_DISPLAY_XL)))
	_model.speed_changed.connect(_on_speed_changed)


func get_speed_text() -> String:
	return _speed.text


func get_unit_text() -> String:
	return _unit.text


func get_module_slot() -> Control:
	return _module_slot


func get_plate() -> PanelContainer:
	return _plate


func _on_speed_changed() -> void:
	_log.set_text(_speed, &"speed", _model.get_speed_text())
