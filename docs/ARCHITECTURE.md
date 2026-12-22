# Architecture

_Written by task `00-technical-plan` on 2026-12-22 at repository HEAD `f5c0906` (`dev/fourward-autonomy`).
**Status: design only.** On that date the repository holds no game code: the folders `scripts/`, `scenes/`,
`resources/`, `assets/`, `tests/` and `addons/` do not exist (`docs/REPOSITORY_AUDIT.md` section 4; `ls -a` in
`development/autonomy/evidence/00-technical-plan/COMMANDS.md`). Every module below is planned. Nothing in this
document is implemented until the phase named for it has built it and has changed its state in section 5._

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
- The words used for the state of a module are: **not implemented** (no code exists), **partly implemented**
  (some of its phases have passed their gate) and **implemented** (all of its phases have passed, with the
  evidence path). Only the task that builds a module changes its state, in section 5.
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

| Path | Source | Content | State on 2026-12-22 |
|---|---|---|---|
| `project.godot`, `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid`, `.editorconfig` | Original project, commit `d8ccdcf` | Preserved by plan section 7.2: five files stay byte-identical; `project.godot` only gains lines | Exist, unchanged |
| `scripts/` | MASTER 15 | All GDScript of the game, one folder per module (section 1.2) | Does not exist |
| `scenes/` | MASTER 15 | Scene files (section 1.3) | Does not exist |
| `resources/` | MASTER 15 | Typed data as text resources (section 1.3) | Does not exist |
| `assets/` | MASTER 15 | Authored files that the game loads: models, textures, audio (section 1.3) | Does not exist |
| `asset_sources/` | Proposed (TD-019) | Generator scripts and other sources of authored assets, `asset_sources/<category>/<asset>/`. An empty `.gdignore` keeps the engine from importing the folder | Does not exist |
| `addons/` | MASTER 15 | Third-party add-ons. None is installed and none is planned. A Steam binding supplied by the owner would be placed here (KI-005) | Does not exist |
| `tests/` | MASTER 15; plan 7.1 | `tests/run_all.gd`, `tests/harness/`, suites `tests/<area>/test_*.gd` | Does not exist |
| `docs/` | MASTER 15 | The living documents (`docs/DEVELOPMENT_ROADMAP.md` section 3). It has a `.gdignore`: nothing in it can be a game resource | Exists |
| `development/` | 11 section D | Task ledger, decisions, handovers and evidence. It has a `.gdignore` | Exists |
| `tools/` | Phase 00-A | The command wrappers and the supervisor. Protected | Exists |
| `builds/` | Plan 7.1; D-022 | Output of `tools/dev/export`; git-ignored | Not in the working tree |
| `export_presets.cfg` | Plan 7.1 | Export preset, created by task `00-performance-baseline` | Does not exist |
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
| `scripts/track_generation` | MASTER 15 | S | `TrackSegmentDefinition`, the segment registry, the manifest, the generator, the validator, the seed-sweep tool | 03 |
| `scripts/ai` | MASTER 15 | S | AIController, planning, difficulty data, draft evaluation | 04 |
| `scripts/networking` | MASTER 15 | N | `NetTransport` and its implementations, message encoding, host session, client session (prediction, replay, interpolation buffers), SessionManager, LobbyManager, the SteamService boundary | 05 |
| `scripts/ui` | MASTER 15 | P | Theme code, custom `Control` components, view models, the HUD, the screens of 08 section 4 | 01 |
| `scripts/audio` | MASTER 15 | P | AudioManager, buses, pooled sound playback, music cues | 02 |
| `scripts/app` | Proposed | P | The application shell: GameManager, SceneTransitionManager, SettingsManager, the typed context, the simulation driver | 01 |
| `scripts/input` | Proposed | P | Device input to `InputFrame`; input contexts (race, menu); rebinding | 01 |
| `scripts/racers` | Proposed | P | The visual racer: world transform from track-local state, animation selection, trails | 01 |
| `scripts/camera` | Proposed | P | Follow camera of MASTER 6, boost field of view, collision avoidance, reduced motion, presentation cameras | 01 |
| `scripts/environment` | Proposed | P | Segment visuals built from the course, scenery tiers, instancing, visibility ranges, residency window and warm-up, quality profiles (TD-011) | 01 |
| `scripts/broadcast` | Proposed | P | BroadcastDirector, CommentaryScheduler, `CommentaryRule` data classes, captions | 09 |
| `scripts/boot` | Plan 7.1 | T | `boot.gd`, the script of the boot scene | 00 |
| `scripts/benchmark` | Plan 7.1 | T | Benchmark corridor, metrics recorder, runner, comparison and index tools | 00 |
| `scripts/debug` | Proposed (TD-014) | T | Developer-only tools | 01 |
| `scripts/capture` | Proposed (TD-014) | T | Capture fixtures | 01 |

