# Handover: 00-technical-plan

## Goal
Write `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`; add this task's row to the
`Phase 00 task log` of `docs/DEVELOPMENT_STATUS.md`; evidence `COMMANDS.md` and `api_checks.md` in
`development/autonomy/evidence/00-technical-plan/`. Documents only: no game code, no `project.godot` change.

## State (session 1, 2026-12-19, HEAD 3ab7e8a) — checkpoint at 67 % context
Reading is DONE (do not re-read the pack): MASTER, 01 to 09, 11 to 13, `docs/plans/PHASE_00.md`, the audit, the
reference map, the art asset plan, `KNOWN_ISSUES.md`, `DEVELOPMENT_STATUS.md`, `DECISIONS.md`,
`evidence/PLAN-00/TASK_DEFINITIONS.md`. **See "CURRENT STATE (end of session 1)" near the end of this file for what is written.**

### Facts that the documents must respect (already checked)
- `DECISIONS.md` supersedes the audit on three points: D-022 (exports work through `tools/dev/export` and
  `tools/dev/run_build`; templates installed; so KI-001/KI-002 are resolved as "inherited from D-022, first
  exercised by task 00-performance-baseline"), D-024 (private pinned engine copy), D-025 (hardware targets by
  delegated decision: reference PC = this PC; midrange class = 6-core/12-thread CPU, RTX 3060 / RX 6600 class,
  16 GB; lower-spec = 4-core/8-thread, GTX 1650 / GTX 1060 6 GB class, 8 GB, Low preset; none of that hardware
  exists, so those stay external and unverified; the owner's own confirmation stays open).
- `project.godot`: sections `application, display, gui, input_devices, physics, rendering`; `[display]` holds
  `window/stretch/mode` then `window/stretch/aspect`. Order inside a section is not alphabetical.
- `new_script.gd` is the editor template: `func _ready() -> void`, `func _process(delta: float) -> void` (typed;
  `delta` unused).
- Seven `.gd` files exist: `new_script.gd` and six evidence scripts under `development/autonomy/evidence/`.

### API names verified so far in `.godot/engine_docs` (file -> names found)
- `doc/classes/ProjectSettings.xml` settings: `debug/gdscript/warnings/untyped_declaration` (default 0),
  `inferred_declaration` (0), `unsafe_call_argument` (0), `unsafe_cast` (0), `unsafe_method_access` (0),
  `unsafe_property_access` (0), `unused_parameter` (1), `directory_rules` (default `{ "res://addons": 0 }`),
  `enable` (true), `native_method_override` (2), `get_node_default_without_onready` (2);
  `display/window/size/viewport_width` (1152), `viewport_height` (648), `window_width_override` (0),
  `window_height_override` (0), `display/window/stretch/mode`, `aspect`, `scale`, `scale_mode`;
  `display/window/vsync/vsync_mode` (1); `application/run/main_scene`, `application/run/max_fps` (0),
  `application/config/version`; `physics/common/physics_ticks_per_second` (60),
  `max_physics_steps_per_frame` (8), `physics_jitter_fix` (0.5), `physics_interpolation` (false);
  `physics/3d/physics_engine`; `rendering/renderer/rendering_method`; `rendering/rendering_device/driver.windows`;
  `rendering/scaling_3d/scale`; `rendering/anti_aliasing/quality/msaa_3d`; `gui/theme/custom`;
  `filesystem/import/blender/enabled` (true); `gui/common/auto_focus_strategy`;
  `input_devices/joypads/ignore_joypad_on_unfocused_application`;
  `rendering/lights_and_shadows/multi_bounce_occlusion/enabled`.
  Methods: `get_setting`, `set_setting`, `has_setting`, `save_custom`, `save`; signal `settings_changed`.
- `doc/classes/RandomNumberGenerator.xml`: methods `randf`, `randf_range`, `randi`, `randi_range`, `randomize`;
  members `seed`, `state`.
- `doc/classes/MultiplayerPeer.xml`: `close`, `disconnect_peer`, `get_connection_status`, `get_packet_channel`,
  `get_packet_mode`, `get_packet_peer`, `get_unique_id`, `poll`, `set_target_peer`; members
  `refuse_new_connections`, `transfer_channel`, `transfer_mode`; signals `peer_connected`, `peer_disconnected`;
  constants `TRANSFER_MODE_UNRELIABLE`, `TRANSFER_MODE_UNRELIABLE_ORDERED`, `TRANSFER_MODE_RELIABLE`,
  `TARGET_PEER_BROADCAST`, `TARGET_PEER_SERVER`.
- `modules/enet/doc_classes/ENetMultiplayerPeer.xml`: `create_client`, `create_server`, `get_peer`,
  `set_bind_ip`; member `host`.
- `doc/classes/PacketPeer.xml`: `get_available_packet_count`, `get_packet`, `get_packet_error`, `put_packet`.
- `doc/classes/Engine.xml`: `get_physics_interpolation_fraction`, `get_version_info`, `has_singleton`,
  `get_write_movie_path`; members `max_fps`, `max_physics_steps_per_frame`, `physics_jitter_fix`,
  `physics_ticks_per_second`, `time_scale`.
- A Grep of `modules/gdscript/doc_classes/@GDScript.xml` for annotations returned nothing with my pattern
  (`&lt;` was wrong): **still to check** `@export` and `@warning_ignore` there with a plain pattern.
- Not yet checked (only name them if checked): `Script.source_code`, `Script.reload`, `OS.get_cmdline_user_args`,
  `OS.is_debug_build`, `OS.has_feature`, `DisplayServer.get_name`, `Time.get_ticks_usec`,
  `ResourceLoader.load_threaded_request`, `Viewport.scaling_3d_scale`, `Viewport.get_texture`, `Image.save_png`,
  `RenderingServer.frame_post_draw`, `MultiMesh.visible_instance_count`,
  `GeometryInstance3D.visibility_range_begin/_end`, `StyleBoxFlat.skew`, `Control.theme`, `Theme`,
  `Node._process`, `Node._physics_process`, `SceneTree.change_scene_to_file`, `PhysicsDirectSpaceState3D`,
  `CharacterBody3D`, `Input`, `InputMap`, `ConfigFile`, `FileAccess.get_sha256`, `PackedByteArray`,
  `StreamPeerBuffer`; command-line flags from `tools/dev/godot --help` (`--headless`, `-s`, `--import`,
  `--resolution`, `--disable-vsync`, `--rendering-method`, `--rendering-driver`, `--clear-shader-cache`,
  `--gpu-profile`, `--export-release`, `--fixed-fps`, `--write-movie`).

### Decisions already reasoned out (write these as TD entries; keep the wording exact)
1. **Simulation/presentation separation.** Simulation = plain typed GDScript objects (`RefCounted`/`Resource`),
   no scene tree, no nodes, no `Input`, no clock, no unseeded randomness; presentation reads state and events,
   never writes simulation state; quality settings cannot reach the simulation.
2. **Fixed tick.** Proposed 60 ticks per second (04: "Begin with 60 Hz physics"); equals the engine default, so
   **no project setting is added in Phase 00**. The tick rate is data (`SimulationConfig.ticks_per_second`), the
   simulation is stepped by an explicit `step()` call from a driver with its own accumulator (not tied to the
   engine physics loop); rendering at 120 FPS interpolates between the last two tick states (about two rendered
   frames per tick). Durations are authored in seconds (pack values unchanged) and converted once to whole ticks
   by a documented rounding rule (0.16 s lane change = 9.6 ticks at 60 Hz: quantisation must be shown in the debug
   HUD). Phase 01 must confirm 60 Hz by measurement (input-to-response delay, cost per tick, replay cost); 120 Hz
   is the recorded alternative. Tick-indexed `InputFrame`; stable action ids `(race, racer, opportunity, action)`
   (01); requests carry match id, race id, phase epoch (04); every random stream is a seeded
   `RandomNumberGenerator` with named sub-streams (track seed separate from offer seed, 02); no global `randi`,
   `randf`, `randomize`.
3. **Movement and collision; role of Jolt.** Authoritative movement is a custom kinematic integrator in
   track-local coordinates with swept interval tests against authored collision proxies (boxes in track-local
   space with motion schedules driven by the race tick). Jolt is NOT the gameplay authority (KI-013: determinism
   unverified; a physics server cannot be stepped directly in headless tests, cannot be re-simulated for
   reconciliation, and would make the seed sweeps of Phase 04 run in real time). Jolt stays the 3D physics engine
   of the project (setting unchanged) for presentation only: camera collision avoidance, cosmetic ragdolls and
   debris, and a debug cross-check of proxies against scene colliders. Determinism contract: same build, same
   seed, same inputs give the same state hash on one machine (tested from Phase 01); cross-machine bit equality is
   not assumed and not required, because the host is authoritative and clients reconcile.
4. **Track-local coordinates and progress.** `(route_id, s, lateral, height)`; rank key = stage index, then
   progress mapped onto the shared stage interval (branch-local distance normalised between the stage anchors,
   03), then a deterministic tie-breaker; finish by validated checkpoint order and finish gate with a sub-tick
   crossing fraction.
5. **Networking seam.** `NetTransport` interface; `LoopbackTransport` (in-memory, deterministic, simulated
   latency, loss and jitter; used by tests and solo), `EnetTransport` (wraps `ENetMultiplayerPeer` through the
   generic `MultiplayerPeer`/`PacketPeer` API with manual `poll`), Steam adapter = seam only (binding absent,
   external prerequisite, no Steam API described). Explicit versioned binary messages; no high-level RPC or
   `MultiplayerSynchronizer` for gameplay state. Channels: reliable ordered control, unreliable inputs,
   unreliable snapshots (04 rates are starting tunables).
6. **Tunables as Resources**: typed `Resource` classes (`MovementConfig`, `FlowConfig`, ... as named in 01),
   `.tres` data under `resources/`; pack numbers are data defaults with a traceability test; config hash in the
   handshake.
7. **Autoload policy**: none in Phase 00; default zero; an app-shell main scene owns services and passes a typed
   context; an autoload needs its own TD entry and never holds match or simulation state; simulation and tests
   never reference an autoload.
8. **UI theme and base resolution**: one `Theme` resource plus custom `Control` components; **add
   `display/window/size/viewport_width=1920` and `display/window/size/viewport_height=1080` to `project.godot`**
   (additive, in `[display]` before `window/stretch/mode`, width first; applied by task 00-executable-baseline;
   position to be confirmed by the probe below and by `tools/dev/import` + `git diff`). No
   `window_width_override`/`window_height_override`. `gui/theme/custom` is proposed for Phase 01 when the theme
   file exists, not in Phase 00.
9. **Performance architecture (09)**: tiers A/B/C as data on assets and segment dressing; chunked `MultiMesh`
   per segment; visibility ranges; authoritative course always fully resident (small data), visual residency
   window 4 to 6 s ahead at the speed cap with threaded loading and prewarm, preload-all versus window chosen by
   measurement; `QualityProfile` resources (high/medium/low, provisional) that list exactly what they change and
   can never change simulation.
10. **Typed GDScript**: raise `debug/gdscript/warnings/untyped_declaration` to error level (value to be confirmed
    by the probe; expected 2) in `project.godot`, applied by task 00-executable-baseline; leave
    `unused_parameter` at its default because `new_script.gd` triggers it; `inferred_declaration` stays 0 (`:=`
    allowed); the `unsafe_*` family stays at default for now. Whether `res://development` needs an entry in
    `debug/gdscript/warnings/directory_rules` depends on the probe (are the six old evidence scripts typed?).
    If the probe cannot run, record the decision with the value marked unverified and let task 4 confirm.
11. **Test architecture**: in-repo harness (paths of plan section 7.1); pure simulation tests stepped directly;
    determinism and golden-replay tests; scenario tests from the acceptance lists of 01 to 04 and 07; bounded seed
    sweeps in the default run, large sweeps behind an argument; network tests over the loopback transport;
    headless scene smoke tests; a script-hygiene suite that loads every game script; an architecture suite that
    scans simulation folders for forbidden identifiers; never `assert()` for failures.
12. **Debug and capture tooling**: debug module under `scripts/debug` and `scenes/debug`, debug builds only
    (`OS.is_debug_build()`), nothing outside it references it statically; capture fixtures under
    `scripts/capture` and `scenes/capture` following `docs/VISUAL_REFERENCE_MAP.md` section 4; user arguments
    after `--` parsed in one place.
13. **Reference hardware**: this PC; limits; D-025 classes; EXT1 stays unverified.
14. **Renderer entry**: keep Forward+ on D3D12 pending task 00-renderer-selection.
15. **Renderer selection protocol**: adopt plan section 7.5 unchanged and add: conditions A representative,
    B heavy, C heavy at render scale 2.0 (one cold and at least three warm runs each, `--quality=high --warmup=5
    --duration=20`, same seed, 1920x1080 windowed, VSync off, uncapped); validity rule; a candidate that cannot
    start or cannot complete any condition (after one retry of the failing command) is ineligible to replace the
    incumbent and its output is kept; capability "unverified" blocks replacement; tie-break between several
    qualifying candidates (lowest warm-median p99 in condition B, then D3D12, then Forward+); rule if the
    incumbent itself fails (compare the remaining eligible candidates in the order Forward+ on Vulkan, Mobile on
    D3D12, Compatibility on OpenGL; needs its own TD with the failure output); a non-D3D12 winner requires that
    captures can be made with `tools/dev/godot --rendering-driver ...`; task 6 applies it unchanged and lists the
    Phase 01 repeat conditions.
16. **Asset pipeline conventions** (art plan section 1.4 assigns them here): generator scripts and sources in
    `asset_sources/` with a `.gdignore`; no `.blend` files committed (script is the source of record); models as
    self-contained `.glb`, textures `.png`, audio `.wav`/`.ogg`; only extensions with a binary rule in
    `.gitattributes`; 25 MB cap; import verified by `tools/dev/import` plus a load test; Phase 01's temporary rig
    goes through the same path so KI-014 is settled early.
17. **Layout**: MASTER section 15 names kept; additions `boot`, `benchmark` (plan 7.1), and proposed `app`,
    `input`, `racers`, `camera`, `environment`, `broadcast`, `debug`, `capture`; simulation-layer folders are
    `core, movement, flow, race, upgrades, track_generation, ai`.
18. **Code conventions** (audit A-16): tabs, 100 columns, snake_case files, `class_name` PascalCase.

### Planned probe (optional but valuable; one script, one run)
`development/autonomy/evidence/00-technical-plan/plan_probe.gd` (`extends SceneTree`, typed), run with
`tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/plan_probe.gd`, writing
`plan_probe.json` beside it. It records: (a) hint strings of the warning-level settings (meaning of 0/1/2) and of
`directory_rules`; (b) control: an untyped source compiles at level 0 and fails at level 2 (await a frame after
each `ProjectSettings.set_setting`); (c) which warning codes make the source text of `new_script.gd` fail when
set to 2 one at a time; (d) whether each of the six existing evidence scripts loads with `untyped_declaration=2`;
(e) `ProjectSettings.save_custom` to `settings_order_probe.godot` in the evidence folder after setting the two
viewport keys and the warning key in memory, to see where the editor writes them; (f) float width
(`16777217.0` as scalar and inside `Vector3`); (g) two `RandomNumberGenerator` objects with the same seed give
the same values. It must never call `ProjectSettings.save()` and must record no path outside `res://`.

### PROBE DONE (real output, exit 0) — use these facts
Files written: `evidence/00-technical-plan/plan_probe.gd`, `untyped_fixture.gd`, `settings_order_probe.godot`
(written by the probe through `ProjectSettings.save_custom`). Command:
`tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/plan_probe.gd`. Output lines:
- `HINT debug/gdscript/warnings/untyped_declaration type=2 hint=2 hint_string=Ignore,Warn,Error value=0`
  (so 0 = Ignore, 1 = Warn, 2 = Error); `unused_parameter ... value=1`;
  `directory_rules type=27 hint=23 hint_string=4/14:;2/2:Exclude,Include value={ "res://addons": 0 }`
  (0 = Exclude, 1 = Include); `WARNING_LEVEL_SETTINGS count=50`.
- `CONTROL untyped_source compiles_at_level_0=true level_1=true level_2=false`; the error text is
  `SCRIPT ERROR: Parse Error: Variable "x" has no static type. (Warning treated as error.)` followed by
  `at: GDScript::reload (gdscript://<id>.gd:2)` and a `GDScript backtrace` block.
- `NEW_SCRIPT compiles_with_project_levels=true fails_when_this_warning_is_an_error=["unused_parameter"]`
  (each of the 50 level settings was raised to 2 alone: only `unused_parameter` breaks `new_script.gd`).
- All six old evidence scripts: `compiles_at_default=true compiles_with_untyped_error=true`.
- `DIRECTORY_RULES fixture_valid_at_project_levels=true with_untyped_error=false
  with_untyped_error_and_rule_development_0=true` (a rule can exempt a folder; not needed now).
- `SAVE_CUSTOM error=0`; the saved file shows the engine's key order: a new section `[debug]` with
  `gdscript/warnings/untyped_declaration=2` between `[application]` and `[display]`; in `[display]`
  `window/size/viewport_width=1920`, `window/size/viewport_height=1080`, then `window/stretch/mode`,
  `window/stretch/aspect`.
- `NUMBERS scalar_float_keeps_16777217=true vector3_component_keeps_16777217=false
  int_2pow53_plus_1=9007199254740993` (GDScript `float` and `int` are 64-bit; `Vector3` components 32-bit).
- `RNG seed=20261219 first_randi=[3284266460, 1371474074, 905945173, 1969867918] two_generators_equal=true
  state_after=1517357229686383613`.
- `ENGINE physics_ticks_per_second=60 max_physics_steps_per_frame=8 physics_jitter_fix=0.5`.
- `MICROBENCH toy_steps=200000 total_usec=215037 usec_per_step=1.075185 hits=0` (indicative only).
- Last line `PLAN_PROBE_OK`.
Further names verified by Grep: `Script.can_instantiate`, `Script.reload`, `Script.source_code`,
`FileAccess.get_file_as_string`, `FileAccess.get_sha256`, `ResourceLoader.load_threaded_request`,
`load_threaded_get`, `CACHE_MODE_IGNORE`, `Time.get_ticks_usec`, `OS.get_cmdline_user_args`, `OS.has_feature`,
`OS.is_debug_build`, `Viewport.scaling_3d_scale`, `Image.save_png`, `RenderingServer.frame_post_draw`,
`MultiMesh.visible_instance_count`, `GeometryInstance3D.visibility_range_begin`, `visibility_range_end`,
`StyleBoxFlat.skew`, `SceneTree.change_scene_to_file`, `SceneTree.process_frame`, `Node._process`,
`Node._physics_process`, `Window.content_scale_size`, `Engine.print_error_messages`; annotations `@export`,
`@warning_ignore`, `@warning_ignore_start`, `@warning_ignore_restore`, `@onready`, `@tool`, `@abstract` in
`modules/gdscript/doc_classes/@GDScript.xml`; class files exist for `RefCounted`, `Resource`, `Theme`,
`Control`, `StyleBoxFlat`, `Input`, `InputMap`, `ConfigFile`, `PackedByteArray`, `CharacterBody3D`,
`PhysicsDirectSpaceState3D`, `MainLoop`, `MultiMeshInstance3D`, `MultiplayerPeerExtension`, `DisplayServer`,
`SubViewport`, `AnimationTree`, `AudioServer`, `Performance` (doc/classes) and `GDScript`, `SceneMultiplayer`,
`MultiplayerSpawner`, `MultiplayerSynchronizer`, `ENetConnection` (modules). NOT checked: `DisplayServer.get_name`,
`Viewport.get_texture`, the command-line flags (`tools/dev/godot --help` not run yet).

## Commands so far (all exit 0)
- `ls .godot/engine_docs` -> `doc modules platform`
- `git status --short --untracked-files=all` -> ` M development/autonomy/HANDOVER.md`,
  ` M development/autonomy/RUN_LOG.jsonl`, ` M development/autonomy/tasks.json` (supervisor ledgers only)
- `git rev-parse HEAD` -> `3ab7e8a9708f0e154a359770ad7eee8b422461d3`
- Grep checks of the engine reference as listed above (tool: Grep, not Bash).

## CURRENT STATE (end of session 1; stopped by the supervisor at 85 % context; status partial)
DONE and on disk:
- `docs/TECHNICAL_PLAN.md`: COMPLETE. Sections 0 register rules, 1 assumptions `A-001` to `A-032`, 2 decisions
  `TD-001` to `TD-020`, 3 approach per phase 00 to 10 with the quoted 05 gates, 4 test strategy, 5 risks `TR-01`
  to `TR-16`, 6 external prerequisites. Read it first: the other two documents must agree with it. It refers to
  `docs/ARCHITECTURE.md` sections 1 (layout), 3 (layer rules) and 4 (proposed interfaces) and to
  `docs/DEVELOPMENT_ROADMAP.md` section 4 ("what continues without each prerequisite"): **keep those section
  numbers** when writing the two documents.
- `evidence/00-technical-plan/COMMANDS.md`: sections 1 to 5 with real output (including the complete probe
  output); section 9 "Closing checks" is a stub to be replaced.
- `evidence/00-technical-plan/plan_probe.gd`, `untyped_fixture.gd`, `settings_order_probe.godot` (probe output
  file). Do not re-run the probe unless needed: the documents quote this run (`usec_per_step=1.075185`).

NOT done:
- `evidence/00-technical-plan/api_checks.md` (expected evidence path): not written. Source for it: the two
  "verified" lists in this handover (file -> names). Add the flags after running `tools/dev/godot --help`.
- `docs/ARCHITECTURE.md`: not written. `docs/DEVELOPMENT_ROADMAP.md`: not written.
- The task-log row in `docs/DEVELOPMENT_STATUS.md`: not added.
- Closing checks not run: `tools/dev/import`, `tools/dev/run_tests`, final `git status --short`.

Engine names that `docs/TECHNICAL_PLAN.md` uses (all must appear in `api_checks.md`): classes `RefCounted`,
`Resource`, `Input`, `CharacterBody3D`, `RandomNumberGenerator` (`seed`, `state`, `randi`, `randf`, `randomize`),
`ENetMultiplayerPeer`, `MultiplayerPeer`, `PacketPeer` (`poll`), `Theme`, `StyleBoxFlat` (`skew`), `Control`,
`Window.content_scale_size`, `SceneTree.change_scene_to_file`, `SceneTree` (as a base class), `MultiMesh`
(`visible_instance_count`), `GeometryInstance3D` (`visibility_range_begin`, `visibility_range_end`),
`ResourceLoader.load_threaded_request`, `OS.is_debug_build`, `OS.get_cmdline_user_args`, `Image.save_png`,
`RenderingServer.frame_post_draw`, `FileAccess.get_sha256`, `ProjectSettings` (`save_custom`, `save`),
`ConfigFile`, `Vector3`; annotations `@export`, `@warning_ignore`; settings
`physics/common/physics_ticks_per_second`, `physics/3d/physics_engine`, `display/window/size/viewport_width`,
`viewport_height`, `window_width_override`, `window_height_override`, `display/window/stretch/mode`,
`gui/theme/custom`, `gui/common/auto_focus_strategy`,
`rendering/lights_and_shadows/multi_bounce_occlusion/enabled`, `filesystem/import/blender/enabled`,
`debug/gdscript/warnings/untyped_declaration`, `unused_parameter`, `inferred_declaration`,
`unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`, `unsafe_call_argument`, `directory_rules`;
engine flags `--headless`, `-s`, `--clear-shader-cache`, `--rendering-driver`, `--resolution` (still to be
confirmed in the `--help` output; `Vector3` and `MultiMesh` class files still to be confirmed by Glob).
Benchmark-scene arguments (`--quality`, `--warmup`, `--duration`, `--preset`, `--render-scale`, `--smoke-frames`,
`--capture`, `--seed`) are project arguments of plan section 7.4, not engine flags: say so in `api_checks.md`.

## Next action (session 2, in this order, checkpoint after each)
1. Read `docs/TECHNICAL_PLAN.md` (do NOT re-read the pack; only MASTER sections 15 and 16 and
   `05_IMPLEMENTATION_PHASES.md` if exact wording is needed).
2. Run `tools/dev/godot --help` once; Glob `Vector3.xml`, `MultiMesh.xml`; write `api_checks.md` (every engine
   class, method, property, setting, annotation and flag named in the three documents, each with the engine-docs
   file or the command output). Name no API in the two new documents that is not in that list.
3. Write `docs/ARCHITECTURE.md` with exactly these sections: 1 directory layout (MASTER 15 names + plan 7.1
   paths + additions `app`, `input`, `racers`, `camera`, `environment`, `broadcast`, `debug`, `capture`,
   `asset_sources/`; which folders are the simulation layer), 2 module boundaries covering every system of
   MASTER 15 (GameManager, SessionManager, SteamService, NetworkManager, LobbyManager, MatchManager, RaceManager,
   RaceProgressTracker, TrackGenerator/Registry, PlayerController/MovementComponent, Momentum/FlowComponent,
   SkillActionValidator, AbilityController, UpgradeManager/ModifierSystem/OfferGenerator, AIController,
   SettingsManager, AudioManager, RaceEventBus, BroadcastDirector, CommentaryScheduler, SceneTransitionManager)
   with layer, folder, responsibility and implementing phase, 3 layer dependency rules (simulation never depends
   on presentation), 4 proposed typed interfaces as GDScript signatures labelled "proposed, implemented from
   Phase 01" (`InputFrame`, `RacerState`, `RaceState`, `RaceEvent` with the fields of 07/04, `RaceSimulation`
   with `step`, snapshot/restore and a state hash, `NetTransport`), 5 implementing phase of each module. Nothing
   unimplemented may be described as implemented.
