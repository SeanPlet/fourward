extends Node
## Capture fixture of the placeholder racer (scenes/capture/racer_capture.tscn; task
## 01-placeholder-racer-rig; docs/VISUAL_REFERENCE_MAP.md section 4). It shows the TEMPORARY
## rigged racer through the real component `RacerVisual`: front, side and rear of the model,
## one key pose of each of the nine clips, the four colour variants side by side, and the rear
## view in the race from the follow camera of the real race screen. Every picture carries a
## label that says that it shows a temporary asset: such captures are valid for mechanics gates
## only (13 section 3). The model is not the art of Phase 07 and is not compared with the pitch.
##
## The model shots stand in a studio of the fixture: a ground plane, two lights, a plain
## background and a camera with fixed values (`CAMERAS`). Their pose is set on the animation
## player of the visual: a clip at a fixed share of its length (`phase`), chosen at a key of the
## generator script. The race shot then replaces the studio by the real shell, plays the
## recorded script `clean_01` on its race screen tick by tick (as scripts/capture/race_capture.gd
## does) to the first tick at which the racer runs on the ground at speed and the countdown
## text has gone, and draws that tick; there the clip is the one that `RacerClipSelector`
## chooses from the state.
##
## User arguments (after `--`):
##   --out-dir=<res path>   folder of the PNG files (required)
##   --log=<res path>       a text file that receives every line of the run (optional)
## One line with the counts of the model starts with RACER_CAPTURE_MODEL, one line per shot
## with RACER_CAPTURE_SHOT, the last line with RACER_CAPTURE_RESULT. Exit code 0 only if every
## check held and every image was saved. A headless run draws nothing: it poses and checks
## every shot, saves no image and says so in its result line.

## Emitted once, when the run is over or was refused.
signal run_finished(exit_code: int, report_line: String)

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
const RACE_SCRIPT: String = "clean_01"
const ARG_OUT_DIR: String = "out-dir"
const ARG_LOG: String = "log"
const RES_PREFIX: String = "res://"
const HEADLESS_DISPLAY: String = "headless"
const SUBJECT: String = "placeholder-racer"
const LABEL_TEXT: String = "TEMPORARY ASSET: placeholder racer of task 01-placeholder-racer-rig"
const LABEL_NOTE: String = "not production art, not an athlete of Phase 07"
## Frames that are drawn after the pose or the state was set and before the image is taken.
const SETTLE_FRAMES: int = 2
## The share of the base speed that counts as running.
const RUNNING_SPEED_SHARE: float = 0.99
const VARIANTS: int = 4
## How close the drawn pose must be to the clip sampled at its time: the dot product of the
## rotations of a bone, and the distance of the position of the hips in metres.
const POSE_DOT_MIN: float = 0.99999
const POSE_TOLERANCE_M: float = 0.0001
const VIEW_VARIANTS: String = "variants"
const VIEW_RACE: String = "race"