### 1.3 `scenes/`, `resources/`, `assets/` and `tests/`

| Folder | Source | Holds | First phase |
|---|---|---|---|
| `scenes/boot` | Plan 7.1 | `boot.tscn`: the main scene of Phase 00, an engineering placeholder | 00 |
| `scenes/benchmark` | Plan 7.1 | `benchmark.tscn`: the benchmark entry scene | 00 |
| `scenes/app` | Proposed | The application shell scene | 01 |
| `scenes/race` | MASTER 15 | The race scene: racers, camera, HUD attachment | 01 |
| `scenes/characters` | MASTER 15 | Racer visuals: the placeholder, later the four athletes | 01 |
| `scenes/track_segments` | MASTER 15 | One scene per segment template, built from tier A, B and C parts | 01 |
| `scenes/obstacles` | MASTER 15 | Visuals of hazards. Their collision proxies are data (TD-004) | 01 |
| `scenes/pickups` | MASTER 15 | Visuals of pickups. The pickup rules are part of the simulation (section 5, Race) | 04 |
| `scenes/maps` | MASTER 15 | Shared sets of Metro Madness: sky, skyline layers, lighting, presentation sets | 01 |
| `scenes/menus`, `scenes/lobby`, `scenes/results` | MASTER 15 | The screens of 08 section 4 | 05 |
| `scenes/ui` | Proposed | Shared interface components and the HUD | 01 |
| `scenes/broadcast` | Proposed | Captions, commentator identities, broadcast graphics | 09 |
| `scenes/debug`, `scenes/capture` | Proposed (TD-014) | Developer tools; capture scenes | 01 |
| `resources/movement` | MASTER 15 | The tunables of 01: `SimulationConfig`, `MovementConfig`, `FlowConfig` data | 01 |
| `resources/match_settings` | MASTER 15 | Championship and match tunables: points, targets, timers, offer weights, network rates | 05 |
| `resources/characters` | MASTER 15 | Athlete definitions: name, colour, emblem, visual. No gameplay value: all baselines are identical | 07 |
| `resources/upgrades` | MASTER 15 | Card and effect resources (02 "Card data contract") | 06 |
| `resources/obstacles` | MASTER 15 | Hazard definitions: proxy boxes, tags, motion schedules | 01 |
| `resources/maps` | MASTER 15 | `TrackSegmentDefinition` data, the fallback course, district data | 03 |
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

