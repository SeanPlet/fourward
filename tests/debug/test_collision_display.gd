extends "res://tests/harness/suite.gd"
## The debug module and its collision display (scenes/debug/debug_tools.tscn;
## docs/TECHNICAL_PLAN.md TD-014; docs/plans/PHASE_01.md section 4.4, "Debug tools"), loaded
## by the real shell with the debug-build check injected. The display is read-only: it draws
## the boxes of the proxy data and the racer volume, and the race is the same with it and
## without it.
##
## This suite names no class of scripts/debug (layer rule R9): it reaches the module by the
## path that the shell holds and through `call`, as every script outside that folder must.

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const TOLERANCE: float = 0.0001
## The meshes hold 32-bit numbers: at 720 m one step of such a number is 0.00006 m.
const MESH_TOLERANCE_M: float = 0.002
const VERTICES_PER_BOX: int = 24

var _shell: GameManager = null
var _tools: Node = null
var _display: Node3D = null
var _screen: RaceScreen = null
var _driver: SimulationDriver = null
var _config: SimulationConfig = null
var _proxies: Array[CollisionProxy] = []
var _field: HazardField = null


func set_up() -> void:
	_shell = _make_shell(true)
	_tools = _shell.get_context().debug_tools
	_screen = _shell.get_race_screen()
	_driver = _screen.get_driver()
	_driver.auto_advance = false
	_config = _screen.get_simulation_config()
	_proxies = _screen.get_course().build_proxies()
	_field = HazardField.new(_proxies, _config)
	if _tools != null:
		_display = _tools.call(&"get_collision_display")


func tear_down() -> void:
	if _shell != null:
		_shell.free()
		_shell = null


func test_the_module_builds_a_hidden_display_for_the_course_of_the_context() -> void:
	if not _has_display():
		return
	check(_display.get_parent() == _tools, "the display is a child of the module")
	check(not _display.visible, "the display starts hidden")
	check_eq(_tools.call(&"is_collision_display_visible"), false, "the module says: hidden")
	var moving: int = 0
	for proxy: CollisionProxy in _proxies:
		if proxy.schedule != null:
			moving += 1
	check(moving >= 1, "the course has a proxy on a schedule")
	check_eq(_display.call(&"static_box_count"), _proxies.size() - moving, "boxes that stand still")
	check_eq(_display.call(&"moving_box_count"), moving, "boxes on a schedule")
	check_eq(_display.call(&"static_vertex_count"),
			VERTICES_PER_BOX * (_proxies.size() - moving), "line vertices: 24 per box")


func test_every_box_is_the_box_of_its_proxy() -> void:
	if not _has_display():
		return
	_tools.call(&"set_collision_display_visible", true)
	var merged: AABB = AABB()
	var first: bool = true
	for index: int in _proxies.size():
		var proxy: CollisionProxy = _proxies[index]
		var wanted: PackedFloat64Array = _field.box_at(index, 0)
		var drawn: PackedFloat64Array = _display.call(&"drawn_box", proxy.id)
		check_eq(drawn, wanted, "box of proxy %d before the race" % proxy.id)
		if proxy.schedule != null:
			continue
		var box: AABB = _world_box(wanted)
		merged = box if first else merged.merge(box)
		first = false
	check_eq(_display.call(&"drawn_box", -77), PackedFloat64Array(), "an id that is not there")
	# The lines that were built span exactly the boxes of the proxies that stand still.
	var bounds: AABB = _display.call(&"static_bounds")
	for axis: int in 3:
		check_near(bounds.position[axis], merged.position[axis], MESH_TOLERANCE_M,
				"start of the lines on axis %d" % axis)
		check_near(bounds.end[axis], merged.end[axis], MESH_TOLERANCE_M,
				"end of the lines on axis %d" % axis)


