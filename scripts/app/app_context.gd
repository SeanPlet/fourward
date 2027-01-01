class_name AppContext
extends RefCounted
## The typed context of the application shell (docs/TECHNICAL_PLAN.md TD-008; layer rule R10):
## what a screen needs from the shell reaches it through this object and never through an
## autoload. `GameManager` builds one and hands it to every screen before the screen enters
## the tree.

## The arguments that the shell was started with.
var user_args: UserArgs = null
## The tick settings and the tunables of the movement, as the data files hold them.
var simulation_config: SimulationConfig = null
var movement_config: MovementConfig = null
## The course of the race: the hand-authored greybox course, or with `--course=phase03` the
## Phase 03 course assembled from its segments (task 03-route-visuals-camera).
var course: RaceCourse = null
## The name of `--course` that chose it (`GameManager.COURSE_NAMES`); the scripted runs take the
## recorded scripts of that course (`ScriptedRaceRuns.script_paths`).
var course_name: String = ""
## The previews of the forks of the course (`CourseAssembly.previews`), which a `RaceCourse`
## does not hold: the race screen draws their arrows. Empty for the greybox course.
var branch_previews: Array[BranchPreview] = []
## The tunables of the follow camera, as the data file holds them (TD-038).
var camera_config: FollowCameraConfig = null
## The FLOW tunables of every race of the shell, as resources/flow/flow_config.tres holds them
## (KI-064; task 02-flow-hud-feedback): the race set-ups and the HUD take this one copy.
var flow_config: FlowConfig = null
## Local preference (MASTER 6 and 14): the camera makes no motion that the view does not
## need. It never reaches the simulation (layer rule R7). A field of the context until the
## SettingsManager of Phase 09 owns the preferences.
var reduced_motion: bool = false
## Local preference (MASTER 14; 01: "Reduced flashes, effects, speed lines, camera shake"): no
## camera shake, flashes, speed lines or other effects that carry no information. Presentation
## only (R7), like `reduced_motion`.
var reduced_effects: bool = false
## Local input preferences, and which input context is active (TD-037).
var input_settings: InputSettings = null
var input_contexts: InputContextState = null
## Swaps the screen under the shell.
var transitions: SceneTransitionManager = null
## The debug module, or null in a build that does not load it (TD-014). It is a plain node on
## purpose: no script outside scripts/debug names a class of the module (R9), so it is used
## through `call` and `has_method` only.
var debug_tools: Node = null