4. Write `docs/DEVELOPMENT_ROADMAP.md`: 1 phases 00 to 10 with deliverables and gates as in 05, 2 Phase 00 task
   list and status, 3 the 16 living documents of MASTER 16 with owning phase (README 00/10, GAME_DESIGN 01,
   ARCHITECTURE 00, DEVELOPMENT_ROADMAP 00, DEVELOPMENT_STATUS 00, MULTIPLAYER_SETUP 05, UPGRADE_CATALOG 06,
   TRACK_SEGMENT_GUIDE 03, FLOW_SYSTEM 02, BROADCAST_AND_COMMENTARY 09, BALANCE_NOTES 02, ASSET_LICENSES 00,
   TESTING_GUIDE 00, KNOWN_ISSUES 00, PERFORMANCE_REPORT 00, PERFORMANCE_BUDGETS 00), 4 external prerequisites
   and what continues without each (Steam binding and accounts, export templates, lower-spec hardware, licensed
   fonts, voices and music, human playtests), 5 the future backlog only as "deferred, needs separate owner
   authorisation" (name no backlog item as planned work).
5. Add the task-log row to `docs/DEVELOPMENT_STATUS.md` (one table row after the `00-visual-reference-map` row;
   update the "Last updated" line and the Phase 00 summary cell to "tasks 1 to 3 of 8").
