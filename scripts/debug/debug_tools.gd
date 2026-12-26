class_name DebugTools
extends Node
## The debug module (scenes/debug/debug_tools.tscn; docs/TECHNICAL_PLAN.md TD-014; layer rule
## R9 of docs/ARCHITECTURE.md). The application shell loads it by path, and only where
## `OS.is_debug_build()` is true; no script outside scripts/debug names a class of this
## folder, so everything else reaches the module through `call`.
##
## Phase 01 holds the read-only tools of its systems (docs/plans/PHASE_01.md section 4.4):
## the collision display, and the state read-out with the frame statistics (`StateReadout`,
## task `01-input-latency-tick-rate`). A tool that changes a race waits for the request
## interface of the host (Phase 05).
##
## Phase 02 adds the skill read-out (`SkillReadout`, task `02-flow-hud-feedback`): approach
## timing, opportunity ids, the outcome and reason of each record of the skill log, the chain
## charge and the active speed sources of the racer on the screen.
##
## Keys: F3 shows and hides the collision display, F4 the state read-out, F5 the skill read-out.

const TOGGLE_COLLISION_KEY: Key = KEY_F3
const TOGGLE_READOUT_KEY: Key = KEY_F4
const TOGGLE_SKILLS_KEY: Key = KEY_F5

var _context: AppContext = null
var _collision: CollisionDisplay = null
var _readout: StateReadout = null
var _skills: SkillReadout = null


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == TOGGLE_COLLISION_KEY or key.keycode == TOGGLE_COLLISION_KEY:
		set_collision_display_visible(not is_collision_display_visible())
		get_viewport().set_input_as_handled()
	elif key.physical_keycode == TOGGLE_READOUT_KEY or key.keycode == TOGGLE_READOUT_KEY:
		set_state_readout_visible(not is_state_readout_visible())
		get_viewport().set_input_as_handled()
	elif key.physical_keycode == TOGGLE_SKILLS_KEY or key.keycode == TOGGLE_SKILLS_KEY:
		set_skill_readout_visible(not is_skill_readout_visible())
		get_viewport().set_input_as_handled()


## Called by the shell with its typed context, before the first screen is shown: the module
## builds its tools for the course of the context and follows every screen that is shown.
func attach(context: AppContext) -> void:
	_context = context
	_collision = CollisionDisplay.new()
	_collision.name = "CollisionDisplay"
	_collision.visible = false
	add_child(_collision)
	_collision.build(context.course, context.simulation_config)
	_readout = StateReadout.new()
	_readout.name = "StateReadout"
	_readout.visible = false
	add_child(_readout)
	_readout.attach(context)
	_skills = SkillReadout.new()
	_skills.name = "SkillReadout"
	_skills.visible = false
	add_child(_skills)
	if context.transitions != null:
		context.transitions.screen_changed.connect(_on_screen_changed)
		_on_screen_changed(context.transitions.get_screen())


func set_collision_display_visible(shown: bool) -> void:
	if _collision == null:
		return
	_collision.visible = shown
	if shown:
		_collision.refresh()


func is_collision_display_visible() -> bool:
	return _collision != null and _collision.visible


## The collision display, or null before `attach`.
func get_collision_display() -> Node3D:
	return _collision


func set_state_readout_visible(shown: bool) -> void:
	if _readout == null:
		return
	_readout.visible = shown
	if shown:
		_readout.refresh()


func is_state_readout_visible() -> bool:
	return _readout != null and _readout.visible


## The state read-out, or null before `attach`.
func get_state_readout() -> CanvasLayer:
	return _readout


func set_skill_readout_visible(shown: bool) -> void:
	if _skills == null:
		return
	_skills.visible = shown
	if shown:
		_skills.refresh()


func is_skill_readout_visible() -> bool:
	return _skills != null and _skills.visible


## The skill read-out, or null before `attach`.
func get_skill_readout() -> CanvasLayer:
	return _skills


func _on_screen_changed(screen: Node) -> void:
	if _collision != null:
		_collision.watch(screen as RaceScreen)
	if _readout != null:
		_readout.watch(screen as RaceScreen)
	if _skills != null:
		_skills.watch(screen as RaceScreen)
