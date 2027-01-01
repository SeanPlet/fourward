# Architecture

_Written by task `00-technical-plan` on 2026-12-22 at repository HEAD `f5c0906` (`dev/fourward-autonomy`), when
the repository held no game code. Updated by task `01-sim-core-movement` on 2026-12-23 at HEAD `b71c817`
(KI-032), by task `01-collision-recovery`, by task `01-race-simulation` on 2026-12-24 at HEAD `d44dec7`, by
task `01-playable-race-loop` on 2026-12-24 at HEAD `87a509f`, by task `01-follow-camera` on 2026-12-24 at
HEAD `a162213`, by task `01-placeholder-racer-rig` on 2026-12-24 at HEAD `9ca7e9c`, and by task
`02-flow-meter-boost` on 2026-12-25 at HEAD `afd5ddb` (the FLOW economy: section 4.22). Task
`02-flow-audio-cues` updated sections 1.1, 1.2, 1.3, 2.2, 3.3 and 5 on 2026-12-26 at HEAD `a23db22` (the first audio
feedback: section 5, row "Audio"; TD-056).
**Status: the three engineering modules of Phase 00 exist (test harness, boot scene, benchmark harness), and
so does the simulation code of Phase 01: the core types in `scripts/core`, the movement of one racer with
collision and recovery in `scripts/movement`, and the race in `scripts/race` (course, progress, events and
the authoritative `RaceSimulation`). Since task `01-playable-race-loop` the race is playable and drawn in
greybox: the input sampler and the input contexts, the simulation driver, the application shell, the race
screen with course visuals built from the course data, a stand-in racer, the debug collision display and the
first capture fixture. Since task `01-follow-camera` the camera of that screen is the follow camera of MASTER
section 6 (section 4.19; TD-038); it replaced the simple chase camera of the task before it. Since task
`01-placeholder-racer-rig` the racer of that screen is a temporary rigged figure made by a Blender script and
imported by the editor, posed by the clip that its simulation state chooses (section 4.20; TD-039); it
replaced the box of the stand-in racer, and the athletes of Phase 07 replace it. The texts of that screen
are temporary stand-ins that a later task of Phase 01 replaces. Since task `02-flow-meter-boost` the FLOW
economy of 01 (meter, combo, reward groups, ledger, boost and Overdrive) runs inside the race, in `scripts/flow`
(section 4.22); no skill source feeds it yet. Every other module is planned.** Section 5
gives the state of each module with the task id and the evidence path. Nothing in this document is
implemented unless section 5 says so._

Related documents: `docs/TECHNICAL_PLAN.md` (assumptions `A-nnn`, decisions `TD-nnn`, test strategy, risks),
`docs/DEVELOPMENT_ROADMAP.md` (phases, living documents, external prerequisites), `docs/REPOSITORY_AUDIT.md`
(facts), `docs/plans/PHASE_00.md` (called "the plan" below).

Short names: **MASTER** is `MASTER_PROMPT.md`; 01 to 13 are the other documents of
`Fourward_Development_Pack_V5_3/`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **D-nnn** is an entry of
`development/autonomy/DECISIONS.md`; **API** is `development/autonomy/evidence/00-technical-plan/api_checks.md`,
which lists every engine name used here with the place where it was found.

## 0. How to read this document

- It applies the decisions of `docs/TECHNICAL_PLAN.md`. If the two disagree, the decision register is right and
  this document is corrected.
- The names of MASTER section 15 are "suggested boundaries". They are kept, so that specification and code can be
  matched. A boundary may be built as several small scripts; the name then is the name of the module.
- The words used for the state of a module are: **not implemented** (no code exists), **built, gate pending**
  (code and tests of a phase exist, with task id and evidence path, and the gate of that phase has not passed),
  **partly implemented** (some of its phases have passed their gate) and **implemented** (all of its phases
  have passed, with the evidence path). Only the task that builds a module changes its state, in section 5.
  The second word was added by task `01-sim-core-movement`: the other three are defined by passed gates and
  could not describe code that exists inside a running phase.
- A new folder, a new module or a changed dependency rule is written into this document by the task that
  introduces it. A changed decision is a new `TD` entry in the technical plan first.

**The design in one paragraph.** The rules of the game run in a simulation layer of plain typed objects that is
advanced one fixed tick at a time by an explicit call, from tick-indexed inputs and seeded random streams
(TD-001 to TD-005). A session layer moves inputs, snapshots and confirmed events between a host and its clients
through one transport interface (TD-006). A presentation layer of scenes and nodes reads state and events, draws
them interpolated between ticks and sends inputs; it never writes simulation state. Tools (tests, benchmark,
debug, capture) sit beside these three layers and nothing depends on them.

## 1. Directory layout

The layout starts from MASTER section 15, adds the paths fixed in plan section 7.1 and the folders that the
decisions of the technical plan need (TD-014, TD-018, TD-019). "Proposed" marks a folder that this document adds.

### 1.1 Top level

| Path | Source | Content | State on 2026-12-24 (tasks `01-playable-race-loop`, `01-follow-camera` and `01-placeholder-racer-rig`) |
|---|---|---|---|
| `project.godot`, `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid`, `.editorconfig` | Original project, commit `d8ccdcf` | Preserved by plan section 7.2: five files stay byte-identical; `project.godot` only gains lines | Exist. `project.godot` has gained the decided additions (TD-010, TD-012, TD-021, and the section `[input]` with the ten actions of TD-035); the suite `tests/project` asserts both facts |
| `scripts/` | MASTER 15 | All GDScript of the game, one folder per module (section 1.2) | Exists: `app`, `benchmark`, `boot`, `camera`, `capture`, `core`, `debug`, `environment`, `input`, `movement`, `race`, `racers`; since task `02-flow-meter-boost` (2026-12-25) also `flow`; since task `02-flow-audio-cues` (2026-12-26) also `audio` |
| `scenes/` | MASTER 15 | Scene files (section 1.3) | Exists: `app`, `benchmark`, `boot`, `capture`, `characters`, `debug`, `race` |
| `resources/` | MASTER 15 | Typed data as text resources (section 1.3) | Exists: `benchmark`, `camera`, `maps`, `movement`, `obstacles`; since task `02-flow-meter-boost` also `flow`; since task `02-flow-audio-cues` also `audio` |
| `assets/` | MASTER 15 | Authored files that the game loads: models, textures, audio (section 1.3) | Exists: `characters`, with `placeholder_racer.glb` and its `.import` file (TD-039). No `audio` folder: the feedback cues of task `02-flow-audio-cues` are synthesised at run time from `resources/audio` data and have no file (TD-056) |
| `asset_sources/` | Proposed (TD-019) | Generator scripts and other sources of authored assets, `asset_sources/<category>/<asset>/`. An empty `.gdignore` keeps the engine from importing the folder | Exists, with its empty `.gdignore`: `characters/placeholder_racer`, the generator of the placeholder racer and its report (TD-039) |
| `addons/` | MASTER 15 | Third-party add-ons. None is installed and none is planned. A Steam binding supplied by the owner would be placed here (KI-005) | Does not exist |
| `tests/` | MASTER 15; plan 7.1 | `tests/run_all.gd`, `tests/harness/`, suites `tests/<area>/test_*.gd` | Exists: the harness and the areas `app`, `architecture`, `benchmark`, `boot`, `camera`, `capture`, `core`, `data`, `debug`, `environment`, `hygiene`, `input`, `movement`, `project`, `race`, `racers`; since task `02-flow-meter-boost` also `flow`; since task `02-flow-audio-cues` also `audio` |
| `docs/` | MASTER 15 | The living documents (`docs/DEVELOPMENT_ROADMAP.md` section 3). It has a `.gdignore`: nothing in it can be a game resource | Exists |
| `development/` | 11 section D | Task ledger, decisions, handovers and evidence. It has a `.gdignore` | Exists |
| `tools/` | Phase 00-A | The command wrappers and the supervisor. Protected | Exists |
| `builds/` | Plan 7.1; D-022 | Output of `tools/dev/export`; git-ignored | Exists on the reference PC with a `.gdignore` (TD-027); not in version control |
| `export_presets.cfg` | Plan 7.1 | Export preset, created by task `00-performance-baseline` | Exists: one preset, `Windows Desktop` (TD-027) |
| `Fourward_Development_Pack_V5_3/` | Owner | Specification and approved references. Immutable; it has a `.gdignore` | Exists |

### 1.2 `scripts/`, by layer

The layers S, N, P and T are defined in section 2.1. "First phase" is the phase that creates the folder.

| Folder | Source | Layer | Holds | First phase |
|---|---|---|---|---|
| `scripts/core` | MASTER 15 | S | Tick and identifier types, `SimulationConfig`, conversion of seconds to ticks, seeded random streams, the integer hash, `InputFrame`, `RaceEvent`, canonical byte encoding of state | 01 |
| `scripts/movement` | MASTER 15 | S | `MovementConfig`; the kinematic integrator; motion states (ground, air, slide, grind, recovery); lane change; swept collision against proxies; speed sources and the speed cap | 01 |
| `scripts/flow` | MASTER 15 | S | `FlowConfig`, `SkillOpportunity`, `SkillEvent`, `FlowComponent`, `PowerstepState`, `BoostState`, `SkillActionValidator`, `GrindState` (the names of 01 "Implementation contracts"), slipstream | 02 |
| `scripts/race` | MASTER 15 | S | `RaceSimulation`, `RaceState`, `RacerState`, RaceManager, RaceProgressTracker, checkpoints and finish, hazard schedules, pickups, derivation of sports events, RaceEventBus, MatchManager | 01 |
| `scripts/upgrades` | MASTER 15 | S | Card and effect resource classes, UpgradeManager, ModifierSystem, OfferGenerator, AbilityController | 06 |
| `scripts/track_generation` | MASTER 15 | S | Since task `03-segment-templates` (TD-060; section 4.29): `TrackSegmentDefinition` with its tracks, ports and branch previews, the segment registry, the course layout, and the assembler that turns an ordered list of segment ids into a `RaceCourse`. From 04: the manifest, the generator, the validator, the seed-sweep tool | 03 |
| `scripts/ai` | MASTER 15 | S | AIController, planning, difficulty data, draft evaluation | 04 |
| `scripts/networking` | MASTER 15 | N | `NetTransport` and its implementations, message encoding, host session, client session (prediction, replay, interpolation buffers), SessionManager, LobbyManager, the SteamService boundary | 05 |
| `scripts/ui` | MASTER 15 | P | Theme code, custom `Control` components, view models, the HUD, the screens of 08 section 4 | 01 |
| `scripts/audio` | MASTER 15 | P | AudioManager, buses, pooled sound playback, music cues. Since task `02-flow-audio-cues`: `AudioManager`, `AudioCueRouter`, `AudioVoicePool`, `AudioCueBank`, `AudioCueSynth`, `AudioCue` and `AudioCueSet` (TD-056); scanned by R6 (section 3.3). Since task `03-traversal-audio-cues`: the traversal cues and the bounded grind loop in the same classes (TD-065) | 02 |
| `scripts/app` | Proposed | P | The application shell: GameManager, SceneTransitionManager, SettingsManager, the typed context, the simulation driver. Since task `01-playable-race-loop` also: the script of the race screen (`race_screen.gd`; section 1.4), the scripted runs of that screen (`ScriptedRaceRuns`, with `EngineErrorLog`), and `user_args.gd`, the parser of the user arguments (`UserArgs`; TD-036) | 01 |
| `scripts/input` | Proposed | P | Device input to `InputFrame`; input contexts (race, menu); rebinding | 01 |
| `scripts/racers` | Proposed | P | The visual racer: world transform from track-local state, animation selection, trails | 01 |
| `scripts/camera` | Proposed | P | Follow camera of MASTER 6, boost field of view, collision avoidance, reduced motion, presentation cameras | 01 |
| `scripts/environment` | Proposed | P | Segment visuals built from the course, scenery tiers, instancing, visibility ranges, residency window and warm-up, quality profiles (TD-011) | 01 |
| `scripts/broadcast` | Proposed | P | BroadcastDirector, CommentaryScheduler, `CommentaryRule` data classes, captions | 09 |
| `scripts/boot` | Plan 7.1 | T | `boot.gd`, the script of the boot scene, which since Phase 01 hands over to a registered target (TD-036). The parser of the user arguments moved to `scripts/app` (KI-040) | 00 |
| `scripts/benchmark` | Plan 7.1 | T | Benchmark corridor, metrics recorder, runner, comparison and index tools | 00 |
| `scripts/debug` | Proposed (TD-014) | T | Developer-only tools | 01 |
| `scripts/capture` | Proposed (TD-014) | T | Capture fixtures | 01 |

### 1.3 `scenes/`, `resources/`, `assets/` and `tests/`

| Folder | Source | Holds | First phase |
|---|---|---|---|
| `scenes/boot` | Plan 7.1 | `boot.tscn`: the main scene of Phase 00, an engineering placeholder | 00 |
| `scenes/benchmark` | Plan 7.1 | `benchmark.tscn`: the benchmark entry scene | 00 |
| `scenes/app` | Proposed | The application shell scene: `game_manager.tscn` | 01 |
| `scenes/race` | MASTER 15 | The race scene: racers, camera, HUD attachment. Since task `01-playable-race-loop`: `race_screen.tscn`, whose script is `scripts/app/race_screen.gd` (section 1.4) | 01 |
| `scenes/characters` | MASTER 15 | Racer visuals: the placeholder, later the four athletes. Since task `01-placeholder-racer-rig`: `placeholder_racer.tscn`, whose child `Model` is the imported `assets/characters/placeholder_racer.glb` (TD-039) | 01 |
| `scenes/track_segments` | MASTER 15 | One scene per segment template, built from tier A, B and C parts | 01 |
| `scenes/obstacles` | MASTER 15 | Visuals of hazards. Their collision proxies are data (TD-004) | 01 |
| `scenes/pickups` | MASTER 15 | Visuals of pickups. The pickup rules are part of the simulation (section 5, Race) | 04 |
| `scenes/maps` | MASTER 15 | Shared sets of Metro Madness: sky, skyline layers, lighting, presentation sets | 01 |
| `scenes/menus`, `scenes/lobby`, `scenes/results` | MASTER 15 | The screens of 08 section 4 | 05 |
| `scenes/ui` | Proposed | Shared interface components and the HUD | 01 |
| `scenes/broadcast` | Proposed | Captions, commentator identities, broadcast graphics | 09 |
| `scenes/debug`, `scenes/capture` | Proposed (TD-014) | Developer tools (`debug_tools.tscn`, loaded by path in a debug build alone); capture scenes (`race_capture.tscn`, `camera_capture.tscn` since task `01-follow-camera`, and `racer_capture.tscn` since task `01-placeholder-racer-rig`) | 01 |
| `resources/movement` | MASTER 15 | The tunables of 01: `SimulationConfig`, `MovementConfig` data. `FlowConfig` data is in `resources/flow` (row below) | 01 |
| `resources/flow` | Proposed (task `02-flow-meter-boost`: "FlowConfig, a typed Resource with its data file under resources/flow/") | The tunables of the FLOW economy: `FlowConfig` data, `flow_config.tres` (TD-044) | 02 |
| `resources/audio` | Proposed (task `02-flow-audio-cues`: "Cue parameters (length, pitch, gain) are data under resources/audio/") | The feedback cues: `AudioCueSet` with its `AudioCue` entries, `feedback_cues.tres` (TD-056) | 02 |
| `resources/camera` | Proposed (task `01-follow-camera`; `docs/plans/PHASE_01.md` section 4.3: "Its parameters are a typed Resource") | The tunables of the follow camera: `FollowCameraConfig` data, `follow_camera_config.tres` (TD-038) | 01 |
| `resources/match_settings` | MASTER 15 | Championship and match tunables: points, targets, timers, offer weights, network rates | 05 |
| `resources/characters` | MASTER 15 | Athlete definitions: name, colour, emblem, visual. No gameplay value: all baselines are identical | 07 |
| `resources/upgrades` | MASTER 15 | Card and effect resources (02 "Card data contract") | 06 |
| `resources/obstacles` | MASTER 15 | Hazard definitions: proxy boxes, tags, motion schedules | 01 |
| `resources/maps` | MASTER 15 | 01: `RaceCourse` data, the hand-authored greybox course `greybox_course.tres`, and beside it its recorded input scripts (`greybox_scripts/`, `RaceInputScript` data). Since task `03-segment-templates`: the eight `TrackSegmentDefinition` files and their registry under `segments/`, the standing major blocker under `shapes/`, and `phase03_course.tres`, the layout of the fixed Phase 03 course (`docs/TRACK_SEGMENT_GUIDE.md`). From 04: the fallback course, district data | 01 |
| `resources/benchmark` | Plan 7.1 | Benchmark presets, the provisional quality profiles, the budget file | 00 |
| `resources/ui`, `resources/broadcast` | Proposed | The `Theme` resource; commentary rules and caption keys | 01; 09 |
| `assets/characters`, `environments`, `animations`, `audio`, `effects`, `ui` | MASTER 15 | Files produced from `asset_sources/` by the pipeline of TD-019 | 01 for the characters folder (the temporary rig of TD-019); each other folder in the phase that makes its first file |
| `tests/harness`, `tests/run_all.gd` | Plan 7.1 | The in-repo test harness and its entry point (TD-013) | 00 |
| `tests/project` | TD-010, TD-012 | Preservation tests: the ten original settings, the decided additions, file hashes | 00 |
| `tests/benchmark` | Plan 7.1 | Tests of the benchmark statistics and determinism | 00 |
| `tests/<area>` | Plan 7.1 | One folder per code folder under test (`core`, `movement`, `flow`, `race`, ...), plus `architecture`, `hygiene` and `data` for the suites of the technical plan, section 4 | Each folder with the first suite of its area: 01 for the first code folders |

### 1.4 Rules of the layout

- Conventions of TD-018: tabs, lines of at most 100 columns, `snake_case` file and folder names, `class_name` in
  `PascalCase` for classes shared between scripts, one class per file.
- A scene and its script share area and name: `scenes/<area>/<name>.tscn` with `scripts/<area>/<name>.gd`, as
  plan section 7.1 does for `scenes/boot/boot.tscn` and `scripts/boot/boot.gd`.
  **Refinement by task `01-playable-race-loop` (`docs/plans/PHASE_01.md` section 3 item 1 and section 4.4):**
  a script that extends `Node` never lives in a simulation folder. Where the area of a scene is the name of
  a simulation folder, the script keeps the name of the scene and lives in the presentation folder of the
  module that owns the scene. The one case so far: `scenes/race/race_screen.tscn` has the script
  `scripts/app/race_screen.gd`, because `scripts/race` is a simulation folder (layer S; rule R2 allows it
  no node). `tests/architecture` fails on a node script in a simulation folder (the allow-list of R2).
- A folder is created by the first task that puts a file into it. No empty folder and no placeholder file is
  created ahead of need.
- A `Resource` class is defined in the script folder of the module that owns it. Its data files are text
  resources under `resources/`.
- The quality profiles start in `resources/benchmark` (plan section 7.1). The phase that builds the settings
  screen decides whether they move; a move is recorded here.
- Nothing under `docs/`, `development/` or `asset_sources/` is loaded by the game.

## 2. Module boundaries

### 2.1 The four layers

| Layer | Folders | What it is | What it may use from the engine |
|---|---|---|---|
| **S: simulation and rules** | `scripts/core`, `movement`, `flow`, `race`, `upgrades`, `track_generation`, `ai` | Every rule that decides a gameplay result: movement, collision, FLOW, progress, scoring, offers, AI decisions, match phases. Deterministic and advanced only by an explicit call (TD-001, TD-002) | Value types and containers, `RefCounted`, `Resource`, seeded `RandomNumberGenerator` objects |
| **N: session and networking** | `scripts/networking` | Moves inputs, requests, snapshots and confirmed events between the host and the other participants; owns roster and session state; predicts and reconciles on a client (TD-006) | What S may use; the engine's networking classes inside a transport implementation only |
| **P: presentation** | `scripts/app`, `input`, `racers`, `camera`, `environment`, `ui`, `audio`, `broadcast`; the scenes of the game | Everything a player sees, hears or touches: nodes, scenes, camera, animation, effects, interface, audio, commentary, device input, settings | Everything |
| **T: tools** | `scripts/boot`, `benchmark`, `debug`, `capture`; `tests/` | Engineering entry points and instruments | Everything |

### 2.2 The systems of MASTER section 15

The state of each system is in section 5. On 2026-12-24 these rows have code, all **built, gate pending**: the
movement half of "PlayerController / MovementComponent" and the speed half of "Momentum / FlowComponent"
(movement, collision and recovery of one racer), RaceProgressTracker, RaceEventBus, and of RaceManager the
part that sets a race up, steps it and derives its first events (`RaceSetup` and `RaceSimulation`, section
4.6; no class has the name RaceManager). Since task `01-playable-race-loop` three more have code, also
**built, gate pending**: GameManager and SceneTransitionManager as far as one race needs them (the shell
builds the typed context, shows the race screen and loads the debug module; no background loading, warm-up,
loading screen or back navigation yet; TD-036), and the controller half of "PlayerController /
MovementComponent" (`RaceInputSampler` with the two input contexts; TD-037). The inputs of the local racer
are gathered for each tick by the simulation driver through its input provider (section 2.4): this is the
part of RaceManager's row that was open for solo play; AI racers and remote racers come with Phases 04 and
05. Every other row is **not implemented**. "Phase" repeats section 5, which
decides the phases: it lists the phases in which the system is built or grows. A row that names two systems
with different phases gives each its own list.

| System (MASTER 15) | Layer and folder | It owns | It must not | Phase |
|---|---|---|---|---|
| GameManager | P, `scripts/app` | The application shell: creates the long-lived services, builds the typed context, starts and ends sessions, shows the screen that belongs to the match phase published by the session | Hold match, race or simulation state; decide a gameplay result | 01, 05, 09 |
| SceneTransitionManager | P, `scripts/app` | Swapping the screen under the shell; background loading with `ResourceLoader.load_threaded_request`; warm-up; the loading screen; back navigation | Call `SceneTree.change_scene_to_file`, which would discard the shell (TD-008) | 01, 09 |
| SettingsManager | P, `scripts/app` | The local preferences of MASTER 14 (graphics, audio, gameplay, accessibility, bindings), saved with `ConfigFile`; applies the quality profile | Reach the simulation: no setting changes collision, timing windows, rewards or scoring (09) | 09, 10 |
| SessionManager | N, `scripts/networking` | A host session or a client session on one `NetTransport`: handshake (build version, protocol version, tunables hash), participants, join and leave, disconnect detection. Solo play is a host session without a remote peer | Know which transport carries it; use a node | 05 |
| NetworkManager | N, `scripts/networking` | The transports and their three channels; versioned binary messages with bounds checks; the input stream with redundancy; snapshots; rate limits; clock alignment; prediction and bounded replay on a client; interpolation buffers for remote racers; network statistics | Use the engine's remote calls or replication nodes for gameplay state (TD-006) | 05 |
| SteamService | N, `scripts/networking` | The boundary for a platform lobby, identity and invitations. **Blocked: no binding is installed, so no interface of a binding is described here.** Phase 05 builds only the project's own boundary and an implementation that reports "not available" | Be needed by offline or LAN play | 05 (boundary only) |
| LobbyManager | N, `scripts/networking` | The host-owned roster of 04: at most four human slots, optional AI fill to four, atomic reservation of athletes, ready flags, host settings (target points, AI difficulty, upgrades toggle, privacy), validation before the start | Start a race itself: it hands a validated participant list to MatchManager | 05, 07, 09 |
| MatchManager | S, `scripts/race` | The host-owned state machine of 04 with match id, race id, phase epoch, start and deadline ticks and the valid request types of each phase; championship points and target; tie and DNF rules; draft sequencing; rematch reset | Read a clock or react to an interface callback: a phase changes on a tick or on a validated request only | 05, 06 |
| RaceManager | S, `scripts/race` | One race: builds the `RaceSimulation` from the course, the tunables and the participants; gathers the inputs of human and AI racers for each tick; steps; derives the confirmed sports events (overtake, lead change, combo milestone, crash, comeback, finish) by the rules of 07; start tick, finish grace and hard limit | Load a visual; depend on what any camera shows | 01, 04, 05 |
| RaceProgressTracker | S, `scripts/race` | Stage index and mapped progress (TD-005), checkpoint order, the live rank estimate, the crossing of the finish gate with its fraction inside the tick, the last valid recovery anchor | Use world distance or world Z (MASTER 8) | 01, 03, 04 |
| TrackGenerator / Registry | S, `scripts/track_generation`; data in `resources/maps` | The registry of `TrackSegmentDefinition` data and the assembler that joins an ordered list of segment ids into a course with stable ids (built by task `03-segment-templates`; section 4.29); from 04 the seeded generator that emits a versioned, hashed manifest; validation by simulation at base speed and at the speed cap; rejection sampling with bounded retries; the known safe fallback course | Instantiate a segment scene: a definition names its scene by path, and only the presentation loads it | 03, 04 |
| PlayerController / MovementComponent | Controller: P, `scripts/input`. Movement: S, `scripts/movement` | Controller: turns device input into one `InputFrame` per tick (dead zone, repeat, input context). Movement: the kinematic integrator and the swept collision of TD-004, with `MovementConfig` | Controller: move anything. Movement: read a device, an animation or a Jolt query | PlayerController: 01, 10; MovementComponent: 01, 03 |
| Momentum / FlowComponent | S, `scripts/movement` (speed) and `scripts/flow` (FLOW) | Momentum: eased acceleration, speed sources, the strongest-multiplier rule and the speed cap of 01. FLOW: the single meter from 0 to 100, combo tiers, reward groups and caps, boost and Overdrive | Multiply speed bonuses without bound; keep a second boost currency (01) | Momentum: 01; FlowComponent: 02 |
| SkillActionValidator | S, `scripts/flow` | The outcome of every `SkillOpportunity`, from ticks and swept geometry: last safe initiation, payment only after clearance or landing, one reward per stable id, a logged reason for each grant and each rejection | Trust a client that reports a perfect action (01) | 02, 03 |
| AbilityController | S, `scripts/upgrades` | The single manual slot: activation request, cooldown, duration, charges; host-validated outcomes of attacks and traps | Let a client create a hazard (02) | 06 |
| UpgradeManager / ModifierSystem / OfferGenerator | S, `scripts/upgrades`; data in `resources/upgrades` | The cards each racer owns; derived stats recomputed from the baseline plus the validated card set; composable effect resources with priority and caps; seeded offers with rarity weights and re-normalisation; validated, idempotent draft confirmation | Change stats by repeated mutation; branch on card names; remove a safeguard of 01 | 06 |
| AIController | S, `scripts/ai` | The `InputFrame` of an AI racer for each tick, planned on the simulation and the route graph with a reaction delay; difficulty changes decision quality and reaction delay only; evaluation of draft offers; takeover of a disconnected racer | Teleport, exceed the speed cap or be invulnerable (MASTER 12; 04) | 04, 07 |
| RaceEventBus | S, `scripts/race` | Hands each confirmed `RaceEvent` to its subscribers exactly once and in id order; drops a repeated id | Carry a predicted or unconfirmed fact to the commentary | 01, 05 |
| BroadcastDirector | P, `scripts/broadcast` | Consumes confirmed events locally and chooses the presentation reaction: callouts, broadcast graphics, intro and result sequences; offers candidates to the scheduler | Change gameplay; announce from a predicted rank (07) | 09 |
| CommentaryScheduler | P, `scripts/broadcast` | `CommentaryRule` data (conditions, priority, speaker, variants, caption key, maximum age, cooldown); one line at a time; a bounded priority queue; expiry of stale events; captions first, with the missing-audio fallback; reset at phase changes | Let voice availability or selection change gameplay (07) | 09 |
| AudioManager | P, `scripts/audio`; data in `resources/audio` | The audio buses of MASTER 14; pooled, capped playback of event-driven sounds; music cues; ducking that never suppresses hazard sounds. Phase 02 (task `02-flow-audio-cues`, TD-056): the feedback cues of confirmed events of the local racer and of its readiness in the state copies, synthesised at run time, on a pool of `voice_cap` players with the priorities skill < alert < hazard, on the default bus `Master`; the buses of MASTER 14, music and ducking are Phases 09 and 10. Phase 03 (task `03-traversal-audio-cues`, TD-065): the cues of a grind start, a rail transfer, a perfect route transition and a quiet draft start, and one bounded grind loop that the ends of a grind and the state copies stop | Set the timing of any gameplay input (MASTER 13); write simulation state (R6) | 02, 09, 10 |

### 2.3 Modules that the decisions of the technical plan add

The state of each module is in section 5. On 2026-12-23: Test harness and Boot are **implemented**, Benchmark
harness is **partly implemented**, Core types are **built, gate pending**; every other row is **not
implemented**. On 2026-12-24, after task `01-playable-race-loop`: Simulation driver, Racer visual, Camera,
Environment, Debug tools and Capture fixtures are **built, gate pending** for what that task built of them
(section 5 says what is temporary), and Boot hands over (TD-036); Interface is still **not implemented**.
Later on 2026-12-24, after task `01-follow-camera`: Camera is **built, gate pending** for the follow camera of
Phase 01 itself (section 4.19; TD-038) and no longer for a temporary chase camera. After task
`01-placeholder-racer-rig`: Racer visual is **built, gate pending** for the temporary rigged racer that Phase
01 asks for (section 4.20; TD-039) and no longer for a box.
"Phase" repeats section 5, as in section 2.2.

| Module | Layer and folder | Purpose | Decision | Phase |
|---|---|---|---|---|
| Core types | S, `scripts/core` | Ticks, identifiers, `InputFrame`, `RaceEvent`, `SimulationConfig`, random streams, hash | TD-002, TD-003 | 01 |
| Simulation driver | P, `scripts/app` | Owns the accumulator, converts frame time into whole ticks, calls the step, keeps the states of the last two ticks, gives the interpolation fraction | TD-002 | 01 |
| Racer visual | P, `scripts/racers` | Draws a racer at the interpolated position; animation follows simulation state, never the reverse (01) | TD-001, TD-039 | 01, 07 |
| Camera | P, `scripts/camera` | The follow camera of MASTER 6; collision avoidance through Jolt queries | TD-004, TD-038 | 01, 03, 09 |
| Environment | P, `scripts/environment` | Scenery tiers, instancing, visibility ranges, residency window, warm-up, quality profiles | TD-011 | 01, 08 |
| Interface | P, `scripts/ui` | One `Theme`, custom `Control` components, view models bound to confirmed state | TD-009, TD-010 | 01, 02, 05, 06, 09, 10 |
| Debug tools | T, `scripts/debug` | The developer-only tools listed in MASTER 15; loaded only in debug builds | TD-014 | 01 onward |
| Capture fixtures | T, `scripts/capture` | Named, seeded states of real scenes for labelled captures | TD-014 | 01 onward |
| Benchmark harness | T, `scripts/benchmark` | The instrument of plan section 7.4 | TD-011, TD-020 | 00, then every phase |
| Boot | T, `scripts/boot` | The main scene of Phase 00 (plan section 7.1). Since Phase 01 it stays the main scene and hands over: without arguments to the application shell, with `--run=<target>` to a registered target (`race`, `benchmark`, and since task `01-input-latency-tick-rate` `latency`, the latency instrument); the target becomes its child, and no scene is changed through the scene tree (decided by `docs/plans/PHASE_01.md` section 4.4, recorded as TD-036) | TD-008, TD-021, TD-036 | 00, 01 |
| Test harness | T, `tests/harness` | Suite discovery, timeouts, a non-zero exit on failure | TD-013 | 00 |

### 2.4 How one tick and one frame pass through the modules (built for solo play; the rest planned)

**Built by task `01-playable-race-loop` for solo play (TD-037):** steps 1, 2, 4, 7 and 8 of the first list.
The input sampler takes device events as they arrive and gives one `InputFrame` for each tick that the driver
steps (step 1). The simulation driver owns the accumulator and the cap (step 2). In place of step 4 the
driver asks its input provider for the frames of the tick and calls `RaceSimulation.step(inputs)` itself:
the provider of the race screen is the sampler for the local racer, or an `InputScriptPlayer` in the scripted
mode; there is no AI racer before Phase 04. Step 5 is done inside `RaceSimulation.step` as far as Phase 01
has events (section 4.6); MatchManager does not exist. The driver keeps the two states and the fraction (step
7), and the race screen draws the stand-in racer, the camera and the moving proxies from them (step 8;
no HUD and no view model yet). Of step 9 the bus exists and the driver publishes on it; nothing subscribes
yet. Steps 3 and 6 and the whole client list are Phase 05 work. Inside one frame the driver advances before
the screen draws, because it has the lower process priority (`RaceScreen.DRIVER_PRIORITY`, -10).

**Changed by task `01-follow-camera` (TD-038):** the camera of step 8 is the follow camera of MASTER 6
(section 4.19). Besides the two states and the fraction it takes the frame interval, as the second reader of
the frame time after the driver and for its smoothing alone: `RaceScreen._process` hands it the frame time of
the engine while the driver advances itself, and an owner that advances the driver (a test, a capture
fixture) hands its own interval to `RaceScreen.refresh_view(frame_seconds)`. The camera reads copies of state
and writes none (R6), nothing of it reaches the simulation (R7), and its one Jolt query per frame, a sphere
cast against the colliders of solid scenery, moves the camera alone (R8).

**Changed by task `01-placeholder-racer-rig` (TD-039):** the racer of step 8 is the temporary rigged figure
(section 4.20). `RaceScreen.refresh_view` hands it the racer states of the two ticks, the tick of the later
one and the fraction (`RacerVisual.show_racer`): it is placed as the box was, and `RacerClipSelector` chooses
the clip and the time in it from the two motion states; the animation player, in manual process mode, is set
to that clip and time. No clock, frame time or animation of the model reaches the simulation (R6, R7).

```text
Host or solo play, one rendered frame
  1. P  input sampler       devices -> one InputFrame for each tick that is due (a press is kept until it is used)
  2. P  simulation driver   adds the frame time to its accumulator; for each whole tick, up to the cap:
  3. N  host session          takes the InputFrames that the clients sent for this tick
  4. S  RaceManager           adds the InputFrames of the AI racers and calls RaceSimulation.step(inputs)
  5. S  RaceManager           derives the confirmed RaceEvents; MatchManager checks the phase deadlines
  6. N  host session          sends the events (reliable) and, at the snapshot rate, a snapshot (unreliable)
  7. P  simulation driver   keeps the states of the last two ticks and sets the interpolation fraction
  8. P  racers, camera, HUD draw from the interpolated state; view models change on state and events
  9. P  subscribers of the RaceEventBus (BroadcastDirector, AudioManager, callouts) react to confirmed events

Client, one rendered frame
  1. P  input sampler       as above; the InputFrame is sent to the host (unreliable, recent frames repeated)
  2. N  client session      steps its own copy of RaceSimulation with the same InputFrame (prediction)
  3. N  client session      on a snapshot: restores the confirmed tick and replays the stored inputs (bounded);
                            remote racers are interpolated between snapshots
  4. P                      steps 7 to 9; confirmed events come from the host, predicted feedback stays local
```

The simulation runs on the main thread inside the driver's call. Background threads are used for resource loading
only (TD-011).

## 3. Layer dependency rules

### 3.1 Rules

- **R1. Simulation never depends on presentation.** No script in an S folder refers to a class, scene,
  resource, signal or node that is defined in an N, P or T folder.
- **R2. S uses little of the engine.** S code uses value types, containers, `RefCounted`, `Resource` and seeded
  `RandomNumberGenerator` objects. It does not use `Node` or the scene tree (`get_tree`), `Input`, the servers
  (`RenderingServer`, `PhysicsServer3D`, `AudioServer`, `DisplayServer`), `Time`, `OS`, `Engine`,
  `ProjectSettings`, an autoload, or the global random functions (`randi`, `randf`, `randi_range`, `randf_range`,
  `randomize`, `rand_from_seed`, `seed`).
- **R3. A step is closed.** `RaceSimulation.step` reads only the state, the set-up data and the inputs it is
  given. Nothing is loaded during a step; data is loaded when a race is set up.
- **R4. Authoritative arithmetic is scalar.** Gameplay results are computed with `float` and `int` (64-bit,
  A-019). Types with 32-bit components, such as `Vector3`, hold presentation data only; a step never reads them
  for a gameplay result.
- **R5. N depends on S only.** N refers to nothing in P or T and contains no node. An engine networking class
  appears only inside a transport implementation. N never reads a clock: its caller passes the time, so a test
  can script it.
- **R6. P reads and requests; it never writes.** P reads copies of `RaceState` and confirmed `RaceEvent`s. It
  changes the game only by `InputFrame`s and typed requests that the host validates. It never assigns to
  simulation state.
- **R7. Presentation facts do not flow down.** Frame rate, quality profile, camera, animation state, audio
  availability, visual residency and accessibility settings are invisible to S and N (09).
- **R8. Jolt belongs to P** (TD-004): camera collision avoidance, cosmetic ragdolls and debris. No S or N code
  makes a physics query.
- **R9. T is a leaf.** T may use everything. No S, N or P script refers to T, with one exception: the
  application shell loads the debug module by path when `OS.is_debug_build()` is true (TD-014). Debug tools
  change the simulation only through the request interface of the host.
- **R10. No autoload** (TD-008). A service reaches its users through the typed context of the application
  shell or as a constructor argument.
- **R11. Scenery tiers.** A tier B or tier C scene has no gameplay collider, script, AI or replication (09;
  TD-011).
- **R12. Inside S** the intended direction is `core`, then `movement`, then `flow`, then `race`, then
  `track_generation`: a folder refers only to folders before it. `track_generation` stands after `race` since
  task `03-segment-templates` (TD-060 item 1, a refinement by the plan of Phase 03): a segment template holds
  the course types of `scripts/movement` and `scripts/flow` (`RouteConnector`, `GrindRail`, `SkillOpportunity`,
  `LaunchOpportunity`) and its assembler builds a `RaceCourse` of `scripts/race` with its `CourseRoute`s, so a
  segment names the race and the race never names a segment. The data
  types of `upgrades` sit below `race`; `ai` and the course validator sit above it. Phase plans may refine this
  order. R1 to R11 are binding.

### 3.2 Allowed references at a glance

| From, to | S | N | P | T |
|---|---|---|---|---|
| **S** | yes (R12) | no | no | no |
| **N** | yes | yes | no | no |
| **P** | reads state and events; sends inputs and requests (R6) | yes, through the session | yes | no (debug by path in debug builds, R9) |
| **T** | yes | yes | yes | yes |

### 3.3 How the rules are checked

With the test strategy of the technical plan (section 4). The first two checks exist since task
`01-sim-core-movement` (TD-030); the checks of R9 and R10 and of the scene change were added by task
`01-playable-race-loop`; the rest is planned.

- **Architecture suite `tests/architecture` (built).** It scans text and loads no script: comments and the
  content of string literals are taken out, and an identifier is compared as a whole word.
  - *Layer table.* `test_layer_rules.gd` holds the layer of every folder under `scripts/`. It fails unless
    that table equals the table of section 1.2 and the folder lists of section 2.1, and unless every folder
    that exists under `scripts/` is in it. A task that adds a folder adds its row here and its entry there.
  - *R2 as an allow-list.* A script of an S folder may name the engine classes `RefCounted`, `Resource` and
    `RandomNumberGenerator` and no other. It also fails on the names that R2 lists, on `get_tree`, on a node
    path (`$`), on a global random function (`randfn` included) unless the name follows a dot (so
    `generator.randi()` passes), on `shuffle` and `pick_random` (they take no generator; TD-003 "and their
    relatives"), on the name of an autoload (TD-008), and on `RandomNumberGenerator.new` outside
    `scripts/core/random_streams.gd`. A task that needs another engine class in S adds it to the allow-list
    of `tests/architecture/architecture_scan.gd` and records the class and the reason in this paragraph.
  - *R1.* A script of an S folder fails if it names a `class_name` declared in an N, P or T folder, or holds a
    string with a path under `res://scripts/<folder of another layer>`, `res://scenes` or `res://tests`, or
    with a `uid://` path.
  - *R5.* A script of an N folder fails if it names a class or a path of P or T, an engine class derived from
    `Node`, `get_tree`, a node path or `Time`. No N folder exists before Phase 05, so this scan reads nothing
    yet; its fixture shows that it works. Which script may name an engine networking class is decided with
    the first transport.
  - *R9 (built by task `01-playable-race-loop`).* A script of an S, N or P folder fails if it names a
    `class_name` declared in a T folder, or holds a string with a path under `res://scripts/<T folder>`,
    `res://scenes/<T folder>` or `res://tests`, or with a `uid://` path. One exception is listed in
    `R9_ALLOWED_PATHS` of `test_layer_rules.gd`: the path `res://scenes/debug/debug_tools.tscn` in
    `scripts/app/game_manager.gd`, by which the shell loads the debug module (TD-014, TD-036); the suite also
    shows that without the exception this path is the one finding of the project. **Nothing outside
    `scripts/debug` names a debug class:** a script of another T folder, and a suite under `tests/` (folders
    named `fixtures` are not read), fails if it names a `class_name` declared in `scripts/debug`. Everything
    outside that folder therefore reaches the module through `call` and `has_method`, and the suite of the
    module itself (`tests/debug`) does the same.
  - *R10 and the scene change (built by the same task).* The suite fails if `project.godot` declares an
    autoload, and if a script under `scripts/` uses a function whose name starts with `change_scene_to_`
    (`SceneTree.change_scene_to_file` and its relatives), which would discard the shell (TD-008).
  - *R6 for the racer visuals (built by task `01-placeholder-racer-rig`, TD-039 item 4).* The fields of the
    simulation state are the top-level `var` declarations of `scripts/movement/motion_state.gd`,
    `scripts/race/racer_state.gd` and `scripts/race/race_state.gd` (`STATE_SCRIPTS` of
    `test_layer_rules.gd`). A script of a folder in `R6_FOLDERS` (`racers`, and since task `02-flow-audio-cues`
    `audio`, proven by the fixture `tests/architecture/fixtures/r6_state_writes/scripts/audio`) fails if it assigns
    to a member that has the name of such a field through a dot (`motion.s = 0.0`, `motion.height += 1.0`,
    `state.racers[0] = racer`), or calls a method that writes a state as a whole or a member by its name
    (`copy_from`, `read_from`, `reset_to_lane`, `set`, `set_indexed`, `set_deferred`). An assignment without
    a dot is a write to the script's own member and is not found; a comparison is not an assignment. The
    scan reads text, so it cannot follow a state that is handed to another object that writes it: that part
    of R6 stays with the review of the diff. `scripts/app` is not scanned: the race screen and the scripted
    runs fill in the set-up of a race before it exists (`race_setup.match_id = ...`), and `match_id` is a
    field of `RaceState` as well, so the text scan would count that legitimate write.
  - *Proof.* `test_architecture_scan.gd` runs each check on a small tree under
    `tests/architecture/fixtures` and compares the findings with a list of file and line.
  - *Section 4.* `test_interface_document.gd` compares each block of section 4 whose class exists with the
    script of that class.
  - Planned: from the first segment scenes, the tier check of R11.
- **Determinism suite (begun).** `tests/movement/test_free_run.gd` runs a scripted minute of free movement
  twice and compares the state hashes with values pinned for 60 and for 120 ticks per second.
  `tests/movement/test_hazard_run.gd` does the same for 45 seconds on a course that holds every kind of
  collision proxy, with every hit type and recovery in the run, and carries a run on from the canonical bytes
  of a state inside each recovery (task `01-collision-recovery`). For a whole race (R3, R4)
  `tests/race/test_race_determinism.gd` runs four racers on the greybox course twice per tick rate, pins the
  hash at the end and the hash over the hashes of every 60th tick, and restores snapshots into a fresh
  `RaceSimulation` whose replay of `max_replay_ticks` ticks must give the hash and the events of every
  replayed tick; `tests/race/test_recorded_scripts.gd` pins the hash at the finish of each of the 14 recorded
  input scripts per rate (task `01-race-simulation`). The simulation tests run without any presentation,
  which shows R7 by construction.
- **World coordinates (R4, built).** `RaceCourse.centerline_transform` and `RaceCourse.to_world` are the one
  place of S that names `Transform3D`, `Basis` and `Vector3`: they map track-local coordinates to the world
  for the presentation, and no step calls them. `tests/race/test_race_course.gd` fails if another script of
  `scripts/core`, `scripts/movement` or `scripts/race` names the two functions, `Transform3D` or `Vector3`.
  Since task `03-segment-templates` the segment data of `scripts/track_generation` names them too, as
  presentation data that 03 requires of a template ("entrance/exit transforms", "collision bounds"):
  `TrackSegmentDefinition`, `SegmentPlacement` and `TrackAssembler` (section 4.29). No step reads that data: the
  folders of the step stand before `track_generation` in the order of R12 and cannot name its classes, and a
  `RaceCourse` holds none of it.
- **The order inside S (R12, built).** `test_layer_rules.gd` holds the order `core`, `movement`, `flow`, `race`,
  `track_generation` and fails if a script of one of these folders names a class or a path of a later one;
  `test_architecture_scan.gd` proves the check on the fixture trees `flow_layer` and `track_layer` (a script of
  `scripts/race` that names a class of `scripts/track_generation` is a finding; the other direction is none).
- **Independent review:** R6 (outside the folders that its scan reads, and what that scan cannot follow) and
  R8 are read from the diff of each task, and so is the part of R9 that no scan can see ("Debug tools
  change the simulation only through the request interface of the host": the tools of Phase 01 are
  read-only).

## 4. Typed interfaces: implemented and proposed

**State on 2026-12-24.** Task `01-sim-core-movement` implemented the classes of sections 4.2, 4.3, 4.5, 4.8,
4.11 and 4.12. Task `01-collision-recovery` extended four classes of section 4.12 (`MovementConfig`,
`MovementParams`, `MotionState`, `MovementIntegrator`) and implemented the five classes of section 4.14
(`ProxySchedule`, `CollisionProxy`, `RecoveryAnchor`, `StepReport`, `HazardField`). Task `01-race-simulation`
implemented the classes of section 4.4 (`RacerState`, `RaceState`), of section 4.6 (`RaceSetup`,
`RaceSimulation`), `RaceEventBus` of section 4.7 and the six classes of section 4.16 (`RaceEvents`,
`RaceCourse`, `RaceProgressTracker`, `RaceInputScript`, `InputScriptPlayer`, `CleanFinishChecker`). Their
blocks begin with "Implemented by task ..." and show every public declaration of the
script. Task `01-playable-race-loop` implemented `SimulationDriver` of section 4.7 (05: "Define tick-based
interfaces"; MASTER 16). The presentation and tool classes of that task (input sampler, application shell,
race screen, course visuals, stand-in racer, chase camera, debug module, capture fixture) are no interfaces
between layers and have no block here: section 4.18 lists them with their scripts, and the comment at the
top of each script is their description. The same holds for the classes of the follow camera of task
`01-follow-camera`, which replaced that chase camera: section 4.19 lists them. The
block of `NetTransport` is still **proposed**: the class does not exist and is implemented in Phase 05
(section 4.9; TD-006). A task may refine names and fields; a change
that touches a decision is a new `TD` entry, any other change is made in this section by the task that makes
it. The refinements of task `01-sim-core-movement` are listed in section 4.13, those of task
`01-collision-recovery` in section 4.15, those of task `01-race-simulation` in section 4.17, those of task
`01-playable-race-loop` in section 4.18. **Since 2026-12-25** task `02-flow-meter-boost` implemented the nine
classes of `scripts/flow` (section 4.22: `FlowConfig`, `BoostState`, `RewardGroup`, `FlowComponent`,
`SkillEvent`, `SkillLogEntry`, `SkillLog`, `FlowChange`, `FlowEconomy`) and changed the blocks of `RacerState`,
`RaceSetup`, `RaceSimulation` and `RaceEvents`; section 4.22 lists those changes.

The blocks are GDScript as it is written under TD-012. Each block is one script file. A function is shown by
its signature only, without a body. `NetTransport` is the only class designed as abstract.

**How the blocks are kept true.** For a class that exists, `tests/architecture/test_interface_document.gd`
compares its block with its script: every declaration of the block must be in the script, and every public
declaration of the script, and its constructor, must be in the block. Comments are not compared. The suite
also fails if the block of an existing class still says "Proposed, implemented from", or if a block claims an
implementation for a class that does not exist.

**Syntax check of the proposed blocks, and its limit.** The twelve blocks of the document of 2026-12-22 were
compiled once on the pinned engine by the evidence script
`development/autonomy/evidence/00-technical-plan/interface_probe.gd`. It read this document, turned every block
into an inner class of one generated script (`interface_probe_generated.txt` in the same folder) and marked each
function that has no body with `@abstract`. The generated script compiled at the project's warning levels and
with `debug/gdscript/warnings/untyped_declaration` at level 2; the control with one untyped member did not
(output in `COMMANDS.md` of that folder, section 8). This showed that the signatures were valid typed GDScript
and that their types resolved. It shows nothing about behaviour, and it was not repeated for the blocks that
were changed or added since: those are compared with compiled scripts by the suite named above.

### 4.1 Ticks and identifiers

| Name | Type | Meaning | Source |
|---|---|---|---|
| `tick` | `int` | Number of the simulation tick inside one race, counted from 0 (TD-002). Tick 0 is the first tick of the countdown (TD-033) | 01 "stable simulation ticks"; 04 |
| `racer_slot` | `int`, 0 to 3 | A racer of the match; stable from lobby to podium | 04 "stable entity IDs" |
| `match_id`, `race_id`, `phase_epoch` | `int` | Identity of the match, of the race inside it and of the current phase. The host rejects a request whose three values are not the current ones | 04 "State machine" |
| `request_id` | `int` | Chosen by the sender of a request. The host answers a repeated id once | 04 "idempotent requests" |
| `opportunity_id`, `action` | `int` | With race and racer, the stable identity of one skill reward | 01 "FLOW economy" |
| `event_id` | `int` | Assigned by the host to each confirmed event; unique and increasing inside a match | 07 "unique ID"; 04 |

**Tick 0 (decided by TD-033, task `01-race-simulation`).** Tick 0 is the first tick of the countdown. The
countdown lasts C = `seconds_to_ticks(countdown_seconds)` ticks (3.0 s in the data of the greybox course: 180
ticks at 60 ticks per second, 360 at 120). In the ticks 0 to C - 1 nobody moves and every press is dropped.
Tick C is the first racing tick (GO): its step publishes `race_started`. The race time of a tick is
`tick - C`; proxies, their schedules and the hard limit are counted in race time. The start of the countdown
on a shared future tick is Phase 05 work. Deadlines of phases outside a race (results, draft, loading) are
counted in whole ticks on a clock of the host; that clock is a proposal for Phase 05.

### 4.2 Tick settings

```gdscript
class_name SimulationConfig
extends Resource
## Implemented by task `01-sim-core-movement`. Tick settings that host and clients share (TD-002).
## Data: resources/movement/simulation_config.tres. The three values are still proposed values.

## Proposed rate. Phase 01 confirms it by measurement (TD-002 item 7).
@export var ticks_per_second: int = 60
## Proposed cap of the ticks that the driver runs in one frame.
@export var max_ticks_per_frame: int = 4
## Proposed bound of the replay window of a client (TD-006).
@export var max_replay_ticks: int = 30


## Durations stay in seconds in the data; a race converts them once: nearest tick, at least one.
func seconds_to_ticks(seconds: float) -> int:
	return maxi(1, roundi(seconds * float(ticks_per_second)))

## Length of one tick in seconds.
func tick_seconds() -> float

func ticks_to_seconds(ticks: int) -> float

## Reasons why these values cannot run a simulation. Empty when they can.
func problems() -> PackedStringArray
```

### 4.3 Input

```gdscript
class_name InputFrame
extends RefCounted
## Implemented by task `01-sim-core-movement`. The input of one racer for one tick.
## Human racers, AI racers, tests and client replay all drive the simulation with this type only.

const LANE_LEFT: int = 1 << 0
const LANE_RIGHT: int = 1 << 1
## Normal jump (01 "Inputs": W or up).
const JUMP: int = 1 << 2
## Space or controller A. On the ground, and in the air without an open marked launch, it starts
## a normal jump, like `JUMP`. In the air after a marked launch a press goes first to the windows
## of the launch, and one that a window takes starts no jump (01 "Inputs", the airborne priority;
## docs/ARCHITECTURE.md section 4.10).
const JUMP_CONTEXT: int = 1 << 3
const SLIDE: int = 1 << 4
## Powerstep modifier; it matters in `held`.
const POWERSTEP: int = 1 << 5
## FLOW boost, or Overdrive at a full meter.
const BOOST: int = 1 << 6
const ACTIVE_CARD: int = 1 << 7
## Every action bit that exists.
const ALL_ACTIONS: int = (1 << 8) - 1

## Tick that this input belongs to.
var tick: int = 0
## Actions pressed since the previous tick (edges). A press shorter than one tick is not lost.
var pressed: int = 0
## Actions that are down when the tick is sampled.
var held: int = 0


static func create(for_tick: int, pressed_bits: int = 0, held_bits: int = 0) -> InputFrame

## True if at least one of the given action bits was pressed since the previous tick.
func has_pressed(action_bits: int) -> bool

## True if at least one of the given action bits is down.
func is_held(action_bits: int) -> bool
```

The standings key and the options key of 01 are interface inputs. They are not part of `InputFrame` and never
reach the simulation. Analogue lane input becomes `LANE_LEFT` or `LANE_RIGHT` presses in the input module (dead
zone and repeat are its settings, 01).

### 4.4 State

```gdscript
class_name RacerState
extends RefCounted
## Implemented by task `01-race-simulation`; `flow` by task `02-flow-meter-boost` (TD-047); `skills` by task
## `02-perfect-dodge-slide` (TD-048); `launch` by task `02-trick-landing` (TD-050). Authoritative state of one
## racer after one tick: its motion, its progress along the stages of the course (TD-005), its FLOW, its skill
## attempts and its open launch. Presentation reads a copy and never writes. Every field is part of the
## canonical bytes.

## The value of `finish_tick` while the racer has not finished.
const NO_TICK: int = -1

## 0 to 3, stable for the match.
var slot: int = 0
## Track-local position, speed, lane change, jump, slide and recovery (section 4.12).
var motion: MotionState = MotionState.new()
## The stage that the racer is in: the number of checkpoints that it has crossed in order.
var stage_index: int = 0
## Mapped progress inside the stage, 0 to 1.
var stage_progress: float = 0.0
## Added by task `03-route-graph` (TD-057; section 4.26): mapped progress along the course in metres of
## the main route, set with `stage_progress`; on route 0 the position along it.
var mapped_progress: float = 0.0
## The tick in which the racer entered its stage: the first tie-breaker of the ranking.
var stage_entry_tick: int = 0
var checkpoints_passed: int = 0
## True once the racer has crossed the finish gate after every checkpoint.
var finished: bool = false
var finish_tick: int = NO_TICK
## Where inside the finish tick the gate was crossed: above 0, at most 1.
var finish_fraction: float = 0.0
## True if the race ended before the racer finished (the hard limit of 04).
var did_not_finish: bool = false
## Meter, combo and grace, the ledger of paid rewards, the reward groups, the boost and the Powerstep
## (sections 4.22 and 4.24).
var flow: FlowComponent = FlowComponent.new()
## The perfect dodges and slides that the racer has started, each judged once (section 4.23).
var skills: SkillState = SkillState.new()
## The marked launch that the racer flies from, with the presses that its windows took (section 4.25).
var launch: LaunchState = LaunchState.new()
## Added by task `03-rail-grinding` (TD-058, section 4.27): the rail that the racer grinds on, its transfer,
## and what the judge of the rail rewards has not decided yet. Written after `launch` in the bytes.
var grind: GrindState = GrindState.new()
## Added by task `03-slipstream` (TD-059, section 4.28): the slipstream of the racer. `copy_from` copies it;
## the racer does not write it: `RaceState` writes the slipstream of each racer after the ranking, for a race
## with more than one racer, so the 451 bytes of a racer are the ones of TD-058.
var draft: DraftState = DraftState.new()

func copy_from(other: RacerState) -> void

## Since task `02-powerstep-chain`: copies the slot, the motion and the progress fields (from `stage_index` to
## `did_not_finish`) of `other`; `flow`, `skills` and `launch` keep what they hold
## (`RaceSimulation.copy_racer_to`).
func copy_progress_from(other: RacerState) -> void

## Appends the state in the canonical byte layout (section 4.11): the fields in the order above, the motion
## as `MotionState.write_to` writes it, the FLOW state as `FlowComponent.write_to` writes it, the skill
## attempts as `SkillState.write_to` writes them and the launch as `LaunchState.write_to` writes it.
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a value that a field
## cannot have; the state is then not to be used.
func read_from(reader: CanonicalReader) -> bool
```

Phase 02 adds the FLOW fields, Phase 03 the rail fields and Phase 06 the module fields, in this class or in a
component object that it owns. **Phase 02 (task `02-flow-meter-boost`, TD-047):** the FLOW fields are the
component `flow`, a `FlowComponent` of `scripts/flow` (section 4.22).

**Refinement by task `01-sim-core-movement` (TD-028 item 1).** The motion fields of this block, from `route_id`
to `lane_change_ticks_done`, are implemented as the class `MotionState` in `scripts/movement` (section 4.12):
the integrator may not refer to `scripts/race` (R12), so the state that it advances lives beside it. The enum
is `MotionState.Mode` with the values `GROUNDED`, `AIRBORNE` and `SLIDING`; the tasks that build grinding,
recovery and the finish append their values and never renumber one. `RacerState` itself did not exist then:
task `01-race-simulation` built it with one `MotionState` and rewrote the block above.

**Refinement by task `01-collision-recovery` (TD-031).** `MotionState.Mode` gained its fourth value,
`RECOVERING`: the racer waits on the ground and does not move (a crash, or the wait at a recovery anchor after
a fall). Which recovery runs is a second enum, `MotionState.Recovery` (`NONE`, `MINOR`, `MAJOR`, `FALL`),
because a minor hit is a stumble in which the racer keeps its mode. The state also holds the ticks that the
recovery and the protection after it still last, the proxy that the racer has last been hit by, and where it
lost the ground (sections 4.12 and 4.14).

**Refinement by task `01-race-simulation` (TD-033).** `RacerState` holds its `MotionState` and the progress
fields. No value `FINISHED` was appended to `MotionState.Mode`: that a racer has finished is the field
`finished`, and a finished racer runs out with the speed multiplier 0 and takes no input. `stage_entry_tick`
(the tie-breaker of the ranking, TD-005) and `did_not_finish` (the hard limit of 04) are new. The state of a
racer is 221 bytes: 8 of the slot, 163 of the motion and 50 of the progress.

**Refinement by task `02-flow-meter-boost` (TD-047).** `RacerState` holds the FLOW state of the racer as the
component `flow` (section 4.22), written after `did_not_finish`. With an empty FLOW state (meter 0, no combo, an
empty ledger, no group, no boost) the state of a racer is 270 bytes: the 221 above and 49 of FLOW; every paid key
adds 16 bytes and every reward group 33 (`tests/flow/test_flow_state.gd`).

```gdscript
class_name RaceState
extends RefCounted
## Implemented by task `01-race-simulation`. What the presentation may read about a race after one tick, and
## the whole state that a snapshot holds. Every field is part of the canonical bytes.

## `COUNTDOWN`: the ticks before `start_tick`, in which nobody moves. `RACING`: from the first racing tick on.
## `ENDED`: every racer has finished, or the hard limit was reached; a step changes nothing any more.
## Appended to, never renumbered: the canonical bytes hold the value.
enum Phase { COUNTDOWN, RACING, ENDED }

const PHASE_COUNT: int = 3
## The racers of a match (04).
const MAX_RACERS: int = 4

var match_id: int = 0
var race_id: int = 0
## The number of ticks stepped so far: the next step simulates the tick with this number. Tick 0 is the
## first tick of the countdown (TD-033).
var tick: int = 0
var phase: Phase = Phase.COUNTDOWN
## The first racing tick: the length of the countdown in ticks. The race time of a tick is `tick - start_tick`.
var start_tick: int = 0
## The id that the next confirmed event of the race gets.
var next_event_id: int = 0
## One entry per racer, in the order of `RaceSetup.racer_slots`.
var racers: Array[RacerState] = []
## Racer slots in rank order. An estimate until the finish; the finish order is authoritative (03).
var ranking: PackedInt32Array = PackedInt32Array()

## The racer of a slot, or null if the race has none.
func racer_of_slot(slot: int) -> RacerState

## The place of a slot in the ranking, from 1; 0 if the race has no such racer.
func place_of(slot: int) -> int

func copy_from(other: RaceState) -> void

## Added by task `03-slipstream` (TD-059): true if the canonical bytes of a race of this many racers hold the
## slipstream of each racer: a race with rivals. A race of one racer has no rival to draft, and its bytes are
## the ones that they were before the slipstream.
static func writes_drafts(racer_count: int) -> bool

## Appends the state in the canonical byte layout: the fields in the order above; the racers and the ranking
## each after their count; then, for a race with more than one racer (`writes_drafts`), the `DraftState` of
## each racer in the order of the racers.
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a value that a field
## cannot have (a phase that does not exist, more than `MAX_RACERS` racers, a ranking of another length);
## the state is then not to be used.
func read_from(reader: CanonicalReader) -> bool

## The canonical bytes of this state alone: equal states give equal bytes.
func to_bytes() -> PackedByteArray
```

A snapshot of a race (`RaceSimulation.snapshot`) is the four bytes of `SNAPSHOT_VERSION` and these bytes: 282
bytes for one racer and 969 for four (measured, `step_cost.log` of the evidence of task `01-race-simulation`).
**Since task `02-flow-meter-boost` (TD-047)** `SNAPSHOT_VERSION` is 2 and, with empty FLOW states, a snapshot
is 331 bytes for one racer and 1,165 for four (`tests/flow/test_flow_state.gd`); a snapshot of version 1 is
refused. **Since task `02-perfect-dodge-slide` (TD-048)** `SNAPSHOT_VERSION` is 3: every racer adds its
`SkillState` (4 bytes empty, 26 more per attempt), so a snapshot without attempts is 335 bytes for one racer
and 1,181 for four (`tests/flow/test_flow_state.gd`); snapshots of versions 1 and 2 are refused.

### 4.5 Events

```gdscript
class_name RaceEvent
extends RefCounted
## Implemented by task `01-sim-core-movement`. One fact about the race, published by the gameplay authority.

enum Validity { CONFIRMED, PREDICTED }
enum Visibility { ALL, ACTOR_ONLY, LOG_ONLY }

const VALIDITY_COUNT: int = 2
const VISIBILITY_COUNT: int = 3
## Bound that `read_from` applies to the number of context tags.
const MAX_CONTEXT_TAGS: int = 16

var event_id: int = 0
var match_id: int = 0
var race_id: int = 0
## Authoritative tick of the fact.
var tick: int = 0
## Key of the event catalogue, which is data.
var type: StringName = &""
## Racer slots; -1 when the event has no actor or no target.
var actor_slot: int = -1
var target_slot: int = -1
## Places 1 to 4; 0 when the event does not concern a place.
var place_before: int = 0
var place_after: int = 0
var magnitude: float = 0.0
var context_tags: Array[StringName] = []
var validity: Validity = Validity.CONFIRMED
var visibility: Visibility = Visibility.ALL


## Appends the event in the canonical byte layout (section 4.11): the fields in the order above.
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false and changes nothing if the bytes end early
## or hold a value that a field cannot have.
func read_from(reader: CanonicalReader) -> bool
```

| Field | 07 "`RaceEvent` fields" | 04 "race event stream" |
|---|---|---|
| `event_id` | unique ID | event ID |
| `match_id`, `race_id` | match/race IDs | – |
| `tick` | authoritative tick | tick |
| `type` | type | type |
| `actor_slot`, `target_slot` | actor/target athlete | actor/target IDs |
| `place_before`, `place_after` | old/new place | place before/after |
| `magnitude` | magnitude | magnitude |
| `context_tags` | context tags | context |
| `validity`, `visibility` | validity/visibility | visibility |

The pack names "validity" and "visibility" without defining their values. The proposed reading: `CONFIRMED` is a
fact from the host; `PREDICTED` is feedback that a client derived from its own prediction, which stays on that
client, is never used by the commentary and gives way to the host's event. `visibility` says who presents the
event: every client, only the client of the acting racer, or the debug log only. Phase 01 and Phase 05 confirm
or change this reading. Task `01-sim-core-movement` implemented the type with this reading unchanged. Task
`01-race-simulation` published the first events: the seven values of `RaceEvent.type` of Phase 01 are the
constants of `RaceEvents` (section 4.16), every one `CONFIRMED` and visible to every client. Nothing in
Phase 01 produces a `PREDICTED` event; the reading above stays to be confirmed in Phase 05.

### 4.6 The simulation

```gdscript
class_name RaceSetup
extends RefCounted
## Implemented by task `01-race-simulation`; `flow` and `speed_scales` by task `02-flow-meter-boost` (TD-044,
## TD-045). Everything a race needs before its first tick. Equal set-ups and equal inputs give equal races
## (TD-004). `RaceSimulation.setup` converts or copies what it needs once; a later change of these objects does
## not reach a race that is running.

var match_id: int = 0
var race_id: int = 0
## Source of every random stream of the race (TD-003). Phase 01 draws from none.
var race_seed: int = 0
## The id of the first event of the race. A match gives each race the id after the last event of the race
## before it, so ids increase inside the match (07).
var first_event_id: int = 1
var config: SimulationConfig = null
var movement: MovementConfig = null
var course: RaceCourse = null
## The slots of the racers, 0 to 3, in rising order: one to four.
var racer_slots: PackedInt32Array = PackedInt32Array()
## The tunables of the FLOW economy. Null means the defaults of `FlowConfig`, which
## tests/data/test_flow_defaults.gd shows to equal resources/flow/flow_config.tres.
var flow: FlowConfig = null
## A scale of the base speed of each racer, in the order of `racer_slots`; empty means 1.0 for everyone. It is
## no FLOW source: the strongest active multiplier of the racer applies on top of it, and the speed cap to the
## product (TD-045). Tests give racers different speeds with it.
var speed_scales: PackedFloat64Array = PackedFloat64Array()

## Reasons why no race can be set up from these values. Empty when one can.
func problems() -> PackedStringArray
```

Phase 01 added the typed tunables (`MovementConfig`) and the hand-authored course (`RaceCourse`, section 4.16)
to `RaceSetup`; Phase 04 replaces the course by the manifest; Phase 06 adds the validated card set of each
racer. `problems()` reports a missing or unusable part, a number of racers other than one to four, slots that
are not 0 to 3 in rising order, a slot without a start lane, FLOW tunables with a problem (`FlowConfig.problems`),
speed scales that do not fit the racers or are negative or not finite, and a course whose lanes are not the
lanes of the movement tunables. **Phase 03 (task `03-route-graph`, TD-057 item 5):** for a course with branches
it also reports tick settings under which the movement of one tick at the speed cap plus half the racer length
exceeds `RouteGraph.CONNECTOR_CLEARANCE_M` (1 m; with the data files 18 / 60 + 0.3 = 0.6 m, the least rate is 26
ticks per second), because the tick that changes a route must meet nothing that the course keeps clear of its
connectors (section 4.26). **Phase 03 (task `03-rail-grinding`, TD-058 item 11):** for a course with rails it
also reports **a window of zero ticks** (the entry volume of a rail shorter than the movement of one tick at the
speed cap, or the window of a rail transfer shorter than one tick at the cap of its rail) and **a transfer that
needs a faster lane change** (a lane change that starts at the end of the window ends beyond one of its two
rails), because both depend on the tick and the lane change of the race (rows I3 and I7 of
`docs/plans/PHASE_03.md` section 4.3; section 4.27). **Phase 02 (task `02-flow-meter-boost`, TD-045):** the field
`speed_multipliers` of Phase 01, which stood in for the strongest multiplier of 01 until FLOW existed, is
replaced as this section announced: the strongest multiplier now comes from the FLOW state of each racer, and
the per-racer value that the tests of `tests/race` need for racers of different speed is `speed_scales`, which
keeps the meaning that they used (a scale of the base speed) and is no FLOW source.

```gdscript
class_name RaceSimulation
extends RefCounted
## Implemented by task `01-race-simulation`; the FLOW economy inside the step, `get_flow_config`, the skill log
## and `submit_skill_event` by task `02-flow-meter-boost` (TD-044 to TD-047); the perfect dodge and slide of
## `SkillActionValidator` inside the step by task `02-perfect-dodge-slide` (TD-048); the Powerstep, a release
## of E before the movement, `copy_racer_to` and `get_phase` by task `02-powerstep-chain` (TD-049); the marked
## launch (the ramps for the movement, the airborne JUMP_CONTEXT press before the movement, the trick and the
## landing after it) by task `02-trick-landing` (TD-050). The authoritative race: no node, no clock, no global
## random source. The host steps it once per tick. A client steps its own copy to predict and to replay after a
## correction. A step reads the state, the data converted at set-up and the inputs it is given, and nothing else
## (R3). Every FLOW reward is decided inside `step` (docs/FLOW_SYSTEM.md): per racer, the economy judges a BOOST
## press and a release of E before the movement and a JUMP_CONTEXT press in the air after a marked launch goes to
## the windows of the launch first (section 4.10), the strongest multiplier drives the movement over the ramps of
## the launches, and after its movement and the crash rules the validator judges and resolves its perfect
## actions, its Powerstep transitions and its launch (sections 4.23 to 4.25), then the queued grants of the tick
## are decided. Since task `03-rail-grinding` (section 4.27): on a course with rails or technical connectors
## the movement keeps the rail of each racer in its `GrindState`, the JUMP_CONTEXT press of a racer on a rail
## is the grind hop before any window of a launch, and the validator judges the rail grind and the perfect
## route transition after the launch.

## The first value of the bytes of `snapshot()`. It changes with the byte layout: 2 since the FLOW state is part
## of `RacerState` (TD-047), 3 since the skill attempts are (TD-048), 4 since the Powerstep state and the
## Powerstep flag of an attempt are (TD-049), 5 since the launch of a racer is (TD-050), 6 since its mapped
## progress across routes is (TD-057), 7 since its grind is (TD-058), 8 since the bytes of a race with more
## than one racer end with the slipstream of each racer (TD-059). It is the version of a race with rivals.
const SNAPSHOT_VERSION: int = 8
## Added by task `03-slipstream` (TD-059): the version of a race of one racer, whose layout is the one of
## version 7: it has no rival, holds no slipstream, and keeps its bytes and its hashes.
const SOLO_SNAPSHOT_VERSION: int = 7

## The first value of the bytes of a snapshot of a race of this many racers: `SNAPSHOT_VERSION` with rivals,
## `SOLO_SNAPSHOT_VERSION` for one racer (TD-059). `restore` refuses every other version.
static func snapshot_version_of(racer_count: int) -> int

## Builds the race. Returns `ERR_INVALID_PARAMETER` and stays unusable if the set-up has a problem
## (`get_setup_problems`).
func setup(race_setup: RaceSetup) -> Error

## Why the last `setup` failed. Empty after a set-up that worked.
func get_setup_problems() -> PackedStringArray

## The number of ticks stepped so far: the next step simulates the tick with this number.
func get_tick() -> int

## The first racing tick: the length of the countdown in ticks.
func get_start_tick() -> int

## The hard limit of the race time in ticks, counted from the first racing tick.
func get_limit_ticks() -> int

## The tunables of the movement as this race converted them at set-up; null before it.
func get_params() -> MovementParams

## The tunables of the FLOW economy of this race (a copy made at set-up); null before it.
func get_flow_config() -> FlowConfig

## Copies of the records of the skill log, oldest first. The log is part of no state and no hash; a restore
## discards the records of the ticks that it undoes.
func get_skill_log() -> Array[SkillLogEntry]

## Records of the skill log that newer ones have replaced because the log was full.
func get_skill_log_dropped() -> int

## The test entry point of the FLOW economy: queues a grant for the racer of `slot`, which the next `step`
## decides after the movement of that racer, in the order of submission. It is refused there if the race is not
## racing, the racer has finished or the race has no such racer. No request of a client reaches it (TD-044).
func submit_skill_event(slot: int, event: SkillEvent) -> void

## Advances exactly one tick. `inputs[slot]` is the input of that racer for the tick being simulated; a
## missing entry, null, or a frame of another tick is no input. Returns the events of this tick in the order
## of `RaceEvents.ORDER`.
func step(inputs: Array[InputFrame]) -> Array[RaceEvent]

## Copies the state after the last step into an object that the caller owns.
func copy_state_to(target: RaceState) -> void

## Since task `02-powerstep-chain`: copies the slot, the motion and the progress of the racer of `slot` after
## the last step into `target` (`RacerState.copy_progress_from`); its `flow` and `skills` keep what they held.
## For a reader of the motion and the progress alone, such as `CleanFinishChecker` in every tick: a fraction of
## the work of `copy_state_to`. Returns false, and changes nothing, if the race has no racer of that slot.
func copy_racer_to(slot: int, target: RacerState) -> bool

## Since task `02-powerstep-chain`: the phase of the race after the last step.
func get_phase() -> RaceState.Phase

## The complete state in a canonical byte layout: equal states give equal bytes. The bytes start with
## `SNAPSHOT_VERSION`.
func snapshot() -> PackedByteArray

## Takes the state of a snapshot of a race with the same set-up. Returns `ERR_UNCONFIGURED` before a set-up,
## and `ERR_INVALID_DATA` for bytes that are not a snapshot of this race: another version (snapshots of
## versions 1 to 4 included, TD-047 to TD-050), another match or race, another countdown, other racers, a stage
## that the course does not have, a ranking that is not every racer once, a phase that does not fit the tick, a
## negative tick or event id, a FLOW state that `FlowComponent.read_from` refuses, a FLOW meter above the
## maximum, a paid key of another race or racer, a skill state that `SkillState.read_from` refuses, a skill
## attempt of an opportunity that the course does not have or that starts after the tick, a Powerstep charge
## other than its chain up to `powerstep_max_transitions`, a mini-turbo of a tier that does not exist, a last
## qualified transition at or after the tick or of an opportunity that the course does not have, a launch that
## `LaunchState.read_from` refuses, an open launch of a ramp that the course does not have or whose take-off or
## press lies at or after the tick, or bytes that end early or go on. The state is then unchanged. The motion of
## a racer is taken as it is (section 4.10). The skill log drops its records of the restored tick and later.
func restore(snapshot_bytes: PackedByteArray) -> Error

## Project-owned integer hash of the bytes of `snapshot()`; the determinism tests compare it.
func state_hash() -> int
```

**How a race runs (TD-033).** Set-up converts the tunables for the tick rate (`MovementParams`), builds the
`HazardField` from the proxies of the course and the list of anchors that a racer of each stage may use, puts
every racer at rest in the start lane of its slot and sets the phase `COUNTDOWN`. One call of `step` is one
tick, in this order:

1. In the countdown (ticks 0 to `get_start_tick()` - 1) nobody moves and every press is dropped; the step
   returns no event.
2. From the first racing tick on, each racer is moved by `MovementIntegrator.step_on_course` (section 4.14)
   with its input, its speed multiplier, the race time `tick - get_start_tick()` and the anchors of its
   stage. The racers are moved one after the other in the order of `racer_slots`, and each step reads the
   state of its own racer only: racers do not block each other, and the order changes no result. A finished
   racer gets no input and the multiplier 0, so it runs out behind the gate. **Since task
   `02-flow-meter-boost` (TD-044 item 2)** the FLOW part of the tick of each racer surrounds its movement:
   before it the grace of the combo and the cooldown run down and a BOOST press is judged; the multiplier of
   the movement is the racer's speed scale times its strongest active multiplier (TD-045); a hit or a fall
   that the movement reports applies the crash rules (TD-046); then the grants of the tick are decided in the
   order of submission, and a running boost counts down (docs/FLOW_SYSTEM.md section 1).
3. `RaceProgressTracker.advance` applies the movement of the tick to the progress of the racer: gates in
   order, stage, mapped progress, the finish with its fraction (section 4.16). A finish resets the transient
   FLOW state of the racer (TD-046).
4. The ranking is computed, then the events of the tick are numbered and returned in the order of
   `RaceEvents.ORDER`.
5. The race ends (`Phase.ENDED`, event `race_ended`) in the tick in which the last racer finishes, with the
   tag `all_finished`, or in the last tick of the hard limit (the race has then run `get_limit_ticks()`
   racing ticks), with the tag `time_limit`; racers that have not finished then get `did_not_finish` and
   keep their place by progress. After the end `step` returns nothing and changes nothing.

The state that `copy_state_to` fills is a copy: a caller that changes it does not change the race
(`tests/race/test_race_simulation.gd` changes the copy and compares the state hash). The start of the
countdown on a shared future tick and the finish grace of 04 are Phase 05 work.

### 4.7 The seam to the presentation: driver and event bus

`SimulationDriver` is a node of the presentation layer (`scripts/app`). `RaceEventBus` is an object of the
simulation layer (`scripts/race`) to which the presentation subscribes (sections 1.2 and 2.2).

```gdscript
class_name SimulationDriver
extends Node
## Implemented by task `01-playable-race-loop`. Owns the tick accumulator (TD-002). The frame time enters the
## game here and nowhere else.

signal tick_completed(tick: int)

## What the division of the accumulator by the tick length may miss, in ticks: a frame time that is a whole
## number of ticks stays one after it was added up in binary fractions.
const TICK_EPSILON: float = 0.000000001

## True: `_process` advances the driver with the frame time of the engine. False: the owner calls `advance`
## itself (tests and capture fixtures, with frame times of their own).
var auto_advance: bool = true

## Takes a race that is set up and starts with it: both kept states are its present state and every counter is
## zero. `input_provider` is called before each step as `provider(tick: int, inputs: Array[InputFrame])` and
## puts the frame of each racer at the place of its slot. The events of each tick are published on `event_bus`
## if one is given.
func start(simulation: RaceSimulation, config: SimulationConfig, input_provider: Callable,
		event_bus: RaceEventBus = null) -> void

## Lets go of the race. The two kept states stay readable.
func stop() -> void

## True while the driver has a race that has not ended.
func is_running() -> bool

## One rendered frame of `delta_seconds`. Returns the number of ticks that it stepped: every whole tick that is
## due, at most `SimulationConfig.max_ticks_per_frame`; the rest is dropped.
func advance(delta_seconds: float) -> int

## State of the tick before the last one, and of the last one. Racers and camera are drawn between the two.
func get_previous_state() -> RaceState

func get_current_state() -> RaceState

## 0.0 to 1.0: position of the frame being drawn between the two states.
func get_interpolation_fraction() -> float

## The race that the driver steps, or null.
func get_simulation() -> RaceSimulation

## The events of the tick that was stepped last.
func get_tick_events() -> Array[RaceEvent]

## The input frames that the provider gave for the tick that was stepped last, by slot. The list is used again
## for the next tick: read it before that tick is stepped.
func get_tick_inputs() -> Array[InputFrame]

## Frames advanced and ticks stepped since `start`.
func get_frame_count() -> int

func get_tick_count() -> int

## Ticks stepped by the last frame, and the most that one frame stepped since `start`.
func get_last_frame_ticks() -> int

func get_max_frame_ticks() -> int

## Whole ticks that were due and not stepped because a frame was longer than the cap allows.
func get_dropped_ticks() -> int
```

**How a frame uses the driver (TD-037 items 9 and 10; task `01-playable-race-loop`).** `advance` adds the
frame time to the accumulator and takes the whole ticks that are due from it:
`floor(accumulator / tick_seconds + TICK_EPSILON)`. It steps at most `max_ticks_per_frame` of them and counts
the rest as dropped: after a stall the race runs late, and its states are those of a race that was never
stalled. What is left in the accumulator is less than one tick; its share of a tick is the interpolation
fraction. For each tick the driver calls the input provider, steps the race, swaps the two kept states and
copies the new state into the older one, publishes the events and emits `tick_completed`. A race that has
ended is not stepped any more, and the fraction is then 1.

The race screen (`RaceScreen`, `scripts/app/race_screen.gd`) owns one driver and one input sampler as child
nodes. A race starts with `start(simulation, config, provider, bus)`; the provider puts the `InputFrame` of
the shown racer at the place of its slot, from the sampler (`RaceInputSampler.write_frame`) in the playable
race and from an `InputScriptPlayer` in the scripted mode. The driver has the process priority -10, so in one
frame it advances first; then `RaceScreen.refresh_view` reads the two states and the fraction and draws the
stand-in racer, the camera (the follow camera since task `01-follow-camera`, which also takes the frame
interval; section 4.19) and the moving proxies between them. The world position of the racer and of
the camera comes from the centreline function of the course (`RaceCourse.centerline_transform`), as the
course visuals do through the world mapping of `RaceCourse`. The screen reads copies and never writes simulation state
(R6): a restart builds a new `RaceSimulation` and calls `start` again, and every node is used again, so the
node count does not grow from race to race. A test or a capture fixture sets `auto_advance` to false and
calls `advance` and `refresh_view` itself, with frame times of its own or one tick per call.
Tests: `tests/app/test_simulation_driver.gd` (synthetic frame intervals and no wall clock: frames of half a
tick step one tick every second frame; a frame of one second steps the cap and drops the rest; the fraction
stays between 0 and 1; the two states are the last two ticks), `tests/app/test_race_screen.gd`.

```gdscript
class_name RaceEventBus
extends RefCounted
## Implemented by task `01-race-simulation`. Hands each confirmed event to its subscribers once, in id order.
## The local authority publishes the events that `RaceSimulation.step` returned; from Phase 05 a client
## session publishes the events that its host sent.

signal event_confirmed(event: RaceEvent)

## The value of `last_event_id()` before the first delivery. Event ids are never negative.
const NO_EVENT: int = -1

## Called by the local authority, or by the client session for an event received from the host.
## A repeated `event_id` is dropped.
func publish(event: RaceEvent) -> void

## The events of one tick, in the order in which the simulation returned them.
func publish_all(events: Array[RaceEvent]) -> void

## The id of the last event that was delivered, or `NO_EVENT`.
func last_event_id() -> int
```

An event is delivered only if its id is above the id of the last delivered event. So a repeated id is dropped,
and so is an event that arrives after a later one: ids are handed out in increasing order (07), and nothing is
delivered out of that order. An event that is not `CONFIRMED` is dropped too. One bus serves a whole match:
the ids of the second race continue those of the first (`RaceSetup.first_event_id`). How a client session
orders events that arrive out of order before it publishes them is Phase 05 work.
Tests: `tests/race/test_race_event_bus.gd`.

### 4.8 Requests and the identity of a skill reward

```gdscript
class_name MatchRequest
extends RefCounted
## Implemented by task `01-sim-core-movement` with the other identifier types; first sent over a transport
## in Phase 05. The envelope of everything a participant asks of the host that is not a per-tick input.

var match_id: int = 0
var race_id: int = 0
var phase_epoch: int = 0
## Chosen by the sender. The host answers a repeated id once.
var request_id: int = 0
var sender_slot: int = 0
var type: StringName = &""
var payload: PackedByteArray = PackedByteArray()


## True if the request names the given match, race and phase. The host rejects every other
## request as stale.
func targets(current_match_id: int, current_race_id: int, current_phase_epoch: int) -> bool

## Appends the request in the canonical byte layout (section 4.11): the fields in the order above.
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false and changes nothing if the bytes end early.
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name SkillActionId
extends RefCounted
## Implemented by task `01-sim-core-movement`; first used by the validator of Phase 02.
## The stable `(race, player, opportunity, action)` identity of 01. A reward is paid at most once per identity.

## Width of each value inside `key()`: 62 bits in all, so a key is never negative.
const RACE_ID_BITS: int = 20
const RACER_SLOT_BITS: int = 2
const OPPORTUNITY_ID_BITS: int = 32
const ACTION_BITS: int = 8
const KEY_BITS: int = RACE_ID_BITS + RACER_SLOT_BITS + OPPORTUNITY_ID_BITS + ACTION_BITS
## The key of an identity with a value outside its range.
const INVALID_KEY: int = -1

var race_id: int = 0
var racer_slot: int = 0
var opportunity_id: int = 0
var action: int = 0


static func create(race: int, slot: int, opportunity: int, action_code: int) -> SkillActionId

## The identity that has the given key, or null if no identity has it.
static func from_key(packed: int) -> SkillActionId

## True if every value is inside the range that its bit width allows, from 0 upward.
func is_valid() -> bool

## One integer that identifies the four values; used as a key of the paid rewards. Two valid
## identities have the same key only if their four values are equal. `INVALID_KEY` if a value
## is outside its range.
func key() -> int
```

### 4.9 Transport (proposed; implemented in Phase 05)

```gdscript
@abstract
class_name NetTransport
extends RefCounted
## Proposed; implemented in Phase 05 (TD-006). One way to move bytes between the host and the other
## participants. Planned implementations: LoopbackTransport and EnetTransport.

## Reliable and ordered; unreliable; unreliable.
enum Channel { CONTROL, INPUT, SNAPSHOT }
enum Status { CLOSED, CONNECTING, CONNECTED }

signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal message_received(peer_id: int, channel: Channel, payload: PackedByteArray)

@abstract func get_status() -> Status

@abstract func is_host() -> bool

@abstract func get_local_peer_id() -> int

## Receives and sends what is pending and emits the signals above. The caller passes the time in microseconds:
## the transport never reads a clock, so a test can script delay, loss and jitter.
@abstract func poll(now_usec: int) -> void

## `peer_id` 0 addresses every connected participant.
@abstract func send(peer_id: int, channel: Channel, payload: PackedByteArray) -> Error

@abstract func disconnect_peer(peer_id: int) -> void

@abstract func close() -> void
```

- How a transport is opened (in memory, on a port and address, through a platform lobby) differs for each
  implementation and is not part of the interface.
- `EnetTransport` is planned on `ENetMultiplayerPeer`, used through the `MultiplayerPeer` and `PacketPeer`
  methods with a manual `poll` (TD-006; API). Only the presence of these classes is verified; no connection has
  been made (A-007).
- A Steam adapter would be a third implementation. It is **blocked**: no binding is installed, so nothing about
  it is described (KI-005).

### 4.10 What these interfaces leave open

| Open point | Decided by |
|---|---|
| The tick rate (60 proposed; 120 the alternative) | Phase 01, by measurement (TD-002) |
| The moment of tick 0, and the host clock for phase deadlines | **Tick 0: decided by task `01-race-simulation` (TD-033).** Tick 0 is the first tick of the countdown; the first racing tick has the number `seconds_to_ticks(countdown_seconds)` (section 4.1). **Open for Phase 05:** the start of the countdown on a shared future tick, the finish grace, and the host clock for phase deadlines |
| The semantics of `JUMP` and `JUMP_CONTEXT` under the priority list of 01 | **Phase 01: decided by task `01-sim-core-movement` (TD-028 item 3).** `JUMP` and `JUMP_CONTEXT` both start a normal jump, and both in one tick give one jump. **Phase 02: decided by task `02-trick-landing` (TD-050 item 4).** On the ground `JUMP_CONTEXT` stays the normal jump of Phase 01. In the air after a marked launch (an open `LaunchState`) a `JUMP_CONTEXT` press goes, before the movement of its tick, first to a valid pre-landing technique (the landing window of the launch: the last `seconds_to_ticks(0.15)` ticks up to the predicted contact, not yet used), then to a valid trick window (`seconds_to_ticks(0.30)` ticks from the trick offset after the take-off, not yet used); the first window that takes the press uses it, and a taken press does not reach the movement, so it buffers no jump: one press is used by one action at most (01 "Inputs": "only consume one action per press"). A press that neither window takes (outside both, or in a window already used) is judged `outside_window` or `duplicate` and goes on to the movement unchanged, where in the air it is an ordinary buffered jump press of Phase 01. The grind hop of 01 (Phase 03) and the card-based additional jump (Phase 06) do not exist yet and are not part of the list; their phases put them into it at the places that 01 gives them. `JUMP` (W) never tricks and never lands: the windows read the `JUMP_CONTEXT` bit alone (section 4.25; `docs/FLOW_SYSTEM.md` section 16.4) |
| The fields of FLOW, rails and modules in `RacerState` | **FLOW: decided by task `02-flow-meter-boost` (TD-047):** the component `RacerState.flow` (sections 4.4 and 4.22). **Powerstep: decided by task `02-powerstep-chain` (TD-049):** the `PowerstepState` of `FlowComponent.powerstep` and the Powerstep flag of each skill attempt (sections 4.22 to 4.24). **The launch: decided by task `02-trick-landing` (TD-050):** the `LaunchState` of `RacerState.launch` (sections 4.4 and 4.25). **Open:** the rail fields (Phase 03), the module fields (Phase 06) |
| The fields that `RacerState` holds beside its `MotionState`, and the blocks of `RaceState`, `RaceSetup` and `RaceSimulation` | **Decided by task `01-race-simulation` (TD-033):** sections 4.4, 4.6 and 4.17 |
| The values that collision and recovery append to `MotionState.Mode` and to the events of `MovementIntegrator` | **Decided by task `01-collision-recovery` (TD-031).** `Mode.RECOVERING`; the enum `MotionState.Recovery`; the events `HIT_MINOR`, `HIT_MAJOR`, `FELL`, `RECOVERY_ENDED` and `PROTECTION_ENDED` (sections 4.12 and 4.14). **Open for later phases:** the values of rails, breakables and attacks |
| The format of a network snapshot (the canonical bytes, or a reduced message built from them) | Phase 05 |
| Range checks on a restored `MotionState`. Today `read_from` rejects bytes that end early, a mode that does not exist and a recovery that does not exist, and accepts every other value: a lane outside the track, a negative counter, a number that is not finite, a proxy id that no proxy has | Phase 05, with the snapshot format: a client restores only what its host sent; whether that is checked further is decided there |
| What a racer below the surface does | **Decided by task `01-collision-recovery` (TD-031 item 6).** On a course (`step_on_course`) a racer in the air that has come down to the surface where there is no ground, or is below it, and has no coyote time left has fallen: it is placed at a recovery anchor in that tick (section 4.14). In free movement (`step`) there are no anchors: it keeps falling, and it does not land on ground that it reaches from below |
| How a hit, a fall and the end of a recovery become race events, which anchors a racer may use (the checkpoint rule of TD-005), and the validation of a course (ids, anchors, no proxy between a gap and the anchor that serves it) | **Decided by task `01-race-simulation` (TD-033).** The events `hit`, `fell` and `recovered` (section 4.16); a racer may use the anchors that do not lie beyond the gate that ends its stage; `RaceCourse.problems()` and `HazardField.problems()` refuse a course at set-up |
| A state remembers one spent proxy. A racer that falls into a gap, is then hit by another proxy between its anchor and that gap, and reaches the gap again falls again (KI-042) | **Decided by task `01-race-simulation`:** `RaceCourse.problems()` refuses a course with a proxy between a gap and the anchor that serves it, so no race is set up on one (section 4.16). The state still remembers one spent proxy |
| The values of `RaceEvent.type` (the event catalogue of 07 as data) | **Phase 01: the seven types of `RaceEvents` (section 4.16), task `01-race-simulation`.** **Phase 02: task `02-flow-meter-boost` appended the eight FLOW types after them (TD-047), task `02-perfect-dodge-slide` `perfect_action` (TD-048) and task `02-powerstep-chain` the five Powerstep types `skid_started`, `powerstep_qualified`, `powerstep_cashout`, `chain_expired` and `mini_turbo_ended` (TD-049), task `02-trick-landing` `skill_missed` and `landing_penalty` (TD-050): 23 types.** Later tasks append theirs; Phase 09 completes the catalogue of 07 |
| Range checks on a restored `RaceState`. `RaceSimulation.restore` checks the version, the match, the race, the countdown, the racers and their slots, the stage of each racer, the ranking, the phase against the tick, and the signs of the tick and of the event id; since task `02-flow-meter-boost` also every FLOW state (`FlowComponent.read_from` refuses each state that the economy cannot reach; `restore` refuses a meter above the maximum and a paid key of another race or racer, TD-047). It accepts every other value: a progress outside 0 to 1, a finish tick in the future, a `MotionState` as the row above describes | Phase 05, with the snapshot format |
| The finish order of racers whose crossing fractions differ only by rounding (racers at the same speed that took the same number of hits finish in one tick at positions that agree to many digits) | Open. The rule (tick, fraction, slot) is deterministic on one machine and is what TD-005 decides; whether fractions are compared with a tolerance is for Phase 05 or 06 to decide with the results screen |

### 4.11 Canonical bytes, hash and random streams

Decision: TD-029. All four classes live in `scripts/core`.

```gdscript
class_name CanonicalWriter
extends RefCounted
## Implemented by task `01-sim-core-movement`. Writes values in the canonical byte layout: fixed width,
## little-endian, in the order of the calls. Equal sequences of values give equal bytes.

## One byte: 0 or 1.
func write_bool(value: bool) -> void

## One byte, 0 to 255.
func write_u8(value: int) -> void

## Four bytes, two's complement, for lengths and counts. A field of type `int` is written with `write_s64`.
func write_s32(value: int) -> void

## Eight bytes, two's complement.
func write_s64(value: int) -> void

## Eight bytes, IEEE 754 binary64. The bit pattern is kept as it is.
func write_f64(value: float) -> void

## The number of bytes as `write_s32`, then the bytes.
func write_bytes(value: PackedByteArray) -> void

## UTF-8, written like `write_bytes`.
func write_string(value: String) -> void

func size() -> int

## A copy of the bytes written so far.
func to_bytes() -> PackedByteArray
```

```gdscript
class_name CanonicalReader
extends RefCounted
## Implemented by task `01-sim-core-movement`. Reads what `CanonicalWriter` wrote, with bounds checks. A read
## past the end, a length that does not fit, a flag byte other than 0 or 1 and a text that the writer could not
## have written set the error flag and give a zero value, without an engine error; every later read fails too.
## The caller checks `has_error()` once.

func _init(bytes: PackedByteArray) -> void

func read_bool() -> bool

func read_u8() -> int

func read_s32() -> int

func read_s64() -> int

func read_f64() -> float

func read_bytes() -> PackedByteArray

## A text is read only from the one byte form that `write_string` gives it (`is_canonical_text`).
func read_string() -> String

## True once any read has failed.
func has_error() -> bool

## Bytes that have not been read yet.
func remaining() -> int

## True if every byte has been read and no read has failed.
func is_at_end() -> bool

## True if the bytes are the byte form of a text: well-formed UTF-8 (shortest forms only, no surrogate, nothing
## above U+10FFFF), without a NUL byte and without a byte order mark at the start.
static func is_canonical_text(bytes: PackedByteArray) -> bool
```

```gdscript
class_name SimHash
extends RefCounted
## Implemented by task `01-sim-core-movement`. The project-owned integer hash (TD-003): FNV-1a 64 over the
## bytes, then the finalizer of splitmix64, computed on 32-bit limbs. No engine hash function is used.

const MASK_16: int = 0xFFFF
const MASK_31: int = 0x7FFFFFFF
const MASK_32: int = 0xFFFFFFFF
## FNV-1a 64 offset basis 0xCBF29CE484222325, as two limbs.
const FNV_OFFSET_HIGH: int = 0xCBF29CE4
const FNV_OFFSET_LOW: int = 0x84222325
## The FNV-1a 64 prime 0x100000001B3 is 2^40 plus this value.
const FNV_PRIME_LOW: int = 0x1B3
## The two multipliers of the splitmix64 finalizer, as limbs.
const MIX_A_HIGH: int = 0xBF58476D
const MIX_A_LOW: int = 0x1CE4E5B9
const MIX_B_HIGH: int = 0x94D049BB
const MIX_B_LOW: int = 0x133111EB


## The hash of the bytes: 0 to 2^63 - 1. Equal bytes give equal hashes on every run.
static func hash_bytes(bytes: PackedByteArray) -> int

## Sixteen hexadecimal digits of a hash.
static func to_hex(hash_value: int) -> String

## The plain FNV-1a 64 of the bytes as sixteen hexadecimal digits, for the published test vectors.
static func fnv1a64_hex(bytes: PackedByteArray) -> String

## The splitmix64 finalizer of `high * 2^32 + low` as sixteen hexadecimal digits, for the same reason.
static func mix64_hex(high: int, low: int) -> String

## The low 32 bits of the product of two values below 2^32.
static func mul32_low(a: int, b: int) -> int

## The high 32 bits of the 64-bit product of two values below 2^32.
static func mul32_high(a: int, b: int) -> int
```

```gdscript
class_name RandomStreams
extends RefCounted
## Implemented by task `01-sim-core-movement`. Seeded random streams (TD-003). Simulation and generation code
## makes its generators here and nowhere else; the architecture suite fails on any other.

## The seed of one stream, 0 to 2^63 - 1: the hash of the canonical bytes of the three values.
static func derive_seed(match_seed: int, race_index: int, stream_name: StringName) -> int

## A generator whose `seed` is set explicitly. Its `state` can be stored and restored.
static func create_stream(match_seed: int, race_index: int,
		stream_name: StringName) -> RandomNumberGenerator
```

Every state and message type has `write_to(writer)` and `read_from(reader) -> bool` and follows the rules of
TD-029 item 2: fields in the order of their declaration, every `int` as `write_s64`, every `float` as
`write_f64`, an enum as `write_u8`, a flag as `write_bool`, a count as `write_s32`. `MotionState` adds
`to_bytes()` and `state_hash()`; `RaceSimulation.snapshot()` and `state_hash()` (section 4.6) will be built from
the same parts.

### 4.12 Movement

Decisions: TD-028 for the free movement, TD-031 for what collision and recovery add to these classes (the
tunables and tick counts of the recoveries, the recovery fields of the state, the events and
`step_on_course`). All five classes live in `scripts/movement` and refer to `scripts/core` only (R12). The
classes of the proxies and of the report are in section 4.14.

```gdscript
class_name MovementConfig
extends Resource
## Implemented by task `01-sim-core-movement`; the recovery tunables by task `01-collision-recovery`.
## Tunables of the movement of one racer (TD-007).
## Data: resources/movement/movement_config.tres. Durations are in seconds and lengths in metres.

## Largest cap of queued lane shifts that the motion state can hold.
const QUEUED_LANE_SHIFTS_LIMIT: int = 8

## Export group "Pack values": 01 "Baseline movement"; the lane count is MASTER 6.
@export var base_speed_mps: float = 12.0
@export var speed_cap_mps: float = 18.0
@export var lane_width_m: float = 2.2
@export var lane_change_seconds: float = 0.16
@export var jump_apex_m: float = 1.5
@export var slide_seconds: float = 0.7
@export var jump_buffer_seconds: float = 0.10
@export var coyote_seconds: float = 0.08
@export var lane_count: int = 5
## Minor hit: a short stumble in which no action starts.
@export var minor_recovery_seconds: float = 0.35
## Major hit: the crash before the safe placement.
@export var major_recovery_seconds: float = 1.2
## Fall: the wait at the recovery anchor.
@export var fall_recovery_seconds: float = 1.5
## Protection after a recovery; it lasts longer while the racer overlaps a proxy.
@export var recovery_protection_seconds: float = 0.75

## Export group "Plan values, not pack values": TD-028 item 9, and TD-031 item 9 for the last one.
@export var max_queued_lane_shifts: int = 1
@export var jump_air_seconds: float = 0.6
@export var acceleration_ease_rate: float = 4.0
@export var min_acceleration_mps2: float = 3.0
@export var slide_buffer_seconds: float = 0.10
@export var racer_width_m: float = 0.6
@export var racer_length_m: float = 0.6
@export var standing_height_m: float = 1.8
@export var sliding_height_m: float = 0.7
## Momentum loss of a minor hit: the share of the forward speed that the racer keeps.
@export var minor_hit_speed_factor: float = 0.5


## Reasons why these values cannot run a race. Empty when they can.
func problems() -> PackedStringArray
```

```gdscript
class_name MovementParams
extends RefCounted
## Implemented by task `01-sim-core-movement`; the recovery values by task `01-collision-recovery`. The
## tunables of `MovementConfig` converted once for one tick rate (TD-002 item 5, TD-007). A race builds one
## at set-up and nothing writes to it afterwards. Its tick counts are the effective values that a debug
## read-out shows.

var ticks_per_second: int = 0
var tick_seconds: float = 0.0

## Whole ticks: nearest tick, at least one (`SimulationConfig.seconds_to_ticks`).
var lane_change_ticks: int = 0
var slide_ticks: int = 0
var jump_buffer_ticks: int = 0
var slide_buffer_ticks: int = 0
var coyote_ticks: int = 0
var jump_air_ticks: int = 0
## Ticks of the three recoveries, and of the protection after a recovery.
var minor_recovery_ticks: int = 0
var major_recovery_ticks: int = 0
var fall_recovery_ticks: int = 0
var protection_ticks: int = 0

## Metres per second.
var base_speed: float = 0.0
var speed_cap: float = 0.0
## Share of the gap to the target speed that one tick closes.
var ease_fraction: float = 0.0
## Smallest change of the forward speed in one tick while a gap remains.
var min_speed_step: float = 0.0

## Vertical speed at the start of a jump, and gravity in metres per second squared.
var jump_speed: float = 0.0
var gravity: float = 0.0
## What gravity takes from the vertical speed, and from the height, in one tick.
var gravity_speed_step: float = 0.0
var gravity_height_step: float = 0.0

var lane_count: int = 0
var lane_width: float = 0.0
var max_queued_lane_shifts: int = 0

var racer_width: float = 0.0
var racer_length: float = 0.0
var standing_height: float = 0.0
var sliding_height: float = 0.0

## Share of the forward speed that a racer keeps after a minor hit, 0 to 1.
var minor_hit_speed_factor: float = 0.0


func _init(config: MovementConfig, simulation: SimulationConfig) -> void

## True if the lane exists. Lanes are numbered from 0 on the left.
func is_lane(lane: int) -> bool

## Metres from the centreline to the centre of the lane; positive is to the right.
func lane_center(lane: int) -> float

## The lane whose centre is nearest to a lateral position; halfway between two lanes, the one
## on the right.
func nearest_lane(lateral: float) -> int

## The middle lane; with an even number of lanes, the one left of the centreline.
func middle_lane() -> int

## Height of the racer volume above the track-local position of the racer.
func body_height(low_profile: bool) -> float
```

```gdscript
class_name MotionState
extends RefCounted
## Implemented by task `01-sim-core-movement`; `RECOVERING`, `Recovery` and the fields from `recovery` on by
## task `01-collision-recovery`. Authoritative motion state of one racer after one tick: the motion fields
## that section 4.4 proposed for `RacerState`. Every field is part of the canonical bytes.

## Later tasks append values. A value is never renumbered: the canonical bytes hold it.
## `RECOVERING`: the racer waits on the ground and does not move (a crash, or the wait at a
## recovery anchor after a fall). `GRINDING` (task `03-rail-grinding`, TD-058): the racer rides a rail, the
## one that its `GrindState` names (section 4.27).
enum Mode { GROUNDED, AIRBORNE, SLIDING, RECOVERING, GRINDING }
## The recovery that is running (section 4.14). Appended to, never renumbered, like `Mode`.
enum Recovery { NONE, MINOR, MAJOR, FALL }

const MODE_COUNT: int = 5
const RECOVERY_COUNT: int = 4
## The value of a proxy id field that names no proxy.
const NO_PROXY: int = -1
## Size of the canonical bytes of one state.
const BYTE_SIZE: int = 163

## Track-local position (TD-005): route, metres along its centreline, metres from it (positive
## to the right), metres above its surface.
var route_id: int = 0
var s: float = 0.0
var lateral: float = 0.0
var height: float = 0.0
## Metres per second along the route, and vertically.
var forward_speed: float = 0.0
var vertical_speed: float = 0.0
var mode: Mode = Mode.GROUNDED
## True while the racer volume has its sliding height.
var low_profile: bool = false
## A lane change has start, target and progress (01). `lane_to` equals `lane_from` when none is running.
var lane_from: int = 0
var lane_to: int = 0
var lane_change_ticks_done: int = 0
## Lane shifts that wait for the running change. Bit i of `queued_shift_bits` is the direction
## of the i-th waiting shift: 1 is to the right.
var queued_shift_count: int = 0
var queued_shift_bits: int = 0
## Ticks, the current one included, in which a kept jump press or slide press can still act.
var jump_buffer_ticks_left: int = 0
var slide_buffer_ticks_left: int = 0
## Coming ticks in which a racer that has run off the ground can still jump.
var coyote_ticks_left: int = 0
## Ticks that the running slide still moves in low profile.
var slide_ticks_left: int = 0
## The recovery that is running, and the coming ticks that it still lasts. No action starts
## while it runs.
var recovery: Recovery = Recovery.NONE
var recovery_ticks_left: int = 0
## Coming ticks of protection after a recovery. No proxy affects a racer that is in a recovery
## or protected.
var protection_ticks_left: int = 0
## The proxy of the last hit or fall of this racer, or `NO_PROXY`. It does not affect this
## racer again until another proxy has caused a recovery.
var spent_proxy_id: int = NO_PROXY
## Where the racer lost the ground under it: the gap proxy, and the position along the route
## that a recovery anchor must not lie ahead of. Read when the fall is declared.
var ground_lost_proxy_id: int = NO_PROXY
var ground_lost_s: float = 0.0


## Puts the racer at rest on the ground at the start of its route, in the given lane.
func reset_to_lane(lane: int, lane_lateral: float) -> void

func is_changing_lane() -> bool

## True while no proxy affects the racer: in a recovery, and in the protection after it.
func is_protected() -> bool

func copy_from(other: MotionState) -> void

## Appends the state in the canonical byte layout: the fields in the order above; `mode` and
## `recovery` as `write_u8`.
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false and changes nothing if the bytes end early
## or hold a mode or a recovery that does not exist.
func read_from(reader: CanonicalReader) -> bool

## The canonical bytes of this state alone: equal states give equal bytes.
func to_bytes() -> PackedByteArray

## Project-owned hash of the canonical bytes (`SimHash`).
func state_hash() -> int
```

```gdscript
class_name GroundProfile
extends RefCounted
## Implemented by task `01-sim-core-movement`. Where a route has a surface to run on, for the free movement
## (`MovementIntegrator.step`). This base class is an unbroken surface; a test extends it to end the ground.
## The integrator asks it once per racer and tick with a track-local position, and it answers from that
## position alone. On a course the missing ground is data: the proxies with the tag `gap` (section 4.14).
## Since task `02-trick-landing` (TD-050) it also holds the ramps of the marked launches; outside the span
## from `ramps_from_s` to `ramps_to_s` the surface is flat at height 0 and the integrator asks nothing.

## The least start and the greatest lip of the ramps; `INF` and `-INF` without a ramp. Set by `set_ramps`.
var ramps_from_s: float = INF
var ramps_to_s: float = -INF

func has_ground(_route_id: int, _s: float, _lateral: float) -> bool

## Gives the profile its ramps: a copy of the list, in its order; null entries are left out.
func set_ramps(ramps: Array[LaunchRamp]) -> void

## A copy of the list of the ramps.
func get_ramps() -> Array[LaunchRamp]

## The first ramp on which a racer at `s` on route `route_id`, nearest to `lane`, stands, or null.
func ramp_under(route_id: int, s: float, lane: int) -> LaunchRamp
```

```gdscript
class_name LaunchRamp
extends Resource
## Implemented by task `02-trick-landing` (TD-050). The ramp of one marked launch: across its lanes the surface
## rises in a straight line from the route surface at `start_s` to `lip_height_m` at the lip `lip_s`; beyond
## the lip the ground drops back to the route surface. A racer that runs over the lip on the ground takes off
## with `launch_speed_mps` upward (`MovementIntegrator.LAUNCHED`); a jump that starts on the ramp is an
## ordinary jump. Data: `LaunchOpportunity.ramp` in the opportunity set of a course.

## Stable id, unique in the course: the opportunity id of the trick of the launch.
@export var id: int = 0
@export var route_id: int = 0
## The lanes that the ramp spans: a racer is on it while the lane nearest to its centre is one of them.
@export var lanes: PackedInt32Array = PackedInt32Array()
@export var start_s: float = 0.0
@export var lip_s: float = 0.0
@export var lip_height_m: float = 0.0
@export var launch_speed_mps: float = 0.0

## True if a racer at `s` on route `on_route`, nearest to `lane`, stands on the ramp: from its start up to
## its lip, the lip not included.
func covers(on_route: int, s: float, lane: int) -> bool

## Height of the ramp surface at `s` above the route surface: 0 at the start, `lip_height_m` at the lip.
func surface_height(s: float) -> float

## Reasons why a race cannot use the ramp on a course with this many lanes. Empty when it can.
func problems(lane_count: int) -> PackedStringArray
```

```gdscript
class_name MovementIntegrator
extends RefCounted
## Implemented by task `01-sim-core-movement`; the five events from `HIT_MINOR` on and `step_on_course` by
## task `01-collision-recovery`. Moves one racer by one tick in track-local coordinates: automatic forward
## motion, lane changes, jump and slide, and on a course the swept collision against its proxies with the
## three recoveries (section 4.14). No node, no clock, no physics engine and no random source: equal state,
## input, multiplier, tick and proxies give equal results. A step reads the state of one racer only, so
## racers never block each other.

## What happened in a tick. A step returns a combination of these bits.
const JUMP_STARTED: int = 1 << 0
const LANDED: int = 1 << 1
const LEFT_GROUND: int = 1 << 2
const SLIDE_STARTED: int = 1 << 3
const SLIDE_ENDED: int = 1 << 4
const LANE_CHANGE_STARTED: int = 1 << 5
const LANE_CHANGE_COMPLETED: int = 1 << 6
## The racer volume met a solid proxy: a minor hit (stumble) or a major one (crash).
const HIT_MINOR: int = 1 << 7
const HIT_MAJOR: int = 1 << 8
## The racer fell where the course has no ground, and was placed at a recovery anchor.
const FELL: int = 1 << 9
## The recovery ran out in this tick; the protection after it starts.
const RECOVERY_ENDED: int = 1 << 10
## The protection ended in this tick: the racer overlaps no proxy.
const PROTECTION_ENDED: int = 1 << 11
## The racer ran over the lip of a ramp on the ground and took off in this tick (task `02-trick-landing`,
## TD-050).
const LAUNCHED: int = 1 << 12
## Added by task `03-route-graph` (TD-057, section 4.26): the racer crossed a connector and is on another
## route.
const ROUTE_CHANGED: int = 1 << 13
## Added by task `03-rail-grinding` (TD-058, section 4.27). The racer snapped on to a rail.
const GRIND_STARTED: int = 1 << 14
## It left its rail at the designated end.
const GRIND_ENDED: int = 1 << 15
## It left its rail by a grind hop.
const GRIND_HOPPED: int = 1 << 16
## A lane press inside the window of a marked transfer started the move to the neighbouring rail.
const TRANSFER_STARTED: int = 1 << 17
## The lane change of a transfer completed: the racer is on the neighbouring rail.
const GRIND_TRANSFERRED: int = 1 << 18
## The hit of this tick knocked the racer off its rail (with `HIT_MINOR` or `HIT_MAJOR`).
const GRIND_LOST: int = 1 << 19
## A lane press towards a transfer of the rail came outside its window, and did nothing.
const TRANSFER_MISSED: int = 1 << 20

## A numerical tolerance in metres, not a tunable: a descending racer this close to the surface
## has landed.
const LANDING_TOLERANCE: float = 0.000000001
## A numerical tolerance in metres, not a tunable: for the safe placement after a crash, a proxy that is
## nearer than this to the racer volume along the route touches it (section 4.14).
const PLACEMENT_TOLERANCE: float = 0.000000001


## `network`: the routes and connectors of the course (task `03-route-graph`), or null for one route with
## the lanes of the tunables, the movement of Phase 01 and 02 to the bit. `rails`: the rails of the course
## (task `03-rail-grinding`), or null for a course without a rail, the movement before to the bit.
func _init(params: MovementParams, network: RouteNetwork = null,
		rails: RailField = null) -> void

func get_params() -> MovementParams

func get_network() -> RouteNetwork

func get_rails() -> RailField

## Advances `state` by exactly one tick of free movement: no proxies, and a racer that runs off the ground
## of `ground` falls without end. `speed_multiplier` is the strongest active speed multiplier (01): 1.0 is
## the base speed; the effective speed never exceeds the speed cap, and a multiplier that is negative or
## not a number counts as zero. Returns the events of the tick.
func step(state: MotionState, input: InputFrame, speed_multiplier: float,
		ground: GroundProfile) -> int

## Advances `state` by exactly one tick on a course: the movement of `step`, with the racer volume swept
## against the proxies of `hazards` over the whole movement of tick `tick`. The course has ground
## everywhere except inside its gap proxies. A hit starts a minor or a major recovery; a racer that falls
## is placed at the last anchor of `anchors` that does not lie ahead of the place where it lost the
## ground. `report`, if given, is cleared and then filled with the proxy, the contact and the anchor of
## this tick. `ground`, if given (task `02-trick-landing`), holds the ramps of the marked launches of the
## course; its `has_ground` is not asked. `grind`, if given (task `03-rail-grinding`), is the grind of this
## racer: with it and the rails of the integrator the racer snaps on to rails and rides them (section 4.27);
## without it no rail exists for the racer. Returns the events of the tick.
func step_on_course(state: MotionState, input: InputFrame, speed_multiplier: float, tick: int,
		hazards: HazardField, anchors: Array[RecoveryAnchor], report: StepReport,
		ground: GroundProfile = null, grind: GrindState = null) -> int
```

**One tick of `MovementIntegrator`,** in this order (TD-028 item 2; TD-031 item 3 for what a course adds).
Presses are applied before the racer moves, so an action starts in the tick whose `InputFrame` holds its
press. `step` and `step_on_course` run the same code; the parts marked "on a course" need the proxies.

| Step | What happens |
|---|---|
| A | A slide whose `slide_ticks_left` is 0 ends: `GROUNDED`, low profile off, `SLIDE_ENDED` |
| B | Presses are latched from `input.pressed`; `held` is not read. `LANE_LEFT` with `LANE_RIGHT` cancel. `JUMP` or `JUMP_CONTEXT` sets `jump_buffer_ticks_left` to the jump buffer plus one, `SLIDE` sets `slide_buffer_ticks_left` to the slide buffer plus one: the value counts the ticks, this one included, in which the press can act |
| C | Actions start by the table below: lane press, then jump, then slide. No action starts while a recovery runs (`recovery_ticks_left` above 0). Then `coyote_ticks_left` ages by one |
| D | Movement; a racer in the mode `RECOVERING` does not move. Speed: the target is the base speed times the multiplier, at most the cap (a multiplier that is negative or not a number counts as zero); eased approach to the target, never past it, clamped to the cap; `s` grows by the mean of the old and new speed times the tick. Lane: `lane_change_ticks_done` grows by one and `lateral` is computed from the two lane centres; a change that has made its ticks completes, and a queued shift starts at once and moves from the next tick. Air: `height` and `vertical_speed` take the exact sample of the parabola. Slide: `slide_ticks_left` falls by one. **On a course,** if the racer is not protected: its volume (low for exactly the ticks of a slide, as fixed after step C) is swept from its position before the move to its position after it against every solid proxy; the earliest contact is a hit, and the minor or the major recovery starts (section 4.14) |
| E | Transitions (none for a racer that `RECOVERING` holds in place). `LANE_CHANGE_COMPLETED` and the `LANE_CHANGE_STARTED` of a queued shift are returned, unless a hit of this tick cut the change short. An airborne racer that descends onto ground lands (`LANDED`), and a kept jump press jumps in that same tick (`LANDED` with `JUMP_STARTED`) unless a recovery runs. A racer on the ground whose new position has no ground becomes `AIRBORNE` with `coyote_ticks_left` set (`LEFT_GROUND`); a slide ends there. **On a course** the ground is missing inside the footprint of a gap proxy, unless the racer is protected or the gap is its spent proxy; a racer in the air that has come down to the surface where there is no ground, or is below it, with no coyote time left has fallen (`FELL`) and is placed at a recovery anchor |
| F | `jump_buffer_ticks_left` and `slide_buffer_ticks_left` age by one. Then, unless a recovery started in this tick: a running recovery loses one tick and ends at 0 (`RECOVERY_ENDED`; the protection starts); otherwise a running protection loses one tick and ends at 0 (`PROTECTION_ENDED`), or stays at 1 while the racer overlaps a proxy |

**Which motion state accepts which action** (TD-028 item 4; tested by `tests/movement/test_press_semantics.gd`;
the recovery rows by TD-031 item 7, tested by `tests/movement/test_recovery.gd`):

| Motion state | Lane press | Jump press | Slide press |
|---|---|---|---|
| `GROUNDED` | Starts a change, or is queued behind the running one (one queued shift) | Jumps in this tick | Slides in this tick |
| `AIRBORNE` | The same: airborne lane changes are permitted | Within coyote time: jumps in this tick. Otherwise kept for the jump buffer and used on the landing tick | Kept for the slide buffer; the slide starts in the first tick that begins on the ground |
| `SLIDING` | The same | Ends the slide and jumps in this tick | Kept for the slide buffer; a new slide starts if the running one ends in time |
| Any mode while a recovery runs (a stumble keeps its mode; a crash and a fall hold the racer in `RECOVERING`) | Dropped | Kept for the jump buffer; it acts only if the buffer outlasts the recovery | Kept for the slide buffer, in the same way |

A lane press is never kept: one that can neither start nor be queued (no such lane, queue at its cap) is
dropped in its tick. With the tick counts B (jump buffer), C (coyote time), S (slide), L (lane change) and N
(air time) of `MovementParams`: a jump pressed on the ground in tick p lands in tick p + N - 1; a press in tick
q in the air jumps on the landing tick T if and only if T - q is at most B; after the ground ended in tick G a
press in tick q jumps if and only if q - G is at most C; a slide started in tick p holds the low profile for
the S states after ticks p to p + S - 1; a lane change pressed in tick p completes in tick p + L - 1 and a
queued one in tick p + 2L - 1.

### 4.13 Refinements of the proposed interfaces by task `01-sim-core-movement`

Each is recorded in the block it concerns; none touches a decision of the technical plan.

| Proposed on 2026-12-22 | Implemented | Why |
|---|---|---|
| `SimulationConfig` with `seconds_to_ticks` | Adds `tick_seconds()`, `ticks_to_seconds()`, `problems()` | The integrator needs the tick length; set-up code needs to reject values that cannot run |
| `InputFrame` with eight bits and three fields | Adds `ALL_ACTIONS`, `create()`, `has_pressed()`, `is_held()`. `JUMP_CONTEXT` starts a normal jump in Phase 01 | Convenience for input code and tests; section 4.10 |
| `RacerState` holds the motion fields and `enum Motion` | The motion fields are `MotionState` in `scripts/movement`, with `enum Mode` (three values so far) and with the fields `low_profile`, `queued_shift_count`, `queued_shift_bits`, `jump_buffer_ticks_left`, `slide_buffer_ticks_left`, `coyote_ticks_left`, `slide_ticks_left` | Layer rule R12; the queue, the buffers and the timers are state that a snapshot must hold |
| `RaceEvent` with thirteen fields | Adds `VALIDITY_COUNT`, `VISIBILITY_COUNT`, `MAX_CONTEXT_TAGS`, `write_to()`, `read_from()` | Canonical bytes; a reader must reject a value that no field can have |
| `MatchRequest` with seven fields | Adds `targets()`, `write_to()`, `read_from()` | The stale-request rule of 04; canonical bytes |
| `SkillActionId.key() -> int` | `key()` packs the four values into 62 bits; adds the bit-width constants, `INVALID_KEY`, `create()`, `from_key()`, `is_valid()` | A key must be unique for valid values and never negative |
| "canonical byte layout", "project-owned integer hash", "seeded random streams" (sections 1.2 and 4.6, TD-003) | `CanonicalWriter`, `CanonicalReader`, `SimHash`, `RandomStreams` (section 4.11) | TD-029 |
| "the kinematic integrator" and `MovementConfig` (sections 1.2 and 2.2) | `MovementConfig`, `MovementParams`, `MotionState`, `GroundProfile`, `MovementIntegrator` (section 4.12) | TD-028 |

### 4.14 Collision and recovery

Decisions: TD-004 (the swept test against authored proxies; Jolt is not used, R8), TD-031 (the rules below)
and TD-032 (the cross-check of the sweep against hand-computed cases). The five classes live in
`scripts/movement` and refer to `scripts/core` only (R12). No class is a node and none reads a clock. Data:
`resources/obstacles/` holds one shape per kind of hazard; a course places copies of them
(`CollisionProxy.placed`).

```gdscript
class_name ProxySchedule
extends Resource
## Implemented by task `01-collision-recovery`. The linear motion of a moving collision proxy: from
## `start_seconds` on, the box moves in a straight line by the three `delta` values within `travel_seconds`,
## and then stays there or, with `returns`, moves back and forth for the rest of the race. The position is a
## pure function of the race tick. A race converts the seconds once for its tick rate, so the start and every
## turning point lie on a tick and the motion inside one tick is a straight line.

## Race time at which the motion starts.
@export var start_seconds: float = 0.0
## Time of one way from the authored box to the displaced box.
@export var travel_seconds: float = 1.0
## Displacement after one way: metres along the route, to the right, and upwards.
@export var delta_s: float = 0.0
@export var delta_lateral: float = 0.0
@export var delta_height: float = 0.0
## False: the box stays displaced. True: it moves back and forth without end.
@export var returns: bool = false


## Reasons why this schedule cannot run. Empty when it can.
func problems() -> PackedStringArray

## The tick at which the motion starts: the nearest tick, which may be tick 0.
func start_tick(simulation: SimulationConfig) -> int

## Ticks of one way: the nearest tick, at least one.
func travel_ticks(simulation: SimulationConfig) -> int

## The share of the displacement that the box has at the start of `tick`, 0 to 1. It is computed from the
## tick alone and never accumulated.
static func fraction_at(tick: int, first_tick: int, way_ticks: int, moves_back: bool) -> float
```

```gdscript
class_name CollisionProxy
extends Resource
## Implemented by task `01-collision-recovery`. One authored collision proxy (TD-004): a box in the
## track-local space of one route, a stable id, tags that say what the box is, and for a moving proxy a
## linear schedule. Collision is decided against these boxes and never against what the presentation draws
## (09 tier A). Data: resources/obstacles/.

const TAG_BLOCKS: StringName = &"blocks"
const TAG_LOW: StringName = &"low"
const TAG_OVERHEAD: StringName = &"overhead"
const TAG_GAP: StringName = &"gap"
const TAG_MAJOR: StringName = &"major"
## The tags that say what a proxy is. A proxy has exactly one of them.
const KIND_TAGS: Array[StringName] = [TAG_BLOCKS, TAG_LOW, TAG_OVERHEAD, TAG_GAP]
## Every tag that the collision of Phase 01 knows. A later phase appends its own.
const KNOWN_TAGS: Array[StringName] = [TAG_BLOCKS, TAG_LOW, TAG_OVERHEAD, TAG_GAP, TAG_MAJOR]

## Stable id: it names this proxy in the state of a racer, in reports and in race events, and no two
## proxies of a course share it.
@export var id: int = 0
## The route in whose track-local space the box lies (TD-005).
@export var route_id: int = 0
## Range along the centreline of the route, in metres.
@export var s_min: float = 0.0
@export var s_max: float = 0.0
## Range across the route, in metres from the centreline; positive is to the right.
@export var lateral_min: float = 0.0
@export var lateral_max: float = 0.0
## Range above the surface of the route, in metres. A gap does not use it.
@export var height_min: float = 0.0
@export var height_max: float = 0.0
@export var tags: Array[StringName] = []
## The motion of a moving proxy; null for a proxy that stays where it was authored.
@export var schedule: ProxySchedule = null


func has_tag(tag: StringName) -> bool

## The one tag of `KIND_TAGS` that this proxy has; an empty name if it has none.
func kind_tag() -> StringName

## True for missing ground; false for a solid box.
func is_gap() -> bool

func is_major() -> bool

## A copy with another id, moved along the route and across it. The copy has its own list of tags; the
## schedule is shared.
func placed(new_id: int, s_offset: float, lateral_offset: float) -> CollisionProxy

## Reasons why a race cannot use this proxy. Empty when it can.
func problems() -> PackedStringArray
```

```gdscript
class_name RecoveryAnchor
extends Resource
## Implemented by task `01-collision-recovery`. A place where a racer is put back on the course after a
## fall: a position along a route and a lane. A course authors and validates its anchors; the race passes
## the integrator the ones that a racer may use (the checkpoint rule of TD-005 is applied there).

@export var route_id: int = 0
## Metres along the centreline of the route.
@export var s: float = 0.0
## The lane in whose centre the racer is placed.
@export var lane: int = 0


## A new anchor with the given values.
static func create(new_route_id: int, new_s: float, new_lane: int) -> RecoveryAnchor

## Reasons why a race with `lane_count` lanes cannot use this anchor. Empty when it can.
func problems(lane_count: int) -> PackedStringArray
```

```gdscript
class_name StepReport
extends RefCounted
## Implemented by task `01-collision-recovery`. What one tick of `MovementIntegrator.step_on_course` did to
## one racer, as plain data. The step clears it and fills it; the race reads it and turns hits, falls and
## the ends of recoveries into race events. It is not part of the simulation state.

## The value of `proxy_id` and of `anchor_index` when the tick names none.
const NONE: int = -1

## The race tick that was stepped.
var tick: int = 0
## The events of the tick: the bits that the step returned.
var events: int = 0
## The proxy of the hit or fall of this tick; in the tick that ends a recovery or a protection, the proxy
## that caused it. `NONE`: no proxy.
var proxy_id: int = NONE
## A hit: the share of the tick after which the volumes touched, 0 to 1, and the track-local position of
## the racer at that moment.
var contact_fraction: float = 0.0
var contact_s: float = 0.0
var contact_lateral: float = 0.0
var contact_height: float = 0.0
## A fall: the index of the anchor, in the list that the step was given, at which the racer was placed.
## `NONE`: no anchor of the list lies at or behind the place of the fall.
var anchor_index: int = NONE
## Added by task `03-route-graph` (TD-057): the connector of a route change in this tick, and the position
## of the racer before the tick re-based on to its new route. `NONE`: no route change.
var connector_index: int = NONE
var mapped_start_s: float = 0.0
## Added by task `03-rail-grinding` (TD-058; filled only for a racer whose `GrindState` the step was given).
## `rail_id`: the rail that the racer snapped on to in this tick, or the rail that it left (at its designated
## end, by a hop, by a completed transfer or by a hit); `NONE` in a tick without such an event.
var rail_id: int = NONE
## The transfer that the racer started or completed in this tick, or the one that a hop or a hit cut short;
## `NONE` otherwise.
var transfer_id: int = NONE
## Added by repair task `03-rail-grinding-fix1-1`: the transfer whose window a lane press of this tick missed
## (`TRANSFER_MISSED`); `NONE` otherwise. It has a field of its own because the racer may leave its rail in the
## same tick (at the designated end, or by a hit): `transfer_id` is then the transfer that it was in, none.
var missed_transfer_id: int = NONE
## True if the racer was in the air during the move of this tick: a rail that it snapped on to it reached
## from a jump, and a connector that it crossed it crossed in the air.
var airborne: bool = false


## Back to the values of a tick in which nothing happened.
func clear() -> void
```

```gdscript
class_name HazardField
extends RefCounted
## Implemented by task `01-collision-recovery`. The collision proxies of a course, prepared once for one
## tick rate. A race builds one at set-up; nothing writes to it afterwards, and every racer of the race
## reads the same one. Its answers depend on its proxies, the tick and the arguments alone. An index into
## the field is an index into the list that it was built from.

## The index that names no proxy.
const NONE: int = -1
## What `sweep_entry` returns when the volumes do not meet in the tick.
const NO_ENTRY: float = -1.0
## The bounds of a box, as the second argument of `bound_at` and as the places in the array of `box_at`.
const S_MIN: int = 0
const S_MAX: int = 1
const LATERAL_MIN: int = 2
const LATERAL_MAX: int = 3
const HEIGHT_MIN: int = 4
const HEIGHT_MAX: int = 5
const BOUND_COUNT: int = 6


func _init(proxies: Array[CollisionProxy], simulation: SimulationConfig) -> void

## Reasons why a race cannot use these proxies: the problems of every proxy, an empty entry, an id that
## two proxies share. Empty when it can.
func problems() -> PackedStringArray

## The number of proxies.
func size() -> int

func id_at(index: int) -> int

## The index of the proxy with the given id, or `NONE`.
func index_of(proxy_id: int) -> int

## The tag of `CollisionProxy.KIND_TAGS` that the proxy has.
func kind_tag_at(index: int) -> StringName

## True for missing ground; false for a solid box.
func is_gap(index: int) -> bool

## True if a hit of this solid proxy is a major impact.
func is_major(index: int) -> bool

## The share of its displacement that a proxy has at the start of `tick`, 0 to 1.
func shift_at(index: int, tick: int) -> float

## One bound (`S_MIN` to `HEIGHT_MAX`) of the box of a proxy at the start of `tick`.
func bound_at(index: int, bound: int, tick: int) -> float

## The six bounds of the box of a proxy at the start of `tick`, in the order `S_MIN` to `HEIGHT_MAX`.
func box_at(index: int, tick: int) -> PackedFloat64Array

## The share of tick `tick`, 0 to 1, after which a moving racer volume first meets the moving box of one
## proxy, or `NO_ENTRY`. The volume moves in a straight line from (`s0`, `lateral0`, `height0`) to
## (`s1`, `lateral1`, `height1`). Volumes that already overlap at the start of the tick meet at 0.
func sweep_entry(index: int, tick: int, s0: float, lateral0: float, height0: float,
		s1: float, lateral1: float, height1: float, half_length: float, half_width: float,
		body_height: float) -> float

## The index of the solid proxy of route `route_id` that the moving racer volume meets first in tick
## `tick`, or `NONE`. Of two proxies that are met at the same moment, the one with the lower index. The
## proxy with the id `skip_id` is left out.
func first_solid_hit(route_id: int, tick: int, s0: float, lateral0: float, height0: float,
		s1: float, lateral1: float, height1: float, half_length: float, half_width: float,
		body_height: float, skip_id: int) -> int

## The index of the gap of route `route_id` inside whose footprint the point lies at the start of `tick`,
## or `NONE`. A point on the edge of a footprint has ground. The proxy with the id `skip_id` is left out.
func gap_at(route_id: int, tick: int, s: float, lateral: float, skip_id: int) -> int

## The index of a proxy of route `route_id` that a resting racer volume overlaps at the start of `tick`, or
## `NONE`. A solid proxy is overlapped by the volume, a gap by the point (`s`, `lateral`) alone.
func overlap_at(route_id: int, tick: int, s: float, lateral: float, height: float,
		half_length: float, half_width: float, body_height: float) -> int
```

**Tags** (TD-031 item 1). A proxy has exactly one of the four kind tags. The collision treats the three
solid kinds alike: the box decides what clears it, and the tag names the action that the box was authored
for (course validation, the AI and the HUD of later phases read it). Later phases append their own tags
(breakables, rails, attacks).

| Tag | What the proxy is | The action that avoids it | What it does to a racer that does not |
|---|---|---|---|
| `blocks` | Full blocker: a solid box that fills its lane from the ground to above a jump | Change lane | A hit |
| `low` | Low barricade: a solid box on the ground, lower than a jump | Jump over it | A hit |
| `overhead` | Overhead sign: a solid box whose underside lies between the sliding and the standing height | Slide under it | A hit |
| `gap` | Missing ground: no box, but a footprint (the ranges along and across the route); the height range is not used | Jump across it | Loss of ground, then a fall |
| `major` | Added to a solid proxy: its hit is a major impact. Without it a hit is a minor one. Not allowed on a gap | – | A crash instead of a stumble |

**The swept test** (TD-031 item 2). The racer volume is a box centred on `s` and `lateral`, `racer_length`
long and `racer_width` wide, that stands on `height` and is `standing_height` tall, or `sliding_height` while
`low_profile` is on. Within one tick everything moves in a straight line: the volume from the position of the
racer before the move of step D to its position after it (along the route, across it for a running lane
change, and in height for a jump), and a proxy from its box at `tick` to its box at `tick + 1`. The relative
motion is therefore linear, and `sweep_entry` solves on each axis for the part of the tick in which the open
ranges overlap; the boxes meet if the three parts have a common moment inside the tick. Boxes that only touch
do not meet. No step size enters the test, so no speed tunnels through a proxy however thin it is. Of several
proxies the earliest contact wins, then the lower index. A racer that is protected is not swept at all, and
the spent proxy of a racer is left out.

**Hits and recoveries** (TD-031 items 4 to 8). R is the tick count of the recovery and P the one of the
protection (`MovementParams`); t is the tick of the hit or fall.

| | Minor hit (`HIT_MINOR`) | Major hit (`HIT_MAJOR`) | Fall (`FELL`) |
|---|---|---|---|
| Cause | The volume meets a solid proxy without `major` | The volume meets a solid proxy with `major` | The racer is in the air at or below the surface where there is no ground, not rising, with no coyote time left, and was not hit in this tick |
| In tick t | A stumble: the racer keeps its place, its mode and its motion and runs on through the proxy. Its forward speed is multiplied by `minor_hit_speed_factor`; kept presses, coyote time and queued lane shifts are dropped. A running lane change turns back if the proxy stands in the lane it leads to and not in the lane it came from; otherwise it goes on | A crash: the racer is put at the place of the contact (`contact_s`, `contact_lateral`), on the ground and at rest, in the mode `RECOVERING`, in the lane nearest to that place. The lane change, the slide and every kept press end | The racer is put at rest in the centre of the lane of a recovery anchor, in the mode `RECOVERING`: the anchor with the greatest `s` among those of its route with `s` at or behind `ground_lost_s`, the first of the list among equals. Without such an anchor: at `ground_lost_s` in the lane it was moving to, and `anchor_index` is `NONE` |
| Duration R | `minor_recovery_ticks` (0.35 s) | `major_recovery_ticks` (1.2 s) | `fall_recovery_ticks` (1.5 s) |
| While it runs | The racer moves, eases back towards its target speed, lands if it was in the air; no action starts | The racer does not move; no action starts | The same |
| In tick t + R (`RECOVERY_ENDED`) | The protection starts | **Safe placement:** the racer stands up in the centre of the lane nearest to its own (of two at the same distance the one on the side of the centre of its own lane on which it lies, the left one if it lies in that centre) in which a standing racer neither overlaps a proxy at the end of that tick nor touches one along the route; if no lane is free it keeps its own. Then the protection starts | The racer stands up; the protection starts |

- **Counters.** The state after tick t holds `recovery_ticks_left` = R. Each later tick takes one off in step F;
  tick t + R takes the last one, returns `RECOVERY_ENDED`, sets `recovery` to `NONE` and
  `protection_ticks_left` to P. Each later tick takes one off; tick t + R + P would take the last one, and does
  so only if the racer, where it is at the end of that tick, overlaps no proxy (`HazardField.overlap_at`: its
  volume against the solid boxes, its point against the footprints of the gaps, the spent proxy included).
  Then it returns `PROTECTION_ENDED`; otherwise the counter stays at 1 and the next tick asks again (01:
  "0.75 s, until safe if needed"). So R states are inside the recovery and at least P states are protected
  after it.
- **Safe placement** (TD-031 item 4). A lane is free if a standing racer in its centre, at the place along
  the route where the racer waits, overlaps no solid proxy, has its point in no gap, and touches no solid
  proxy along the route: one whose face is nearer than `PLACEMENT_TOLERANCE` (10⁻⁹ m, a numerical tolerance)
  to the front or the back of the volume. A racer that crashed head-on rests with its front on the face of
  the proxy, give or take a rounding error. So while that proxy stands there its lane is not free, and the
  racer stands up beside it, on the left if that lane is free. A blocker that has moved away leaves the
  lane free. A racer that crashed in a lane change lies between two lanes, and its own lane is the one
  nearest to it: of the two lanes at the same distance from that lane, the one on the side of its centre on
  which the racer lies is tried first (`lateral` against the lane centre; the left one if they are equal).
  So the same crash to the left and to the right ends alike, and a racer that crashed into a proxy beside
  it stands up on its own side of that proxy if the lane there is free, not in a free lane beyond it. If
  no lane is free (a wall across the track) the racer keeps its lane and runs through the proxy under the
  protection, which then lasts until it is clear.
- **Protected** (`MotionState.is_protected`): in a recovery or in the protection. No proxy affects a protected
  racer: it is not swept, and a gap counts as ground.
- **The spent proxy.** `spent_proxy_id` is the proxy of the last hit or fall of the racer. It never affects
  that racer again until another proxy has caused a recovery: a blocker on a schedule that comes back to the
  place of the crash does not hit a second time, and the gap of a fall is crossed like ground after the
  respawn behind it (MASTER 9: "Prevent repeated collision at the same recovery location"). The state holds
  one such id; the limit of that is KI-042.
- **Loss of ground and the place of a fall.** On a course the ground is missing inside the open footprint of
  a gap, tested with the point of the racer where it is at the end of a tick against the gap as it is then. A
  racer on the ground whose point is inside leaves the ground (`LEFT_GROUND`, coyote time); a racer that comes
  down from a jump there does not land. Both write `ground_lost_proxy_id` and `ground_lost_s`: the position of
  the racer before the move of that tick, or the near edge of the gap if that lies further back. An anchor is
  never ahead of `ground_lost_s`, so a fall never moves a racer forward. A gap is not swept: one that the
  point of the racer passes completely within one tick takes no ground. For a gap that rests, that needs a gap
  shorter than the way of one tick (0.3 m at the speed cap and 60 ticks per second); the gap of the data is
  5 m long.
- **The sliding volume** (TD-031 item 5). The volume of a tick is fixed after step C. A slide pressed in tick p
  makes it low for exactly the ticks p to p + S - 1; in tick p + S the racer stands for the whole tick. There
  is no hold rule: a slide that ends under an overhead proxy is hit in tick p + S with `contact_fraction` 0.
  A second slide press inside the slide buffer starts the next slide in tick p + S and keeps the volume low. A
  jump out of a slide under an overhead proxy is hit in its tick at 0.
- **Racers never block each other** (01). A step reads the state of one racer and the field, which nothing
  writes to: two racers at one place each move exactly as they would alone.
- **The report.** `StepReport` names the proxy and the contact of a hit, the proxy and the anchor of a fall,
  and in the tick that ends a recovery or a protection the proxy that caused it. Task `01-race-simulation`
  turns it into race events, chooses the anchors that a racer may use, and validates a course before the race
  (`HazardField.problems()` empty, anchors clear of proxies, no proxy between a gap and the anchor that serves
  it).

Tests: `tests/movement/test_collision_proxy.gd`, `test_hazard_field.gd`, `test_sweep_cases.gd`,
`test_lane_change_hits.gd`, `test_no_tunnelling.gd`, `test_slide_volume.gd`, `test_recovery.gd`,
`test_hazard_run.gd`; `tests/data/test_obstacle_data.gd` (`docs/TESTING_GUIDE.md` section 9).

### 4.15 Refinements of the interfaces by task `01-collision-recovery`

Each is recorded in the block it concerns. The rules are the decision TD-031; none changes an earlier decision.

| Before the task | Implemented | Why |
|---|---|---|
| `MotionState.Mode` with three values; 17 fields in 122 bytes | `RECOVERING` appended; `enum Recovery`; the fields `recovery`, `recovery_ticks_left`, `protection_ticks_left`, `spent_proxy_id`, `ground_lost_proxy_id` and `ground_lost_s` appended behind the others; `RECOVERY_COUNT`, `NO_PROXY`, `is_protected()`; 163 bytes | A snapshot must hold a running recovery and what it protects from. The first 122 bytes are the bytes of the earlier layout: the pinned hashes of the free run over them are unchanged (`tests/movement/test_free_run.gd`) |
| `MovementIntegrator.step` and seven events | `step_on_course` beside it, and the events `HIT_MINOR`, `HIT_MAJOR`, `FELL`, `RECOVERY_ENDED`, `PROTECTION_ENDED`. `step` behaves as before | The proxies are data of a course; the free movement stays testable alone |
| "a course with gaps extends" `GroundProfile` (section 4.12; TD-028 item 6) | On a course a gap is a `CollisionProxy` with the tag `gap` in the `HazardField`, and `step_on_course` takes no `GroundProfile`. `GroundProfile` remains the ground of the free movement | A gap needs what every proxy has: a stable id for reports and for the spent rule, and a schedule. One data type holds every hazard of a segment (TD-004 item 3) |
| The tags of TD-004 item 2: "blocks, low, overhead, breakable, phase-compatible" | Phase 01 implements `blocks`, `low` and `overhead` and adds `gap` and `major`. `breakable` and `phase-compatible` belong to later phases | The task definition; 01 names minor and major hits and falls |
| `MovementConfig` with 18 tunables, `MovementParams` | Four pack values (the three recoveries and the protection) and the plan value `minor_hit_speed_factor`; their tick counts and `nearest_lane()` in `MovementParams` | 01 "Baseline movement"; TD-031 item 9 |

### 4.16 Race: course, progress, events, recorded input scripts

Decisions: TD-005 (track-local progress along stages), TD-033 (tick 0, countdown, hard limit, events, the
rules below) and TD-034 (determinism of a race and its cost). The six classes of this section and the five of
sections 4.4, 4.6 and 4.7 live in `scripts/race` and refer to `scripts/core` and `scripts/movement` only
(R12); since task `02-flow-meter-boost` also to `scripts/flow` (section 4.22), the folder between them. No class
is a node and none reads a clock. Data: `resources/maps/greybox_course.tres` and the 14
recorded input scripts in `resources/maps/greybox_scripts/`.

```gdscript
class_name RaceEvents
extends RefCounted
## Implemented by task `01-race-simulation`; the eight FLOW types and `FLOW_TYPES` by task `02-flow-meter-boost`
## (TD-047); `perfect_action` by task `02-perfect-dodge-slide` (TD-048); the five Powerstep types by task
## `02-powerstep-chain` (TD-049; docs/FLOW_SYSTEM.md section 15); `skill_missed` and `landing_penalty` by task
## `02-trick-landing` (TD-050; docs/FLOW_SYSTEM.md section 16). The event catalogue (TD-033): the values of
## `RaceEvent.type` and the tags of their `context_tags`, as data of the simulation layer. A later phase appends
## its types and never renames one, because logs and commentary rules hold these keys.

const RACE_STARTED: StringName = &"race_started"
const CHECKPOINT_PASSED: StringName = &"checkpoint_passed"
const HIT: StringName = &"hit"
const FELL: StringName = &"fell"
const RECOVERED: StringName = &"recovered"
const FINISHED: StringName = &"finished"
const RACE_ENDED: StringName = &"race_ended"
const FLOW_GRANTED: StringName = &"flow_granted"
const COMBO_CHANGED: StringName = &"combo_changed"
const COMBO_EXPIRED: StringName = &"combo_expired"
const BOOST_STARTED: StringName = &"boost_started"
const BOOST_ENDED: StringName = &"boost_ended"
const OVERDRIVE_STARTED: StringName = &"overdrive_started"
const OVERDRIVE_ENDED: StringName = &"overdrive_ended"
const FLOW_LOST: StringName = &"flow_lost"
const PERFECT_ACTION: StringName = &"perfect_action"
## The types of task `02-powerstep-chain`, with the actor: a lane change on the ground started with E held
## (`magnitude` the lane it changes into; tag `pressed` or `queued`); a transition qualified (`magnitude` the
## charge after it; tag the tier: `powerstep`, `hyperstep`, `gold_step`); a release of E cashed out a chain
## (`magnitude` the tier; tags `mini_turbo` or `flow_only`, then the tier; the multiplier and the ticks of the
## mini-turbo stand in its record of the skill log); a chain and its charge were discarded (`magnitude` the
## charge; tag `gap`, a crash, `finished`, or the refusal `lockout` or `mini_turbo_active`); a mini-turbo ended
## (`magnitude` the tier; tag `expired`, a crash or `finished`).
const SKID_STARTED: StringName = &"skid_started"
const POWERSTEP_QUALIFIED: StringName = &"powerstep_qualified"
const POWERSTEP_CASHOUT: StringName = &"powerstep_cashout"
const CHAIN_EXPIRED: StringName = &"chain_expired"
const MINI_TURBO_ENDED: StringName = &"mini_turbo_ended"
## The types of task `02-trick-landing`, with the actor: a JUMP_CONTEXT press of an open launch came outside both
## of its windows (`magnitude` the id of the opportunity whose window it missed; tag `trick` or
## `perfect_landing`); a racer came down on the eligible landing surface without a perfect landing and lost
## speed (`magnitude` the id of the landing surface; tag `no_press` or `outside_window`). The grants of a trick
## and of a perfect landing are `perfect_action` events with the tag `trick` or `perfect_landing`.
const SKILL_MISSED: StringName = &"skill_missed"
const LANDING_PENALTY: StringName = &"landing_penalty"
## The types of task `03-rail-grinding` (TD-058, section 4.27), with the actor: a lane press inside the window
## of a marked transfer started the move to the neighbouring rail (`magnitude` the id of the transfer; tag
## `left` or `right`); a racer left its rail (`magnitude` the id of the rail; tag `completed`, `hop`,
## `transfer`, `minor` or `major`); a racer came on to a rail (`magnitude` the id of the rail; tag `jump`,
## `route` or `transfer`). In the tick of a completed transfer the rail left ends before the rail entered
## starts. The grants of a rail grind and of a perfect route transition are `perfect_action` events with the
## tag `rail_grind` or `route_transition`.
const TRANSFER_STARTED: StringName = &"transfer_started"
const GRIND_ENDED: StringName = &"grind_ended"
const GRIND_STARTED: StringName = &"grind_started"
## Added by task `03-slipstream` (TD-059, section 4.28): a draft has lasted the delay and earns from the next
## tick on (tag `started`); a draft that had started ended (tag `capped`, `out_of_range`, `other_route`,
## `other_level`, `wall` or `finished`). `magnitude` of both is the FLOW of the open encounter. A draft point
## is a `flow_granted` event with the second tag `draft`. Both are decided after the loop of the racers.
const DRAFT_STARTED: StringName = &"draft_started"
const DRAFT_ENDED: StringName = &"draft_ended"
## Every type, in the order in which the events of one tick are published: the seven of Phase 01, the sixteen
## of Phase 02, the three of the rails, then the two of the slipstream. Inside one type the events follow the
## racer slot, and the events of one racer the order in which they happened; `finished` follows the finish
## order.
const ORDER: Array[StringName] = [
	RACE_STARTED, CHECKPOINT_PASSED, HIT, FELL, RECOVERED, FINISHED, RACE_ENDED,
	FLOW_GRANTED, COMBO_CHANGED, COMBO_EXPIRED, BOOST_STARTED, BOOST_ENDED, OVERDRIVE_STARTED,
	OVERDRIVE_ENDED, FLOW_LOST, PERFECT_ACTION, SKID_STARTED, POWERSTEP_QUALIFIED,
	POWERSTEP_CASHOUT, CHAIN_EXPIRED, MINI_TURBO_ENDED, SKILL_MISSED, LANDING_PENALTY,
	TRANSFER_STARTED, GRIND_ENDED, GRIND_STARTED, DRAFT_STARTED, DRAFT_ENDED,
]
## The type of each `FlowChange.Kind`, in the order of that enum.
const FLOW_TYPES: Array[StringName] = [
	FLOW_GRANTED, COMBO_CHANGED, COMBO_EXPIRED, BOOST_STARTED, BOOST_ENDED, OVERDRIVE_STARTED,
	OVERDRIVE_ENDED, FLOW_LOST, PERFECT_ACTION, SKID_STARTED, POWERSTEP_QUALIFIED,
	POWERSTEP_CASHOUT, CHAIN_EXPIRED, MINI_TURBO_ENDED, SKILL_MISSED, LANDING_PENALTY,
	TRANSFER_STARTED, GRIND_ENDED, GRIND_STARTED, DRAFT_STARTED, DRAFT_ENDED,
]

const TAG_MINOR: StringName = &"minor"
const TAG_MAJOR: StringName = &"major"
const TAG_FALL: StringName = &"fall"
const TAG_ALL_FINISHED: StringName = &"all_finished"
const TAG_TIME_LIMIT: StringName = &"time_limit"

## The place of a type in `ORDER`, or -1 for a type that the catalogue does not hold.
static func order_of(type: StringName) -> int
```

What each event carries. Every event has `event_id`, `match_id`, `race_id` and `tick`, is `CONFIRMED` and
visible to all. Ids start at `RaceSetup.first_event_id` and rise by one per event.

| Type | Published in the tick | Actor | `magnitude` | `place_after` | `context_tags` |
|---|---|---|---|---|---|
| `race_started` | The first racing tick, `start_tick` | none (-1) | 0 | 0 | none |
| `checkpoint_passed` | That moves the racer to its checkpoint gate or beyond it | the racer | Number of the checkpoint, from 1 | Its live place after the tick | none |
| `hit` | In which the racer volume met a solid proxy and the recovery started | the racer | Id of the proxy | 0 | `minor` or `major`, then the kind tag of the proxy (`low`, `overhead` or `blocks`) |
| `fell` | In which the racer fell and was put at its recovery anchor | the racer | Id of the gap | 0 | none |
| `recovered` | In which the recovery ended (minor 0.35 s, major 1.2 s, fall 1.5 s after it started, in ticks) | the racer | Id of the proxy that caused the recovery | 0 | one of `minor`, `major`, `fall` |
| `finished` | That crossed the finish gate | the racer | Race time in seconds: (race tick + crossing fraction) times the tick length | Its finishing place | none |
| `race_ended` | In which the last racer finished, or the last tick of the hard limit | none (-1) | 0 | 0 | `all_finished` or `time_limit` |
| `flow_granted` | In which a grant was accepted (TD-044) | the racer | FLOW paid (0 at a full meter) | 0 | the reason: `paid`, `shared`, `capped` or `meter_full` |
| `combo_changed` | In which the combo stepped, or was reset by a crash, an Overdrive or the finish | the racer | The combo after the change | 0 | `step`, `minor`, `major`, `fall`, `overdrive` or `finished` |
| `combo_expired` | In which the grace of the combo ran out | the racer | The combo that expired | 0 | `expired` |
| `boost_started` | Of the BOOST press that started a normal boost | the racer | FLOW spent (40) | 0 | `boost` |
| `boost_ended` | In which the boost ran out, or a crash or the finish ended it | the racer | 0 | 0 | `expired`, `minor`, `major`, `fall` or `finished` |
| `overdrive_started` | Of the BOOST press that started an Overdrive | the racer | FLOW spent (100) | 0 | `overdrive` |
| `overdrive_ended` | In which the Overdrive ran out, or a crash or the finish ended it | the racer | 0 | 0 | `expired`, `minor`, `major`, `fall` or `finished` |
| `flow_lost` | Of a hit or a fall that took FLOW (TD-046) | the racer | FLOW lost | 0 | `minor`, `major` or `fall` |
| `perfect_action` | The clearance tick in which the grant of a perfect dodge or slide was accepted (TD-048); the landing tick in which the grant of a trick or a perfect landing was accepted (TD-050) | the racer | Id of the skill opportunity (of a trick: the ramp; of a landing: the landing surface) | 0 | its kind: `perfect_dodge`, `perfect_slide`, `trick` or `perfect_landing` |
| `skill_missed` | Of a JUMP_CONTEXT press of an open launch outside both of its windows (TD-050) | the racer | Id of the trick or of the landing surface whose window it missed | 0 | `trick` (up to the end of the trick window) or `perfect_landing` (after it) |
| `landing_penalty` | In which a racer came down on the eligible landing surface without a perfect landing (TD-050) | the racer | Id of the landing surface | 0 | `no_press` or `outside_window` |

The nine FLOW types follow the seven of Phase 01 in `ORDER`, so inside a tick a hit comes before the reset of
the combo, the end of the boost and the loss of FLOW that it causes (`tests/flow/test_flow_crash.gd`), and the
FLOW events of one racer keep the order in which they happened (`tests/flow/test_flow_state.gd`). A perfect
action publishes `flow_granted` (with the FLOW paid) and `perfect_action` (with the opportunity) in the same
tick; `tests/flow/test_perfect_rules.gd` checks both.

```gdscript
class_name RaceCourse
extends Resource
## Implemented by task `01-race-simulation`. A hand-authored course: one straight route with lanes, hazards
## placed in rows, checkpoint gates that cut the route into stages, a finish gate, recovery anchors, and the
## two durations that frame a race on it. Data: resources/maps/. Phase 03 adds curves and branches, Phase 04
## replaces the hand-authored rows by a generated manifest.

## The cell of a lane without a hazard.
const FREE_CELL: String = "."
## Two gates are at least this far apart, so that no tick crosses two of them.
const MIN_GATE_SPACING_M: float = 1.0
## No proxy reaches nearer than this to a recovery anchor along the route, in its lane.
const ANCHOR_CLEARANCE_M: float = 1.0
## The proxies of a row have the ids `(row + 1) * ROW_ID_STEP + lane`.
const ROW_ID_STEP: int = 10
## Added by task `03-route-graph` (TD-057): the proxies of a row of a branch have the ids
## `route * ROUTE_ID_STEP + proxy_id(row, lane)`.
const ROUTE_ID_STEP: int = 100000
## Added by task `03-rail-grinding` (TD-058): a solid proxy whose height range meets the required clearance
## of a rail keeps this distance from the rail along the route, in the lane of the rail.
const RAIL_CLEARANCE_M: float = 1.0

@export var course_id: StringName = &""
## Lanes of the route (MASTER 6) and their width (01 "Baseline movement"). A race needs them equal to the
## tunables of the movement.
@export var lane_count: int = 5
@export var lane_width_m: float = 2.2
## Length of the surface, and the position of the finish gate on it, in metres.
@export var route_length_m: float = 0.0
@export var finish_s: float = 0.0
## Positions of the checkpoint gates along the route, in order. Stage i ends at gate i; the last stage ends
## at the finish gate.
@export var checkpoints: PackedFloat64Array = PackedFloat64Array()
## The lane in which the racer of each slot starts.
@export var start_lanes: PackedInt32Array = PackedInt32Array()
## Length of the countdown before the first racing tick (TD-033).
@export var countdown_seconds: float = 3.0
## Hard limit of the race time, counted from the first racing tick (04).
@export var time_limit_seconds: float = 110.0
## The characters of `row_cells`, and the shape that each of them places.
@export var shape_keys: PackedStringArray = PackedStringArray()
@export var shapes: Array[CollisionProxy] = []
## `row_s[i]` is the position of row i along the route; `row_cells[i]` holds one character per lane, from
## the left: `.` for a free lane, or a key of `shape_keys`.
@export var row_s: PackedFloat64Array = PackedFloat64Array()
@export var row_cells: PackedStringArray = PackedStringArray()
@export var anchors: Array[RecoveryAnchor] = []
## Added by task `02-perfect-dodge-slide` (TD-048): the skill opportunities of the hazards, data under
## resources/maps/. Null: a course without opportunities, on which no perfect action exists.
@export var opportunity_set: SkillOpportunitySet = null
## Added by task `03-route-graph` (TD-057, section 4.26): the branches (route i + 1 is entry i), the
## forks, merges and drops between the routes, and the elevation profile of route 0. Empty: the course of
## one route of Phase 01 and 02, unchanged in every function.
@export var routes: Array[CourseRoute] = []
@export var connectors: Array[RouteConnector] = []
@export var elevation_s: PackedFloat64Array = PackedFloat64Array()
@export var elevation_m: PackedFloat64Array = PackedFloat64Array()
## Added by task `03-rail-grinding` (TD-058, section 4.27): the rails of the course and the marked transfers
## between them. Empty: a course without a rail.
@export var rails: Array[GrindRail] = []
@export var rail_transfers: Array[RailTransfer] = []
## Added by repair `03-segment-templates-fix1-1` (TD-060): knots of the heading of route 0 seen from above,
## in degrees to the right of the direction of the start, linear between the knots and constant beyond them
## (`CourseRoute.plan_at`). Empty: a straight route. Presentation data that `centerline_transform` and
## `plan_at` alone read (R4): no step of the simulation and no problem of the course depends on it.
@export var centerline_s: PackedFloat64Array = PackedFloat64Array()
@export var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()

## Metres from the centreline to the centre of the lane; positive is to the right.
func lane_center(lane: int) -> float

## Added by task `03-route-graph`: the routes, whether `RouteGraph` checks the course, the lanes of a
## route (0 for one that the course does not have), the lane centre on a route, the id of a proxy of a row
## of a route, and the network that the movement reads (null for a course of one route).
func route_count() -> int

func has_route_graph() -> bool

func lane_count_on(route_id: int) -> int

func lane_center_on(route_id: int, lane: int) -> float

func proxy_id_on(route_id: int, row: int, lane: int) -> int

func build_route_network() -> RouteNetwork

## Added by task `03-rail-grinding`: the rails and the rail transfers that the movement reads (null for a
## course without a rail), and the rail with an id (null if the course has none).
func build_rail_field() -> RailField

func rail_of(rail_id: int) -> GrindRail

## The number of stages: one more than there are checkpoints.
func stage_count() -> int

## The position of the gate that ends a stage: a checkpoint, or the finish gate.
func gate_s(stage: int) -> float

## The id of the proxy that a row places in a lane.
func proxy_id(row: int, lane: int) -> int

## The proxies of the course: a placed copy of its shape for every cell that holds a key, in the order of
## the rows and, inside a row, of the lanes.
func build_proxies() -> Array[CollisionProxy]

## Where the centreline of a route is in the world after `s` metres, and how it is turned: the basis points
## to the right (x), up (y) and against the direction of travel (z). The one place where track-local
## coordinates become world coordinates. Route 0 starts at the origin along the negative z axis and follows
## the knots of its heading (`centerline_s`; straight without them), at the height of its elevation profile.
## A branch starts at the point of its fork in the direction of the route that it leaves there, placed so
## that every lane of the fork goes on where it was, and follows its own knots (`CourseRoute.centerline_s`;
## straight on without them) (task `03-route-graph`; the knots: repair `03-segment-templates-fix1-1`).
func centerline_transform(route_id: int, s: float) -> Transform3D

## The centreline of `centerline_transform` seen from above, in full precision: the metres to the right of
## the start of route 0, the metres along the direction of that start, and the heading in radians to the
## right of it. Presentation data, like `centerline_transform` (R4); `RouteClearance` reads it.
func plan_at(route_id: int, s: float) -> PackedFloat64Array

## The world position of a track-local position (TD-005), for the presentation only.
func to_world(route_id: int, s: float, lateral: float, height: float) -> Vector3

## Where the reach of a proxy along the route starts and ends: its box, widened by its schedule.
static func reach_start(proxy: CollisionProxy) -> float

static func reach_end(proxy: CollisionProxy) -> float

## Reasons why a race cannot run on this course. Empty when it can.
func problems() -> PackedStringArray
```

**The greybox course** `resources/maps/greybox_course.tres` (`greybox_01`; values and reasons in TD-033): one
straight route of 760 m with the finish gate at 720 m (60 s at the base speed of 12 m/s), five lanes of
2.2 m, checkpoints at 190, 370 and 550 m (four stages), start lanes 2, 1, 3 and 0 for the slots 0 to 3, and
32 rows of hazards between 40 and 700 m that place 70 proxies: 24 low barricades, 22 overhead signs, 22 full
blockers, one gap (row at 300 m, lane 2, id 142) and one blocker on a linear schedule (row at 424 m, lane 2,
id 202), with recovery anchors at 195, 290, 375 and 555 m in lane 2. Every row leaves at least one lane free.
`tests/race/test_course_safe_options.gd` drives a racer past every proxy at 12 and at 18 m/s and at both tick
rates.

**What `RaceCourse.problems()` refuses:** values that are not finite; no lane; a width or a duration that is
not positive; gates that are not in rising order at least 1 m apart; a finish gate beyond the surface; a
missing or unknown start lane; rows that do not fit the lanes or name an unknown shape; a proxy that reaches
behind the start or over the finish gate; an anchor that is off the course or nearer than 1 m to the reach of
a proxy in its lane; a gap without an anchor at or behind it; and a proxy between a gap and the anchor that
serves it (KI-042).

**World mapping (TD-005).** `centerline_transform` is the one function that turns track-local coordinates
into world coordinates; `to_world` uses it. A curved route of Phase 03 changes that function and nothing
else. No step calls it (R4): the presentation does.

```gdscript
class_name RaceProgressTracker
extends RefCounted
## Implemented by task `01-race-simulation`. Progress along the stages of a course (TD-005; 03 "Progress and
## finish"): which gate a racer has crossed, its mapped progress inside its stage, the live ranking and the
## finish with its fraction inside the tick. Built once from a course; nothing writes to it afterwards. It
## never uses a world position (MASTER 8).

## What `crossing_fraction` returns when the movement does not cross the gate.
const NO_CROSSING: float = -1.0

## The positions of the gates: every checkpoint, then the finish gate. `graph` (task `03-route-graph`): the
## route graph of a course with branches, built here if it is not given; a racer crosses the gates of the
## route it is on, and its progress is the mapped progress of `RouteGraph` (section 4.26).
func _init(course: RaceCourse, graph: RouteGraph = null) -> void

## Task `03-route-graph`: the route graph (null for a course of one route), and the mapped progress of a
## position (on route 0 the position).
func get_graph() -> RouteGraph

func mapped_progress(route_id: int, s: float) -> float

func stage_count() -> int

## Where a stage starts and where it ends, in metres along the route.
func stage_start_s(stage: int) -> float

func gate_s(stage: int) -> float

## The mapped progress inside a stage, 0 to 1: the position between the start of the stage and the gate that
## ends it. A racer that a recovery put behind the start of its stage has 0.
func stage_progress(stage: int, s: float) -> float

## The share of a movement from `s0` to `s1` after which the gate is reached: above 0, at most 1.
## `NO_CROSSING` unless the movement starts before the gate and ends at or beyond it.
static func crossing_fraction(gate: float, s0: float, s1: float) -> float

## Applies the movement of tick `tick` to the progress of a racer that was at `s0` before the tick and is at
## `racer.motion.s` now. Returns the number of gates that it crossed: each one a checkpoint, except the last
## one of a racer that is `finished` afterwards.
func advance(racer: RacerState, s0: float, tick: int) -> int

## True if `first` ranks before `second`. Finished racers come first, in the order of finish tick, then
## crossing fraction, then slot. The others follow by stage, then mapped progress, then the earlier tick of
## entering the stage, then slot.
static func is_ahead(first: RacerState, second: RacerState) -> bool

## The slots of the racers in rank order.
static func rank(racers: Array[RacerState]) -> PackedInt32Array
```

**Progress rules (TD-005, TD-033).**

- **Gates in order.** A racer crosses a gate in the tick that moves it from before the gate (`s0 < gate`) to
  the gate or beyond it (`gate <= s1`), and only the gate that ends its own stage counts. A racer that stands
  beyond a gate without having crossed it has not passed it: its stage does not advance and it cannot finish.
- **Stage and mapped progress.** `stage_index` is the number of checkpoints crossed in order;
  `stage_progress` is the position between the start of the stage and its gate, 0 to 1.
- **Finish.** The crossing of the finish gate by a racer of the last stage. `finish_tick` is the tick of the
  crossing and `finish_fraction` = (gate - s0) / (s1 - s0), above 0 and at most 1. The finish order is the
  order of tick, then fraction, then slot, and it is authoritative (03).
- **Live ranking.** Finished racers first, in finish order; the others by stage, then mapped progress, then
  the earlier tick of entering the stage, then slot. It is an estimate until the finish.
- **Recovery.** A racer that falls may use the anchors that do not lie beyond the gate that ends its stage,
  and the integrator picks among them the last one that does not lie ahead of the place where it lost the
  ground (section 4.14). So a recovery never puts a racer ahead of its last valid progress or beyond its next
  checkpoint. A racer that is put behind the start of its stage keeps its stage, with progress 0.

```gdscript
class_name RaceInputScript
extends Resource
## Implemented by task `01-race-simulation`. A recorded input script: the presses of one racer for one race
## on one course, as data beside that course under resources/maps/. Times are seconds of race time, counted
## from the first racing tick, and become ticks when a race loads the script (`InputScriptPlayer`), so one
## script serves every tick rate.

@export var script_id: StringName = &""
@export var description: String = ""
## The course that the script was recorded on.
@export var course_id: StringName = &""
## The slot of the racer; its start lane follows from the course.
@export var slot: int = 0
## The seed of the race that the script was recorded in.
@export var race_seed: int = 0
## The base speed of the movement tunables that the script was recorded with.
@export var recorded_speed_mps: float = 12.0
## One entry per press: its race time in seconds, in rising order, and the action bits of `InputFrame` that
## are pressed then.
@export var times_seconds: PackedFloat64Array = PackedFloat64Array()
@export var pressed: PackedInt32Array = PackedInt32Array()
## Added by task `02-skilled-vs-safe`. One entry per hold of action bits that matter while they are down (the
## Powerstep modifier E): the race time in seconds at which the bits go down, the one at which they go up, and
## the bits. In a race the bits are down from the tick of the start up to, not including, the tick of the end,
## and pressed in the first of them; a hold inside one tick is a press shorter than one tick. Rising order,
## no overlap. A script without holds holds nothing, as every script of Phase 01.
@export var hold_from_seconds: PackedFloat64Array = PackedFloat64Array()
@export var hold_until_seconds: PackedFloat64Array = PackedFloat64Array()
@export var hold_bits: PackedInt32Array = PackedInt32Array()

func entry_count() -> int

func hold_count() -> int

## Reasons why a race cannot play this script. Empty when it can.
func problems() -> PackedStringArray
```

```gdscript
class_name InputScriptPlayer
extends RefCounted
## Implemented by task `01-race-simulation`. Plays a recorded input script in one race: the times of the
## script, converted once to the ticks of that race. An entry at `t` seconds belongs to the tick
## `start_tick + round(t * ticks per second)`; entries that fall into the same tick are pressed together.

## `start_tick` is the first racing tick of the race (`RaceSimulation.get_start_tick`).
func _init(recording: RaceInputScript, simulation: SimulationConfig, start_tick: int) -> void

## The slot of the racer that the script drives.
func get_slot() -> int

## The action bits that the script presses in a tick; 0 in most ticks.
func pressed_at(tick: int) -> int

## Added by task `02-skilled-vs-safe`. The action bits that the holds of the script keep down in a tick; 0 in
## most ticks.
func held_at(tick: int) -> int

## The input of the racer for a tick.
func frame_at(tick: int) -> InputFrame

## Puts the input of the racer for a tick at the place of its slot in a list that `RaceSimulation.step`
## takes; the list grows if it is too short.
func write_frame(tick: int, inputs: Array[InputFrame]) -> void

## The last tick in which the script presses something; -1 for an empty script.
func last_tick() -> int
```

**The recorded scripts.** `resources/maps/greybox_scripts/` holds ten clean scripts (`clean_01` to
`clean_10`, pairwise different races), one clean script recorded at the speed cap of 18 m/s (`clean_18`) and
three recovery scenarios (`recovery_minor`, `recovery_major`, `recovery_fall`). They were written by the
recording tool `tests/race/record_scripts.gd`, whose pilot (`tests/race/recording_pilot.gd`) looks ahead on
the course and presses in time; the pilot is a test tool and not an AI of the game (Phase 04 builds the
baseline bot). The files are committed data: a change of a tunable or of the course that breaks a script
fails `tests/race/test_recorded_scripts.gd`, and the scripts are then recorded again by the tool.

```gdscript
class_name CleanFinishChecker
extends RefCounted
## Implemented by task `01-race-simulation`. Applies the definition of a clean finish
## (docs/plans/PHASE_01.md section 4.1) to one racer of one race. The caller steps the race and calls
## `observe` after every step, from the first countdown tick on. The checker reads copies of the state and
## the events of the step; it never changes the race.

## "Every 60th tick" of the definition, at every tick rate.
const HASH_INTERVAL_TICKS: int = 60

## `slot` is the racer that is judged. The set-up must be the one of the race.
func _init(race_setup: RaceSetup, slot: int) -> void

## Looks at the race after one step. `events` is what that step returned.
func observe(simulation: RaceSimulation, events: Array[RaceEvent]) -> void

## True once the racer has finished or the race has ended: `observe` then changes nothing.
func is_done() -> bool

func has_finished() -> bool

## The state hashes that were taken: after every `HASH_INTERVAL_TICKS`-th tick and at the end.
func get_hashes() -> PackedInt64Array

## How often each proxy hit the racer or made it fall, by proxy id.
func get_hits_by_proxy() -> Dictionary[int, int]

## Why this run alone is not a clean finish. Empty if it is one.
func problems() -> PackedStringArray

## Why the race is not a clean finish, with the second run of the same set-up and inputs and the number of
## errors that the engine logged during both. Empty if it is one.
func verdict(repeat: CleanFinishChecker, engine_errors: int) -> PackedStringArray

## The measured values of the run, for a log line.
func summary() -> Dictionary[String, Variant]
```

**What the checker counts.** A finish is clean if the racer crossed the finish gate after every checkpoint in
order, took no hit, did not fall and entered no recovery, moved forward in every racing tick, overlapped no
solid proxy at the end of any tick (a racer in the air above a gap overlaps nothing), the engine logged no
error, and a second run of the same set-up and inputs gave the same state hashes. The engine errors and the
second run are the caller's to supply (`verdict`): the simulation layer has no logger. The checker also keeps
what the recovery scenarios are judged by: the hits of each proxy, and the falls that put the racer ahead of
where it was or beyond the gate of its stage. The command of gate criterion G1 is
`tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<file>` (`docs/TESTING_GUIDE.md`
section 9).

Tests: `tests/race/test_race_course.gd`, `test_course_safe_options.gd`, `test_race_progress.gd`,
`test_race_simulation.gd`, `test_race_determinism.gd`, `test_race_events.gd`, `test_race_event_bus.gd`,
`test_recorded_scripts.gd`; `tests/data/test_course_data.gd`.

### 4.17 Refinements of the interfaces by task `01-race-simulation`

Each is recorded in the block it concerns. The rules are the decision TD-033; none changes an earlier
decision.

| Proposed on 2026-12-22 | Implemented | Why |
|---|---|---|
| `RacerState` with the motion fields, `enum Motion` with `FINISHED`, and six progress fields | One `MotionState` (section 4.12) and the progress fields; adds `stage_entry_tick`, `did_not_finish`, `NO_TICK`, `copy_from()`, `write_to()`, `read_from()`. No `FINISHED` mode | TD-028 item 1; the tie rule of TD-005 needs the tick of entering a stage; 04 ranks racers that did not finish; canonical bytes |
| `RaceState` with five fields | Adds `enum Phase`, `PHASE_COUNT`, `MAX_RACERS`, `phase`, `start_tick`, `next_event_id`, `racer_of_slot()`, `place_of()`, `copy_from()`, `write_to()`, `read_from()`, `to_bytes()` | The countdown and the end are state that a snapshot must hold; a replay after a restore must give the events the ids of the first run |
| `RaceSetup` with five fields | Adds `first_event_id`, `movement`, `course`, `speed_multipliers`, `problems()` | Section 4.6 announced the tunables and the course. Event ids increase inside a match (07), so a race is told where its ids start. `speed_multipliers` gives "independent speed" (task definition) a set-up value until FLOW exists; Phase 02 replaces it |
| `RaceSimulation` with seven functions | Adds `SNAPSHOT_VERSION`, `get_setup_problems()`, `get_start_tick()`, `get_limit_ticks()`, `get_params()` | A caller must learn why a set-up was refused; drivers, players of input scripts and tests need the first racing tick and the limit; a snapshot of another layout must be refused |
| `RaceEventBus` with `publish` | Adds `NO_EVENT`, `publish_all()`, `last_event_id()`; an event that is not `CONFIRMED` and an id at or below the last delivered one are dropped | "Once and in id order" (section 2.2) |
| RaceProgressTracker "the last valid recovery anchor" (section 2.2) | The race passes to the integrator the anchors that do not lie beyond the gate of the racer's stage; the integrator picks the last one behind the place where the ground was lost | TD-031 item 6 left the choice of the usable anchors to the race |
| "RaceManager: start tick, finish grace and hard limit" in Phase 05 (section 5) | The countdown in ticks and the hard limit are built in Phase 01, inside `RaceSimulation`; the shared future start tick and the finish grace stay in Phase 05 | The task definition; 04 "hard limit (e.g. 110 seconds)" |
| "the event catalogue, which is data" (section 4.5) | The constants of `RaceEvents` in `scripts/race` | The catalogue of Phase 01 is seven keys and five tags that the simulation itself names; a data file for it comes with the commentary rules of Phase 09 |
| `resources/maps` first used in Phase 03 (section 1.3) | The greybox course and its recorded input scripts lie there from Phase 01 | Plan section 4.4 "Fixed places" |

### 4.18 Refinements of the interfaces by task `01-playable-race-loop`, and the classes it added

The decisions are TD-035 (input map), TD-036 (boot hand-over, application shell, `UserArgs`) and TD-037
(sampler, contexts, driver); none changes a layer rule. Only `SimulationDriver` has a block in this section,
because it is the seam that section 4.7 proposed.

| Proposed on 2026-12-22 | Implemented | Why |
|---|---|---|
| `SimulationDriver` with `tick_completed` and three functions (section 4.7) | Adds `TICK_EPSILON`, `auto_advance`, `start()`, `stop()`, `is_running()`, `advance()`, `get_simulation()`, `get_tick_events()`, `get_tick_inputs()`, `get_frame_count()`, `get_tick_count()`, `get_last_frame_ticks()`, `get_max_frame_ticks()`, `get_dropped_ticks()` | A driver must be given a race and an input provider; tests and capture fixtures advance it with frame times of their own; the rendered run log needs the frame count, the most ticks of one frame and the dropped ticks (task definition); L2 is tested on the frames that reached the step |
| "RaceManager: gathers the inputs of human and AI racers for each tick" (section 2.2) | For solo play the driver asks an input provider (`Callable`) before each step; the race screen provides the frame of the local racer | No class RaceManager exists (section 4.17); the provider keeps the driver free of devices and of recorded scripts alike, and Phases 04 and 05 add AI and remote frames at the same place |
| "A scene and its script share area and name" (section 1.4) | `scenes/race/race_screen.tscn` with `scripts/app/race_screen.gd` | `scripts/race` is a simulation folder and holds no node script (`docs/plans/PHASE_01.md` section 3 item 1) |
| `UserArgs` in `scripts/boot` (TD-021 item 4) | `scripts/app/user_args.gd`, with `tokens()` and `without()` added | Presentation code uses the parser, and the boot scene passes the arguments of a target on untouched (TD-036; KI-040) |
| Boot: "How the application shell is started ... is decided by the Phase 01 plan" (section 2.3) | The boot scene stays the main scene and hands over to a registered target as its child | `docs/plans/PHASE_01.md` section 4.4; TD-036 |
| Debug tools "loaded only in debug builds" (section 2.3) | The shell asks `GameManager.debug_build_check`, whose default is `Callable(OS, &"is_debug_build")`, and holds the module as a plain `Node` | The check can be injected by a test; no script outside `scripts/debug` may name a debug class (R9) |

The classes that the task added, all with a `class_name` except the capture fixture. Each is described by the
comment at the top of its script and by its suite:

| Class | Script | Layer | What it is | Suite |
|---|---|---|---|---|
| `RaceInputSampler` | `scripts/input/race_input_sampler.gd` | P | Device events to one `InputFrame` per stepped tick; `standings_changed`, `options_requested` (TD-037) | `tests/input/test_race_input_sampler.gd` |
| `InputSettings` | `scripts/input/input_settings.gd` | P | Dead zone, release ratio and the two repeat times: local preferences, proposed values | the same suite |
| `InputContextState` | `scripts/input/input_context_state.gd` | P | Which input context is active: `MENU` or `RACE` | `tests/input/test_input_contexts.gd` |
| `SimulationDriver` | `scripts/app/simulation_driver.gd` | P | Section 4.7 | `tests/app/test_simulation_driver.gd` |
| `AppContext` | `scripts/app/app_context.gd` | P | The typed context that the shell hands to its screens (R10) | `tests/app/test_game_manager.gd` |
| `GameManager` | `scripts/app/game_manager.gd` | P | The application shell as far as one race needs it (TD-036) | `tests/app/test_game_manager.gd` |
| `SceneTransitionManager` | `scripts/app/scene_transition_manager.gd` | P | Swaps the screen under the shell: `show_scene`, `show_screen`, `clear`, `screen_changed` | `tests/app/test_game_manager.gd` |
| `RaceScreen` | `scripts/app/race_screen.gd` | P | The race screen: course visuals, stand-in racer, camera (the chase camera of this task; the follow camera since task `01-follow-camera`, section 4.19), sampler, driver, countdown text, restart button | `tests/app/test_race_screen.gd` |
| `ScriptedRaceRuns` | `scripts/app/scripted_race_runs.gd` | P | The scripted mode of the race screen and its run log (TD-036 item 7) | `tests/app/test_scripted_race_runs.gd` |
| `EngineErrorLog` | `scripts/app/engine_error_log.gd` | P | Collects the engine errors that are logged while a scripted race runs, for the verdict of the race | `tests/app/test_scripted_race_runs.gd` |
| `UserArgs` | `scripts/app/user_args.gd` | P | The parser of the user arguments (moved) | `tests/app/test_user_args.gd` |
| `CourseVisuals` | `scripts/environment/course_visuals.gd` | P | Tier A greybox built from `RaceCourse` data: surface, lane lines, edges, start line, checkpoints, finish gate, one visual per proxy with a shape and colour per kind, the scheduled blocker moved by race tick | `tests/environment/test_course_visuals.gd` |
| `RacerStandIn` | `scripts/racers/racer_stand_in.gd` | P | A box of the racer volume drawn between two motion states. Temporary: task `01-racer-placeholder` replaces it. **Extended by task `01-placeholder-racer-rig` (section 4.20):** the race screen draws a `RacerVisual`, which extends this class and hides its box while the model is shown (KI-054) | `tests/racers/test_racer_stand_in.gd` |
| `ChaseCamera` | `scripts/camera/chase_camera.gd` | P | A rigid camera inside the ranges of MASTER 6 (8.0 m behind, 4.5 m above, 62 degrees, 18 degrees down). Temporary. **Replaced by task `01-follow-camera` (section 4.19):** nothing uses the class any more, and that task handed the script and its suite to the supervisor for deletion | `tests/camera/test_chase_camera.gd` (handed over for deletion with the script) |
| `DebugTools` | `scripts/debug/debug_tools.gd` | T | The debug module; F3 toggles the collision display | `tests/debug/test_collision_display.gd` |
| `CollisionDisplay` | `scripts/debug/collision_display.gd` | T | Read-only wire boxes of every collision proxy and of the racer volume, drawn from the proxy data | `tests/debug/test_collision_display.gd` |
| (no class name) | `scripts/capture/race_capture.gd` | T | The capture fixture of the greybox race: the real shell and screen, one recorded script, shots at fixed ticks with a label | `tests/capture/test_race_capture.gd` |

### 4.19 The follow camera of task `01-follow-camera`, and what that task changed in other classes

The decision is TD-038; it changes no layer rule. Section 4 proposed no interface for the camera on
2026-12-22, so this section has no `gdscript` block: the classes are described by the comment at the top of
each script, by the tables below and by their suites. All of them are presentation code (layer P) except the
capture fixture (layer T).

| Class | Script | Layer | What it is | Suite |
|---|---|---|---|---|
| `FollowCameraConfig` | `scripts/camera/follow_camera_config.gd`; data `resources/camera/follow_camera_config.tres` | P | A `Resource` with the 14 tunables of the camera in two export groups: the four pack values of MASTER 6 (`distance_behind_m` 7.2, `height_above_m` 4.5, `vertical_fov_degrees` 62, `pitch_down_degrees` 15.5) and ten plan values (TD-038 item 8 lists every one with its reason). `problems()` names the values with which no camera can run | `tests/data/test_camera_defaults.gd`, `tests/camera/test_follow_camera_model.gd` (V1) |
| `FollowCameraModel` | `scripts/camera/follow_camera_model.gd` | P | The camera as a plain `RefCounted`: no node, no physics, no clock. `follow_states(previous, current, fraction, tick_seconds, frame_seconds)` takes the two motion states that a frame is drawn between, as the driver keeps them, and the frame interval; `advance(route_id, s, lateral, height, low_share, placed, frame_seconds)` takes one drawn racer directly. It gives `get_transform()`, `get_fov()`, `get_focus_point()` and, for tests and captures, `was_cut()`, `get_route_id()`, `get_camera_s()`, `get_camera_lateral()`, `get_camera_height()`, `get_lift()`. `reset()` makes the next frame a cut; `reduced_motion` keeps the camera height in a jump and in a slide. World positions come from `RaceCourse.centerline_transform` and `RaceCourse.to_world` alone | `tests/camera/test_follow_camera_model.gd`, `tests/camera/test_stable_view.gd` (V2 to V5, V7) |
| `DampedSpring` | `scripts/camera/damped_spring.gd` | P | One critically damped spring (`position`, `speed`, `target`): `follow(to, rate, seconds)` is the exact solution for a target that moves evenly during the interval, `snap(to)` puts it at rest. Two half steps equal one step, so a path does not depend on the frame interval | `tests/camera/test_follow_camera_model.gd` |
| `ViewProjection` | `scripts/camera/view_projection.gd` | P | Static functions that say where a world point lies in the picture for a camera transform, a vertical field of view and an aspect ratio, as shares (x from the left, y from the top) with the depth: `view_of`, `tan_half`, `place`, `place_from`, `place_bounds`, `edge_margins`, `is_inside`, `horizon_y`. Used by the suites and by the capture fixture; the game itself draws through the engine camera | `tests/camera/test_follow_camera_model.gd` (against `Camera3D.unproject_position`) |
| `FollowCameraAvoidance` | `scripts/camera/follow_camera_avoidance.gd` | P | The collision avoidance: `resolve(space, focus, wanted, frame_seconds, cut)` casts one sphere of `avoidance_radius_m` with `PhysicsDirectSpaceState3D.cast_motion` from the focus point to the wanted place against the layers of `collision_mask` and returns the place on that line at which the camera stands. `get_share()` is the share of the line in use, `get_free_share()` what the last cast found free. It holds the one physics query under `scripts/` (R8); the node `FollowCamera` hands it the space of its world | `tests/camera/test_camera_avoidance.gd` (V6) |
| `FollowCamera` | `scripts/camera/follow_camera.gd` | P | The camera node of the race screen, a `Camera3D` with `KEEP_HEIGHT`, near plane `NEAR_M` 0.1 m and far plane `FAR_M` 1200 m. `configure(config, course)` builds its model and its avoidance; `follow_states(...)` advances the model, resolves the avoidance (only inside the tree and with `avoidance_enabled`) and sets the transform and the field of view of the node. `CONFIG_PATH` names the data file; `reduced_motion` is handed on to the model | `tests/camera/test_camera_avoidance.gd`, `tests/app/test_race_screen.gd` |
| (no class name) | `scripts/capture/camera_capture.gd`, scene `scenes/capture/camera_capture.tscn` | T | The capture fixture of the follow camera: the real shell and race screen, four recorded scripts, ten shots at fixed ticks, two contact sheets and the labelled framing comparison with `17_live_race.png`; every image is labelled as temporary greybox (`docs/TESTING_GUIDE.md` section 11.3) | `tests/capture/test_camera_capture.gd` |

What the task changed in classes of section 4.18:

| Class | Change | Why |
|---|---|---|
| `AppContext` | Gains `camera_config: FollowCameraConfig` and `reduced_motion: bool` (default false) | The shell loads the tunables once and hands them to its screens through the typed context (R10); the settings of Phases 09 and 10 will set the flag |
| `GameManager` | Loads `FollowCamera.CONFIG_PATH` into the context; a data file that does not load or has `problems()` ends the shell with `SHELL_FAILED` | A race never starts with a camera that cannot run |
| `RaceScreen` | Its camera is a `FollowCamera`. `refresh_view(frame_seconds: float = 0.0)` takes the frame interval for the camera; `_process` passes the frame time of the engine only while the driver advances itself; `start_race` resets the camera, so every race starts with a cut to the rest pose | TD-038 items 4 and 5 |
| `CourseVisuals` | Gains one `StaticBody3D` named `TierAColliders` on physics layer 2 (`COLLIDER_LAYERS`, mask 0) with one `BoxShape3D` per gate post and gate beam, and the readers `collider_body()` and `collider_boxes()`. Hazards get no collider on purpose | The avoidance needs colliders of solid scenery (09 tier A); a blocker beside the racer must not push the camera (TD-038 item 6) |
| `race_capture.gd` (the fixture of the greybox race) | Advances the camera with `refresh_view(tick_seconds)` after every tick, reads the four camera values of its result line from the `FollowCameraConfig`, and its label no longer calls the camera a stand-in | The camera needs an interval for its springs; the camera is no stand-in any more |

How one frame passes through these classes: `RaceScreen.refresh_view(frame_seconds)` hands the two states,
the fraction and the tick length of the driver to `FollowCamera.follow_states`; the model computes the wanted
transform; the avoidance shortens the line from the focus point to that place if a collider is in the way;
the node takes the result. Nothing is written back: the ten rendered finishes of the scripted mode have the
finish tick, the fraction and the hashes that they had before the task (section 5, row "Camera").

### 4.20 The placeholder racer of task `01-placeholder-racer-rig`, and what that task changed in other classes

The decision is TD-039; it changes no layer rule and adds the R6 scan of section 3.3. Section 4 proposed no
interface for the racer visual on 2026-12-22, so this section has no `gdscript` block: the classes are
described by the comment at the top of each script, by the tables below and by their suites. The model is
temporary (08 section 7; MASTER 1A) and every capture of it is labelled TEMPORARY ASSET.

| Class or file | Script or path | Layer | What it is | Suite |
|---|---|---|---|---|
| (generator) | `asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`, run by `tools/dev/blender` | – | Builds the figure, its armature of 15 bones, rigid skin weights and the nine clips `idle`, `run`, `jump`, `fall`, `land`, `slide`, `stumble`, `crash`, `recover`, and exports `assets/characters/placeholder_racer.glb` and `placeholder_racer_report.json` (TD-039 item 1). Outside the project: `asset_sources/` has an empty `.gdignore` | `tests/racers/test_placeholder_racer_asset.gd` compares the imported resource with the report |
| (scene) | `scenes/characters/placeholder_racer.tscn` | P | Root `PlaceholderRacer` with the imported scene as its child `Model`: `Model/Rig/Skeleton3D` with the mesh `Body`, and `Model/AnimationPlayer` with one library `""` of the nine clips (four of them looped by the import settings, TD-039 item 2) | `tests/racers/test_placeholder_racer_asset.gd` |
| `RacerClipSelector` | `scripts/racers/racer_clip_selector.gd` | P | A `RefCounted` without a node. `configure(params, lengths)` takes the tunables of the race and the length of each clip and returns what is missing; `choose(previous, current, current_tick, fraction)` returns the clip for the moment that is drawn, `get_clip_time()` the time in it (rules: TD-039 item 3); `reset()` forgets the last landing; `CLIP_NAMES`, `LOOPED_CLIPS` and `IDLE_SPEED_MPS` (0.5 m/s) are its constants | `tests/racers/test_racer_clip_selector.gd`: hand-made states for every rule, and the states of real races (`clean_01` with lane changes, jumps and a slide; the recovery scripts of a minor hit, a major hit and a fall with its respawn) |
| `RacerVisual` | `scripts/racers/racer_visual.gd` | P | Extends `RacerStandIn` (KI-054). `configure(params)` loads `MODEL_SCENE_PATH` once and adds it (a second race reuses it), hides the box while the model can be used and keeps it with an engine error per reason if not; `show_racer(course, previous, current, current_tick, fraction)` places the racer as the box was placed and poses the model; `pose(...)` poses it alone; `set_variant(index)` gives the accent surface a copy of the `accent` material in the colour of `VARIANT_COLORS[index]`; readers `is_model_shown`, `get_model_problems`, `get_drawn_clip`, `get_drawn_clip_time`, `get_selector`, `get_model`, `get_animation_player`, `get_skeleton`, `get_mesh_instance`, `get_accent_surface`, `get_variant_material`, `get_variant`, and the static `variant_color(index)` | `tests/racers/test_racer_visual.gd`: the model at the drawn state, the pose equal to the chosen clip at its time, four variants that share mesh, skin and animation library and differ in the albedo colour alone, one model after a second `configure`, the box and the logged reason without a model, no state written while drawing |
| (no class name) | `scripts/capture/racer_capture.gd`, scene `scenes/capture/racer_capture.tscn` | T | The capture fixture of the placeholder racer: front, side and rear views, one key pose per clip, the four variants side by side, and the rear view in a real race on the shell and race screen; each image labelled TEMPORARY ASSET; every shot checks that the skeleton holds the clip sampled at its time (`docs/TESTING_GUIDE.md` section 12.3) | `tests/capture/test_racer_capture.gd` |

What the task changed in classes of sections 4.18 and 4.19:

| Class | Change | Why |
|---|---|---|
| `RaceScreen` | Its racer is a `RacerVisual`; `start_race` gives it the variant of the racer's slot; `refresh_view` calls `show_racer` with the racer states of the two ticks, the tick of the later one and the fraction; `get_racer_visual()` returns the racer with its own type, while `get_racer()` keeps the type `RacerStandIn` for its readers outside the task's scope (KI-054) | TD-039; the race screen uses the rigged racer |
| `race_capture.gd`, `camera_capture.gd` | The label of every image reads "TEMPORARY ASSET: placeholder racer and greybox course blocks" | The screen draws the temporary rigged racer and no box any more |

### 4.21 The latency instrument and the state read-out of task `01-input-latency-tick-rate`

The decisions are TD-041 (the tick rate) and TD-042 (an exported build is started through the boot
hand-over). No layer rule changes: the instrument is layer T beside the benchmark harness and is **not**
part of the debug module, because it has to run in an exported release build, where the debug module is not
loaded (TD-014); the read-out is part of the debug module and names no class outside `scripts/debug` (R9).
Section 4 proposed no interface for either, so the classes are described by the comment at the top of each
script, by this table and by their suites; the procedure is `docs/BENCHMARKING.md` section 15.

| Class or file | Script or path | Layer | What it is | Suite |
|---|---|---|---|---|
| `LatencyProbe` | `scripts/benchmark/latency_probe.gd`, scene `scenes/benchmark/latency_probe.tscn` | T | The instrument: starts the shell with the greybox race at the tick rate of its argument (on a copy of `SimulationConfig`), sets the frame cap and VSync off, injects seeded presses at calm moments, records per press the times and ticks of `LatencyStats`, the drawn frame (`RenderingServer.frame_post_draw`) and the interpolation fractions, writes the result `fourward.latency.result/1`; `--mode=cost` times `LatencyCost` instead. Static helpers `action_started`, `is_calm`, `physical_key_of`, `build_type`, `headline` | `tests/benchmark/test_latency_probe.gd`; the boot target in `tests/boot/test_boot_scene.gd` |
| `LatencyArgs` | `scripts/benchmark/latency_args.gd` | T | The user arguments of the instrument, checked and typed on `UserArgs` (`docs/BENCHMARKING.md` section 15.2) | `tests/benchmark/test_latency_args.gd` |
| `LatencyStats` | `scripts/benchmark/latency_stats.gd` | T | Pure functions on the samples: the stages, nearest-rank statistics in milliseconds, completeness, the L2 reason of a sample, the L3 verdict against 33.3 ms | `tests/benchmark/test_latency_stats.gd` |
| `LatencyInjector` | `scripts/benchmark/latency_injector.gd` | T | A second `Thread` with a semaphore and a mutex that waits for the time of a scheduled event (`OS.delay_usec`), stamps the event with the time just before the call (meta `latency_inject_usec`) and calls `Input.parse_input_event`; `inject_now` does the same on the calling thread at once | Used by every rendered run; the thread behaviour is the logged experiment of the task log, section 2 |
| `LatencyCost` | `scripts/benchmark/latency_cost.gd` | T | A separate race of four racers on recorded scripts: per rendered frame one timed step and one timed restore with a replay of `max_replay_ticks` ticks, checked by the state hash; shares of the 8.33 ms frame | `tests/benchmark/test_latency_probe.gd` (`summarize`); the cost runs of the task |
| `StateReadout` | `scripts/debug/state_readout.gd` | T (debug module) | A hidden `CanvasLayer` (layer 90) of `DebugTools`, shown with F4: tick settings, the duration tunables in seconds and in effective ticks at the active rate, the frame statistics of the last 240 frames and the tick counters of the driver; reads accessors and copies only | `tests/debug/test_state_readout.gd` |

What the task changed in classes of earlier sections:

| Class | Change | Why |
|---|---|---|
| `GameManager` | `simulation_config_override`: tick settings to use instead of the data file, set before the node enters the tree; the default is null (the data file) | The instrument runs the race at the tick rate of its argument without changing the data (plan section 3 item 2) |
| `boot.gd` | `RUN_TARGETS` holds `latency` (`res://scenes/benchmark/latency_probe.tscn`) | The instrument is started through the boot hand-over, in the editor binary and in an exported build (TD-036, TD-042) |
| `DebugTools` | Creates the `StateReadout` in `attach`, toggles it with F4 (`set_state_readout_visible`, `is_state_readout_visible`, `get_state_readout`) and tells it the race screen when the screen changes | Item 6 of the task definition |

### 4.22 FLOW: the economy of task `02-flow-meter-boost`

The decisions are TD-044 (the economy inside the step, reward groups, ledger, skill log), TD-045 (speed sources),
TD-046 (crash, finish, restart) and TD-047 (bytes, snapshot version 2, events). The rules as built, each with its
clause of 01, its tunable and its test, are [`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md). The nine classes live in
`scripts/flow`, layer S between `scripts/movement` and `scripts/race` (R12): they refer to `scripts/core` and
`scripts/movement` only, and `scripts/race` refers to them. None is a node, none reads a clock or a device and
none draws a random number. Data: `resources/flow/flow_config.tres`.

Four classes carry the names of 01 "Implementation contracts": `FlowConfig`, `FlowComponent`, `BoostState` and
`SkillEvent`. Five more are equivalents that split what 01 names: `RewardGroup` (the "per-opportunity family" of
"Prevent double-dipping"), `FlowEconomy` (the rules, kept apart from the state they change, so that the state
is plain data for the canonical bytes), `FlowChange` (a change that becomes an event), and `SkillLog` with
`SkillLogEntry` ("Each event logs reason for qualification/rejection"). `SkillOpportunity`, `PowerstepState`,
`SkillActionValidator` and `GrindState` come with the tasks that build their sources (section 5, row "FLOW and
skills"): `SkillOpportunity` and `SkillActionValidator` with task `02-perfect-dodge-slide` (section 4.23),
`PowerstepState` with task `02-powerstep-chain` (section 4.24).

```gdscript
class_name FlowConfig
extends Resource
## Implemented by task `02-flow-meter-boost`; the perfect values by task `02-perfect-dodge-slide` (TD-048); the
## Powerstep values and `CashoutVariant` by task `02-powerstep-chain` (TD-049). Tunables of the FLOW economy of a
## race (01 "FLOW economy", "Boost and Overdrive", "Perfect actions", "Powerstep"; TD-007, TD-044). Data:
## resources/flow/flow_config.tres. FLOW is a whole number of points. Durations are in seconds; `FlowEconomy`
## and `SkillActionValidator` convert them once for one tick rate. tests/data/test_flow_defaults.gd compares
## every value with a table that cites its source.

## What a Powerstep cashout gives (01 "Powerstep"; 06 experiment 2): the mini-turbo of the tier of the chain, or
## FLOW instead of a mini-turbo. Appended to, never renumbered.
enum CashoutVariant { MINI_TURBO_AND_FLOW, FLOW_ONLY }

## Largest number of records that a skill log may be given.
const SKILL_LOG_CAPACITY_LIMIT: int = 65536
const CASHOUT_VARIANT_COUNT: int = 2

@export_group("Pack values (01 FLOW economy; Boost and Overdrive; Perfect actions)")
## One race-local meter, from 0 to this value.
@export var meter_max_flow: int = 100
## Where each combo tier starts, as a number of prior qualifying events: x1 from the first entry, x2 from the
## second, and so on.
@export var combo_tier_starts: PackedInt32Array = PackedInt32Array([0, 3, 6, 9, 12])
## The highest combo multiplier. 01 names x3 and x2 as the safer fallbacks.
@export var combo_multiplier_cap: int = 5
## A combo expires this long after its last qualifying event, in race time.
@export var combo_grace_seconds: float = 5.0
## The per-hazard total after the multiplier: the most that one reward group pays.
@export var group_cap_flow: int = 40
## The shared base gain of a launch/landing group, before the multiplier.
@export var launch_group_base_cap_flow: int = 25
## A normal boost needs this much FLOW and spends `boost_spend_flow`.
@export var boost_threshold_flow: int = 40
@export var boost_spend_flow: int = 40
## Speed multiplier of a normal boost, and how long it lasts.
@export var boost_multiplier: float = 1.2
@export var boost_seconds: float = 1.5
## Overdrive needs a meter this full and spends `overdrive_spend_flow`.
@export var overdrive_threshold_flow: int = 100
@export var overdrive_spend_flow: int = 100
## Speed multiplier of Overdrive, and how long it lasts.
@export var overdrive_multiplier: float = 1.25
@export var overdrive_seconds: float = 1.8
## The common cooldown after a boost or an Overdrive ends.
@export var boost_cooldown_seconds: float = 0.5
## The share of the current FLOW, in percent, that a crash removes.
@export var crash_deduction_percent: int = 50
## FLOW of one token. No token exists before Phase 04.
@export var token_flow: int = 2
## Base FLOW of a perfect dodge and of a perfect slide (01 "Perfect actions").
@export var perfect_dodge_flow: int = 15
@export var perfect_slide_flow: int = 15
## The perfect window: the race time up to and including the last safe initiation of an action
## (01 "Perfect actions"; TD-048).
@export var perfect_window_seconds: float = 0.2
## Base FLOW of the aerial trick and of the perfect landing of a marked launch (01 "Perfect actions"; TD-050).
@export var trick_flow: int = 10
@export var perfect_landing_flow: int = 15
## The trick window: the race time from the start of the window of a launch (`LaunchOpportunity.trick_offset_seconds`
## after its take-off) in which one press is the trick.
@export var trick_window_seconds: float = 0.3
## The landing window: the race time up to and including the tick of the contact with the eligible landing surface
## in which a press is the perfect landing.
@export var landing_window_seconds: float = 0.15
## Added by task `03-rail-grinding` (TD-058): base FLOW of a rail grind and of a perfect route transition (01
## "Perfect actions": the rows "Rail grind" and "Perfect route transition").
@export var rail_grind_flow: int = 10
@export var route_transition_flow: int = 20

@export_group("Pack values (01 Slipstream / overtaking)")
## Added by task `03-slipstream` (TD-059, section 4.28). The eligible range of a draft: the rival is ahead on
## the same route by a forward gap of `draft_min_gap_m` to `draft_max_gap_m`, both included, and the lateral
## offset between the two is at most `draft_lateral_tolerance_m`.
@export var draft_min_gap_m: float = 2.0
@export var draft_max_gap_m: float = 8.0
@export var draft_lateral_tolerance_m: float = 0.8
## A draft earns this much FLOW per second of race time once it has lasted `draft_delay_seconds` without a
## break.
@export var draft_flow_per_second: int = 3
@export var draft_delay_seconds: float = 0.5
## The most FLOW of one continuous encounter. An encounter is over, and a new one may begin, when the racer
## has been outside the eligible range for `draft_renewal_seconds` without a break.
@export var draft_encounter_cap_flow: int = 12
@export var draft_renewal_seconds: float = 2.0

@export_group("Pack values (01 Powerstep; the Powerstep row of Perfect actions)")
## Base FLOW of each unique qualified transition.
@export var powerstep_flow: int = 10
## A qualified transition within this race time of the previous one extends the chain; a longer gap discards
## the chain and its charge.
@export var powerstep_chain_gap_seconds: float = 1.8
## The qualified transitions that raise the tier of a chain; a further one raises nothing.
@export var powerstep_max_transitions: int = 3
## The speed multiplier of the mini-turbo of a chain of 1, 2 and 3 qualified transitions (Powerstep, Hyperstep,
## Gold Step), and how long it lasts.
@export var powerstep_tier_multipliers: PackedFloat64Array = PackedFloat64Array([1.08, 1.15, 1.25])
@export var powerstep_tier_seconds: PackedFloat64Array = PackedFloat64Array([0.8, 1.2, 1.8])
## A cashout is refused for this race time after the previous mini-turbo ends.
@export var powerstep_lockout_seconds: float = 1.5

@export_group("Plan values (TD-044, TD-049, TD-050), not pack values")
## Records that the skill log of a race keeps; when it is full the oldest record goes.
@export var skill_log_capacity: int = 512
## The challenge window of a Powerstep: a lane change with E held qualifies only if it starts in this race time
## up to and including the last safe initiation of the dodge. At least `perfect_window_seconds`.
@export var powerstep_challenge_window_seconds: float = 0.4
## The forward speed commitment of a skid: the strongest speed multiplier is multiplied by this factor for
## `powerstep_commitment_seconds` after the lane change of the skid has completed.
@export var powerstep_commitment_factor: float = 0.97
@export var powerstep_commitment_seconds: float = 0.3
## What a cashout gives. The default, the tables of 01, is provisional until the A/B of task
## 02-skilled-vs-safe (docs/FLOW_SYSTEM.md section 15).
@export var powerstep_cashout_variant: CashoutVariant = CashoutVariant.MINI_TURBO_AND_FLOW
## The FLOW that a `FLOW_ONLY` cashout of 1, 2 and 3 qualified transitions grants.
@export var powerstep_flow_only_cashout_flow: PackedInt32Array = PackedInt32Array([8, 24, 60])
## The small landing penalty of a marked drop (01 "Perfect actions"): a racer that lands on the eligible landing
## surface of a launch without a perfect landing keeps this share of its forward speed.
@export var landing_penalty_speed_factor: float = 0.85
## Added by task `03-slipstream` (TD-059): two racers whose heights differ by more than this are on different
## levels, and the one behind does not draft the other (01 "Slipstream / overtaking": no reward "around
## incompatible branch levels"). The standing height of the racer volume.
@export var draft_level_tolerance_m: float = 1.8

## Reasons why these values cannot run a race. Empty when they can. A duration that is not a finite number is
## reported alone.
func problems() -> PackedStringArray
```

```gdscript
class_name BoostState
extends RefCounted
## Implemented by task `02-flow-meter-boost`. The boost of one racer (01 "Boost and Overdrive"): which boost runs,
## how many ticks it still lasts, and how many ticks of the common cooldown after it remain. Part of
## `FlowComponent` and of the canonical bytes.

## `NONE`: no boost runs. Appended to, never renumbered: the canonical bytes hold the value.
enum Kind { NONE, BOOST, OVERDRIVE }

const KIND_COUNT: int = 3

var kind: Kind = Kind.NONE
## Ticks of the running boost still to come, the current one included; 0 without a boost.
var ticks_left: int = 0
## Ticks at whose start a press is still refused because a boost ended; 0 when none remain.
var cooldown_ticks_left: int = 0

## True while a boost or an Overdrive runs.
func is_active() -> bool

func copy_from(other: BoostState) -> void

## Appends the state in the canonical byte layout: the kind (u8), then the two counts (s64).
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a state that the economy
## cannot reach: a kind that does not exist, a negative count, a running boost without ticks or ticks without
## a boost, or a cooldown while a boost runs.
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name RewardGroup
extends RefCounted
## Implemented by task `02-flow-meter-boost`. One reward group of 01 "Prevent double-dipping": the grants of one
## hazard clear or of one launch share it. The combo steps once per group, and every grant of the group is
## multiplied by the tier of its first grant. Part of `FlowComponent` and of the canonical bytes.

## `HAZARD`: the grants of one hazard clear (Powerstep and a perfect dodge or slide); the group pays its highest
## base once. `LAUNCH`: a ramp trick and its landing; the group pays the sum of their bases up to
## `FlowConfig.launch_group_base_cap_flow`. Every group pays at most `FlowConfig.group_cap_flow` after the
## multiplier. Appended to, never renumbered.
enum Kind { HAZARD, LAUNCH }

const KIND_COUNT: int = 2

## The id that the course gives the opportunity family, from 0.
var group_id: int = 0
var kind: Kind = Kind.HAZARD
## The combo multiplier of the first grant: the tier before the combo stepped for this group.
var multiplier: int = 1
## `HAZARD`: the highest base of its grants. `LAUNCH`: the sum of their bases, before the cap.
var base_flow: int = 0
## FLOW that the group has credited after the multiplier and the caps: what it paid, and what a full meter cut
## off. A later grant of the group pays only what exceeds it.
var credited_flow: int = 0

static func create(id: int, group_kind: Kind, tier: int) -> RewardGroup

func copy_from(other: RewardGroup) -> void

## Appends the group in the canonical byte layout: id (s64), kind (u8), multiplier, base and credit (s64).
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a value that a field cannot
## have: a kind that does not exist, a negative id or amount, a multiplier below 1.
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name FlowComponent
extends RefCounted
## Implemented by task `02-flow-meter-boost`; `powerstep` by task `02-powerstep-chain` (TD-049). The FLOW state of
## one racer after one tick (01 "FLOW economy", "Boost and Overdrive", "Powerstep"): the meter, the combo and its
## grace, the ledger of paid reward keys with the reward group of each, the reward groups paid from, the boost
## and the Powerstep. Part of `RacerState` and of the canonical bytes, so a restore or a replay can never pay a
## key twice. `FlowEconomy` changes it inside `RaceSimulation.step`; presentation reads a copy and never writes.

## Bound of the ledger and of the groups: a grant beyond it is refused, and `read_from` refuses more (TD-044).
const MAX_LEDGER_ENTRIES: int = 4096
## The group of a passive grant in the ledger: it belongs to no reward group.
const NO_GROUP: int = -1

## 0 to `FlowConfig.meter_max_flow`.
var meter: int = 0
## Qualifying events since the combo started: one per reward group.
var combo_count: int = 0
## Ticks until the combo expires: above 0 exactly while `combo_count` is.
var grace_ticks_left: int = 0
## The paid reward keys (`SkillActionId.key()`) in the order of payment, and the reward group of each
## (`NO_GROUP` for a passive grant).
var ledger_keys: PackedInt64Array = PackedInt64Array()
var ledger_groups: PackedInt64Array = PackedInt64Array()
## The reward groups of the ledger, in the order of their first grant.
var groups: Array[RewardGroup] = []
var boost: BoostState = BoostState.new()
## The chain, the mini-turbo, the lockout and the skid of 01 "Powerstep" (section 4.24).
var powerstep: PowerstepState = PowerstepState.new()

## True if the reward of this key has been paid in this race.
func has_key(key: int) -> bool

## The reward group with this id, or null if no grant of it has been paid.
func group_of(group_id: int) -> RewardGroup

func copy_from(other: FlowComponent) -> void

## Appends the state in the canonical byte layout: the meter, the combo, the grace, the ledger (its length,
## then each key with its group), the groups (their count, then each group) and the boost. Empty: 49 bytes.
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a state that the economy
## cannot reach (TD-047 item 2).
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name SkillEvent
extends RefCounted
## Implemented by task `02-flow-meter-boost`. One grant that a FLOW source hands to the economy (01
## "Implementation contracts"): the stable identity of the reward, its reward group and its base FLOW. Plain
## data, decided inside `RaceSimulation.step` by a source of the simulation; `FlowEconomy.grant` decides what it
## pays.

## `SKILL`: a qualifying skill action; it is multiplied by the combo tier and steps the combo once per reward
## group. `PASSIVE`: a token or draft gain; never multiplied and never a change of the combo (01). Appended to,
## never renumbered.
enum Kind { SKILL, PASSIVE }

const KIND_COUNT: int = 2

## `SkillActionId.key()` of the reward: race, racer, opportunity and action.
var key: int = SkillActionId.INVALID_KEY
## The reward group of the opportunity, from 0; `FlowComponent.NO_GROUP` for a passive grant.
var group_id: int = FlowComponent.NO_GROUP
var group_kind: RewardGroup.Kind = RewardGroup.Kind.HAZARD
## FLOW before the multiplier and the caps.
var base_flow: int = 0
var kind: Kind = Kind.SKILL

## A qualifying skill action of a reward group.
static func skill(reward_key: int, group: int, kind_of_group: RewardGroup.Kind,
		base: int) -> SkillEvent

## A passive gain, such as a token: no group, no multiplier, no combo.
static func passive(reward_key: int, base: int) -> SkillEvent
```

```gdscript
class_name SkillLogEntry
extends RefCounted
## Implemented by task `02-flow-meter-boost`. One plain record of the skill log (`SkillLog`): a grant, a refused
## grant, a BOOST press, a crash or the expiry of a combo, with its outcome, its reason and the amounts. Part of
## no state and of no hash.

var tick: int = 0
var slot: int = 0
## `SkillActionId.key()` of a grant; `SkillActionId.INVALID_KEY` for every other record.
var key: int = SkillActionId.INVALID_KEY
## The reward group of a grant; `FlowComponent.NO_GROUP` for every other record.
var group_id: int = FlowComponent.NO_GROUP
## One of the `OUTCOME_` values of `SkillLog`.
var outcome: StringName = &""
## One of the `REASON_` values of `SkillLog`.
var reason: StringName = &""
## The base FLOW of a grant, before the multiplier and the caps.
var base_flow: int = 0
## The combo multiplier that a skill grant used; 1 for a passive grant, 0 for other records.
var multiplier: int = 0
## FLOW that the record added (a grant, positive) or took (a boost, an Overdrive, a crash: negative); else 0.
var flow_change: int = 0
## The meter and the combo after the record.
var meter_after: int = 0
var combo_after: int = 0
## A record of `SkillActionValidator` (task `02-perfect-dodge-slide`): the opportunity, the race tick in which the
## action made its first move, and its last safe initiation (TD-048). -1 on every other record, and for a last
## safe initiation that does not exist or lies beyond the horizon.
var opportunity_id: int = -1
var start_tick: int = -1
var last_safe_tick: int = -1
## A Powerstep record (task `02-powerstep-chain`, TD-049): the charge after a qualified transition, the tier of a
## release (the charge that it cashed out or consumed) or of an expired chain; 0 on every other record.
var tier: int = 0
## An accepted cashout of the variant `mini_turbo`: the multiplier of its mini-turbo and its ticks; 0 on every
## other record.
var turbo_multiplier: float = 0.0
var turbo_ticks: int = 0

func copy_from(other: SkillLogEntry) -> void
```

```gdscript
class_name SkillLog
extends RefCounted
## Implemented by task `02-flow-meter-boost`; the Powerstep outcomes and reasons by task `02-powerstep-chain`
## (TD-049). The bounded skill log of one race (`docs/plans/PHASE_02.md` section 3 item 3; TD-044 item 7): one
## plain record for every grant and every refusal, every BOOST press, every crash deduction, every expiry of a
## combo, every release of E and every expiry of a Powerstep chain, each with a reason. Read by tests and by the
## debug read-out. Part of no state, no snapshot and no hash. When it is full, a new record replaces the oldest
## one and `dropped_count` grows. A restore discards the records of the ticks that it undoes.

## What a record is.
const OUTCOME_GRANTED: StringName = &"granted"
const OUTCOME_REFUSED: StringName = &"refused"
## A BOOST press that started a boost or an Overdrive.
const OUTCOME_ACTIVATED: StringName = &"activated"
const OUTCOME_CRASH: StringName = &"crash"
const OUTCOME_COMBO_EXPIRED: StringName = &"combo_expired"
## A release of E (docs/FLOW_SYSTEM.md section 15): a cashout, or its refusal.
const OUTCOME_CASHOUT: StringName = &"powerstep_cashout"
## A Powerstep chain and its charge were discarded without a cashout.
const OUTCOME_CHAIN_EXPIRED: StringName = &"chain_expired"
## Added by task `03-slipstream` (TD-059, section 4.28): a change of the slipstream of a racer. Its reason is
## `started`, the cause of an end (`capped`, `finished` or one of the four below), or the reason for which a
## rival inside the gap and the lateral tolerance pays nothing.
const OUTCOME_DRAFT: StringName = &"draft"

## Reasons of a grant: paid in full; less because the group had paid part of it already; less because of a
## group cap; less or nothing because the meter was full.
const REASON_PAID: StringName = &"paid"
const REASON_SHARED: StringName = &"shared"
const REASON_CAPPED: StringName = &"capped"
const REASON_METER_FULL: StringName = &"meter_full"
## Reasons of a refused grant.
const REASON_DUPLICATE: StringName = &"duplicate"
const REASON_INVALID: StringName = &"invalid"
const REASON_WRONG_RACER: StringName = &"wrong_racer"
const REASON_LEDGER_FULL: StringName = &"ledger_full"
const REASON_FINISHED: StringName = &"finished"
const REASON_NOT_RACING: StringName = &"not_racing"
const REASON_NO_SUCH_RACER: StringName = &"no_such_racer"
## Reasons of a BOOST press.
const REASON_BOOST: StringName = &"boost"
const REASON_OVERDRIVE: StringName = &"overdrive"
const REASON_NOT_ENOUGH_FLOW: StringName = &"not_enough_flow"
const REASON_BOOST_ACTIVE: StringName = &"boost_active"
const REASON_OVERDRIVE_ACTIVE: StringName = &"overdrive_active"
const REASON_COOLDOWN: StringName = &"cooldown"
const REASON_RECOVERING: StringName = &"recovering"
## Reasons of a crash: the recovery that it starts.
const REASON_MINOR: StringName = &"minor"
const REASON_MAJOR: StringName = &"major"
const REASON_FALL: StringName = &"fall"
## Reason of an expiry.
const REASON_GRACE_ENDED: StringName = &"grace_ended"
## Reasons of a release of E: a cashout that started the mini-turbo of its tier, or that granted FLOW instead
## (`FlowConfig.CashoutVariant`); refused without a chain, while a mini-turbo runs, or in a tick that began in
## the lockout (the last two consume the chain, TD-049).
const REASON_MINI_TURBO: StringName = &"mini_turbo"
const REASON_FLOW_ONLY: StringName = &"flow_only"
const REASON_EMPTY_CHAIN: StringName = &"empty_chain"
const REASON_MINI_TURBO_ACTIVE: StringName = &"mini_turbo_active"
const REASON_LOCKOUT: StringName = &"lockout"
## Reason of the expiry of a chain whose last qualified transition is more than the chain gap old (a crash and
## a finish give their own reasons).
const REASON_GAP: StringName = &"gap"
## Added by task `03-slipstream` (TD-059): reasons of a `draft` record. The draft has lasted the delay; no
## rival is inside the gap and the lateral tolerance any more; the rival there is on another route, on another
## level, or behind a solid proxy.
const REASON_STARTED: StringName = &"started"
const REASON_OUT_OF_RANGE: StringName = &"out_of_range"
const REASON_OTHER_ROUTE: StringName = &"other_route"
const REASON_OTHER_LEVEL: StringName = &"other_level"
const REASON_WALL: StringName = &"wall"

## A capacity below 1 counts as 1.
func _init(capacity: int) -> void

func capacity() -> int

## Records held now.
func size() -> int

## Records that a newer one has replaced since the log was made or cleared.
func dropped_count() -> int

## Keeps the record (the log owns it from now on).
func append(entry: SkillLogEntry) -> void

## Copies of the records held, oldest first.
func entries() -> Array[SkillLogEntry]

## Removes the records of this tick and of every later tick, newest first.
func discard_from_tick(tick: int) -> void

func clear() -> void
```

```gdscript
class_name FlowChange
extends RefCounted
## Implemented by task `02-flow-meter-boost`; `PERFECT_ACTION` by task `02-perfect-dodge-slide` (TD-048); the five
## Powerstep kinds and `detail` by task `02-powerstep-chain` (TD-049); `SKILL_MISSED` and `LANDING_PENALTY` by
## task `02-trick-landing` (TD-050: the id of the opportunity as `amount`, the window or the reason as `cause`).
## One change of the FLOW state of a racer in the current tick, which the race publishes as an event
## (`RaceEvents`, section 4.16). `FlowEconomy` lists them in the order in which they happen, and
## `SkillActionValidator` its accepted perfect actions and the changes of a launch; the race sorts them by the
## order of the catalogue.

## The kinds in the order of their event types in `RaceEvents.FLOW_TYPES`. Appended to, never renumbered.
## `TRANSFER_STARTED`, `GRIND_ENDED` and `GRIND_STARTED` by task `03-rail-grinding` (TD-058: the id of the
## transfer or the rail as `amount`, the tag of the event as `cause`); `GrindJudge` lists them (section 4.27).
enum Kind {
	GRANTED, COMBO_CHANGED, COMBO_EXPIRED, BOOST_STARTED, BOOST_ENDED, OVERDRIVE_STARTED,
	OVERDRIVE_ENDED, FLOW_LOST, PERFECT_ACTION, SKID_STARTED, POWERSTEP_QUALIFIED,
	POWERSTEP_CASHOUT, CHAIN_EXPIRED, MINI_TURBO_ENDED, SKILL_MISSED, LANDING_PENALTY,
	TRANSFER_STARTED, GRIND_ENDED, GRIND_STARTED, DRAFT_STARTED, DRAFT_ENDED,
}

var kind: Kind = Kind.GRANTED
## The FLOW paid; the combo after the change; the combo that expired; the FLOW spent; the FLOW that a crash
## removed; 0 for an end; the id of the skill opportunity of a perfect action; the lane that a skid changes into;
## the charge after a qualified transition; the tier cashed out; the charge discarded; the tier of the mini-turbo
## that ended.
var amount: int = 0
## Why: a reason of `SkillLog`, or `FlowEconomy.CAUSE_STEP` or `FlowEconomy.CAUSE_EXPIRED`; the kind of a
## perfect action, `perfect_dodge` or `perfect_slide`; `pressed` or `queued` for a skid; the tier tag of a
## qualified transition; `mini_turbo` or `flow_only` for a cashout.
var cause: StringName = &""
## `SkillActionId.key()` of a grant; `SkillActionId.INVALID_KEY` otherwise.
var key: int = SkillActionId.INVALID_KEY
## A second tag of the event, or "": `POWERSTEP_CASHOUT` carries the tag of its tier.
var detail: StringName = &""

static func create(change_kind: Kind, change_amount: int, change_cause: StringName,
		reward_key: int = SkillActionId.INVALID_KEY, change_detail: StringName = &"") -> FlowChange
```

```gdscript
class_name FlowEconomy
extends RefCounted
## Implemented by task `02-flow-meter-boost`. The rules of the FLOW economy (01 "FLOW economy", "Boost and
## Overdrive"; docs/FLOW_SYSTEM.md; TD-044 to TD-047): grants, the combo and its grace, boost and Overdrive, the
## strongest speed multiplier, the crash rules and the finish. It changes the `FlowComponent` of one racer at a
## time inside `RaceSimulation.step`, keeps a record of every grant, refusal, BOOST press, crash and expiry in the
## skill log, and lists the changes that the race publishes as events. No node, no clock, no random source. A
## race builds one at set-up, with the durations converted once for its tick rate.
##
## One tick of one racer (TD-044 item 2): `begin`; `before_movement`; `speed_multiplier` for its movement;
## `crash` if the movement reported a hit or a fall; `start_skid`, `grant` and `add_qualified_transition` as the
## validator and the sources decide; `after_movement`; `finish` if the racer crossed the finish gate; `changes`.
## The Powerstep parts (chain, cashout, mini-turbo, lockout, skid) by task `02-powerstep-chain` (TD-049).

## Causes of a change that are no reason of the log: the combo stepped, a boost ran out.
const CAUSE_STEP: StringName = &"step"
const CAUSE_EXPIRED: StringName = &"expired"
## Causes of a skid: a press started its lane change in this tick, or a queued shift did, whose first move is in
## the next tick.
const CAUSE_PRESSED: StringName = &"pressed"
const CAUSE_QUEUED: StringName = &"queued"
## The tags of the chain tiers from tier 1 (01: "call the gold Powerstep tier Gold Step in UI").
const TIER_TAGS: Array[StringName] = [&"powerstep", &"hyperstep", &"gold_step"]

## `config` must have no problems; the economy keeps a copy, so a later change of it does not reach the race.
## Without `skill_log` the economy keeps a log of its own.
func _init(config: FlowConfig, simulation: SimulationConfig, race_id: int,
		skill_log: SkillLog = null) -> void

func get_config() -> FlowConfig

func get_log() -> SkillLog

## The durations in ticks for the rate of the race: nearest tick, at least one.
func grace_ticks() -> int

func boost_ticks() -> int

func overdrive_ticks() -> int

func cooldown_ticks() -> int

## The Powerstep durations in ticks (TD-049): the chain gap, the lockout after a mini-turbo and the speed
## commitment after the lane change of a skid.
func chain_gap_ticks() -> int

func lockout_ticks() -> int

func commitment_ticks() -> int

## The ticks of the mini-turbo of a chain tier (1 to `powerstep_max_transitions`); 0 for a tier that does not
## exist.
func turbo_ticks(tier: int) -> int

## The speed multiplier of the mini-turbo of a chain tier; 1.0 for a tier that does not exist.
func turbo_multiplier(tier: int) -> float

## The tag of a chain tier for the events: `powerstep`, `hyperstep` or `gold_step`; "" for no tier.
static func tier_tag(tier: int) -> StringName

## Starts the FLOW part of the tick of one racer: what follows is recorded for this tick and slot.
func begin(tick: int, slot: int) -> void

## The changes since `begin`, in the order in which they happened. Emptied by the next `begin`.
func changes() -> Array[FlowChange]

## True if `before_movement` judged a release of E in the current tick of the racer (`begin` clears it): the
## validator then ends the Powerstep of every attempt that started before it (TD-049 item 3; added by task
## `02-powerstep-chain-fix1-1`).
func released() -> bool

## Before the movement, with the input of the racer: the grace runs down and the combo expires at 0; the
## cooldown and the lockout run down; a chain whose gap ran out expires (`gap`); then a BOOST press starts a
## boost or an Overdrive, or is refused with its reason (TD-045 item 5); then a release of E is judged: a
## cashout, a refusal, or nothing without a chain (TD-049).
func before_movement(flow: FlowComponent, input: InputFrame, recovering: bool) -> void

## The multipliers of the FLOW speed sources of the racer that are active now: a boost or an Overdrive, and a
## mini-turbo.
func active_multipliers(flow: FlowComponent) -> PackedFloat64Array

## The strongest active speed multiplier of the racer (01), 1.0 without one, times the speed commitment of a
## skid while it applies (TD-049). The movement caps the speed.
func speed_multiplier(flow: FlowComponent) -> float

## The factor of the speed commitment in this tick: `powerstep_commitment_factor` in the `commitment_ticks()`
## ticks after the lane change of a skid has completed, 1.0 otherwise.
func commitment_factor(flow: FlowComponent) -> float

## The strongest of the multipliers, and 1.0 if none is above it. A value that is not a finite number counts
## as none. Sources never multiply with each other (01).
static func strongest_multiplier(active: PackedFloat64Array) -> float

## The combo multiplier for this many prior qualifying events: the tier of 01, at most the cap.
func tier_multiplier(prior_events: int) -> int

## A hit or a fall (TD-046): the combo is reset, a running boost or Overdrive ends and its cooldown starts, and
## the meter keeps `floor(meter * (100 - crash_deduction_percent) / 100)`.
func crash(flow: FlowComponent, cause: StringName) -> void

## One grant of the current tick (TD-044 items 3 to 5). Returns the FLOW that it paid.
func grant(flow: FlowComponent, event: SkillEvent) -> int

## Records a grant that pays nothing for a reason that the caller decided. `flow` may be null.
func refuse(event: SkillEvent, reason: StringName, flow: FlowComponent) -> void

## After the movement and the grants: a running boost counts down, and in its last tick it ends and its
## cooldown starts.
func after_movement(flow: FlowComponent) -> void

## The racer crossed the finish gate (TD-046 item 3): combo, grace, boost, cooldown and the whole Powerstep state
## are reset; the meter stays.
func finish(flow: FlowComponent) -> void

## A skid started (a lane change on the ground with E held, called by the validator). `lane_change_ticks_left`
## counts the ticks from this one to the one that completes the lane change; the commitment follows it. A new
## skid replaces a running one.
func start_skid(flow: FlowComponent, lane_change_ticks_left: int, target_lane: int, queued: bool) -> void

## A qualified transition whose Powerstep grant `grant` accepted: it extends or starts the chain and gains one
## charge, at most `powerstep_max_transitions`; the chain gap counts from this tick.
func add_qualified_transition(flow: FlowComponent, opportunity_id: int) -> void

## A passive grant of one token of `FlowConfig.token_flow` (no token exists before Phase 04).
func token_event(reward_key: int) -> SkillEvent
```

What the task changed in classes of earlier sections:

| Class | Change | Why |
|---|---|---|
| `RacerState` | Gains `flow: FlowComponent`, written after `did_not_finish` (section 4.4) | Plan section 3 item 2: FLOW, combo, boost and the ledger are part of the state and its bytes (TD-047) |
| `RaceSetup` | Gains `flow: FlowConfig`; `speed_scales` replaces `speed_multipliers` (section 4.6) | TD-044, TD-045 |
| `RaceSimulation` | `SNAPSHOT_VERSION` 2; the FLOW part of the tick (TD-044 item 2); `get_flow_config()`, `get_skill_log()`, `get_skill_log_dropped()`, `submit_skill_event()`; `restore` checks the FLOW state (section 4.6) | TD-044 to TD-047 |
| `RaceEvents` | Eight FLOW types appended to `ORDER`; `FLOW_TYPES` (section 4.16) | TD-047 |

### 4.23 Perfect dodge and perfect slide: the skill opportunities and the validator of task `02-perfect-dodge-slide`

The decision is TD-048 (opportunities as course data, the last safe initiation by a swept formula, the window, the
speed rule, the attempts in the state, snapshot version 3). The rules as built, with their clauses of 01 and
their tests, are [`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md) section 14. The four classes live in `scripts/flow`
(layer S, R12): they refer to `scripts/core` and `scripts/movement` only (`HazardField.sweep_entry`,
`MovementParams`, `MotionState`, the event bits of `MovementIntegrator`), and `scripts/race` refers to them.
None is a node, none reads a clock or a device and none draws a random number. Data:
`resources/maps/greybox_opportunities.tres` (41 opportunities, written by `tests/flow/write_opportunities.gd`),
referenced by `resources/maps/greybox_course.tres`; the three tunables are in `resources/flow/flow_config.tres`
(section 4.22). `SkillOpportunity` carries the name of 01 "Implementation contracts" ("SkillOpportunity"),
`SkillActionValidator` the name of MASTER section 15; `SkillOpportunitySet` (the opportunities of one course) and
`SkillState` (the attempts of one racer, kept in the state so that a restore or a replay judges and pays every
attempt once) are equivalents that split what they need. The keys use `SkillActionId` (section 4.8) with the
opportunity id and the action codes of `SkillOpportunity.ACTION_CODES`: 1 for a dodge, 2 for a slide; later
sources append their codes.

```gdscript
class_name SkillOpportunity
extends Resource
## Implemented by task `02-perfect-dodge-slide`. One authored skill opportunity of a course (01 "Perfect
## actions": unique id, expected action, approach trigger, clearance boundary, direction, route and eligible
## surfaces; docs/FLOW_SYSTEM.md section 14.2; TD-048). Data: the opportunity set of a course under
## resources/maps/. `SkillActionValidator` judges the actions that racers start while it is live.

## The expected action. Appended to, never renumbered.
enum Action { DODGE, SLIDE }

const ACTION_COUNT: int = 2
## The action codes of `SkillActionId` for the reward of each action.
const ACTION_CODES: PackedInt32Array = [1, 2]
## Added by task `02-powerstep-chain` (TD-049): the action code of the Powerstep reward of a dodge opportunity,
## and of the FLOW of a `flow_only` cashout keyed by the last qualified opportunity of its chain.
const POWERSTEP_ACTION_CODE: int = 3
const CASHOUT_ACTION_CODE: int = 4
const SURFACE_GROUND: StringName = &"ground"

## Stable id, unique in the course; part of the reward key.
@export var id: int = 0
@export var action: Action = Action.DODGE
## The route of the opportunity (one route in Phase 02).
@export var route_id: int = 0
## The approach trigger: the opportunity is live for a racer whose position along the route is at least this,
## in metres.
@export var approach_s: float = 0.0
## The clearance boundary: the racer has fully cleared it when the rear of its volume (`s - racer_length / 2`)
## is at or beyond this, in metres.
@export var clearance_s: float = 0.0
## The lanes of the hazard: an action is matched when it starts in one of them.
@export var lanes: PackedInt32Array = PackedInt32Array()
## The direction of a dodge: the lanes that its lane change must lead into. Empty for a slide.
@export var target_lanes: PackedInt32Array = PackedInt32Array()
## The surfaces on which the action may start.
@export var surfaces: Array[StringName] = [SURFACE_GROUND]
## The collision proxies of the hazard.
@export var proxy_ids: PackedInt32Array = PackedInt32Array()
## The reward group of the hazard clear (01 "Prevent double-dipping").
@export var group_id: int = 0

## The action code of the reward key.
func action_code() -> int

## Reasons why a race cannot use this opportunity on a course with these proxy ids and lanes.
func problems(proxy_ids_of_course: PackedInt64Array, lane_count: int) -> PackedStringArray
```

```gdscript
class_name SkillOpportunitySet
extends Resource
## Implemented by task `02-perfect-dodge-slide`; `launches` by task `02-trick-landing` (TD-050). The skill
## opportunities of one course (docs/FLOW_SYSTEM.md sections 14.2 and 16): authored data under resources/maps/,
## referenced by the course (`RaceCourse.opportunity_set`).

## The course that the opportunities were authored for.
@export var course_id: StringName = &""
@export var opportunities: Array[SkillOpportunity] = []
## The marked launches with their eligible landing surfaces (section 4.25): the ramp of each is part of the ground
## of the course, and its trick and its landing are two opportunities.
@export var launches: Array[LaunchOpportunity] = []

## Reasons why a race cannot use the set on a course with these proxy ids and lanes: the problems of every
## opportunity and launch, an empty entry, an id that stands twice (the ids of the opportunities, of the tricks
## and of the landings are one name space), and a launch whose reward group is also the group of a hazard
## opportunity or of another launch.
func problems(proxy_ids_of_course: PackedInt64Array, lane_count: int) -> PackedStringArray
```

```gdscript
class_name SkillState
extends RefCounted
## Implemented by task `02-perfect-dodge-slide` (TD-048); the Powerstep flag by task `02-powerstep-chain`
## (TD-049). The skill attempts of one racer: one entry per skill opportunity whose action the racer has started
## in this race, with the tick of the start, the last safe initiation, the verdict of `SkillActionValidator`,
## whether it is resolved and whether its Powerstep is open (E held when it started and not released since; task
## `02-powerstep-chain-fix1-1`). Part of `RacerState` and of the canonical
## bytes, so a restore or a replay judges and resolves every attempt exactly once. The entries are kept for the
## whole race: a second action on an opportunity is a `duplicate`.

## Bound of the entries; `read_from` refuses more.
const MAX_ENTRIES: int = 4096
## The verdicts of `SkillActionValidator.Verdict`: their number, and the two that `read_from` checks against the
## last safe tick (plain numbers: `scripts/flow` keeps the state apart from the rules).
const VERDICT_COUNT: int = 3
const VERDICT_IN_WINDOW: int = 0
const VERDICT_LATE: int = 2
## The bytes of one entry and of an empty state.
const ENTRY_BYTES: int = 27
const EMPTY_BYTES: int = 4

## Per entry, in the order in which the attempts started: the opportunity id, the race tick of the first move of
## the action, the last safe initiation (-1 if none), the verdict, 1 once the attempt is resolved, and 1 if E was
## held when it started and has not been released since (its Powerstep is open, TD-049; the validator sets 0 when
## E is released before the attempt resolves).
var opportunity_ids: PackedInt64Array = PackedInt64Array()
var start_ticks: PackedInt64Array = PackedInt64Array()
var last_safe_ticks: PackedInt64Array = PackedInt64Array()
var verdicts: PackedByteArray = PackedByteArray()
var resolved: PackedByteArray = PackedByteArray()
var powerstep: PackedByteArray = PackedByteArray()

func size() -> int

## The entry of an opportunity, or -1.
func index_of(opportunity_id: int) -> int

## Appends an unresolved attempt; `with_powerstep` if E was held when it started. Returns its index, or -1 if the
## state is full.
func add(opportunity_id: int, start_tick: int, last_safe_tick: int, verdict: int,
		with_powerstep: bool = false) -> int

func is_resolved(index: int) -> bool

## True if E was held when the attempt at `index` started and has not been released since.
func is_powerstep(index: int) -> bool

func copy_from(other: SkillState) -> void

## Appends the state in the canonical byte layout: the number of entries (s32), then per entry the opportunity
## id, the start tick and the last safe tick (s64 each), the verdict, the resolved flag and the Powerstep flag
## (u8 each).
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a state that the validator
## cannot reach: more than `MAX_ENTRIES` entries, a negative opportunity id or start tick, an opportunity that
## stands twice, a last safe tick that is neither -1 nor at or after the start, a verdict that does not exist, a
## late verdict with a last safe tick, an in-window one without, or a resolved or Powerstep flag other than 0 and
## 1.
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name SkillActionValidator
extends RefCounted
## Implemented by task `02-perfect-dodge-slide`; the Powerstep transition by task `02-powerstep-chain` (TD-049).
## Perfect dodge, perfect slide and the qualified transition of a Powerstep (01 "Perfect actions", "Powerstep";
## docs/FLOW_SYSTEM.md sections 14 and 15; TD-048, TD-049). Inside `RaceSimulation.step`, after the movement of a
## racer and the crash rules, it matches the lane changes and slides that the racer started in the tick to the
## live skill opportunities of the course, judges each matched action once against its last safe initiation, and
## resolves every open attempt of the racer: a hit or a fall ends it unpaid; the clearance boundary pays an
## action that started inside the perfect window through `FlowEconomy.grant`. A lane change on the ground with E
## held is a skid (`FlowEconomy.start_skid`); matched to a dodge opportunity, it qualifies once its lane change has
## completed and the racer has cleared the hazard, if it started inside the challenge window and E has stayed down
## since it started (01 "Perfect actions": "Complete qualified transition while modifier held"): the Powerstep
## grant shares the reward group of the dodge and the chain gains one charge
## (`FlowEconomy.add_qualified_transition`). A release of E before that ends the Powerstep of the attempt, not its
## dodge. Every outcome is a record of the skill log with its reason. No node, no clock, no random source.
##
## The last safe initiation is computed, not fixed: from the racer's position at the start of the first tick of
## the action and its forward speed after that tick, held constant, the validator sweeps the racer volume of the
## action started 0, 1, 2 ... ticks later against the proxies of the opportunity with `HazardField.sweep_entry`,
## at the race ticks of their schedules. The last start that meets no proxy before the clearance boundary is the
## last safe initiation; the perfect window is the `seconds_to_ticks(perfect_window_seconds)` ticks up to and
## including it, the challenge window of a Powerstep the `seconds_to_ticks(powerstep_challenge_window_seconds)`.
##
## Since task `02-trick-landing` (TD-050): the aerial trick and the perfect landing of the marked launches
## (`SkillOpportunitySet.launches`; docs/FLOW_SYSTEM.md section 16) are judged by a `LaunchJudge` that the
## validator owns (section 4.25): `take_air_press` before the movement, `after_launch` after it and
## `finish_launch` at the finish, with the outcomes `trick`, `perfect_landing` and `landing_penalty`.

## The verdict of a matched action. Appended to, never renumbered: `SkillState` holds it.
enum Verdict { IN_WINDOW, EARLY, LATE }

const NO_TICK: int = -1
## The outcome of a record, and the tag of a `perfect_action` event, for each `SkillOpportunity.Action`.
const OUTCOME_PERFECT_DODGE: StringName = &"perfect_dodge"
const OUTCOME_PERFECT_SLIDE: StringName = &"perfect_slide"
const OUTCOMES: Array[StringName] = [OUTCOME_PERFECT_DODGE, OUTCOME_PERFECT_SLIDE]
## The outcome of a record of a lane change with E held (TD-049).
const OUTCOME_POWERSTEP: StringName = &"powerstep"
## Reasons of a record: paid (`granted`); accepted at a full meter, combo progress only; a second action on the
## opportunity, or a key already paid; safe outside the window; harmed (a hit or a fall) before the clearance
## boundary; no longer low, or back in a lane of the hazard, before it. A grant that the economy refuses for a
## full ledger or as invalid keeps the economy's reason.
const REASON_GRANTED: StringName = &"granted"
const REASON_METER_FULL_COMBO_ONLY: StringName = &"meter_full_combo_only"
const REASON_DUPLICATE: StringName = &"duplicate"
const REASON_OUTSIDE_WINDOW: StringName = &"outside_window"
const REASON_HIT: StringName = &"hit"
const REASON_NOT_CLEARED: StringName = &"not_cleared"
## Reasons of a Powerstep record only: qualified, its grant paying nothing because the perfect dodge of the same
## hazard paid the group (01 "Prevent double-dipping"); no live dodge opportunity matches the lane change; it
## started in the air; it started while the racer was protected after a recovery; E was released after the lane
## change started and before the transition qualified (TD-049 item 3; task `02-powerstep-chain-fix1-1`). A
## qualified transition is `granted` (or `meter_full_combo_only`); `hit` also stands for a lane change that
## started in the tick of a hit or a fall.
const REASON_SHARED: StringName = &"shared"
const REASON_NO_OPPORTUNITY: StringName = &"no_opportunity"
const REASON_AIRBORNE: StringName = &"airborne"
const REASON_PROTECTED: StringName = &"protected"
const REASON_RELEASED: StringName = &"released"
## The outcomes of the records of a marked launch (TD-050), and the tags of its `perfect_action` events: the
## aerial trick, the perfect landing, and the landing penalty of a landing on the eligible landing surface without
## a perfect landing.
const OUTCOME_TRICK: StringName = &"trick"
const OUTCOME_PERFECT_LANDING: StringName = &"perfect_landing"
const OUTCOME_LANDING_PENALTY: StringName = &"landing_penalty"
## Reasons of the records of a launch beside `granted`, `meter_full_combo_only`, `duplicate` (a second press in a
## used window, or a key already paid), `outside_window` (a press outside both windows; for a penalty: the last
## such press came after the trick window), `hit` (a hit or a fall closed the launch) and `finished`
## (`SkillLog`): the launch resolved without a press in that window; the racer came down outside the eligible
## landing surface (no penalty).
const REASON_NO_PRESS: StringName = &"no_press"
const REASON_NOT_ELIGIBLE: StringName = &"not_eligible"
## Added by task `03-rail-grinding` (TD-058, section 4.27; `GrindJudge`). The outcomes of the records of a rail
## and of a route transition, and the tags of their `perfect_action` events: the rail grind of a rail, and the
## perfect route transition of a rail transfer or of a technical connector.
const OUTCOME_RAIL_GRIND: StringName = &"rail_grind"
const OUTCOME_ROUTE_TRANSITION: StringName = &"route_transition"
## Reasons of those records beside `granted`, `meter_full_combo_only`, `duplicate`, `hit` (a hit knocked the
## racer off its rail, or came before it had landed), `finished`, `outside_window` (a lane press towards a rail
## transfer outside its window; a technical connector crossed in the air from a take-off before its window) and
## `not_cleared` (a hop cut a rail transfer short; a second technical connector was crossed before the
## landing): the racer fell before it had landed; it crossed a technical connector on the ground.
const REASON_FELL: StringName = &"fell"
const REASON_NOT_AIRBORNE: StringName = &"not_airborne"

## `economy` is the economy of the race; the validator pays through it and writes into its log. A null set means
## a course without opportunities and without launches. `rails`, `transfers` and `connectors` (task
## `03-rail-grinding`) are the rails, the rail transfers and the connectors of the course.
func _init(opportunity_set: SkillOpportunitySet, hazards: HazardField, params: MovementParams,
		economy: FlowEconomy, simulation: SimulationConfig, race_id: int,
		rails: Array[GrindRail] = [], transfers: Array[RailTransfer] = [],
		connectors: Array[RouteConnector] = []) -> void

## The perfect window in ticks for the rate of the race: nearest tick, at least one.
func window_ticks() -> int

## The challenge window of a Powerstep in ticks: nearest tick, at least one (TD-049).
func challenge_ticks() -> int

## How many ticks ahead a judgement in the race looks at most.
func horizon_ticks() -> int

func opportunity_count() -> int

## The opportunity at `index` of the order of the clearance boundaries.
func opportunity_at(index: int) -> SkillOpportunity

## The place of an opportunity in the order of the clearance boundaries, or -1.
func index_of(opportunity_id: int) -> int

## The `perfect_action` changes of the last `after_movement`, one per accepted grant. The list is the
## validator's own and is emptied by the next `after_movement`.
func changes() -> Array[FlowChange]

## Since task `02-trick-landing`: the ramps of the marked launches of the course, which the race hands to the
## movement; null without a launch.
func ground() -> GroundProfile

func launch_count() -> int

## The launch at `index` of the order of the set.
func launch_at(index: int) -> LaunchOpportunity

## The place of the launch with this trick id (the id of its ramp), or -1.
func launch_index_of(trick_id: int) -> int

## The trick window and the landing window in ticks for the rate of the race (nearest tick, at least one), and
## the ticks from the take-off to the first tick of the trick window of a launch.
func trick_ticks() -> int

func landing_ticks() -> int

func trick_offset_ticks(index: int) -> int

## A JUMP_CONTEXT press of a racer whose launch is open, before the movement of race tick `tick` (01 "Inputs":
## the airborne priority of Space; section 4.10). Returns true if the landing window or the trick window took it;
## the race then keeps it from the movement.
func take_air_press(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> bool

## The launch of a racer after its movement and the crash rules of race tick `tick`: a take-off opens it, a hit
## or a fall closes it unpaid, a landing pays the trick and the perfect landing or applies the landing penalty to
## `motion`.
func after_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent,
		motion: MotionState, bits: int, s0: float, lateral0: float) -> void

## The racer finished: an open launch closes unpaid.
func finish_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> void

## The changes of the last `take_air_press`, `after_launch` or `finish_launch`. The list is the validator's own
## and is emptied by the next of those calls.
func launch_changes() -> Array[FlowChange]

## Added by task `03-rail-grinding` (TD-058, section 4.27). True if the course has a rail or a technical
## connector: the race then keeps a `GrindState` per racer in step and calls `after_grind` in every tick.
func judges_rails() -> bool

## For `RaceSimulation.restore`: whether the course has a rail; the route of a rail (-1 for none); the rail
## that a rail transfer leaves (`GrindState.NONE` for none); whether a technical connector has a transition
## id; and the window of the connector at `index` of the course in ticks (0 for one that is not technical).
func has_rail(rail_id: int) -> bool

func rail_route(rail_id: int) -> int

func transfer_rail(transfer_id: int) -> int

func has_transition(transition_id: int) -> bool

func transition_ticks(index: int) -> int

## The rail and the route transition of a racer after its movement, the crash rules and its launch of race tick
## `tick` (`GrindJudge.after_movement`): `bits` are the events of the movement and `report` its report. A racer
## that has finished (`racing` false) gets no record and no grant.
func after_grind(tick: int, slot: int, grind: GrindState, flow: FlowComponent,
		motion: MotionState, bits: int, report: StepReport, racing: bool) -> void

## The racer finished: an undecided exit from a rail, an open transition and a grind that still runs close
## unpaid.
func finish_grind(tick: int, slot: int, grind: GrindState, flow: FlowComponent) -> void

## The changes of the last `after_grind` or `finish_grind`. The list is the validator's own and is emptied by
## the next of those calls.
func grind_changes() -> Array[FlowChange]

## The last safe initiation of the action of an opportunity, as ticks from `racing_tick`, for a racer that stands
## on the ground at `s` at the start of race tick `racing_tick`, in the centre of `lane` and not changing lane, at
## `speed` held constant; a dodge changes into `target_lane`. `NO_TICK` if no start is safe, or if the hazard is
## not met within `horizon` ticks. An action that starts in `racing_tick` is in the window for 0 to
## `window_ticks() - 1`.
func last_safe_offset(opportunity_id: int, racing_tick: int, s: float, speed: float, lane: int,
		target_lane: int, horizon: int) -> int

## One tick of one racer, after its movement and the crash rules. `bits` are the events of the movement; `s0`,
## `lateral0` and `protected0` are its position along and across the route and its protection at the start of
## the tick. `tick` is the race tick, `racing_tick` the race time in ticks. E counts as held when
## `flow.powerstep.modifier_held` is, as the economy set it before the movement of this tick; a release that the
## economy judged before the movement (`FlowEconomy.released`) ends the Powerstep of the attempts that started in
## earlier ticks.
func after_movement(tick: int, racing_tick: int, slot: int, skills: SkillState,
		flow: FlowComponent, motion: MotionState, bits: int, s0: float, lateral0: float,
		protected0: bool) -> void
```

One tick of one racer since this task (TD-044 item 2 with TD-048): `begin`; `before_movement`; the movement;
`crash` for a hit or a fall; `SkillActionValidator.after_movement` if the movement started a lane change or a
slide or the racer has an open attempt; the queued grants of `submit_skill_event`; `after_movement` of the
economy; `finish`. The `perfect_action` changes of the validator are published after the changes of the
economy in the same tick.

What the task changed in classes of earlier sections:

| Class | Change | Why |
|---|---|---|
| `RacerState` | Gains `skills: SkillState`, written after `flow` (section 4.4) | Every attempt is judged and paid once across a restore and a replay (TD-048; E3 of plan section 4.1) |
| `RaceSimulation` | `SNAPSHOT_VERSION` 3; the validator inside `step` after the crash rules; `restore` refuses an attempt of an opportunity that the course lacks or that starts after the tick (section 4.6) | TD-048 |
| `RaceCourse` | Gains `opportunity_set: SkillOpportunitySet`; `problems()` checks it against the proxies, lanes, routes and the finish (section 4.16) | 01 "Perfect actions": opportunities are authored course data |
| `RaceEvents` | `PERFECT_ACTION` appended to `ORDER` and `FLOW_TYPES` (section 4.16) | One event per grant with the opportunity and its kind, for the HUD of task `02-flow-hud-feedback` |
| `FlowChange` | `Kind.PERFECT_ACTION` appended (section 4.22) | The change that becomes the `perfect_action` event |
| `FlowConfig` | `perfect_dodge_flow`, `perfect_slide_flow` (15 each) and `perfect_window_seconds` (0.2) (section 4.22) | 01 "Perfect actions" |
| `SkillLogEntry` | `opportunity_id`, `start_tick`, `last_safe_tick` (section 4.22) | A record of the validator names its opportunity and its timing |

### 4.24 Powerstep: the chain, the cashout and the mini-turbo of task `02-powerstep-chain`

The decision is TD-049 (the skid and its speed commitment, the qualified transition on a dodge opportunity, the
challenge window, the chain with its gap and tiers, the cashout and its lockout, the shared reward group, the
mini-turbo as a speed source, both cashout variants as data, snapshot version 4). The rules as built, with their
clauses of 01 and their tests, are [`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md) section 15. `PowerstepState` carries
the name of 01 "Implementation contracts" ("PowerstepState"); it lives in `scripts/flow` (layer S, R12), refers to
`scripts/core` only, and is plain data: `FlowEconomy` changes it inside `RaceSimulation.step`, as it changes the
rest of `FlowComponent`. The rules stay in `FlowEconomy` (release, cashout, lockout, chain gap, mini-turbo, skid)
and in `SkillActionValidator` (the skid start, the qualified transition), so that the state is the canonical
bytes and nothing more. E is the `POWERSTEP` bit of `InputFrame.held` (TD-035); a release is the step from down
to up between two ticks, or a press of E in a tick in which it was already down (released and pressed again in
one tick) or in which it is up again (a tap shorter than one tick).

```gdscript
class_name PowerstepState
extends RefCounted
## Implemented by task `02-powerstep-chain` (TD-049). The Powerstep of one racer (01 "Powerstep — signature drift
## mechanic"; docs/FLOW_SYSTEM.md section 15): whether E was down in the last tick, the chain of qualified
## transitions and its charge, the running mini-turbo, the lockout of the next cashout and the running skid with
## its speed commitment. Part of `FlowComponent` and of the canonical bytes. `FlowEconomy` changes it inside
## `RaceSimulation.step`; presentation reads a copy and never writes.

## The value of `last_qualified_tick` and `last_qualified_id` without a chain.
const NONE: int = -1
## Bound of the chain; `read_from` refuses more. A chain needs one opportunity per transition.
const MAX_CHAIN: int = 4096

## True if E (`InputFrame.POWERSTEP`) was down in the last tick of the racer: a release is the step from down
## to up.
var modifier_held: bool = false
## Qualified transitions of the running chain; 0 without a chain.
var chain_count: int = 0
## The tier that a cashout gives now: `chain_count`, at most `FlowConfig.powerstep_max_transitions`.
var charge: int = 0
## The race tick of the last qualified transition of the chain, and its opportunity; `NONE` without a chain.
var last_qualified_tick: int = NONE
var last_qualified_id: int = NONE
## The tier of the running mini-turbo (1 Powerstep, 2 Hyperstep, 3 Gold Step), 0 without one, and its ticks
## still to come, the current one included.
var turbo_tier: int = 0
var turbo_ticks_left: int = 0
## Ticks at whose start a cashout is still refused because a mini-turbo ended; 0 when none remain.
var lockout_ticks_left: int = 0
## Ticks of the running skid: those of its lane change up to the tick that completes it, then those of its
## speed commitment. The commitment applies while 0 < `skid_ticks_left` <= `FlowEconomy.commitment_ticks()`.
var skid_ticks_left: int = 0

## True while a chain holds charge.
func has_chain() -> bool

func copy_from(other: PowerstepState) -> void

## Appends the state in the canonical byte layout: `modifier_held` (bool), then the eight counts in the order
## above (s64 each).
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a state that the economy
## cannot reach: a negative count, a chain longer than `MAX_CHAIN`, a charge above the chain or a chain without
## charge, a chain without its last tick and opportunity or those without a chain, a mini-turbo without ticks or
## ticks without one, or a lockout while a mini-turbo runs. The bound of the charge and of the tier is the
## race's (`RaceSimulation.restore`).
func read_from(reader: CanonicalReader) -> bool
```

One tick of one racer since this task (TD-044 item 2 with TD-048 and TD-049): `begin`; `before_movement` with the
input (the grace, the cooldown and the lockout run down; a chain whose gap ran out expires; a BOOST press and a
release of E are judged, so a cashout drives the movement of its own tick); the movement with
`speed_multiplier` (the strongest of boost, Overdrive and mini-turbo, times the commitment of a skid); `crash`
for a hit or a fall (it also discards the chain, ends the mini-turbo and the skid); the validator (a skid starts
with its lane change; an attempt with E held is resolved once its lane change has completed, the perfect dodge
before the Powerstep, so the shared group pays the higher base once); the queued grants; `after_movement` of the
economy (the skid, the mini-turbo and the boost count down); `finish` (the whole Powerstep state is reset).

What the task changed in classes of earlier sections:

| Class | Change | Why |
|---|---|---|
| `FlowComponent` | Gains `powerstep: PowerstepState`, written after the boost (section 4.22) | 01 "Implementation contracts" names `PowerstepState`; plan section 3 item 2 puts Powerstep in the canonical bytes |
| `FlowConfig` | `CashoutVariant`, `CASHOUT_VARIANT_COUNT`, six pack values of 01 "Powerstep" and five plan values of TD-049 (section 4.22) | 01 "Powerstep"; 06 experiment 2; the challenge window and the commitment have no number in 01 |
| `FlowEconomy` | `before_movement(flow, input, recovering)` judges a release of E; `chain_gap_ticks`, `lockout_ticks`, `commitment_ticks`, `turbo_ticks`, `turbo_multiplier`, `tier_tag`, `commitment_factor`, `start_skid`, `add_qualified_transition`; the mini-turbo in `active_multipliers` and `speed_multiplier`; `crash` and `finish` discard the chain (section 4.22) | 01 "Powerstep", "Boost and Overdrive" (the strongest multiplier); plan section 4.3 |
| `FlowChange` | `Kind.SKID_STARTED`, `POWERSTEP_QUALIFIED`, `POWERSTEP_CASHOUT`, `CHAIN_EXPIRED`, `MINI_TURBO_ENDED`; `detail` and its argument of `create` (section 4.22) | The five Powerstep events; a cashout carries its variant and its tier |
| `SkillLog`, `SkillLogEntry` | Outcomes `powerstep_cashout`, `chain_expired`; reasons `mini_turbo`, `flow_only`, `empty_chain`, `mini_turbo_active`, `lockout`, `gap`; `tier`, `turbo_multiplier`, `turbo_ticks` (section 4.22) | Every release and every discarded chain has its record with a reason (plan section 3 item 3) |
| `SkillOpportunity` | `POWERSTEP_ACTION_CODE` 3, `CASHOUT_ACTION_CODE` 4 (section 4.23) | The keys of the Powerstep grant and of a `flow_only` cashout (01 "Prevent double-dipping") |
| `SkillState` | The Powerstep flag of an attempt, `is_powerstep`, `add(..., with_powerstep)`; 27 bytes per attempt (section 4.23) | A restore or a replay resolves the Powerstep of an attempt exactly once |
| `SkillActionValidator` | The skid, the qualified transition, the challenge window, `OUTCOME_POWERSTEP` and four reasons (section 4.23) | 01 "Powerstep": a transition qualifies only on a unique upcoming authored hazard that the racer clears |
| `RaceSimulation` | `SNAPSHOT_VERSION` 4; `restore` refuses a Powerstep state that does not fit the race; `copy_racer_to`, `get_phase` (section 4.6) | TD-049; `CleanFinishChecker` reads the motion and the progress of one racer per tick without copying the whole state |
| `RacerState` | `copy_progress_from` (section 4.4) | The part of `copy_from` that `copy_racer_to` needs |
| `RaceEvents` | `SKID_STARTED`, `POWERSTEP_QUALIFIED`, `POWERSTEP_CASHOUT`, `CHAIN_EXPIRED`, `MINI_TURBO_ENDED` appended to `ORDER` and `FLOW_TYPES` (section 4.16) | 01 "Implementation contracts": each event logs its reason; the HUD of task `02-flow-hud-feedback` reads them |
| `CleanFinishChecker` | `observe` reads the racer through `RaceSimulation.copy_racer_to` (section 4.16) | The same checks for less work per tick; no hash changes |

Task `02-powerstep-chain-fix1-1` (review REV-02-powerstep-chain, ISSUE-1; TD-049 item 3 as amended) refined two
interfaces of this section and the meaning of one field, without a change of layout or snapshot version:

| Class | Change | Why |
|---|---|---|
| `FlowEconomy` | `released()`: true if `before_movement` judged a release of E in the current tick of the racer; `begin` clears it | The validator learns of every release, also one with a press inside the same tick, in which `modifier_held` stays true |
| `SkillActionValidator` | `REASON_RELEASED`; `after_movement` first ends the Powerstep of every open attempt when E was released in the tick (record `released`), then adds the attempts of the tick | 01 "Perfect actions": "Complete qualified transition while modifier held"; the perfect dodge of the attempt is resolved and paid as without E |
| `SkillState` | `powerstep` (and `is_powerstep`) is 1 while the Powerstep of the attempt is open: E held when it started and not released since; still one byte of 0 or 1 | The state carries the broken hold across a restore and a replay |

### 4.25 The marked launch: the trick, the perfect landing and the airborne JUMP_CONTEXT of task `02-trick-landing`

The decision is TD-050 (the ramp of the ground profile, the take-off and the arc, the trick window after the
take-off, the landing window before the predicted contact, the landing penalty of a marked drop as a plan value,
the airborne priority of JUMP_CONTEXT, the placement on the greybox course, snapshot version 5). The rules as built,
with their clauses of 01 and their tests, are [`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md) section 16. The movement
part, `LaunchRamp` and the ramps of `GroundProfile`, is in section 4.12. `LaunchOpportunity` and `LaunchState` live
in `scripts/flow` (layer S, R12) and refer to `scripts/core` and `scripts/movement` only; `LaunchJudge` is owned by
`SkillActionValidator`, which hands it the calls of `RaceSimulation.step`, so the judge and its outcomes are the
validator's (plan section 4.4: "decided by the validator").

```gdscript
class_name LaunchOpportunity
extends Resource
## Implemented by task `02-trick-landing` (TD-050). One marked launch of a course with its eligible landing surface
## (01 "Perfect actions": the rows "Aerial trick" and "Perfect landing"). Data: `SkillOpportunitySet.launches` of a
## course under resources/maps/. The ramp is the ground that launches the racer (`LaunchRamp`, handed to the
## movement by `GroundProfile`); its id is the opportunity id of the trick. The landing surface has an id of its
## own, so the trick and the landing are two opportunities with distinct ids in one launch/landing reward group.

## The action codes of `SkillActionId` for the reward of the trick and of the perfect landing.
const TRICK_ACTION_CODE: int = 5
const LANDING_ACTION_CODE: int = 6

## The ramp; `ramp.id` is the opportunity id of the trick.
@export var ramp: LaunchRamp = null
## Stable id of the eligible landing surface, unique in the course: the opportunity id of the perfect landing.
@export var landing_id: int = 0
## The eligible landing surface: a racer lands on it if the lane nearest to its centre is one of these lanes and
## its position along the route of the ramp lies from `landing_start_s` up to `landing_end_s`, in metres.
@export var landing_lanes: PackedInt32Array = PackedInt32Array()
@export var landing_start_s: float = 0.0
@export var landing_end_s: float = 0.0
## Where the trick window starts after the take-off, in seconds of race time (nearest tick, at least one: the
## window starts in the air). Its length is `FlowConfig.trick_window_seconds`.
@export var trick_offset_seconds: float = 0.05
## The launch/landing reward group of the trick and the landing (01 "Prevent double-dipping").
@export var group_id: int = 0

## The opportunity id of the trick: the id of the ramp, or -1 without a ramp.
func trick_id() -> int

## True if a racer that comes down at `s` on route `route_id`, nearest to `lane`, comes down on the eligible
## landing surface.
func lands_on(route_id: int, s: float, lane: int) -> bool

## Reasons why a race cannot use the launch on a course with this many lanes. Empty when it can.
func problems(lane_count: int) -> PackedStringArray
```

```gdscript
class_name LaunchState
extends RefCounted
## Implemented by task `02-trick-landing` (TD-050). The launch of one racer: the marked launch that it flies from,
## the race tick of its take-off, the race tick in which it comes down on the route surface, and the presses that
## the trick window and the landing window took. Part of `RacerState` and of the canonical bytes, so a restore or a
## replay decides every launch exactly once. A launch is open from its take-off up to its landing, a hit or a
## fall, or the finish.

## The value of every field while no launch is open, and of a press that no window took.
const NONE: int = -1
## The bytes of the state in the canonical layout.
const BYTES: int = 48

## The trick id of the open launch (`LaunchOpportunity.trick_id()`), or `NONE`.
var launch_id: int = NONE
## The race tick in which the racer took off, and the race tick in which the parabola of the movement brings it
## down on the route surface (`NONE` if it does not within the bound of the prediction).
var take_off_tick: int = NONE
var contact_tick: int = NONE
## The race tick of the press that the trick window took, and of the press that the landing window took.
var trick_tick: int = NONE
var landing_tick: int = NONE
## The race tick of the last press of the launch that no window took (a missed window), or `NONE`.
var missed_tick: int = NONE

## True while a launch is open.
func is_open() -> bool

## Closes the launch: every field `NONE`.
func clear() -> void

func copy_from(other: LaunchState) -> void

## Appends the state in the canonical byte layout: the six fields in the order above (s64 each).
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a state that the validator
## cannot reach: a field below `NONE`; a field set while no launch is open, or an open launch without its take-off
## tick; a contact, press or missed tick at or before the take-off; a press after the contact; a landing press
## without a contact; or one press taken by both windows. The launch id and the ticks are checked against the
## race by `RaceSimulation.restore`.
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name LaunchJudge
extends RefCounted
## Implemented by task `02-trick-landing` (TD-050). The aerial trick and the perfect landing of the marked launches
## of a course, owned by `SkillActionValidator`. A racer that runs over the lip of a ramp on the ground takes off
## (`MovementIntegrator.LAUNCHED`) and its launch opens: the race tick T of the take-off, and the tick C in which
## the parabola of the movement brings it down on the route surface, computed once at the take-off by the air step
## of the integrator. The trick window is `trick_ticks()` ticks from T + `trick_offset_ticks`, the landing window
## the last `landing_ticks()` ticks up to and including C. A landing without a hit or a fall pays the trick (one per
## launch) and, on the eligible landing surface, the perfect landing (one per launch); there a landing without a
## press in the landing window keeps `FlowConfig.landing_penalty_speed_factor` of the forward speed. A hit or a fall
## closes the launch unpaid. No node, no clock, no random source.

## `launches` are the launches of the course (null entries are left out); `economy` is the economy of the race,
## through which the judge pays and into whose log it writes.
func _init(launches: Array[LaunchOpportunity], params: MovementParams, economy: FlowEconomy,
		simulation: SimulationConfig, race_id: int) -> void

## The ramps of the launches, for `MovementIntegrator.step_on_course`; null without a launch.
func ground() -> GroundProfile

func launch_count() -> int

func launch_at(index: int) -> LaunchOpportunity

## The place of the launch with this trick id in the list, or -1.
func index_of(trick_id: int) -> int

## The windows in ticks for the rate of the race: nearest tick, at least one.
func trick_ticks() -> int

func landing_ticks() -> int

## The ticks from the take-off to the first tick of the trick window of the launch at `index`.
func trick_offset_ticks(index: int) -> int

## The changes of the last call of `take_air_press`, `after_launch` or `finish_launch`: one `perfect_action` per
## accepted grant, `skill_missed` and `landing_penalty`. Emptied by the next of those calls.
func changes() -> Array[FlowChange]

## The race tick in which a racer that is airborne after the movement of tick `tick` at `height` with
## `vertical_speed` comes down on the route surface, by the air step of the integrator; `LaunchState.NONE` if it
## does not within 10 s.
func predict_contact(tick: int, height: float, vertical_speed: float) -> int

## A JUMP_CONTEXT press of a racer whose launch is open, in race tick `tick`, before the movement (section 4.10).
## Returns true if a window took the press; the race then keeps it from the movement. A press in a window that has
## taken one already is a `duplicate`; a press outside both windows is `outside_window` with a `skill_missed`
## change. Neither is taken.
func take_air_press(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> bool

## One tick of a racer after its movement and the crash rules. `bits` are the events of the movement; `s0` and
## `lateral0` its position along and across the route at the start of the tick. A hit or a fall closes an open
## launch unpaid (`hit`); a landing resolves it; a take-off without a hit opens the launch of the ramp that the
## racer stood on.
func after_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent,
		motion: MotionState, bits: int, s0: float, lateral0: float) -> void

## The racer finished while its launch was open: the launch closes unpaid (`finished`).
func finish_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> void
```

One tick of one racer since this task (TD-044 item 2 with TD-048 to TD-050): `begin`; `before_movement`; if the
racer is racing, its launch is open and its input has a `JUMP_CONTEXT` press, `take_air_press` (a taken press is
removed from the input of the movement); the movement over the ramps (`step_on_course(..., ground)`); `crash` for
a hit or a fall; `SkillActionValidator.after_movement`; `after_launch` if the launch is open or the movement
reported `LAUNCHED`; the queued grants; `after_movement` of the economy; at the finish `finish` and
`finish_launch`. The changes of the judge are published with the other FLOW changes of the racer in the order of
the catalogue.

What the task changed in classes of earlier sections:

| Class | Change | Why |
|---|---|---|
| `GroundProfile`, `LaunchRamp`, `MovementIntegrator` | The ramps of the ground profile, the take-off at the lip (`LAUNCHED`), the landing on a ramp surface, `step_on_course(..., ground)` (section 4.12) | 01 "Baseline movement"; the ramp is ground in track-local coordinates (TD-050 item 2) |
| `RacerState` | Gains `launch: LaunchState`, written after `skills` (section 4.4) | Every launch is judged and paid once across a restore and a replay (E3 of plan section 4.1) |
| `RaceSimulation` | `SNAPSHOT_VERSION` 5; the ramps for the movement; the airborne press before the movement; the launch after it; `restore` refuses a launch that does not fit the race (section 4.6) | TD-050 |
| `SkillOpportunitySet` | Gains `launches`; the ids of tricks and landings share the name space of the opportunities (section 4.23) | 01 "Perfect actions": the trick and the landing have distinct stable ids |
| `SkillActionValidator` | Owns the `LaunchJudge`; the launch API, three outcomes and two reasons (section 4.23) | Plan section 4.4: both are decided by the validator of task `02-perfect-dodge-slide` |
| `FlowConfig` | `trick_flow` 10, `perfect_landing_flow` 15, `trick_window_seconds` 0.30, `landing_window_seconds` 0.15 (pack values of 01) and `landing_penalty_speed_factor` 0.85 (plan value of TD-050) (section 4.22) | 01 "Perfect actions" |
| `FlowChange`, `RaceEvents` | `SKILL_MISSED`, `LANDING_PENALTY` appended (sections 4.16 and 4.22) | Item 6 of the task: a missed window and a landing penalty are events with a reason |
| `RaceCourse` | `problems()` refuses a launch before the start or beyond the finish, a proxy that reaches the ramp or the landing surface, and an anchor on the ramp (section 4.16) | Every hazard keeps its safe option; a recovery never places a racer on a ramp |
| `CourseVisuals` | Draws the ramp and the landing surface from the data (section 4.18) | Item 5 of the task (proxy against mesh as in Phase 01) |

### 4.26 Routes: the route graph of task `03-route-graph`

TD-057 and docs/plans/PHASE_03.md section 4.5. A course holds route 0 (the fields of `RaceCourse`) and
branches (`CourseRoute`, route i + 1 is `routes[i]`), each with its length, lanes (2 to 5 on a branch, lane
width 2.2 m) and elevation profile, and connectors (`RouteConnector`): a **fork** takes the racers in a lane
range of a route at its point on to the start of a branch, a **merge** takes every racer at the end of a branch
on to a route listed before it, a **drop** does the same from a branch that ends above its target. Every branch
has exactly one fork in and one merge or drop out. The movement reads the graph as a `RouteNetwork`; the race
reads it as a `RouteGraph`. A course without branches builds neither and is the course of Phase 01 and 02, to
the bit (regression anchor, plan section 3 item 4).

**In the step** (`MovementIntegrator`, section 4.12): every lane rule uses the lanes of the racer's route, so a
lane change stops at the edges of that route. After the move of (D) and its sweep on the route the tick
started on, a racer that is not waiting in a recovery, started the tick on or above the surface (its height
before the move is not negative, the test of a landing) and crosses the point of a connector in its target lane
`lane_to` takes it in the same tick: `s` becomes `to_s + (s - from_s)`, the lateral position and both lanes move
by the shift of the lane map (the racer keeps its place in the world), queued lane shifts that would leave the
new route are dropped, and at a drop the height rises by the drop height and a racer on the ground leaves it
(`LEFT_GROUND`, coyote time as at a ledge). The route change comes before the landing of the tick: a racer whose
jump comes down in the tick of a connector lands on the new route, or flies on from the re-based height below a
drop. The step returns `ROUTE_CHANGED` and fills `StepReport.connector_index` and `mapped_start_s`.
Beyond the end of a branch there is no ground: a racer that comes there below the surface, falling where it
lost the ground, takes no connector and falls on its branch.
A stumble that a fork took on to a route without the lane it came from does not turn back.

**Progress** (`RaceProgressTracker`, `RouteGraph`): mapped progress is metres of route 0; on a branch it is
piecewise linear through its progress anchors (fork, its gates, merge or drop), so it rises along every route
and is equal on both sides of a connector. A branch is active at a gate whose progress lies between those of its
two ends and has a position for exactly those gates. A racer crosses only the gate of its stage on the route it
is on; a tick that changed the route is measured on the new route from `mapped_start_s`. `stage_progress` is
the mapped progress between the two gates on route 0 (on route 0 the arithmetic of Phase 01). A fall places the
racer at the last anchor of its own route at or behind the place where it lost the ground, among the anchors of
its stage (`RouteGraph.anchor_usable`). The ranking is the one of TD-005, unchanged.

**In the race step** (`RaceSimulation.step`, `SkillActionValidator`; TD-057 item 10): in a tick with
`ROUTE_CHANGED` the start of the tick is re-based on to the route that the racer is on now (`s0` becomes
`StepReport.mapped_start_s`, `lateral0` moves by `RouteNetwork.lateral_shift_at` of the connector) before the
validator, the launch judge and the tracker measure the movement of the tick. Skill opportunities and launches
lie on route 0 alone on a course with branches (a course check), so no attempt starts on a branch; an open attempt
of a racer that is on another route than its opportunity counts as cleared, because it left that route through a
connector and every connector end lies outside the span of the opportunity. No connector and no recovery writes
the stage of a racer: only `RaceProgressTracker.advance` does, at a gate. A set-up whose tick is too long for the
clearance of the connectors is refused (`RaceSetup.problems`, section 4.6).

**What the course checks refuse** (`RaceCourse.problems`, `RouteGraph.problems`), each with a named reason: a
connector that leads into another stage, a gate missing on an active route, overlapping connectors (ends less
than 1 m apart on a route), a lane map out of range (or not consecutive, or a merge or drop that does not map
every lane), an anchor beyond a gate (on a branch at or beyond the finish gate by its mapped progress), and an
elevation step without a connector (two knots at one position, or a fork or merge between surfaces of different
height); also a broken topology, a drop that does not go down, a branch without an anchor, gates, proxies,
anchors, skill spans and ramps within 1 m of a connector end, and skill opportunities or launches off route 0.

```gdscript
class_name RouteConnector
extends Resource
## Implemented by task `03-route-graph`. A fork, merge or drop of the route graph (TD-057). The lane map takes
## `from_lanes[i]` to `to_lanes[i]`, consecutive lanes to consecutive lanes.

## Appended to, never renumbered: a course file holds the value.
enum Kind { FORK, MERGE, DROP }

@export var kind: Kind = Kind.FORK
@export var from_route: int = 0
## The fork point, or the end of the route of a merge or a drop.
@export var from_s: float = 0.0
@export var to_route: int = 1
## 0 for a fork, the joining point otherwise.
@export var to_s: float = 0.0
@export var from_lanes: PackedInt32Array = PackedInt32Array()
@export var to_lanes: PackedInt32Array = PackedInt32Array()
## Added by task `03-rail-grinding` (TD-058, section 4.27). A technical connector: a racer that crosses its
## point in the air, from a jump or a grind hop that began inside the window before the crossing, and then
## lands unharmed has made a perfect route transition. The connector moves every racer, with or without that.
@export var technical: bool = false
## The opportunity id of that perfect route transition (one name space with the other opportunity ids of
## the course), and its reward group.
@export var transition_id: int = 0
@export var transition_group_id: int = 0
## Export group "Plan values (TD-058), not pack values": the race time up to and including the tick of the
## crossing in which the take-off must lie.
@export var transition_window_seconds: float = 0.3

static func create(new_kind: Kind, new_from_route: int, new_from_s: float, new_to_route: int,
		new_to_s: float, new_from_lanes: PackedInt32Array,
		new_to_lanes: PackedInt32Array) -> RouteConnector

## Reasons why the lane map cannot join the two routes ("the lane map is out of range: ...").
func lane_map_problems(from_lane_count: int, to_lane_count: int) -> PackedStringArray

## Reasons why the route transition of a technical connector cannot be judged ("a technical connector needs a
## positive transition id"). Empty when it can, and for a connector that is not technical.
func transition_problems() -> PackedStringArray
```

```gdscript
class_name RouteNetwork
extends RefCounted
## Implemented by task `03-route-graph`. The routes as the movement needs them: lanes per route and the
## connectors, converted once at set-up (`RouteGraph.build_network`); nothing writes to it afterwards.

const NONE: int = -1

func _init(lane_counts: PackedInt32Array, lane_width: float, connectors: Array[RouteConnector],
		drop_heights: PackedFloat64Array) -> void

## The arithmetic of `MovementParams.lane_center` for a route of `lanes` lanes.
static func lane_center(lane: int, lanes: int, lane_width: float) -> float

func route_count() -> int

func lane_count(route_id: int) -> int

func connector_count() -> int

## Where the surface of a route ends (INF for route 0).
func end_s(route_id: int) -> float

## The connector of the route whose point lies after `s0` and at or before `s1` and that takes `lane`.
func crossed(route_id: int, s0: float, s1: float, lane: int) -> int

func kind_at(index: int) -> RouteConnector.Kind

func to_route_at(index: int) -> int

func from_s_at(index: int) -> float

func to_s_at(index: int) -> float

func lane_offset_at(index: int) -> int

func lateral_shift_at(index: int) -> float

func drop_height_at(index: int) -> float
```

```gdscript
class_name CourseRoute
extends Resource
## Implemented by task `03-route-graph`. A branch of a course: data under resources/maps/.

@export var length_m: float = 0.0
@export var lane_count: int = 3
## The stages of the gates that the branch is active at, and their positions on it.
@export var gate_stages: PackedInt32Array = PackedInt32Array()
@export var gate_s: PackedFloat64Array = PackedFloat64Array()
## The elevation profile (simulation data, read by the drops).
@export var elevation_s: PackedFloat64Array = PackedFloat64Array()
@export var elevation_m: PackedFloat64Array = PackedFloat64Array()
## Hazard rows with the shape keys of the course.
@export var row_s: PackedFloat64Array = PackedFloat64Array()
@export var row_cells: PackedStringArray = PackedStringArray()
## Added by repair `03-segment-templates-fix1-1` (TD-060): knots of the heading of the branch seen from
## above, in degrees to the right of the direction in which the route that it forks from runs at the fork:
## linear between the knots, constant beyond them (`plan_at`). Empty: straight on from the fork.
## Presentation data (R4).
@export var centerline_s: PackedFloat64Array = PackedFloat64Array()
@export var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()

## A stretch of a centreline whose heading changes by less than this, in radians, is a straight.
const PLAN_STRAIGHT_RAD: float = 0.000000001

static func create(new_length_m: float, new_lane_count: int, new_gate_stages: PackedInt32Array,
		new_gate_s: PackedFloat64Array, new_elevation_s: PackedFloat64Array = PackedFloat64Array(),
		new_elevation_m: PackedFloat64Array = PackedFloat64Array()) -> CourseRoute

## A piecewise linear profile of knots: exact at a knot, level beyond the ends, 0.0 without knots.
static func profile_at(knots_s: PackedFloat64Array, knots_v: PackedFloat64Array,
		s: float) -> float

## Where a line is after `s` metres that starts at the origin and whose heading follows a profile of knots
## (degrees to the right of the direction "along", linear between the knots): the metres across, the metres
## along and the heading there in radians. Each stretch between two knots is an arc, integrated exactly.
## The one integration of a centreline: the world mapping of a course, the segment templates and
## `RouteClearance` share it. Presentation data only (R4).
static func plan_at(knots_s: PackedFloat64Array, knots_deg: PackedFloat64Array,
		s: float) -> PackedFloat64Array
```

```gdscript
class_name RouteGraph
extends RefCounted
## Implemented by task `03-route-graph`. Routes, connectors, the gates of every route and the mapped progress
## of a course, built once from it; nothing writes to it afterwards. The functions after `problems()` are for
## a course without problems.

const CONNECTOR_CLEARANCE_M: float = 1.0
const ELEVATION_TOLERANCE_M: float = 0.000000001
const MIN_BRANCH_LANES: int = 2
const MAX_BRANCH_LANES: int = 5
## The position of a gate on a route that does not have it.
const NO_GATE: float = INF

func _init(course: RaceCourse) -> void

func problems() -> PackedStringArray

func route_count() -> int

func lane_count(route_id: int) -> int

func length(route_id: int) -> float

func stage_count() -> int

## Per stage, the position on the route of the gate that ends it, or `NO_GATE`.
func gates_of(route_id: int) -> PackedFloat64Array

func gate_on(route_id: int, stage: int) -> float

func entry_stage(route_id: int) -> int

## The stage of a position by the gates of its route.
func stage_at(route_id: int, s: float) -> int

func mapped_progress(route_id: int, s: float) -> float

func progress_knots_s(route_id: int) -> PackedFloat64Array

func progress_knots_p(route_id: int) -> PackedFloat64Array

func elevation(route_id: int, s: float) -> float

func anchor_usable(anchor: RecoveryAnchor, stage: int) -> bool

func build_network() -> RouteNetwork

func connector_ends(route_id: int) -> Dictionary[int, float]

func clearance_problems(route_id: int, from_s: float, to_s: float,
		what: String) -> PackedStringArray

static func profile_problems(route_id: int, knots_s: PackedFloat64Array,
		knots_m: PackedFloat64Array) -> PackedStringArray
```

Refinements of other classes by this task: `MovementIntegrator` (`_init(params, network = null)`,
`get_network`, `ROUTE_CHANGED`; section 4.12), `StepReport` (`connector_index`, `mapped_start_s`; section
4.14), `RaceCourse` (the route fields and functions, the checks above, the branch placeholder of
`centerline_transform`; section 4.16), `RaceProgressTracker` (`_init(course, graph = null)`, `get_graph`,
`mapped_progress`), `RacerState.mapped_progress` and `RaceSimulation.SNAPSHOT_VERSION` 6 (section 4.4; a
restore refuses a route that the course does not have and bytes of versions 1 to 5), `RaceSetup.problems` (the
tick rule of a course with branches; section 4.6) and `SkillActionValidator` (an attempt of a racer that left
the route of its opportunity counts as cleared; no signature changed).

### 4.27 Rails: the grind, the rail transfer and the technical connector of task `03-rail-grinding`

The decision is TD-058 (the data of a rail and of a transfer, `GrindState`, the snap, the ride, the grind hop and
the priority of JUMP_CONTEXT, the lane input on a rail, the exits, the rail grind, the perfect route transition,
the events, the checks, the plan values, snapshot version 7). The rules as built, with their clauses of 01 and
their tests, are [`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md) section 20. `GrindRail`, `RailTransfer`, `GrindState` and
`RailField` live in `scripts/movement` (layer S, R12: `MovementIntegrator` reads the field and writes two fields of
the state) and refer to `scripts/core` and to each other only; `GrindJudge` lives in `scripts/flow` and is owned by
`SkillActionValidator`, which hands it the calls of `RaceSimulation.step`, so the judge and its outcomes are the
validator's, like those of `LaunchJudge` (section 4.25). A course without rails and technical connectors builds no
field and keeps an idle `GrindState` per racer: its movement and its rewards are those of section 4.26, to the bit.

**In the step** (`MovementIntegrator`, section 4.12; everything below needs the rail field of the integrator and
the `GrindState` of the racer, `step_on_course(..., ground, grind)`):

| Step | What a rail adds |
|---|---|
| Before A | A racer in the mode `GRINDING` rides the rail that `GrindState.rail_id` names. A racer in that mode without such a rail, a state that no step makes, is `AIRBORNE` and falls |
| C | On a rail, a `JUMP_CONTEXT` press is the grind hop (`GRIND_HOPPED`): `AIRBORNE` with the vertical speed of a jump from the height of the rail, the jump buffer emptied, the rail left; a transfer that runs goes on as a lane change in the air, and a lane press of the same tick is then the lane change of the air. Without a hop, a lane press starts the transfer whose window holds the position at the start of the tick (`TRANSFER_STARTED`; `lane_to` is the lane of the other rail), is reported as `TRANSFER_MISSED` if the rail has a transfer in that direction whose window does not hold it (that transfer is `StepReport.missed_transfer_id`), and is dropped otherwise and while a transfer runs; no lane press is queued. No jump and no slide starts on a rail: `JUMP` and `SLIDE` only fill their buffers |
| D | On a rail the speed approaches its target as on the ground, at most at the lesser of the speed cap and the cap of the rail; the lane change of a transfer moves `lateral` like any other; the height is the height of the rail at the new position, and in a transfer the height between the two rails by the progress of the lane change. A hit on a rail knocks the racer off first (`GRIND_LOST`: `AIRBORNE`, no vertical speed, the rail left), then the stumble or the crash runs as before |
| After D, without a hit | A transfer whose lane change completed puts the racer on the other rail (`GRIND_TRANSFERRED`; `LANE_CHANGE_COMPLETED` is not returned). Otherwise a racer at or beyond the end of its rail leaves it (`GRIND_ENDED`): `GROUNDED` where the rail ends on the route surface, else `AIRBORNE` with no vertical speed and the coyote time of an edge |
| After the route change | The snap (`GRIND_STARTED`): a racer that is `GROUNDED` or `AIRBORNE`, rode no rail in this tick, was not hit in it, waits in no recovery and crossed no connector snaps on to the rail that `RailField.entry` gives: mode `GRINDING`, on the line and at the height of the rail, both lanes its lane, no lane change, no queued shift, both buffers and the coyote time 0, the speed at most the cap of the rail |
| E | Not asked in a tick in which the racer rode a rail or snapped on to one: a rail carries the racer over a gap |

`StepReport.rail_id` names the rail entered or left, `transfer_id` the transfer started, completed or cut short,
`missed_transfer_id` the transfer whose window a lane press missed, and `airborne` says whether the racer was in
the air during the move of the tick (section 4.14). The missed transfer has a field of its own since repair task
`03-rail-grinding-fix1-1` (review finding REV-03-rail-grinding-1): only the lane press writes it and only the
`TRANSFER_MISSED` branch of `GrindJudge` reads it. Before, the press wrote `transfer_id`, and a racer that left its
rail later in the same tick, at the designated end or by a hit, overwrote it with the transfer that it was in,
none: the record `route_transition` / `outside_window` of that tick then named no transfer (id, key and group -1).
State, FLOW and hashes were never affected: `StepReport` is no part of the state.

```gdscript
class_name GrindRail
extends Resource
## Implemented by task `03-rail-grinding` (TD-058). One authored rail of a course (01 "Rail grinding and
## parkour"): a line above the centre of one lane of one route. Data: `RaceCourse.rails` of a course under
## resources/maps/. A racer snaps on to it only inside its entry volume, the stretch `entry_s` plus and minus
## `entry_s_tolerance_m`, within the lateral and the height tolerance and with at least `min_entry_speed_mps`
## (`RailField.entry`). The target exit is the designated end: at `end_s` the racer leaves the rail in its lane.

## The action code of the rail grind in a `SkillActionId` (1 to 6 are taken by Phase 02).
const ACTION_CODE: int = 7

## The opportunity id of the rail grind of this rail: it names the rail in the state of a racer, in the skill
## log and in race events. One name space with the skill opportunities, the tricks, the landings, the rail
## transfers and the route transitions of the course.
@export var id: int = 0
## The reward group of the rail grind (docs/FLOW_SYSTEM.md section 4).
@export var group_id: int = 0
@export var route_id: int = 0
## The stretch of the rail along its route, in metres; `end_s` is the designated end.
@export var start_s: float = 0.0
@export var end_s: float = 0.0
## The lane above whose centre the rail runs.
@export var lane: int = 0
## The knots of the height profile: positions along the route in order, and metres above the route surface.
## Empty: the rail lies on the surface.
@export var height_s: PackedFloat64Array = PackedFloat64Array()
@export var height_m: PackedFloat64Array = PackedFloat64Array()
## The centre of the entry volume along the route.
@export var entry_s: float = 0.0

## Export group "Plan values (TD-058), not pack values" (01 gives no number; `tests/data/test_rail_defaults.gd`).
## Half the length of the entry volume along the route.
@export var entry_s_tolerance_m: float = 2.0
## The most that the racer may be beside the line of the rail.
@export var entry_lateral_tolerance_m: float = 0.55
## The most that the racer may be above or below the rail.
@export var entry_height_tolerance_m: float = 0.3
## The least forward speed with which a racer snaps on to the rail.
@export var min_entry_speed_mps: float = 9.0
## The most forward speed of a racer on the rail.
@export var speed_cap_mps: float = 18.0
## The space above the rail that no solid proxy reaches into: the height of a standing racer.
@export var required_clearance_m: float = 1.8

## A new rail with the given values, a level height and the plan values of the tolerances.
static func create(new_id: int, new_group_id: int, new_route_id: int, new_lane: int,
		new_start_s: float, new_end_s: float, new_entry_s: float,
		level_height_m: float) -> GrindRail

## The value of a profile at `s`: linear between its knots, level before the first and beyond the last; 0
## without a knot.
static func profile_at(knots_s: PackedFloat64Array, knots_m: PackedFloat64Array,
		s: float) -> float

## Metres of the rail above the route surface at `s`.
func height_at(s: float) -> float

## The lowest (x) and the highest (y) height of the rail between `from_s` and `to_s`.
func height_range(from_s: float, to_s: float) -> Vector2

## Reasons why a race cannot use this rail on a route of `lane_count` lanes and `route_length` metres. Empty
## when it can. A value that is not a finite number is reported alone.
func problems(lane_count: int, route_length: float) -> PackedStringArray
```

```gdscript
class_name RailTransfer
extends Resource
## Implemented by task `03-rail-grinding` (TD-058). A marked transfer connector between two rails (01: "lane
## change only at marked transfer connectors"). Data: `RaceCourse.rail_transfers`. A racer on the rail
## `from_rail_id` that presses the lane input towards the rail `to_rail_id` inside the window moves across with
## the lane change of the movement; the completed transfer is a perfect route transition. The window opens at
## `at_s` and is as long as the speed cap of the rail that the racer leaves carries a racer in `window_seconds`:
## a press counts if the racer is in the stretch from `at_s` up to, not including, `at_s` plus that length at
## the start of the tick.

## The action code of a perfect route transition in a `SkillActionId`: a rail transfer, and a technical
## connector of the route graph (`RouteConnector.technical`).
const ACTION_CODE: int = 8

## The opportunity id of the perfect route transition of this transfer (the name space of `GrindRail.id`).
@export var id: int = 0
## The reward group of the perfect route transition.
@export var group_id: int = 0
@export var from_rail_id: int = 0
@export var to_rail_id: int = 0
## Metres along the route at which the window opens.
@export var at_s: float = 0.0

## Export group "Plan values (TD-058), not pack values": the length of the window in race time at the speed cap
## of the rail that the racer leaves.
@export var window_seconds: float = 0.3

## A new transfer with the given values and the plan value of the window.
static func create(new_id: int, new_group_id: int, new_from_rail_id: int, new_to_rail_id: int,
		new_at_s: float) -> RailTransfer

## Metres of the window on a rail with the speed cap `speed_cap_mps`.
func window_length(speed_cap_mps: float) -> float

## Reasons why a race cannot use this transfer between the rails `from` and `to` (null: the course has no rail
## of that id). Empty when it can.
func problems(from: GrindRail, to: GrindRail) -> PackedStringArray
```

```gdscript
class_name GrindState
extends RefCounted
## Implemented by task `03-rail-grinding` (TD-058; 01 "Implementation contracts": `GrindState`). The grind of
## one racer: the rail that it grinds on and the transfer that it is making, and what the judge of the rail
## rewards still has to decide for it. Part of `RacerState` and of the canonical bytes, so a restore or a replay
## decides every grind and every route transition exactly once. `MovementIntegrator` writes `rail_id` and
## `transfer_id`; `GrindJudge` writes the other fields inside `RaceSimulation.step`.

## The value of every field that names nothing.
const NONE: int = -1
## The bytes of the state in the canonical layout.
const BYTES: int = 56
## The values of `exit_kind`: the racer left `exit_rail_id` at its designated end, or by a hop.
const EXIT_NONE: int = 0
const EXIT_END: int = 1
const EXIT_HOP: int = 2

## The rail that the racer grinds on (`GrindRail.id`), or `NONE`. Set exactly while the mode of its motion is
## `MotionState.Mode.GRINDING`.
var rail_id: int = NONE
## The transfer that the racer is making from that rail (`RailTransfer.id`), or `NONE`.
var transfer_id: int = NONE
## The race tick in which the racer came on to the rail that it is on, or on to the rail that it left while the
## exit from it is undecided (`exit_rail_id`); `NONE` otherwise.
var entry_tick: int = NONE
## A rail that the racer left in the air, at an end above the surface or by a hop, while its rail grind is not
## decided: it is paid when the racer lands unharmed (a clean exit).
var exit_rail_id: int = NONE
var exit_kind: int = EXIT_NONE
## The race tick of the last take-off of the racer: a jump or a grind hop. `NONE` before the first.
var jump_tick: int = NONE
## The route transition of a technical connector that the racer crossed in the air inside its window
## (`RouteConnector.transition_id`), until it lands; `NONE` otherwise.
var transition_id: int = NONE

## True while the racer is on a rail.
func is_grinding() -> bool

## True if nothing of a rail or a route transition is open: every field but `jump_tick` is `NONE`.
func is_idle() -> bool

## Back to the state of a racer that has met no rail.
func clear() -> void

func copy_from(other: GrindState) -> void

## Appends the state in the canonical byte layout: the seven fields in the order above (s64 each).
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false, and changes nothing, if the bytes end early or hold a state
## that the simulation cannot reach: a field below `NONE`; a transfer without a rail; an exit kind that does not
## exist; a rail that was left without the kind of the exit, or the reverse; a racer that is on a rail while the
## exit from another is undecided; or an entry tick without a rail that the racer is on or has left undecided,
## or such a rail without its entry tick. The ids and the ticks are checked against the race by
## `RaceSimulation.restore`.
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name RailField
extends RefCounted
## Implemented by task `03-rail-grinding` (TD-058). The rails and the rail transfers of a course as the movement
## needs them: converted once at set-up from `GrindRail` and `RailTransfer` (`RaceCourse.build_rail_field`), like
## `HazardField` from the proxies; nothing writes to it afterwards. A rail and a transfer are named by their
## place in the lists that the field was given (an index); `NONE` names none.

const NONE: int = -1

## `lane_counts[r]` is the number of lanes of route r. The rails and transfers are the ones that the checks of
## the course accepted; an empty entry, and a transfer that names a rail that the field does not have, is left
## out.
func _init(rails: Array[GrindRail], transfers: Array[RailTransfer],
		lane_counts: PackedInt32Array, lane_width: float) -> void

func rail_count() -> int

func transfer_count() -> int

## The index of the rail with this id, or `NONE`.
func index_of(rail_id: int) -> int

func id_at(index: int) -> int

func route_at(index: int) -> int

func lane_at(index: int) -> int

## Metres from the centreline of its route to the line of the rail.
func lateral_at(index: int) -> float

func start_s_at(index: int) -> float

## The designated end of the rail.
func end_s_at(index: int) -> float

func speed_cap_at(index: int) -> float

## Metres of the rail above the route surface at `s`.
func height_at(index: int, s: float) -> float

## The rail that a racer snaps on to after the move of a tick (01: "Snap only inside valid entry tolerance and
## with suitable velocity"), or `NONE`. The racer is on route `route_id` at `s` and `lateral` and moves to the
## lane `lane_to`; it came from `start_height` above the route surface to `height` in this tick, with
## `vertical_speed` and `forward_speed` after the move. It snaps on to the first rail of the route, in the order
## of the course, for which all of these hold, each boundary value included: along the route it is at most the s
## tolerance from the centre of the entry volume; it is at most the lateral tolerance beside the line of the
## rail, and moving to its lane; it is not rising, it started the tick on or above the route surface, and the
## height of the rail where it is lies between the height that it ended the tick at minus the height tolerance
## and the height that it started the tick at plus the tolerance (a sweep: a fast fall does not pass through the
## volume between two ticks); its forward speed is at least the minimum entry speed.
func entry(route_id: int, s: float, lateral: float, lane_to: int, start_height: float,
		height: float, vertical_speed: float, forward_speed: float) -> int

## The transfer that a lane press in `direction` (1 right, -1 left) starts for a racer that is on the rail at
## `index` at `s` at the start of the tick: the first transfer of that rail in that direction whose window holds
## `s` (from where it opens up to, not including, where it closes). `NONE` if there is none.
func transfer(index: int, s: float, direction: int) -> int

## A transfer of the rail at `index` in `direction`, whatever its window: the one that a lane press outside
## every window missed. `NONE` if the rail has none in that direction.
func missed_transfer(index: int, direction: int) -> int

## The index of the transfer with this id, or `NONE`.
func transfer_index_of(transfer_id: int) -> int

func transfer_id_at(index: int) -> int

## The rail that the transfer leaves, and the rail that it leads to (indices).
func transfer_from_at(index: int) -> int

func transfer_target_at(index: int) -> int

## Where the window of the transfer opens, and where it closes, in metres along the route.
func transfer_opens_at(index: int) -> float

func transfer_closes_at(index: int) -> float

func transfer_direction_at(index: int) -> int
```

```gdscript
class_name GrindJudge
extends RefCounted
## Implemented by task `03-rail-grinding` (TD-058). The rail grind and the perfect route transition of a course
## (01 "Perfect actions": the rows "Rail grind" and "Perfect route transition"), owned by `SkillActionValidator`.
## The movement decides what a racer does on a rail; the judge reads the events of the tick and the `StepReport`
## and decides the rewards. A rail grind is paid once per rail id when the racer is safe after leaving the rail:
## at once if it left at the designated end on to the ground or by a completed transfer; when it lands unharmed,
## or snaps on to a rail, if it left at an end above the surface or by a hop (a clean exit). A hit or a fall
## before that pays nothing. A perfect route transition is paid once per id for a rail transfer that completed,
## and for a technical connector that the racer crossed in the air from a jump or a hop that began inside the
## window of the connector, when it lands unharmed. Every outcome is a record of the skill log with its reason.
## No node, no clock, no random source.

## The tag of a `grind_started` event: the racer snapped on from the air, or from the ground, or a rail transfer
## brought it there.
const TAG_JUMP: StringName = &"jump"
const TAG_ROUTE: StringName = &"route"
const TAG_TRANSFER: StringName = &"transfer"
## The tag of a `grind_ended` event: the designated end, a hop, a transfer (`TAG_TRANSFER`), or the hit that
## knocked the racer off (`minor` or `major`, the reasons of `SkillLog`).
const TAG_COMPLETED: StringName = &"completed"
const TAG_HOP: StringName = &"hop"
## The tag of a `transfer_started` event.
const TAG_LEFT: StringName = &"left"
const TAG_RIGHT: StringName = &"right"

## The rails, the rail transfers and the connectors of the course (null entries are left out); `economy` is the
## economy of the race, through which the judge pays and into whose log it writes.
func _init(rails: Array[GrindRail], transfers: Array[RailTransfer],
		connectors: Array[RouteConnector], params: MovementParams, economy: FlowEconomy,
		simulation: SimulationConfig, race_id: int) -> void

## True if the course has something to judge: a rail or a technical connector.
func is_active() -> bool

func has_rail(rail_id: int) -> bool

## The route of a rail; -1 for a rail that the course does not have.
func rail_route(rail_id: int) -> int

## The rail that a transfer leaves; `GrindState.NONE` for a transfer that the course does not have.
func transfer_rail(transfer_id: int) -> int

## True if a technical connector of the course has this transition id.
func has_transition(transition_id: int) -> bool

## The window of the connector at `index` of the course in ticks for the rate of the race (nearest tick, at
## least one); 0 for a connector that is not technical.
func transition_ticks(index: int) -> int

## The changes of the last `after_movement` or `finish`: `grind_started`, `grind_ended`, `transfer_started`, and
## one `perfect_action` per accepted grant. The list is the judge's own and is emptied by the next of those
## calls.
func changes() -> Array[FlowChange]

## One tick of a racer after its movement and the crash rules. `bits` are the events of the movement and
## `report` its report of this tick; `tick` is the race tick. A racer that has finished (`racing` false) keeps
## the entry tick of its grind in step with its rail and gets no record, no event and no grant.
func after_movement(tick: int, slot: int, grind: GrindState, flow: FlowComponent,
		motion: MotionState, bits: int, report: StepReport, racing: bool) -> void

## The racer finished: an undecided exit and an open transition close unpaid (`finished`), and so does the
## grind of a racer that is still on its rail. It stays on the rail.
func finish(tick: int, slot: int, grind: GrindState, flow: FlowComponent) -> void
```

**What the judge does in one tick** (`GrindJudge.after_movement`), in this order: (1) a `JUMP_STARTED` or a
`GRIND_HOPPED` sets `jump_tick`; (2) what an earlier tick left open, an undecided exit (`exit_rail_id`) and an open
transition (`transition_id`), is closed unpaid by a fall (`fell`) or a hit (`hit`) of this tick, or paid by a
`LANDED` or a `GRIND_STARTED` without one; (3) the rail events of the tick, in the order `GRIND_STARTED`,
`TRANSFER_STARTED`, `TRANSFER_MISSED`, `GRIND_TRANSFERRED`, `GRIND_HOPPED`, `GRIND_ENDED`, `GRIND_LOST`, each with
its event, its record or its payment; (4) a `ROUTE_CHANGED` over a technical connector. The table of every outcome
and reason is `docs/FLOW_SYSTEM.md` section 20.

One tick of one racer since this task (TD-044 item 2 with TD-048 to TD-050, TD-057 and TD-058): `begin`;
`before_movement`; if the racer is racing, its launch is open, its input has a `JUMP_CONTEXT` press **and it is not
on a rail**, `take_air_press` (a taken press is removed from the input of the movement; the press of a racer on a
rail is the grind hop of the movement, so the order of 01 is grind hop, landing window, trick window, jump); the
movement over the ramps and the rails (`step_on_course(..., ground, grind)`, with the grind only on a course that
has a rail or a technical connector); the re-base of the start of the tick after `ROUTE_CHANGED`; `crash` for a hit
or a fall; `SkillActionValidator.after_movement`; `after_launch` if the launch is open or the movement reported
`LAUNCHED` (a snap closes an open launch like a landing off its eligible surface); **`after_grind` on a course with
a rail or a technical connector**; the queued grants; `after_movement` of the economy; the tracker (a gate crossed
on a rail or in a hop counts like any other); at the finish `finish`, `finish_launch` and **`finish_grind`**. The
changes of the judge are published with the other FLOW changes of the racer in the order of the catalogue.

What the task changed in classes of earlier sections:

| Class | Change | Why |
|---|---|---|
| `MotionState` | The mode `GRINDING` appended (`MODE_COUNT` 5); the bytes are unchanged, the mode is one byte (section 4.12) | The grinding motion mode of the task; the free-run and hazard-run pins of Phase 01 stay |
| `MovementIntegrator` | `_init(params, network, rails)`, `get_rails`, `step_on_course(..., ground, grind)`, the events `GRIND_STARTED` to `TRANSFER_MISSED` (bits 14 to 20), the rows of the table above (section 4.12) | 01 "Rail grinding and parkour"; without a field or without a grind the movement is the one before, to the bit |
| `StepReport` | Gains `rail_id`, `transfer_id` and `airborne`, and by repair task `03-rail-grinding-fix1-1` `missed_transfer_id` (section 4.14) | The judge needs the rail, the transfer, the transfer that a lane press missed and whether a snap or a crossing came from the air |
| `RouteConnector` | Gains `technical`, `transition_id`, `transition_group_id`, `transition_window_seconds` and `transition_problems` (section 4.26) | Plan section 4.4: "a connector marked technical" |
| `RaceCourse` | Gains `rails`, `rail_transfers`, `RAIL_CLEARANCE_M`, `build_rail_field`, `rail_of`; `problems()` refuses the cases of TD-058 item 11 (section 4.16) | Rails are course data; I5 "a rail never forces a hit" |
| `RaceSetup` | `problems()` refuses a window of zero ticks and a transfer that needs a faster lane change (section 4.6) | I3 and I7 of plan section 4.3: both depend on the tick and the lane change |
| `RacerState` | Gains `grind: GrindState`, written after `launch` (section 4.4) | Every grind and every transition is decided once across a restore and a replay (row C3) |
| `RaceSimulation` | `SNAPSHOT_VERSION` 7; the rail field for the movement; the press of a racer on a rail is not offered to the launch windows; the grind after the launch; `restore` refuses a grind that does not fit the race (section 4.6) | TD-058 items 5 and 13 |
| `SkillActionValidator` | Owns the `GrindJudge`; `_init(..., rails, transfers, connectors)`, the grind API, two outcomes and two reasons (section 4.23) | Plan section 4.4: the validator pays the rail grind and the perfect route transition |
| `LaunchJudge` | A snap on to a rail resolves an open launch like a landing that is not on its eligible surface; no signature changed (section 4.25) | A racer that comes down on a rail has landed under control; the landing surface is not the rail |
| `FlowConfig` | `rail_grind_flow` 10 and `route_transition_flow` 20, pack values of 01 (section 4.22) | 01 "Perfect actions" |
| `FlowChange`, `RaceEvents` | `TRANSFER_STARTED`, `GRIND_ENDED`, `GRIND_STARTED` appended in this order: 26 event types (sections 4.16 and 4.22) | The task: "Append the new event types to RaceEvents" |

### 4.28 Slipstream: the draft and its encounter of task `03-slipstream`

The decision is TD-059 (who drafts, the times in ticks, the passive path, the place in the step, the events and
records, the state and its layout, the tunables, the re-pin, snapshot version 8 for a race with rivals and 7 for a
race of one racer). The rules as built, with their clauses of 01 and their tests, are
[`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md) section 21. `DraftState` and `SlipstreamJudge` live in `scripts/flow`
(layer S) and refer to `scripts/core`, `scripts/movement` (`MotionState`, `CollisionProxy`, `HazardField`: read
only) and the FLOW classes of section 4.22. The judge is owned by `RaceSimulation`, not by `SkillActionValidator`:
the validator decides one racer at a time inside the loop of the racers, and the slipstream needs the motions of
all racers after that loop. A race of one racer builds no judge, runs no pass and writes no slipstream: its
movement, its rewards, its bytes and its hashes are those of section 4.27, to the bit.

**In the step** (`RaceSimulation.step`, section 4.6), in a racing tick of a race with more than one racer:

| Where | What the slipstream adds |
|---|---|
| The loop of the racers | The motion of every racer that still races after its tick is listed as a source of a draft, with its position along the route in a packed list. Nothing is decided here |
| After the loop, before the ranking | One pass over the racers in the order of the racers. A racer that has finished and has something open ends it (`SlipstreamJudge.finish`). A racer that still races gets the verdict `NONE` without a call if no source is inside the forward gap, by the first comparison of `verdict_among`; else `verdict_among(motion, sources, end tick)`. A racer with the verdict `NONE`, the last verdict `NONE` and no open encounter is left alone; every other racer gets `advance`, which counts the draft, pays its points through `FlowEconomy.grant(SkillEvent.passive(...))` and writes the records |
| The events of the pass | `draft_started`, `flow_granted` (second tag `draft`) and `draft_ended` go into the lists of their types behind the last event of a racer that is not later in the order of the racers: inside one type the events still follow the racer slot |

The pass reads the motions as they are at the end of the tick and the boxes of the proxies at the race time of the
end of the tick, and writes only `RacerState.draft`, the FLOW of the racer through the economy, and the skill log.
It changes no motion and no speed: a draft is FLOW, nothing else.

```gdscript
class_name DraftState
extends RefCounted
## Implemented by task `03-slipstream` (TD-059). The slipstream of one racer after one tick (01 "Slipstream /
## overtaking"): how long it has drafted a rival without a break, the FLOW of its open encounter and how long it
## has been outside the range since. The field `RacerState.draft`. `RaceState` writes it into the canonical
## bytes of a race with more than one racer, so a restore or a replay continues an encounter and pays no point
## of it twice. `SlipstreamJudge` changes it inside `RaceSimulation.step`; presentation reads a copy and never
## writes.

## What the last racing tick decided for the racer: no rival in the eligible range; a rival in it (the racer
## drafts); or a rival inside the gap and the lateral tolerance that pays nothing, because it is on another
## route, on another level, or behind a solid proxy. Appended to, never renumbered: the canonical bytes hold the
## value.
enum Verdict { NONE, IN_RANGE, OTHER_ROUTE, OTHER_LEVEL, WALL }

const VERDICT_COUNT: int = 5
## Size of the canonical bytes of one state.
const BYTE_SIZE: int = 41

## Racing ticks in a row, the last one included, in which the racer was in the eligible range of a rival: above
## 0 exactly while `verdict` is `IN_RANGE`.
var draft_ticks: int = 0
## The part of the next FLOW point that the draft has earned, in units of one point divided by the tick rate:
## from 0 to below the tick rate.
var accrual: int = 0
## The points of the open encounter, from 0 to `FlowConfig.draft_encounter_cap_flow`. A point that a full meter
## cut off counts.
var encounter_flow: int = 0
## Racing ticks in a row outside the eligible range since the open encounter earned its last point; counted only
## while `encounter_flow` is above 0. The encounter closes when it reaches the renewal time.
var outside_ticks: int = 0
## The draft points decided for the racer in this race: the number of the last one, which is the opportunity of
## its reward key.
var points_total: int = 0
var verdict: Verdict = Verdict.NONE

## True if the racer drafts nobody and has no open encounter (`points_total` is not looked at).
func is_idle() -> bool

## Ends the draft and the encounter of the racer; `points_total` keeps its value.
func clear() -> void

func copy_from(other: DraftState) -> void

## Appends the state in the canonical byte layout: the fields in the order above, every `int` as `write_s64`,
## `verdict` as `write_u8`.
func write_to(writer: CanonicalWriter) -> void

## Takes every field from the reader. Returns false if the bytes end early or hold a state that no step can
## reach: a negative value, a verdict that does not exist, more points in the open encounter than in the race, a
## draft that runs without the verdict `IN_RANGE` or that verdict without a draft, ticks outside the range
## without an open encounter or during a draft, or a part of a point without a draft. The state is then not to
## be used. The bounds that depend on the tunables and the tick rate are those of `SlipstreamJudge.belongs`.
func read_from(reader: CanonicalReader) -> bool
```

```gdscript
class_name SlipstreamJudge
extends RefCounted
## Implemented by task `03-slipstream` (TD-059). The slipstream of a race (01 "Slipstream / overtaking"): which
## racer drafts a rival, and the passive FLOW that the draft earns. Built by `RaceSimulation` at set-up for a
## race with more than one racer and asked inside its `step`, after every racer has moved, so that the answer
## does not depend on the order of the racers. No node, no clock, no random source.
##
## A racer drafts when a rival that still races is ahead of it on the same route by a forward gap of
## `draft_min_gap_m` to `draft_max_gap_m` with a lateral offset of at most `draft_lateral_tolerance_m`, on the
## same level (heights that differ by at most `draft_level_tolerance_m`) and with no solid proxy between the two
## in plan view. Only a racer is a source. A draft that has lasted `draft_delay_seconds` without a break earns
## `draft_flow_per_second`, one point at a time through the passive path of `FlowEconomy.grant` (no combo step,
## no refresh of the grace, nothing at a full meter), at most `draft_encounter_cap_flow` per encounter. An
## encounter closes when the racer has been outside the range for `draft_renewal_seconds` without a break. The
## draft changes no speed. Every change is a record of the skill log with its reason.

## The action code of the reward key of a draft point (`SkillActionId`); its opportunity is the number of the
## point in the race of its racer, from 1.
const ACTION_CODE: int = 9
## The second tag of the `flow_granted` event of a draft point.
const TAG_DRAFT: StringName = &"draft"
## The reason of each `DraftState.Verdict` that is not a draft, in the order of that enum.
const VERDICT_REASONS: Array[StringName] = [
	SkillLog.REASON_OUT_OF_RANGE, &"", SkillLog.REASON_OTHER_ROUTE, SkillLog.REASON_OTHER_LEVEL,
	SkillLog.REASON_WALL,
]

## `economy` is the economy of the race, through which the judge pays and into whose log it writes. `proxies`
## are the proxies of the course in the order of `hazards`, the field that the race built from them.
func _init(economy: FlowEconomy, simulation: SimulationConfig, race_id: int,
		proxies: Array[CollisionProxy], hazards: HazardField) -> void

## The delay and the renewal time in ticks for the rate of the race: nearest tick, at least one.
func delay_ticks() -> int

func renewal_ticks() -> int

## What the racer with the motion `motion` gets in this tick. `sources` are the motions, after the movement of
## the tick, of the racers that still race (its own may be among them: no racer is ahead of itself); `end_tick`
## is the race time at the end of the tick, at which the proxies are looked at. A rival is inside the gap and
## the lateral tolerance if it is ahead along the route by `draft_min_gap_m` to `draft_max_gap_m` and its
## lateral offset is at most `draft_lateral_tolerance_m`; every bound belongs to the range. `IN_RANGE` if one
## such rival passes every test. Else the test that the rival which came furthest failed, in the order route,
## level, wall; `NONE` if no rival is inside the gap and the lateral tolerance. The order of `sources` changes
## nothing.
func verdict_among(motion: MotionState, sources: Array[MotionState],
		end_tick: int) -> DraftState.Verdict

## The changes of the last `advance` or `finish`, in the order in which they happened: `DRAFT_STARTED`, one
## `GRANTED` with the detail `draft` per point, `DRAFT_ENDED`. The list is the judge's own and is emptied by the
## next of those calls.
func changes() -> Array[FlowChange]

## One racing tick of a racer that still races, with what `verdict_among` gave for it. `tick` is the tick of the
## race, `slot` the slot of the racer, `flow` its FLOW.
func advance(tick: int, slot: int, draft: DraftState, flow: FlowComponent,
		verdict: DraftState.Verdict) -> void

## The racer finished: a draft that had started ends (`finished`), and nothing of the draft and of the encounter
## stays open. `DraftState.points_total` keeps its value.
func finish(tick: int, slot: int, draft: DraftState, flow: FlowComponent) -> void

## True if a restored draft state is one that the rule can reach in this race: idle for a racer that has
## finished; else an encounter of at most the cap, less than the renewal time outside the range, less than one
## point of accrual and none before the delay has passed or at the cap, and no more ticks of draft or outside
## the range than the race has raced (`racing_ticks`).
func belongs(draft: DraftState, finished: bool, racing_ticks: int) -> bool
```

**What the judge does in one tick of one racer** (`SlipstreamJudge.advance`; D is the delay and R the renewal time
in ticks, T the tick rate). With the verdict `IN_RANGE`: `outside_ticks` is 0 and `draft_ticks` grows by one; in
the tick in which it reaches D the draft starts (record `draft` / `started` and the change `DRAFT_STARTED`; or
only the record `draft` / `capped` if the open encounter holds its cap); in every later tick of an encounter below
its cap `accrual` grows by `draft_flow_per_second`, and each whole T of it is one point: `encounter_flow` and
`points_total` grow by one and the point is granted with the key `(race, slot, points_total, 9)`; at the cap the
draft ends (`capped`). With any other verdict: a draft that had started and was not capped ends with the reason of
the verdict (record and `DRAFT_ENDED`); a verdict that changes to `OTHER_ROUTE`, `OTHER_LEVEL` or `WALL` without
one writes one record with that reason; `draft_ticks` and `accrual` return to 0; and while the encounter holds a
point `outside_ticks` grows by one, and at R the encounter closes (`encounter_flow` 0). The table of every outcome
and reason is `docs/FLOW_SYSTEM.md` section 21.

What the task changed in classes of earlier sections:

| Class | Change | Why |
|---|---|---|
| `RacerState` | Gains `draft: DraftState`; `copy_from` copies it, `write_to` does not write it: the 451 bytes of a racer are the ones of TD-058 (section 4.4) | A race of one racer keeps its bytes and its hashes |
| `RaceState` | `writes_drafts(racer_count)`; `write_to` and `read_from` put the `DraftState` of each racer after the ranking, for a race with more than one racer only (section 4.4) | The encounter is in the canonical bytes: a restore or a replay inside an encounter pays nothing twice (D6) |
| `RaceSimulation` | `SNAPSHOT_VERSION` 8 for a race with rivals, `SOLO_SNAPSHOT_VERSION` 7 for a race of one racer, `snapshot_version_of`; the judge and the pass after the loop of the racers; `restore` refuses the version of the other kind and a slipstream that the rule cannot reach (section 4.6) | TD-059 items 5 and 7: the task raises the version and keeps the hashes of solo races, and the state hash covers the version |
| `FlowConfig` | Seven pack values of 01 (`draft_min_gap_m` 2.0, `draft_max_gap_m` 8.0, `draft_lateral_tolerance_m` 0.8, `draft_flow_per_second` 3, `draft_delay_seconds` 0.5, `draft_encounter_cap_flow` 12, `draft_renewal_seconds` 2.0) and the plan value `draft_level_tolerance_m` 1.8, each with its check in `problems()` (section 4.22) | 01 "Slipstream / overtaking"; the level is the plan value of TD-059 item 8 |
| `SkillLog` | The outcome `draft` and the reasons `started`, `out_of_range`, `other_route`, `other_level` and `wall` (`capped` and `finished` existed; section 4.22) | The task: "reasons go to the skill log" |
| `FlowChange`, `RaceEvents` | `DRAFT_STARTED`, `DRAFT_ENDED` appended in this order: 28 event types (sections 4.16 and 4.22) | The task: "draft events are appended to RaceEvents" |
| `FlowEconomy`, `SkillEvent`, `FlowComponent` | Unchanged: a draft point is the passive grant that they had (`SkillEvent.passive`, section 4.22) | 01 "FLOW economy": "passive gains do not increment or refresh combo" |

### 4.29 Segments: the templates, the registry and the assembler of task `03-segment-templates`

The decision is TD-060 (the folder and its place in the layer order, the data model, the ids, the neighbour rule,
the marked drop, the branch preview and its plan value, what is left to Phase 04). The guide for authors is
[`docs/TRACK_SEGMENT_GUIDE.md`](TRACK_SEGMENT_GUIDE.md): the fields, the eight templates, the id scheme and the
authoring rules. The ten classes (nine of the task and `RouteClearance` of its repair
`03-segment-templates-fix1-1`) live in `scripts/track_generation` (layer S) and refer to `scripts/core`,
`scripts/movement`, `scripts/flow` and `scripts/race`; no script of those four folders refers to them (R12 as
refined by TD-060: `track_generation` stands after `race`). None is a node, reads a clock or draws a random
number, and none loads a file: the registry and the layout are `Resource` files that the caller loads and hands to
`TrackAssembler`. No step reads a class of this section. The assembler runs once, before a race, and what it
makes is a `RaceCourse` of section 4.16 with the route graph of section 4.26 and the rails of section 4.27: a
race on an assembled course is a race like any other, and no state byte, hash or pin of an earlier task changed.

**From templates to a course.**

| Step | Class | What it holds or does |
|---|---|---|
| Data | `TrackSegmentDefinition` with its `SegmentTrack`s | One template: the pieces of its routes with their lanes, heights, hazard rows and gates; the connectors between the pieces; one `BranchPreview` per fork; anchors, skill opportunities, launches, rails and rail transfers; presentation data (transforms, centreline, bounds); metadata. Everything is local to the template |
| Lookup | `SegmentRegistry` | Each template once, found by its id. It refuses a duplicate id and names an unknown neighbour |
| List | `SegmentCourseLayout` | The ordered segment ids of a course, the course id, the lane width, the race times and the proxy shapes that the cells of the hazard rows name. Phase 04 replaces the fixed list by the list of a seeded manifest |
| Neighbours | `SegmentPort`, `TrackAssembler.neighbour_problems` | Every route that leaves a segment must enter the next one: the same branch id, lane count, lane indices and height. Each mismatch has a named reason |
| Assembly | `TrackAssembler.assemble`, `assemble_alone` | The pieces of the main route follow each other on route 0. A branch track that starts at a fork opens a route of the course, and the tracks of the same branch in the segments after it go on on that route until a merge or a drop. Local ids become ids of the course |
| Room between routes | `RouteClearance.problems` (repair `03-segment-templates-fix1-1`) | For every course that the assembler builds, read from the one world mapping of the course seen from above (`RaceCourse.plan_at`): where two routes cover the same ground their surfaces are one surface or lie at least `SegmentCourseLayout.headroom_m` (3.6 m) apart; no hazard of one route stands on ground of another inside its room; the lanes that a connector joins coincide in the world and run in one direction there. A finding is a problem of the assembly ("course: route closure:", "course: surface clearance:", "course: proxy clearance:") |
| Result | `CourseAssembly` with one `SegmentPlacement` per segment | The course, or the reasons why there is none (those of the layout, of the registry itself, of the templates, of the neighbours, of the course and of the room between its routes); where every segment lies; the previews in the coordinates of the course; the canonical bytes and the fingerprint of all of it. The knots of the centrelines are data of the course (`RaceCourse.centerline_s`, `CourseRoute.centerline_s`), written by the assembler |

**Ids.** `TrackAssembler.course_id_of(position, local_id)` is `(position + 1) * 1000 + local_id`, with local ids
from 1 to 999 in one name space per template: skill opportunities, the trick and the landing of a launch, rails,
rail transfers, route transitions and every reward group. The id of the course depends on the position of the
segment in the list and on the local id alone, so a change inside one segment moves no id of another. Proxy ids
stay those of the course (`RaceCourse.proxy_id_on`, by the row of the route); `SegmentPlacement.proxy_id` gives
the one of a row of a track.

**Presentation data (R4).** `TrackSegmentDefinition.entrance_transform`, `exit_transform`, the knots of the
centreline of every track, `collision_bounds`, `centerline_transform` and `derived_bounds` and
`SegmentPlacement.entrance` are data for the presentation, required by 03 ("entrance/exit transforms",
"collision bounds"). The assembler writes them and no step reads them: `scripts/race` cannot name a class of this
folder (R12). Since the repair `03-segment-templates-fix1-1` the knots of the centrelines of an assembled course
are data of the course itself (`RaceCourse.centerline_s` and `centerline_heading_deg` for route 0,
`CourseRoute.centerline_s` and `centerline_heading_deg` for a branch; sections 4.16 and 4.26): the course has one
world mapping, `RaceCourse.centerline_transform` and `plan_at`, which the presentation and `RouteClearance` read
and no step of the simulation does. A course without knots maps as it did before the repair.

```gdscript
class_name SegmentTrack
extends Resource
## Implemented by task `03-segment-templates` (TD-060). The piece of one route inside a segment template (03
## "Segment data and assembly": "branch IDs", "entrance/exit ... lane indices", "checkpoint gates"). Data of a
## `TrackSegmentDefinition`; positions are metres from the start of the piece. Track 0 of a definition is the
## piece of the main route. Every other track is the piece of a branch: it comes in from the segment before
## (`enters`) or starts at a fork of its own segment, and it goes on into the segment after (`leaves`) or ends
## at a merge or a drop of its own segment.

## The branch id of the main route.
const MAIN: StringName = &"main"
## The value of `gate_s` for a gate of the segment at which this track is not active.
const NO_GATE: float = -1.0
## The steepest peak heading of a swing, in radians.
const SWING_LIMIT_RAD: float = 1.5

## The branch that this piece belongs to: `MAIN`, or the id of a branch (`&"elevated"`).
@export var branch: StringName = MAIN
@export var lane_count: int = 5
## The lane of the lane grid of the main route that lane 0 of this track lies in where the track starts:
## with `lane_count` it gives the lane indices of the entrance of the track.
@export var lane_offset: int = 0
## Added by repair `03-segment-templates-fix1-1`: the lanes that the track moves across the lane grid
## between its start and its end (positive: to the right); its exit lies at `lane_offset + lane_shift`. The
## knots of its centreline must make that move (`TrackSegmentDefinition.problems`). 0 for the main route.
@export var lane_shift: int = 0
## Knots of the heading of a branch track seen from above, in degrees to the right of the entrance of the
## segment (`CourseRoute.plan_at`). Empty: straight in the direction of the entrance. The main track leaves
## them empty: its knots are those of the definition. Presentation data (R4).
@export var centerline_s: PackedFloat64Array = PackedFloat64Array()
@export var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()
@export var length_m: float = 0.0
## True if the piece starts at the entrance of the segment; false if it starts at a fork inside.
@export var enters: bool = true
## True if the piece ends at the exit of the segment; false if it ends at a merge or a drop inside.
@export var leaves: bool = true
## Knots of the height of the surface, in metres above the entrance of the main track of the segment: linear
## between the knots, level beyond them (`CourseRoute.profile_at`). Empty: level at 0 m.
@export var elevation_s: PackedFloat64Array = PackedFloat64Array()
@export var elevation_m: PackedFloat64Array = PackedFloat64Array()
## The hazard rows: one cell per lane, a shape key of the course layout or `RaceCourse.FREE_CELL`.
@export var row_s: PackedFloat64Array = PackedFloat64Array()
@export var row_cells: PackedStringArray = PackedStringArray()
## One entry per gate of the segment: its position on this track, or `NO_GATE`.
@export var gate_s: PackedFloat64Array = PackedFloat64Array()

func is_main() -> bool

## The height of the surface at `s`, in metres above the entrance of the main track.
func height_at(s: float) -> float

## The lanes of the main lane grid that the track lies in where it starts, in order.
func lane_indices() -> PackedInt32Array

## The peak heading, in radians, of a swing: two arcs of `half_length_m` metres each, the first turning out
## to the peak and the second back, which together move a track `across_m` metres sideways. Positive to the
## right. A swing needs `half_length_m` of at least 0.81 times the move.
static func swing_heading_rad(across_m: float, half_length_m: float) -> float

## The metres that a swing with the peak heading `heading_rad` travels forward: less than its length.
static func swing_forward_m(heading_rad: float, half_length_m: float) -> float

## Reasons why no course can be assembled from this piece. Empty when one can. What a course checks itself
## (the cells of the rows, the clearances) is left to `RaceCourse.problems`.
func problems() -> PackedStringArray
```

```gdscript
class_name BranchPreview
extends Resource
## Implemented by task `03-segment-templates` (TD-060). The preview of one fork (03 "Branch preview arrows ...
## provide enough reaction time at maximum speed"; docs/plans/PHASE_03.md section 4.3, rule I4): where the
## marker of the fork stands, and the reaction time that the stretch from the marker to the commit point of the
## fork must leave. Data of a `TrackSegmentDefinition`; `CourseAssembly.previews` holds the same values in the
## coordinates of the course. The presentation draws the marker; the simulation does not read it. The commit
## point of a fork is the last position at which a lane change can start and still select a route: the fork
## point minus the way of one lane change at the speed of the rule.

## The least `min_reaction_seconds` that the plan allows (rule I4: "at least 0.5 s").
const REACTION_FLOOR_SECONDS: float = 0.5

## The fork: an index of the connectors of the definition (of the course, in an assembly).
@export var connector: int = 0
## Where the marker stands on the route that the fork leaves, in metres along it.
@export var marker_s: float = 0.0
## Plan value (TD-060), not a pack value: the time that a racer has left for its choice after the lane changes
## that the choice needs.
@export var min_reaction_seconds: float = 1.0

## A new preview with the given values and the plan value of the reaction time.
static func create(new_connector: int, new_marker_s: float) -> BranchPreview

## The most lane changes that a racer in any lane of a route of `lane_count` lanes needs to reach the lane
## range of every route of the fork: the lanes that `fork` takes, and the lanes that stay.
static func lane_changes_needed(fork: RouteConnector, lane_count: int) -> int

## Where the commit point of `fork` lies, in metres along the route that it leaves.
static func commit_s(fork: RouteConnector, speed_mps: float, lane_change_seconds: float) -> float

## The time between the marker and the commit point of `fork` at `speed_mps`, in seconds.
func preview_seconds(fork: RouteConnector, speed_mps: float, lane_change_seconds: float) -> float

## Reasons why the preview breaks rule I4 for `fork` on a route of `lane_count` lanes, with racers at
## `speed_mps` whose lane change takes `lane_change_seconds`: the time from the marker to the commit point must
## be at least `min_reaction_seconds` plus one lane change time for each of `lane_changes_needed`. Empty when
## it holds.
func problems(fork: RouteConnector, lane_count: int, speed_mps: float, lane_change_seconds: float) -> PackedStringArray
```

```gdscript
class_name SegmentPort
extends RefCounted
## Implemented by task `03-segment-templates` (TD-060). One route at the entrance or at the exit of a segment
## template (03 "entrance/exit transforms and lane indices", "branch exit/rejoin compatibility"): the branch,
## its lanes in the lane grid of the main route and its height. Derived from the tracks of a
## `TrackSegmentDefinition` (`entrance_ports`, `exit_ports`). Two segments are neighbours only if every exit
## port of the first equals the entrance port of the same branch of the second.

## Heights that differ by less than this are equal (a numerical tolerance, in metres).
const HEIGHT_TOLERANCE_M: float = 0.000000001

var branch: StringName = SegmentTrack.MAIN
var lane_count: int = 0
## The lane of the lane grid of the main route that lane 0 of the route lies in.
var lane_offset: int = 0
## Metres above the port of the main route on the same side of the segment.
var height_m: float = 0.0

## A new port with the given values.
static func create(new_branch: StringName, new_lane_count: int, new_lane_offset: int, new_height_m: float) -> SegmentPort

## Why a racer cannot go on from this exit port into the entrance port `entrance` of the same branch, each
## reason by its name: "lane count mismatch", "lane index mismatch", "height mismatch". Empty when it can.
func mismatches(entrance: SegmentPort) -> PackedStringArray
```

```gdscript
class_name TrackSegmentDefinition
extends Resource
## Implemented by task `03-segment-templates` (TD-060). One segment template of Metro Madness (03 "Segment data
## and assembly"; docs/plans/PHASE_03.md section 4.6; docs/TRACK_SEGMENT_GUIDE.md). Data under
## resources/maps/segments/. Everything in a definition is local: positions are metres along a track of the
## definition (`route_id` of an anchor, a rail, a connector or an opportunity is the index of its track),
## heights are metres above the entrance of the main track, and ids are local ids from 1 to
## `LOCAL_ID_LIMIT - 1` in one name space per definition, which `TrackAssembler.course_id_of` turns into the
## ids of the course. The proxies of an opportunity are named by `RaceCourse.proxy_id` with the rows of track
## 0. The transforms, the centreline and the bounds are presentation data (R4): no step reads them. The local
## frame is that of `RaceCourse.centerline_transform`: x to the right, y up, travel along the negative z axis.

## Local ids are 1 to 999: `TrackAssembler.ID_STEP` ids per segment position.
const LOCAL_ID_LIMIT: int = 1000
const MIN_DIFFICULTY: int = 1
const MAX_DIFFICULTY: int = 5
## The space above the highest surface that the bounds must hold: the tallest proxy shape.
const BOUNDS_HEADROOM_M: float = 3.0
## The bounds are derived from the centreline at steps of this length.
const BOUNDS_STEP_M: float = 2.0
## Positions of the presentation data that differ by less than this are equal, in metres.
const SHAPE_TOLERANCE_M: float = 0.001
## Headings of the presentation data that differ by less than this are equal, in radians.
const HEADING_TOLERANCE_RAD: float = 0.000001

## The id of the template in 03 (`&"S01"`), unique in a registry.
@export var id: StringName = &""
## The name of the template in 03 ("Start platform").
@export var title: String = ""
@export var district: StringName = &""
## The scene of the segment (03 "scene"), as a path that the presentation alone loads: layer S may not name
## `PackedScene` (R2). Empty in Phase 03: the greybox is drawn from the data.
@export var scene_path: String = ""
## The frame of the entrance in the local space of the segment, and of the exit of the main track.
@export var entrance_transform: Transform3D = Transform3D.IDENTITY
@export var exit_transform: Transform3D = Transform3D.IDENTITY
## Knots of the heading of the main track: positions along it in order, and degrees to the right of the
## entrance, linear between the knots.
@export var centerline_s: PackedFloat64Array = PackedFloat64Array()
@export var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()
## The length of the main track, in metres.
@export var length_m: float = 0.0
## The logical stages that the segment spans, counted from its entrance: (0, gates inside it).
@export var stage_range: Vector2i = Vector2i.ZERO
## True if the last gate of the segment is the finish gate: the segment ends a course.
@export var finish_gate: bool = false
## The start lane of each slot; a segment that holds them starts a course.
@export var start_lanes: PackedInt32Array = PackedInt32Array()
## The pieces of the routes; track 0 is the main route.
@export var tracks: Array[SegmentTrack] = []
## Forks, merges and drops between the tracks: `from_route` and `to_route` are track indices.
@export var connectors: Array[RouteConnector] = []
## One preview per fork.
@export var previews: Array[BranchPreview] = []
## A box in the local space that holds every track with its headroom.
@export var collision_bounds: AABB = AABB()
## The ids of the templates that may follow this one.
@export var allowed_next: Array[StringName] = []
@export var difficulty: int = 1
## The time on the main track at the base speed, in seconds.
@export var traversal_seconds: float = 0.0
@export var anchors: Array[RecoveryAnchor] = []
## The perfect dodges and slides, on track 0 (KI-073).
@export var opportunities: Array[SkillOpportunity] = []
## The marked launches and drops with their landing surfaces, on track 0 (KI-073).
@export var launches: Array[LaunchOpportunity] = []
@export var rails: Array[GrindRail] = []
@export var rail_transfers: Array[RailTransfer] = []
@export var max_supported_speed_mps: float = 18.0
## Validation metadata: the version of the rules that the template was checked with, and the speeds and tick
## rates of that check.
@export var validation_version: int = 0
@export var validated_speeds_mps: PackedFloat64Array = PackedFloat64Array()
@export var validated_tick_rates: PackedInt32Array = PackedInt32Array()

## The track of the main route, or null for a definition without tracks.
func main_track() -> SegmentTrack

## The number of gates inside the segment.
func gate_count() -> int

## True if the segment starts a course.
func is_start() -> bool

## The index of the track of a branch, or -1.
func track_of(branch: StringName) -> int

## The routes at the entrance of the segment, in the order of the tracks.
func entrance_ports() -> Array[SegmentPort]

## The routes at the exit of the segment, in the order of the tracks.
func exit_ports() -> Array[SegmentPort]

## Every local id of the definition, in the order of its lists: the opportunities, the trick and the landing
## of each launch, the rails, the rail transfers and the route transitions.
func local_ids() -> PackedInt32Array

## The frame of the centreline of the main track after `s` metres, in the local space.
func centerline_transform(s: float) -> Transform3D

## Where the centreline of track `index` is seen from above after `s` metres, for lanes of `lane_width_m`,
## from an entrance at the origin (`CourseRoute.plan_at`): metres to the right of the centre of the entrance,
## metres along its direction, and the heading in radians. The main track follows the knots of the
## definition. A branch track starts on the entrance line in its lanes of the lane grid, or at its fork where
## the lanes of the fork go on, and follows its own knots (repair `03-segment-templates-fix1-1`).
func track_plan(index: int, s: float, lane_width_m: float) -> PackedFloat64Array

## The box in the local space that holds every track with its headroom, for lanes of `lane_width_m`: the lane
## grid along the centreline of the main track, from the lowest surface to `BOUNDS_HEADROOM_M` above the
## highest.
func derived_bounds(lane_width_m: float) -> AABB

## Reasons why no course can be assembled from this template, for lanes of `lane_width_m`: its id and district,
## its tracks and gates, its connectors and previews, the tracks that its content lists name, its local ids,
## its presentation data and its metadata. Empty when one can. What a course checks itself (rows, clearances,
## the rules of rails and launches) is left to `RaceCourse.problems` of the assembled course.
func problems(lane_width_m: float) -> PackedStringArray

## Reasons why a preview of the definition breaks rule I4 at `speed_mps` with lane changes of
## `lane_change_seconds`. Empty when every preview holds. For a definition without `problems`.
func preview_problems(speed_mps: float, lane_change_seconds: float) -> PackedStringArray
```

```gdscript
class_name SegmentRegistry
extends Resource
## Implemented by task `03-segment-templates` (TD-060). The segment templates that courses are assembled from
## (03 "Segment data and assembly"): each `TrackSegmentDefinition` once, found by its id. Data:
## resources/maps/segments/registry.tres names the template files; a caller loads that one file and hands the
## registry to `TrackAssembler` (the simulation layer loads nothing itself).

## The templates, in the order in which they were added: the district order of 03 in the data.
@export var definitions: Array[TrackSegmentDefinition] = []

## Adds a template. Returns why it was refused, or an empty text if it was added: a registry holds every id
## once ("duplicate id: ...").
func add(definition: TrackSegmentDefinition) -> String

func has_id(id: StringName) -> bool

## The template with this id (the first one, in a registry with `problems`), or null.
func find(id: StringName) -> TrackSegmentDefinition

## The ids of the templates, in the order of `definitions`.
func ids() -> Array[StringName]

## Reasons why the registry cannot be used, for lanes of `lane_width_m`: an empty entry, an id that stands
## twice ("duplicate id"), a neighbour in `allowed_next` that the registry does not hold ("unknown neighbour"),
## and the problems of every template. Empty when it can.
func problems(lane_width_m: float) -> PackedStringArray

## The reasons of `problems` that lie in the registry itself and in no template: an empty entry, an id that
## stands twice and a neighbour that the registry does not hold. `TrackAssembler` lists them, each with the
## prefix "registry: ", among the problems of every assembly, which then has no course (task
## `03-segment-templates-fix1-1`).
func entry_problems() -> PackedStringArray
```

```gdscript
class_name SegmentCourseLayout
extends Resource
## Implemented by task `03-segment-templates` (TD-060). What a course needs beside its segments: the ordered
## list of segment ids, the id of the course, the lane width, the times of the race and the proxy shapes that
## the hazard rows of the templates name. Data: resources/maps/phase03_course.tres is the fixed course of Phase
## 03. Phase 04 replaces the fixed list by the list of a seeded manifest (03 "Manifest includes ordered segment
## IDs"); the rest of the layout stays what it is.

@export var course_id: StringName = &""
## The ids of the templates of a `SegmentRegistry`, in the order of the course. The first holds the start
## lanes, the last the finish gate.
@export var segment_ids: Array[StringName] = []
@export var lane_width_m: float = 2.2
@export var countdown_seconds: float = 3.0
## The hard limit of the race time (04 "State machine").
@export var time_limit_seconds: float = 110.0
## The keys of the cells of the hazard rows, one character each, and the shape of each key
## (`RaceCourse.shape_keys`, `RaceCourse.shapes`).
@export var shape_keys: PackedStringArray = PackedStringArray()
@export var shapes: Array[CollisionProxy] = []
## Added by repair `03-segment-templates-fix1-1`: the room that a route needs above its surface where
## another route crosses over it, in metres (`RouteClearance`): the apex of a jump, the standing height of
## a racer and a slab (plan value, TD-060).
@export var headroom_m: float = 3.6

## Reasons why no course can be assembled with this layout. Empty when one can. The shapes and the times are
## checked by `RaceCourse.problems` of the assembled course.
func problems() -> PackedStringArray
```

```gdscript
class_name SegmentPlacement
extends RefCounted
## Implemented by task `03-segment-templates` (TD-060). Where one segment lies in an assembled course (03
## "Manifest includes ordered segment IDs, transforms ... stable IDs ... branch mapping"): its position in the
## list, the route of the course that each of its tracks is a piece of, and where the piece starts on that
## route. Written by `TrackAssembler`, read through `CourseAssembly.placements`. The transform is presentation
## data (R4).

## The index of the segment in the list of the course: with a local id it gives the id of the course
## (`TrackAssembler.course_id_of`).
var position: int = 0
var segment_id: StringName = &""
## True for the lead-in and the finish that `TrackAssembler.assemble_alone` generates.
var generated: bool = false
## The frame of the entrance of the segment in the world of the course.
var entrance: Transform3D = Transform3D.IDENTITY
## The height of the entrance of the main track, in metres above the start of the course.
var base_height_m: float = 0.0
## The stage of the course at the entrance of the segment: gate g of the segment ends the stage
## `first_stage + g`.
var first_stage: int = 0
## Per track of the segment: the route of the course, where the track starts on it in metres, and the index of
## its first hazard row among the rows of that route.
var route_ids: PackedInt32Array = PackedInt32Array()
var start_s: PackedFloat64Array = PackedFloat64Array()
var first_rows: PackedInt32Array = PackedInt32Array()
## The index in `RaceCourse.connectors` of connector 0 of the segment.
var first_connector: int = 0

## The position on its route of the course of a position `local_s` on track `track`.
func course_s(track: int, local_s: float) -> float

## The id in the course of the proxy that row `row` of track `track` places in `lane`
## (`RaceCourse.proxy_id_on`).
func proxy_id(track: int, row: int, lane: int) -> int

## Appends the placement in the canonical byte layout, the fields in the order above.
func write_to(writer: CanonicalWriter) -> void
```

```gdscript
class_name CourseAssembly
extends RefCounted
## Implemented by task `03-segment-templates` (TD-060). What `TrackAssembler` makes of an ordered list of
## segments: the course of a race, or the reasons why there is none, with the place of every segment in it and
## the presentation data that a `RaceCourse` does not hold (the branch previews). The knots of the centrelines
## are data of the course itself (`RaceCourse.centerline_s`, `CourseRoute.centerline_s`): the course has one
## world mapping (repair `03-segment-templates-fix1-1`). Equal inputs give equal `to_bytes`: Phase 04 puts
## the fingerprint into its manifest (03 "version/hash").

## The course, or null if the segments could not be joined.
var course: RaceCourse = null
## Reasons why no race can run on the assembly: those of the layout, of the registry, of the templates, of
## every pair of neighbours, `RaceCourse.problems` of the course and, for a course without those,
## `RouteClearance.problems` of it. Empty when one can.
var problems: PackedStringArray = PackedStringArray()
## One entry per segment of the list, in its order.
var placements: Array[SegmentPlacement] = []
## The previews of the forks in the coordinates of the course: `connector` is an index of
## `RaceCourse.connectors`, `marker_s` a position on the route that the fork leaves.
var previews: Array[BranchPreview] = []

## True if a race can run on the assembly.
func is_valid() -> bool

## The first placement of the segment with this id, or null.
func placement_of(segment_id: StringName) -> SegmentPlacement

## Reasons why a preview of the course breaks rule I4 at `speed_mps` with lane changes of
## `lane_change_seconds`. Empty when every preview holds. For an assembly with a course.
func preview_problems(speed_mps: float, lane_change_seconds: float) -> PackedStringArray

## Every value of the assembly in the canonical byte layout, in a fixed order: the problems, the course with
## everything it holds (each resource by the name and the value of each of its stored properties, in the order
## of their declaration; the knots of its centrelines among it), the placements and the previews.
func to_bytes() -> PackedByteArray

## The hash of `to_bytes` (`SimHash.hash_bytes`).
func fingerprint() -> int
```

```gdscript
class_name RouteClearance
extends RefCounted
## Implemented by task `03-segment-templates` (repair `03-segment-templates-fix1-1`, TD-060). The clearance
## between the routes of a course, read from its one world mapping seen from above (`RaceCourse.plan_at`):
## (1) where two routes cover the same ground, their surfaces are one surface or lie at least `headroom_m`
## apart; (2) no hazard of one route stands on ground that another route covers, inside the room of that
## route; (3) the lanes that a connector joins coincide in the world and run in one direction there. No node,
## no clock, no random source; `TrackAssembler` asks it for every course that it builds.

## The metres between two stations of a route, and the stations of a chunk.
const STATION_M: float = 1.0
const CHUNK_STATIONS: int = 8
## Every this many stations the edges of a strip are looked up on the other strip.
const SAMPLE_STATIONS: int = 1
## A point nearer than this to the edge of a strip, in metres, is not on it.
const EDGE_M: float = 0.01
## Surfaces whose heights differ by less than this, in metres, are one surface.
const LEVEL_M: float = 0.001
## A chunk whose chord is shorter than its length by less than this, in metres, is straight.
const STRAIGHT_M: float = 0.000000001
## On a chunk that is not straight, a point nearer than this to the edge of the strip is looked up again in
## the frame of the centreline at its own position.
const REFINE_M: float = 0.1
## The two sides of a connector lie within this of each other, in metres, and run in one direction within
## this, in radians (0.01 degree).
const CLOSURE_M: float = 0.01
const CLOSURE_RAD: float = 0.00017453292519943296

## Reasons why the routes of `course` do not keep their room from each other, for a room of `headroom_m`
## above every surface: each starts with "route closure:", "surface clearance:" or "proxy clearance:". Empty
## when they do, and for a course of one route. For a course without problems (`RaceCourse.problems`).
static func problems(course: RaceCourse, headroom_m: float) -> PackedStringArray
```

```gdscript
class_name TrackAssembler
extends RefCounted
## Implemented by task `03-segment-templates` (TD-060). Turns an ordered list of segment templates into the
## course of a race (03 "Segment data and assembly"; docs/plans/PHASE_03.md task 5): a `RaceCourse` with the
## route graph of TD-057, in a `CourseAssembly`. No node, no clock, no random source: equal lists give equal
## courses. Phase 04 hands it the list of a seeded manifest instead of the fixed one. The pieces of the main
## route follow each other on route 0. A branch track that starts at a fork of its segment opens a new route of
## the course; the tracks of the same branch in the segments after it go on on that route until one of them
## ends at a merge or a drop.

## Ids per segment position: the local ids are 1 to `ID_STEP - 1`.
const ID_STEP: int = TrackSegmentDefinition.LOCAL_ID_LIMIT
## The ids of the two segments that `assemble_alone` generates, and the prefix of its course ids.
const LEAD_IN_ID: StringName = &"LEAD_IN"
const FINISH_ID: StringName = &"FINISH"
const ALONE_PREFIX: String = "alone_"
## The generated lead-in: its length, the start lanes of its four slots, the fork into the first branch that
## the template is entered by, and the marker of that fork (plan values, TD-060).
const LEAD_IN_M: float = 80.0
const LEAD_START_LANES: PackedInt32Array = [2, 1, 3, 0]
const LEAD_FORK_S: float = 40.0
const LEAD_MARKER_S: float = 8.0
## The generated finish: its length, its finish gate, and the merge of the first open branch.
const FINISH_M: float = 60.0
const FINISH_GATE_S: float = 45.0
const FINISH_MERGE_S: float = 40.0
## Each further branch of a generated segment forks or merges this much earlier.
const WRAP_SPACING_M: float = 12.0
## A generated branch piece lies in lanes of the main route where it forks or merges and beside the main
## route where its height differs (`RouteClearance`): it swings between the two over two arcs of
## `WRAP_SWING_HALF_M` each, on the level of the main route, and climbs or descends over `WRAP_RAMP_M`,
## `WRAP_LEVEL_M` away from the swing, where it lies beside the main route. It has an anchor `WRAP_ANCHOR_S`
## from its start (repair `03-segment-templates-fix1-1`).
const WRAP_SWING_HALF_M: float = 13.0
const WRAP_RAMP_M: float = 12.0
const WRAP_LEVEL_M: float = 2.0
const WRAP_ANCHOR_S: float = 3.0

## The id in a course of the local id `local_id` of the segment at `position` of its list:
## `(position + 1) * ID_STEP + local_id`.
static func course_id_of(position: int, local_id: int) -> int

## The id of the course that `assemble_alone` builds for a template.
static func alone_course_id(segment_id: StringName) -> StringName

## The course of the segments `layout.segment_ids` of `registry`, in that order. The first must hold the start
## lanes and the last the finish gate. `CourseAssembly.problems` names every reason why no race can run on it;
## without a course if the segments could not be joined at all.
static func assemble(layout: SegmentCourseLayout, registry: SegmentRegistry) -> CourseAssembly

## The course of one template alone (03 "Every template independently playable"): the template between a
## generated lead-in (`lead_in_for`), unless it holds the start lanes itself, and a generated finish
## (`finish_for`), unless it holds the finish gate itself. The list of segment ids of the layout is not read;
## `allowed_next` is not asked for the generated segments.
static func assemble_alone(segment_id: StringName, layout: SegmentCourseLayout, registry: SegmentRegistry) -> CourseAssembly

## Why `after` cannot follow `before` in a course, each reason with its name: "neighbour not allowed" (asked
## only with `check_allowed`), "route mismatch" (a route leaves the one and does not enter the other), and for
## a route of both "lane count mismatch", "lane index mismatch" or "height mismatch" (`SegmentPort.mismatches`).
## Empty when it can.
static func neighbour_problems(before: TrackSegmentDefinition, after: TrackSegmentDefinition, check_allowed: bool = true) -> PackedStringArray

## The lead-in that `assemble_alone` puts before a template: a plain stretch of the main route with the start
## lanes, and for every branch that the template is entered by a plain fork with its preview, on to a piece
## that climbs to the height of the entrance and holds an anchor.
static func lead_in_for(definition: TrackSegmentDefinition, lane_width_m: float) -> TrackSegmentDefinition

## The finish that `assemble_alone` puts behind a template: a plain stretch of the main route with the finish
## gate, and for every branch that leaves the template a piece that descends to the main route, holds an anchor
## and merges before the gate.
static func finish_for(definition: TrackSegmentDefinition, lane_width_m: float) -> TrackSegmentDefinition
```

**What the task changed in classes of earlier sections:** nothing. `RaceCourse`, `CourseRoute`, `RouteConnector`,
`RouteGraph`, `GrindRail`, `RailTransfer`, `LaunchOpportunity`, `SkillOpportunity`, `RecoveryAnchor` and
`CollisionProxy` are used as they were; the snapshot versions, the state bytes and every pinned hash are those of
section 4.28.

**What is not in this section.** The eight templates and the fixed Phase 03 course are data, described in
`docs/TRACK_SEGMENT_GUIDE.md` sections 4 and 8. The generator, the manifest, the validator by simulation and the
seed sweep of the row "Track generation" of section 5 are Phase 04. The `DROP` kind of `RouteConnector` is not
used by a template: the marked drop of R04 is a launch from a level deck (TD-060 item 6). Nothing draws a
template yet: the scene field is empty and the route visuals are task `03-route-visuals-camera`.

### 4.30 Traversal: the reachability checker and the validation rules of task `03-traversal-validation`

Layer S (`scripts/track_generation`), engine classes `RefCounted` and `Resource` only, no node, no clock, no
random source, no thread. Rules I1 to I7 of docs/plans/PHASE_03.md section 4.3, stated for the course data in
docs/TRACK_SEGMENT_GUIDE.md section 10. The checker steps the real movement and collision code
(`MovementIntegrator.step_on_course` with the hazards, routes, rails and launch ramps of the course, as
`RaceSimulation` builds them); every safe path that it reports for the Phase 03 course is replayed in
`RaceSimulation` by the suites (tests/track_generation/traversal_kit.gd).

```gdscript
class_name TraversalProbe
extends RefCounted
## Implemented by task `03-traversal-validation`. Steps one racer of a course with baseline movement as the race
## does: the integrator with the network, the rails and the launch ramps of the course, the grind of the racer on
## a course with a rail or a technical connector, and the landing penalty of `LaunchJudge` (a no-press landing
## of a launch on its eligible surface: forward speed times `FlowConfig.landing_penalty_speed_factor`).

## The events that harm a racer.
const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR | MovementIntegrator.FELL)
## No launch is open.
const NO_LAUNCH: int = -1

## One racer of a probe: its motion, its grind, the launch whose landing is open (an index of `launches`, or
## `NO_LAUNCH`) and the race tick of its next step.
class Racer extends RefCounted:
	var motion: MotionState = MotionState.new()
	var grind: GrindState = GrindState.new()
	var launch: int = -1
	var tick: int = 0
	func copy_from(other: Racer) -> void
	func duplicate_racer() -> Racer

var params: MovementParams = null
var proxies: Array[CollisionProxy] = []
var hazards: HazardField = null
var integrator: MovementIntegrator = null
## The ramps of the launches for the movement; null without a launch, as in the race.
var ground: GroundProfile = null
## True on a course with a rail or a technical connector: the movement gets the grind of the racer.
var grinds: bool = false
var launches: Array[LaunchOpportunity] = []
var penalty_factor: float = 1.0
## The integrator steps made so far.
var steps: int = 0
var report: StepReport = StepReport.new()

func _init(course: RaceCourse, movement: MovementConfig, simulation: SimulationConfig, flow: FlowConfig = null) -> void

func get_course() -> RaceCourse

## The metres of one tick at the base speed.
func travel() -> float

## A grounded racer in the centre of `lane` of `route` at `s` with forward speed `speed`.
func free_racer(route: int, lane: int, s: float, speed: float) -> Racer

## A racer on the rail at `index` of the rail field at `s`, grinding.
func rail_racer(index: int, s: float) -> Racer

## One tick of the racer with the pressed bits `bits`; returns the events of the integrator.
func step(racer: Racer, bits: int) -> int

## True if the racer's body overlaps a proxy where it stands.
func overlaps(racer: Racer) -> bool

## The lane press that moves `motion` one lane on towards `target`, after the shifts it has queued; 0 if none.
func lane_bits(motion: MotionState, target: int) -> int

## True if the racer is on the ground with nothing running: no lane change, no queued shift, no buffer.
func is_settled(racer: Racer) -> bool
```

```gdscript
class_name TraversalChecker
extends RefCounted
## Implemented by task `03-traversal-validation` (TD-061). The first reachability checker (03 "graph connectivity
## with reachability simulation at baseline movement ... conservative timing buffers at speed cap"): for every
## hazard row of every route, from every state of the reachable set after the line of the row before it (or the
## start grid, a rail, a launch, a drop or an anchor), it proves a safe continuation with baseline movement only
## (lane presses, JUMP, SLIDE) by stepping `TraversalProbe`, at `PHASES` sub-tick offsets of the start. Each
## proven start class gives one entry of `paths`; each failure a named problem ("I1: ... is unsolvable",
## "I1: ... has no safe continuation", "I2: ... less than the ... m in which a lane change and the one queued
## behind it end", "I6: ...").

## The sub-tick offsets of a start (0, 1/3 and 2/3 of one tick of travel) at which a plan must clear its row.
const PHASES: int = 3
## The most room that a proof starts with before the earliest contact with its row, in seconds.
const MAX_LEAD_SECONDS: float = 1.0
## The ticks that a late start keeps before its lane presses must have ended.
const SPARE_TICKS: int = 4
## Where a proof that crosses a connector starts beyond its end, in metres.
const CONNECTOR_START_M: float = 0.5
## How long an event probe is followed until it is free, in seconds.
const SETTLE_LIMIT_SECONDS: float = 4.0
const EPSILON: float = 0.000001
## The kinds of the cells of a row, by the shape in the cell.
enum Cell { FREE, LOW, HIGH, WALL, GAP }
## The kinds of start states.
enum Start { GRID, FREE, AIRBORNE, SLIDING, GRIND, EVENT, ANCHOR }
## A plan's action besides its lane presses.
enum Action { NONE, JUMP, SLIDE }
## The kinds of lines.
enum Line { ROW, RAIL_END, LAUNCH, DROP, GRID }

var problems: PackedStringArray = PackedStringArray()
## One entry per proven start class: route, row (`row_key`), lane, start_kind, phases, target, action, start
## (motion bytes), rail (or `GrindState.NONE`), tick, presses (the pressed bits of each tick), end (motion bytes)
## and end_s.
var paths: Array[Dictionary] = []
var rows_checked: int = 0
var classes_checked: int = 0

func _init(course: RaceCourse, movement: MovementConfig, simulation: SimulationConfig, flow: FlowConfig = null) -> void

## Rule I2: the ticks in which a lane change and the shift queued behind it end: (1 + queue cap) x change.
func lateral_bound_ticks() -> int

## Rule I2: the ticks of a jump started before a line and of a buffered jump after it.
func vertical_bound_ticks() -> int

## The ticks of a slide and of the one that a kept press starts at its end.
func slide_bound_ticks() -> int

func get_probe() -> TraversalProbe

## The integrator steps of the probe so far.
func steps() -> int

## A copy of the rows: proxies grouped by route and row, with their cells.
func rows() -> Array[Dictionary]

## Every line: where a racer is past a row, a rail end, a launch, a drop or the start grid.
func lines() -> Array[Dictionary]

static func row_key(route_id: int, row: int) -> String

## Checks every row of every route; fills `problems`, `paths`, `rows_checked` and `classes_checked`.
func check() -> void

## The start states of the reachable set before `row` (one entry of `rows`).
func starts_for(row: Dictionary) -> Array[Dictionary]

## Where on `route` the free starts before a contact at `contact` begin: the reachable set is free from there.
func free_from(route: int, contact: float) -> float
```

```gdscript
class_name TraversalRules
extends RefCounted
## Implemented by task `03-traversal-validation` (TD-061). Rules I3, I5 and I6 of docs/plans/PHASE_03.md
## section 4.3 for one course and one configuration, by stepping `TraversalProbe`: every window is at least one
## tick wide ("I3: ... zero ticks wide"); every rail entry is reached by a baseline jump from a free racer ("I5:
## the entry of rail ... is out of the reach of a baseline jump"); every transfer is made from the first and the
## last tick of its window and missed one tick outside it ("I5: transfer ... needs a lane change faster than");
## every rail exit lands without a hit or falls to a usable anchor; every technical connector has its baseline
## alternative; every row and gap has an anchor behind it usable in its stage, none beyond the gate of its stage
## ("I6: ..."). `facts` names what was found.

const TICK_EPSILON: float = 0.000001
## Ticks that a rail probe is followed beyond its event before it counts as lost.
const SETTLE_LIMIT_SECONDS: float = 4.0

var problems: PackedStringArray = PackedStringArray()
## One entry per thing checked: "rule", "name" and what was found.
var facts: Array[Dictionary] = []

func _init(course: RaceCourse, movement: MovementConfig, simulation: SimulationConfig, flow: FlowConfig = null) -> void

func get_probe() -> TraversalProbe

## Checks every rule; with `checker` (a `TraversalChecker` of the same configuration after `check`) the rail entries
## start where its reachable set is free. Fills `problems` and `facts`.
func check(checker: TraversalChecker = null) -> void

## A window of `seconds` in ticks (`SimulationConfig.seconds_to_ticks`: rounded, at least one).
func window_ticks(seconds: float) -> int

## The whole ticks in which a racer at `speed` stays inside a stretch of `length` metres.
func stretch_ticks(length: float, speed: float) -> int
```

**What the task changed in classes of earlier sections:** nothing. The checker and the rules only read the course
and step the existing movement code; the snapshot versions, the state bytes and every pinned hash are those of
section 4.29. The rule I4 is `BranchPreview.problems` / `CourseAssembly.preview_problems` of section 4.29; the
negative fixture of C2 is refused by `RouteGraph` ("connector %d leads into another stage") of section 4.26.

### 4.31 Routes in the picture: the greybox pieces, the route display, the course seam and the camera of task `03-route-visuals-camera`

Presentation (layer P: `scripts/environment`, `scripts/camera`, `scripts/debug`, `scripts/capture`) and the
application shell (`scripts/app`); TD-063. Everything reads copies of the course and of racer states and writes no
state (R6); every world position comes from `RaceCourse.centerline_transform` and `RaceCourse.to_world`.

```gdscript
class_name RoutePieces
extends RefCounted
## Implemented by task `03-route-visuals-camera` (TD-063 item 1). The greybox pieces of a course with branches,
## heading knots, elevation or rails, from the course data alone. A piece is a solid between two cross-sections
## of one route; its eight corners are `RaceCourse.to_world` of its values, so two pieces that share an end
## share its corners and the surface of a curve has no gap.

## The value indices of a piece (a `PackedFloat64Array` of `VALUES` numbers); the heights are above the
## surface at each end.
const ROUTE: int = 0
const S0: int = 1
const S1: int = 2
const LATERAL0: int = 3
const LATERAL1: int = 4
const BOTTOM0: int = 5
const TOP0: int = 6
const BOTTOM1: int = 7
const TOP1: int = 8
## 1.0 for a piece of solid scenery (a collider for the camera, layer rule R8), else 0.0.
const SOLID: int = 9
const VALUES: int = 10

## The longest piece where a route runs straight, and where it turns.
const LEVEL_PIECE_M: float = 20.0
const CURVE_PIECE_M: float = 2.0
## A branch with at most this many lanes is narrow and gets walls instead of edges (03 "Risky: narrow lane").
const NARROW_MAX_LANES: int = 2
const WALL_WIDTH_M: float = 0.3
const WALL_HEIGHT_M: float = 1.2
## How far a divider runs along the edge of a branch from its fork, or up to its merge.
const DIVIDER_LENGTH_M: float = 15.0
const DIVIDER_WIDTH_M: float = 0.3
const DIVIDER_HEIGHT_M: float = 0.6
## Supports under a surface at least `SUPPORT_MIN_M` high; a surface piece whose top lies `DECK_MIN_M` high
## or more is a solid deck.
const SUPPORT_MIN_M: float = 1.0
const SUPPORT_SPACING_M: float = 8.0
const SUPPORT_SIZE_M: float = 0.6
const SUPPORT_INSET_M: float = 0.6
const DECK_MIN_M: float = 0.5
## The bar of a rail, square in section, and its posts.
const RAIL_BAR_M: float = 0.12
const RAIL_POST_M: float = 0.08
const RAIL_POST_SPACING_M: float = 4.0
## The ties of a transfer cue, along the route, and the height of its marking.
const TIE_LENGTH_M: float = 0.25
const MARK_HEIGHT_M: float = 0.012
## How far after a fork the side of its branch is read, and the least offset that is a side.
const SIDE_PROBE_M: float = 20.0
const SIDE_MIN_M: float = 0.5
const EPSILON_M: float = 0.000001

## The batches of this class; the ground batches are those of `CourseVisuals`.
const BATCH_WALLS: StringName = &"walls"
const BATCH_DIVIDERS: StringName = &"dividers"
const BATCH_SUPPORTS: StringName = &"supports"
const BATCH_RAILS: StringName = &"rails"
const BATCH_RAIL_POSTS: StringName = &"rail_posts"
const BATCH_TRANSFERS: StringName = &"transfer_cues"
const BATCH_DROPS: StringName = &"drop_lips"
## The launches of a course of pieces (task `03-route-visuals-camera-fix1-1`): per lane of a ramp, pieces from
## the bottom of the route surface up to `LaunchRamp.surface_height` (a level deck in the world over the falling
## surface of R04), and per lane of a landing surface a flat marking; `CourseVisuals` draws no wedge there.
const BATCH_RAMPS: StringName = &"launch_ramps"
const BATCH_LANDINGS: StringName = &"landing_marks"

## The six faces of a piece, four corner numbers each (bit 0 far end, bit 1 right side, bit 2 top).
const FACE_CORNERS: PackedInt32Array = [
	0, 1, 3, 2, 4, 5, 7, 6, 0, 1, 5, 4, 2, 3, 7, 6, 0, 2, 6, 4, 1, 3, 7, 5,
]

## True for a course with branches, heading knots, elevation or rails; a straight, level course of one
## route is drawn by `CourseVisuals` alone, as in Phase 01 and 02.
static func applies_to(course: RaceCourse) -> bool
func build(course: RaceCourse, holes: Array[CollisionProxy],
		previews: Array[BranchPreview]) -> void
func pieces_of(batch: StringName) -> Array
func batches() -> Array[StringName]
## One arrow per lane of the route that a fork leaves: "preview", "route", "s", "lane", "branch", "turn".
func arrows() -> Array[Dictionary]
static func make_piece(route_id: int, s0: float, s1: float, lateral0: float, lateral1: float,
		bottom0: float, top0: float, bottom1: float, top1: float,
		solid: bool) -> PackedFloat64Array
## The eight corners of a piece in the world; `known` shares the frames of the piece ends of one build.
static func corners(course: RaceCourse, piece: PackedFloat64Array,
		known: Dictionary[int, Dictionary] = {}) -> PackedVector3Array
static func surface_y(course: RaceCourse, route_id: int, s: float) -> float
static func route_length(course: RaceCourse, route_id: int) -> float
static func half_width(course: RaceCourse, route_id: int) -> float
static func is_narrow(course: RaceCourse, route_id: int) -> bool
## The ends of the pieces of a route from `from_s` to `to_s`: those two, every knot of its heading and of its
## elevation and every value of `extra` between them, and equal steps of at most `LEVEL_PIECE_M` between
## those (`CURVE_PIECE_M` on a stretch whose heading turns).
func cuts(route_id: int, from_s: float, to_s: float,
		extra: PackedFloat64Array) -> PackedFloat64Array
## The side to which the branch of a fork goes: -1 left, 1 right, 0 straight on; read `SIDE_PROBE_M` after
## the fork, from the middle of the lanes that it takes.
static func branch_side(course: RaceCourse, fork: RouteConnector) -> int
```

```gdscript
class_name RouteLines
extends RefCounted
## Implemented by task `03-route-visuals-camera` (TD-063 item 3; MASTER 15 route display). Segment end points per
## kind, from the course data alone (`RaceCourse.to_world`), so a greybox piece that does not match its route
## shows beside the lines.

const KIND_ROUTE: StringName = &"route"
const KIND_EDGE: StringName = &"edge"
const KIND_CONNECTOR: StringName = &"connector"
const KIND_RAIL: StringName = &"rail"
const KIND_GATE: StringName = &"gate"
const KINDS: Array[StringName] = [KIND_ROUTE, KIND_EDGE, KIND_CONNECTOR, KIND_RAIL, KIND_GATE]
const COLORS: Dictionary[StringName, Color] = {
	KIND_ROUTE: Color(0.95, 0.95, 0.95),
	KIND_EDGE: Color(0.55, 0.6, 0.7),
	KIND_CONNECTOR: Color(1.0, 0.6, 0.05),
	KIND_RAIL: Color(0.3, 0.9, 1.0),
	KIND_GATE: Color(0.3, 1.0, 0.45),
}
## The longest step along a route or a rail, the height of the lines above the surface, and the height of
## the post of a connector line.
const STEP_M: float = 2.0
const LIFT_M: float = 0.05
const POST_M: float = 2.0
const SEGMENTS_PER_CONNECTOR: int = 4
const SEGMENTS_PER_GATE: int = 4
const EPSILON_M: float = 0.000001

func build(course: RaceCourse) -> void
func lines_of(kind: StringName) -> PackedVector3Array
## 0, the length of the route, and equal steps of at most `STEP_M` between them.
static func samples(course: RaceCourse, route_id: int) -> PackedFloat64Array
## `from_s`, `to_s`, every value of `extra` between them and equal steps of at most `STEP_M` between each two.
static func steps(from_s: float, to_s: float, extra: PackedFloat64Array) -> PackedFloat64Array
## Route 0: each checkpoint, then the finish; a branch: `CourseRoute.gate_s`.
static func gates_of(course: RaceCourse, route_id: int) -> PackedFloat64Array
## The two ends across the lanes `first` to `last` of a route at `s`, at `height` above its surface.
static func across(course: RaceCourse, route_id: int, s: float, first: int, last: int,
		height: float) -> PackedVector3Array
```

**What the task changed in classes of earlier sections** (no state byte, snapshot version or pin):
- `CourseVisuals.build(course, simulation, previews = [])`: a course of `RoutePieces.applies_to` is drawn from the
  pieces, one `MeshInstance3D` per batch (`piece_node`), with a `ConvexPolygonShape3D` per solid piece in
  `TierAColliders` (`collider_points`; `collider_boxes` also returns their boxes), and the arrows of the previews
  (`arrow_node(preview, lane)`, `arrow_count`, `arrow_outline(branch)`); `route_pieces()` gives the pieces;
  `append_piece_triangles` is the meshing that the suite checks. Proxies and launches are placed on their own route.
- `FollowCameraModel` (section 4.19): a route change through a connector is followed without a cut
  (`connector_between`, `connector_shift`, the trail and `get_camera_place`), the height refers to the surface under
  the racer with the support of what it stands on (`get_support`), and on a course with heading knots the camera
  stands behind the racer along the chord `look_ahead_m` (`LOOK_AHEAD_M` 25) ahead (`look_share`, `LOOK_SHARE`
  1.0); `RAIL_LEAD_M` 6 m. A level, straight course is followed as before.
- `CollisionDisplay` (F3): the node `RouteLines`; `route_lines(kind)`, `route_vertex_count()`.
- `GameManager`: `--course=greybox|phase03` (`COURSE_NAMES`, `PHASE03_LAYOUT_PATH`, `SEGMENT_REGISTRY_PATH`);
  `AppContext.course_name` and `branch_previews`; `RaceScreen` hands the previews to `CourseVisuals.build`;
  `RaceScreen.marker_place(course, before, now, weight)` (static) and `get_marker_places()` for the offscreen
  indicators of rivals on any route and height.
- `ScriptedRaceRuns`: `script_paths(course_name)`, `run_limit(course_name)` (`PHASE03_SCRIPTS`: `route_safe`,
  `route_technical`), the inner class `RouteWays` (the way of every racing tick along the route graph, KI-079)
  and `way_of(course, from, to)`; the log line adds `fork_ticks`.
- The capture fixture `scenes/capture/route_capture.tscn` (`scripts/capture/route_capture.gd`) plays the shell
  with `--course=phase03` (section 5, row "Capture fixtures").

### 4.32 Traversal feedback of task `03-traversal-feedback`

_Added by task `03-traversal-feedback` on 2027-01-01 (TD-064; `docs/FLOW_SYSTEM.md` section 22). Presentation only:
every new type reads copies of state or confirmed events and writes no simulation state (R6); no folder rule of
section 3 changed._

- `RacerLean` (new, scripts/racers, `RefCounted`): `reset()`, `update(drawn_seconds, previous, current, grind) ->
  float` (the roll in radians, capped at `MAX_LEAN_DEG` 16), static `target_of(previous, current, grind)`,
  `get_roll()`, `get_target()`. `RacerVisual` owns one: `show_racer` applies its roll to the model node
  (`get_drawn_roll()`, `get_lean()`).
- `RacerEffects` (scripts/racers): `enum Layout { PER_SHAPE, MERGED }`, `layout` (set before the first
  `configure`; default `PER_SHAPE`, the nine multimeshes by node name of TD-053), `MERGED_NAMES` ("Sparks", "Pips",
  "Streaks"), `get_multimesh_nodes()`, `get_merged_buffer(name)`; `get_drawn_count(name)` answers the nine part
  names of `PART_NAMES` and `GRIND_PART` ("GrindSparks") in `MERGED`. `RaceScreen` sets `MERGED`. Shaders
  `assets/effects/racer_effect_spark_merged.gdshader` and `racer_effect_pip_merged.gdshader`.
- `RacerEffectsModel` / `RacerEffectsConfig`: the pool `EFFECT_GRIND_SPARKS` and the group "Grind sparks"
  (`grind_spark_cap` 16, `reduced_grind_spark_cap` 4, `grind_spark_cap_for(reduced)`; script defaults only).
- `HudCalloutModel` (scripts/ui): kinds `GRIND`, `RAIL_TRANSFER`, `ROUTE_TRANSITION` (`KIND_COUNT` 8),
  `set_transfer_ids(ids)`, static `transfer_ids_of(course)`, `kind_of(event, transfer_ids)`. `HudCalloutRow`:
  styles `callout_grind`, `callout_transfer`, `callout_route`. Task `03-traversal-feedback-fix1-1` (TD-064 item 1):
  `observe_event` keeps the `flow_granted` and callout events of the local racer (at most `MAX_WAITING_GRANTS` 64
  grants); `update(state)` takes the state copy after their ticks and shows the waiting callouts, each with the FLOW
  of its own grant found by its reward key in the ledger of the state; `get_waiting_count()`; static
  `action_code_of(kind)` (the `SkillActionId` action of the grant of a kind). `RaceHud.show_state` calls `update`
  before `advance`, so a callout appears in the frame of its events as before.
- `HudDraftIndicator` (new, scripts/ui, `PanelContainer`): `bind(log)`, `begin_race(local_slot, race_id)`,
  `observe_event(event)`, `set_reduced(reduced)`, `is_drafting()`, `is_shown()`, `get_label()`, `get_mark()`.
  `RaceHud` makes it once in `_ready` (node `DraftIndicator`), connects it to the bus with the other observers,
  places it right of the FLOW panel and returns it from `get_draft_indicator()`.
- `HudFormat.mapped_share(course, mapped_progress)`; `HudViewModel.get_progress()` is that share.
- `SkillReadout` (scripts/debug): static `grind_line(motion, grind)` and `draft_line(draft, flow_config, config)`.
- Theme: styles `callout_grind`, `callout_transfer`, `callout_route`, `draft_mark` (`resources/ui/fourward_theme.tres`);
  texts `HUD_CALLOUT_GRIND`, `HUD_CALLOUT_RAIL_TRANSFER`, `HUD_CALLOUT_ROUTE_TRANSITION`, `HUD_DRAFT`
  (`resources/ui/ui_text_en.tres`).

## 5. Implementing phase of each module

State on 2027-01-01 (tasks `01-sim-core-movement`, `01-collision-recovery`, `01-race-simulation`,
`01-playable-race-loop`, `01-follow-camera`, `01-placeholder-racer-rig`, `01-hud-shell`,
`01-input-latency-tick-rate`, `01-stress-corridor`, `01-performance-baseline`, `02-flow-meter-boost`,
`02-perfect-dodge-slide`, `02-powerstep-chain`, `02-trick-landing`, `02-flow-hud-feedback`,
`02-flow-audio-cues`, `03-route-graph`, `03-rail-grinding`, `03-slipstream`, `03-segment-templates` and
`03-route-visuals-camera`; KI-032).
Phase 00 built the three engineering modules of the first rows and its gate is accepted (commit `a731e76`).
Phase 01 is running: its first task built the core types and the free movement of one racer, its second the
swept collision against proxies and the three recoveries, its third the race (course, progress, events,
`RaceSimulation`, recorded input scripts), its fourth the playable greybox race (input, driver, application
shell, race screen, debug collision display, capture fixture), its fifth the follow camera of MASTER 6 with
its collision avoidance, the reduced-motion flag and its capture fixture, its sixth the temporary rigged
placeholder racer with its clip selector, four colour variants and capture fixture, its seventh the theme
skeleton and the HUD shell of the live race with its capture fixture, its eighth the latency instrument of
the benchmark harness, the state read-out of the debug module and the first export of Phase 01 (the boot
hand-over verified in an exported release build; TD-041, TD-042), its ninth the representative stress
corridor of the benchmark harness with the prototype environment kit of tiers A, B and C (a performance
prototype, not the art of Phase 08), which all stay **built,
gate pending** until the Phase 01 gate passes. Task `01-performance-baseline` added the per-race record of
the benchmark recorder (row "Benchmark harness"). Phase 02 is running: its second task, `02-flow-meter-boost`,
built the FLOW economy inside the simulation, task `02-perfect-dodge-slide` its first skill sources, the
perfect dodge and the perfect slide of `SkillActionValidator` on authored skill opportunities, task
`02-powerstep-chain` the Powerstep, and task `02-trick-landing` the trick and the perfect landing of the one
marked launch with the airborne priority of JUMP_CONTEXT (row "FLOW and skills"), and task `02-flow-hud-feedback`
the feedback that makes the FLOW loop visible (the FLOW panel and the callouts, the effects of the racer, the
camera feedback, the skill read-out; rows "Interface", "Racer visual", "Camera" and "Debug tools"), and task
`02-flow-audio-cues` the first feedback cues (row "Audio"), **built, gate
pending** until the Phase 02 gate passes. Phase 03 is running: its second task, `03-route-graph`, built the route
graph of the simulation (branches with their own lanes and elevation, forks, merges and drops inside the step,
gates on every route, mapped progress across routes, recovery on branches, the course checks and snapshot
version 6; rows "Movement and collision" and "Race"; section 4.26), and task `03-rail-grinding` the rails of the
simulation (rails with entry volumes, the grind, the grind hop, rail transfers and technical connectors inside
the step, the rail grind and the perfect route transition of `SkillActionValidator`, the course checks and
snapshot version 7; rows "Movement and collision", "Race" and "FLOW and skills"; section 4.27), and task
`03-slipstream` the slipstream of the simulation (the draft of a rival as passive FLOW, decided after the movement
of all racers, with its delay, its cap per encounter and its renewal, the encounter in the canonical bytes of a
race with rivals and snapshot version 8 for such a race; rows "Race" and "FLOW and skills"; section 4.28), and task
`03-segment-templates` the segment templates (`TrackSegmentDefinition`, the registry, the assembler with stable
ids, the eight authored templates as data and the fixed Phase 03 course with its fork, elevated branch, rails,
marked drop, shortcut and standing major hazard; row "Track generation"; section 4.29), and task
`03-route-visuals-camera` the presentation of courses with routes (the greybox pieces from the data with their
camera colliders, the route display of F3, the course seam `--course=phase03` of the shell and the follow camera
across curves, heights and connectors; rows "Environment", "Camera", "Debug tools", "Capture fixtures" and
"Application shell and driver"; section 4.31), **built, gate pending** until the Phase 03 gate passes. **Every other module is not implemented.** A state other
than "not implemented" names the task and its evidence path (section 6). A phase number means "built in that phase and proven by its gate" (the gates are in
`docs/DEVELOPMENT_ROADMAP.md` section 1).

**This table decides the phases.** Sections 2.2 and 2.3 repeat them; a phase is changed here first, then there.
The column "Systems" names the systems of section 2.2 and the modules of section 2.3 that the module covers. If
they do not all have the phases of the module, brackets in the phase cell give each of them its own list. Without
brackets, each of them has the phases of the module. A first phase in sections 1.2 and 1.3 is the phase in which
this table first builds what the folder holds.

| Module | Systems (sections 2.2 and 2.3) | Folder | Built in phase | What each phase adds | State |
|---|---|---|---|---|---|
| Test harness | Test harness | `tests/harness` | 00 | Task `00-executable-baseline`: runner, suite discovery, preservation tests | **implemented**: task `00-executable-baseline`, evidence `development/autonomy/evidence/00-executable-baseline/`; the Phase 00 gate is accepted (commit `a731e76`) |
| Boot scene | Boot | `scripts/boot`, `scenes/boot` | 00, 01 | 00: task `00-executable-baseline`: main scene, boot arguments. 01: task `01-playable-race-loop`: hand-over to a registered target (`race`, `benchmark`; TD-036); task `01-input-latency-tick-rate`: the target `latency` | **partly implemented**: Phase 00 has passed its gate (task `00-executable-baseline`, evidence `development/autonomy/evidence/00-executable-baseline/`; commit `a731e76`). The hand-over of Phase 01 is **built, gate pending**: task `01-playable-race-loop`, evidence `development/autonomy/evidence/01-playable-race-loop/`; verified on the editor binary by that task, and in an exported release build by task `01-input-latency-tick-rate` (the targets `latency`, `race` and `benchmark`, started through `tools/dev/run_build` with no `override.cfg`; TD-042; evidence `development/autonomy/evidence/01-input-latency-tick-rate/`, `COMMANDS.md` sections 8 and 9; KI-026 resolved) |
| Benchmark harness | Benchmark harness | `scripts/benchmark`, `scenes/benchmark`, `resources/benchmark` | 00, then every phase | Task `00-benchmark-harness`: greybox corridor, recorder, runner, tools. Later phases add their own scenes to its scene list | **partly implemented**: task `00-benchmark-harness`, evidence `development/autonomy/evidence/00-benchmark-harness/`; Phase 00 has passed its gate, each later phase still adds its scenes. Phase 01 added the latency instrument, **built, gate pending**: task `01-input-latency-tick-rate`, evidence `development/autonomy/evidence/01-input-latency-tick-rate/` (`COMMANDS.md`, `latency/INDEX.md`; TD-041; `docs/BENCHMARKING.md` section 15): `LatencyProbe` (`scenes/benchmark/latency_probe.tscn`, the boot target `latency`), `LatencyArgs`, `LatencyStats`, `LatencyInjector` (presses injected from a second thread at seeded times) and `LatencyCost` (step and restore-plus-replay cost inside rendered frames); it runs in the editor binary and in an exported release build. Phase 01 added the representative stress corridor, **built, gate pending**: task `01-stress-corridor`, evidence `development/autonomy/evidence/01-stress-corridor/` (`COMMANDS.md`, `bench_editor/`, `bench_export/` and `bench_export_debug/` with their `INDEX.md`, `CAPTURES.md`; `docs/BENCHMARKING.md` section 16): `BenchStressCorridor` (a second composition of the benchmark scene beside the unchanged greybox corridor, selected by the presets `stress_representative` and `stress_heavy`), `BenchStressActors` (four rigged racers on the real `RaceSimulation` through `SimulationDriver` with recorded scripts at 18 m/s, the follow camera, the HUD shell, the moving hazard at the race tick, capped effects), `BenchStressRace` (the race bundle), `BenchMemoryProbe` (the memory experiment of KI-027), the switches `--simulation` and `--hud`, the result additions `simulation`, `effects`, `growth` and `memory.process_probe`, and the switch-aware configuration of `BenchIndex`; it runs in the editor binary and, through the boot hand-over, in exported release and debug builds. Phase 01 added the per-race record, **built, gate pending**: task `01-performance-baseline`, evidence `development/autonomy/evidence/01-performance-baseline/` (`COMMANDS.md`, `tables.md`, `bench/INDEX.md`, `bench_debug/INDEX.md`; `docs/BENCHMARKING.md` sections 16.11 and 16.12): the benchmark runner notes each race that a corridor begins (`races_begun`, 0 for the greybox corridor) through `BenchRecorder.note_race_start`, and `BenchRecorder.races_record` gives the result key `races` (per race its frames, frame statistics, first frame, the longest frame of its first 1.0 s and the largest and last snapshot of static and video memory, nodes and objects, and the growth from the first to the last complete race); beside the unchanged Phase 00 file stands the Phase 01 budget file `resources/benchmark/budget_phase01_stress_corridor.json` (`docs/PERFORMANCE_BUDGETS.md` section 8.6) |
| Core types | Core types | `scripts/core` | 01 | Ticks, identifiers, `InputFrame`, `RaceEvent`, `SimulationConfig`, random streams, hash | **built, gate pending**: task `01-sim-core-movement`, evidence `development/autonomy/evidence/01-sim-core-movement/` (sections 4.2, 4.3, 4.5, 4.8 and 4.11) |
| Movement and collision | MovementComponent, Momentum | `scripts/movement` | 01, 03 (MovementComponent: 01, 03; Momentum: 01) | 01: MovementComponent: lanes, jump, slide, buffers, swept collision against obstacle proxies, the three recoveries; Momentum: speed. 03: MovementComponent: rails, transfers, route connectors | **built, gate pending** for Phase 01: the free movement (lanes, jump, slide, buffers, speed; section 4.12), task `01-sim-core-movement`, evidence `development/autonomy/evidence/01-sim-core-movement/`; the swept collision against proxies and the three recoveries (section 4.14), task `01-collision-recovery`, evidence `development/autonomy/evidence/01-collision-recovery/`. For the marked launch of Phase 02 (row "FLOW and skills"), task `02-trick-landing` (evidence `development/autonomy/evidence/02-trick-landing/`; TD-050 item 1; section 4.12) added the ramps of the ground profile (`LaunchRamp`, `GroundProfile.set_ramps`), the take-off at the lip (`LAUNCHED`) on the parabola of the jump gravity and the landing on a ramp surface, through `step_on_course(..., ground)`; a route without ramps moves as before, and the pins of `MotionState` are unchanged. **Built, gate pending** for the route connectors of Phase 03: task `03-route-graph`, evidence `development/autonomy/evidence/03-route-graph/` (`COMMANDS.md`, `progress_continuity.txt`; TD-057; section 4.26): `RouteConnector` (fork, merge, drop with a lane map) and `RouteNetwork` (the lanes of every route and its connectors, converted once at set-up); `MovementIntegrator.new(params, network)` uses the lanes of the racer's route in every lane rule, so a lane change stops at the edges of that route, and takes a racer across the connector that it crosses in the lane it is moving to, in the same tick, after the sweep and before the landing (`ROUTE_CHANGED`, `StepReport.connector_index` and `mapped_start_s`): the position re-based, lateral position and lanes shifted by the lane map, queued shifts off the new route dropped, at a drop the height re-based by the elevation difference and the racer in the air; a hit, a crash and a fall recover on the route of the racer. Without a network the movement is the one before, to the bit: the free-run and hazard-run pins of `MotionState` are unchanged. **Built, gate pending** for the rails of Phase 03: task `03-rail-grinding`, evidence `development/autonomy/evidence/03-rail-grinding/` (`COMMANDS.md`, `RAIL_WINDOWS.md`; TD-058; section 4.27): `GrindRail` and `RailTransfer` (course data: a line above the centre of a lane with a height profile, an entry volume with its s, lateral and height tolerances, a minimum entry speed, a speed cap, the required clearance and the designated end; a marked transfer between two rails in adjacent lanes with its window), `RailField` (what the step reads, converted once at set-up), `GrindState` (the rail and the transfer of a racer, written by the movement; its other fields are the judge's, row "FLOW and skills") and the mode `MotionState.Mode.GRINDING`; `MovementIntegrator.new(params, network, rails)` with `step_on_course(..., ground, grind)` snaps a racer on to a rail inside every entry tolerance and with the entry speed, from a jump or from the ground, carries it forward at most at the cap of the rail and over a gap, makes the grind hop of a `JUMP_CONTEXT` press, starts a transfer for a lane press inside its window and drops every other lane press, and ends the grind at the designated end, by the hop or by a hit (`GRIND_STARTED` to `TRANSFER_MISSED`; `StepReport.rail_id`, `transfer_id`, `missed_transfer_id` and `airborne`; the last but one by repair task `03-rail-grinding-fix1-1`, evidence `development/autonomy/evidence/03-rail-grinding-fix1-1/`). Without a rail field or without a grind the movement is the one before, to the bit: the free-run and hazard-run pins of `MotionState` are unchanged. Proven on the fixture course of `tests/race/rail_kit.gd` at 60 and 120 ticks per second and at 12 and 18 m/s; rails are not drawn and make no sound yet (KI-075) |
| Race | RaceManager, RaceProgressTracker, RaceEventBus | `scripts/race`; data in `resources/maps` | 01, 03, 04, 05 (RaceManager: 01, 04, 05; RaceProgressTracker: 01, 03, 04; RaceEventBus: 01, 05) | 01: `RaceSimulation`, RaceManager, RaceProgressTracker on one route, finish gate, countdown and hard limit in ticks (TD-033), RaceEventBus. 03: RaceProgressTracker: branches and checkpoints across them. 04: RaceManager and RaceProgressTracker: manifest-driven hazards, pickups, recovery rules. 05: RaceManager: start on a shared future tick and finish grace; RaceEventBus: events received from the host | **built, gate pending** for Phase 01: task `01-race-simulation`, evidence `development/autonomy/evidence/01-race-simulation/` (sections 4.4, 4.6, 4.7, 4.16 and 4.17): `RaceSetup`, `RaceState`, `RacerState` and `RaceSimulation` for one to four racers with set-up, step, copy, snapshot, restore and hash; the greybox course as `RaceCourse` data; RaceProgressTracker with checkpoints in order, ranking and the finish with its fraction; the countdown and the hard limit; the seven first race events; RaceEventBus; 14 recorded input scripts and the clean-finish checker, with ten headless clean finishes (`finish_runs.jsonl`). Of RaceManager, the inputs of the local racer are gathered for each tick by the simulation driver through its input provider since task `01-playable-race-loop` (row "Application shell and driver"; section 2.4); the inputs of AI and remote racers are Phases 04 and 05. **Built, gate pending** for the branches of Phase 03: task `03-route-graph`, evidence `development/autonomy/evidence/03-route-graph/` (`COMMANDS.md`, `progress_continuity.txt`, `repin_first_run.txt`; TD-057; section 4.26): `CourseRoute` and the route fields of `RaceCourse` (branches with their own length, 2 to 5 lanes, elevation profile, gates and hazard rows; connectors; the elevation of route 0), `RouteGraph` (the checks with their named reasons: a connector into another stage, a gate missing on an active route, overlapping connectors, a lane map out of range, an anchor beyond a gate, an elevation step without a connector; the gates and the stage of every route; the mapped progress in metres of route 0, piecewise linear through forks, gates and merges), RaceProgressTracker across routes (a racer crosses only the gate of its stage on its own route; `RacerState.mapped_progress`; the ranking of TD-005 on one scale), recovery anchors per route filtered by stage, the tick rule of `RaceSetup.problems`, and snapshot version 6 (versions 1 to 5 and a route that the course does not have are refused; the race pins re-pinned by `docs/TESTING_GUIDE.md` section 9.3, the finish ticks and fractions of the 14 scripts and of the safe and skilled scripts unchanged). Proven on the fixture course of `tests/race/route_kit.gd` at 60 and 120 ticks per second and at 12 and 18 m/s (rows C1, C2, C4, C5 and C7 of `docs/plans/PHASE_03.md` section 4.2 for running, jumping and falling); the greybox course and the stress corridor stay courses of one route. Branches are drawn as a straight placeholder until task `03-route-visuals-camera` (KI-074; since that task every route of a course with heading knots is drawn with its shape, row "Environment"); skill opportunities and marked launches stay on route 0 (KI-073). **Built, gate pending** for the rails of Phase 03 in the race: task `03-rail-grinding`, evidence `development/autonomy/evidence/03-rail-grinding/` (`COMMANDS.md`, `RAIL_WINDOWS.md`, `repin_first_run.txt`; TD-058; section 4.27): `RaceCourse.rails` and `rail_transfers` with `build_rail_field` and the checks with their named reasons (a rail off its route or lane, beyond the finish gate, near a connector end, over another rail of its lane or over the ramp of a launch; a transfer that does not join two rails in adjacent lanes or whose window leaves them; an opportunity id that stands twice; a solid proxy in the required clearance of a rail), the two tick rules of `RaceSetup.problems` (a window of zero ticks, a transfer that needs a faster lane change), `RacerState.grind` in the canonical bytes with snapshot version 7 (versions 1 to 6 and a grind that does not fit the course or the motion are refused; the race pins re-pinned by `docs/TESTING_GUIDE.md` section 9.3, the finish ticks and fractions of the 14 scripts and of the safe and skilled scripts unchanged), the priority of `JUMP_CONTEXT` in `RaceSimulation.step` (grind hop, then the landing window, then the trick window, one action per press), gates crossed on a rail or in a hop counted in order, the fall from a rail recovered at an anchor of the stage of the racer, and the event types `transfer_started`, `grind_ended` and `grind_started` (26 types). Row C3 of `docs/plans/PHASE_03.md` section 4.2 holds on the fixture course of `tests/race/rail_kit.gd` at 60 and 120 ticks per second and at 12 and 18 m/s; the greybox course and the stress corridor have no rail. **Built, gate pending** for the slipstream of Phase 03 in the race: task `03-slipstream`, evidence `development/autonomy/evidence/03-slipstream/` (`COMMANDS.md`; TD-059; section 4.28): the pass of `RaceSimulation.step` after the loop of the racers and before the ranking, in a race with more than one racer only (row "FLOW and skills"); `RacerState.draft`, written by `RaceState` after the ranking for such a race (`RaceState.writes_drafts`), with snapshot version 8 for a race with rivals and the unchanged version 7 and bytes for a race of one racer (`RaceSimulation.snapshot_version_of`; each kind refuses the version of the other, the versions 1 to 6 and a slipstream that the rule cannot reach; the pins of the races with rivals re-pinned by `docs/TESTING_GUIDE.md` section 9.3, every pin of a race of one racer and every finish tick and fraction unchanged), and the event types `draft_started` and `draft_ended` (28 types). Everything of Phases 04 and 05 is not implemented |
| Input | PlayerController | `scripts/input` | 01, 10 | 01: input map as an addition to `project.godot`, sampler, race and menu contexts (KI-017). 10: rebinding and controller checks | **built, gate pending** for Phase 01: task `01-playable-race-loop`, evidence `development/autonomy/evidence/01-playable-race-loop/` (TD-035, TD-037; section 4.18): the ten actions of 01 in the input map with their keyboard and controller defaults; `RaceInputSampler`, which turns device events into one `InputFrame` per stepped tick, with dead zone, release level and an optional lane repeat as settings; the input contexts `MENU` and `RACE`. Controller events are tested as injected events only (KI-007, KI-044). Everything of Phase 10 is not implemented |
| Application shell and driver | GameManager, SceneTransitionManager, SettingsManager, Simulation driver | `scripts/app`, `scenes/app` | 01, 05, 09, 10 (GameManager: 01, 05, 09; SceneTransitionManager: 01, 09; SettingsManager: 09, 10; Simulation driver: 01) | 01: GameManager and SceneTransitionManager: shell that starts a race; simulation driver. 05: GameManager: host, join and leave flows. 09: GameManager, SceneTransitionManager and SettingsManager: the whole journey of MASTER 4. 10: SettingsManager: saved settings | **built, gate pending** for Phase 01: task `01-playable-race-loop`, evidence `development/autonomy/evidence/01-playable-race-loop/` (TD-036, TD-037; sections 4.7 and 4.18): `GameManager` with the typed context `AppContext` and no autoload; `SceneTransitionManager` as the swap of one child screen; `SimulationDriver`; the race screen `RaceScreen` (`scenes/race/race_screen.tscn`, script in `scripts/app`) with its countdown text and restart, both replaced by the HUD of task `01-hud-shell` (row "Interface"; `RaceScreen.start_race` also takes recorded scripts for rival slots, for capture fixtures); its scripted mode `ScriptedRaceRuns` with ten consecutive clean rendered finishes whose finish tick, fraction and hashes equal the headless ones (`rendered_finish_runs.jsonl`). Since task `01-follow-camera` (section 4.19) the context also carries the tunables of the camera and the reduced-motion flag, and the race screen holds the follow camera and hands it the frame interval. Since task `02-flow-hud-feedback` (evidence `development/autonomy/evidence/02-flow-hud-feedback/`, `COMMANDS.md` section 3; KI-064) the context also carries the FLOW tunables of `resources/flow/flow_config.tres`, which the race screen and the scripted runs put into `RaceSetup.flow` and hand to the HUD, and the reduced-effects flag; the race screen hands the FLOW feedback to the camera, the effects of the racer and the HUD. Since task `03-route-visuals-camera` (evidence `development/autonomy/evidence/03-route-visuals-camera/`, `COMMANDS.md` rows 30, 72 and 73; TD-063 item 4; section 4.31) the shell takes `--course=greybox|phase03` (default `greybox`): `phase03` assembles the Phase 03 course from its segments into the context with the previews of its forks, the race screen draws it, and the scripted mode plays its two G1 runs `route_safe` and `route_technical` (`--script-runs` 1 to 2), whose rendered finishes and hashes equal the headless ones. Not implemented: background loading, warm-up, the loading screen and back navigation of SceneTransitionManager (Phase 09); SettingsManager; everything of Phases 05, 09 and 10 |
| Racer visual | Racer visual | `scripts/racers`, `scenes/characters` | 01, 07 | 01: placeholder racer on a temporary rig (TD-019). 07: the four athletes and the animation set | **built, gate pending** for Phase 01: task `01-placeholder-racer-rig`, evidence `development/autonomy/evidence/01-placeholder-racer-rig/` (TD-039, A-050; section 4.20; `COMMANDS.md`, `CAPTURES.md`, `captures/`): the placeholder racer on a temporary rig, made by the Blender generator `asset_sources/characters/placeholder_racer/generate_placeholder_racer.py` (two runs, the same SHA-256) and imported by the editor (`assets/characters/placeholder_racer.glb`: 159 480 bytes, 1 mesh of 4 surfaces and 704 triangles, 4 materials, 15 bones, 9 clips); `RacerClipSelector` chooses the clip and its time from the simulation state; `RacerVisual` draws the model at the interpolated state with the animation player in manual mode, in four colour variants that share mesh, skin, skeleton and animation library; the race screen draws it; `tests/architecture` scans `scripts/racers` for writes of simulation state (R6). The ten rendered finishes keep their finish tick, fraction and hashes (`rendered_finish_runs.jsonl`). Before it, task `01-playable-race-loop` (evidence `development/autonomy/evidence/01-playable-race-loop/`) built `RacerStandIn`, the box of the racer volume, which `RacerVisual` extends (KI-054). The model is temporary and not compared with the pitch. Task `02-flow-hud-feedback` (evidence `development/autonomy/evidence/02-flow-hud-feedback/`; TD-053; `docs/FLOW_SYSTEM.md` section 19.4) added the FLOW effects of the shown racer, **built, gate pending**: `RacerEffectsModel` (a ring pool of fixed size per effect, births on clocks of drawn race time, directions from a generator seeded per racer: sparks in the shape and colour of the tier of the Powerstep chain, three pips that show the charge, the trail of the strongest running source and the athlete-accent band of an Overdrive), `RacerEffects` (one `MultiMeshInstance3D` per shape, instance counts equal to the caps) and `RacerEffectsConfig` (data `assets/effects/racer_effects.tres`); `tests/racers/test_racer_effects.gd` keeps every effect at or below its cap over a scripted race of 60 s. TEMPORARY shapes: the final effects are Phase 09. Everything of Phase 07 is not implemented |
| Camera | Camera | `scripts/camera`; data in `resources/camera` | 01, 03, 09 | 01: follow camera. 03: curves and branches. 09: flyover and presentation cameras | **built, gate pending** for Phase 01: task `01-follow-camera`, evidence `development/autonomy/evidence/01-follow-camera/` (TD-038; section 4.19): the follow camera of MASTER 6 as the model `FollowCameraModel`, which tests step directly, with its tunables as `FollowCameraConfig` data (7.2 m behind, 4.5 m above, 62 degrees, 15.5 degrees down: inside the starting ranges of MASTER 6); smoothing across and up by exact critically damped springs, so the path does not depend on the frame interval; a cut at a placement (fall, safe placement) and no discontinuity at a minor hit; collision avoidance by one Jolt sphere cast per frame against the colliders of solid scenery (`FollowCameraAvoidance`); the reduced-motion flag; the node `FollowCamera` in the race screen. The stable-view criteria V1 to V7 of `docs/plans/PHASE_01.md` section 4.3 hold in the suites of `tests/camera` at 12 and at 18 m/s with the four frame sequences (`stable_view_report.txt`); the captures at 1920x1080 and 1280x720, two contact sheets and the labelled framing comparison with `17_live_race.png` are recorded in `CAPTURES.md`; the ten rendered finishes of the scripted mode keep their finish tick, fraction and hashes (`rendered_finish_runs.jsonl`, `COMMANDS.md`). The temporary chase camera of task `01-playable-race-loop` is replaced. Limits: KI-047 to KI-052. Task `02-trick-landing` (evidence `development/autonomy/evidence/02-trick-landing/`, `COMMANDS.md` section 7.3; TD-050 item 8) showed V2 at the apex and V3 for the landing of the marked launch at 12 and at 18 m/s with the four frame sequences and the parameters unchanged (`tests/camera/test_launch_view.gd`; KI-067). **Built, gate pending** for the camera feedback of Phase 02: task `02-flow-hud-feedback`, evidence `development/autonomy/evidence/02-flow-hud-feedback/` (TD-052; `COMMANDS.md` sections 4 to 6; `docs/FLOW_SYSTEM.md` section 19.5): the widening of the field of view in a boost (1.5 degrees) and an Overdrive (3.0 degrees) as a third critically damped spring of `FollowCameraModel`, taken between the two drawn states and advanced in the two parts of a frame, and the shake of a confirmed hit as a function of drawn time alone (`note_hit`; 0.06 m over 0.35 s), both bounded by `FollowCameraConfig` data (`resources/camera/follow_camera_config.tres`) and off with the reduced flags; `OffscreenIndicators`, a pure placement of a rival on the edge of the picture that is shown only for a rival outside the view (drawn by the row "Interface"). `tests/camera/test_boost_view.gd` shows V4 for both at 1/60, 1/165 s and the irregular sequence against 1/120 s, and V2, V5 and V7 during boost and Overdrive at 12 and at 18 m/s. **Built, gate pending** for the curves and branches of Phase 03: task `03-route-visuals-camera`, evidence `development/autonomy/evidence/03-route-visuals-camera/` (`COMMANDS.md`, `CAPTURES.md`, `logs/camera_long_session7.txt`; TD-063 items 6 to 8; section 4.31): `FollowCameraModel` follows a route change through a connector without a cut (the trail of crossings; the pair of states through a connector carried into the coordinates of the new route and crossed at its tick boundary in every frame sequence), refers its height to the surface under the racer with the support of what the racer stands on (ramp, rail; the rail before the snap), and on a course with heading knots stands behind the racer along the chord 25 m ahead; a placement still cuts. `tests/camera/test_route_camera.gd` and `tests/camera/test_route_view.gd` show V1 to V7 on the U05 S-curve, the forks, merges, rails, drop and the F01 swing of the Phase 03 course (the hazard part of V7 with frames that have a hazard ahead asserted) at 12 and 18 m/s with the four frame sequences, V2, V5 and V7 during boost and Overdrive, no cut at a route change, one at the placement and V6 with Jolt; KI-067 is resolved. `RaceScreen.marker_place` points the offscreen indicators at rivals on any route and height. Everything of Phase 09 is not implemented |
| Interface | Interface | `scripts/ui`, `scenes/ui`, `resources/ui` | 01, 02, 05, 06, 09, 10 | 01: theme skeleton and HUD shell. 02: FLOW panel. 05: first working menu, lobby and results screens on the skeleton. 06: working draft and standings. 09: the final screens. 10: settings and tutorial prompts | **built, gate pending** for Phase 01: task `01-hud-shell`, evidence `development/autonomy/evidence/01-hud-shell/` (TD-040; `COMMANDS.md`, `CAPTURES.md`, `captures/`, `comparisons/`): the theme `resources/ui/fourward_theme.tres` with the nine palette colours of 08 section 3 by name, the 32 px margin and the 8/16/24 spacing, the type scale on the engine font (KI-008) and slanted panel styles, read through `UiTheme`; texts through translation keys (`UiTextCatalog`, `resources/ui/ui_text_en.tres`, `UiText`, registered at run time); `HudFormat`, `HudViewModel` (state copies and the confirmed `finished` and `race_ended` events) and `FlowViewModel` (no source until Phase 02); the HUD scene `scenes/ui/race_hud.tscn` (`RaceHud`) with the rank panel and its rows (`HudRankPanel`, `HudRankRow`), the race panel with time and progress (`HudRacePanel`, `HudProgressBar`), the empty FLOW panel (`HudFlowPanel`), the speed panel with its hidden module slot (`HudSpeedPanel`), the countdown (`HudCountdown`) and the end panel (`HudEndPanel`); `HudAssignmentLog`, `HudConfig`, `HudRoster` (placeholder athletes). The race screen shows it. **Built, gate pending** for the FLOW panel of Phase 02: task `02-flow-hud-feedback`, evidence `development/autonomy/evidence/02-flow-hud-feedback/` (TD-053, TD-054; `COMMANDS.md`, `CAPTURES.md`, `captures/`, `comparisons/`; `docs/FLOW_SYSTEM.md` section 19): `FlowViewModel` bound to the FLOW of the local racer in the state copies and to its confirmed `flow_granted` events (the empty state before the first grant, the value, ten segments with a marker after the fourth, READY from 40, OVERDRIVE READY from 100, BOOST and OVERDRIVE while one runs, the combo and its tier), which signals a change only when a value changed; `HudFlowPanel`, which assigns a text only then and takes its gold style at a full meter or in an Overdrive; the callouts PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING and GOLD STEP with the FLOW paid (`HudCalloutModel`, `HudCalloutStack`, `HudCalloutRow`), each with its own shape and label, in the reserved region above the FLOW panel and outside the centre corridor; the speed lines and the Overdrive edge flash (`HudBoostOverlay`) and the offscreen indicators of the rivals (`HudOffscreenMarkers`, `HudOffscreenMarker`), each with a fixed cap and off with the reduced flags. Not implemented: the module icon (Phase 06), portraits (Phase 07), menus, results and the final HUD art (Phases 05, 06 and 09), settings and tutorial prompts (Phase 10) |
| Environment | Environment | `scripts/environment`, `scenes/track_segments`, `scenes/maps` | 01, 08 | 01: greybox course and the representative stress corridor with fake skyline and crowd tiers. 08: the kit, the districts, residency | **built, gate pending** for the greybox course and for the prototype kit of the stress corridor: task `01-playable-race-loop`, evidence `development/autonomy/evidence/01-playable-race-loop/`: `CourseVisuals` builds tier A greybox from the `RaceCourse` data (surface with the gap cut out, lane lines, edges, start line, checkpoints, finish gate, one visual with its own shape and colour per kind of hazard, the scheduled blocker moved by race tick); `tests/environment/test_course_visuals.gd` compares the box of every proxy with the bounds of its visual mesh. Since task `01-follow-camera` (evidence `development/autonomy/evidence/01-follow-camera/`; section 4.19) `CourseVisuals` also builds the colliders that the camera avoids: one static body `TierAColliders` on physics layer 2 with a box per gate post and gate beam; hazards have none on purpose (TD-038 item 6), and the same suite checks both facts. Since task `02-trick-landing` (evidence `development/autonomy/evidence/02-trick-landing/`; TD-050 item 8; section 4.25) `CourseVisuals` also draws the ramp of the marked launch as a wedge per lane and its eligible landing surface as a marking per lane from the launch data, without a collider, and the same suite compares both with the data (proxy against mesh). The representative stress corridor with fake skyline and crowd tiers: task `01-stress-corridor`, evidence `development/autonomy/evidence/01-stress-corridor/` (`docs/BENCHMARKING.md` section 16; `CAPTURES.md`): a performance prototype with the techniques of 09, not the art of Phase 08, built for the benchmark harness (row "Benchmark harness"), whose scripts it does not name (R9). `CourseVisuals` builds its static or its moving part alone (`build_static`, `build_moving`); `SceneryKit` (shared unit meshes and materials, `MultiMesh` chunks with visibility ranges, the manifest of counts, chunks and layer hashes, the tier mark `scenery_tier`, seeded streams); `SceneryTextures` (four detail textures generated at build time, no file); `CorridorTrack` (tier A: railings, hazard silhouettes, tokens, the checkpoint and finish gantry `scenes/track_segments/corridor_gantry.tscn` with its camera collider on physics layer 2, the train of the scheduled moving hazard); `CorridorScenery` (tier B: facade shells, overhead structures, banners, trees, stands, the near crowd in one `MultiMesh` chunk per group and segment with the shader `assets/environments/stress_corridor/crowd_figure.gdshader`; tier C far crowd cards); `CorridorSkyline` (tier C: towers in two depth layers, the bounded far plane, sky and fog); `SceneryTiers` (the checker of rule R11 and of the crowd chunks). `tests/environment/test_corridor_tiers.gd` proves that no tier B or C node has a collider, a physics body or a script, that every collider is tier A for the camera alone and that no crowd chunk spans two segments, with the negative fixture `tests/environment/fixtures/tier_violation.tscn`. **Built, gate pending** for the courses with routes of Phase 03: task `03-route-visuals-camera`, evidence `development/autonomy/evidence/03-route-visuals-camera/` (`COMMANDS.md`, `CAPTURES.md`, `captures/`, `comparisons/`; TD-063 items 1 and 2; section 4.31): `RoutePieces` computes the tier A greybox of a course with branches, heading knots, elevation or rails from its data (curved and sloped surfaces without gaps, lane lines, edges and the walls of a narrow branch, supports, the gates of every route, dividers, the lip of a drop, rails with posts, transfer cues, and branch preview arrows that differ by shape), and `CourseVisuals` meshes it with a convex camera collider per solid piece on layer 2; `tests/environment/test_route_visuals.gd` checks every piece, mesh, collider, arrow and proxy mesh against the data and the coincidence of the two sides of every fork, merge and drop within 0.001 m. The greybox course and the stress corridor are drawn as before. `scenes/maps` is not created. Everything of Phase 08 is not implemented |
| Debug tools | Debug tools | `scripts/debug`, `scenes/debug` | 01 onward | Each phase adds the tools of MASTER 15 that belong to its systems | **built, gate pending** for its first tool: task `01-playable-race-loop`, evidence `development/autonomy/evidence/01-playable-race-loop/`: the module `DebugTools` (`scenes/debug/debug_tools.tscn`), loaded by path where `OS.is_debug_build()` is true and nowhere else, with the read-only collision display `CollisionDisplay` drawn from the proxy data (key F3). Its second tool: task `01-input-latency-tick-rate`, evidence `development/autonomy/evidence/01-input-latency-tick-rate/`: the read-only state read-out `StateReadout` (key F4; `scripts/debug/state_readout.gd`): the tick settings of the race, every duration tunable of the movement in seconds as the data holds it and in the effective ticks of the active rate (`MovementParams`) with the time those ticks last, the frame statistics of the last 240 frames and the tick counters of the driver; `tests/debug/test_state_readout.gd` shows the rows at the active rate, that a refresh leaves the state hash unchanged and that a shell without a debug build has no debug module. The latency instrument is **not** a debug tool (row "Benchmark harness"; TD-014). Its third tool: task `02-flow-hud-feedback`, evidence `development/autonomy/evidence/02-flow-hud-feedback/` (`COMMANDS.md` section 5.6; `docs/FLOW_SYSTEM.md` section 19.7): the read-only skill read-out `SkillReadout` (key F5; `scripts/debug/skill_readout.gd`): the FLOW, combo, boost and Overdrive of the racer, the Powerstep chain with its charge, the active speed sources, the approach timing of each skill attempt by opportunity id, and the newest records of the skill log with the outcome and the reason of each grant, refusal and activation; `tests/debug/test_state_readout.gd` shows its lines, a state hash unchanged by a refresh, and that a shell without a debug build has none. A tool that changes a race waits for the request interface of the host (Phase 05). The route display of MASTER 15: task `03-route-visuals-camera`, evidence `development/autonomy/evidence/03-route-visuals-camera/` (TD-063 item 3; section 4.31), **built, gate pending**: `RouteLines` (`scripts/debug/route_lines.gd`) gives the centreline and edges of every route, both sides of every connector, every rail at its profile and the frame of every gate of every route from the data, and `CollisionDisplay` draws them in its node `RouteLines` with the proxy boxes under F3; `tests/debug/test_collision_display.gd` checks them on the Phase 03 course, and the capture p07 shows them |
| Capture fixtures | Capture fixtures | `scripts/capture`, `scenes/capture` | 01 onward | Each phase adds the fixtures of its captures (`docs/VISUAL_REFERENCE_MAP.md` section 3.3) | **built, gate pending** for its first fixture: task `01-playable-race-loop`, evidence `development/autonomy/evidence/01-playable-race-loop/` (`CAPTURES.md`, `captures/`): `scenes/capture/race_capture.tscn` plays one recorded script on the real shell and race screen and saves twelve captures at fixed ticks, each labelled as temporary greybox, at 1920x1080 and at 1280x720. Its second fixture: task `01-follow-camera`, evidence `development/autonomy/evidence/01-follow-camera/` (`CAPTURES.md`, `captures/`, `comparisons/`): `scenes/capture/camera_capture.tscn` plays four recorded scripts on the real shell and race screen and saves ten captures of the follow camera at fixed ticks (running, jump apex, slide, middle of a lane change, each recovery, the jump with reduced motion), two contact sheets (jump, lane change) and one labelled framing comparison with `17_live_race.png`, at 1920x1080 and at 1280x720, each labelled as temporary greybox. Its third fixture: task `01-placeholder-racer-rig`, evidence `development/autonomy/evidence/01-placeholder-racer-rig/` (`CAPTURES.md`, `captures/`): `scenes/capture/racer_capture.tscn` saves 14 captures of the placeholder racer (front, side, rear, one key pose per clip, the four colour variants, the rear view in a real race on the shell and race screen) at 1920x1080 and at 1280x720, each labelled TEMPORARY ASSET; since that task the labels of the two earlier fixtures read "TEMPORARY ASSET: placeholder racer and greybox course blocks". Its fourth fixture: task `01-hud-shell`, evidence `development/autonomy/evidence/01-hud-shell/` (`CAPTURES.md`, `captures/`, `comparisons/`): `scenes/capture/hud_capture.tscn` plays races of one, two and four racers on the real shell and race screen, every racer on a recorded script (`RaceScreen.start_race` with rival scripts), and saves nine HUD captures (countdown 3, GO, one and two racers, four racers before and after a rank swap, a long name, a major recovery, the finish) at 1920x1080, 1280x720 and the ultrawide 2560x1080, and three comparison sheets beside `17_live_race.png` and the live-race pictures of pitch pages 2 and 6, each labelled in-engine with temporary assets. Its fifth fixture: task `01-stress-corridor`, evidence `development/autonomy/evidence/01-stress-corridor/` (`CAPTURES.md`, `captures/`, `comparisons/`): `scenes/capture/stress_corridor_sheet.tscn` (script `scripts/capture/stress_corridor_sheet.gd`) puts captures of the stress corridor, which the benchmark scene takes with `--capture` (all layers, the scenery-only layers and each layer alone, labelled PROTOTYPE with temporary assets, at 1920x1080 and 1280x720), beside `17_live_race.png` in one composition sheet per size, for the separation of near, middle and far scenery only. Its sixth fixture: task `02-flow-hud-feedback`, evidence `development/autonomy/evidence/02-flow-hud-feedback/` (`CAPTURES.md`, `captures/`, `comparisons/`): `scenes/capture/flow_capture.tscn` (script `scripts/capture/flow_capture.gd`, which extends the HUD fixture) plays five races on the real shell and race screen, every racer on a recorded script: the skilled script against three clean scripts on the greybox course (once as it is, twice with 3 x 40 FLOW handed to the economy through `RaceSimulation.submit_skill_event` at race second 30, with reduced effects off and on) and the chain course of the Powerstep tests through the seam `GameManager.course_override` (`scenes/capture/flow_capture_chain_course.tres` and `flow_capture_chain_script.tres`, with reduced effects off and on); it saves 15 captures of C05, C06 and C07 (the FLOW panel empty, below 40, READY, a running boost, each callout, the Powerstep tiers 1 and 2, the Gold Step, OVERDRIVE READY, a running Overdrive, reduced effects on and off) at 1920x1080 and at 1280x720, and six comparison sheets beside `17_live_race.png` and pitch pages 2, 6 and 7, each labelled in-engine with temporary assets; `tests/capture/test_flow_capture.gd` checks its shots and arguments, and its whole headless run in the long run. Its seventh fixture: task `03-route-visuals-camera`, evidence `development/autonomy/evidence/03-route-visuals-camera/` (`CAPTURES.md`, `captures/`, `comparisons/`, `contact/`; TD-063 item 10): `scenes/capture/route_capture.tscn` (script `scripts/capture/route_capture.gd`) builds the shell with `--course=phase03` and plays the committed scripts `route_technical` and `route_safe` and a placement race before the standing major blocker of R04 on the real screen, and saves twelve shots (the route split, the elevated branch, a rail grind, the transfer, the drop, the risky shortcut, the route display of F3, the F01 swing, the major hit, the safe placement, the U05 S-curve and the first branch preview), each at the first tick of its rule with a clear line of sight to the racer, at 1920x1080, 1280x720 and 2560x1080 (files `uw_...`), and two comparison sheets beside pitch page 8 and `01_player_perspective.png`, each labelled in-engine as temporary greybox; `tests/capture/test_route_capture.gd` checks its arguments, and its whole headless run in the long run. Later tasks add the fixtures of their captures |
| FLOW and skills | FlowComponent, SkillActionValidator | `scripts/flow`; data in `resources/flow` | 02, 03 (FlowComponent: 02; SkillActionValidator: 02, 03) | 02: FlowComponent: FLOW, combo, boost, Overdrive; SkillActionValidator: Powerstep, perfect dodge and slide, one trick and landing. 03: SkillActionValidator: grind, transfers, slipstream, route transitions | **built, gate pending** for the FLOW economy of FlowComponent: task `02-flow-meter-boost`, evidence `development/autonomy/evidence/02-flow-meter-boost/` (`COMMANDS.md`; TD-044 to TD-047; section 4.22; `docs/FLOW_SYSTEM.md`): `FlowConfig` with its data file, `FlowComponent` in `RacerState` and in the canonical bytes (snapshot version 2), the meter, the combo with its tiers, cap and grace, reward groups with their caps, the ledger of paid keys, boost and Overdrive through the BOOST bit with the strongest-multiplier speed rule under the cap, the crash and finish rules, eight FLOW events and the bounded skill log, all proven by grants fed through `RaceSimulation.submit_skill_event` in `tests/flow`. **Built, gate pending** for the perfect dodge and perfect slide of SkillActionValidator: task `02-perfect-dodge-slide`, evidence `development/autonomy/evidence/02-perfect-dodge-slide/` (`COMMANDS.md`, `WINDOWS.md`, `script_flow.log`; TD-048; section 4.23; `docs/FLOW_SYSTEM.md` section 14): `SkillOpportunity` and `SkillOpportunitySet` as course data (`resources/maps/greybox_opportunities.tres`, 41 opportunities: 22 overhead signs to slide under, 19 blockers to dodge, the scheduled blocker included; every other hazard listed with its reason), the last safe initiation by a swept formula at the racer's actual speed and the perfect window of `seconds_to_ticks(0.20)` ticks up to it, `SkillActionValidator` inside `RaceSimulation.step` (matching, one verdict per attempt, payment of 15 base FLOW through `FlowEconomy.grant` on the clearance tick, a reason for every outcome in the skill log, one `perfect_action` event per grant), `SkillState` in `RacerState` and in the canonical bytes (snapshot version 3). **Built, gate pending** for the Powerstep of FlowComponent and SkillActionValidator: task `02-powerstep-chain`, evidence `development/autonomy/evidence/02-powerstep-chain/` (`COMMANDS.md`; TD-049; section 4.24; `docs/FLOW_SYSTEM.md` section 15): `PowerstepState` in `FlowComponent` and in the canonical bytes (snapshot version 4), the skid of a lane change with E held and its speed commitment, the qualified transition on a dodge opportunity inside the challenge window after a full clearance with E held from the lane change up to the qualification (repaired by task `02-powerstep-chain-fix1-1`, evidence `development/autonomy/evidence/02-powerstep-chain-fix1-1/`), one per opportunity, sharing the reward group of the perfect dodge, the chain with its 1.8 s gap and its tiers (Powerstep, Hyperstep, Gold Step), the release of E with its cashout and its lockout, the mini-turbo as a source of the strongest-multiplier rule, both cashout variants as data (`mini_turbo_and_flow` the provisional default until task `02-skilled-vs-safe`), five Powerstep events and a reason for every outcome in the skill log. **Built, gate pending** for the trick and the perfect landing of SkillActionValidator: task `02-trick-landing`, evidence `development/autonomy/evidence/02-trick-landing/` (`COMMANDS.md`, `repin_first_run.txt`; TD-050; section 4.25; `docs/FLOW_SYSTEM.md` section 16): one marked launch on the greybox course as data (`LaunchOpportunity` in `SkillOpportunitySet.launches`: ramp 1001 in lane 0 with its lip at 648 m, eligible landing surface 1002, trick offset, launch/landing reward group), placed where none of the 14 recorded scripts passes; the trick window of `seconds_to_ticks(0.30)` ticks after the take-off and the landing window of the last `seconds_to_ticks(0.15)` ticks before the contact predicted at the take-off; `LaunchJudge`, owned by the validator, with the airborne priority of JUMP_CONTEXT (landing window, then trick window, one action per press; section 4.10); the trick (10 base) paid after a controlled landing and the perfect landing (15 base) on the eligible surface, one each per launch, in one `LAUNCH` group (base cap 25, 40 after the multiplier); the landing penalty of a marked drop (`landing_penalty_speed_factor` 0.85, plan value of TD-050); the events `skill_missed` and `landing_penalty`; a reason for every outcome in the skill log; `LaunchState` in `RacerState` and in the canonical bytes (snapshot version 5; the race pins re-pinned by `docs/TESTING_GUIDE.md` section 9.3, the finish ticks and fractions of the 14 scripts and the pins of `MotionState` unchanged). The FLOW panel, the callouts and the effects are presentation of task `02-flow-hud-feedback` (rows "Interface", "Racer visual" and "Camera"); the feedback cues are task `02-flow-audio-cues` (row "Audio"). **Built, gate pending** for the rail grind and the perfect route transition of SkillActionValidator: task `03-rail-grinding`, evidence `development/autonomy/evidence/03-rail-grinding/` (`COMMANDS.md`, `RAIL_WINDOWS.md`; TD-058; section 4.27; `docs/FLOW_SYSTEM.md` section 20): `GrindJudge`, owned by the validator, pays the rail grind (10 base, `FlowConfig.rail_grind_flow`) once per rail id when the racer is safe after leaving the rail (the designated end on to the ground and a completed transfer at once; an end above the surface and a hop at the unharmed landing or the next snap: a clean exit) and nothing after a hit or a fall, and the perfect route transition (20 base, `route_transition_flow`) once per id for a rail transfer that completed inside its window and for a technical connector (`RouteConnector.technical`) crossed in the air from a take-off inside its window of `seconds_to_ticks(0.3)` ticks and landed unharmed, and nothing outside that condition; both through `FlowEconomy.grant` with stable ids, the ledger, reward groups and the group cap of 40; the undecided exit and the open transition are part of `GrindState` in the canonical bytes, so no id is paid twice after a respawn, a restore or a replay; a reason for every grant and refusal in the skill log (`granted`, `meter_full_combo_only`, `duplicate`, `hit`, `fell`, `finished`, `outside_window`, `not_airborne`, `not_cleared`); the entry tolerances, the entry speed, the rail cap, the clearance and the two windows are plan values of TD-058, checked by `tests/data/test_rail_defaults.gd`. Rails and technical connectors have no presentation yet (KI-075). **Built, gate pending** for the slipstream: task `03-slipstream`, evidence `development/autonomy/evidence/03-slipstream/` (`COMMANDS.md`; TD-059; section 4.28; `docs/FLOW_SYSTEM.md` section 21): `SlipstreamJudge`, owned by `RaceSimulation` and asked after the loop of the racers, so that the order of the slots changes nothing, decides for every racer that still races whether a rival that still races is ahead of it on the same route by a forward gap of 2 to 8 m with a lateral offset of at most 0.8 m (every bound included), on the same level (heights within `draft_level_tolerance_m` 1.8, plan value of TD-059) and with no solid proxy between the two in plan view; a draft that has lasted 0.5 s earns 3 FLOW per second, one point at a time through the passive path of `FlowEconomy.grant` with stable ids and the ledger (no combo step, no refresh of the grace, nothing at a full meter), at most 12 per encounter, and a new encounter needs 2 s outside the range; no speed changes; `DraftState` in `RacerState`, written by `RaceState` into the canonical bytes of a race with more than one racer, so no point is paid twice after a restore or a replay; the events `draft_started` and `draft_ended` and a reason for every start, end and unpaid rival in the skill log (`started`, `capped`, `out_of_range`, `other_route`, `other_level`, `wall`, `finished`); the eight tunables are `FlowConfig` data, checked by `tests/data/test_flow_defaults.gd`. Guards D1 to D6 of `docs/plans/PHASE_03.md` section 4.4 hold in scripted races of rivals at 60 and 120 ticks per second (`tests/flow/test_slipstream_rules.gd`, `test_slipstream_guards.gd`, `test_slipstream_snapshots.gd`). A draft has no indicator and no cue yet, and its feel is not verified (KI-076). Not implemented: tokens |
| Audio | AudioManager | `scripts/audio`; data in `resources/audio` | 02, 09, 10 | 02: first feedback cues. 09: buses and commentary playback. 10: final audio and music | **built, gate pending** for the first feedback cues of Phase 02: task `02-flow-audio-cues`, evidence `development/autonomy/evidence/02-flow-audio-cues/` (`COMMANDS.md`, `CUES.md`, `rendered_finish_runs.jsonl`; TD-056): `AudioCue` and `AudioCueSet` (data `resources/audio/feedback_cues.tres`: 14 cues, sample rate 44 100 Hz, `voice_cap` 8, bus `Master`, five combo-tier pitch ratios rising strictly), `AudioCueSynth` (original additive synthesis with seeded noise into 16-bit mono `AudioStreamWAV` data at run time, no file, peaks below full scale, the same bytes from every generation), `AudioCueBank` (the 18 streams, made once per process), `AudioCueRouter` (the cue of each confirmed event of the local racer: perfect dodge, perfect slide, trick, clean landing, Powerstep, Hyperstep, Gold Step, cashout, a combo tier that rises, boost, Overdrive, hit; READY and OVERDRIVE READY from the state copies; nothing for a refused grant or a repeated id), `AudioVoicePool` (the cap of voices; a cue never takes the voice of a higher priority, so a hit is never dropped for a skill cue; nothing is ducked) and `AudioManager` (one player per voice), which the race screen creates and feeds like the HUD. `tests/audio/test_audio_cues.gd` proves the binding, the pool and that a skilled race with audio gives the pinned hashes; `tests/architecture` scans `scripts/audio` for writes of simulation state (R6). **Built, gate pending** for the traversal cues of Phase 03: task `03-traversal-audio-cues`, evidence `development/autonomy/evidence/03-traversal-audio-cues/` (`COMMANDS.md`, `CUES.md`; TD-065; `docs/FLOW_SYSTEM.md` section 23): five more cues in the same data file (`grind_start`, `grind_loop`, `rail_transfer`, `route_transition`, `draft_start`; 23 streams, the 18 of Phase 02 unchanged to the byte), the loop fields of `AudioCue` and the seamless loop of `AudioCueSynth`, the routing of `grind_started`, `grind_ended`, `transfer_started`, the `route_transition` grant and `draft_started` of the local racer in `AudioCueRouter`, and one loop voice in `AudioManager` with a hold that each state copy on the rail renews (`AudioVoicePool.renew`, `release`, `serial_of`; signal `cue_stopped`), stopped at every end of a grind. `tests/audio/test_traversal_cues.gd` proves the event fixtures, the stops of the loop, the cap with the priority of a hit, refused and duplicate transfer grants, and a scripted race of two racers whose hashes with audio equal those without; `tests/data/test_traversal_cue_defaults.gd` the plan values. Not implemented: the buses of MASTER 14, ducking, music and commentary (Phases 09 and 10); audio settings (Phase 10). What a person hears is not verified (KI-007) |
| Track generation | TrackGenerator / Registry | `scripts/track_generation`, `resources/maps` | 03, 04 | 03: segment definitions, registry, 5 to 8 authored segments, first reachability checker. 04: generator, manifest, validation, fallback, seed sweep | 03, the definitions, the registry, the assembler, the eight authored templates and the fixed Phase 03 course: **built, gate pending**: task `03-segment-templates`, evidence `development/autonomy/evidence/03-segment-templates/` (section 4.29; TD-060; `docs/TRACK_SEGMENT_GUIDE.md`). The first reachability checker of 03 is task `03-traversal-validation`, and everything of 04 is **not implemented** |
| AI | AIController | `scripts/ai` | 04, 07 | 04: baseline bot for course validation. 07: difficulties, draft evaluation, takeover | not implemented |
| Networking and session | SessionManager, NetworkManager, SteamService, LobbyManager | `scripts/networking` | 05, 07, 09 (SessionManager: 05; NetworkManager: 05; SteamService: 05, boundary only; LobbyManager: 05, 07, 09) | 05: transports (loopback, ENet), messages, host and client sessions, prediction and replay, lobby roster, the SteamService boundary. 07: LobbyManager: AI fill and AI difficulty. 09: LobbyManager: the host settings of the lobby screen | not implemented |
| Match | MatchManager | `scripts/race` (MatchManager) | 05, 06 | 05: the phases of one networked race. 06: championship, draft sequencing, podium, rematch | not implemented |
| Upgrades | AbilityController, UpgradeManager / ModifierSystem / OfferGenerator | `scripts/upgrades`, `resources/upgrades` | 06 | Offers, cards and effects (12 to 15, then 25 or more), the active slot | not implemented |
| Broadcast and commentary | BroadcastDirector, CommentaryScheduler | `scripts/broadcast`, `scenes/broadcast`, `resources/broadcast` | 09 | Director, scheduler, rules, captions. The events they consume exist from Phase 01 | not implemented |
| Steam adapter | – | `scripts/networking` | blocked | Only if the owner supplies a binding that matches the pinned engine (KI-005) | blocked |

## 6. Change control

- This document is updated by the task that builds or changes a module, in the same commit as the code.
- The state column of section 5 changes only with evidence: the task id and its evidence path.
- A layer rule of section 3 changes only through a `TD` entry that supersedes TD-001, TD-004, TD-006 or TD-008.
- Nothing from `10_FUTURE_BACKLOG.md` is designed here. Its items are deferred and need separate owner
  authorisation.