Every row is **not implemented**. "Phase" repeats section 5, which decides the phases: it lists the phases in
which the system is built or grows. A row that names two systems with different phases gives each its own list.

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
| TrackGenerator / Registry | S, `scripts/track_generation`; data in `resources/maps` | The registry of `TrackSegmentDefinition` data; the seeded generator that emits a versioned, hashed manifest; validation by simulation at base speed and at the speed cap; rejection sampling with bounded retries; the known safe fallback course | Instantiate a segment scene: a definition names its scene by path, and only the presentation loads it | 03, 04 |
| PlayerController / MovementComponent | Controller: P, `scripts/input`. Movement: S, `scripts/movement` | Controller: turns device input into one `InputFrame` per tick (dead zone, repeat, input context). Movement: the kinematic integrator and the swept collision of TD-004, with `MovementConfig` | Controller: move anything. Movement: read a device, an animation or a Jolt query | PlayerController: 01, 10; MovementComponent: 01, 03 |
| Momentum / FlowComponent | S, `scripts/movement` (speed) and `scripts/flow` (FLOW) | Momentum: eased acceleration, speed sources, the strongest-multiplier rule and the speed cap of 01. FLOW: the single meter from 0 to 100, combo tiers, reward groups and caps, boost and Overdrive | Multiply speed bonuses without bound; keep a second boost currency (01) | Momentum: 01; FlowComponent: 02 |
| SkillActionValidator | S, `scripts/flow` | The outcome of every `SkillOpportunity`, from ticks and swept geometry: last safe initiation, payment only after clearance or landing, one reward per stable id, a logged reason for each grant and each rejection | Trust a client that reports a perfect action (01) | 02, 03 |
| AbilityController | S, `scripts/upgrades` | The single manual slot: activation request, cooldown, duration, charges; host-validated outcomes of attacks and traps | Let a client create a hazard (02) | 06 |
| UpgradeManager / ModifierSystem / OfferGenerator | S, `scripts/upgrades`; data in `resources/upgrades` | The cards each racer owns; derived stats recomputed from the baseline plus the validated card set; composable effect resources with priority and caps; seeded offers with rarity weights and re-normalisation; validated, idempotent draft confirmation | Change stats by repeated mutation; branch on card names; remove a safeguard of 01 | 06 |
| AIController | S, `scripts/ai` | The `InputFrame` of an AI racer for each tick, planned on the simulation and the route graph with a reaction delay; difficulty changes decision quality and reaction delay only; evaluation of draft offers; takeover of a disconnected racer | Teleport, exceed the speed cap or be invulnerable (MASTER 12; 04) | 04, 07 |
| RaceEventBus | S, `scripts/race` | Hands each confirmed `RaceEvent` to its subscribers exactly once and in id order; drops a repeated id | Carry a predicted or unconfirmed fact to the commentary | 01, 05 |
| BroadcastDirector | P, `scripts/broadcast` | Consumes confirmed events locally and chooses the presentation reaction: callouts, broadcast graphics, intro and result sequences; offers candidates to the scheduler | Change gameplay; announce from a predicted rank (07) | 09 |
| CommentaryScheduler | P, `scripts/broadcast` | `CommentaryRule` data (conditions, priority, speaker, variants, caption key, maximum age, cooldown); one line at a time; a bounded priority queue; expiry of stale events; captions first, with the missing-audio fallback; reset at phase changes | Let voice availability or selection change gameplay (07) | 09 |
| AudioManager | P, `scripts/audio` | The audio buses of MASTER 14; pooled, capped playback of event-driven sounds; music cues; ducking that never suppresses hazard sounds | Set the timing of any gameplay input (MASTER 13) | 02, 09, 10 |

### 2.3 Modules that the decisions of the technical plan add

Every row is **not implemented**. "Phase" repeats section 5, as in section 2.2.

| Module | Layer and folder | Purpose | Decision | Phase |
|---|---|---|---|---|
| Core types | S, `scripts/core` | Ticks, identifiers, `InputFrame`, `RaceEvent`, `SimulationConfig`, random streams, hash | TD-002, TD-003 | 01 |
| Simulation driver | P, `scripts/app` | Owns the accumulator, converts frame time into whole ticks, calls the step, keeps the states of the last two ticks, gives the interpolation fraction | TD-002 | 01 |
| Racer visual | P, `scripts/racers` | Draws a racer at the interpolated position; animation follows simulation state, never the reverse (01) | TD-001 | 01, 07 |
| Camera | P, `scripts/camera` | The follow camera of MASTER 6; collision avoidance through Jolt queries | TD-004 | 01, 03, 09 |
| Environment | P, `scripts/environment` | Scenery tiers, instancing, visibility ranges, residency window, warm-up, quality profiles | TD-011 | 01, 08 |
| Interface | P, `scripts/ui` | One `Theme`, custom `Control` components, view models bound to confirmed state | TD-009, TD-010 | 01, 02, 05, 06, 09, 10 |
| Debug tools | T, `scripts/debug` | The developer-only tools listed in MASTER 15; loaded only in debug builds | TD-014 | 01 onward |
| Capture fixtures | T, `scripts/capture` | Named, seeded states of real scenes for labelled captures | TD-014 | 01 onward |
| Benchmark harness | T, `scripts/benchmark` | The instrument of plan section 7.4 | TD-011, TD-020 | 00, then every phase |
| Boot | T, `scripts/boot` | The main scene of Phase 00 (plan section 7.1). How the application shell is started once it exists (the boot scene hands over to it, or `application/run/main_scene` is pointed at it by a new `TD` entry) is decided by the Phase 01 plan | TD-008 | 00 |
| Test harness | T, `tests/harness` | Suite discovery, timeouts, a non-zero exit on failure | TD-013 | 00 |