## The cameras of the studio: where the camera stands, the point that it looks at, and its
## projection. The orthographic views show the figure at its true proportions (`size` is the
## height of the view in metres); the camera looks 8.9 degrees down so that the ground and the
## shadow are seen. The front of the racer looks along -z. The three-quarter view stands 5.0 m
## from the figure, 50 degrees from its front towards +x.
const CAMERAS: Dictionary[String, Dictionary] = {
	"front": {"position": Vector3(0.0, 2.2, -8.0), "target": Vector3(0.0, 0.95, 0.0),
			"orthographic": true, "size": 2.4},
	"side": {"position": Vector3(8.0, 2.2, 0.0), "target": Vector3(0.0, 0.95, 0.0),
			"orthographic": true, "size": 2.4},
	"rear": {"position": Vector3(0.0, 2.2, 8.0), "target": Vector3(0.0, 0.95, 0.0),
			"orthographic": true, "size": 2.4},
	"three-quarter": {"position": Vector3(3.830, 1.6, -3.214), "target": Vector3(0.0, 0.85, 0.0),
			"orthographic": false, "fov": 32.0},
	"variants": {"position": Vector3(0.0, 2.2, -8.0), "target": Vector3(0.0, 0.95, 0.0),
			"orthographic": true, "size": 2.6},
}
## Where the variants stand for the shot of all four, 1 m apart: variant 0 at the left of the
## picture (the camera looks along +z, so +x is at the left).
const VARIANT_X: PackedFloat32Array = [1.5, 0.5, -0.5, -1.5]
## The shots in the order of their ids. `phase` is the share of the clip's length at which the
## pose is taken: a key of the generator (the take-off pose of `jump` is its end, the knees
## of `land` at 0.4, the pitch forward of `stumble` and the sitting up of `recover` at 0.35,
## the down pose of `crash` at its end; the run at the toe-off of the left foot).
const SHOTS: Array[Dictionary] = [
	{"id": "r01", "state": "front", "view": "front", "clip": &"idle", "phase": 0.0},
	{"id": "r02", "state": "side", "view": "side", "clip": &"idle", "phase": 0.0},
	{"id": "r03", "state": "rear", "view": "rear", "clip": &"idle", "phase": 0.0},
	{"id": "r04", "state": "pose-idle", "view": "three-quarter", "clip": &"idle", "phase": 0.5},
	{"id": "r05", "state": "pose-run", "view": "three-quarter", "clip": &"run", "phase": 0.35},
	{"id": "r06", "state": "pose-jump", "view": "three-quarter", "clip": &"jump", "phase": 1.0},
	{"id": "r07", "state": "pose-fall", "view": "three-quarter", "clip": &"fall", "phase": 0.5},
	{"id": "r08", "state": "pose-land", "view": "three-quarter", "clip": &"land", "phase": 0.4},
	{"id": "r09", "state": "pose-slide", "view": "three-quarter", "clip": &"slide", "phase": 0.0},
	{"id": "r10", "state": "pose-stumble", "view": "three-quarter", "clip": &"stumble",
			"phase": 0.35},
	{"id": "r11", "state": "pose-crash", "view": "three-quarter", "clip": &"crash", "phase": 1.0},
	{"id": "r12", "state": "pose-recover", "view": "three-quarter", "clip": &"recover",
			"phase": 0.35},
	{"id": "r13", "state": "variants", "view": VIEW_VARIANTS, "clip": &"idle", "phase": 0.0},
	{"id": "r14", "state": "race-rear", "view": VIEW_RACE},
]

## The set of the studio.
const GROUND_SIZE_M: float = 30.0
const GROUND_COLOR: Color = Color(0.55, 0.56, 0.58)
const BACKGROUND_COLOR: Color = Color(0.30, 0.32, 0.36)
const AMBIENT_COLOR: Color = Color(0.75, 0.78, 0.85)
const AMBIENT_ENERGY: float = 0.5
## The key light comes from the front, a little from +x, and casts the shadow; the fill light
## comes from behind, so that the rear view is lit too.
const KEY_LIGHT_DEGREES: Vector3 = Vector3(-50.0, 150.0, 0.0)
const FILL_LIGHT_DEGREES: Vector3 = Vector3(-35.0, 20.0, 0.0)
const FILL_LIGHT_ENERGY: float = 0.45
const SHADOW_DISTANCE_M: float = 30.0

## The arguments to use instead of the command line. Tests set it before the node enters the tree.
var user_args: UserArgs = null
## An embedded fixture prints nothing and never quits the engine.
var embedded: bool = false

var _out_dir: String = ""
var _log_path: String = ""
var _log_lines: PackedStringArray = PackedStringArray()
var _params: MovementParams = null
var _studio: Node3D = null
var _camera: Camera3D = null
var _racers: Array[RacerVisual] = []
var _model_line: String = ""
var _shell: GameManager = null
var _screen: RaceScreen = null
var _recording: RaceInputScript = null
var _setup: RaceSetup = null
var _race_params: MovementParams = null
var _race_tick: int = -1
var _label: Label = null
var _results: Array[Dictionary] = []
var _saved: int = 0
var _failed_checks: int = 0
var _finished: bool = false


