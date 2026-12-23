# Architecture

_Written by task `00-technical-plan` on 2026-12-22 at repository HEAD `f5c0906` (`dev/fourward-autonomy`), when
the repository held no game code. Updated by task `01-sim-core-movement` on 2026-12-23 at HEAD `b71c817`
(KI-032). **Status: the three engineering modules of Phase 00 exist (test harness, boot scene, benchmark
harness), and so does the first simulation code: the core types in `scripts/core` and the free movement of one
racer in `scripts/movement`. Every other module is planned.** Section 5 gives the state of each module with the
task id and the evidence path. Nothing in this document is implemented unless section 5 says so._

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

| Path | Source | Content | State on 2026-12-23 (task `01-sim-core-movement`) |
|---|---|---|---|
| `project.godot`, `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid`, `.editorconfig` | Original project, commit `d8ccdcf` | Preserved by plan section 7.2: five files stay byte-identical; `project.godot` only gains lines | Exist. `project.godot` has gained the decided additions (TD-010, TD-012, TD-021); the suite `tests/project` asserts both facts |
| `scripts/` | MASTER 15 | All GDScript of the game, one folder per module (section 1.2) | Exists: `boot`, `benchmark`, `core`, `movement` |
| `scenes/` | MASTER 15 | Scene files (section 1.3) | Exists: `boot`, `benchmark` |
| `resources/` | MASTER 15 | Typed data as text resources (section 1.3) | Exists: `benchmark`, `movement` |
| `assets/` | MASTER 15 | Authored files that the game loads: models, textures, audio (section 1.3) | Does not exist |
| `asset_sources/` | Proposed (TD-019) | Generator scripts and other sources of authored assets, `asset_sources/<category>/<asset>/`. An empty `.gdignore` keeps the engine from importing the folder | Does not exist |
| `addons/` | MASTER 15 | Third-party add-ons. None is installed and none is planned. A Steam binding supplied by the owner would be placed here (KI-005) | Does not exist |
| `tests/` | MASTER 15; plan 7.1 | `tests/run_all.gd`, `tests/harness/`, suites `tests/<area>/test_*.gd` | Exists: the harness and the areas `architecture`, `benchmark`, `boot`, `core`, `data`, `hygiene`, `movement`, `project` |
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
| `scripts/boot` | Plan 7.1 | T | `boot.gd`, the script of the boot scene; `user_args.gd`, the parser of the user arguments (`UserArgs`) | 00 |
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

The state of each system is in section 5. On 2026-12-23 one row has code: the movement half of
"PlayerController / MovementComponent" and the speed half of "Momentum / FlowComponent" (free movement without
hazards; **built, gate pending**). Every other row is **not implemented**. "Phase" repeats section 5, which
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

The state of each module is in section 5. On 2026-12-23: Test harness and Boot are **implemented**, Benchmark
harness is **partly implemented**, Core types are **built, gate pending**; every other row is **not
implemented**. "Phase" repeats section 5, as in section 2.2.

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

With the test strategy of the technical plan (section 4). The first two checks exist since task
`01-sim-core-movement` (TD-030); the rest is planned.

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
  - *Proof.* `test_architecture_scan.gd` runs each check on a small tree under
    `tests/architecture/fixtures` and compares the findings with a list of file and line.
  - *Section 4.* `test_interface_document.gd` compares each block of section 4 whose class exists with the
    script of that class.
  - Planned: from the first segment scenes, the tier check of R11.
- **Determinism suite (begun).** `tests/movement/test_free_run.gd` runs a scripted minute of free movement
  twice and compares the state hashes with values pinned for 60 and for 120 ticks per second.
  `tests/movement/test_hazard_run.gd` does the same for 45 seconds on a course that holds every kind of
  collision proxy, with every hit type and recovery in the run, and carries a run on from the canonical bytes
  of a state inside each recovery (task `01-collision-recovery`). The same check for a whole race (R3, R4)
  comes with `RaceSimulation` (task `01-race-simulation`). The simulation tests run without any presentation,
  which shows R7 by construction.
- **Independent review:** R6, R8 and R9 are read from the diff of each task.

## 4. Typed interfaces: implemented and proposed