### 2.4 How one tick and one frame pass through the modules (planned)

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
- **R12. Inside S** the intended direction is `core`, then `movement`, then `flow`, then `race`: a folder
  refers only to folders before it. The data types of `upgrades` and `track_generation` sit below `race`; `ai`
  and the course validator sit above it. Phase plans may refine this order. R1 to R11 are binding.

### 3.2 Allowed references at a glance

| From, to | S | N | P | T |
|---|---|---|---|---|
| **S** | yes (R12) | no | no | no |
| **N** | yes | yes | no | no |
| **P** | reads state and events; sends inputs and requests (R6) | yes, through the session | yes | no (debug by path in debug builds, R9) |
| **T** | yes | yes | yes | yes |

### 3.3 How the rules are checked

No check exists yet. Planned, with the test strategy of the technical plan (section 4):

- **Architecture suite, from Phase 01** (the first phase with simulation code): a text scan of the S folders for
  the identifiers of R2; a scan of the S and N folders for the names of classes declared in P and T folders (R1,
  R5); a scan of N for scripts that extend `Node` (R5); from the first segment scenes, the tier check of R11.
- **Determinism suite, from Phase 01:** the same set-up and inputs give the same state hash (R3, R4). The
  simulation tests run without any presentation, which shows R7 by construction.
- **Independent review:** R6, R8 and R9 are read from the diff of each task.

## 4. Proposed typed interfaces