func _ready() -> void:
	if user_args == null:
		user_args = UserArgs.new(OS.get_cmdline_user_args())
	var problems: PackedStringArray = _read_arguments()
	if problems.is_empty():
		problems = _build_studio()
	if not problems.is_empty():
		_finish(1, "RACER_CAPTURE_FAILED %s" % "; ".join(problems))
		return
	_run()


func is_finished() -> bool:
	return _finished


## One entry per shot that was taken, in the order of `SHOTS`: `id`, `state`, `ok` (the checks
## of the shot held), `clip`, `time`, `colors` (the albedo colours of the accent material of the
## racers that are shown), `shared` (the racers that are shown share mesh, skin and animation
## library), `tick` (the race shot; -1 for the studio), `details` and `file`.
func get_results() -> Array[Dictionary]:
	return _results


## The line with the counts of the model, as the run printed it.
func get_model_line() -> String:
	return _model_line


## The real shell and its race screen of the race shot; null before it.
func get_shell() -> GameManager:
	return _shell


func get_race_screen() -> RaceScreen:
	return _screen


## The tick of the race shot that the first pass found; -1 before it or if the race never shows
## the state.
func get_race_tick() -> int:
	return _race_tick


## True if a state of the race is the one of the race shot: the racer runs on the ground at
## speed, out of any recovery, changes no lane, and the countdown text ("GO") has gone.
func matches_race_shot(state: RaceState) -> bool:
	if _recording == null or _race_params == null:
		return false
	var racer: RacerState = state.racer_of_slot(_recording.slot)
	if racer == null:
		return false
	var motion: MotionState = racer.motion
	var go_ticks: int = _setup.config.seconds_to_ticks(HudConfig.load_default().go_seconds)
	return (state.phase == RaceState.Phase.RACING
			and HudFormat.countdown_value(state, _setup.config.ticks_per_second, go_ticks)
					== HudFormat.NO_COUNTDOWN
			and motion.mode == MotionState.Mode.GROUNDED
			and motion.recovery == MotionState.Recovery.NONE
			and not motion.is_changing_lane()
			and motion.forward_speed >= RUNNING_SPEED_SHARE * _race_params.base_speed)


func _read_arguments() -> PackedStringArray:
	var problems: PackedStringArray = user_args.problems()
	for unknown: String in user_args.unknown_names([ARG_OUT_DIR, ARG_LOG]):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	_out_dir = user_args.get_text(ARG_OUT_DIR)
	if not _is_project_path(_out_dir):
		problems.append("--%s needs a folder inside the project (res://...), got \"%s\""
				% [ARG_OUT_DIR, _out_dir])
	_log_path = user_args.get_text(ARG_LOG)
	if _log_path != "" and not _is_project_path(_log_path):
		problems.append("--%s needs a file inside the project (res://...), got \"%s\""
				% [ARG_LOG, _log_path])
		# A refused path is never written, not even with the reason of the refusal.
		_log_path = ""
	return problems


func _is_project_path(path: String) -> bool:
	return (path.begins_with(RES_PREFIX) and path.length() > RES_PREFIX.length()
			and not path.contains(".."))


## Builds the studio with the four variants of the racer, each on the real `RacerVisual`.
func _build_studio() -> PackedStringArray:
	var movement: MovementConfig = load(GameManager.MOVEMENT_CONFIG_PATH) as MovementConfig
	var simulation: SimulationConfig = (load(GameManager.SIMULATION_CONFIG_PATH)
			as SimulationConfig)
	if movement == null or simulation == null:
		return PackedStringArray(["the tunables %s and %s do not load" % [
				GameManager.MOVEMENT_CONFIG_PATH, GameManager.SIMULATION_CONFIG_PATH]])
	_params = MovementParams.new(movement, simulation)
	_studio = Node3D.new()
	_studio.name = "Studio"
	add_child(_studio)
	_add_studio_set()
	_camera = Camera3D.new()
	_camera.name = "Camera"
	_studio.add_child(_camera)
	_camera.current = true
	var problems: PackedStringArray = PackedStringArray()
	for index: int in VARIANTS:
		var racer: RacerVisual = RacerVisual.new()
		racer.name = "Racer%d" % index
		_studio.add_child(racer)
		racer.configure(_params)
		racer.set_variant(index)
		_racers.append(racer)
		if not racer.is_model_shown():
			problems.append("variant %d shows no model: %s" % [index,
					"; ".join(racer.get_model_problems())])
	if problems.is_empty():
		_model_line = _describe_model(_racers[0])
	_add_label()
	return problems