6. Run `tools/dev/import`, `tools/dev/run_tests`, `git status --short`; replace section 9 of `COMMANDS.md` with
   the real outputs (and add the `--help` excerpt).
7. Self-check the eight acceptance criteria, then return the structured output (`task_id` = `00-technical-plan`).

## SESSION 2 PROGRESS (2026-12-22, HEAD f5c0906) — newest state, overrides the "NOT done" list above
- DONE: `docs/ARCHITECTURE.md` written (sections 0 to 6; section numbers 1, 3, 4 as the plan cites them). Its
  gdscript blocks in section 4 are meant to be compiled by `evidence/00-technical-plan/interface_probe.gd`
  (reads the document, turns each block into an inner class, body-less `func` lines get `@abstract`).
- DONE: `tools/dev/godot --help` run (exit 0). Its `Usage:` line prints a user-profile path: NEVER copy that line
  into evidence. Flags confirmed there: `--headless`, `-s, --script`, `--import`, `--resolution`,
  `--rendering-driver`, `--rendering-method`, `--clear-shader-cache`, `--gpu-profile`, `--disable-vsync`,
  `--export-release`, `--export-debug`, `--path`, `--quit-after`, `--`.
- DONE: Grep checks with line numbers for all names (ProjectSettings, RandomNumberGenerator, MultiplayerPeer,
  ENetMultiplayerPeer, PacketPeer, @GlobalScope random functions and `maxi`/`roundi`, annotations, Node,
  DisplayServer.get_name, and the class files by Glob). `ls -a` of the root: no `scripts`, `scenes`, `resources`,
  `assets`, `tests`, `addons`, `builds`, `export_presets.cfg`.
