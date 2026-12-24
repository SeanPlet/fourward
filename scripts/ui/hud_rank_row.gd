class_name HudRankRow
extends PanelContainer
## One compact row of the standings (08 section 5, top left): the place, a bar in the athlete
## colour and the name. The row of the local racer is filled with its athlete colour, as the
## pitch fills it, and its texts turn dark. The name shrinks to the room of the row, down to the
## smallest name size of the theme, so that a long name does not clip (08 section 3). The
## colour of the athlete is data (`HudRoster`); every other colour comes from the theme.

## The share of a font size that an italic last glyph may reach beyond its advance.
const ITALIC_ROOM_SHARE: float = 0.25

var _number: Label = null
var _accent: ColorRect = null
var _name: Label = null
var _slot: int = -1
var _local: bool = false
var _athlete_color: Color
var _local_style: StyleBoxFlat = null
var _name_size: int = 0
var _name_fits: bool = true
var _log: HudAssignmentLog = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override(&"panel", UiTheme.style(&"row"))
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	add_child(line)
	_number = Label.new()
	_number.name = "Number"
	UiTheme.prepare_label(_number, UiTheme.TYPE_ROW_NAME)
	_number.custom_minimum_size.x = UiTheme.measure(&"row_number_width")
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(_number)
	_accent = ColorRect.new()
	_accent.name = "Accent"
	_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_accent.custom_minimum_size.x = UiTheme.measure(&"row_accent_width")
	line.add_child(_accent)
	_name = Label.new()
	_name.name = "Name"
	UiTheme.prepare_label(_name, UiTheme.TYPE_ROW_NAME)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# A last resort for a name that is too long even at the smallest size: it never overflows.
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.add_child(_name)


## The slot whose racer the row shows, and the log of its assignments. Called once.
func setup(slot: int, log: HudAssignmentLog) -> void:
	_slot = slot
	_log = log
	name = "Row%d" % slot


## The athlete of the slot: the name, at the largest size that fits `row_width`, and the colour.
func show_athlete(display_name: String, athlete_color: Color, row_width: float) -> void:
	var largest: int = UiTheme.font_size(UiTheme.TYPE_ROW_NAME)
	var smallest: int = mini(largest, UiTheme.measure(&"name_size_min"))
	var room: float = name_room(row_width)
	var font: Font = UiTheme.type_font(UiTheme.TYPE_ROW_NAME)
	_name_size = fitted_size(display_name, font, largest, smallest, room)
	_name_fits = text_width(display_name, font, _name_size) <= room
	_name.add_theme_font_size_override(&"font_size", _name_size)
	_log.set_text(_name, &"row_name", display_name)
	_athlete_color = athlete_color
	_local_style = (UiTheme.style(&"local_row") as StyleBoxFlat).duplicate() as StyleBoxFlat
	_local_style.bg_color = athlete_color
	_apply_look()
	_log.count(&"row_color")


## The row of the local racer is filled with its athlete colour.
func set_local(local: bool) -> void:
	_local = local
	_apply_look()
	_log.count(&"row_local")


## The place that the row shows, from 1.
func show_place(place: int) -> void:
	_log.set_text(_number, &"row_number", str(place))


func get_slot() -> int:
	return _slot


func is_local() -> bool:
	return _local


func get_place_text() -> String:
	return _number.text


func get_name_text() -> String:
	return _name.text


func get_name_label() -> Label:
	return _name


## The font size that the name is shown at, and whether the whole name fits the row at it.
func get_name_size() -> int:
	return _name_size


func is_name_fitted() -> bool:
	return _name_fits


func get_accent_color() -> Color:
	return _accent.color


## The fill of the row: the athlete colour for the local racer, the panel colour otherwise.
func get_fill_color() -> Color:
	var box: StyleBoxFlat = get_theme_stylebox(&"panel") as StyleBoxFlat
	return box.bg_color if box != null else UiTheme.color(&"panel")


## The width that a row of `row_width` leaves for the name: the row less its content margins,
## the place, the accent bar, the gaps between them and the reach of an italic last glyph.
static func name_room(row_width: float) -> float:
	var box: StyleBox = UiTheme.style(&"row")
	return (row_width - box.get_margin(SIDE_LEFT) - box.get_margin(SIDE_RIGHT)
			- float(UiTheme.measure(&"row_number_width"))
			- float(UiTheme.measure(&"row_accent_width"))
			- 2.0 * float(UiTheme.measure(&"space_s")))


## The width of a text at a font size, with the reach of an italic last glyph.
static func text_width(text: String, font: Font, font_size: int) -> float:
	return (font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			+ ceilf(ITALIC_ROOM_SHARE * float(font_size)))


## The largest size from `largest` down to `smallest` at which the text fits `room`.
static func fitted_size(text: String, font: Font, largest: int, smallest: int,
		room: float) -> int:
	var size: int = largest
	while size > smallest and text_width(text, font, size) > room:
		size -= 1
	return size


func _apply_look() -> void:
	var type: StringName = UiTheme.TYPE_ROW_NAME_LOCAL if _local else UiTheme.TYPE_ROW_NAME
	_number.theme_type_variation = type
	_name.theme_type_variation = type
	if _local and _local_style != null:
		add_theme_stylebox_override(&"panel", _local_style)
		_accent.color = UiTheme.color(&"white")
	else:
		add_theme_stylebox_override(&"panel", UiTheme.style(&"row"))
		_accent.color = _athlete_color