**State on 2026-12-23.** Task `01-sim-core-movement` implemented the classes of sections 4.2, 4.3, 4.5, 4.8,
4.11 and 4.12. Task `01-collision-recovery` extended four classes of section 4.12 (`MovementConfig`,
`MovementParams`, `MotionState`, `MovementIntegrator`) and implemented the five classes of section 4.14
(`ProxySchedule`, `CollisionProxy`, `RecoveryAnchor`, `StepReport`, `HazardField`). Their blocks begin with
"Implemented by task ..." and show every public declaration of the
script. The blocks of `RacerState`, `RaceState`, `RaceSetup`, `RaceSimulation`, `SimulationDriver`,
`RaceEventBus` and `NetTransport` are still **proposed**: none of these classes exists. The later tasks of
Phase 01 implement the state, simulation and driver interfaces (05: "Define tick-based interfaces"; MASTER 16);
`NetTransport` (section 4.9) is implemented in Phase 05 (TD-006). A task may refine names and fields; a change
that touches a decision is a new `TD` entry, any other change is made in this section by the task that makes
it. The refinements of task `01-sim-core-movement` are listed in section 4.13, those of task
`01-collision-recovery` in section 4.15.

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
## Space or controller A. In Phase 01 it starts a normal jump, like `JUMP`; the contextual
## priority list of 01 is Phase 02 work.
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

**Refinement by task `01-sim-core-movement` (TD-028 item 1).** The motion fields of this block, from `route_id`
to `lane_change_ticks_done`, are implemented as the class `MotionState` in `scripts/movement` (section 4.12):
the integrator may not refer to `scripts/race` (R12), so the state that it advances lives beside it. The enum
is `MotionState.Mode` with the values `GROUNDED`, `AIRBORNE` and `SLIDING`; the tasks that build grinding,
recovery and the finish append their values and never renumber one. `RacerState` itself does not exist yet:
task `01-race-simulation` builds it with one `MotionState` and rewrites the block above.

**Refinement by task `01-collision-recovery` (TD-031).** `MotionState.Mode` gained its fourth value,
`RECOVERING`: the racer waits on the ground and does not move (a crash, or the wait at a recovery anchor after
a fall). Which recovery runs is a second enum, `MotionState.Recovery` (`NONE`, `MINOR`, `MAJOR`, `FALL`),
because a minor hit is a stumble in which the racer keeps its mode. The state also holds the ticks that the
recovery and the protection after it still last, the proxy that the racer has last been hit by, and where it
lost the ground (sections 4.12 and 4.14).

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
or change this reading. Task `01-sim-core-movement` implemented the type with this reading unchanged. No event
is published yet: the first values of `RaceEvent.type` come with task `01-race-simulation`.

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
| The moment of tick 0, and the host clock for phase deadlines | Phase 01; Phase 05 |
| The semantics of `JUMP` and `JUMP_CONTEXT` under the priority list of 01 | **Phase 01: decided by task `01-sim-core-movement` (TD-028 item 3).** `JUMP` and `JUMP_CONTEXT` both start a normal jump, and both in one tick give one jump. **Open for Phase 02:** the contextual priority list of 01 "Inputs" for `JUMP_CONTEXT` (grind hop, pre-landing technique, trick window, card-based additional jump) |
| The fields of FLOW, rails and modules in `RacerState` | Phases 02, 03, 06 |
| The fields that `RacerState` holds beside its `MotionState`, and the blocks of `RaceState`, `RaceSetup` and `RaceSimulation` | Task `01-race-simulation` |
| The values that collision and recovery append to `MotionState.Mode` and to the events of `MovementIntegrator` | **Decided by task `01-collision-recovery` (TD-031).** `Mode.RECOVERING`; the enum `MotionState.Recovery`; the events `HIT_MINOR`, `HIT_MAJOR`, `FELL`, `RECOVERY_ENDED` and `PROTECTION_ENDED` (sections 4.12 and 4.14). **Open for later phases:** the values of rails, breakables and attacks |
| The format of a network snapshot (the canonical bytes, or a reduced message built from them) | Phase 05 |
| Range checks on a restored `MotionState`. Today `read_from` rejects bytes that end early, a mode that does not exist and a recovery that does not exist, and accepts every other value: a lane outside the track, a negative counter, a number that is not finite, a proxy id that no proxy has | Phase 05, with the snapshot format: a client restores only what its host sent; whether that is checked further is decided there |
| What a racer below the surface does | **Decided by task `01-collision-recovery` (TD-031 item 6).** On a course (`step_on_course`) a racer in the air that has come down to the surface where there is no ground, or is below it, and has no coyote time left has fallen: it is placed at a recovery anchor in that tick (section 4.14). In free movement (`step`) there are no anchors: it keeps falling, and it does not land on ground that it reaches from below |
| How a hit, a fall and the end of a recovery become race events, which anchors a racer may use (the checkpoint rule of TD-005), and the validation of a course (ids, anchors, no proxy between a gap and the anchor that serves it) | Task `01-race-simulation`; the integrator reports them as plain data (`StepReport`, section 4.14) |
| A state remembers one spent proxy. A racer that falls into a gap, is then hit by another proxy between its anchor and that gap, and reaches the gap again falls again (KI-042) | Task `01-race-simulation`, by the validation of the course |
| The values of `RaceEvent.type` (the event catalogue of 07 as data) | Phase 01 (first events); Phase 09 (complete) |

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
## recovery anchor after a fall).
enum Mode { GROUNDED, AIRBORNE, SLIDING, RECOVERING }
## The recovery that is running (section 4.14). Appended to, never renumbered, like `Mode`.
enum Recovery { NONE, MINOR, MAJOR, FALL }