- CHECKPOINT at 68 % context (supervisor message). Exact state:
  - `evidence/00-technical-plan/interface_probe.gd` is WRITTEN but has NOT been run yet. It writes
    `interface_probe_generated.txt` beside itself and ends with `INTERFACE_PROBE_OK` (exit 0) or
    `INTERFACE_PROBE_FAILED` (exit 1). Uncertain point: whether `@abstract` on an inner class and
    `@abstract func name() -> T` without a body compile on this engine. If they do not, change the probe (not the
    design) or, as a last resort, delete the probe and its mention; ARCHITECTURE.md does NOT yet claim that the
    blocks were compiled, so it is true as it stands.
  - `docs/ARCHITECTURE.md` is complete and self-consistent without the probe.
  - NOT written yet: `docs/DEVELOPMENT_ROADMAP.md`, `evidence/00-technical-plan/api_checks.md`, the status row,
    `COMMANDS.md` sections for session 2, the closing checks.
- **FINAL STATE OF SESSION 2 (stopped by the supervisor at 79 % context; status partial) — READ THIS FIRST:**
  - WRITTEN and complete: `docs/TECHNICAL_PLAN.md` (session 1), `docs/ARCHITECTURE.md`,
    `docs/DEVELOPMENT_ROADMAP.md`, `evidence/00-technical-plan/api_checks.md`, `COMMANDS.md` sections 1 to 8
    (6 session-2 start state, 7 `--help` excerpt, 8.1 interface probe output, 8.2 names probe).
  - Evidence files present: `COMMANDS.md`, `api_checks.md`, `plan_probe.gd`, `untyped_fixture.gd`,
    `settings_order_probe.godot`, `interface_probe.gd`, `interface_probe_generated.txt`, `api_names_probe.gd`,
    `api_names_probe_output.txt`.
  - Both probes of session 2 ran with exit 0: `INTERFACE_PROBE_OK` (12 blocks compile, also with
    `untyped_declaration` at 2) and `API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0` (807 tokens).
  - **REMAINING, in this order (small; about one short session):**
    1. Add this task's row to the `Phase 00 task log` table of `docs/DEVELOPMENT_STATUS.md`, directly after the
       `00-visual-reference-map` row (columns: task id, date `2026-12-19 to 2026-12-22`, what now exists, exact
       verification commands, result, evidence path, unverified items). Also change the "Last updated" line at
       the top to name this task and 2026-12-22, and in the Summary table change the Phase 00 cell to say that
       tasks 1 to 3 of 8 have written their documents and that tasks 4 to 8 and the gate review have not started.
       Do not touch anything else in that file. Commands to list in the row: the two probe commands of
       `COMMANDS.md` section 8, the `plan_probe.gd` command of section 4, `tools/dev/godot --help`,
       `tools/dev/import`, `tools/dev/run_tests`, `git status --short`. Unverified items to list: every
       assumption marked unverified in the plan (A-005, A-007, A-021 to A-029, A-031, A-032), the tick rate
       (proposed until Phase 01), A-018 for an editor save, that nothing of the architecture is implemented, the
       owner's agreement of the hardware targets, Steam.
    2. Run `tools/dev/import`, then `tools/dev/run_tests` (expected: `tests/run_all.gd not present`, exit 0), then
       `git status --short`; replace `COMMANDS.md` section 9 with the three real outputs and exit statuses, and
       remove the sentence "This log is not complete yet ..." from the first paragraph of `COMMANDS.md`. The
       status must show only: the supervisor's ledgers and reports, this handover, the evidence folder, and the
       four docs files (`TECHNICAL_PLAN.md`, `ARCHITECTURE.md`, `DEVELOPMENT_ROADMAP.md` untracked;
       `DEVELOPMENT_STATUS.md` modified). No `*.import` or `*.uid` file may appear.
    3. Optional small fix: `api_checks.md` section 5 quotes the `--` help line without the backticks that the
       real output has around `OS.get_cmdline_user_args()`; the exact line is in `COMMANDS.md` section 7. Either
       leave it (the sentence above the table now says so) or adjust.
    4. Self-check of the eight acceptance criteria against the files, then return the structured output with
       status complete. If any of the three documents is edited, re-run `api_names_probe.gd` (and
       `interface_probe.gd` if a gdscript block changed) and update `COMMANDS.md` section 8 and `api_checks.md`.
  - Known facts for the self-check: the three documents name no Steam API; the roadmap names no backlog item;
    ARCHITECTURE states "not implemented" for every module; TD-017 holds incumbent, materiality (0.83 ms = 10 %
    of 8.33 ms, non-overlapping ranges), conditions A/B/C, the cannot-start rule and "applies it unchanged".