func _run() -> void:
	var headless: bool = DisplayServer.get_name() == HEADLESS_DISPLAY
	var size: Vector2i = get_tree().root.size
	_say(_model_line)
	for shot: Dictionary in SHOTS:
		var result: Dictionary = {}
		if shot["view"] == VIEW_RACE:
			var problems: PackedStringArray = _leave_studio_for_race()
			if not problems.is_empty():
				_finish(1, "RACER_CAPTURE_FAILED %s" % "; ".join(problems))
				return
			result = _show_race_shot(shot)
		else:
			result = _show_studio_shot(shot)
		if not result["ok"]:
			_failed_checks += 1
		_label.text = "%s | %s\n%s" % [LABEL_TEXT, LABEL_NOTE, result["caption"]]
		var file: String = "none"
		if headless:
			file = "skipped-headless"
		else:
			var path: String = _out_dir.path_join("%s_%s_%s_%dx%d.png" % [shot["id"], SUBJECT,
					shot["state"], size.x, size.y])
			var problem: String = await _save_capture(path)
			if problem == "":
				_saved += 1
				file = path
			else:
				file = "not-saved(%s)" % problem
		result["file"] = file
		_results.append(result)
		_say("RACER_CAPTURE_SHOT id=%s state=%s %s check=%s file=%s" % [shot["id"],
				shot["state"], result["details"], "ok" if result["ok"] else "failed", file])
	var all_saved: bool = headless or _saved == SHOTS.size()
	var report: String = ("RACER_CAPTURE_RESULT shots=%d saved=%d failed_checks=%d size=%dx%d"
			+ " display=%s driver=%s method=%s out_dir=%s") % [_results.size(), _saved,
			_failed_checks, size.x, size.y, DisplayServer.get_name(),
			RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_current_rendering_method(), _out_dir]
	_finish(0 if _failed_checks == 0 and all_saved else 1, report)


## Poses the racers of a studio shot and places the camera. Checks that every racer that is
## shown draws its model at the clip and time of the shot, and for the variants that they share
## mesh, skin and animation library.
func _show_studio_shot(shot: Dictionary) -> Dictionary:
	var view: String = shot["view"]
	var camera: Dictionary = CAMERAS[view]
	_place_camera(camera)
	var clip: StringName = shot["clip"]
	var shown: int = VARIANTS if view == VIEW_VARIANTS else 1
	var first: RacerVisual = _racers[0]
	var ok: bool = true
	var shared: bool = true
	var time: float = 0.0
	var length: float = 0.0
	var colors: PackedStringArray = PackedStringArray()
	for index: int in _racers.size():
		var racer: RacerVisual = _racers[index]
		racer.visible = index < shown
		racer.position = Vector3(VARIANT_X[index] if shown > 1 else 0.0, 0.0, 0.0)
		if index >= shown:
			continue
		var player: AnimationPlayer = racer.get_animation_player()
		length = player.get_animation(clip).length
		time = float(shot["phase"]) * length
		player.play(clip)
		player.seek(time, true)
		ok = ok and racer.is_model_shown() and _pose_matches(racer, clip, time)
		colors.append(_color_text(racer))
		shared = (shared and racer.get_mesh_instance().mesh == first.get_mesh_instance().mesh
				and racer.get_mesh_instance().skin == first.get_mesh_instance().skin
				and player.get_animation_library(&"")
				== first.get_animation_player().get_animation_library(&""))
	ok = ok and shared
	for index: int in shown:
		ok = ok and colors[index] == RacerVisual.VARIANT_COLORS[index]
	var details: String = ("view=%s clip=%s time=%.4f length=%.4f colors=%s shared=%s"
			+ " camera=%s") % [view, clip, time, length, ",".join(colors), shared,
			_camera_text(camera)]
	var caption: String = "%s %s | clip %s at %.3f s of %.3f s | %s" % [shot["id"],
			shot["state"], clip, time, length, _variant_caption(colors)]
	return {"id": shot["id"], "state": shot["state"], "ok": ok, "clip": clip, "time": time,
			"colors": colors, "shared": shared, "tick": -1, "details": details,
			"caption": caption}