const MODE_COUNT: int = 4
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

func has_ground(_route_id: int, _s: float, _lateral: float) -> bool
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

## A numerical tolerance in metres, not a tunable: a descending racer this close to the surface
## has landed.
const LANDING_TOLERANCE: float = 0.000000001
## A numerical tolerance in metres, not a tunable: for the safe placement after a crash, a proxy that is
## nearer than this to the racer volume along the route touches it (section 4.14).
const PLACEMENT_TOLERANCE: float = 0.000000001


func _init(params: MovementParams) -> void

func get_params() -> MovementParams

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
## this tick. Returns the events of the tick.
func step_on_course(state: MotionState, input: InputFrame, speed_multiplier: float, tick: int,
		hazards: HazardField, anchors: Array[RecoveryAnchor], report: StepReport) -> int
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

## 5. Implementing phase of each module

State on 2026-12-23 (tasks `01-sim-core-movement` and `01-collision-recovery`; KI-032). Phase 00 built the
three engineering modules of the first rows and its gate is accepted (commit `a731e76`). Phase 01 is running:
its first task built the core types and the free movement of one racer, its second the swept collision
against proxies and the three recoveries, which stay **built, gate pending** until the Phase 01 gate passes.
**Every other module is not implemented.** A state other than "not implemented" names the task and its evidence
path (section 6). A phase number means "built in that phase and proven by its gate" (the gates are in
`docs/DEVELOPMENT_ROADMAP.md` section 1).

**This table decides the phases.** Sections 2.2 and 2.3 repeat them; a phase is changed here first, then there.
The column "Systems" names the systems of section 2.2 and the modules of section 2.3 that the module covers. If
they do not all have the phases of the module, brackets in the phase cell give each of them its own list. Without
brackets, each of them has the phases of the module. A first phase in sections 1.2 and 1.3 is the phase in which
this table first builds what the folder holds.

| Module | Systems (sections 2.2 and 2.3) | Folder | Built in phase | What each phase adds | State |
|---|---|---|---|---|---|
| Test harness | Test harness | `tests/harness` | 00 | Task `00-executable-baseline`: runner, suite discovery, preservation tests | **implemented**: task `00-executable-baseline`, evidence `development/autonomy/evidence/00-executable-baseline/`; the Phase 00 gate is accepted (commit `a731e76`) |
| Boot scene | Boot | `scripts/boot`, `scenes/boot` | 00 | Task `00-executable-baseline`: main scene, boot arguments | **implemented**: task `00-executable-baseline`, evidence `development/autonomy/evidence/00-executable-baseline/`; the Phase 00 gate is accepted (commit `a731e76`) |
| Benchmark harness | Benchmark harness | `scripts/benchmark`, `scenes/benchmark`, `resources/benchmark` | 00, then every phase | Task `00-benchmark-harness`: greybox corridor, recorder, runner, tools. Later phases add their own scenes to its scene list | **partly implemented**: task `00-benchmark-harness`, evidence `development/autonomy/evidence/00-benchmark-harness/`; Phase 00 has passed its gate, each later phase still adds its scenes |
| Core types | Core types | `scripts/core` | 01 | Ticks, identifiers, `InputFrame`, `RaceEvent`, `SimulationConfig`, random streams, hash | **built, gate pending**: task `01-sim-core-movement`, evidence `development/autonomy/evidence/01-sim-core-movement/` (sections 4.2, 4.3, 4.5, 4.8 and 4.11) |
| Movement and collision | MovementComponent, Momentum | `scripts/movement` | 01, 03 (MovementComponent: 01, 03; Momentum: 01) | 01: MovementComponent: lanes, jump, slide, buffers, swept collision against obstacle proxies, the three recoveries; Momentum: speed. 03: MovementComponent: rails, transfers, route connectors | **built, gate pending** for Phase 01: the free movement (lanes, jump, slide, buffers, speed; section 4.12), task `01-sim-core-movement`, evidence `development/autonomy/evidence/01-sim-core-movement/`; the swept collision against proxies and the three recoveries (section 4.14), task `01-collision-recovery`, evidence `development/autonomy/evidence/01-collision-recovery/`. Everything of Phase 03 is not implemented |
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