- **CHECKPOINT 2 (periodic, earlier in session 2; superseded by the block above):**
  - Probe RUN, exit 0: `BLOCKS found=12`, twelve `CLASS` lines (SimulationConfig, InputFrame, RacerState,
    RaceState, RaceEvent, RaceSetup, RaceSimulation 7 body-less, SimulationDriver 3, RaceEventBus 1, MatchRequest,
    SkillActionId 1, NetTransport 7), `GENERATED written=true ... lines=234`,
    `COMPILE project_untyped_level=0 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true`,
    `CONTROL untyped_member_added compiles_with_untyped_declaration_2=false`, `INTERFACE_PROBE_OK`.
    `interface_probe_generated.txt` exists in the evidence folder.
  - `docs/ARCHITECTURE.md` section 4 now has the paragraph "Syntax check, and its limit"; it cites
    `COMMANDS.md` **section 8** for the probe output, so the probe output MUST be logged as section 8.
  - `docs/DEVELOPMENT_ROADMAP.md` is WRITTEN (sections 0 to 6).
  - Still NOT written: `api_checks.md`, the status row, `COMMANDS.md` sections 6 to 9, the closing checks.
  - If the probe is ever re-run after an edit of an ARCHITECTURE gdscript block, update the logged output.
- EXACT NEXT ACTION: write `development/autonomy/evidence/00-technical-plan/api_checks.md` (step 3 below), then
  steps 4 to 6. Steps 1 and 2 below are DONE.