func test_the_moving_box_and_the_racer_volume_follow_the_race() -> void:
	if not _has_display():
		return
	_tools.call(&"set_collision_display_visible", true)
	var moving: int = -1
	for index: int in _proxies.size():
		if _proxies[index].schedule != null:
			moving = index
	if not check(moving >= 0, "the course has a proxy on a schedule"):
		return
	var schedule: ProxySchedule = _proxies[moving].schedule
	var race_ticks: int = schedule.start_tick(_config) + schedule.travel_ticks(_config) / 2
	var start_tick: int = _driver.get_simulation().get_start_tick()
	var stepped: int = 0
	for index: int in start_tick + race_ticks:
		stepped += _driver.advance(_config.tick_seconds())
	check_eq(stepped, start_tick + race_ticks, "ticks stepped")
	# Half a tick more: the frame lies between the states of the last two ticks.
	_driver.advance(1.5 * _config.tick_seconds())
	_screen.refresh_view()
	_display.call(&"refresh")
	var previous: RaceState = _driver.get_previous_state()
	var current: RaceState = _driver.get_current_state()
	var wanted: PackedFloat64Array = PackedFloat64Array()
	for bound: int in HazardField.BOUND_COUNT:
		wanted.append(lerpf(_field.bound_at(moving, bound, previous.tick - start_tick),
				_field.bound_at(moving, bound, current.tick - start_tick), 0.5))
	var drawn: PackedFloat64Array = _display.call(&"drawn_box", _proxies[moving].id)
	if check_eq(drawn.size(), wanted.size(), "bounds of the moving box"):
		for bound: int in wanted.size():
			check_near(drawn[bound], wanted[bound], TOLERANCE, "bound %d of the moving box" % bound)
	check_ne(drawn, _field.box_at(moving, 0), "the box has moved along its schedule")
	# The racer volume: the tunables of the race, where the racer is drawn.
	var params: MovementParams = _driver.get_simulation().get_params()
	var racer: RacerStandIn = _screen.get_racer()
	var volume: PackedFloat64Array = _display.call(&"drawn_racer_box")
	if not check_eq(volume.size(), HazardField.BOUND_COUNT, "bounds of the racer volume"):
		return
	check_near(volume[HazardField.S_MAX] - volume[HazardField.S_MIN], params.racer_length,
			TOLERANCE, "length of the racer volume")
	check_near(volume[HazardField.LATERAL_MAX] - volume[HazardField.LATERAL_MIN],
			params.racer_width, TOLERANCE, "width of the racer volume")
	check_near(volume[HazardField.HEIGHT_MAX] - volume[HazardField.HEIGHT_MIN],
			params.body_height(racer.is_drawn_low()), TOLERANCE, "height of the racer volume")
	check_near(0.5 * (volume[HazardField.S_MIN] + volume[HazardField.S_MAX]),
			racer.get_drawn_s(), TOLERANCE, "the volume stands where the racer is drawn (s)")
	check_near(volume[HazardField.HEIGHT_MIN], racer.get_drawn_height(), TOLERANCE,
			"bottom of the volume")


func test_f3_shows_and_hides_the_display() -> void:
	if not _has_display():
		return
	_send_f3(true, false)
	check(_display.visible, "F3 shows the display")
	check_eq(_tools.call(&"is_collision_display_visible"), true, "the module says: shown")
	_send_f3(true, true)
	check(_display.visible, "a key echo changes nothing")
	_send_f3(false, false)
	check(_display.visible, "letting go of the key changes nothing")
	_send_f3(true, false)
	check(not _display.visible, "F3 again hides the display")
	_send_f3(false, false)
	check(not _display.visible, "letting go of the key changes nothing again")


func test_the_race_is_the_same_with_the_display_and_without_it() -> void:
	if not _has_display():
		return
	_tools.call(&"set_collision_display_visible", true)
	var ticks: int = (_driver.get_simulation().get_start_tick()
			+ _config.seconds_to_ticks(2.0))
	var hashes_with: PackedInt64Array = _run_and_hash(_screen, ticks, _display)
	var plain_shell: GameManager = _make_shell(false)
	check_null(plain_shell.get_context().debug_tools, "the second shell has no debug module")
	var plain_screen: RaceScreen = plain_shell.get_race_screen()
	plain_screen.get_driver().auto_advance = false
	var hashes_without: PackedInt64Array = _run_and_hash(plain_screen, ticks, null)
	plain_shell.free()
	check_eq(hashes_with.size(), ticks, "hashes of the race with the display")
	check_eq(hashes_with, hashes_without, "state hash of every tick, with and without the display")


func _make_shell(is_debug_build: bool) -> GameManager:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	var shell: GameManager = scene.instantiate() as GameManager
	shell.user_args = UserArgs.new()
	shell.embedded = true
	shell.debug_build_check = func() -> bool: return is_debug_build
	scene_tree().root.add_child(shell)
	return shell


## Hands one F3 key event to the scene. Every call makes an event of its own: the engine warns
## where one event object is parsed twice in a frame.
func _send_f3(pressed: bool, echo: bool) -> void:
	var key: InputEventKey = InputEventKey.new()
	key.device = InputEvent.DEVICE_ID_KEYBOARD
	key.physical_keycode = KEY_F3
	key.keycode = KEY_F3
	key.pressed = pressed
	key.echo = echo
	Input.parse_input_event(key)
	Input.flush_buffered_events()


func _has_display() -> bool:
	return (check_not_null(_tools, "the shell loaded the debug module")
			and check_not_null(_display, "the module has a collision display"))


## Steps a race tick by tick, draws every tick and returns the state hash after each of them.
func _run_and_hash(screen: RaceScreen, ticks: int, display: Node3D) -> PackedInt64Array:
	var hashes: PackedInt64Array = PackedInt64Array()
	var driver: SimulationDriver = screen.get_driver()
	var tick_seconds: float = screen.get_simulation_config().tick_seconds()
	for index: int in ticks:
		driver.advance(tick_seconds)
		screen.refresh_view()
		if display != null:
			display.call(&"refresh")
		hashes.append(driver.get_simulation().state_hash())
	return hashes


## The world box of a proxy box that is given in track-local metres of route 0.
func _world_box(box: PackedFloat64Array) -> AABB:
	var course: RaceCourse = _screen.get_course()
	var low: Vector3 = course.to_world(0, box[HazardField.S_MIN], box[HazardField.LATERAL_MIN],
			box[HazardField.HEIGHT_MIN])
	var high: Vector3 = course.to_world(0, box[HazardField.S_MAX], box[HazardField.LATERAL_MAX],
			box[HazardField.HEIGHT_MAX])
	return AABB(low, Vector3.ZERO).expand(high)
