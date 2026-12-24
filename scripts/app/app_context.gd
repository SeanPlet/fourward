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
## The course of the race: in Phase 01 the hand-authored greybox course.
var course: RaceCourse = null
## Local input preferences, and which input context is active (TD-037).
var input_settings: InputSettings = null
var input_contexts: InputContextState = null
## Swaps the screen under the shell.
var transitions: SceneTransitionManager = null
## The debug module, or null in a build that does not load it (TD-014). It is a plain node on
## purpose: no script outside scripts/debug names a class of the module (R9), so it is used
## through `call` and `has_method` only.
var debug_tools: Node = null