## Frees the studio and builds the real shell for the race shot.
func _leave_studio_for_race() -> PackedStringArray:
	if _studio != null:
		remove_child(_studio)
		_studio.free()
		_studio = null
		_camera = null
		_racers.clear()
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	_shell = scene.instantiate() as GameManager if scene != null else null
	if _shell == null:
		return PackedStringArray(["%s is not the application shell" % SHELL_SCENE_PATH])
	_shell.user_args = UserArgs.new()
	_shell.embedded = true
	_shell.name = "Shell"
	add_child(_shell)
	_screen = _shell.get_race_screen()
	if _screen == null or _shell.is_finished():
		return PackedStringArray(["the shell did not show the race screen"])
	_recording = load(SCRIPT_FOLDER + RACE_SCRIPT + ".tres") as RaceInputScript
	if _recording == null:
		return PackedStringArray(["the recorded script %s does not load" % RACE_SCRIPT])
	_setup = ScriptedRaceRuns.setup_for(_recording, _shell.get_context())
	_race_params = MovementParams.new(_setup.movement, _setup.config)
	_race_tick = _find_race_tick()
	# From here on the fixture advances the race: the frame time of the engine moves nothing.
	_screen.get_driver().auto_advance = false
	if _screen.start_race(_setup, _recording) != OK:
		return PackedStringArray(["the race of %s cannot be set up" % RACE_SCRIPT])
	return PackedStringArray()


## The first pass: a race of the same set-up and script, stepped to the first tick whose state
## is the one of the race shot.
func _find_race_tick() -> int:
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(_setup) != OK:
		return -1
	var player: InputScriptPlayer = InputScriptPlayer.new(_recording, _setup.config,
			simulation.get_start_tick())
	var state: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		simulation.copy_state_to(state)
		if matches_race_shot(state):
			return state.tick
		if state.phase == RaceState.Phase.ENDED:
			break
	return -1


## Advances the race of the screen to the tick of the race shot and draws it there. Checks that
## the drawn state is that tick and the named state, and that the racer of the screen draws its
## model, at that state, with the clip `run`.
func _show_race_shot(shot: Dictionary) -> Dictionary:
	var driver: SimulationDriver = _screen.get_driver()
	var tick_seconds: float = _setup.config.tick_seconds()
	# One tick more than the named one: at fraction 0 the screen draws the state before the last.
	while (_race_tick >= 0 and driver.is_running()
			and driver.get_current_state().tick <= _race_tick):
		driver.advance(tick_seconds)
		# The follow camera lives through the same time as the race.
		_screen.refresh_view(tick_seconds)
	var drawn: RaceState = (driver.get_previous_state() if driver.is_running()
			else driver.get_current_state())
	_screen.refresh_view()
	var visual: RacerVisual = _screen.get_racer_visual()
	var motion: MotionState = drawn.racer_of_slot(_recording.slot).motion
	var ok: bool = (_race_tick >= 0 and drawn.tick == _race_tick and matches_race_shot(drawn)
			and visual.is_model_shown() and visual.get_drawn_clip() == RacerClipSelector.RUN
			and _pose_matches(visual, visual.get_drawn_clip(), visual.get_drawn_clip_time())
			and is_equal_approx(visual.get_drawn_s(), motion.s))
	var colors: PackedStringArray = PackedStringArray([_color_text(visual)])
	var camera: FollowCameraConfig = _screen.get_camera().get_config()
	var race_seconds: float = float(drawn.tick - drawn.start_tick) * tick_seconds
	var details: String = ("view=%s script=%s seed=%d tick=%d race_seconds=%.3f s=%.3f"
			+ " lateral=%.3f speed=%.3f clip=%s time=%.4f slot=%d colors=%s"
			+ " camera=behind:%.1f,above:%.1f,fov:%.1f,pitch:%.1f") % [VIEW_RACE, RACE_SCRIPT,
			_recording.race_seed, drawn.tick, race_seconds, motion.s, motion.lateral,
			motion.forward_speed, visual.get_drawn_clip(), visual.get_drawn_clip_time(),
			_recording.slot, colors[0], camera.distance_behind_m, camera.height_above_m,
			camera.vertical_fov_degrees, camera.pitch_down_degrees]
	var caption: String = ("%s %s | %s tick %d, %.2f s after the start | clip %s at %.3f s"
			+ " | slot %d %s | follow camera") % [shot["id"], shot["state"], RACE_SCRIPT,
			drawn.tick, race_seconds, visual.get_drawn_clip(), visual.get_drawn_clip_time(),
			_recording.slot, colors[0]]
	return {"id": shot["id"], "state": shot["state"], "ok": ok,
			"clip": visual.get_drawn_clip(), "time": visual.get_drawn_clip_time(),
			"colors": colors, "shared": true, "tick": drawn.tick, "details": details,
			"caption": caption}


