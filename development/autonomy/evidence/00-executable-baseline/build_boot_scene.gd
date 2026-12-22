extends SceneTree
## Evidence script of task 00-executable-baseline. It writes res://scenes/boot/boot.tscn with the
## engine's own scene saver, so that the file has the layout the editor itself writes.
## The boot scene is an engineering placeholder: not production UI, not the splash screen.
##
## Run after `tools/dev/import` (the script reference needs the .uid file of boot.gd):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/build_boot_scene.gd

const SCENE_PATH: String = "res://scenes/boot/boot.tscn"
const SCRIPT_PATH: String = "res://scripts/boot/boot.gd"

const BACKGROUND_COLOR: Color = Color(0.055, 0.063, 0.082)
const NAME_COLOR: Color = Color(0.96, 0.96, 0.96)
const BADGE_COLOR: Color = Color(1.0, 0.76, 0.03)
const NOTE_COLOR: Color = Color(0.78, 0.8, 0.84)
const FACT_COLOR: Color = Color(0.6, 0.64, 0.7)

## Values of the editor-only property `layout_mode`, as the engine itself saved them in the first
## version of the scene file (3 for a root control, 2 for a child of a container); 1 is "anchors".
const LAYOUT_MODE_ANCHORS: int = 1
const LAYOUT_MODE_UNCONTROLLED: int = 3


func _initialize() -> void:
	quit(_build())


func _build() -> int:
	var boot_script: Script = load(SCRIPT_PATH) as Script
	if boot_script == null:
		print("BUILD_BOOT_SCENE_FAILED cannot load %s" % SCRIPT_PATH)
		return 1

	var root: Control = Control.new()
	root.name = "Boot"
	if not _fill_parent(root, LAYOUT_MODE_UNCONTROLLED):
		root.free()
		return 1
	root.set_script(boot_script)

	var background: ColorRect = ColorRect.new()
	background.name = "Background"
	background.color = BACKGROUND_COLOR
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(root, root, background)

	var center: CenterContainer = CenterContainer.new()
	center.name = "Center"
	_add(root, root, center)
	if not _fill_parent(background, LAYOUT_MODE_ANCHORS) or not _fill_parent(center, LAYOUT_MODE_ANCHORS):
		root.free()
		return 1

	var lines: VBoxContainer = VBoxContainer.new()
	lines.name = "Lines"
	lines.add_theme_constant_override(&"separation", 18)
	_add(root, center, lines)

	_add(root, lines, _label("ProjectName", "Fourward", 112, NAME_COLOR))
	_add(root, lines, _label("PlaceholderBadge", "ENGINEERING PLACEHOLDER", 44, BADGE_COLOR))
	_add(root, lines, _label("PlaceholderNote",
			"Phase 00 boot scene. Not production UI, not the splash screen, no gameplay.",
			26, NOTE_COLOR))
	_add(root, lines, _label("EngineVersion", "Engine: (set when the scene starts)", 26, FACT_COLOR))
	_add(root, lines, _label("Renderer", "Renderer: (set when the scene starts)", 26, FACT_COLOR))
	_add(root, lines, _label("Display", "Display server: (set when the scene starts)", 26, FACT_COLOR))

	var folder_error: Error = DirAccess.make_dir_recursive_absolute(SCENE_PATH.get_base_dir())
	if folder_error != OK:
		print("BUILD_BOOT_SCENE_FAILED cannot create the folder (%s)" % error_string(folder_error))
		root.free()
		return 1
	var packed: PackedScene = PackedScene.new()
	var pack_error: Error = packed.pack(root)
	var save_error: Error = FAILED
	if pack_error == OK:
		save_error = ResourceSaver.save(packed, SCENE_PATH)
	var node_count: int = packed.get_state().get_node_count() if pack_error == OK else 0
	root.free()
	if pack_error != OK or save_error != OK:
		print("BUILD_BOOT_SCENE_FAILED pack=%s save=%s"
				% [error_string(pack_error), error_string(save_error)])
		return 1
	print("BUILD_BOOT_SCENE_OK path=%s nodes=%d bytes=%d sha256=%s" % [SCENE_PATH, node_count,
			FileAccess.get_file_as_bytes(SCENE_PATH).size(), FileAccess.get_sha256(SCENE_PATH)])
	return 0


## Makes a control fill its parent through the two properties that the editor's layout menu sets
## (`layout_mode`, `anchors_preset`), so that the saved scene has the lines an editor save has.
## The first version of this script called `set_anchors_and_offsets_preset()`; the engine then
## saved `anchors_preset = 0` and no grow direction, which the editor would rewrite.
## Both properties are internal to the editor and absent from the API reference, so the function
## checks on the running engine that they exist and took the values.
func _fill_parent(control: Control, layout_mode: int) -> bool:
	var found: int = 0
	for info: Dictionary in control.get_property_list():
		if str(info["name"]) == "layout_mode" or str(info["name"]) == "anchors_preset":
			found += 1
	if found != 2:
		print("BUILD_BOOT_SCENE_FAILED %s: layout properties found: %d of 2" % [control.name, found])
		return false
	control.set(&"layout_mode", layout_mode)
	control.set(&"anchors_preset", Control.PRESET_FULL_RECT)
	var state: Array[Variant] = [control.get(&"layout_mode"), control.get(&"anchors_preset"),
			control.anchor_right, control.anchor_bottom, control.grow_horizontal, control.grow_vertical]
	var expected: Array[Variant] = [layout_mode, int(Control.PRESET_FULL_RECT), 1.0, 1.0,
			int(Control.GROW_DIRECTION_BOTH), int(Control.GROW_DIRECTION_BOTH)]
	print("BUILD_BOOT_SCENE layout %s: %s" % [control.name, str(state)])
	if state != expected:
		print("BUILD_BOOT_SCENE_FAILED %s: expected %s" % [control.name, str(expected)])
		return false
	return true


func _add(scene_root: Node, parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = scene_root


func _label(node_name: String, text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	return label