**Everything in this section is proposed, implemented from Phase 01.** None of these classes exists. Phase 01
implements the input, state and event interfaces together with the first movement code (05: "Define tick-based
interfaces"; MASTER 16). It may refine names and fields; a change that touches a decision is a new `TD` entry,
any other change is made in this section by the task that makes it. `NetTransport` (section 4.9) is proposed
here and implemented in Phase 05 (TD-006).

The blocks are GDScript as it would be written under TD-012. Each block is one script file. A function is shown
by its signature only, without a body. `NetTransport` is the only class designed as abstract.

**Syntax check, and its limit.** The twelve blocks were compiled once on the pinned engine by the evidence script
`development/autonomy/evidence/00-technical-plan/interface_probe.gd`. It reads this document, turns every block
into an inner class of one generated script (`interface_probe_generated.txt` in the same folder) and marks each
function that has no body with `@abstract`. The generated script compiled at the project's warning levels and
with `debug/gdscript/warnings/untyped_declaration` at level 2; the control with one untyped member did not
(output in `COMMANDS.md` of that folder, section 8). This shows that the signatures are valid typed GDScript and
that their types resolve. It shows nothing about behaviour: no class of this section is implemented.

### 4.1 Ticks and identifiers

| Name | Type | Meaning | Source |
|---|---|---|---|
| `tick` | `int` | Number of the simulation tick inside one race, counted from 0 (TD-002) | 01 "stable simulation ticks"; 04 |
| `racer_slot` | `int`, 0 to 3 | A racer of the match; stable from lobby to podium | 04 "stable entity IDs" |
| `match_id`, `race_id`, `phase_epoch` | `int` | Identity of the match, of the race inside it and of the current phase. The host rejects a request whose three values are not the current ones | 04 "State machine" |
| `request_id` | `int` | Chosen by the sender of a request. The host answers a repeated id once | 04 "idempotent requests" |
| `opportunity_id`, `action` | `int` | With race and racer, the stable identity of one skill reward | 01 "FLOW economy" |
| `event_id` | `int` | Assigned by the host to each confirmed event; unique and increasing inside a match | 07 "unique ID"; 04 |

Which moment of the start sequence is tick 0 (the start of the countdown or GO) is fixed by Phase 01 together
with the start sequence. Deadlines of phases outside a race (results, draft, loading) are counted in whole ticks
on a clock of the host; that clock is a proposal for Phase 05.

### 4.2 Tick settings

```gdscript
class_name SimulationConfig
extends Resource
## Proposed, implemented from Phase 01. Tick settings that host and clients share (TD-002).

## Proposed rate. Phase 01 confirms it by measurement.
@export var ticks_per_second: int = 60
## Proposed cap of the ticks that the driver runs in one frame.
@export var max_ticks_per_frame: int = 4
## Proposed bound of the replay window of a client (TD-006).
@export var max_replay_ticks: int = 30


## Durations stay in seconds in the data; a race converts them once: nearest tick, at least one.
func seconds_to_ticks(seconds: float) -> int:
	return maxi(1, roundi(seconds * float(ticks_per_second)))
```

### 4.3 Input

```gdscript
class_name InputFrame
extends RefCounted
## Proposed, implemented from Phase 01. The input of one racer for one tick.
## Human racers, AI racers, tests and client replay all drive the simulation with this type only.

const LANE_LEFT: int = 1 << 0
const LANE_RIGHT: int = 1 << 1
## Normal jump (01 "Inputs": W or up).
const JUMP: int = 1 << 2
## Space or controller A: jump, or the contextual action chosen by the priority list of 01.
const JUMP_CONTEXT: int = 1 << 3
const SLIDE: int = 1 << 4
## Powerstep modifier; it matters in `held`.
const POWERSTEP: int = 1 << 5
## FLOW boost, or Overdrive at a full meter.
const BOOST: int = 1 << 6
const ACTIVE_CARD: int = 1 << 7

## Tick that this input belongs to.
var tick: int = 0
## Actions pressed since the previous tick (edges). A press shorter than one tick is not lost.
var pressed: int = 0
## Actions that are down when the tick is sampled.
var held: int = 0
```

The standings key and the options key of 01 are interface inputs. They are not part of `InputFrame` and never
reach the simulation. Analogue lane input becomes `LANE_LEFT` or `LANE_RIGHT` presses in the input module (dead
zone and repeat are its settings, 01).

### 4.4 State

```gdscript
class_name RacerState
extends RefCounted
## Proposed, implemented from Phase 01. Authoritative state of one racer after one tick.
## Presentation reads a copy and never writes.

enum Motion { GROUNDED, AIRBORNE, SLIDING, GRINDING, RECOVERING, FINISHED }

## 0 to 3, stable for the match.
var slot: int = 0
## Track-local position (TD-005): route, metres along its centreline, metres from it, metres above its surface.
var route_id: int = 0
var s: float = 0.0
var lateral: float = 0.0
var height: float = 0.0
## Metres per second along the route, and vertically.
var forward_speed: float = 0.0
var vertical_speed: float = 0.0
var motion: Motion = Motion.GROUNDED
## A lane change has start, target and progress (01). `lane_to` equals `lane_from` when none is running.
var lane_from: int = 0
var lane_to: int = 0
var lane_change_ticks_done: int = 0
## Progress along race stages (TD-005).
var stage_index: int = 0
var stage_progress: float = 0.0
var checkpoints_passed: int = 0
var finished: bool = false
var finish_tick: int = -1
## Where inside the finish tick the gate was crossed, 0.0 to 1.0.
var finish_fraction: float = 0.0
```

Phase 02 adds the FLOW fields, Phase 03 the rail fields and Phase 06 the module fields, in this class or in a
component object that it owns.

```gdscript
class_name RaceState
extends RefCounted
## Proposed, implemented from Phase 01. What the presentation may read about a race after one tick.

var match_id: int = 0
var race_id: int = 0
var tick: int = 0
var racers: Array[RacerState] = []
## Racer slots in live rank order. An estimate until the finish; the finish order is authoritative (03).
var ranking: PackedInt32Array = PackedInt32Array()
```

### 4.5 Events

```gdscript
class_name RaceEvent
extends RefCounted
## Proposed, implemented from Phase 01. One fact about the race, published by the gameplay authority.

enum Validity { CONFIRMED, PREDICTED }
enum Visibility { ALL, ACTOR_ONLY, LOG_ONLY }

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
or change this reading.

### 4.6 The simulation

```gdscript
class_name RaceSetup
extends RefCounted
## Proposed, implemented from Phase 01. Everything a race needs before its first tick.
## Equal set-ups and equal inputs give equal races (TD-004).

var match_id: int = 0
var race_id: int = 0
## Source of every random stream of the race (TD-003).
var race_seed: int = 0
var config: SimulationConfig = null
var racer_slots: PackedInt32Array = PackedInt32Array()
```

Phase 01 adds the typed tunables (`MovementConfig`) and the hand-authored course to `RaceSetup`; Phase 04
replaces the course by the manifest; Phase 06 adds the validated card set of each racer.

```gdscript
class_name RaceSimulation
extends RefCounted
## Proposed, implemented from Phase 01. The authoritative race: no node, no clock, no global random source.
## The host steps it once per tick. A client steps its own copy to predict and to replay after a correction.

func setup(race_setup: RaceSetup) -> Error

func get_tick() -> int

## Advances exactly one tick. `inputs[slot]` is the input of that racer for the tick being simulated.
## Returns the events of this tick in a fixed order.
func step(inputs: Array[InputFrame]) -> Array[RaceEvent]

## Copies the state after the last step into an object that the caller owns.
func copy_state_to(target: RaceState) -> void

## The complete state in a canonical byte layout: equal states give equal bytes.
func snapshot() -> PackedByteArray

func restore(snapshot_bytes: PackedByteArray) -> Error

## Project-owned integer hash of the canonical bytes; the determinism tests compare it.
func state_hash() -> int
```

### 4.7 The seam to the presentation: driver and event bus

`SimulationDriver` is a node of the presentation layer (`scripts/app`). `RaceEventBus` is an object of the
simulation layer (`scripts/race`) to which the presentation subscribes (sections 1.2 and 2.2).

```gdscript
class_name SimulationDriver
extends Node
## Proposed, implemented from Phase 01. Owns the tick accumulator (TD-002). The frame time enters the game here
## and nowhere else.

signal tick_completed(tick: int)

## State of the tick before the last one, and of the last one. Racers and camera are drawn between the two.
func get_previous_state() -> RaceState

func get_current_state() -> RaceState

## 0.0 to 1.0: position of the frame being drawn between the two states.
func get_interpolation_fraction() -> float
```

```gdscript
class_name RaceEventBus
extends RefCounted
## Proposed, implemented from Phase 01. Hands each confirmed event to the presentation once, in id order.

signal event_confirmed(event: RaceEvent)

## Called by the local authority, or by the client session for an event received from the host.
## A repeated `event_id` is dropped.
func publish(event: RaceEvent) -> void
```

### 4.8 Requests and the identity of a skill reward

```gdscript
class_name MatchRequest
extends RefCounted
## Proposed, implemented from Phase 01 with the other identifier types; first sent over a transport in
## Phase 05. The envelope of everything a participant asks of the host that is not a per-tick input.

var match_id: int = 0
var race_id: int = 0
var phase_epoch: int = 0
var request_id: int = 0
var sender_slot: int = 0
var type: StringName = &""
var payload: PackedByteArray = PackedByteArray()
```

```gdscript
class_name SkillActionId
extends RefCounted
## Proposed, implemented from Phase 01; first used by the validator of Phase 02.
## The stable `(race, player, opportunity, action)` identity of 01. A reward is paid at most once per identity.

var race_id: int = 0
var racer_slot: int = 0
var opportunity_id: int = 0
var action: int = 0

## One integer that identifies the four values; used as a key of the paid rewards.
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
| The moment of tick 0, and the host clock for phase deadlines | Phase 01; Phase 05 |
| The semantics of `JUMP` and `JUMP_CONTEXT` under the priority list of 01 | Phase 01 and Phase 02 |
| The fields of FLOW, rails and modules in `RacerState` | Phases 02, 03, 06 |
| The format of a network snapshot (the canonical bytes, or a reduced message built from them) | Phase 05 |
| The values of `RaceEvent.type` (the event catalogue of 07 as data) | Phase 01 (first events); Phase 09 (complete) |

## 5. Implementing phase of each module

State on 2026-12-22: **every module is not implemented.** Phase 00 itself builds only the three engineering
modules of the first rows, in tasks that have not started (`docs/DEVELOPMENT_ROADMAP.md` section 2). A phase
number means "built in that phase and proven by its gate" (the gates are in `docs/DEVELOPMENT_ROADMAP.md`
section 1).

**This table decides the phases.** Sections 2.2 and 2.3 repeat them; a phase is changed here first, then there.
The column "Systems" names the systems of section 2.2 and the modules of section 2.3 that the module covers. If
they do not all have the phases of the module, brackets in the phase cell give each of them its own list. Without
brackets, each of them has the phases of the module. A first phase in sections 1.2 and 1.3 is the phase in which
this table first builds what the folder holds.

| Module | Systems (sections 2.2 and 2.3) | Folder | Built in phase | What each phase adds | State |
|---|---|---|---|---|---|
| Test harness | Test harness | `tests/harness` | 00 | Task `00-executable-baseline`: runner, suite discovery, preservation tests | not implemented |
| Boot scene | Boot | `scripts/boot`, `scenes/boot` | 00 | Task `00-executable-baseline`: main scene, boot arguments | not implemented |
| Benchmark harness | Benchmark harness | `scripts/benchmark`, `scenes/benchmark`, `resources/benchmark` | 00, then every phase | Task `00-benchmark-harness`: greybox corridor, recorder, runner, tools. Later phases add their own scenes to its scene list | not implemented |
| Core types | Core types | `scripts/core` | 01 | Ticks, identifiers, `InputFrame`, `RaceEvent`, `SimulationConfig`, random streams, hash | not implemented |
| Movement and collision | MovementComponent, Momentum | `scripts/movement` | 01, 03 (MovementComponent: 01, 03; Momentum: 01) | 01: MovementComponent: lanes, jump, slide, buffers, swept collision against obstacle proxies, the three recoveries; Momentum: speed. 03: MovementComponent: rails, transfers, route connectors | not implemented |
| Race | RaceManager, RaceProgressTracker, RaceEventBus | `scripts/race` | 01, 03, 04, 05 (RaceManager: 01, 04, 05; RaceProgressTracker: 01, 03, 04; RaceEventBus: 01, 05) | 01: `RaceSimulation`, RaceManager, RaceProgressTracker on one route, finish gate, RaceEventBus. 03: RaceProgressTracker: branches and checkpoints across them. 04: RaceManager and RaceProgressTracker: manifest-driven hazards, pickups, recovery rules. 05: RaceManager: start on a shared future tick, finish grace and hard limit; RaceEventBus: events received from the host | not implemented |
| Input | PlayerController | `scripts/input` | 01, 10 | 01: input map as an addition to `project.godot`, sampler, race and menu contexts (KI-017). 10: rebinding and controller checks | not implemented |
| Application shell and driver | GameManager, SceneTransitionManager, SettingsManager, Simulation driver | `scripts/app`, `scenes/app` | 01, 05, 09, 10 (GameManager: 01, 05, 09; SceneTransitionManager: 01, 09; SettingsManager: 09, 10; Simulation driver: 01) | 01: GameManager and SceneTransitionManager: shell that starts a race; simulation driver. 05: GameManager: host, join and leave flows. 09: GameManager, SceneTransitionManager and SettingsManager: the whole journey of MASTER 4. 10: SettingsManager: saved settings | not implemented |
| Racer visual | Racer visual | `scripts/racers`, `scenes/characters` | 01, 07 | 01: placeholder racer on a temporary rig (TD-019). 07: the four athletes and the animation set | not implemented |
| Camera | Camera | `scripts/camera` | 01, 03, 09 | 01: follow camera. 03: curves and branches. 09: flyover and presentation cameras | not implemented |
| Interface | Interface | `scripts/ui`, `scenes/ui`, `resources/ui` | 01, 02, 05, 06, 09, 10 | 01: theme skeleton and HUD shell. 02: FLOW panel. 05: first working menu, lobby and results screens on the skeleton. 06: working draft and standings. 09: the final screens. 10: settings and tutorial prompts | not implemented |
| Environment | Environment | `scripts/environment`, `scenes/track_segments`, `scenes/maps` | 01, 08 | 01: greybox course and the representative stress corridor with fake skyline and crowd tiers. 08: the kit, the districts, residency | not implemented |
| Debug tools | Debug tools | `scripts/debug`, `scenes/debug` | 01 onward | Each phase adds the tools of MASTER 15 that belong to its systems | not implemented |
| Capture fixtures | Capture fixtures | `scripts/capture`, `scenes/capture` | 01 onward | Each phase adds the fixtures of its captures (`docs/VISUAL_REFERENCE_MAP.md` section 3.3) | not implemented |
| FLOW and skills | FlowComponent, SkillActionValidator | `scripts/flow` | 02, 03 (FlowComponent: 02; SkillActionValidator: 02, 03) | 02: FlowComponent: FLOW, combo, boost, Overdrive; SkillActionValidator: Powerstep, perfect dodge and slide, one trick and landing. 03: SkillActionValidator: grind, transfers, slipstream, route transitions | not implemented |
| Audio | AudioManager | `scripts/audio` | 02, 09, 10 | 02: first feedback cues. 09: buses and commentary playback. 10: final audio and music | not implemented |
| Track generation | TrackGenerator / Registry | `scripts/track_generation`, `resources/maps` | 03, 04 | 03: segment definitions, registry, 5 to 8 authored segments, first reachability checker. 04: generator, manifest, validation, fallback, seed sweep | not implemented |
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