## True if the skeleton of a racer holds the pose of a clip at a time, track by track. (The
## player itself says nothing once a clip that does not loop is posed at its end: it has
## finished, and its current animation is empty.)
func _pose_matches(racer: RacerVisual, clip: StringName, time: float) -> bool:
	var animation: Animation = racer.get_animation_player().get_animation(clip)
	var skeleton: Skeleton3D = racer.get_skeleton()
	if animation == null or skeleton == null:
		return false
	for track: int in animation.get_track_count():
		var bone_name: String = animation.track_get_path(track).get_concatenated_subnames()
		var bone: int = skeleton.find_bone(bone_name)
		if bone < 0:
			return false
		match animation.track_get_type(track):
			Animation.TYPE_ROTATION_3D:
				var rotation: Quaternion = animation.rotation_track_interpolate(track, time)
				if absf(rotation.dot(skeleton.get_bone_pose_rotation(bone))) < POSE_DOT_MIN:
					return false
			Animation.TYPE_POSITION_3D:
				var position: Vector3 = animation.position_track_interpolate(track, time)
				if skeleton.get_bone_pose_position(bone).distance_to(position) > POSE_TOLERANCE_M:
					return false
	return true


func _place_camera(camera: Dictionary) -> void:
	if camera["orthographic"]:
		_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		_camera.size = camera["size"]
	else:
		_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		_camera.fov = camera["fov"]
	_camera.look_at_from_position(camera["position"], camera["target"], Vector3.UP)


func _camera_text(camera: Dictionary) -> String:
	var position: Vector3 = camera["position"]
	var target: Vector3 = camera["target"]
	var projection: String = ("orthographic:%.2fm" % camera["size"] if camera["orthographic"]
			else "perspective:fov%.1f" % camera["fov"])
	return "%s,from:%.3f/%.3f/%.3f,to:%.3f/%.3f/%.3f" % [projection, position.x, position.y,
			position.z, target.x, target.y, target.z]


func _variant_caption(colors: PackedStringArray) -> String:
	if colors.size() == 1:
		return "variant 0 %s" % colors[0]
	return "variants 0 to %d from the left: %s" % [colors.size() - 1, " ".join(colors)]


## The colour of the accent material of a racer as #RRGGBB.
func _color_text(racer: RacerVisual) -> String:
	var material: StandardMaterial3D = racer.get_variant_material()
	if material == null:
		return "none"
	return "#" + material.albedo_color.to_html(false).to_upper()


## The counts of the model that a racer draws, read from the imported resources.
func _describe_model(racer: RacerVisual) -> String:
	var mesh: ArrayMesh = racer.get_mesh_instance().mesh as ArrayMesh
	var indices: int = 0
	var materials: PackedStringArray = PackedStringArray()
	for surface: int in mesh.get_surface_count():
		indices += mesh.surface_get_array_index_len(surface)
		var material: Material = mesh.surface_get_material(surface)
		materials.append(material.resource_name if material != null else "none")
	var clips: PackedStringArray = PackedStringArray()
	for clip: StringName in racer.get_animation_player().get_animation_list():
		clips.append(String(clip))
	return ("RACER_CAPTURE_MODEL scene=%s surfaces=%d triangles=%d materials=%d(%s) bones=%d"
			+ " skin_binds=%d clips=%d(%s)") % [racer.model_scene_path, mesh.get_surface_count(),
			floori(indices / 3.0), materials.size(), ",".join(materials),
			racer.get_skeleton().get_bone_count(), racer.get_mesh_instance().skin.get_bind_count(),
			clips.size(), ",".join(clips)]