- (Superseded) earlier next action, already done: run
  `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/interface_probe.gd`.
- Then, in order: (1) if `INTERFACE_PROBE_OK`, add one sentence about the syntax check to ARCHITECTURE section 4
  (after "`NetTransport` is the only class designed as abstract."). (2) `docs/DEVELOPMENT_ROADMAP.md`
  (sections 1 phases 00 to 10 with the 05 deliverables and gates quoted, 2 Phase 00 tasks and state, 3 the 16
  living documents with owning phase as listed in step 4 of "Next action" above, 4 external prerequisites and
  what continues without each, 5 future backlog only as "deferred, needs separate owner authorisation").
  (3) `api_checks.md`: every engine name of the three documents with file and line (the lines are in this
  session's Grep results; if they are lost, re-run one Grep per file). (4) status row in
  `docs/DEVELOPMENT_STATUS.md` after the `00-visual-reference-map` row; update "Last updated" and the Phase 00
  summary cell. (5) `tools/dev/import`, `tools/dev/run_tests`, `git status --short`; replace `COMMANDS.md`
  section 9 and add sections 6 to 8 for session 2 (`git status --short` at start, `ls -a`, `--help` excerpt
  WITHOUT the `Usage:` path line, the probe output). (6) self-check of the eight criteria, structured output.
- Facts needed for the remaining documents (no further reading required):
  - Ledger state: `PLAN-00`, `00-repo-audit`, `00-visual-reference-map` PASSED; `00-technical-plan` RUNNING;
    `00-executable-baseline`, `00-benchmark-harness`, `00-renderer-selection`, `00-performance-baseline`,
    `00-status-docs`, `GATE-00` and all `PLAN-01`..`GATE-10` PENDING.
  - Living documents that exist today: `README.md`, `docs/DEVELOPMENT_STATUS.md`, `docs/ASSET_LICENSES.md`,
    `docs/KNOWN_ISSUES.md`, `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md` (the other MASTER 16 documents
    do not exist yet). `docs/TESTING_GUIDE.md` is written by `00-executable-baseline`; `PERFORMANCE_BUDGETS.md`
    and `PERFORMANCE_REPORT.md` by `00-performance-baseline`; `README.md` is extended by `00-status-docs`.
  - Session 2 start `git status --short`: ledgers modified (`HANDOVER.md`, `RECOVERY_MANIFEST.json`,
    `RUN_LOG.jsonl`, `reports/FINAL_REPORT.md`, `tasks.json`), untracked: this evidence folder, this handover,
    `reports/DAILY-2026-12-20/21/22.md`, `docs/TECHNICAL_PLAN.md`.

## Open problems
- None blocking.
