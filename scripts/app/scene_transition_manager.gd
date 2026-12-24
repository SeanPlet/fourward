class_name SceneTransitionManager
extends Node
## Swaps the screen under the application shell (docs/ARCHITECTURE.md section 2.2;
## docs/TECHNICAL_PLAN.md TD-008). A screen is a child of this node: showing another one
## removes the old screen and adds the new one, and the shell above stays as it is. It never
## calls `SceneTree.change_scene_to_file`, which would discard the shell.
##
## Phase 01 needs one screen, the race. Background loading, warm-up, the loading screen and
## back navigation are Phase 09 work.

## Emitted after a screen was added to the tree, and with null after the last one was removed.
signal screen_changed(screen: Node)

var _screen: Node = null


## The screen that is shown, or null.
func get_screen() -> Node:
	return _screen


## Instantiates the scene at `scene_path` and shows it. `prepare` is called with the new screen
## before it enters the tree: the shell hands it the typed context there. Returns the screen,
## or null if the path holds no scene that can be instantiated; the old screen then stays.
func show_scene(scene_path: String, prepare: Callable = Callable()) -> Node:
	var scene: PackedScene = load(scene_path) as PackedScene
	if scene == null or not scene.can_instantiate():
		return null
	var screen: Node = scene.instantiate()
	if prepare.is_valid():
		prepare.call(screen)
	show_screen(screen)
	return screen


## Shows a screen that the caller has built. The screen before it leaves the tree at once and
## is freed at the end of the frame, so a screen may ask for its own replacement.
func show_screen(screen: Node) -> void:
	_remove_screen()
	_screen = screen
	if screen != null:
		add_child(screen)
	screen_changed.emit(screen)


## Removes the screen that is shown.
func clear() -> void:
	if _screen == null:
		return
	_remove_screen()
	screen_changed.emit(null)


func _remove_screen() -> void:
	if _screen == null:
		return
	var old: Node = _screen
	_screen = null
	if old.get_parent() == self:
		remove_child(old)
	old.queue_free()