func _add_studio_set() -> void:
	var ground_mesh: PlaneMesh = PlaneMesh.new()
	ground_mesh.size = Vector2(GROUND_SIZE_M, GROUND_SIZE_M)
	var ground_material: StandardMaterial3D = StandardMaterial3D.new()
	ground_material.albedo_color = GROUND_COLOR
	ground_mesh.material = ground_material
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.name = "Ground"
	ground.mesh = ground_mesh
	_studio.add_child(ground)
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.name = "KeyLight"
	key.rotation_degrees = KEY_LIGHT_DEGREES
	key.shadow_enabled = true
	key.directional_shadow_max_distance = SHADOW_DISTANCE_M
	_studio.add_child(key)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.name = "FillLight"
	fill.rotation_degrees = FILL_LIGHT_DEGREES
	fill.light_energy = FILL_LIGHT_ENERGY
	_studio.add_child(fill)
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = AMBIENT_COLOR
	environment.ambient_light_energy = AMBIENT_ENERGY
	var world: WorldEnvironment = WorldEnvironment.new()
	world.name = "Environment"
	world.environment = environment
	_studio.add_child(world)


## Saves what the viewport shows once the pose or the state that was set has been drawn.
## Returns an empty text on success, else the reason.
func _save_capture(path: String) -> String:
	if not DisplayServer.window_can_draw():
		return "the window cannot draw (a locked desktop or a minimised window?)"
	for frame: int in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		return "the viewport returned no image"
	var folder: String = path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		var folder_error: Error = DirAccess.make_dir_recursive_absolute(folder)
		if folder_error != OK:
			return "cannot create %s (%s)" % [folder, error_string(folder_error)]
	var save_error: Error = image.save_png(path)
	if save_error != OK:
		return "cannot write %s (%s)" % [path, error_string(save_error)]
	return ""


## The label of every picture: two lines at the top left, above the figure.
func _add_label() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "CaptureLabel"
	layer.layer = 100
	add_child(layer)
	_label = Label.new()
	_label.name = "Label"
	_label.offset_left = 24.0
	_label.offset_top = 16.0
	_label.add_theme_font_size_override(&"font_size", 28)
	_label.add_theme_color_override(&"font_color", Color(1.0, 0.86, 0.2))
	_label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.05, 0.05))
	_label.add_theme_constant_override(&"outline_size", 8)
	layer.add_child(_label)


func _finish(exit_code: int, report_line: String) -> void:
	_finished = true
	_say(report_line)
	var code: int = exit_code
	var line: String = report_line
	var log_problem: String = _write_log()
	if log_problem != "":
		code = 1
		line = "RACER_CAPTURE_FAILED %s" % log_problem
		_say(line)
	run_finished.emit(code, line)
	if not embedded:
		get_tree().quit(code)


## Writes the lines of the run into the file of `--log`. Returns an empty text on success or
## without such a file, else the reason.
func _write_log() -> String:
	if _log_path == "":
		return ""
	var folder: String = _log_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		var folder_error: Error = DirAccess.make_dir_recursive_absolute(folder)
		if folder_error != OK:
			return "cannot create %s (%s)" % [folder, error_string(folder_error)]
	var file: FileAccess = FileAccess.open(_log_path, FileAccess.WRITE)
	if file == null:
		return "cannot write %s (%s)" % [_log_path, error_string(FileAccess.get_open_error())]
	file.store_string("\n".join(_log_lines) + "\n")
	file.close()
	return ""


## Prints a line and keeps it for the file of `--log`.
func _say(text: String) -> void:
	if text == "":
		return
	_log_lines.append(text)
	if not embedded:
		print(text)
