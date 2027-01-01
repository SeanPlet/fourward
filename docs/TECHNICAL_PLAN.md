# Technical plan

_Written by task `00-technical-plan` between 2026-12-19 (repository HEAD `3ab7e8a`) and 2026-12-22 (HEAD `f5c0906`)
on `dev/fourward-autonomy`, before any game code exists. It records the assumptions and decisions that later tasks
apply. Nothing described here is implemented unless a row says so._

Related documents: `docs/ARCHITECTURE.md` (layout, modules, layer rules, proposed interfaces),
`docs/DEVELOPMENT_ROADMAP.md` (phases, living documents, external prerequisites), `docs/REPOSITORY_AUDIT.md`
(facts), `docs/plans/PHASE_00.md` (Phase 00 conventions, called "the plan" below).

Short names: **MASTER** is `MASTER_PROMPT.md`; 01 to 13 are the other documents of
`Fourward_Development_Pack_V5_3/`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **D-nnn** is an entry of
`development/autonomy/DECISIONS.md`; **PROBE** is the output of
`development/autonomy/evidence/00-technical-plan/plan_probe.gd`, logged in `COMMANDS.md` of the same folder;
**API** is `development/autonomy/evidence/00-technical-plan/api_checks.md`.

## 0. Register rules

- Assumptions are `A-nnn`, decisions are `TD-nnn`, technical risks are `TR-nn`. Numbers are never reused.
- Later tasks **append**. An entry is never rewritten or deleted: a change is a new entry that names the entry it
  supersedes, and the old entry only gains the note "superseded by ..." (plan section 7.3).
- A decision that changes `project.godot` names the exact key, value, position and the task that applies it.
- The numeric values of the pack stay data-driven tunables. No entry below changes a value, rule or scope of the
  pack. Where an entry adds something the pack leaves open, it says "proposed".
- Status values of decisions: **decided** (applies now), **proposed** (the named phase confirms it by measurement
  before relying on it), **pending** (waits for a named task).

## 1. Assumptions register

Status: every row is **verified** (the last column names the evidence) or **unverified** (nothing is built on it
as if it were known; the last column says who checks it). "Stored evidence" marks a verified row that rests on a
result file of an earlier task: this task read the file and did not repeat the measurement.

| ID | Assumption | Status | Evidence, or who verifies it |
|---|---|---|---|
| A-001 | The engine is Godot `4.8.stable.steam.6b1d9928d`, an editor build, pinned for the mission | verified | Audit section 2; PROBE line `PLAN_PROBE engine=4.8-stable (steam)`; D-013, D-024 |
| A-002 | GDScript is the only scripting language; no C#, no loaded extension | verified | Audit section 3.4 |
| A-003 | `project.godot` has ten settings; no main scene, no input action, no autoload, no window size | verified | Audit sections 5 and 6; file read in this task |
| A-004 | Jolt is the active 3D physics engine | verified | Audit section 3.2 |
| A-005 | Jolt gives identical results across runs and machines | **unverified** | KI-013. TD-004 does not rely on it |
| A-006 | `ENetMultiplayerPeer` and the generic `MultiplayerPeer` interface exist in this build | verified (presence only) | Audit section 3.3; API |
| A-007 | A local ENet connection works on this PC | **unverified** | KI-012; first loopback test in Phase 05 |
| A-008 | No Steam binding is installed and none can be obtained during the mission | verified | Audit section 3.5; KI-005 |
| A-009 | The reference PC is an Intel i7-8700K (12 logical cores), 32 GB class RAM, NVIDIA RTX 3080 Ti, Windows 10 build 19045, with a 2560x1440 display at 165 Hz; it is the only machine | verified: GPU and OS by the audit; CPU, RAM and display from stored evidence | Audit section 2; plan section 2.3; in `development/autonomy/evidence/PLAN-00/` the result files `probe_headless.json` (processor name, 12 logical cores, 34,289,475,584 bytes of physical memory) and `probe_rendered_d3d12_forward_plus_windowed.json` (screen 2560x1440 at 165.08 Hz) |
| A-010 | Headless runs are throttled to about 145 main-loop iterations per second | verified from stored evidence | Plan section 2.4; `development/autonomy/evidence/PLAN-00/probe_headless.json` (300 iterations with a mean of 6.90 ms, which is 144.9 per second) |
| A-011 | Rendered runs open a window from a worker session while the desktop is unlocked | verified for 2026-12-18 from stored evidence; it can stop being true at any time | Plan section 2.4; `development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_forward_plus_windowed.json` (a 1920x1080 window that could draw); KI-022. This task made no rendered run |
| A-012 | Exported builds can be produced with `tools/dev/export` and started with `tools/dev/run_build` | **unverified** by a worker | D-022 records an end-to-end check by the session that added the two wrappers; no worker has repeated it. First exercised by task `00-performance-baseline`. **Superseded by A-042** |
| A-013 | The GDScript warning levels are 0 = Ignore, 1 = Warn, 2 = Error | verified | PROBE line `HINT debug/gdscript/warnings/untyped_declaration ... hint_string=Ignore,Warn,Error` |
| A-014 | A warning raised to level 2 makes the script fail to compile and prints `SCRIPT ERROR: Parse Error: ... (Warning treated as error.)` | verified | PROBE lines between `CONTROL_ERROR_TEXT_BEGIN` and `_END`; `CONTROL ... level_2=false` |
| A-015 | Of the 50 warning-level settings, `new_script.gd` triggers only `unused_parameter` | verified | PROBE line `NEW_SCRIPT ... fails_when_this_warning_is_an_error=["unused_parameter"]` |
| A-016 | The six evidence scripts of earlier tasks and the four probe scripts of this task compile when `untyped_declaration` is an error (the fixture `untyped_fixture.gd` is untyped on purpose, TD-012) | verified | PROBE lines `OLD_SCRIPT ... compiles_with_untyped_error=true` (six lines); for this task's scripts the four lines `SCRIPT ... compiles_with_untyped_declaration_2=true` of `own_scripts_probe.gd` (`COMMANDS.md` section 8.3) |
| A-017 | An entry `"res://<folder>": 0` in `debug/gdscript/warnings/directory_rules` exempts that folder (0 = Exclude, 1 = Include) | verified | PROBE lines `HINT ...directory_rules ... Exclude,Include` and `DIRECTORY_RULES ...` |
| A-018 | The engine writes the new keys of TD-010 and TD-012 at the positions stated there | verified for `ProjectSettings.save_custom`; unverified for an editor save | PROBE block `SETTINGS_ORDER_BEGIN`; file `settings_order_probe.godot`. Task `00-executable-baseline` re-checks with `tools/dev/import` and `git diff`. **Superseded by A-035** |
| A-019 | In this single-precision build a GDScript `float` and `int` are 64-bit, while `Vector3` components are 32-bit | verified | PROBE line `NUMBERS scalar_float_keeps_16777217=true vector3_component_keeps_16777217=false int_2pow53_plus_1=9007199254740993` |
| A-020 | Two `RandomNumberGenerator` objects with the same `seed` give the same sequence in one process | verified | PROBE line `RNG seed=20261219 ... two_generators_equal=true` |
| A-021 | The same seed gives the same sequence in every run of the pinned engine | **unverified** | Phase 01 pins golden values in a test (the PROBE line gives the first four `randi` values for seed 20261219). **Superseded by A-046** |
| A-022 | The same build, seed and tick-indexed inputs give the same simulation state on one machine | **unverified** | Determinism tests from Phase 01 (TD-002, TD-004). **Superseded by A-048** |
| A-023 | Simulation results are bit-identical on different machines | **unverified and not required** | TD-004: the host is authoritative and clients reconcile |
| A-024 | The cost of one simulation tick for four racers in GDScript is small against the 8.33 ms frame | **unverified** | Indicative only: PROBE line `MICROBENCH ... usec_per_step=1.075185` (a toy loop in a headless editor build). Phase 01 measures the real simulation. **Superseded by A-049** |
| A-025 | 60 ticks per second gives an acceptable delay between input and visible response at 120 FPS | **unverified** | Phase 01 measurement (TD-002). **Superseded by A-052** |
| A-026 | With a 1920x1080 base and the existing stretch settings, a window opened without a size argument is 1920x1080, a 1920x1080 window shows a 1920x1080 canvas and a 1280x720 window shows it scaled by two thirds | **unverified** | Task `00-executable-baseline` (rendered boot run and capture). **Superseded by A-036** |
| A-027 | The editor import path for `.glb` files (import settings, LOD, materials, animation libraries) works | **unverified** | KI-014; the temporary rig of Phase 01 (TD-019). **Superseded by A-050** |
| A-028 | Scripted authoring can reach the approved quality for athletes, animation and card art | **unverified** | `docs/ART_ASSET_PLAN.md` section 1.6; judged on captures in phases 07 to 09 |
| A-029 | A folder with `.gdignore` is left out of an exported build | **unverified** | First export (task `00-performance-baseline`); Phase 10. **Superseded by A-043** |
| A-030 | The owner supplies no Steam binding, licensed font, music or voice recording during the mission | **unverified** (a planning assumption; it cannot be checked in advance) | KI-005, KI-008. The slice is planned as local-playtest-ready; an item that the owner does supply is taken up through a new entry |
| A-031 | An autoload can be used by name from every script of a `-s` run | **unverified** | Task `00-executable-baseline` records what it observes. TD-008 and TD-013 do not rely on it. **Superseded by A-037** |
| A-032 | The meaning of `gui/common/auto_focus_strategy=1` and the cost of `rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true` | **unverified** | KI-019: measured by tasks `00-renderer-selection` and `00-performance-baseline`; focus tested with the first menus. **The cost part is superseded by A-044** |
| A-033 | A class declared with `class_name` in a game folder can be used by name in a `-s` run (the test entry point) after the project has been imported | **unverified** | Task `00-executable-baseline` records what it observes (its definition asks for the `class_name` behaviour under `-s`). Fallback: suites load scripts by path. TD-013 and TD-018 name it. **Superseded by A-038** |
| A-034 | `OS.is_debug_build()` returns false in an exported release build | **unverified** (it returns true in the editor build: audit section 2) | The first task that runs an exported release build records it (TD-020). TD-014 relies on it for production builds only. **Superseded by A-045** |
| A-035 | Supersedes A-018. With the additions of TD-010, TD-012 and TD-021 in place, the engine writes `project.godot` exactly as the hand edit left it: every added key stands where the engine itself puts it | verified for `tools/dev/import` and for `ProjectSettings.save_custom`; **unverified** for a save from the editor's own window, which no worker can operate | **EB** section 5 (EB is `development/autonomy/evidence/00-executable-baseline/COMMANDS.md`): after `tools/dev/import`, `git diff -- project.godot` shows the seven added lines and nothing else; `settings_order_check.gd` prints `differing=0 identical=true` (883 bytes, equal hashes) |
| A-036 | Supersedes A-026. With the 1920x1080 base of TD-010 and the existing stretch settings: a window opened without a size argument is 1920x1080; a 1920x1080 window shows a 1920x1080 canvas at scale 1; a 1280x720 window shows the same 1920x1080 canvas scaled by two thirds | verified on the reference PC (2560x1440 display, A-009) with Forward+ on D3D12 on 2026-12-22; an ultrawide window is **unverified** | EB section 6: the `BOOT_OK` lines `root=1920x1080 canvas=1920x1080 canvas_scale=1.0000` (without a size argument and with `--resolution 1920x1080`) and `root=1280x720 canvas=1920x1080 canvas_scale=0.6667`; the captures `boot_1080p.png` and `boot_720p.png`, measured by `capture_check.gd`. Ultrawide: first checked with the HUD shell of Phase 01 (TR-14) |
| A-037 | Supersedes A-031. In a `-s` run an autoload is instantiated before `_initialize()` of the `-s` script runs, and a script that is loaded at run time can use it by name. The `-s` entry script itself **cannot**: it does not compile (`Compile Error: Identifier not found`, exit status 1), with or without an import | verified in a nested probe project (the game has no autoload, TD-008) | EB section 2 (2.1, 2.3 and the table of 2.6) |
| A-038 | Supersedes A-033. A class declared with `class_name` can be used by name in a `-s` run, in the entry script and in scripts loaded at run time, **only if it is in the class cache that `tools/dev/import` writes**. A `-s` run never rescans the project: a class added after the last import is unknown (`Parse Error: Identifier ... not declared`), and its script loaded by path compiles only if it does not use its own global name in an expression. `--import` reports no parse error of a script; only loading the script does | verified in the nested probe projects; for the game itself by every run of `tests/run_all.gd`, whose suites use `UserArgs` by name | EB sections 2.1 to 2.6 and 4.1. Consequences: TD-022 items 1 and 2 |
| A-039 | A coroutine that waits on a signal holds no reference to its `RefCounted` object: when the last reference is dropped the object is freed at once, the coroutine never resumes, and the engine logs nothing | verified | EB section 3.2: `coroutine_release_probe.gd` prints `B_dropped_frame freed=true resumed=false`, `C_dropped_timer freed=true resumed=false` and `engine_errors_logged=0`; EB section 8.1 (the self-test that found it). The test runner therefore keeps the suite object of a finished test until its suite is over (TD-022 item 3) |
| A-040 | `ViewportTexture.get_size()` of the root viewport is **not** its pixel size while the canvas is stretched: it gave 854x480 for a 1280x720 window whose saved image is 1280x720, and 3x3 for the 64x64 window of a headless run (both equal the window size times the stretch scale, rounded up). The pixel size of a capture is read from the saved `Image` | verified for the three observed cases; the rule in brackets is an inference from them | EB section 6.2 (the first version of the `BOOT_OK` line printed this value as `viewport=`) and 6.3 (`capture_size=` from the image). It matters for the capture fixtures of TD-014 and for the size that a benchmark records (plan section 7.4) |
| A-041 | One half of the reference frame budget of 09 is enough for everything that the greybox benchmark corridor does not contain. Of the 8.33 ms per frame, **4.165 ms are reserved** for four animated athletes, gameplay simulation, UI, audio, card effects and networking; the scenery of a corridor may use the other 4.165 ms (the "unreserved share"), judged on the warm-run median of the p99 frame time (plan section 7.6). The share was fixed on 2026-12-23 before the density sweep of task `00-performance-baseline` was started, with the results of `00-renderer-selection` known | **unverified** (a planning assumption: none of the six items exists yet, so none of them has been measured) | Recorded by task `00-performance-baseline`: `docs/PERFORMANCE_BUDGETS.md` section 4; `development/autonomy/evidence/00-performance-baseline/COMMANDS.md` section 2. Phase 01 measures the simulation, the placeholder racer and the HUD shell on its representative corridor and confirms or changes the share through a new entry; phases 05, 07 and 09 add networking, athletes and card effects. A change of the share is a new entry, and it changes a budget only through a new derivation by the same method, never to pass a gate. **Superseded by A-053** |
| A-042 | Supersedes A-012. An exported release build of this project can be produced with the engine command `tools/dev/godot --headless --export-release "Windows Desktop" builds/<name>.exe` and started with `tools/dev/run_build`. A release template refuses a scene path on its command line; an `override.cfg` beside the executable selects the scene to start | verified for the engine export command and for `tools/dev/run_build` (36 starts with exit status 0: the main scene once and 35 benchmark runs); **unverified** for the wrapper `tools/dev/export`, whose call was denied to task `00-performance-baseline` by the permission rules of its session (KI-030) | **PB** sections 4.1 to 4.3, 8 and 14 (PB is `development/autonomy/evidence/00-performance-baseline/COMMANDS.md`); `export_attempt.log` of that folder; TD-027 |
| A-043 | Supersedes A-029. A folder with `.gdignore` is left out of an exported build: the pack of the `Windows Desktop` preset stores no file of `development/`, `Fourward_Development_Pack_V5_3/`, `scripts/benchmark/tools/` or `builds/`. A folder without one is stored, `tests/` included (KI-031) | verified for this preset and this export | The list of stored files in `export_attempt.log`; PB section 4.1 |
| A-044 | Supersedes the cost part of A-032. `rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true` changes the picture of the greybox corridor (with the setting off about one pixel in seven of a 1920x1080 capture differs, most of them by one to seven steps of 255), and its cost on the `high` profile is not distinguishable from the drift between blocks of one configuration (0.02 to 0.06 ms of mean render GPU time) at render scale 1.0 and at 2.0 | verified on the exported release build for the greybox corridor and the `high` profile; **unverified** with production materials, on other profiles and on the editor binary. The meaning of `gui/common/auto_focus_strategy=1` stays **unverified** (A-032) | `docs/PERFORMANCE_REPORT.md` entry 1 section 11.5; PB sections 14 and 16; KI-019. The focus behaviour is examined with the first menus |
| A-045 | Supersedes A-034. `OS.is_debug_build()` returns false in an exported release build and true in the editor binary | verified | The 35 result files of the exported build record `context.is_debug_build` false and `context.engine_build_type` `release`; the 78 files of the editor binary record true and `debug` (table T1 of `tables.md` in the PB folder, written by `check_runs.gd` from the files) |
| A-046 | Supersedes A-021. A `RandomNumberGenerator` whose `seed` is set explicitly gives the same sequence in every run of the pinned engine, and a stored `state` continues it. For seed 20261219 the first four `randi` values and the `state` after them equal the PROBE line, which another process printed on 2026-12-22; the values of `randf`, `randi_range` and `randf_range` that follow, the seeds that `RandomStreams.derive_seed` gives for fixed inputs and the first draws of a derived stream are pinned as well | verified for the pinned engine `4.8.stable.steam.6b1d9928d` on the reference PC, in separate processes on two days; **unverified** for any other engine version, build or machine: the test exists to detect such a change | The golden-value test `tests/core/test_random_streams.gd` (`test_a_seeded_generator_gives_the_pinned_values`, `test_a_stored_state_continues_the_sequence`, `test_the_stream_derivation_gives_the_pinned_seeds`, `test_a_derived_stream_gives_the_pinned_values`); `development/autonomy/evidence/01-sim-core-movement/COMMANDS.md`. A pinned value that fails is never re-pinned without a new entry here (TD-029 item 6) |
| A-047 | `PackedByteArray.encode_s32`, `encode_s64` and `encode_double` write little-endian, `decode_*` returns what was written, and a `float` keeps its exact bit pattern through both (1.0 is the bytes `000000000000f03f`; 0.0 and -0.0 differ). The canonical bytes of TD-029 rest on this. Found on the way: a literal `-0.0` beside `0.0` in one function is stored as `0.0` (a test that needs negative zero computes it at run time); `"".contains("")` is false; `PackedByteArray.get_string_from_utf8` prints lines "Unicode parsing error ..." for malformed bytes (44 lines for the 19 malformed sequences of the suite) and puts U+FFFD in their place, and the test harness does not count such a line as an engine error; for a NUL byte and for a byte order mark at the start it printed nothing (seen once, with the check of `CanonicalReader.read_string` switched off; the reader therefore checks the bytes itself, TD-029 item 1) | verified for the pinned engine on the reference PC; **unverified** on another platform (no other machine exists, KI-003). The offline API reference describes none of this (KI-025) | `tests/core/test_canonical_bytes.gd` (`test_the_layout_is_fixed_width_and_little_endian`, `test_the_bit_pattern_of_a_float_is_kept`, `test_every_value_comes_back_as_written`, `test_a_text_that_no_writer_could_have_written_fails_without_an_engine_error`); `tests/data/default_table.gd` (`group_matches`); the run with the check switched off is in `development/autonomy/evidence/01-sim-core-movement/COMMANDS.md` (session 4) |
| A-048 | Supersedes A-022. The same build, race set-up and tick-indexed inputs give the same race state on one machine. The state hash after every 60th tick and at the end of a race of four racers on the greybox course, and at the finish of each of the 14 recorded input scripts, equals a value pinned per tick rate; a snapshot restored into a fresh `RaceSimulation` and replayed for 30 ticks gives the hash and the events of every replayed tick | verified for the pinned engine `4.8.stable.steam.6b1d9928d` (editor binary, headless) on the reference PC, inside one process and from process to process (the pins were printed by one process and are met by every later run; the ten-finish command gave the same ten lines in two processes); **unverified** in an exported build, for another engine version or build, and on another machine or processor (no other machine exists, KI-003): equal results on two machines are a question of Phase 05 | `tests/race/test_race_determinism.gd`, `tests/race/test_recorded_scripts.gd`; `finish_runs.jsonl` and `step_cost.log` (814 replays, none wrong) in `development/autonomy/evidence/01-race-simulation/`, `COMMANDS.md` sections 4.5, 4.7, 5.2 and 5.5 there; TD-034. A pinned value that fails is never re-pinned without a new entry here (TD-029 item 6) |
| A-049 | Supersedes A-024. One step of `RaceSimulation` for four racers on the greybox course costs about 0.07 ms (medians of five runs between 65.5 and 71.1 µs; one racer 21.0 and 21.2 µs), at 60 and at 120 ticks per second alike: 0.4 % of the tick interval at 60 ticks per second and 0.8 % of an 8.33 ms frame. A `restore` followed by a replay of 30 ticks costs 0.70 ms for one racer and 2.3 ms for four in the median, and at most 1.1 ms and 4.3 ms | measured as **headless editor-binary numbers, not frame times** (the editor binary in its debug build, nothing drawn, no frame made); **unverified** as a share of a rendered frame and in an exported build. The simulation of Phase 01 has no FLOW, no AI look-ahead and one course | `step_cost.log` in `development/autonomy/evidence/01-race-simulation/` (`COMMANDS.md` section 5.5 there), written by `tests/race/step_cost.gd`; TD-034. TR-03 stays open for the replay of a client and for the AI. **Superseded by A-051** |
| A-050 | Supersedes A-027. The editor import of a `.glb` file that a Blender script wrote gives what the game needs from a skinned, animated figure. `tools/dev/import` imports it as a `PackedScene` with exit code 0 and no error line: a `Skeleton3D` with the bones and parents of the file, a skinned `ArrayMesh` with one surface per material and the materials as embedded `StandardMaterial3D` resources with their names, and an `AnimationPlayer` with one library (`""`) that holds every clip of the file with its length. With `animation/remove_immutable_tracks=true` the tracks that never change are dropped. glTF has no loop flag: every clip comes in with `loop_mode` 0, and `settings/loop_mode` under `_subresources` of the `.import` file sets it. An edited `.import` file triggers a re-import of its source, and the editor then rewrites the file with every default of each animation subresource (KI-053). The import does not change the `.glb` | verified for the pinned engine on the reference PC, for one file without textures, with LODs switched off and with the materials kept in the scene; **unverified** for textures inside a `.glb`, for LODs and shadow meshes of a skinned mesh, for extracted materials and for the `opengl3_angle` driver (KI-055) | `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` sections 3.3 to 3.5 (two imports and three probe runs of `import_probe.gd`); `tests/racers/test_placeholder_racer_asset.gd`; TD-039; KI-014 (resolved) |
| A-051 | Supersedes A-049 (which superseded A-024). Inside rendered frames of the exported release build (the greybox race drawn at 1920x1080, VSync off, frame cap 120), one step of `RaceSimulation` for four racers on the greybox course costs 74 µs in the median (p99 142 µs, max 219 µs) at 60 ticks per second and 72 µs (131 µs, 261 µs) at 120: 0.44 % and 0.86 % of an 8.33 ms frame in the median (0.5 and 1 step per frame), at most 1.3 % and 3.1 %. A `restore` followed by a replay of 30 ticks for four racers costs 1.56 ms and 1.53 ms in the median (p99 2.52 ms and 2.06 ms, max 4.38 ms and 3.74 ms): 18.7 % and 18.4 % of the frame in the median, at most 52.5 % and 44.9 %. All 2 971 replays per rate gave the hash of the original race (3 000 timed frames per rate) | measured on the exported release build on the reference PC for the simulation of Phase 01 (no FLOW, no AI look-ahead, one course); **unverified** on another machine (KI-003) and for the content of later phases. The headless editor numbers of A-049 stay as they were measured | TD-041 item 3; `export_60tps_cost.json` and `export_120tps_cost.json` in `development/autonomy/evidence/01-input-latency-tick-rate/latency/`, `COMMANDS.md` section 8.5 there. TR-03 stays open for the replay of a client and for the AI |
| A-052 | Supersedes A-025. At 60 ticks per second the engine-internal delay from `Input.parse_input_event` to the end of drawing of the first frame that shows the response is within L3 of `docs/plans/PHASE_01.md` section 4.2 at 120 FPS: on the exported release build at 1920x1080, VSync off, frame cap 120, the p99 was 25.573 and 17.821 ms in two runs of 300 seeded presses each (both pooled: 25.342 ms over 600 presses; target 33.3 ms), with no allowance, because the presses were injected from a thread and spread over the frame phase | verified on the reference PC for the engine-internal path from the injected event to the end of drawing, with the greybox race and the placeholder racer; **unverified**: device, operating system and display latency and how the response feels to a person (KI-007), another machine (KI-003) and the content of later phases | TD-041; `development/autonomy/evidence/01-input-latency-tick-rate/latency/INDEX.md` with `export_60tps_cap120.json` and `export_60tps_cap120_r2.json`; `COMMANDS.md` sections 2, 6 and 8 there |
| A-053 | Supersedes A-041. The reserved share of the frame rests on measured cost. On the representative stress corridor, the reserved items that Phase 01 has (four placeholder racers on a temporary rig, the race simulation of four racers at 60 ticks per second, the HUD shell, capped effects of 10 emitters and 376 particles) cost **0.962 ms** of the warm-run median p99 frame time: the median p99 of `baseline` (all of it, 2.562 ms) minus that of `layers_5_train` (all scenery, no reserved item, 1.600 ms); the bound from the spreads is 1.011 ms and the cost in mean frame time 0.5103 ms. One by one (differences of consecutive layer medians): racers +0.398 ms, simulation +0.002 ms, HUD shell +0.431 ms, effects +0.131 ms. The cost is below the 4.165 ms that A-041 reserves, so **the reserved share of one half of the 8.33 ms frame is confirmed: 4.165 ms reserved, 4.165 ms unreserved**, by the rule R6 written before the runs. The share is not lowered: audio, card effects, networking and the final athletes do not exist, and the 3.203 ms that the measured items leave stay their planning reserve. The frame-time targets of 09 are unchanged | **verified** for the measured part: exported release build, reference PC, the stress corridor with its placeholder content at 1920x1080 on the `high` profile; **unverified** for the remaining 3.203 ms (audio, card effects, networking, final athletes), on any other machine (KI-003, KI-004) and for the content of later phases | `docs/PERFORMANCE_REPORT.md` entry 2 section 5; `docs/PERFORMANCE_BUDGETS.md` section 8.2; `development/autonomy/evidence/01-performance-baseline/COMMANDS.md` sections 2 (R6) and 6 (`DECISION R6 cost_ms=0.962 bound_ms=1.011 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed`) and `tables.md` there, written by `check_runs.gd` from the result files in `bench/` (`INDEX.md`). Phases 05, 07 and 09 measure networking, athletes and card effects; a change of the share is a new entry that rests on measured cost, and it changes a budget only through a new derivation by the method of `docs/PERFORMANCE_BUDGETS.md` section 6, never to pass a gate |

The share of the frame budget reserved for what the stress corridor does not contain is an assumption that task
`00-performance-baseline` appends here (plan section 7.6). It is A-041.
Task `01-performance-baseline` measured the cost of the reserved items that exist on the stress corridor and
confirmed the share in A-053, which supersedes A-041 (2026-12-25).

## 2. Decision register

Each entry has: context, decision, alternatives considered, consequences, status, evidence or specification link.

### TD-001 Simulation and presentation are separate layers

- **Context.** MASTER section 15 ("Separate simulation from visual dressing"), 09 ("graphics quality must not
  alter collision, input windows, Flow rewards ... or scoring"), 04 (host authority, prediction, reconciliation),
  `CLAUDE.md` (deterministic, tick-based simulation interfaces).
- **Decision.** All gameplay rules live in a **simulation layer** of plain typed GDScript objects (`RefCounted`
  and `Resource` classes). The simulation uses no scene-tree node, no `Input`, no rendering, audio or physics
  server, no clock and no unseeded randomness. It is advanced only by an explicit step call (TD-002). The
  **presentation layer** (nodes, camera, animation, effects, UI, audio, commentary) reads simulation state and
  confirmed events and never writes simulation state. Layer rules are in `docs/ARCHITECTURE.md` section 3.
- **Alternatives.** Gameplay inside scene nodes (`CharacterBody3D`, areas, animation callbacks): rejected, it ties
  rules to frame order, rendering and one live scene, and cannot be re-simulated for reconciliation or run for
  many seeds headless. A separate process for the host: rejected, out of scope (no dedicated servers, MASTER 17).
- **Consequences.** Every racer is simulated on the host whatever any camera shows (09). Tests step the simulation
  directly (A-010). Presentation needs an interpolation step (TD-002). An architecture test scans the simulation
  folders for forbidden identifiers (TD-013).
- **Status.** Decided; implemented from Phase 01.
- **Links.** MASTER 15; 01 "Implementation contracts"; 04 "Authority and replication"; 09 "Track residency and
  multiplayer".

### TD-002 Fixed-tick simulation, tick-indexed inputs and ids; proposed rate 60 ticks per second

_Note added by task `01-input-latency-tick-rate` on 2026-12-24 (section 0). The text of this entry is
unchanged. **Item 7 is done: TD-041 confirms or changes the rate by measurement**, with the delay from
input to the first visible response, the step and replay cost inside rendered frames of an exported release
build and the effect of the rounding of item 5._

- **Context.** 04: "Begin with 60 Hz physics, 30–60 Hz input and 20–30 Hz snapshots, profile and adjust"; MASTER
  16: "define tick-based action IDs and input/state interfaces at movement stage"; the reference target is 120 FPS
  (8.33 ms). The engine default physics rate is 60 (PROBE line `ENGINE physics_ticks_per_second=60`).
- **Decision.**
  1. The simulation advances in whole ticks. The tick number is an integer that starts at 0 in every race. No
     simulation state stores wall-clock time.
  2. **Proposed rate: 60 ticks per second**, held as data (`SimulationConfig.ticks_per_second`), not as a project
     setting. `physics/common/physics_ticks_per_second` is **not** changed; nothing is added to `project.godot`
     for the tick rate in Phase 00.
  3. A driver in the presentation layer owns an accumulator, converts frame time into whole ticks and calls the
     step function. The engine's physics loop is not the simulation clock. The number of ticks run in one frame is
     capped (proposed 4); a longer stall slows the race locally instead of freezing the frame.
  4. **Relation to 120 FPS.** At 60 ticks per second about two frames are rendered per tick. The presentation
     keeps the last two tick states and draws every racer and the camera at an interpolated position, so motion is
     smooth at any frame rate. The cost is up to one tick (16.7 ms) of visual delay. The frame that carries a tick
     must still fit in 8.33 ms, so the step cost is measured from Phase 01 on (A-024).
  5. Durations are authored in seconds exactly as the pack gives them and converted once, at race set-up, to whole
     ticks: nearest tick, at least one. At 60 ticks per second every starting value of 01 is a whole number of
     ticks except the lane change (0.16 s = 9.6 ticks, becomes 10) and the coyote time (0.08 s = 4.8 ticks,
     becomes 5); at 120 they are 19.2 and 9.6. The data keeps the pack value; the debug display shows the
     effective ticks.
  6. Input is a tick-indexed `InputFrame` per racer. Skill rewards carry the stable id `(race, racer, opportunity,
     action)` of 01; requests carry match id, race id and phase epoch (04); confirmed events carry a host-assigned
     event id (07). Proposed signatures: `docs/ARCHITECTURE.md` section 4.
  7. **Phase 01 confirms the rate by measurement** before Phase 02 builds on it: delay from input to state change
     and to first visible response, step cost for four racers, cost of replaying a prediction window, and the
     effect of the rounding of item 5. 120 ticks per second is the recorded alternative. The confirmation or the
     change is appended here as a new entry.
- **Alternatives.** The engine physics callback as the clock: rejected, it ties the rate to a project setting,
  cannot be nudged for network clock alignment and is unavailable to directly stepped tests. A variable time
  step: rejected, not reproducible. 120 ticks per second from the start: not chosen because 04 names 60 as the
  starting point and it doubles input and replay volume; it stays the alternative of item 7. 30 ticks per second:
  rejected, the 0.15 s and 0.16 s windows of 01 would be 4 to 5 ticks wide.
- **Consequences.** A 75 s race is 4,500 ticks; the 110 s hard limit of 04 is 6,600. Snapshot and input rates are
  whole divisors of the tick rate. Tests, pinned reference runs and the re-simulation on a client are driven by
  input scripts indexed by tick. This decision plans no replay feature for players.
- **Status.** Structure decided; **the rate is proposed** until Phase 01 confirms it.
- **Links.** 04 "Authority and replication"; 01 "Baseline movement"; MASTER 16; PROBE; API.

### TD-003 Seeded randomness

- **Context.** `CLAUDE.md`: "seed all randomness"; 03: "Never rely on unverified floating random calls on
  different clients"; 02: offer seed "separate from track seed".
- **Decision.** Simulation and generation code draws random numbers only from `RandomNumberGenerator` objects
  whose `seed` is set explicitly and whose `state` can be stored. Each purpose has its own stream derived from the
  match seed, the race index and a stream name by a project-owned, tested integer hash: course manifest, hazard
  variants, module offers, AI. The global functions `randi`, `randf`, `randomize` and their relatives are not used
  in simulation, generation or tests. Presentation-only variation uses its own seeded stream and never feeds the
  simulation. Benchmarks and captures record their seed.
- **Alternatives.** One shared generator: rejected, any extra draw would shift every later result. Engine hash
  functions for seed derivation: rejected, their stability is not documented offline (KI-025).
- **Consequences.** A manifest or an offer can be reproduced from `(match seed, race index)` alone. A test pins
  golden values so that an engine change is detected (A-021).
- **Status.** Decided; implemented from Phase 01 (generation from Phase 04).
- **Links.** 02 "Offers and validation"; 03 "Segment data and assembly"; PROBE line `RNG`; API.

### TD-004 Authoritative movement and collision; the role of Jolt

- **Context.** 01: "lane change sweeps physical collision, never teleports through hazards", "host checks actual
  swept clearance", "Track local coordinates along centreline"; 03: "conservative swept tests", reachability
  simulation for many seeds; 04: prediction and reconciliation; MASTER 9: "Ragdoll cosmetic; gameplay recovery
  deterministic". Jolt is the project's 3D physics engine; its determinism is unverified (A-005), and a physics
  server cannot be stepped by a script, re-run for a past tick, or run faster than real time in a headless test.
- **Decision.**
  1. Authoritative movement is a **project-owned kinematic integrator in track-local coordinates** (TD-005):
     automatic forward motion, lane changes with start, target, progress and completion, jump, slide, grind and
     recovery states, all in scalar 64-bit arithmetic (A-019).
  2. Authoritative collision is a **swept test of the racer's track-local volume against authored collision
     proxies**: boxes in track-local space with tags (blocks, low, overhead, breakable, phase-compatible) and, for
     moving hazards, a motion schedule that is a pure function of the race tick. The sweep covers the whole
     movement of one tick, so no speed up to the supported cap tunnels through a proxy.
  3. The proxies are data of the segment (03 `TrackSegmentDefinition`). The same data draws the debug collision
     display, and a test compares each proxy with the bounds of its visual mesh.
  4. **Jolt is not the gameplay authority.** `physics/3d/physics_engine` stays `"Jolt Physics"`. Jolt serves the
     presentation only: camera collision avoidance, cosmetic ragdolls and debris, and optional scene colliders of
     tier A geometry for those uses. No gameplay result may depend on a Jolt query.
  5. **Determinism contract.** The same build, seed and inputs give the same state hash on one machine; tests
     assert it from Phase 01 (A-022). Equality across machines is neither assumed nor required (A-023): the host
     is authoritative, clients predict and reconcile to host snapshots.
  6. Phase 01 confirms the approach on the first greybox course: step cost, replay cost, and a cross-check of the
     sweep against hand-computed cases at base speed and at the speed cap.
- **Alternatives.** `CharacterBody3D` in the Jolt world as the authority: rejected for the reasons in the context
  (KI-013; no direct stepping; no re-simulation; seed sweeps in real time). Jolt shape queries from a custom
  integrator: rejected, the queries see only the current scene and need a synchronised physics space. Fixed-point
  arithmetic for cross-machine equality: rejected as unnecessary under host authority.
- **Consequences.** Collision code is the project's own and needs thorough tests (TR-01). Curves, ramps and
  branches are data of the route, not physics shapes. AI look-ahead, client replay and the seed validation of
  Phase 04 reuse the same step function. The static collision of the Phase 00 stress corridor measures the cost
  of the presentation colliders of item 4.
- **Status.** Decided; Phase 01 confirms item 6.
- **Links.** 01 "Baseline movement", "Perfect actions"; 03 "Segment data and assembly", "Hazard readability";
  04; 09 tier A; KI-013; audit risk A-9; API (the 3D physics server has no step method that a script can call).

### TD-005 Track-local coordinates and progress along race stages

- **Context.** MASTER 8: "use progress along equivalent race stages, not raw world Z/distance"; 03 "Progress and
  finish".
- **Decision.** A racer's position is `(route_id, s, lateral, height)`: the route it is on (main line or a
  branch), the distance in metres along that route's centreline, the offset in metres from the centreline, and
  the height above the route surface. World transforms are derived from it for presentation only. A course is a
  sequence of **stages** separated by checkpoint gates that span every legitimate branch. Ranking uses, in order:
  stage index; progress inside the stage, which is the route-local distance mapped monotonically onto the interval
  between the stage's shared start and end anchors; then a deterministic tie-breaker (earlier tick of entering
  the stage, then racer slot). Checkpoints must be crossed in order. The finish is the validated crossing of the
  finish gate, with the crossing fraction inside the tick; live rank is an estimate, the finish order is
  authoritative. Recovery places a racer at or behind its last valid progress, never beyond the next checkpoint.
- **Alternatives.** World distance or world Z: forbidden by MASTER 8. Elapsed time as progress: rejected, it is
  not comparable across branches.
- **Consequences.** Branch lengths need mapping tests so that ranks do not jump at a merge (03). Slipstream,
  offscreen indicators and the HUD progress graphic read the same coordinates.
- **Status.** Decided; implemented in Phase 01 (single route), Phase 03 (branches), Phase 04 (generated courses).
- **Links.** 03 "Progress and finish"; 01 "Slipstream / overtaking"; 08 section 5 (progress graphic).

### TD-006 Host-authoritative networking seam and transport interface

- **Context.** MASTER 3: host-authoritative multiplayer, "development local networking independent of Steam"; 04:
  "an ENet loopback/LAN development transport behind the same interface"; audit section 3.3 (ENet classes exist)
  and 3.5 (no Steam binding).
- **Decision.**
  1. The host runs the authoritative simulation and the match state machine of 04. Clients send tick-indexed
     inputs and requests, never positions or reward claims; they predict their own racer, replay from the last
     confirmed tick on a correction (bounded replay window, proposed 30 ticks) and interpolate remote racers.
  2. Messages are explicit, versioned binary records with bounds checks. Gameplay state does not use the engine's
     high-level replication nodes or remote calls.
  3. All traffic passes through one interface, `NetTransport` (proposed signature in `docs/ARCHITECTURE.md`
     section 4), with three channels: reliable ordered control, unreliable inputs, unreliable snapshots.
  4. Implementations: `LoopbackTransport` (in memory, deterministic, with simulated delay, loss and jitter; used
     by tests and by solo play); `EnetTransport` (**the development transport**, an `ENetMultiplayerPeer` driven
     through the generic `MultiplayerPeer` and `PacketPeer` interface with manual `poll`).
  5. **Steam adapter: status BLOCKED, external prerequisite.** No binding is installed, so no Steam interface is
     described. The seam is the `NetTransport` interface and a separate `SteamService` boundary for lobby and
     identity; both are filled in only when the owner supplies a binding that matches the pinned engine (KI-005).
     Offline and LAN play never depend on Steam.
  6. Solo play is a host with no remote peer, on the same code path.
  7. The rates of 04 (input 30 to 60 Hz, snapshots 20 to 30 Hz) are tunables in data.
- **Alternatives.** The engine's remote calls with spawner and synchroniser nodes: rejected for gameplay state,
  they do not carry tick-indexed snapshots or support replay, and they would tie the simulation to nodes. Direct
  use of ENet classes everywhere: rejected, it would leave no seam for Steam or for deterministic tests.
- **Consequences.** Latency tests at 0, 50, 100 and 150 ms round trip (04) run headless and deterministically on
  the loopback transport. Real sockets are still needed for the gate of Phase 05 (A-007, KI-024).
- **Status.** Decided as a seam; implemented in Phase 05. The input and event interfaces exist from Phase 01.
- **Links.** 04 in full; MASTER 3, 15; KI-005, KI-012, KI-024; API.

### TD-007 Tunables are typed Resources

- **Context.** MASTER 2: "All numeric values are starting tunables ... Make them data-driven"; 01 names
  `MovementConfig` and `FlowConfig`; 02 "Card data contract".
- **Decision.** Every tunable is an `@export` field of a typed `Resource` class, stored as a text resource under
  `resources/`. Simulation code contains no gameplay number. The pack's starting values are the data defaults; a
  test compares them with a table that cites the pack clause. At race set-up the simulation takes an immutable
  copy of the values converted to ticks (TD-002); a hash of the tunables is part of the join handshake, so host
  and clients cannot race with different data.
- **Alternatives.** Constants in code, or one untyped dictionary or JSON file: rejected (no types, no editor
  support, no per-field validation).
- **Consequences.** A balance change is a data diff. Card effects are composed from effect resources and derived
  stats are recomputed from baseline plus the validated card set (02).
- **Status.** Decided; from Phase 01.
- **Links.** MASTER 2, 15; 01; 02; 06.

### TD-008 Autoload policy

- **Context.** MASTER 15: "Prefer explicit state and typed resources over giant scripts/autoloads". The project
  has no autoload (A-003).
- **Decision.** **No autoload is added in Phase 00.** The default for the whole project is zero autoloads: the
  main scene is an application shell that owns the long-lived services as child nodes, hands a typed context
  object to the screens it instantiates, and changes screens by swapping its children (never by
  `SceneTree.change_scene_to_file`, which would discard the shell). An autoload may be added only by a `TD` entry
  that names it and its reason. An autoload never holds match, race or simulation state, and neither the
  simulation layer nor any test refers to an autoload.
- **Alternatives.** One autoload per manager of MASTER 15: rejected, it creates hidden global state and makes the
  simulation untestable in isolation.
- **Consequences.** Services are created explicitly in tests. The boot scene of task `00-executable-baseline`
  needs no autoload.
- **Status.** Decided.
- **Links.** MASTER 15; A-031.

### TD-009 UI theme approach

- **Context.** 08 section 3: "Create a reusable Godot Theme and custom Control components instead of default grey
  buttons"; `docs/ART_ASSET_PLAN.md` section 8.
- **Decision.** One `Theme` resource holds the shared visual language (the starting palette of 08 section 3, type
  scales, `StyleBoxFlat` panels whose `skew` gives the slanted shapes, the states of 08 section 3). Screen-specific
  shapes are custom `Control` components that read the theme. Layouts use anchors and containers on the base of
  TD-010. Text comes from translation keys. UI nodes bind to view-model objects that are updated from confirmed
  state and events; they are not rebuilt every frame (09). Fonts follow `docs/ART_ASSET_PLAN.md` section 8.2. The
  theme skeleton is created in Phase 01 with the HUD shell; making it the project-wide default through
  `gui/theme/custom` is **proposed** for that phase and would be an additive setting with its own entry. Phase 00
  adds no theme and no theme setting; the boot scene is an engineering placeholder.
- **Alternatives.** Per-screen styling, or images of the references as panels: rejected by 08 section 3 and MASTER
  1B.
- **Consequences.** The look changes in one place and reaches every screen; a font that the owner supplies later is
  taken up there. One base layout is scaled, so every screen needs captures at 1280x720, 1920x1080 and an ultrawide
  size (TR-14). A screen can be tested headless through its view model; how it looks is judged on captures only.
- **Status.** Decided; implemented from Phase 01 (skeleton) to Phase 09 (final).
- **Links.** 08 sections 3 and 5; 09; `docs/VISUAL_REFERENCE_MAP.md` section 6.1.

### TD-010 Base UI resolution 1920x1080 (addition to `project.godot`)

- **Context.** 08 section 3: "Implement base 1920×1080 layout with Godot anchors/containers and scalable
  typography; test 1280×720, 1920×1080 and ultrawide." The project has stretch mode `canvas_items` and aspect
  `expand` but no window size, so the 2D base is the engine default 1152x648 (KI-015).
- **Decision.** Two keys are **added** to `project.godot` by task `00-executable-baseline`:
  `display/window/size/viewport_width=1920` and `display/window/size/viewport_height=1080`. In the file they are
  the lines `window/size/viewport_width=1920` and `window/size/viewport_height=1080` in section `[display]`,
  inserted in this order directly before the existing line `window/stretch/mode="canvas_items"` (A-018). The two
  stretch lines stay unchanged. `display/window/size/window_width_override` and `window_height_override` are not
  set. A test in `tests/project/` asserts the two values.
- **Alternatives.** Keep 1152x648 and scale the theme: rejected, the measures of 08 (32 px margin, 8/16/24
  rhythm) are given at 1080p. Set `Window.content_scale_size` from a script: rejected, a scene started on its own
  by a capture command would not have it.
- **Consequences.** Expected, and checked by task `00-executable-baseline` (A-026): without a `--resolution`
  argument the window opens at 1920x1080. The benchmark conditions of plan section 7.4 are unchanged: they request
  1920x1080 explicitly and record the size reached. With stretch mode `canvas_items` the 3D view is rendered at the
  size of the window, not of the base (plan sections 2.1 and 2.4: a 1920x1080 window had a root viewport of
  1920x1080 while its 2D base was 1152x648). Window mode and resolution of the shipped game are user settings of
  Phase 10.
- **Status.** Decided; applied by task `00-executable-baseline`; A-026 is checked there.
- **Links.** 08 section 3; KI-015; audit section 5 and risk A-8; PROBE block `SETTINGS_ORDER`; API.

### TD-011 Performance architecture (09)

- **Context.** MASTER 1C; 09 in full.
- **Decision.**
  1. **Three tiers as data.** Every segment part and asset is classified A (playable corridor), B (near scenery)
     or C (distant scenery). Tier B and C content carries no gameplay collider, script, AI or replication; a test
     checks the classification of each segment scene.
  2. **Instancing.** Repeated parts use `MultiMesh` groups that are chunked per segment, never one group for the
     city; crowd density scales with `visible_instance_count`; scenery clusters use mesh LOD and the visibility
     range of `GeometryInstance3D` (`visibility_range_begin`, `visibility_range_end`).
  3. **Residency.** The authoritative course (manifest, proxies, schedules, checkpoints) is small data and is
     always complete on the host and on every client. Only presentation is windowed: segments from behind the
     local camera to 4 to 6 s ahead at the speed cap (09's starting target), extended by line of sight, loaded in
     the background with `ResourceLoader.load_threaded_request` and warmed before they become visible. Whether the
     short first circuit is preloaded whole instead is chosen from measurements (09), not here.
  4. **Quality profiles.** High, medium and low are `Resource` data that list exactly which viewport, environment
     and effect settings they change. A profile cannot reach the simulation (TD-001), so it cannot change
     collision, timing windows, rewards or hazard telegraphs. Profiles are provisional until measured.
  5. **Budgets and gates.** Frame-time targets are those of 09, unmodified. Scene budgets are measured, never
     chosen (plan section 7.6), and are never relaxed to pass a gate. Every phase repeats the benchmark on its own
     content, on the editor runtime and on an exported build (A-012).
  6. Effects are capped and pooled; decorative trains, crowds and drones are local animation without simulation.
- **Alternatives.** A streamed open city, live crowd agents, real-time global illumination as a baseline:
  excluded by 09.
- **Consequences.** Every segment scene and asset carries its tier from the first greybox on, so a benchmark can
  compare the layers one by one (09 gate process step 2). Course data and visuals have separate lifetimes: a client
  may show less than the host simulates, and nothing that a racer still needs is unloaded on the host (09). Content
  is added in batches with a benchmark after each one; a batch that breaches a budget is fixed before the next, or
  the performance gate is recorded as blocked. Profiles and numbers stay provisional until they are measured.
- **Status.** Decided as architecture; numbers pending tasks `00-benchmark-harness` to `00-performance-baseline`
  and Phase 01.
- **Links.** 09; 03 "Mandatory scenery strategy"; 08 "Performance-compatible art contract";
  `docs/ART_ASSET_PLAN.md` sections 1.5 and 4; plan sections 7.4 and 7.6; API.

### TD-012 Typed GDScript enforcement (addition to `project.godot`)

- **Context.** MASTER 2: "Prefer typed GDScript"; `CLAUDE.md`: "Typed GDScript, small focused scripts". The
  supervisor fails a task on `SCRIPT ERROR:` or `Parse Error:` output. `new_script.gd` must stay byte-identical and
  has an unused `delta` parameter (plan section 7.2). Warning levels are 0 = Ignore, 1 = Warn, 2 = Error (A-013). A
  warning at level 1 printed nothing in the headless run of the PROBE (its complete output has no warning line for
  the level-1 compile), so only level 2 enforces anything in an unattended run.
- **Decision.**
  1. One key is **added** to `project.godot` by task `00-executable-baseline`:
     `debug/gdscript/warnings/untyped_declaration=2`. In the file it is a new section `[debug]` with the line
     `gdscript/warnings/untyped_declaration=2`, placed between the sections `[application]` and `[display]`
     (A-018). A test in `tests/project/` asserts the value.
  2. **No other warning setting is changed.** In particular `debug/gdscript/warnings/unused_parameter` stays at
     its default 1: it is the only warning that `new_script.gd` triggers (A-015), so it must never be an error.
     `debug/gdscript/warnings/inferred_declaration` stays 0 (`:=` is static typing). The four `unsafe_*` settings
     (`unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`, `unsafe_call_argument`) stay 0; raising one
     later needs a new entry that repeats the probe for `new_script.gd`.
  3. `debug/gdscript/warnings/directory_rules` keeps its default `{ "res://addons": 0 }`. No rule is needed for
     `res://development`: the evidence scripts of the earlier tasks and of this task compile under the raised
     level (A-016). New evidence scripts are typed as well. The one deliberate exception is
     `untyped_fixture.gd` in this task's evidence folder: it is the untyped control of the PROBE, lies in a
     folder that the engine does not import, and is loaded by nothing else.
  4. Convention on top of the setting: every variable, parameter and return value has a declared or inferred
     static type; `Variant` is written explicitly where a value is dynamic; `@warning_ignore` for
     `untyped_declaration` is not used in game or test code. A hygiene suite (TD-013) loads every script of the
     game folders, so an untyped declaration anywhere fails the test check through the parse error of A-014.
- **Alternatives.** No setting, only a convention or a text scan: rejected, the engine's analyser is exact and
  already there. Raising the `unsafe_*` family to errors now: rejected for Phase 00, their effect on dynamic code
  (parsed data, harness reflection) is unknown before code exists. Raising everything: impossible, because of
  `unused_parameter` in `new_script.gd`.
- **Consequences.** An untyped declaration is a parse error in every run, including evidence scripts under
  `development/`. A third-party add-on under `res://addons` is exempt through the default rule.
- **Status.** Decided; applied by task `00-executable-baseline`.
- **Links.** Plan section 7.2; PROBE lines `HINT`, `CONTROL`, `NEW_SCRIPT`, `OLD_SCRIPT`, `DIRECTORY_RULES`,
  `SETTINGS_ORDER`; API.

### TD-013 Test architecture

- **Context.** `CLAUDE.md`: every feature ships with tests reachable from `tests/run_all.gd`; the supervisor runs
  `godot --headless -s res://tests/run_all.gd` with no arguments (30-minute limit) and fails on a non-zero exit or
  on `SCRIPT ERROR:` or `Parse Error:` output; no test framework can be downloaded; headless runs are throttled
  (A-010).
- **Decision.** A small in-repo harness (`tests/harness/`, entry `tests/run_all.gd`, suites
  `tests/<area>/test_*.gd`; details belong to task `00-executable-baseline`). The suite families and rules are in
  section 4. The binding rules: tests are deterministic and seeded; simulation tests step ticks directly and never
  wait on frames; failures are reported through the harness, never through `assert()` or error prints; a fixture
  that would print an error marker is never loaded in the default run; the default run stays inside a stated time
  budget and long sweeps run only behind an argument, with their output stored as evidence.
- **Alternatives.** A third-party framework: not obtainable. Tests that drive the real scene through frames only:
  rejected (slow under A-010 and not reproducible).
- **Consequences.** Every rule must be reachable without a scene, which TD-001 provides; a rule that can be tested
  only through a running scene is treated as a design defect. Suites refer to game classes by `class_name`; whether
  those names resolve in a `-s` run is A-033, and loading a script by path is the fallback. Each task adds the
  suites of its code, and the duration of the default run is watched against the supervisor's limit. What only a
  rendered run can show (layout, look, motion, frame time) is never claimed from a test.
- **Status.** Decided; harness by task `00-executable-baseline`; suites grow with every phase.
- **Links.** Plan sections 3 and 7.1; `docs/TESTING_GUIDE.md` (written by task `00-executable-baseline`).

### TD-014 Debug and capture tooling

- **Context.** MASTER 15 lists the developer-only debug UI and asks to "Disable in normal production clients";
  08 section 7 and 13 section 3 require labelled in-engine captures from deterministic set-ups;
  `docs/VISUAL_REFERENCE_MAP.md` section 4 fixes the capture conventions.
- **Decision.**
  1. Debug tools live in their own module (`scripts/debug/`, `scenes/debug/`). Code outside it never refers to
     it statically; the application shell loads it by path only when `OS.is_debug_build()` is true. It acts on the
     simulation only through the same request interface that the host exposes to tests.
  2. Captures are produced by capture fixtures (`scripts/capture/`, `scenes/capture/`): a fixture builds the real
     scene or the real components in a named, seeded state, waits a fixed number of frames, saves the viewport
     image with `Image.save_png` after `RenderingServer.frame_post_draw`, prints one result line and quits. They
     run through `tools/dev/capture` and follow `docs/VISUAL_REFERENCE_MAP.md` section 4 for sizes, naming,
     storage, side-by-side comparison and the record of each capture.
  3. Command-line user arguments (after `--`, read with `OS.get_cmdline_user_args`) are parsed in one shared
     utility. Names already fixed by the plan keep their meaning (`--smoke-frames`, `--capture`, `--seed`, the
     benchmark arguments of plan section 7.4).
  4. Benchmarks use the harness of task `00-benchmark-harness`; later phases extend its scene list, not its
     metric definitions.
- **Alternatives.** Debug code mixed into game scripts behind flags: rejected, it cannot be excluded from a
  production build.
- **Consequences.** A production build never loads the debug module, provided that `OS.is_debug_build()` is false
  in an exported release build (A-034); because nothing refers to the module statically, its files can also be left
  out of an export, which Phase 10 settles. Every state that a capture or a debug action needs must be reachable
  through a scripted fixture or a host request, which also makes it testable. A capture needs a rendered run and
  therefore an unlocked desktop (A-011, TR-16).
- **Status.** Decided; boot arguments in task `00-executable-baseline`; debug module from Phase 01; capture
  fixtures from Phase 01.
- **Links.** MASTER 15; 04 "Tests and developer tooling"; 07 (debug timeline); API.

### TD-015 Reference hardware and its limits

- **Context.** 09: record the exact reference PC and "agree a representative midrange PC and a lower-spec target
  with the user when available". The owner is away. D-025 records the hardware targets by delegated decision
  (D-020).
- **Decision.** **This PC is the reference PC** (A-009). The 120 FPS target at 1080p (8.33 ms, 1 % low of at least
  90 FPS) is measured on it with the recommended preset, and results are labelled reference-PC results. Its
  limits are stated wherever a result is reported:
  - its GPU (RTX 3080 Ti) is far above midrange, so meeting the target here says little about typical hardware;
  - its CPU is a 2017 six-core part, so CPU-side numbers are the more conservative ones;
  - there is no second machine: no lower-spec and no midrange measurement exists or can be made in the mission;
  - D-025 names the representative midrange class (6-core/12-thread CPU of the Ryzen 5 3600 or i5-10400 class,
    RTX 3060 or RX 6600 class GPU, 16 GB RAM, 1080p) and the lower-spec target (stable 60 FPS, 1 % low of at least
    50 FPS, at 1080p on a documented Low preset on a 4-core/8-thread CPU, a GTX 1650 or GTX 1060 6 GB class GPU
    and 8 GB RAM) as a delegated assumption. **The agreement of these two targets with the owner stays open**
    until the owner confirms or changes them, and no result for either may be claimed without that hardware;
  - a run of the Low preset or of render scale 2.0 on this PC is a labelled proxy, never a lower-spec result.
- **Alternatives.** Treat this PC as "representative": rejected, it is not. Wait for other hardware: rejected,
  it would stop every performance gate.
- **Consequences.** Every result names the hardware, the build type and the preset it was measured with. Because
  this GPU hides GPU-side cost, budgets are derived with a stated reserve and checked under the render-scale proxy
  (TR-09; plan section 7.6). The lower-spec criterion of the gates stays external and unverified (KI-003), and the
  report of each performance gate repeats these limits.
- **Status.** Decided for the reference PC; the midrange and lower-spec agreement is **open** (KI-003, KI-004).
- **Links.** 09 "Frame-time goals"; D-025; plan section 2.3 and risk R3; audit recommendation O-10.

### TD-016 Renderer: keep the existing configuration pending measurement

- **Context.** 09: "Do not assume a renderer switch alone improves performance. Avoid rewriting working systems
  without measured justification." The project selects Forward+ on D3D12 (audit section 3.1).
- **Decision.** Keep the existing Forward+ on D3D12 configuration pending the measured decision of task
  `00-renderer-selection`. No rendering setting of `project.godot` changes before that task; it changes afterwards
  only if TD-017 selects another candidate, through a new entry.
- **Alternatives.** Choosing a renderer now, without a measurement: rejected by 09.
- **Consequences.** Tasks `00-executable-baseline` and `00-benchmark-harness` are built and run on Forward+ on
  D3D12, which is also what `tools/dev/capture` uses. The benchmark scene must still start under the other three
  candidates by command-line override alone, so that TD-017 can be applied. If another candidate is selected later,
  the preservation tests of `tests/project/` are changed in the same task to the decided values.
- **Status.** Pending task `00-renderer-selection`.
- **Links.** 09 "Godot rendering approach"; 05 phase 00; plan sections 4.6 and 7.5.

### TD-017 Renderer selection protocol

Fixed here before any measurement exists. **Task `00-renderer-selection` applies it unchanged.** It adopts the
default of plan section 7.5 and adds the conditions, the validity and eligibility rules and the tie rules that
section leaves open.

- **Context.** Plan risk R15: a renderer must not be switched for differences that are large in percent and
  irrelevant in milliseconds, and the rule must not bend after the numbers are seen.
- **Decision.**
  1. **Incumbent:** Forward+ on D3D12, the existing project configuration. **Candidates:** Mobile on D3D12,
     Forward+ on Vulkan, Compatibility on OpenGL, started with the command forms of plan section 2.4.
  2. **Conditions to measure**, on the benchmark corridor at a 1920x1080 root viewport, windowed, VSync off,
     uncapped, with the same seed, `--quality=high --warmup=5 --duration=20`: (A) `--preset=representative`;
     (B) `--preset=heavy`; (C) `--preset=heavy --render-scale=2.0`, a labelled GPU-load proxy. Each candidate has,
     in each condition, one cold run (engine flag `--clear-shader-cache`) and at least three warm runs.
  3. **Validity.** A run counts only if its record shows the intended rendering method and driver, a 1920x1080
     root viewport, VSync off, no frame cap and a valid rendering measurement. Every run file is kept.
  4. **A candidate that cannot start, or cannot complete a condition.** The failing command is repeated once. If
     it fails again, the exact output is kept and reported, the candidate is **ineligible** and cannot replace the
     incumbent; its valid runs in other conditions are still reported. Eligibility requires valid data in all
     three conditions.
  5. **Materiality.** Differences are judged against the 8.33 ms reference frame budget of 09, not as
     percentages. In one condition, a difference between two configurations is **material** when their warm-run
     medians of p99 frame time differ by at least **0.83 ms** (10 % of 8.33 ms) **and** the min–max ranges of
     their warm runs do not overlap.
  6. **Replacement.** A candidate replaces the incumbent only if all of these hold: it is eligible; it has a
     material advantage in at least one condition; the incumbent has no material advantage in any condition; in
     every condition where the candidate has its material advantage, its warm-run median of 1 % low FPS is not
     lower than the incumbent's; and every capability the approved look needs is shown by evidence to work on it
     (a capability marked unverified blocks replacement). Otherwise the incumbent stays.
  7. **Several candidates qualify.** The one with the lowest warm-run median of p99 frame time in condition B is
     chosen; if two are within 0.83 ms there, the one on D3D12 is preferred, then the one using Forward+.
  8. **The incumbent itself is ineligible.** Its failure is reported with the exact output. Among the eligible
     candidates on which every capability the approved look needs is shown by evidence to work, the first in the
     order Forward+ on Vulkan, Mobile on D3D12, Compatibility on OpenGL takes the incumbent's place as the
     provisional reference, and rules 5 to 7 are applied with it in that place. A change of the project
     configuration that results needs its own `TD` entry. If there is no such candidate, nothing is selected: the
     existing configuration stays and the comparison is reported as blocked.
  9. **Capture wrapper.** `tools/dev/capture` always uses D3D12. A selected candidate on another driver is
     acceptable only if task `00-renderer-selection` shows that captures can be made with
     `tools/dev/godot --rendering-driver <driver>`; the constraint is then reported as an owner recommendation
     (audit O-7). It is not by itself a reason to reject a candidate.
  10. **Whatever the outcome**, the decision document lists the conditions under which Phase 01 repeats the
      comparison on its representative corridor (09: "Phase 00/01"); at least the selected configuration and
      every eligible candidate that led it in any condition, material or not, by the same rules.
  11. No conclusion is drawn beyond "greybox corridor, reference PC, editor runtime", and no statement says that
      the game meets a target.
- **Alternatives.** A percentage threshold: rejected, sub-millisecond frame times make small absolute gaps look
  large. Mean frame time or FPS as the yardstick: rejected, 09 asks for pacing (percentiles, 1 % lows). Choosing
  by capability alone: rejected, 09 asks for a measured comparison.
- **Consequences.** The comparison needs at least 48 valid runs (four configurations, three conditions, one cold
  and three warm runs each). An advantage that is real but smaller than 0.83 ms does not change the renderer in
  Phase 00; it is listed for the repeat in Phase 01 (item 10). A candidate that depends on a capability marked
  unverified cannot be selected until evidence exists. The outcome is appended as a new entry that confirms or
  supersedes TD-016.
- **Status.** Decided.
- **Links.** Plan sections 2.4, 7.4 and 7.5; 09; `development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md`
  section 6; API.

### TD-018 Directory layout and code conventions

_Note added by task `01-sim-core-movement` on 2026-12-23 (section 0: an entry that a later entry changes gains
a note; KI-033). The text of this entry is unchanged. **Superseded by TD-023** in one sentence of its
consequences ("Indentation and line length are enforced by no tool ...; reviews read them from the diff": the
hygiene suite enforces both). **Superseded by TD-025, for two named files only,** in the sentence "no script
outside `tests/` and the evidence folders extends `SceneTree`". **TD-022 item 1 records an exception** to
"classes shared between scripts have a `class_name`" (the test harness is bound by path). TD-030 details how
the architecture suite reads the folder list._

- **Context.** MASTER 15 recommends a layout; plan section 7.1 fixes some paths; `.editorconfig` sets only the
  character set and cannot change (audit risk A-16).
- **Decision.** The layout of MASTER 15 is kept with its names. It is extended by the engineering folders of the
  plan (`boot`, `benchmark`) and by the folders listed in `docs/ARCHITECTURE.md` section 1, which also states
  which folders form the simulation layer. Conventions: GDScript is indented with tabs; lines are at most 100
  columns; files and folders are `snake_case`; classes shared between scripts have a `class_name` in
  `PascalCase`; one class per file; signals are named in the past tense; no script outside `tests/` and the
  evidence folders extends `SceneTree`.
- **Alternatives.** A top-level split into `sim` and `presentation`: rejected, it would abandon the names of
  MASTER 15; the layer is instead a property of each folder.
- **Consequences.** Specification and code can be matched by name. Because the layer is a property of a folder,
  the architecture suite works from the folder list of `docs/ARCHITECTURE.md` section 2.1 and changes when a folder
  is added. Indentation and line length are enforced by no tool (audit risk A-16); reviews read them from the diff.
  Sharing classes through `class_name` rests on A-033.
- **Status.** Decided.
- **Links.** MASTER 15; plan section 7.1; `docs/ARCHITECTURE.md` sections 1 and 3.

### TD-019 Asset pipeline conventions

- **Context.** `docs/ART_ASSET_PLAN.md` section 1.4 leaves four engineering points to this plan. Task scopes
  cannot start with `tools/`. The supervisor refuses files above 25 MB; `.gitattributes` has binary rules for 20
  extensions only (KI-020); the setting `filesystem/import/blender/enabled` defaults to true.
- **Decision.**
  1. Generator scripts and other sources of authored assets live in `asset_sources/<category>/<asset>/`, a
     top-level folder with an empty `.gdignore` (created by the first task that needs it). Generated files that
     the game loads are written to `assets/<category>/`.
  2. **No `.blend` file is committed.** The generator script is the source of record; a model is rebuilt from it.
  3. Formats: models as self-contained `.glb`; textures and rendered illustrations as `.png`; short sounds as
     `.wav`, long audio as `.ogg`; vector art as `.svg` text; scenes, materials, themes and tunables as text
     resources. A binary file type without a rule in `.gitattributes` is not added (workers cannot change that
     file). No file exceeds 25 MB.
  4. An import is verified by `tools/dev/import` exiting 0 without error lines, by `git status` showing only the
     expected `.import` files, and by a test that loads the imported resource and checks what the game needs from
     it (skeleton, named animations, surfaces).
  5. The temporary rig of Phase 01 is produced through this path, so that the unproven editor import (A-027,
     KI-014) is settled long before Phase 07.
  6. Every added asset gets its row in `docs/ASSET_LICENSES.md` in the same task, before first use.
- **Alternatives.** Committing `.blend` sources: rejected (binary history, and the engine would try to import
  them). Sources under `tools/`: not allowed for task scopes.
- **Consequences.** A model can be rebuilt from its script at any time, and a binary file changes only when its
  script changes, which keeps the history small (KI-020). Work that needs hand editing in an interactive tool is
  not possible in the mission (`docs/ART_ASSET_PLAN.md` section 1.6). `asset_sources/` must stay out of exported
  builds (A-029). A file type without a binary rule in `.gitattributes` waits for the owner (audit O-1).
- **Status.** Decided; first applied in Phase 01.
- **Links.** `docs/ART_ASSET_PLAN.md` sections 1.1 to 1.4; `docs/ASSET_LICENSES.md` section 5; KI-014, KI-020; API.

### TD-020 Exported builds for performance evidence

- **Context.** 09: "Benchmark actual exported builds, not solely the editor." The plan and the audit were written
  when a worker could not start an exported program; D-022 has since added `tools/dev/export` and
  `tools/dev/run_build` (A-012).
- **Decision.** From the first successful export on, the numbers of a performance gate are taken on an exported
  release build through those two wrappers; editor-runtime numbers stay useful for iteration and are always
  labelled with their build type. An exported build writes its results inside the repository's git-ignored
  `builds/` folder, never to a user-profile location, because workers may not read outside the repository; how
  the benchmark scene addresses that folder from an exported build is settled by the first task that exports
  (task `00-performance-baseline`). Until an exported benchmark has actually run, its status is reported as not
  yet measured, never as passed.
- **Alternatives.** Editor-runtime numbers only: rejected by 09 once exports are possible.
- **Consequences.** Every performance gate needs a working export preset and a benchmark scene that runs in an
  exported build; both are first produced in Phase 00. Numbers of the editor runtime and of an exported build are
  never mixed in one table. If an export or a run of an exported build fails, the output is logged and the
  exported-build evidence of that gate is reported as blocked (TR-10).
- **Status.** Decided; first applied by task `00-performance-baseline`.
- **Links.** 09 gate process step 1; 13 section 3 (Performance); D-022; KI-001, KI-002.

### TD-021 Main scene of Phase 00 and its boot arguments (addition to `project.godot`)

_Appended by task `00-executable-baseline` on 2026-12-22._

_Note added by task `01-playable-race-loop` on 2026-12-24 (section 0: an entry that a later entry changes gains
a note). The text of this entry is unchanged. **Superseded by TD-036** in item 4 (the class `UserArgs` is
now `scripts/app/user_args.gd`) and in the words "without arguments the scene stays open" of item 3 (without
arguments the scene now hands over to the application shell, and `--run=<target>` is a further argument).
TD-036 also settles what the consequences left to the Phase 01 plan: the boot scene hands over, and the
main-scene key keeps its value._

- **Context.** The project had no main scene (A-003). Plan section 7.1 fixes `scenes/boot/boot.tscn` with
  `scripts/boot/boot.gd` as the engineering boot placeholder, and section 7.2 fixes where a hand edit puts the key.
  TD-014 item 3 asks for one shared parser of the user arguments.
- **Decision.**
  1. One key is **added** to `project.godot` by task `00-executable-baseline`: `application/run/main_scene` with
     the value `"res://scenes/boot/boot.tscn"`. In the file it is the line
     `run/main_scene="res://scenes/boot/boot.tscn"` in section `[application]`, directly after the line
     `config/name="Fourward"`. The value is the path of the scene, not a `uid://` reference: the scene file has no
     uid, because the engine's scene saver writes none outside the editor.
  2. The boot scene is an engineering placeholder: text on a background (project name, the words "ENGINEERING
     PLACEHOLDER", engine version, renderer, display). It is not production UI and not the splash screen of the
     specification, and it holds no gameplay. A test pins its node classes.
  3. Its user arguments: `--smoke-frames=<n>` (n at least 1) runs n process frames, prints one line that starts
     with `BOOT_OK` and quits with exit code 0; `--capture=<res path>.png` together with `--smoke-frames` saves
     the viewport before quitting and is skipped in a headless run; without arguments the scene stays open. An
     unknown, repeated or malformed argument prints one line that starts with `BOOT_FAILED` and quits with exit
     code 1, so that a typing error cannot leave an unattended run waiting.
  4. The shared parser of TD-014 item 3 is the class `UserArgs` in `scripts/boot/user_args.gd`.
- **Alternatives.** A `uid://` value for the main scene: rejected, it needs a uid that only an editor save writes.
  Ignoring unknown arguments: rejected for the reason in item 3.
- **Consequences.** `tools/dev/godot --headless -- --smoke-frames=120` is the smoke check of the project. How the
  application shell of Phase 01 is started (the boot scene hands over, or this key is pointed at the shell by a
  new entry) stays with the Phase 01 plan (`docs/ARCHITECTURE.md` section 2.3).
- **Status.** Decided; applied by task `00-executable-baseline`.
- **Links.** Plan sections 7.1 and 7.2; TD-008, TD-010, TD-014; A-035, A-036, A-040;
  `development/autonomy/evidence/00-executable-baseline/COMMANDS.md` (sections 5 and 6).

### TD-022 Test harness: binding by path, what counts as a failure, order of import and tests

_Appended by task `00-executable-baseline` on 2026-12-22. It details TD-013 and records an exception to TD-018._

- **Context.** TD-013 left the details of the harness to this task. A-037 and A-038 record what a `-s` run can
  resolve: a `class_name` only if the class cache written by `tools/dev/import` is current, and an autoload never
  from the `-s` entry script itself.
- **Decision.**
  1. **Exception to TD-018** ("classes shared between scripts have a `class_name`"): the scripts of
     `tests/harness/`, `tests/run_all.gd` and every suite's reference to its base class are bound by path
     (`preload`, `extends "res://tests/harness/suite.gd"`). The test entry point then starts and reports even when
     the class cache is out of date. `tests/run_all.gd` loads `UserArgs` by path for the same reason; that script
     never uses its own global name in an expression (A-038).
  2. Suites refer to game classes by their `class_name`. `tools/dev/import` therefore runs before
     `tools/dev/run_tests` whenever a `class_name` script was added, moved or renamed; the supervisor's checks run
     in this order. The hygiene suite (TD-023) names a class that is missing from the cache.
  3. A test fails if a check fails, if it makes no check and is not skipped, if it is not finished within its time
     limit (default 5 s, per suite), if the engine logs an error or script error while it runs that the test does
     not take explicitly, or if one of its checks arrives after the test is over. A suite that cannot be loaded,
     an engine error outside any test, and a run that selects no test each count as one failure.
  4. The run starts with the first process frame, so that the root window is inside the tree while tests run.
  5. Output markers and arguments are documented in `docs/TESTING_GUIDE.md`; the last line is
     `TESTS_SUMMARY suites=<n> tests=<n> failed=<n>`.
  6. Time budgets (the "stated time budget" of TD-013): one test has 5 s unless its suite overrides the limit;
     the default run, `tools/dev/run_tests` without arguments, stays under **60 s** on the reference PC. A sweep
     or soak that cannot fit runs only behind a user argument that its task adds to `tests/run_all.gd`, and its
     output is stored as evidence. The supervisor's limit of 30 minutes is a backstop, not the budget.
- **Alternatives.** `class_name` for the harness: rejected, a stale cache would stop the entry point itself with a
  parse error before it could report anything. Treating a test without checks as passed: rejected, it proves
  nothing.
- **Consequences.** An engine error line can no longer hide in a passing run. A fixture that makes the engine
  print a script error marker runs only behind `-- --self-test-errors`. The suite object of a finished test is
  kept until its suite is over, because the engine drops the waiting coroutines of a released object silently
  (A-039).
- **Status.** Decided; implemented by task `00-executable-baseline`.
- **Links.** TD-013, TD-018; A-037, A-038, A-039; `docs/TESTING_GUIDE.md`.

### TD-023 Hygiene suite: part of the conventions of TD-018 is enforced by a test

_Appended by task `00-executable-baseline` on 2026-12-22. It supersedes one sentence of the consequences of
TD-018 ("Indentation and line length are enforced by no tool")._

- **Context.** TD-012 item 4 and the test strategy (section 4) plan a hygiene suite that loads every game script.
  TD-018 fixed conventions that no tool checked (audit risk A-16).
- **Decision.** `tests/hygiene/test_scripts.gd` covers every `.gd` file under `scripts/`, `scenes/` and `tests/`
  outside folders with a `.gdignore` file. It fails if a script logs an error when loaded; if a line silences
  `untyped_declaration`; if a line is indented with spaces; if a line is wider than 100 columns, **a tab counted
  as 4 columns**; if a file name is not `snake_case`; if a declared `class_name` is missing from the class cache
  or registered with another path; or if a script under `scripts/` or `scenes/` extends `SceneTree` or `MainLoop`.
  Evidence scripts under `development/` are outside the suite; TD-012 still applies to them.
- **Alternatives.** Leaving the conventions to reviews: rejected, a test is exact and costs milliseconds.
- **Consequences.** A violation fails the test check of the task that introduces it. A folder of scripts outside
  the three roots is added to the suite by the task that creates it.
- **Status.** Decided; implemented by task `00-executable-baseline`.
- **Links.** TD-012, TD-018; TR-12; audit risk A-16.

### TD-024 Every setting added to `project.godot` is named by a decision, and a test checks it

_Appended by task `00-executable-baseline` on 2026-12-22._

- **Context.** Register rule of section 0: a decision that changes `project.godot` names the exact key. Gate
  criterion G1 allows a change of the original project only by a recorded decision.
- **Decision.** `tests/project/test_project_settings.gd` reads the keys of `project.godot`. Every key beyond the
  ten original ones must appear in a `### TD-nnn` section of this document, in backticks, as `section/key` or as
  `section/key=value` (examples: `application/run/main_scene`, `display/window/size/viewport_width=1920`). The
  suite also asserts the ten original values, the 37 original lines in their order, and the values of the
  additions decided so far. A task that adds a setting appends its `TD` entry in the same task; a task that
  changes an original value by a recorded decision changes the suite in the same task (TD-016).
- **Alternatives.** A list of allowed keys inside the suite: rejected, every later task with a new setting would
  need `tests/project/` in its write scope, and the list would repeat the register.
- **Consequences.** A task that adds a setting needs `docs/TECHNICAL_PLAN.md` in its write scope. An input map
  (Phase 01) names each of its `input/<action>` keys in its entry.
- **Status.** Decided; implemented by task `00-executable-baseline`.
- **Links.** Section 0; plan section 7.2; TD-010, TD-012, TD-021.

### TD-025 Benchmark harness: two tool entry scripts, the warm-up rule and what a result records

_Appended by task `00-benchmark-harness` on 2026-12-22. It supersedes, for two named files only, the sentence of
TD-018 "no script outside `tests/` and the evidence folders extends `SceneTree`", which TD-023 enforces. It details
TD-011 item 4, TD-017 item 3 and TD-020 for the harness and changes none of them._

- **Context.** The task definition asks for a comparison tool and an index tool that are run with
  `tools/dev/godot --headless -s <script>` from `scripts/benchmark/tools/`. An entry script for `-s` extends
  `SceneTree`, as `tests/run_all.gd` and the evidence scripts do; TD-018 allows that only under `tests/` and in the
  evidence folders, and the hygiene suite of TD-023 fails for such a script under `scripts/`. The rule exists so
  that no game code is written as a main loop. Besides, the plan (section 7.4) leaves three points of the harness
  open on which tasks `00-renderer-selection` and `00-performance-baseline` depend when they read a result.
- **Decision.**
  1. **Exception.** Exactly two scripts under `scripts/` extend `SceneTree`:
     `scripts/benchmark/tools/compare_results.gd` and `scripts/benchmark/tools/index_results.gd`. They are entry
     scripts and nothing else: each passes the user arguments to one static function (`BenchCompare.run`,
     `BenchIndex.run`), prints the lines it returns and quits with its exit code. All logic lives in those two
     classes, which the tests call directly. The folder carries an empty `.gdignore`, so the hygiene suite leaves
     it out (TD-023 covers folders without that file); `tests/benchmark/test_bench_tools.gd` applies the
     conventions to the two files itself: it fails if the folder holds another script, if a file does not load, is
     not shorter than 40 lines, is indented with spaces, is wider than 100 columns, silences the typing rule or is
     not named in `snake_case`. A third script in that folder needs a new entry.
  2. **Warm-up rule.** The first frame of a benchmark run is start-up: its time is recorded apart and belongs to
     no interval. The warm-up and the scenario clock begin when it is over, so a long first frame never shortens
     the warm-up, and `--warmup=0` starts the measurement directly after the first frame. Pipeline compilations
     are counted from the ready scene to the start of the measurement and again inside it.
  3. **A quality setting that a rendering method lacks** is left off and named in the result
     (`context.quality.not_available`); the recorded value is what the run had, not what the profile asked for.
     The list per rendering method is data of `BenchQualityProfile` and comes from probe runs on the pinned
     engine, because the engine reads back the requested value even where it refuses the setting. A report that
     compares rendering methods at one profile states the settings that differ (this applies to TD-017).
  4. **Recorded, not judged.** The harness marks a run as no rendering measurement only when nothing was
     rendered (a headless display server, a window that could not draw, no frame or no draw call). The intended
     renderer and driver, the 1920x1080 root viewport, VSync off and the missing frame cap are recorded in every
     result and judged by the rule of TD-017 item 3, by the task that uses the run.
  5. **Paths in a result.** `--out` and `--capture` accept `res://`, `user://`, relative and absolute paths, which
     an exported build needs (TD-020); a result stores a path outside `res://` as `<outside-res>/<file name>`.
     The default run kind is `unspecified`; only runs labelled `warm` are aggregated.
- **Alternatives.** The tools as scenes started without `-s`: rejected, the task definition fixes the `-s` form
  and the folder. The tools under `tests/` or in an evidence folder: rejected, later phases use them at every
  gate, and neither place is meant for tooling of the project. Counting the first frame as
  warm-up: rejected after the first rendered runs, in which a first frame of 2.9 s was longer than a warm-up of
  2 s, so that the warm-up ended after one frame and start-up work was measured (a frame of 754 ms inside the
  measured interval). Recording the value read back from the engine: rejected, it showed SSAO as on where the
  Mobile renderer had refused it.
- **Consequences.** The hygiene suite does not see the two entry scripts; the benchmark suite does, and fails when
  the folder gains a file. `tools/dev/import` runs before the tools on a fresh checkout, because they find their
  classes through the class cache (A-037). Whether a folder with `.gdignore` stays out of an exported build is
  still unverified (A-029); the tools are run with the editor binary only. `docs/BENCHMARKING.md` is the procedure
  that applies this entry.
- **Status.** Decided; implemented by task `00-benchmark-harness`.
- **Links.** TD-011, TD-014, TD-017, TD-018, TD-020, TD-023; plan section 7.4; `docs/BENCHMARKING.md` sections
  3.1, 3.4, 4, 6.2 and 9; `development/autonomy/evidence/00-benchmark-harness/COMMANDS.md` (sections 5 to 7).

### TD-026 Renderer decision of Phase 00: Forward+ on D3D12 stays (confirms TD-016)

_Appended by task `00-renderer-selection` on 2026-12-23. It confirms TD-016 and applies TD-017 unchanged. It
changes no earlier entry and no setting of `project.godot`._

_Note added by task `01-renderer-repeat` on 2026-12-25 (section 0). The text of this entry is unchanged. **The
repeat of Phase 01 that item 4 asks for is done and confirms this entry: TD-043** (stress corridor, exported
release build; Forward+ on D3D12 stays)._

- **Context.** TD-016 kept the existing configuration pending a measured decision, and TD-017 fixed the protocol
  before any measurement existed. Task `00-renderer-selection` measured the four configurations on the greybox
  benchmark corridor (reference PC, editor binary): three conditions, one cold and three warm runs each, 48
  valid runs. It also probed, on each configuration, the capabilities that the approved look and 09 name. The
  full record, with the commands, the tables and the application of TD-017 item by item, is
  [`docs/RENDERER_DECISION.md`](RENDERER_DECISION.md).
- **Decision.** **The project keeps Forward+ on D3D12.** No rendering setting of `project.godot` changes. By
  TD-017 item 6, with the warm-run medians of p99 frame time and the threshold of 0.83 ms:
  1. Forward+ on Vulkan has no material advantage: it is 0.413, 0.385 and 0.040 ms ahead of the incumbent in
     conditions A, B and C.
  2. Compatibility on OpenGL has no material advantage (0.578 ms ahead in C), and the incumbent has a material
     advantage over it in A (0.929 ms) and in B (1.539 ms).
  3. Mobile on D3D12 meets the four measured conditions: in C it has 2.587 ms against 3.833 ms with ranges that
     do not overlap, the incumbent has no material advantage in A or B, and its 1 % low FPS median in C is
     343.36 against 253.32. It fails the capability condition: the bake of lightmaps is unverified on every
     configuration (no script method and no command-line option starts one, and none was made in an editor
     session), and the fade of visibility ranges is shown not to work on Mobile. Item 6: "a capability marked
     unverified blocks replacement".
  4. All four configurations are compared again in Phase 01 on its representative corridor (item 10: every
     candidate led the incumbent in at least one condition), under the conditions of
     `docs/RENDERER_DECISION.md` section 12.
- **Alternatives.** Selecting Mobile on D3D12 on the measured conditions alone: rejected, the capability
  condition is part of the rule and was fixed before the numbers were seen. Treating the lightmap bake as
  verified because every configuration displays lightmap data: rejected, a display test is not a bake. Dropping
  "baked lightmaps" from the needs because 09 also allows baking into art: not for this task to decide; the task
  definition lists the capability, and section 12 of the decision document names the recorded decision that
  would remove it.
- **Consequences.** `tests/project/` is unchanged and keeps asserting the existing values. `tools/dev/capture`,
  which always uses D3D12, keeps matching the project configuration. Task `00-performance-baseline` measures on
  Forward+ on D3D12. The material lead of Mobile exists under the GPU-load proxy at the provisional `high`
  profile, in which Mobile runs without SSAO; with the same listed work on both (a supplementary condition
  outside the protocol) the lead is 0.550 ms. A later task that makes the look or a graphics preset depend on
  TAA, FSR, SSAO or the fade of visibility ranges thereby decides against Mobile and Compatibility and records
  it. No conclusion goes beyond the greybox corridor, the reference PC and the editor binary, and nothing here
  says that the game meets a target.
- **Status.** Decided for Phase 00; the comparison is repeated in Phase 01.
- **Links.** TD-015, TD-016, TD-017, TD-020, TD-025; 09 "Godot rendering approach";
  [`docs/RENDERER_DECISION.md`](RENDERER_DECISION.md);
  `development/autonomy/evidence/00-renderer-selection/` (`COMMANDS.md`, `bench/INDEX.md`,
  `decision_tables.md`, `probe/`).

### TD-027 Export preset `Windows Desktop`, and how an exported build is benchmarked

_Appended by task `00-performance-baseline` on 2026-12-23. It applies TD-020. It changes no earlier entry and no
setting of `project.godot`._

_Note added by task `01-playable-race-loop` on 2026-12-24 (section 0). The text of this entry is unchanged.
**The `override.cfg` step of item 2 is superseded by TD-036 once that way is verified in an exported build:**
the boot scene hands over to the benchmark scene with `--run=benchmark`, and no file beside the executable is
needed. On 2026-12-24 the hand-over is verified on the editor binary only, so for an exported build item 2
stays in force until task `01-input-latency-tick-rate` has recorded the result (KI-026; the Status line below
names this case)._

_Note added by task `01-input-latency-tick-rate` on 2026-12-24 (section 0). The text of this entry is
unchanged. **The `override.cfg` step of item 2 is replaced by TD-042** (see there for what was verified in
an exported release build); item 6 (a project setting for one build folder) stays._

- **Context.** TD-020 takes gate numbers from an exported release build once an export works. The task
  definition of `00-performance-baseline` prescribed one export preset and the export command. The first export
  and the first runs of an exported build showed how such a build can and cannot be started.
- **Decision.**
  1. `export_presets.cfg` holds one preset, named exactly `Windows Desktop`: no credentials, no absolute path,
     an empty export path (the path is given on the command line). `builds/` carries an empty `.gdignore` and
     is git-ignored. The suite `tests/benchmark/test_bench_export.gd` keeps this true: it fails when the
     preset name is missing or doubled, when the export path leaves `builds/`, and when any value of the file
     is an absolute path, names a user folder, holds an e-mail address or fills a credential key.
  2. An exported build is started through `tools/dev/run_build` only (D-022). A release template refuses a
     scene path on its command line, so the benchmark scene is made the main scene of one build folder by an
     `override.cfg` beside the executable. `project.godot` and the pack are not changed for a measurement.
  3. Results of an exported build are written with a relative `--out` into the folder of the executable, inside
     the git-ignored `builds/`, then copied byte for byte into the evidence folder of the task and indexed
     there, apart from the results of the editor binary.
  4. The provisional scene budgets of Phase 00 come from the sweep on the editor binary. The exported build
     was run at the deciding points by a rule that could only confirm or lower the budget density; it
     confirmed it.
- **Alternatives.** Changing `run/main_scene` in `project.godot` for the export: rejected, the project file
  must not change for a measurement. A boot argument of the main scene that hands over to the benchmark scene:
  better, but `scripts/boot/` was outside the write scope of the task; proposed as a follow-up (KI-026).
  Writing results to `user://`: excluded by TD-020, a worker may not read outside the repository.
- **Consequences.** `docs/BENCHMARKING.md` section 12 is the verified procedure. Its limits are tracked as
  KI-026 (no scene path), KI-027 (no static memory in a release build), KI-030 (`tools/dev/export` not yet run
  by a worker) and KI-031 (no export filters). A-042 to A-045 record what was verified.
- **Status.** In force until a recorded way replaces the `override.cfg` step.
- **Links.** TD-020, TD-025; D-022; A-012, A-029, A-034, A-042 to A-045; `docs/BENCHMARKING.md` section 12;
  `docs/PERFORMANCE_REPORT.md` entry 1 section 11; `docs/PERFORMANCE_BUDGETS.md` section 5.4;
  `development/autonomy/evidence/00-performance-baseline/COMMANDS.md` sections 4, 8 and 14.

### TD-028 Free movement of one racer: order of a tick, life of a press, plan values

_Appended by task `01-sim-core-movement` on 2026-12-23. It applies TD-001, TD-002, TD-004, TD-005 and TD-007 to
movement without hazards and changes none of them. Collision, recovery and the race are later tasks of Phase 01
(`docs/plans/PHASE_01.md` section 5)._

- **Context.** 01 "Baseline movement" gives eight starting values and the rules "Forward acceleration is eased",
  "Permit airborne lane changes, queued adjacent shifts with cap" and "A lane change has start, target, progress
  and completion"; 01 "Inputs" asks to "only consume one action per press". The pack does not say in which order
  one tick applies these, how long a press that cannot act yet is kept, which motion state accepts which action,
  or which further numbers an integrator needs. The task definition fixes one queued shift, and that `JUMP` and
  `JUMP_CONTEXT` both start a normal jump in Phase 01.
- **Decision.**
  1. **Where it lives.** `scripts/movement` holds `MovementConfig` (data:
     `resources/movement/movement_config.tres`), `MovementParams` (the immutable copy in ticks of TD-007),
     `MotionState`, `GroundProfile` and `MovementIntegrator`. The motion fields that `docs/ARCHITECTURE.md`
     section 4.4 proposed for `RacerState` are the class `MotionState`, because `scripts/movement` may not refer
     to `scripts/race` (layer rule R12); `RacerState` will own one.
  2. **One tick**, in this order: (A) a slide that has made all its ticks ends; (B) the presses of the
     `InputFrame` are latched; (C) the actions that the motion state accepts start; (D) the racer moves;
     (E) the end of a lane change, a landing and the loss of ground are resolved; (F) kept presses age. An
     action starts in the tick whose `InputFrame` holds its press, and the racer moves in that same tick.
  3. **A press is an edge.** Only `InputFrame.pressed` starts an action; a bit that is set in `pressed` and not
     in `held` acts all the same, and `held` is not read by the movement of Phase 01. One edge starts at most one
     action. A jump press or slide press that cannot act yet is kept for `jump_buffer_seconds` or
     `slide_buffer_seconds` (in ticks); it is used once, or it expires; a later press renews it. A lane press is
     never kept: it starts a change, or it is queued behind the running change (at most
     `max_queued_lane_shifts`, and only if the lane it leads to exists), or it is dropped in its tick.
     `LANE_LEFT` and `LANE_RIGHT` pressed in one tick cancel: both are used up and neither acts. `JUMP` and
     `JUMP_CONTEXT` are one jump request, and both in one tick give one jump; the contextual priority list of
     01 "Inputs" is Phase 02 work. Jump and slide pressed in one tick: the jump starts, and the slide press is
     kept for its buffer.
  4. **Which motion state accepts which action:**

     | Motion state | Lane press | Jump press | Slide press |
     |---|---|---|---|
     | `GROUNDED` | Starts a change, or is queued behind the running one | Jumps in this tick | Slides in this tick |
     | `AIRBORNE` | The same: airborne lane changes are permitted (01) | Within coyote time: jumps in this tick. Otherwise kept for the jump buffer and used on the landing tick | Kept for the slide buffer; the slide starts in the first tick that begins on the ground |
     | `SLIDING` | The same | Ends the slide and jumps in this tick | Kept for the slide buffer; a new slide starts if the running one ends in time |

  5. **Lane change.** It takes `seconds_to_ticks(lane_change_seconds)` ticks. The lateral position of each tick
     is computed from the two lane centres and the tick count and is never accumulated: it is monotonic, never
     overshoots and ends exactly on the target centre. A queued shift starts in the tick in which the running
     change completes and moves from the next tick on. No change leads beyond an outer lane. Lanes are numbered
     from 0 on the left; a positive lateral position is to the right.
  6. **Jump.** A parabola through the apex `jump_apex_m` that is back on the surface after
     `seconds_to_ticks(jump_air_seconds)` ticks: with T the time of those whole ticks, the start speed is
     4 · apex / T and gravity is 8 · apex / T². Each tick takes an exact sample of that parabola. The highest
     sample is exactly the apex for an even number N of air ticks (36 at 60 ticks per second, 72 at 120) and
     apex · (1 − 1/N²) for an odd one. A press within the jump buffer before a landing jumps on the landing
     tick. A racer that runs off the ground can still jump for `coyote_seconds` (in ticks); where a route has
     ground is asked of a `GroundProfile`, an unbroken surface until the course of task `01-race-simulation`
     supplies gaps. There is no second jump in the air.
  7. **Slide.** The low profile lasts exactly `seconds_to_ticks(slide_seconds)` ticks. A jump ends a slide, and
     so does running off the ground.
  8. **Speed.** The target speed is `base_speed_mps` times the strongest active multiplier, at most
     `speed_cap_mps`. The integrator takes that multiplier as an argument; boost logic is Phase 02 work. A
     multiplier that is negative or not a number counts as zero, so a defect of a caller cannot move a racer
     backwards or make its position a value that is not a number. Each
     tick closes the share 1 − exp(−`acceleration_ease_rate` · tick length) of the gap to the target, at least
     `min_acceleration_mps2` · tick length, and never passes the target; the result is clamped to the cap. The
     distance of a tick is the mean of the old and the new speed times the tick length.
  9. **Plan values.** The pack gives no number for the following tunables. They are data of `MovementConfig`
     in an export group marked "not pack values". A later task may tune them: it then appends an entry here
     and changes the table of `tests/data/test_movement_defaults.gd` in the same task.

     | Tunable | Value | Reason for the starting value |
     |---|---|---|
     | `max_queued_lane_shifts` | 1 | 01 asks for "queued adjacent shifts with cap" and gives no number; the task definition fixes one queued shift |
     | `jump_air_seconds` | 0.6 s | With the apex of 1.5 m: start speed 10 m/s, gravity 33.3 m/s², 7.2 m of travel at the base speed and 10.8 m at the cap; an even number of ticks at 60 and at 120 ticks per second |
     | `acceleration_ease_rate` | 4.0 per second | From rest the base speed is reached in about 0.94 s by the continuous curve (computed, not tuned by play) |
     | `min_acceleration_mps2` | 3.0 m/s² | An eased approach alone never arrives; this floor ends it, so the base speed is reached exactly |
     | `slide_buffer_seconds` | 0.10 s | The same window as the jump buffer of 01 |
     | `racer_width_m` | 0.6 m | Racer volume for the swept collision of task `01-collision-recovery`; under a third of the lane width of 2.2 m |
     | `racer_length_m` | 0.6 m | The same volume, along the route |
     | `standing_height_m` | 1.8 m | The same volume, standing |
     | `sliding_height_m` | 0.7 m | The same volume while the low profile of a slide is on |

- **Alternatives.** Moving first and applying the presses afterwards: rejected, every action would start one
  tick later. Keeping a lane press in a time buffer like a jump press: rejected, the queue with its cap is the
  rule of 01, and a buffered third press would act long after the player gave it. Opposite lane presses decided
  by a fixed preference for one side: rejected, it would favour a direction. Accumulating the lateral position
  tick by tick: rejected, rounding would leave the racer beside the lane centre. A semi-implicit Euler step for
  the jump: rejected, its apex depends on the tick rate; the exact samples give the same curve at 60 and at 120.
- **Consequences.** Every count of ticks comes from `SimulationConfig.seconds_to_ticks`, so the suites run
  unchanged at 60 and at 120 ticks per second. The rounding of TD-002 item 5 is visible in the windows: at 60
  ticks per second a lane change takes 10 ticks (0.167 s) and the coyote time is 5 ticks (0.083 s). The racer
  volume is data now and is first used by task `01-collision-recovery`. A racer below the surface keeps
  falling: the fall recovery belongs to that task as well. `MovementConfig.problems()` lists why a set of
  tunables cannot run a race: a value outside its range, two values that contradict each other, or a value
  that is not a finite number, which is reported alone (`tests/movement/test_movement_config.gd`). The
  starting values have no problem. Nothing but the suites calls it yet: whether the set-up of a race refuses
  such values is decided by task `01-race-simulation`.
- **Status.** Decided; implemented by task `01-sim-core-movement`. The plan values are starting values.
- **Links.** 01 "Inputs", "Baseline movement"; MASTER 6; TD-002, TD-004, TD-005, TD-007; `docs/ARCHITECTURE.md`
  sections 4.4 and 4.12; `tests/movement/`; `tests/data/test_movement_defaults.gd`;
  `development/autonomy/evidence/01-sim-core-movement/COMMANDS.md`.

### TD-029 Canonical bytes, the project-owned hash and the seeds of the random streams

_Appended by task `01-sim-core-movement` on 2026-12-23. It details TD-003 and the snapshot and hash interfaces
of `docs/ARCHITECTURE.md` section 4.6 and changes no earlier entry._

- **Context.** TD-003 asks for "a project-owned, tested integer hash" to derive stream seeds, because the
  stability of the engine's hash functions is not documented offline (KI-025). The determinism tests and the
  later snapshots need "a canonical byte layout: equal states give equal bytes". A GDScript `int` and `float`
  are 64-bit (A-019). The offline reference does not say how the engine treats an integer overflow.
- **Decision.**
  1. **Canonical bytes.** `CanonicalWriter` appends values of fixed width, little-endian, in the order of the
     calls: a flag as one byte (0 or 1), `u8` as one byte, `s32` as four bytes, `s64` as eight, `f64` as the
     eight bytes of an IEEE 754 binary64 with its bit pattern kept, bytes as an `s32` length and the bytes, a
     text as its UTF-8 bytes written the same way. There is no tag, no padding and no version inside the
     bytes: the layout belongs to the type that writes it. `CanonicalReader` mirrors the writer with bounds
     checks. A read that fails sets an error flag, gives zero and logs no engine error; `read_from` of a type
     changes its object only if every field was read and is valid. A text is read only from the one byte form
     that the writer gives it: well-formed UTF-8 without a NUL byte and without a byte order mark at the start
     (`CanonicalReader.is_canonical_text`). Every other byte sequence fails, so two byte sequences never give
     the same text, and the engine's decoder never sees malformed bytes (A-047).
  2. **Rules for every state and message type.** Fields are written in the order of their declaration. Every
     `int` field is an `s64`, so no value loses bits. Every `float` is an `f64`, so 0.0 and -0.0 are different
     states and a restored state goes on exactly as the original. An enum is a `u8`, and its values are never
     renumbered: later tasks append values. A count is an `s32` that the reader bounds. `MotionState` is 122
     bytes; `RaceEvent` and `MatchRequest` have no fixed length.
  3. **Hash.** `SimHash.hash_bytes` is FNV-1a 64 over the bytes, then the finalizer of splitmix64, cut to 63
     bits so that the result is never negative. All arithmetic runs on 32-bit limbs: no intermediate value
     exceeds 63 bits, so the result does not depend on how the engine treats an overflow. A hash is logged as
     sixteen hexadecimal digits (`SimHash.to_hex`), because a JSON number cannot hold it exactly.
  4. **Stream seeds.** `RandomStreams.derive_seed(match_seed, race_index, stream_name)` is `SimHash.hash_bytes`
     of the canonical bytes of the three values (`s64`, `s64`, text). `RandomStreams.create_stream` sets the
     seed of its generator explicitly and is the only place in the simulation layer that makes a
     `RandomNumberGenerator`; the architecture suite fails on any other (TD-030).
  5. **`SkillActionId.key()`** packs race (20 bits), racer slot (2), opportunity (32) and action (8) into 62
     bits, so a key is never negative; a value outside its range gives the key -1.
  6. **Pinned values.** The published test vectors of FNV-1a 64 and the first outputs of splitmix64 for seed 0
     pin the two stages of the hash. Golden values pin the engine's generator and the stream derivation
     (A-046). The hashes of a scripted free run of 60 seconds are pinned for 60 and for 120 ticks per second
     (`tests/movement/test_free_run.gd`). A pinned value is changed only by the task that changes its cause on
     purpose, with the reason in its evidence (`docs/TESTING_GUIDE.md`); a golden value of the engine's
     generator only with a new assumption entry.
- **Alternatives.** The engine's `hash()` or `var_to_bytes()`: rejected by TD-003 (not documented offline).
  Native 64-bit multiplication that relies on wrap-around: rejected, the limb form costs more per byte but
  every step of it is checked against published values. A digest through the engine class `HashingContext`:
  not chosen, rule R2 keeps such classes out of the simulation layer. A self-describing format with tags and
  names: rejected for state that is written every tick; a version belongs to the network message that carries
  the bytes (Phase 05).
- **Consequences.** A field added to a state type is added to its `write_to`, `read_from` and `copy_from`, and
  its suite fails otherwise (`tests/movement/test_motion_state_bytes.gd` holds a table of every field). A
  changed layout changes the pinned hashes of the free run on purpose. The cost of writing and hashing a state
  is not measured by this task: task `01-race-simulation` measures step, snapshot and hash cost on the first
  course (TD-004 item 6; A-024).
- **Status.** Decided; implemented by task `01-sim-core-movement`.
- **Links.** TD-002, TD-003, TD-004, TD-007; A-019, A-046, A-047; `docs/ARCHITECTURE.md` sections 4.8 and 4.11;
  `tests/core/`; `tests/movement/test_motion_state_bytes.gd`, `tests/movement/test_free_run.gd`.

### TD-030 Architecture suite: how the layer rules R1, R2 and R5 are checked

_Appended by task `01-sim-core-movement` on 2026-12-23. It details TD-001, TD-013 and TD-018 ("the architecture
suite works from the folder list") and changes no layer rule._

- **Context.** TD-001 and TD-013 plan a test that scans the simulation folders for forbidden identifiers.
  `docs/plans/PHASE_01.md` section 3 item 1 asks the first Phase 01 task for the suite. Rule R2 of
  `docs/ARCHITECTURE.md` section 3 says what simulation code uses and lists what it does not use.
- **Decision.**
  1. **Layer table.** The suite `tests/architecture` holds the layer of every folder under `scripts/`. It
     fails unless that table equals the table of `docs/ARCHITECTURE.md` section 1.2 and the folder lists of
     section 2.1, and unless every folder that exists under `scripts/` is in it. A script that lies directly
     under `scripts/` fails as well. A new folder therefore needs its row in the document and in the suite.
  2. **R2 is checked as an allow-list.** A script of a simulation folder may name the engine classes
     `RefCounted`, `Resource` and `RandomNumberGenerator` and no other engine class. It also fails on the
     names that R2 lists, on `get_tree`, on a node path (`$`), on a global random function (`randfn`
     included) unless the name follows a dot, on `shuffle` and `pick_random` (the "relatives" of TD-003: they
     take no generator), on the name of an autoload of `project.godot` (TD-008), and on
     `RandomNumberGenerator.new` outside `scripts/core/random_streams.gd` (TD-029 item 4).
  3. **R1.** A simulation script fails if it names a `class_name` that a script of a networking, presentation
     or tools folder declares, or holds a string with a path under `res://scripts/<folder of another layer>`,
     `res://scenes` or `res://tests`, or with a `uid://` path, which hides where it leads.
  4. **R5.** A networking script fails if it names a class or a path of the presentation or tools layer, an
     engine class derived from `Node`, `get_tree`, a node path or `Time`. Which script may name an engine
     networking class is decided with the first transport (Phase 05).
  5. **How it scans.** The scan reads text and loads no script. Comments and the content of string literals
     are taken out before identifiers are compared, and an identifier is compared as a whole word. Folders
     with a `.gdignore` file are scanned too.
  6. **Proof.** Each check is run against a small tree under `tests/architecture/fixtures` (a clean tree and
     one tree per rule), and the expected findings are listed with file and line.
  7. **Interfaces.** `tests/architecture/test_interface_document.gd` compares each block of
     `docs/ARCHITECTURE.md` section 4 whose class exists with the script of that class: every declaration of
     the block must be in the script, and every public declaration of the script must be in the block.
- **Alternatives.** A deny-list alone: rejected, every engine class that the list forgets would pass. Loading
  the scripts and inspecting them by reflection: rejected, a text scan needs no class cache and also sees a
  name that is used only as a type. Skipping folders with `.gdignore`: rejected, a rule of a layer holds for
  every script that lies in its folder.
- **Consequences.** A task that needs another engine class in the simulation layer adds it to the allow-list
  of `tests/architecture/architecture_scan.gd` and records the reason in `docs/ARCHITECTURE.md` section 3.3.
  No simulation identifier can be `seed`, `randi` or another name of item 2 unless it follows a dot. The rules
  R3, R4 and R6 to R11 are not scanned; `docs/ARCHITECTURE.md` section 3.3 says how each is checked.
- **Status.** Decided; implemented by task `01-sim-core-movement`.
- **Links.** TD-001, TD-003, TD-008, TD-013, TD-018, TD-029; `docs/ARCHITECTURE.md` sections 1.2, 2.1, 3 and
  4; `tests/architecture/`; `docs/TESTING_GUIDE.md`.

### TD-031 Collision against proxies and the three recoveries: rules, order in a tick, plan values

_Appended by task `01-collision-recovery` on 2026-12-23. It applies TD-004 items 1 and 2, TD-005 and TD-007 to
the movement of TD-028 and changes none of them. It refines one sentence of TD-028 item 6 (see item 6 below).
The course, its checkpoints, the finish and the race events are task `01-race-simulation`._

- **Context.** TD-004 decides a swept test of the racer volume against authored proxies with tags and, for
  moving hazards, a schedule that is a pure function of the race tick. 01 "Baseline movement" gives the
  durations (minor recovery 0.35 s, major recovery 1.2 s, fall recovery 1.5 s, recovery protection "0.75 s,
  until safe if needed") and says "Racers do not hard-body block one another"; 01 "Perfect actions" says
  "Too-late attempts collide normally"; MASTER 9 says "Minor: short stumble/momentum loss. Major: crash then
  safe placement. Fall: validated recovery anchor with penalty. Prevent repeated collision at the same
  recovery location". The pack does not say what a stumble does to the speed, how a recovery is counted in
  ticks, what "safe placement" picks, what happens when a slide ends under a sign, or how a repeated collision
  is prevented.
- **Decision.**
  1. **Proxy data and tags.** `CollisionProxy` (a typed Resource) is a box in the track-local space of one
     route (range along the route, lateral range, height range), a stable id, tags and an optional
     `ProxySchedule`. Exactly one kind tag: `blocks` (full blocker: change lane), `low` (low barricade: jump
     over), `overhead` (overhead sign: slide under), `gap` (missing ground: jump across, otherwise fall).
     `major` is added to a solid proxy whose hit is a major impact; a solid proxy without it gives a minor
     hit. The three solid kinds collide alike: the box decides what clears it, the tag names the action it
     was authored for. A gap has no box: inside its footprint (the ranges along and across the route) the
     route has no ground. A `ProxySchedule` moves the box in a straight line by a displacement within
     `travel_seconds` from `start_seconds` on, and then stays or, with `returns`, moves back and forth. Start
     and way are converted to whole ticks once, so every turning point lies on a tick and the position is
     computed from the tick alone, never accumulated. A race prepares its proxies once as a `HazardField`,
     which nothing writes to afterwards.
  2. **The swept test.** The racer volume is the box of TD-028 item 9 (0.6 m by 0.6 m, 1.8 m standing, 0.7 m
     sliding). Within a tick it moves in a straight line from the position before the move to the position
     after it, in all three coordinates, and a proxy moves from its box at the tick to its box at the next
     tick. The test solves for the share of the tick in which the open ranges overlap on each axis and takes
     the common part: no step size enters it, so nothing tunnels at any speed or thickness. Boxes that only
     touch do not meet; boxes that overlap at the start of the tick meet at share 0. The earliest contact
     wins, then the lower index in the list of the course.
  3. **Order in a tick.** The steps A to F of TD-028 item 2 stay. No action starts in step C while a recovery
     runs. The volume of the tick (standing or sliding) is the one after step C. In step D the racer moves and
     is then swept, unless it is protected. A hit starts its recovery; in that tick the racer can no longer
     lose the ground or fall. Step E resolves landing, loss of ground and the fall. Step F ages the kept
     presses and then counts a running recovery or protection down, except in the tick that started it.
  4. **Minor and major hit.** A minor hit is a stumble: the racer keeps its place and its mode and runs on
     through the proxy; its forward speed is multiplied by `minor_hit_speed_factor` and eases back as always;
     kept presses, coyote time and queued lane shifts are dropped; a running lane change turns back if the
     proxy stands in the lane it leads to and not in the lane it came from, and goes on otherwise. A major
     hit is a crash: the racer is put at the place of the contact, on the ground and at rest, in the lane
     nearest to it, and waits (`Mode.RECOVERING`). When the wait ends it stands up in the lane nearest to its
     own in which a standing racer overlaps no proxy at that moment (of two at the same distance the one on
     the side of the centre of its own lane on which the racer lies, and the left one if it lies in that
     centre; its own lane if none is free): the safe placement of MASTER 9. For this choice a solid proxy
     that the volume only touches along the route counts as well (`PLACEMENT_TOLERANCE`, 10⁻⁹ m, a
     numerical tolerance and not a tunable): a racer that crashed head-on rests with its front on the face
     of the proxy, so it stands up beside a proxy that still stands there and not in front of it. A racer
     that crashed in a lane change lies between two lanes; the side rule makes the same crash to the left
     and to the right end alike, on the racer's side of a proxy beside it if the lane there is free, and
     never in a free lane beyond that proxy while the nearer one is free.
  5. **The sliding volume; no hold rule.** A slide pressed in tick p makes the volume low for exactly the
     ticks p to p + S - 1 (S = `seconds_to_ticks(slide_seconds)`). In tick p + S the racer stands for the
     whole tick, so a slide that ends under an overhead proxy is hit at share 0 of that tick. A second slide
     press inside the slide buffer starts the next slide in tick p + S and keeps the volume low.
  6. **Loss of ground, the fall, and a racer below the surface.** On a course the ground is missing inside the
     open footprint of a gap proxy; a gap replaces the `GroundProfile` that TD-028 item 6 expected a course to
     supply, and `GroundProfile` remains the ground of the free movement. The point of the racer at the end
     of a tick is tested against the gap as it is then (a gap is not swept: one that the point passes
     completely within one tick takes no ground). A racer on the ground that is inside leaves the ground
     with its coyote time, as in TD-028; one that comes down from a jump there does not land. The state
     notes the gap and `ground_lost_s`: the position before the move of that tick, or the near edge of the
     gap if that lies further back. A racer has **fallen** in the first tick that ends with it in the air, at
     or below the surface (within the landing tolerance), not rising and without coyote time; a jump that
     comes down in a gap therefore falls in that same tick at every tick rate. It is put at rest at the
     recovery anchor with the greatest position among those of its route at or behind `ground_lost_s` (the
     first of the list among equals; without one, at `ground_lost_s` in the lane it was moving to), and
     waits. An anchor ahead of the place of the fall is never used. Anchors are passed in as data; which
     ones a racer may use (the checkpoint rule of TD-005) is decided by the race. In the free movement
     (`step`) nothing changes: a racer below the surface keeps falling.
  7. **Durations and counters.** With a hit or fall in tick t, a recovery of R ticks and a protection of P
     ticks (`seconds_to_ticks` of 0.35 s, 1.2 s or 1.5 s, and of 0.75 s): the states after the ticks t to
     t + R - 1 are in the recovery and no action starts in the ticks t + 1 to t + R (a lane press is dropped;
     a jump or slide press lives only as long as its buffer); tick t + R ends the recovery; tick t + R + P
     ends the protection if the racer then overlaps no proxy, and otherwise the protection lasts tick by tick
     until it does not ("until safe if needed").
  8. **Protection and the spent proxy.** A racer in a recovery or in the protection is affected by no proxy:
     it is not swept and gaps count as ground. The proxy of the last hit or fall of a racer (the spent
     proxy) never affects that racer again until another proxy has caused a recovery. Together they give the
     rule of MASTER 9: the same proxy does not hit twice at the place of a recovery, also when a blocker on a
     schedule comes back to it, and the gap of a fall is crossed like ground after the respawn behind it. A
     step reads the state of one racer only: racers never block each other.
  9. **Plan value.** The pack gives the durations and no number for the "momentum loss" of a minor hit:

     | Tunable | Value | Reason for the starting value |
     |---|---|---|
     | `minor_hit_speed_factor` | 0.5 | Half of the forward speed is kept. At the base speed the eased acceleration of TD-028 item 8 brings the racer back to full speed in about 0.8 s, and the stumble costs about 1.4 m against a clean run (both computed from the continuous curve, not measured and not tuned by play) |

  10. **Shapes.** `resources/obstacles/` holds one shape per kind of hazard, at the origin of a lane; a course
      places copies (`CollisionProxy.placed`). The sizes are plan values, chosen so that each shape is the
      hazard that its tag names (`tests/data/test_obstacle_data.gd`): the low barricade is lower than a jump
      and a jump is above it for longer than the racer needs to pass it; a slide passes under the overhead
      sign and a standing racer does not; nothing but a lane change avoids the full blocker, and the lanes
      beside it stay free; the gap is as wide as a lane and shorter than a jump at the base speed.

      | File | Id | Tags | Along the route | Across the route | Height | Schedule |
      |---|---|---|---|---|---|---|
      | `low_barricade.tres` | 1 | `low` | -0.2 to 0.2 m | -1.0 to 1.0 m | 0.0 to 0.6 m | none |
      | `overhead_sign.tres` | 2 | `overhead` | -0.2 to 0.2 m | -1.0 to 1.0 m | 1.0 to 3.0 m | none |
      | `full_blocker.tres` | 3 | `blocks` | -0.5 to 0.5 m | -1.0 to 1.0 m | 0.0 to 3.0 m | none |
      | `gap.tres` | 4 | `gap` | -2.5 to 2.5 m | -1.1 to 1.1 m | not used | none |
      | `scheduled_blocker.tres` | 5 | `blocks`, `major` | -0.5 to 0.5 m | -1.0 to 1.0 m | 0.0 to 3.0 m | the table below |

      | Value of the schedule of `scheduled_blocker.tres` | Value | Meaning |
      |---|---|---|
      | `start_seconds` | 0.5 s | The blocker rests until then |
      | `travel_seconds` | 2.0 s | One way; 12 m/s against the racers |
      | `delta_s` | -24.0 m | Towards the start of the route |
      | `delta_lateral` | 0.0 m | It stays in its lane |
      | `delta_height` | 0.0 m | It stays on the ground |
      | `returns` | true | Back and forth without end |

  11. **What the integrator reports.** `MovementIntegrator.step_on_course` returns the events of the tick
      (`HIT_MINOR`, `HIT_MAJOR`, `FELL`, `RECOVERY_ENDED`, `PROTECTION_ENDED` beside those of TD-028) and
      fills a `StepReport` with the tick, the proxy id, the share of the tick and the position of a contact,
      and the anchor of a fall, as plain data. Task `01-race-simulation` turns them into race events.
- **Alternatives.** Testing the volume at the end of each tick only: rejected by TD-004, a thin or fast proxy
  would be passed. Sub-steps inside a tick: rejected, the linear solution is exact and costs one test per
  proxy near the racer. A hold rule that keeps a racer low while it is under an overhead proxy: rejected, it
  would make every overhead proxy passable by one slide of any length and hide a slide that started too
  early. Pushing a racer back out of a solid proxy after a minor hit: rejected, it would move a racer
  backwards and could push it into another proxy; the stumble runs through and the protection lasts until the
  racer is clear. A list of every proxy that has hit a racer: not chosen for Phase 01, see the consequences.
  Sweeping the point of the racer against gaps: not chosen, a racer that steps over a crack shorter than the
  way of one tick should not fall, and the coyote time already forgives more than that.
- **Consequences.** `MotionState` grows from 122 to 163 bytes; the pinned hashes of the free run change on
  purpose, while the same hashes over the first 122 bytes of every state keep the values of task
  `01-sim-core-movement`, which shows that the free movement is unchanged. The state remembers **one** spent
  proxy: a racer that falls into a gap, is then hit by another proxy between its anchor and that gap, and
  reaches the gap again falls again (KI-042). Solid proxies never move a racer back, so only a fall can
  repeat; the validation of a course by task `01-race-simulation` must refuse a proxy between a gap and the
  anchor that serves it. A course must also give every proxy its own id (`HazardField.problems()`), keep its
  anchors clear of proxies, and make a gap longer than the way of a few ticks. A crash that finds no free
  lane keeps the racer in its lane under protection until the proxy is gone or passed. The cost of a step on
  a course is not measured here: task `01-race-simulation` measures it on the first course (TD-004 item 6).
- **Status.** Decided; implemented by task `01-collision-recovery`. `minor_hit_speed_factor` and the sizes of
  the shapes are starting values.
- **Links.** 01 "Baseline movement", "Perfect actions"; MASTER 9; 09 tier A; TD-004, TD-005, TD-007, TD-028,
  TD-029, TD-032; TR-01; KI-042; `docs/ARCHITECTURE.md` sections 4.12, 4.14 and 4.15; `tests/movement/`;
  `tests/data/test_movement_defaults.gd`, `tests/data/test_obstacle_data.gd`;
  `development/autonomy/evidence/01-collision-recovery/COMMANDS.md`.

### TD-032 Cross-check of the sweep against hand-computed cases (TD-004 item 6, first part)

_Appended by task `01-collision-recovery` on 2026-12-23. It records the confirmation that TD-004 item 6 asks of
Phase 01 for the sweep. Step cost and replay cost, the other parts of that item, are measured by task
`01-race-simulation` on the first course._

- **Context.** TD-004 item 6: "Phase 01 confirms the approach on the first greybox course: step cost, replay
  cost, and a cross-check of the sweep against hand-computed cases at base speed and at the speed cap." The
  collision code is the project's own and needs thorough tests (TR-01).
- **Decision.**
  1. **The formulas.** Time is counted in ticks from the start of tick 0, as a number with a fraction. A racer
     that starts at s = 0 and holds the speed v moves d = v · tick length per tick; its front, half a racer
     length L/2 ahead, reaches the near face of a proxy at `face` after t_in = (face − L/2) / d ticks, and
     for a proxy that moves e per tick against the racer from tick T on, after
     t_in = (face − L/2 + e · T) / (d + e) ticks. A hit at t_in happens in tick floor(t_in), after the share
     frac(t_in) of that tick. The last tick in which the avoiding action can start is:
     - low barricade of height h: floor(t_in − a), where a jump is above h from a ticks after its start on:
       a = j + (h − h_j) / (h_j+1 − h_j) for the samples h_j < h ≤ h_j+1 of the parabola of TD-028 item 6;
     - overhead sign: floor(t_in), because the volume is low from the start of the tick of the slide press;
     - full blocker of half width B in the lane of the racer: floor(t_in − f · C) with f = (B + W/2) / G for
       the racer width W, the lane width G and the C ticks of a lane change;
     - blocker on a linear schedule: the same, with the second form of t_in.
  2. **The cases.** `tests/movement/test_sweep_cases.gd` derives these numbers from the tunables and the
     shapes of `resources/obstacles/`, places each shape so that t_in is half a tick past one second, and
     runs each case twice: with the action in the last safe tick, and one tick later. Values of the 16 cases
     (the same at 12 and at 18 m/s unless two are given; printed once by the suite, evidence section 4.4):

     | Hazard | Ticks per second | Near face at 12 / 18 m/s | t_in | Lead of the action | Last safe tick | Hit tick, share |
     |---|---|---|---|---|---|---|
     | Low barricade | 60 | 12.4 / 18.45 m | 60.5 | a = 4.059 | 56 | 60, 0.5 |
     | Low barricade | 120 | 12.35 / 18.375 m | 120.5 | a = 8.116 | 112 | 120, 0.5 |
     | Overhead sign | 60 | 12.4 / 18.45 m | 60.5 | 0 | 60 | 60, 0.5 |
     | Overhead sign | 120 | 12.35 / 18.375 m | 120.5 | 0 | 120 | 120, 0.5 |
     | Full blocker | 60 | 12.4 / 18.45 m | 60.5 | f · C = 5.909 | 54 | 60, 0.5 |
     | Full blocker | 120 | 12.35 / 18.375 m | 120.5 | f · C = 11.227 | 109 | 120, 0.5 |
     | Scheduled blocker | 60 | 18.5 / 24.55 m | 60.5 | f · C = 5.909 | 54 | 60, 0.5 |
     | Scheduled blocker | 120 | 18.4 / 24.425 m | 120.5 | f · C = 11.227 | 109 | 120, 0.5 |

  3. **Result.** In all 16 cases the action started in the last safe tick clears the proxy (no hit, the
     racer ends beyond it, no spent proxy), and the action started one tick later is hit in tick
     floor(t_in) by that proxy, with the reported share within 10⁻⁶ of frac(t_in) and the reported position
     within 10⁻⁶ m of d · t_in. The sweep agrees with the hand computation at the base speed and at the speed
     cap, at 60 and at 120 ticks per second.
  4. **Beyond the hand cases.** `tests/movement/test_no_tunnelling.gd` compares 10,000 seeded random cases
     per tick rate (racer speed up to 18 m/s, proxy thickness down to 0.05 m, proxy speed up to 30 m/s
     against the racer, lane change, jump and slide in progress) with a reference that the suite computes on
     its own by another method (resting boxes tested between the moments at which two faces pass). At 60
     ticks per second 3055 cases hit and 6945 miss, at 120 ticks per second 3225 and 6775; no case differs
     from the reference in whether or when it hits, and 165 and 26 of the hits overlap at neither end of
     their tick, so a test of the end positions alone would have missed them (evidence section 3.2).
     `tests/movement/test_lane_change_hits.gd` checks the tick and the swept position of a hit during a lane
     change in both directions and with a queued second shift. `tests/movement/test_hazard_run.gd` pins the
     state hashes of a scripted run with every hit type per tick rate.
- **Alternatives.** Comparing the sweep with Jolt shape casts: rejected by TD-004 (no gameplay result may
  depend on a Jolt query, and a physics space cannot be stepped by a test). Hand cases with tick numbers
  written into the suite: rejected, the numbers would hold for one tick rate and one set of tunables; the
  suite derives them by the formulas above.
- **Consequences.** A change of a movement tunable or of a shape moves the cases with it. A case that would
  sit within 0.15 ticks of a whole tick is placed at another share of a tick, because rounding and not the
  rule would decide it. The first part of TD-004 item 6 is confirmed; the item stays open for step cost and
  replay cost.
- **Status.** Decided; done by task `01-collision-recovery`.
- **Links.** TD-004 item 6, TD-028, TD-031; TR-01; 01 "Perfect actions"; `tests/movement/test_sweep_cases.gd`,
  `tests/movement/test_no_tunnelling.gd`, `tests/movement/hazard_kit.gd`;
  `development/autonomy/evidence/01-collision-recovery/COMMANDS.md` sections 3.2 and 4.4.

### TD-033 The race: tick 0, countdown and hard limit in ticks, the first race events, the rules of a race and the greybox course

_Appended by task `01-race-simulation` on 2026-12-24. It decides what `docs/ARCHITECTURE.md` section 4.10 left
to Phase 01 (the moment of tick 0, the first values of `RaceEvent.type`, the fields of the race state) and what
TD-031 left to the race (the events of a hit, of a fall and of the end of a recovery, the anchors that a racer
may use, the validation of a course). It applies TD-002 to TD-005, TD-007, TD-029 and TD-031 and changes none
of them. The start on a shared future tick and the finish grace of 04 stay Phase 05 work._

_Note added by task `02-flow-meter-boost` on 2026-12-25 (section 0). The text of this entry is unchanged. **The
field `RaceSetup.speed_multipliers` of item 3 is superseded by TD-045:** the strongest multiplier of 01 now comes
from the FLOW state of the racer, and the per-racer set-up value that the tests need is `RaceSetup.speed_scales`,
which is no FLOW source. The catalogue of item 5 gains the eight FLOW types of TD-047 after its seven, and the
snapshot of version 1 is replaced by version 2 (TD-047)._

- **Context.** TD-002 item 1 says that the tick number "starts at 0 in every race", and not which moment tick
  0 is. 04 "State machine": "Start on shared future authoritative tick, not a local UI countdown callback" and
  "Race ends when all racers finish or after a proposed 12-second grace following first finish, with a hard
  limit (e.g. 110 seconds) if nobody finishes"; 08 section 4, row "Start grid": "Authoritative countdown; big
  centred 3/2/1/GO appears briefly then clears"; 03 "Progress and finish" and MASTER 8 are quoted by TD-005;
  04 "Authority and replication": "Add race event stream for announcers: event ID, type, tick, actor/target
  IDs, place before/after, context, magnitude and visibility". Plan section 4.4 fixes the content of the one
  greybox course and "one to four racers with independent speed and non-blocking bodies". The pack gives no
  length of the countdown, no order of the events inside a tick and no layout of a greybox course.
- **Decision.**
  1. **Tick 0 and the countdown.** Tick 0 is the first tick of the countdown. The countdown lasts
     C = `seconds_to_ticks(countdown_seconds)` ticks; the duration is data of the course (3.0 s: 180 ticks at
     60 ticks per second, 360 at 120). In the ticks 0 to C − 1 nobody moves, every press is dropped (none is
     kept for the start) and no event is published. Tick C is the first racing tick (GO): its step publishes
     `race_started` and moves the racers for the first time. `RaceState.start_tick` holds C. The **race
     time** of a tick is `tick − C`: proxies and their schedules (TD-031 item 1), the hard limit and the times
     of the recorded input scripts are counted in race time, so a change of the countdown moves no hazard
     against the racers. With the countdown inside the tick count a whole race is one sequence of steps,
     which a test, a replay and a client run in the same way, and a snapshot taken in the countdown has a
     tick.
  2. **End and hard limit.** The limit is L = `seconds_to_ticks(time_limit_seconds)` racing ticks, data of
     the course (110.0 s from 04: 6,600 ticks at 60 ticks per second, 13,200 at 120). The race ends in the
     tick in which the last racer finishes (`race_ended` with the tag `all_finished`), or in the racing tick
     L − 1, the last tick of the limit (`race_ended` with the tag `time_limit`). Racers that have not
     finished by then are marked `did_not_finish` and keep their place by progress (item 4). After the end a
     step returns no event and changes nothing. The finish grace of 04 ("a proposed 12-second grace following
     first finish") and the start of the countdown on a shared future tick are not built: both belong to the
     match state machine of Phase 05.
  3. **Racers and inputs.** A race has one to four racers in the slots 0 to 3 (`RaceSetup.racer_slots`, in
     rising order). Each starts at rest at the start of the route, in the start lane that the course gives
     its slot. A step moves the racers one after the other in slot order, each by
     `MovementIntegrator.step_on_course` with its own input; the step of a racer reads the state of that
     racer only, so bodies do not block each other (01: "Racers do not hard-body block one another") and the
     order changes no result. `inputs[slot]` is the input of a racer for the tick that is simulated; a
     missing entry, null, or a frame whose `tick` is another tick is no input. Each racer has its own
     forward speed: `RaceSetup.speed_multipliers` holds one multiplier per racer (empty means 1.0 for all).
     It is a set-up value that stands in for "the strongest multiplier" of 01 until FLOW exists; Phase 02
     replaces it. A racer that has finished takes no input and gets the multiplier 0: it runs out and stops
     on the surface behind the gate.
  4. **Progress, finish and ranking (TD-005 on one route).** The gates are the checkpoints in order and then
     the finish gate; stage i ends at gate i. A racer crosses a gate in the tick that moves it from before
     the gate to the gate or beyond it (`s0 < gate <= s1` for the positions before and after the tick), and
     only the gate that ends its own stage counts: a racer that stands beyond a gate without having crossed
     it has not passed it, its stage does not advance and it cannot finish. `stage_index` is the number of
     checkpoints crossed in order; `stage_progress` is the position between the start of the stage and its
     gate, mapped to 0 to 1; `stage_entry_tick` is the tick of entering the stage. The **finish** is the
     crossing of the finish gate by a racer of the last stage: `finish_tick` is the tick of the crossing and
     `finish_fraction` = (gate − s0) / (s1 − s0), above 0 and at most 1, the share of the way of that tick
     after which the gate was reached. The **finish order** is the order of finish tick, then fraction, then
     slot, and it is authoritative (03). The **live ranking**, computed after every racing tick: finished
     racers first, in finish order; the others by stage, then mapped progress, then the earlier tick of
     entering the stage, then slot. No rule uses a world position (MASTER 8).
  5. **Recovery and the stages.** For each racer the race passes to the integrator the anchors whose
     position is at most the gate that ends the stage of that racer; the integrator picks among them the
     last one at or behind the place where the ground was lost (TD-031 item 6). So a fall never puts a racer
     ahead of its last valid progress and never beyond its next checkpoint. A racer that is put behind the
     start of its stage keeps its stage, with progress 0. A minor or a major hit never moves a racer beyond
     the way of its tick (TD-031 item 4).
  6. **Events.** The catalogue of Phase 01 holds seven types, listed here in the order in which the events
     of one tick are published. Inside a type the events follow the racer slot; `finished` follows the
     finish order (fraction, then slot). Ids start at `RaceSetup.first_event_id` and rise by one per event in
     that order, so they increase inside a tick, inside a race and, with the first id of the next race set
     by the match, inside a match (07). Every event carries match id, race id and tick, is `CONFIRMED` and
     visible to all.

     | Type | Published in the tick | Actor | `magnitude` | `place_after` | `context_tags` |
     |---|---|---|---|---|---|
     | `race_started` | The first racing tick, `start_tick` | none (-1) | 0 | 0 | none |
     | `checkpoint_passed` | That moves the racer to its checkpoint gate or beyond it | the racer | Number of the checkpoint, from 1 | Its live place after the tick | none |
     | `hit` | In which the racer volume met a solid proxy and the recovery started | the racer | Id of the proxy | 0 | `minor` or `major`, then the kind tag of the proxy (`low`, `overhead` or `blocks`) |
     | `fell` | In which the racer fell and was put at its recovery anchor | the racer | Id of the gap | 0 | none |
     | `recovered` | In which the recovery ended (the ticks of 0.35 s, 1.2 s or 1.5 s after it started) | the racer | Id of the proxy that caused the recovery | 0 | one of `minor`, `major`, `fall` |
     | `finished` | That crossed the finish gate | the racer | Race time in seconds: (race tick + crossing fraction) times the tick length | Its finishing place | none |
     | `race_ended` | In which the last racer finished, or the last tick of the hard limit | none (-1) | 0 | 0 | `all_finished` or `time_limit` |

     The catalogue is a table of constants of the simulation layer (`RaceEvents` in `scripts/race`): seven
     keys and five tags that the simulation itself names. A data file for it comes with the commentary
     rules of Phase 09; later phases append their types and never rename one. `RaceEventBus` hands each
     confirmed event to its subscribers once and in id order: an event whose id is not above the id of the
     last delivered event is dropped (a repeated id, or an event that arrives after a later one), and so is
     an event that is not `CONFIRMED`. One bus serves a whole match.
  7. **State, copy, snapshot and restore.** `RaceState` holds the match id, the race id, the phase
     (`COUNTDOWN`, `RACING`, `ENDED`), the tick, the start tick, the id of the next event, the racers and the
     ranking; a `RacerState` holds the slot, the `MotionState` (TD-028, TD-031) and the progress fields of
     item 4 with `finished` and `did_not_finish`. Every field is part of the canonical bytes (TD-029).
     `copy_state_to` fills an object that the caller owns, so a caller that changes it does not change the
     race. `snapshot()` is the version (`SNAPSHOT_VERSION` = 1, as s32) followed by the bytes of the
     `RaceState`: 282 bytes for one racer, 969 for four. `state_hash()` is the project-owned hash of these
     bytes. `restore` takes a snapshot of a race with the same set-up; it refuses another version, another
     match or race, another start tick, another number of racers or other slots, a stage that the course
     does not have, a ranking that is not every racer once, a phase that does not fit the tick, a negative
     tick or event id, and bytes that end early or go on, and leaves the state unchanged then. The set-up
     is not part of a snapshot: the tunables, the course and the multipliers are converted once at set-up
     and must be equal on both sides. The id of the next event is state, so a replay after a restore gives
     the events the ids of the first run. What `restore` does not check is listed in `docs/ARCHITECTURE.md`
     section 4.10.
  8. **Course data, world mapping and validation.** `RaceCourse` is a typed Resource under
     `resources/maps/`: one straight route with lanes, hazards placed in rows, checkpoint gates, a finish
     gate, recovery anchors and the two durations of items 1 and 2. A row is a position along the route
     (`row_s`) and one character per lane (`row_cells`): `.` for a free lane, or a key of `shape_keys` that
     places a copy of a shape of `resources/obstacles/` (TD-031 item 10) at that position in the centre of
     that lane. The proxy of row r (counted from 0) in lane l has the id (r + 1) · 10 + l.
     `centerline_transform` is the one function that turns track-local coordinates into world coordinates
     (`to_world` uses it); no step calls it, and a curved route of Phase 03 changes that function and
     nothing else. `problems()` refuses a course on which no race can run, and `RaceSimulation.setup`
     refuses a set-up with such a course: values that are not finite; no lane; a width or a duration that
     is not positive; gates that are not in rising order at least 1 m apart; a finish gate beyond the
     surface; a missing or unknown start lane; rows that do not fit the lanes or name an unknown shape; a
     proxy that reaches behind the start or over the finish gate; an anchor that is off the course or
     nearer than 1 m to the reach of a proxy in its lane; a gap without an anchor at or behind it; and a
     proxy between a gap and the anchor that serves it. The last rule is the validation that TD-031 asked
     for: the repeated fall of KI-042 cannot happen on a course that a race accepts. A set-up is also
     refused if two proxies share an id (`HazardField.problems()`) or if the lanes of the course are not
     the lanes of the movement tunables.
  9. **The greybox course** `resources/maps/greybox_course.tres`. The lanes and the hard limit are pack
     values; every other value is a plan value of this entry, a starting value that is not tuned by play.
     `tests/data/test_course_data.gd` compares the file with the pack and with this table.

     | Value | In the data file | Reason |
     |---|---|---|
     | `course_id` | `greybox_01` | The name by which a recorded input script names its course |
     | `lane_count` | 5 | MASTER 6: "Five lanes as default" |
     | `lane_width_m` | 2.2 m | 01 "Baseline movement": lane width 2.2 m |
     | `route_length_m` | 760.0 m | 40 m of surface behind the finish gate, on which a finished racer runs out |
     | `finish_s` | 720.0 m | 60 s at the base speed of 12 m/s and 40 s at the cap of 18 m/s, before the eased start is added. Plan section 4.4 asks for at least 600 m, the task for a clean run of 45 to 75 s at 12 m/s |
     | `checkpoints` | 190.0, 370.0 and 550.0 m | Four stages of 190, 180, 180 and 170 m. Each gate lies at least 10 m from the rows of hazards before and behind it |
     | `start_lanes` | 2, 1, 3 and 0 | For the slots 0 to 3: slot 0 starts in the middle lane; lane 4 stays free at the start |
     | `countdown_seconds` | 3.0 s | 08: "3/2/1/GO". One second per count is a plan value: the pack gives no duration |
     | `time_limit_seconds` | 110.0 s | 04: "hard limit (e.g. 110 seconds)" |
     | `anchors` | 195.0, 290.0, 375.0 and 555.0 m, each in lane 2 | One 5 m beyond each checkpoint gate, and one 7.5 m before the near edge of the gap (297.5 m). No proxy reaches nearer than 1 m to an anchor in its lane |
     | `row_s`, `row_cells` | 32 rows with 70 proxies: 24 low barricades, 22 overhead signs, 22 full blockers, 1 gap and 1 scheduled blocker | A row every 20 m from 40 to 700 m, none at 380, 440 and 660 m, and the row of the scheduled blocker at 424 m. The gap is the row at 300 m in lane 2 (id 142); the scheduled blocker starts in lane 2 (id 202) and moves by the schedule of TD-031 item 10 |

     Every row leaves at least one lane free. `tests/race/test_course_safe_options.gd` drives a racer past
     every proxy, starting in the lane of that proxy, at 12 and at 18 m/s and at both tick rates, and past
     the scheduled blocker in eight phases of its schedule: every hazard leaves a safe option at both
     speeds. The pack asks for hazard readability and fairness on the production map (03); this greybox
     course is a test course of Phase 01 and no part of Metro Madness.
  10. **Recorded input scripts and the clean-finish checker.** A `RaceInputScript` is a typed Resource
      beside the course (`resources/maps/greybox_scripts/`): the presses of one racer for one race, as
      times in seconds of race time with the action bits pressed then, and the course id, the slot, the
      race seed and the base speed that it was recorded with. `InputScriptPlayer` converts once per race:
      an entry at t seconds belongs to the tick C + round(t · ticks per second), and entries of one tick
      are pressed together. One script therefore serves both tick rates (plan section 3, convention 2).
      The folder holds 14 scripts: `clean_01` to `clean_10` (ten different races with the seeds 20261201
      to 20261210, every slot used), `clean_18` (recorded with the base speed set to the cap of 18 m/s
      through the tunables), and the three recovery scenarios `recovery_minor` (it runs into the low
      barricade 12), `recovery_major` (into the scheduled blocker 202) and `recovery_fall` (into the gap
      142). The tool `tests/race/record_scripts.gd` wrote them; its pilot looks ahead on the course and
      presses in time. The pilot is a test tool (plan risk P12) and not an AI of the game: the baseline
      bot is Phase 04 work. The files are committed data. `CleanFinishChecker` applies the definition of
      plan section 4.1 to one racer of one race: it is called after every step from the first countdown
      tick on, and counts the checkpoints in order, hits, falls, recoveries, racing ticks without
      progress and ticks that end inside a solid proxy, and takes the state hash after every 60th tick
      and at the end. The engine errors and the second run are supplied by the caller (`verdict`),
      because the simulation layer has no logger. The ten-finish command of plan section 4.4,
      `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<file>`, runs the ten clean
      scripts one after another in one process, each twice, writes one JSON line per race and exits with
      0 only if all ten are clean (1 otherwise, 2 for wrong arguments).
  11. **What a race without input does on this course.** Four racers without any input **finish**: at 60
      ticks per second the race ends with `all_finished` after 65.583 s of race time (slot 0 took 13 hits
      and one fall, the slots 1 to 3 took 14 hits each), at 120 after 65.558 s. A hit of a proxy of the
      rows is a minor hit, which does not stop a racer (TD-031 item 4), and the gap is crossed like ground
      after the one fall (TD-031 item 8). The hard limit is therefore not reached at the base speed
      without input. Two tests show the limit: a copy of the course with a limit of 8 s, and the unchanged
      course with its 110 s and four racers at 0.5, 0.4, 0.3 and 0.2 of the base speed.
- **Alternatives.** Tick 0 as the first racing tick, with the countdown outside the simulation: rejected,
  the countdown would need a second clock, a state in the countdown would have no tick to restore, and 04
  wants the start on an authoritative tick and not from a UI callback. Tick 0 at the start of loading:
  rejected, phases outside a race have deadlines on a host clock (Phase 05) and the tick starts at 0 in
  every race (TD-002). Schedules counted from tick 0: rejected, a change of the countdown would move every
  scheduled hazard against the racers. A gate that counts as passed once a racer is beyond it: rejected,
  TD-005 asks for the crossing in order, and a state placed beyond a gate would pass it. One event per
  count of the countdown: not built, the presentation derives the count from `tick` and `start_tick` of the
  state it reads. A list of proxies instead of rows: not chosen for a hand-authored course, the rows can be
  read and checked by eye, and Phase 04 replaces them by a generated manifest. Recorded scripts with tick
  numbers: rejected by plan section 3 (a script would hold for one tick rate).
- **Consequences.** A clean run at the base speed finishes in tick 3794 at 60 ticks per second and in tick
  7589 at 120, after 60.24 s of race time; `clean_18` finishes in tick 2594 and 5189, after about 40.2 s.
  All ten clean scripts finish in the same tick with the same fraction: a lane change, a jump and a slide do
  not change the forward speed in Phase 01, so ten clean runs on one straight route take the same time; the
  scripts differ in their lanes and actions (the state hashes of every 60th tick differ for every pair).
  FLOW, boost and slipstream of Phases 02 and 03 end that. Racers at the same speed can finish in one tick
  with fractions that differ only by rounding; the rule (tick, fraction, slot) decides them as it stands,
  and whether fractions are compared with a tolerance is left open (`docs/ARCHITECTURE.md` section 4.10).
  The pinned hashes of `tests/race/test_race_determinism.gd` and `tests/race/test_recorded_scripts.gd`
  change whenever a rule, a tunable, a shape, the course, a script or the byte layout changes on purpose
  (`docs/TESTING_GUIDE.md` section 9.3); a recorded script that such a change breaks is recorded again by
  the tool. A course of a later phase must pass `problems()`, the generated ones of Phase 04 included. Of
  RaceManager (`docs/ARCHITECTURE.md` section 2.2), gathering the inputs of human racers for each tick is
  not built here: it comes with the driver and input tasks of Phase 01.
- **Status.** Decided; implemented by task `01-race-simulation`. The countdown length, the layout of the
  greybox course and its anchors are starting values. The start on a shared future tick and the finish
  grace are pending for Phase 05.
- **Links.** 03 "Progress and finish"; 04 "State machine", "Authority and replication"; 07 (event ids);
  08 section 4; MASTER 6, 8 and 9; plan sections 3, 4.1 and 4.4; TD-002, TD-004, TD-005, TD-007, TD-029,
  TD-031, TD-034; KI-042; `docs/ARCHITECTURE.md` sections 4.1, 4.4, 4.6, 4.7, 4.10, 4.16 and 4.17;
  `tests/race/test_race_simulation.gd` (`test_the_countdown_moves_nobody_and_drops_every_press`,
  `test_the_countdown_and_the_limit_follow_the_data_of_the_course`,
  `test_a_race_without_input_ends_at_the_hard_limit_ranked_and_not_finished`,
  `test_slow_racers_without_input_meet_the_limit_of_the_data_file`), `tests/race/test_race_progress.gd`,
  `tests/race/test_race_events.gd`, `tests/race/test_race_event_bus.gd`, `tests/race/test_race_course.gd`,
  `tests/race/test_course_safe_options.gd`, `tests/race/test_recorded_scripts.gd`,
  `tests/data/test_course_data.gd`; `development/autonomy/evidence/01-race-simulation/COMMANDS.md`
  (the race without input: section 5.5) and `finish_runs.jsonl` there.

### TD-034 A race is reproducible on the reference PC (A-048); step cost and replay cost on the greybox course (TD-004 item 6, the rest)

_Appended by task `01-race-simulation` on 2026-12-24. It records the evidence for A-048 (which supersedes
A-022) and for A-049 (which supersedes A-024), and the two measurements that TD-004 item 6 and TD-032 left
open. It changes no decision. The tick rate (TD-002 item 7) is decided by task `01-input-latency-tick-rate`,
which measures the cost inside a rendered frame._

- **Context.** TD-004 item 5: "The same build, seed and inputs give the same state hash on one machine; tests
  assert it from Phase 01 (A-022)". TD-004 item 6: "Phase 01 confirms the approach on the first greybox
  course: step cost, replay cost, and a cross-check of the sweep against hand-computed cases at base speed
  and at the speed cap"; the cross-check is TD-032. TD-002 item 7 asks for the "step cost for four racers"
  and the "cost of replaying a prediction window"; `SimulationConfig.max_replay_ticks` is 30 (proposed).
  TR-02 and TR-03 are the risks behind both.
- **Decision.**
  1. **Determinism (A-048, TD-004 item 5).** Confirmed for the pinned engine on the reference PC, at 60 and
     at 120 ticks per second:
     - `tests/race/test_race_determinism.gd` runs one race of four racers on the greybox course twice in
       one process (slots 0 to 3 driven by `clean_01`, `clean_05`, `clean_07` and `clean_09`). Both runs
       give the same state hash after every 60th tick and at the end, and the values are pinned per rate:

       | Ticks per second | Hash at the end | Hash over the hashes of every 60th tick and the end |
       |---|---|---|
       | 60 | `6bc9e1efe0d7b5e4` | `2714efda04ce03df` |
       | 120 | `5038ff0b10357d6d` | `586762fff1c8f973` |

     - In the same suite six snapshots of that race (before tick 0, in the countdown, before the first
       and the last press, in the middle and before the end) are each restored into a new `RaceSimulation`
       with the same set-up and replayed for `max_replay_ticks` = 30 ticks, twice: every replayed tick has
       the state hash and the events, with their ids, of the first run.
     - `tests/race/test_recorded_scripts.gd` pins the state hash at the finish of each of the 14 recorded
       scripts per rate and runs each clean script twice with equal hashes.
     - From process to process: the pins were printed by one process and are met by every later run, and
       the ten-finish command gave the same ten lines, in every character, in two processes
       (`COMMANDS.md` section 5.2).
     - The cost tool restored and replayed 814 snapshots of whole races; none ended in another state hash
       than the first run (`wrong_replays=0` in `step_cost.log`).
     A hash that changes without a change on purpose is a defect, and a pinned value is never re-pinned
     without saying why in the evidence of the task (TD-029 item 6).
  2. **Step cost and replay cost (A-049; TD-004 item 6; TD-002 item 7).** Measured by
     `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=<file>` on the greybox course,
     five runs of a whole race per workload, the time of `step` alone. **These are headless editor-binary
     numbers, not frame times:** the editor binary in its debug build ran the scripts, nothing was drawn
     and no frame was made.

     | Workload | Racers | Microseconds per step at 60 ticks per second (median; least to most of five runs) | At 120 ticks per second |
     |---|---|---|---|
     | One racer, `clean_01` | 1 | 20.97 (18.44 to 21.57) | 21.24 (20.56 to 21.68) |
     | Four racers, four recorded scripts | 4 | 71.09 (67.84 to 73.24) | 68.54 (67.31 to 69.51) |
     | Four racers without input (13 to 14 hits each) | 4 | 65.51 (61.05 to 73.11) | 69.12 (67.47 to 70.60) |

     | `restore`, then a replay of 30 ticks | Racers | Snapshot | `restore` alone (median) | With the replay: median | 95th percentile | Most |
     |---|---|---|---|---|---|---|
     | 60 ticks per second, 207 snapshots | 1 | 282 bytes | 53 µs | 698 µs | 835 µs | 1039 µs |
     | 60 ticks per second, 207 snapshots | 4 | 969 bytes | 160 µs | 2320 µs | 2845 µs | 4302 µs |
     | 120 ticks per second, 200 snapshots | 1 | 282 bytes | 53 µs | 700 µs | 830 µs | 1073 µs |
     | 120 ticks per second, 200 snapshots | 4 | 969 bytes | 160 µs | 2343 µs | 2755 µs | 4291 µs |

  3. **Reading.** A step of four racers costs about 0.07 ms in this build: 0.4 % of the tick interval at
     60 ticks per second (16.67 ms) and 0.8 % of the interval at 120 and of an 8.33 ms frame. The cost of
     a step does not depend on the tick rate; a second of race time costs twice as much at 120 ticks per
     second. A `restore` with a replay of 30 ticks of four racers costs 2.3 ms in the median and 4.3 ms at
     most, which is 28 % and 52 % of an 8.33 ms frame. The window of 30 ticks is half a second at 60 ticks
     per second and a quarter of a second at 120.
  4. **What is confirmed.** TD-004 item 6 is complete with TD-032: the project-owned integrator and sweep
     run a race of four on the first course at a cost that is small against the tick interval, and a
     restored race replays exactly. The step cost gives no reason against either tick rate. The replay
     cost does not settle TR-03: a client replays its own racer, and how many racers and ticks a
     correction replays inside one frame is decided with the prediction of Phase 05, where the bound
     `max_replay_ticks` is confirmed or lowered; the AI look-ahead of Phases 04 and 07 adds its own cost.
- **Alternatives.** Timing the cost inside the default test run: rejected, tests are deterministic (TD-013)
  and section 4 allows no benchmark duration inside `tests/run_all.gd`; the tool is run on demand and its
  log is evidence. Timing single calls of `step`: not chosen, the clock has a resolution of one microsecond;
  a whole race is timed and divided by its steps. Comparing hashes between the editor binary and an exported
  build: not done here, see below.
- **Consequences.** **Unverified:** the same hashes in an exported build, on another engine version or
  build, and on another machine or processor (no other machine exists, KI-003; equality across machines is
  neither assumed nor required, TD-004 item 5 and A-023); the cost in an exported release build and as a
  share of a rendered frame, which task `01-input-latency-tick-rate` measures (plan section 5, task 8). The
  simulation of Phase 01 has no FLOW, no pickups, no AI and one course: the cost is measured again when they
  exist. KI-013 is updated: the determinism that the design needs is the one of the project's own
  simulation, which is tested; that of Jolt stays unverified and nothing depends on it (TD-004 item 4).
- **Status.** Decided; done by task `01-race-simulation`. A-022 and A-024 are superseded by A-048 and
  A-049. TR-02 is handled for one machine by the suites named here; TR-03 stays open.
- **Links.** TD-002 item 7, TD-004 items 5 and 6, TD-006, TD-029, TD-032, TD-033; A-048, A-049; TR-02,
  TR-03; KI-003, KI-013; `tests/race/test_race_determinism.gd`, `tests/race/test_recorded_scripts.gd`,
  `tests/race/step_cost.gd`, `tests/race/finish_runs.gd`; `step_cost.log`, `finish_runs.jsonl` and
  `finish_runs_120.jsonl` in `development/autonomy/evidence/01-race-simulation/`; `COMMANDS.md` there,
  sections 4.5 and 4.7 (the pins), 5.2 and 5.3 (the ten finishes) and 5.5 (the cost).

### TD-035 Input map: the ten actions of 01 with their defaults (addition to `project.godot`)

_Appended by task `01-playable-race-loop` on 2026-12-24. It applies TD-024 and takes the input-map half of
KI-017. It changes no earlier entry and no existing line of `project.godot`._

- **Context.** 01 "Inputs" lists ten actions with a keyboard and a controller default each; MASTER 6 repeats
  the keys. The project defined no input action (KI-017). TD-024: "An input map (Phase 01) names each of its
  `input/<action>` keys in its entry." The review of task `00-executable-baseline` found that the settings
  test accepted a key that an entry merely mentions (KI-038).
- **Decision.**
  1. Ten keys are **added** to `project.godot` by task `01-playable-race-loop`: `input/lane_left`,
     `input/lane_right`, `input/jump`, `input/jump_context`, `input/slide`, `input/powerstep`, `input/boost`,
     `input/active_card`, `input/standings` and `input/options`. In the file they are a new section `[input]`
     of 366 lines (the section line, an empty line, 363 lines of values and an empty line), placed between
     the sections `[gui]` and `[input_devices]`, where the engine's own save puts the section. No existing
     line is changed: `git diff --numstat HEAD -- project.godot` prints `366 0`.
  2. The defaults are those of 01 "Inputs":

     | Action | Keyboard (physical key) | Controller (Xbox labels) | `InputFrame` bit |
     |---|---|---|---|
     | `lane_left` | A, left arrow | Left stick to the left (axis 0, value -1), D-pad left (button 13) | `LANE_LEFT` |
     | `lane_right` | D, right arrow | Left stick to the right (axis 0, value 1), D-pad right (button 14) | `LANE_RIGHT` |
     | `jump` | W, up arrow | none: 01 gives the controller one jump button | `JUMP` |
     | `jump_context` | Space | A (button 0) | `JUMP_CONTEXT` |
     | `slide` | S, down arrow | B (button 1) | `SLIDE` |
     | `powerstep` | E | Left bumper (button 9) | `POWERSTEP` |
     | `boost` | Shift | Right trigger (axis 5, value 1) | `BOOST` |
     | `active_card` | Q | X (button 2) | `ACTIVE_CARD` |
     | `standings` | Tab | Y (button 3) | none: an interface input |
     | `options` | Esc | Menu (button 6, the start button of the engine) | none: an interface input |

  3. Every event is stored for every device (`device` -1). A key is stored as a physical key code
     (`physical_keycode`), so that A, D, W and S keep their places on a keyboard with another layout. The dead
     zone of each action in the input map is 0.5, a **proposed** value: the engine uses it for its own action
     state; the sampler reads the axis itself and applies the dead zone of its settings (TD-037), whose default
     is the same 0.5.
  4. **The value text is the engine's own.** The evidence tool `make_input_map.gd` gives the ten actions to
     the engine as project settings and lets `ProjectSettings.save_custom` write them; the `[input]` section of
     that file is `input_section.txt`. The tool `insert_input_map.gd` inserts those lines into `project.godot`
     and adds nothing else. Engine 4.8 writes one property of an event per line, which is why ten actions are
     363 lines. Both tools, their commands and their output are in
     `development/autonomy/evidence/01-playable-race-loop/` (`COMMANDS.md` section 2).
  5. The built-in `ui_*` actions are not changed. Space therefore stays bound to `ui_accept` and `ui_select`
     as well; the input contexts keep race and menu input apart (TD-037; TR-15).
  6. **The settings test is tightened (KI-038).** A key of `project.godot` beyond the ten original ones counts
     as decided only if a `TD` entry adds it: the entry names the key in backticks, as `section/key` or as
     `section/key=value`, inside the sentence that holds the words "**added** to" followed by the name of
     the project file in backticks, as item 1 does and as TD-010, TD-012 and TD-021 do. A key that an entry
     names anywhere else is not counted: the suite shows it on `physics/common/physics_ticks_per_second`
     (TD-002) and on `debug/gdscript/warnings/unused_parameter` (TD-012). The suite also asserts the ten
     actions with their events and dead zone.
- **Alternatives.** Value text written by hand: rejected, its form belongs to the engine version. Logical key
  codes: rejected, the lane keys would move on another layout. A stick or D-pad default for jump and slide:
  not in 01. A list of allowed keys inside the suite: rejected by TD-024.
- **Consequences.** A later task that adds a setting writes the same sentence in its entry. Rebinding (Phase
  10) changes the input map at run time and saves it with the user settings, never in this file. **Unverified:**
  a physical controller (KI-007); the events of a controller are tested as injected events only.
- **Status.** Decided; applied by task `01-playable-race-loop`. The dead zone is proposed.
- **Links.** 01 "Inputs"; MASTER 6; TD-024, TD-037; KI-017, KI-038; TR-15;
  `tests/project/test_project_settings.gd`.

### TD-036 Boot hand-over to a registered target; the application shell of Phase 01; the place of `UserArgs`

_Appended by task `01-playable-race-loop` on 2026-12-24. It applies TD-008 and TD-014 and records the
mechanism that `docs/plans/PHASE_01.md` section 4.4 decided. It supersedes item 4 of TD-021 (the place of
`UserArgs`) and, in item 3 of TD-021, the words "without arguments the scene stays open". It names the way
that replaces the `override.cfg` step of TD-027 item 2 once it is verified in an exported build. It changes no
setting of the project file._

- **Context.** TD-021 made `scenes/boot/boot.tscn` the main scene and left open how the application shell is
  started. Plan section 4.4 of Phase 01 decided it: "`application/run/main_scene` is not changed. The boot
  scene stays the entry and hands over". TD-027 item 2 reaches the benchmark scene of an exported build
  through an `override.cfg` file that lies outside version control (KI-026) and named a boot argument as the
  better way. TD-008 asks for a shell without an autoload and without `SceneTree.change_scene_to_file`; TD-014
  for a debug module that is loaded by path in a debug build alone. The shared parser `UserArgs` lay in
  `scripts/boot`, a folder of the tools layer, to which presentation code may not refer (rule R9; KI-040).
- **Decision.**
  1. **The main scene stays the boot scene.** The value of `application/run/main_scene` is unchanged, in the
     editor and in an exported build alike.
  2. **When the boot scene hands over.** (a) Without any user argument: to the default target `race`.
     (b) With `--run=<target>`: to the registered target of that name. The registered targets are the table
     `RUN_TARGETS` of `scripts/boot/boot.gd`:

     | Target | Scene | What it is |
     |---|---|---|
     | `race` | `res://scenes/app/game_manager.tscn` | The application shell, which shows the race screen (items 6 and 7) |
     | `benchmark` | `res://scenes/benchmark/benchmark.tscn` | The benchmark scene with the arguments of `docs/BENCHMARKING.md` section 2 |

     A task that needs another target adds a row to that table, to this list by a note, and to
     `docs/TESTING_GUIDE.md`.
  3. **How it hands over.** The scene of the target is loaded and instantiated, gets the name `Target`, gets
     two members and is added as a child of the boot node: `user_args`, a new `UserArgs` of every argument
     except `--run`, in the order and with the text in which they were given (`UserArgs.without`), and
     `embedded`, the value of the boot scene itself. The signal `run_finished(exit_code, report_line)` of the
     target is connected and passed on. The boot node hides its background and its texts and ignores the
     mouse; its `_process` is off. **The boot scene judges none of the arguments that it passes on**: the
     target judges them and reports with its own marker (`BENCH_ERROR`, `SHELL_FAILED`). No script changes
     the scene through the scene tree (TD-008); `tests/architecture` scans for it.
  4. **What ends with `BOOT_FAILED` and exit code 1:** `--run` given twice, a target that is not registered,
     and a target whose scene does not load. The line names the known targets:
     `BOOT_FAILED unknown target: bogus (--run=<target> knows: benchmark, race)`.
  5. **`--smoke-frames=<n>` and `--capture=<path>.png` keep their behaviour** (TD-021 item 3). With any
     argument and without `--run` the scene stays the placeholder and judges its arguments as before, so an
     unknown argument still ends with `BOOT_FAILED`. Only the start without arguments has changed: it no
     longer leaves the placeholder open but starts the race.
  6. **The application shell** is `GameManager` (`scripts/app/game_manager.gd`, `scenes/app/game_manager.tscn`)
     as far as one race needs it. It builds the typed context `AppContext` (the user arguments, the
     `SimulationConfig` and `MovementConfig` data, the greybox course, `InputSettings`, the
     `InputContextState` of TD-037, the `SceneTransitionManager`, and the debug module or null), owns the
     `SceneTransitionManager` as a child node and shows the race screen `res://scenes/race/race_screen.tscn`
     through it. `SceneTransitionManager.show_scene(path, prepare)` instantiates a screen, lets the shell hand
     it the context before it enters the tree, and removes the screen before it; the shell above stays. The
     project has no autoload. The shell holds no race state and decides no gameplay result.
     Its arguments: none starts the playable greybox race; `--script-runs=<1..10>` together with
     `--out=<file>.jsonl` starts the scripted mode of item 7. It prints
     `SHELL_READY screen=race mode=<local|scripted> debug_tools=<loaded|none> tick_rate=<n> course=<id>`. A
     wrong argument, or data that does not load, prints `SHELL_FAILED <reasons>` and ends with exit code 1.
  7. **The scripted mode** (`ScriptedRaceRuns`, `scripts/app/scripted_race_runs.gd`) plays the recorded clean
     scripts `clean_01` to `clean_10` of `resources/maps/greybox_scripts/` in the race screen, one race after
     another in one process, by tick: the script gives the `InputFrame` of every tick, and the driver decides
     from the frame time how many ticks a frame steps. The set-up of each race is the one of the headless
     tool `tests/race/finish_runs.gd` (match 1, race 1, the seed, the slot and the recorded base speed of the
     script), so finish tick, fraction and hashes can be compared line by line. Each race is judged by
     `CleanFinishChecker`; the second run that plan section 4.1 asks for is a replay of the same set-up and
     inputs, stepped directly after the race has ended. One line `RACE_RUN <json>` per race is printed and
     written to the `--out` file: the keys of the headless log and `race_index`, `frames`, `ticks`,
     `max_ticks_in_frame`, `max_ticks_frame_end_tick`, `dropped_ticks`, `frames_drawn`, `nodes_at_start`,
     `nodes_at_end`, `viewport`, `time_scale`, `display`, `driver`, `wall_seconds`. The last line is
     `RACE_RUNS_SUMMARY races=<n> clean=<n> not_clean=<n> ... node_growth=<n> max_ticks_in_frame=<n>
     dropped_ticks=<n> time_scale=<x> display=<name> out=<path>`. **The exit code is 0 only if every race was
     clean and the node count did not grow.** A race that cannot be started ends the runs with
     `RACE_RUNS_FAILED <reason>`; an engine error that was logged during a race is printed as
     `RACE_RUNS_ENGINE_ERROR <script>: <text>` and makes that race not clean. The time scale is never
     changed, and a time scale other than 1 makes a race not clean, as does a rendered run that drew no frame.
  8. **The debug module** is `res://scenes/debug/debug_tools.tscn`. This path is the one reference into the
     tools layer that a presentation script holds (`GameManager.DEBUG_TOOLS_PATH`; the R9 scan of
     `tests/architecture` allows exactly this path in exactly this script, and no script outside
     `scripts/debug` names a class of that folder). The module is loaded only where
     `GameManager.debug_build_check` answers true. Its default is `Callable(OS, &"is_debug_build")`; a test
     puts its own answer there before the shell enters the tree. The shell keeps the module as a plain `Node`
     and uses it through `has_method` and `call` (`attach(context)`); the capture fixture switches the
     collision display on through `call` (`set_collision_display_visible`), and the key F3 toggles it.
     Phase 01 holds read-only tools only (plan section 4.4).
  9. **`UserArgs` is `scripts/app/user_args.gd`**, with its suite `tests/app/test_user_args.gd`. The boot
     scene, the benchmark, the shell, the capture fixture, `tests/run_all.gd` and the tools of `tests/race`
     use this one class. It gained `tokens()` (the arguments as they were given) and `without(name)` for the
     hand-over of item 3; nothing else of its behaviour changed.
- **Alternatives.** Pointing `application/run/main_scene` at the shell: rejected by the plan; the smoke check
  and the placeholder would need a second entry, and an exported build would still need a way to its
  benchmark scene. A scene path as the value of the argument: rejected, a registered name cannot start an
  arbitrary scene, and a typing error ends with `BOOT_FAILED` instead of a load error. Changing the scene
  through the scene tree: excluded by TD-008. Keeping `override.cfg` as the only way to the benchmark of an
  exported build: it depends on a file outside version control (KI-026). A static reference from the shell to
  the debug classes behind a flag: excluded by TD-014.
- **Consequences.** Starting the project without arguments, from the editor or by starting an exported
  build, starts the greybox race; a smoke check needs `--smoke-frames`. The boot node stays in the tree above
  the game for the life of the process. A target is a scene whose root has the members `user_args` and
  `embedded` and the signal `run_finished`. An exported build is to reach its benchmark with
  `tools/dev/run_build builds/<name>/<name>.exe [engine flags] -- --run=benchmark <arguments>` and no file
  beside the executable. **Verified on the editor binary only** (headless and rendered; the log named below).
  **Not verified in an exported build**: that is task `01-input-latency-tick-rate`, and until it has recorded
  the result the `override.cfg` step of TD-027 stays the only verified way for an exported build
  (`docs/BENCHMARKING.md` section 12; KI-026 stays open). That a release build loads no debug module rests on
  `OS.is_debug_build()` being false there (A-034, A-045) and is tested with the check injected, not in an
  exported build. A worker cannot move or delete a file: the old paths `scripts/boot/user_args.gd` and
  `tests/boot/test_user_args.gd` were emptied and handed to the supervisor for deletion (KI-040).
- **Status.** Decided; implemented by task `01-playable-race-loop`. The exported-build half is pending
  (task `01-input-latency-tick-rate`).
- **Links.** `docs/plans/PHASE_01.md` sections 4.1 and 4.4; TD-008, TD-014, TD-021, TD-027, TD-037; A-034,
  A-045; KI-026, KI-040, KI-043; `docs/ARCHITECTURE.md` sections 1.4, 2.2 and 3.3; `tests/boot/`,
  `tests/app/test_game_manager.gd`, `tests/app/test_scripted_race_runs.gd`, `tests/app/test_user_args.gd`,
  `tests/architecture/test_layer_rules.gd`;
  `development/autonomy/evidence/01-playable-race-loop/COMMANDS.md` sections 6.1, 6.2, 6.5, 8 and 9 (9.3 is
  the rendered run of the benchmark target).

### TD-037 Input sampler, input contexts and the simulation driver

_Appended by task `01-playable-race-loop` on 2026-12-24. It applies TD-001, TD-002 and TD-028 to the path from
a device to a tick, and takes the input-context half of KI-017 (risk TR-15). It changes no earlier entry and
no setting of the project file._

- **Context.** 01 "Inputs": "Digital lane changes are discrete with configurable repeat and dead zone; do not
  let stick noise repeatedly trigger." TD-002 fixes an accumulator with a cap of ticks per frame and drawing
  between the states of the last two ticks; TD-028 fixes what the simulation does with the `pressed` and
  `held` bits of an `InputFrame`. Plan section 4.2 of Phase 01 defines L1 ("No press is lost or doubled,
  including a press shorter than one tick and two presses in one frame") and L2 ("A press is in the
  `InputFrame` of the first tick stepped after the frame that received it, and the lane change, jump or slide
  starts in that tick"). Space is bound to the built-in actions `ui_accept` and `ui_select` and is the key of
  the contextual jump (TR-15).
- **Decision.**
  1. **The sampler takes events, it does not poll.** `RaceInputSampler` (`scripts/input`) is a node that
     takes every input event in `_input` as it arrives. For each of the ten actions of TD-035 it keeps the
     sources that are down and the number of presses that no tick has used yet. A **source** is a key (the
     physical key; the logical key where a binding has no physical one), a button of one controller, or one
     direction of one axis of one controller. A **press** is one source going down; a key echo is none. Two
     sources of one action are two presses and one hold.
  2. **One frame per stepped tick.** `sample(tick)` is called exactly once for every tick that the driver
     steps. It uses at most one kept press of each action and sets the bit of the action in `pressed`; `held`
     has the bit while a source of the action is down. A press is kept until a tick uses it, however late
     that tick is stepped. So a press shorter than a tick reaches exactly one `InputFrame`, two presses of
     one action inside one rendered frame reach two consecutive ticks, and no press is doubled (L1).
  3. **Axes have a dead zone and a release level.** One direction of an axis goes down when its deflection
     reaches `stick_dead_zone` and goes up only below `stick_dead_zone` times `stick_release_ratio`. Noise
     inside the dead zone presses nothing, and noise across it presses once.
  4. **The repeat of a lane action is a setting and is off.** With `lane_repeat_delay_seconds` above 0 a lane
     action that stays down presses again after that delay and then every `lane_repeat_interval_seconds`;
     both are converted with `SimulationConfig.seconds_to_ticks`. No other action repeats.
  5. **The four values of `InputSettings` are proposed values, not pack values:**

     | Setting | Default | Meaning |
     |---|---|---|
     | `stick_dead_zone` | 0.5 | Share of the full deflection at which an axis presses its action |
     | `stick_release_ratio` | 0.6 | An axis that is down releases below the dead zone times this ratio: 0.3 |
     | `lane_repeat_delay_seconds` | 0.0 | 0 switches the repeat off: one press, one lane |
     | `lane_repeat_interval_seconds` | 0.2 | Time between two repeated presses once the repeat has started |

     They are local preferences and never reach the simulation; the settings screen of Phase 10 saves them.
  6. **Eight actions have a bit; two never have one.** `lane_left`, `lane_right`, `jump`, `jump_context`,
     `slide`, `powerstep`, `boost` and `active_card` set the bit of TD-035. `standings` and `options` are
     interface inputs: they leave the sampler as the signals `standings_changed(shown)` (the first source
     down, the last source up) and `options_requested` (every press) and never enter an `InputFrame`.
  7. **Two input contexts.** `InputContextState` (`scripts/input`) holds `MENU` or `RACE` and starts in
     `MENU`. The shell owns one and hands it to its screens in the typed context (TD-036). In `RACE` the
     sampler takes the events of its actions and marks them as handled, so a jump never activates a control.
     In `MENU` it takes no event and every frame is empty, so Space activates the focused control and starts
     no jump. A change of the context, and a window that loses the focus, release every source and forget
     every kept press. The race screen sets `RACE` when a race starts and `MENU` when it has ended, and then
     gives the focus to its restart button.
  8. **Bindings come from the input map of the engine** (`InputMap.action_get_events`), read when the sampler
     is configured and again by `rebuild_bindings()` after a binding has changed (Phase 10). An event of any
     device matches; sources are kept per device.
  9. **The driver.** `SimulationDriver` (`scripts/app`; its block is in `docs/ARCHITECTURE.md` section 4.7) is
     the one place where frame time enters the game. `advance(delta_seconds)` adds the frame time to the
     accumulator; the whole ticks that are due are `floor(accumulator / tick_seconds + TICK_EPSILON)`; it
     steps at most `SimulationConfig.max_ticks_per_frame` of them, **drops the rest and counts them**
     (`get_dropped_ticks()`), and takes every due tick from the accumulator, so what is left is less than one
     tick. `TICK_EPSILON` is 1e-9 of a tick: a frame time that is a whole number of ticks stays one after
     it was added up in binary fractions. A frame time that is not a positive finite number adds nothing.
     For every tick the driver asks the input provider for the frames (`provider(tick, inputs)`), calls
     `RaceSimulation.step(inputs)`, keeps the states of the last two ticks as copies, publishes the events of
     the tick on the `RaceEventBus` and emits `tick_completed(tick)`. The interpolation fraction is the rest
     of the accumulator as a share of one tick, 0 to 1. With `auto_advance` (the default) `_process` calls
     `advance` with the frame time of the engine; a test or a capture fixture switches it off and calls
     `advance` with frame times of its own.
  10. **Order inside one rendered frame.** The sampler has an event from the moment the engine hands it
      over (`_input`). The driver advances in the process step of the frame, with the process priority -10
      (`RaceScreen.DRIVER_PRIORITY`), so before the race screen draws; the provider of the playable race is
      the sampler (`write_frame`), the provider of the scripted mode is `InputScriptPlayer`. Then
      `RaceScreen.refresh_view` draws the racer, the camera and the moving proxies between the two kept
      states. A press is therefore in the `InputFrame` of the first tick that is stepped after the sampler
      received it, and the lane change, jump or slide starts in that tick (L2; tested on the real race
      screen with injected events).
- **Alternatives.** Asking the engine once per frame whether an action was just pressed: rejected, a yes or
  no per action and frame cannot carry two presses of one frame (L1). Taking the events in `_unhandled_input`:
  rejected, a focused control would see Space first, and in the race context the sampler must take it before
  the interface. One input context with a check of the focus: rejected, the collision of jump and menu keys
  (TR-15) then depends on which control happens to have the focus. Stepping every due tick without a cap:
  excluded by TD-002. Repeat on by default: rejected, 01 calls lane changes discrete, and one press must be
  one lane.
- **Consequences.** A dropped tick delays the race and changes no state: a rendered race gives the hashes of
  the headless race of the same script (KI-043 records where long frames were seen). The sampler does not
  read the action state of the engine, so a test drives it with injected events
  (`Input.parse_input_event`, then `Input.flush_buffered_events`); a key that is to reach a focused control
  needs the device id `InputEvent.DEVICE_ID_KEYBOARD`, and every injection needs an event object of its own
  (`docs/TESTING_GUIDE.md` section 10). **Unverified:** a physical controller (KI-007); whether controller A
  activates a focused control (KI-044); the measured delay from a device event to the drawn frame, which is
  L3 and task `01-input-latency-tick-rate`; how the response feels to a person.
- **Status.** Decided; implemented by task `01-playable-race-loop`. The four values of item 5 are proposed.
- **Links.** 01 "Inputs"; MASTER 6; `docs/plans/PHASE_01.md` section 4.2; TD-001, TD-002, TD-028, TD-035,
  TD-036; TR-15; KI-007, KI-017, KI-043, KI-044; `docs/ARCHITECTURE.md` sections 2.4 and 4.7;
  `tests/input/test_race_input_sampler.gd`, `tests/input/test_input_contexts.gd`,
  `tests/app/test_simulation_driver.gd`, `tests/app/test_race_screen.gd`;
  `development/autonomy/evidence/01-playable-race-loop/COMMANDS.md` sections 2.1, 5.2 and 7.1.

### TD-038 Follow camera: a model stepped per frame, its values, the cut at a placement, collision avoidance and reduced motion

_Appended by task `01-follow-camera` on 2026-12-24. It applies TD-001, TD-004 item 4, TD-007 and TD-014 to the
camera of MASTER 6 and replaces the simple chase camera of task `01-playable-race-loop`. It qualifies one
sentence of TD-037 (item 4 below) and changes no other entry and no setting of the project file._

- **Context.** MASTER 6: "Camera: independent local third-person follow, local player lower centre, enough
  look-ahead to read obstacles. Start 7–9m behind, 4–5m above, vertical FOV about 60–65°, downward pitch
  15–22°; tune with in-engine screenshots. Stable during jumps/slides, smoothly follows curves and branches,
  slight boost FOV, collision avoidance and reduced-motion settings." `docs/plans/PHASE_01.md` section 4.3
  turns "stable view" into the criteria V1 to V7, measured "on a camera model that tests step directly, with
  the frame intervals 1/60, 1/120 and 1/165 s and one seeded irregular sequence, at 12 and 18 m/s". TD-004
  item 4 gives Jolt to the presentation for "camera collision avoidance". Curves and branches are Phase 03,
  the boost field of view is Phase 02, presentation cameras are Phase 09.
- **Decision.**
  1. **A model without a node.** `FollowCameraModel` (`scripts/camera`, a `RefCounted`) takes the two motion
     states that a frame is drawn between, the interpolation fraction, the length of a tick and the frame
     interval (`follow_states`), and gives the camera transform and the vertical field of view. It has no
     node, no physics and no clock, so a test steps it with any sequence of frame intervals. The node
     `FollowCamera` (a `Camera3D` with `KEEP_HEIGHT`) owns one model and one `FollowCameraAvoidance` and only
     carries their result into the scene. `ViewProjection` computes where a world point lies in the picture
     from a transform, a field of view and an aspect ratio; a test compares it with
     `Camera3D.unproject_position` of the node.
  2. **Rigid along the route, smoothed across and up, never turning.** Along the route the camera stands
     `distance_behind_m` behind the drawn racer with no smoothing: the racer keeps its height in the picture
     at every speed, and a minor hit, which halves the speed and keeps the position, moves nothing in the
     picture. Across the route the camera follows `lateral_follow_share` of the racer's distance from the
     centreline through a critically damped spring. A jump lifts it by `jump_follow_share` of the racer's
     height and a slide lowers it by `slide_drop_m`, through a second spring. The pitch is fixed and there is
     no yaw and no roll: turning with the route is Phase 03 work, when routes curve.
  3. **The smoothing does not depend on the frame interval.** `DampedSpring.follow` is the exact solution
     of a critically damped spring for a target that moves evenly during the interval, and a frame that
     crosses a tick boundary is advanced in two parts, to the state of that tick first. A critically damped
     spring is a weighted mean of past targets, so it never overshoots.
  4. **The camera is the second reader of the frame interval.** TD-037 item 9 calls the driver the one place
     where the frame time enters the game. That stays true for everything that moves the race. The camera
     reads the frame interval too, for its smoothing alone: it writes no state and the simulation cannot see
     it (R6, R7). `RaceScreen._process` hands the frame time of the engine to the camera only while the
     driver advances itself; an owner that advances the driver (a test, a capture fixture) hands its own
     interval to `RaceScreen.refresh_view(frame_seconds)`.
  5. **A placement is a cut.** A racer that was put somewhere is not followed on the way: the camera takes
     its rest pose behind the new place in one frame (V5: "cuts in one frame"). A placement is a step to
     another route, a step back along the route (the recovery anchor after a fall), or a sideways move
     faster than `placement_lateral_speed_mps` (the safe placement after a major hit moves a whole lane in
     one tick; a lane change moves 13.75 m/s). The first frame after `FollowCamera.reset()`, which the race
     screen calls for every new race, is a cut as well. In a frame without time the camera keeps its place
     behind the racer and its springs stand still.
  6. **Collision avoidance by one sphere cast.** Each frame `FollowCameraAvoidance` casts a sphere of
     `avoidance_radius_m` with Jolt (`PhysicsDirectSpaceState3D.cast_motion`) from the focus point,
     `focus_height_m` above the feet of the drawn racer, to the place that the model wants, against the
     physics layers of `collision_mask`: layer 2, the layer of solid scenery (09 tier A). The camera stands
     at the share of that line that the cast found free and keeps its direction of view. The share drops at
     once, so the camera is never inside geometry, and returns with `avoidance_release_rate`. On the greybox
     course the posts and beams of the gates are such colliders (`CourseVisuals`, body `TierAColliders`).
     Hazards get no collider on purpose: the camera stands above them and looks over them, and a blocker in
     the lane beside the racer must not push the camera. No result of a query reaches the simulation (R8).
  7. **Reduced motion.** With `AppContext.reduced_motion` (default false; the settings of Phase 09 and 10
     will set it) the camera keeps its height in a jump and in a slide. It still follows across the route,
     because without that the racer leaves the band of V2. Nothing else of this camera is non-essential
     motion; shake and the boost field of view do not exist before Phase 02 and will obey the same flag.
  8. **Values** (`FollowCameraConfig`, data file `resources/camera/follow_camera_config.tres`). The first
     four are pack values and start inside the ranges of MASTER 6; a test asserts the ranges (V1). The other
     ten are plan values.

     | Value | Start | Meaning and reason |
     |---|---|---|
     | `distance_behind_m` | 7.2 m | Range 7 to 9 m. Near its lower end: the racer is as large in the picture as the range allows while the far outer lane 2 m ahead stays inside the frame (V7) |
     | `height_above_m` | 4.5 m | Range 4 to 5 m, its middle |
     | `vertical_fov_degrees` | 62 degrees | Range 60 to 65 degrees |
     | `pitch_down_degrees` | 15.5 degrees | Range 15 to 22 degrees. Near its lower end: the horizon lies as low in the picture as the range allows, which is the direction of the approved live-race picture |
     | `lateral_follow_share` | 0.7 | Share of the racer's distance from the centreline that the camera follows. 1 would keep the racer in the middle and swing the whole track at every lane change; with 0 a racer in an outer lane leaves the band of V2 |
     | `lateral_rate` | 20 per second | Natural frequency of the lateral spring: 0.5 s after a lane change the camera is within 0.001 m of its place |
     | `jump_follow_share` | 0.35 | Share of the racer's height that the camera follows in a jump (V3 allows half) |
     | `slide_drop_m` | 0.06 m | How far the camera sinks in a slide (V3 allows 0.1 m) |
     | `vertical_rate` | 10 per second | Natural frequency of the vertical spring |
     | `placement_lateral_speed_mps` | 40 m/s | Sideways faster than this is a placement (item 5) |
     | `focus_height_m` | 1.5 m | Height of the focus point above the racer's feet |
     | `avoidance_radius_m` | 0.3 m | Sphere that the avoidance keeps free; the corners of the near plane (0.1 m) lie 0.16 m from the camera at 16:9 and 0.18 m at 21:9 |
     | `avoidance_release_rate` | 4 per second | Rate at which the camera moves out again |
     | `collision_mask` | 2 | Physics layers of the colliders that the camera avoids, as bits: layer 2 |
  9. **The field of view is a data value** in Phase 01. The boost change of Phase 02 starts from it.
- **Alternatives.** Smoothing by a share per frame (`lerp` with a factor times the frame time): rejected, the
  path then depends on the frame interval (V4). Smoothing along the route: rejected, the racer would move up
  and down the picture with every change of speed, and a minor hit would swing the camera. A catch-up within
  0.5 s after a respawn instead of a cut: rejected, a fall puts the racer back by many metres and the camera
  would sweep the track backwards. A ray instead of a sphere: rejected, the near plane could reach into a
  wall beside the ray. Colliders on the hazards: rejected, see item 6. Values outside the ranges of MASTER 6
  to match the framing of `17_live_race.png` (athlete 41 % of the picture height, vanishing point at 40 %):
  not taken; V1 demands the ranges, and leaving them needs a new entry here with captures.
- **Consequences.** Measured by `tests/camera` at 12 and 18 m/s with the four frame sequences (worst values
  of `development/autonomy/evidence/01-follow-camera/stable_view_report.txt`): on the ground the racer lies
  at x 0.363 to 0.637 and y 0.568 to 0.779 of the picture (V2: 0.35 to 0.65 and 0.55 to 0.85) and keeps
  0.204 of the height from the nearest edge in a jump (V2: 0.10); the camera rises 0.433 m in a jump of
  1.5 m (V3: at most half), does not overshoot after the landing or after a lane change, and a slide moves
  it 0.060 m (V3: 0.1 m); the paths of the other frame sequences lie at most 0.0033 m and 0 degrees from the
  path at 1/120 s (V4: 0.05 m and 0.5 degrees); a minor hit and a crash after which the racer keeps its lane
  cause no cut and no step, a fall and a safe placement cause one cut, and the racer is inside the picture
  in every frame (V5); the camera keeps at least 0.2 m from every fixture collider (V6); the surface 10 m to
  80 m ahead and every hazard from 27 m to 2 m ahead lie inside the picture, from every pose that the two
  springs can reach (V7). **Limits that are recorded as known issues:** V2 and V7 are measured at 16:9; the
  field of view is the vertical one, so a narrower window shows less to the sides (KI-047). The pull-in of
  the avoidance is a step of the camera, because an obstacle enters the line between racer and camera in
  the middle of it (KI-048); scenery of later phases therefore keeps clear of the camera, which reaches
  5.33 m above the surface with its free sphere (4.5 m, 0.525 m of jump follow, 0.3 m), as the greybox gates
  do with a clearance of 6 m. The framing of the approved live-race picture cannot be reached inside the
  ranges of MASTER 6 (KI-049). The major hit of the greybox course never moves the racer sideways, so the
  cut at a safe placement is measured on a second course of the test kit (KI-050). Opening the captures
  added two findings that no criterion covers: the solid greybox overhead sign stands between camera and
  racer during a slide (KI-051), and the blocker on a schedule passes under the camera during the major
  recovery and hides the racer (KI-052); in both the racer is inside the picture, which is what V5 asks.
  **Unverified:** how the camera feels to a person; the camera on a curve or a branch (Phase 03); an
  exported build.
- **Status.** Decided; implemented by task `01-follow-camera`. The four pack values are starting values
  inside the ranges of MASTER 6, judged on the captures of that task; the ten plan values are proposed.
- **Links.** MASTER 6; 08 section 2; `docs/plans/PHASE_01.md` section 4.3; TD-001, TD-002, TD-004, TD-007,
  TD-014, TD-036, TD-037; KI-047 to KI-052; `docs/ARCHITECTURE.md` sections 2.4, 4.19 and 5;
  `tests/camera/test_stable_view.gd`, `tests/camera/test_follow_camera_model.gd`,
  `tests/camera/test_camera_avoidance.gd`, `tests/data/test_camera_defaults.gd`;
  `development/autonomy/evidence/01-follow-camera/COMMANDS.md` and `CAPTURES.md`.

### TD-039 The placeholder racer: a scripted rig, its import settings, the clip chosen from simulation state, four colour variants on one set of resources

_Appended by task `01-placeholder-racer-rig` on 2026-12-24. It applies TD-001, TD-019 and R6 to the
temporary racer of Phase 01 (08 section 7: "use temporary models"; MASTER 1A: "Temporary rigs are allowed for
early gameplay validation only") and settles TR-08 through A-050. It changes no other entry and no setting
of the project file._

- **Context.** 01: animation follows the simulation, "without using visual animation as collision
  authority". 09, last bullet of "Godot rendering approach": reuse rig and animation resources for four
  racers. `docs/plans/PHASE_01.md` sections 3 and 4.4; TD-019 (scripted sources, self-contained `.glb`, the
  verification of an import). The race screen of task `01-playable-race-loop` drew a box (`RacerStandIn`).
- **Decision.**
  1. **The generator is the source.** `asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`
     runs in Blender 5.3 in background mode (`tools/dev/blender --python-exit-code 1 --python <script>`) and
     builds a figure of 24 boxes and capsules of the racer volume (1.80 m, 0.59 m wide), with large boots,
     an armature of 15 bones, rigid skin weights (each vertex follows one bone) and nine keyed clips at
     30 frames per second, each on an NLA track of its name. It exports one self-contained
     `assets/characters/placeholder_racer.glb` (`export_animation_mode="ACTIONS"`, no texture, no image)
     and writes its measured counts into `placeholder_racer_report.json` beside it. No `.blend` file is
     saved. Nothing depends on a clock or a random number: two runs give the same SHA-256. Every clip stays
     in place (the root bone never moves): the game moves the node, never the animation.
  2. **Import settings.** The defaults of the scene importer, except two keys of
     `assets/characters/placeholder_racer.glb.import`: `meshes/generate_lods=false` (a 704-triangle temporary
     figure needs no LOD) and `settings/loop_mode` 1 for `idle`, `run`, `fall` and `slide` under
     `_subresources` (glTF has no loop flag). The materials stay inside the imported scene
     (`materials/extract=0`); `scenes/characters/placeholder_racer.tscn` instances the imported scene as its
     child `Model`.
  3. **The clip is a function of simulation state.** `RacerClipSelector` (`scripts/racers`, a `RefCounted`
     without a node) takes the motion states of the two ticks that a frame is drawn between, the tick and the
     interpolation fraction, and gives a clip and a time in it by the first rule that holds: a major
     recovery shows `crash` from the hit and then `recover`, placed so that it ends with the recovery; the
     wait after a fall shows `recover`, held at its first pose until it can end with the wait; a slide shows
     `slide` (before a minor hit, because no other clip is as low as the sliding volume); a minor hit shows
     `stumble` from the hit; in the air `jump` while rising, its time taken from the vertical speed so that
     it ends at the apex, and `fall` while not rising; on the ground `land` for its length after a landing,
     `idle` below 0.5 m/s and else `run`, whose cycle follows the distance run (one cycle is the distance that
     the base speed covers in the length of `run`), so its cadence follows the speed. Every time is drawn
     simulation time: nothing depends on the wall clock or on the frame rate. The only memory is the tick of
     the last landing, which `MotionState` does not hold; `reset()` clears it for a new race.
  4. **The animation player never advances by itself.** `RacerVisual` sets the player of the model to
     `AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL` and, in every drawn frame, plays the chosen clip
     and seeks it to the chosen time with an update. The pose is therefore the clip sampled at the time that
     the state gives; no animation event, root motion or physics of the model reaches the simulation.
     `RacerVisual` reads copies of state and writes none (R6); the architecture suite scans `scripts/racers`
     for writes to the fields of `MotionState`, `RacerState` and `RaceState` (`docs/ARCHITECTURE.md` section
     3.3).
  5. **Four variants, one set of resources.** The four variants share the imported mesh, skin, skeleton and
     animation library. A variant differs in one material: a copy of the imported `accent` material whose
     albedo colour is the colour of the variant (`#EF4444`, `#A855F7`, `#FACC15`, `#38BDF8`: Blaze, Vex, Bolt
     and Echo of MASTER section 5), set as the override of the accent surface. The race screen gives its racer
     the variant of its slot.
  6. **A model that cannot be used leaves the box.** `RacerVisual` extends `RacerStandIn` and hides its box
     while the model is shown. If the model scene is missing, lacks a player, skeleton, mesh or accent surface,
     or a clip is missing or has no length, the box stays and each reason is logged as an engine error.
- **Alternatives.** The run-time glTF load of TR-08: not needed, the editor import works (A-050). An
  `AnimationTree` state machine: rejected for Phase 01; it keeps its own playback state and blends on the
  frame time, so the pose would no longer be a function of the drawn state, and the clips of a temporary
  rig do not need blending. A copy of the mesh per variant: rejected by 09 (reuse the resources). Clips that
  move the root (root motion): rejected, the simulation alone moves the racer (01). A `RacerVisual` that does
  not extend `RacerStandIn`: not possible inside the write scope of the task, because the debug display and
  its suite read `RaceScreen.get_racer()` with the type `RacerStandIn` (KI-054).
- **Consequences.** Measured on the file and on the imported resources: 159 480 bytes; 1 mesh, 4 surfaces,
  704 triangles, 656 vertices; 4 materials (`accent`, `dark`, `skin`, `boot`); 1 skin of 15 binds; 15 bones;
  9 clips of 0.2 s to 2.0 s with 15 tracks each after the import. These counts are recorded for the budget
  work of later tasks; no budget is set here. The `.import` file has 8 273 lines once the loop modes are set
  (KI-053). The poses do not blend: a change of clip is a cut of the pose, acceptable for a temporary rig.
  The four variants exist as data and in captures; the race of Phase 01 has one racer. **Unverified:** how
  the clips look in motion to a person (KI-007), and the cost of the skinned figure in a frame (the
  baseline tasks of Phase 01 measure it).
- **Status.** Decided; implemented by task `01-placeholder-racer-rig`. The model is temporary and is replaced
  by the athletes of Phase 07, which reuse items 2 to 5.
- **Links.** 01 "Implementation contracts"; 08 section 7; 09 "Godot rendering approach"; MASTER 1A;
  TD-001, TD-019; A-050; TR-08; KI-014 (resolved), KI-053, KI-054, KI-055; `docs/ARCHITECTURE.md` sections
  3.3, 4.20 and 5; `docs/ART_ASSET_PLAN.md` section 1.2; `docs/ASSET_LICENSES.md` section 2.5;
  `tests/racers/test_placeholder_racer_asset.gd`, `tests/racers/test_racer_clip_selector.gd`,
  `tests/racers/test_racer_visual.gd`, `tests/capture/test_racer_capture.gd`;
  `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` and `CAPTURES.md`.

### TD-040 The theme skeleton and the HUD shell of the live race: a theme on the HUD root, texts registered at run time, view models fed by state copies and confirmed events

_Appended by task `01-hud-shell` on 2026-12-24. It settles the question that TD-009 leaves open for Phase 01
(whether the theme becomes the project default) and applies TD-009, TD-010 and TD-024 to the HUD shell of
08 section 7 ("use temporary models but establish the target HUD anchors, theme skeleton, real rank/speed/FLOW
binding and camera"). It changes no other entry and no setting of the project file._

- **Context.** 08 sections 3 and 5 (starting palette, 32 px margin, 8/16/24 spacing, the corner layout of
  pitch pages 2 and 6, the clear centre, "UI state is real"); MASTER 1B and section 10 (RACE, never LAP;
  real speed in km/h); 09 (the HUD is updated "on relevant events, not by recreating nodes every frame");
  `docs/plans/PHASE_01.md` sections 3 and 4.4; KI-008 (no licensed display font yet).
- **Decision.**
  1. **No project default theme in Phase 01.** `gui/theme/custom` is not set: the theme
     `resources/ui/fourward_theme.tres` is assigned to the root of the HUD scene (`RaceHud._ready`) only, so
     boot, benchmark, debug and capture labels keep the engine look and no other screen changes. Phase 09,
     which builds the menus, decides the project default. project.godot is unchanged by this task.
  2. **The theme holds the design tokens by name.** Colours of the theme type `FourwardPalette`: ink
     `#111423`, panel `#1D2336`, white `#F5F7FF`, secondary `#B6C0D2`, pink `#F43B85`, cyan `#38BDF8`,
     purple `#A855F7`, yellow `#FACC15`, red `#EF4444` (08 section 3). Constants of `FourwardLayout`:
     margin 32, space_s/m/l 8/16/24 and the sizes of the HUD parts at 1080p (rank panel 368 px = 19.2 % of
     1920, race panel 320, FLOW panel 480, speed panel 300, rows 44, smallest name size 18). Fonts of
     `FourwardFonts`: `display`, a `FontVariation` without a base font (the engine font) with embolden 0.75
     and a slant transform (bold italic), and `plain`. The type scale is a set of `Label` type variations
     (HudCountdown 220, HudDisplayXL 96, HudRankOrdinal and HudDisplayL 76, HudDisplayM 44, HudDisplayS 30,
     HudPlainM, HudRowName and HudRowNameLocal 26, HudPlainS 22). Panels are `StyleBoxFlat` plates of ink
     or panel colour with a horizontal `skew` (0.16 for the plates, 0.25 to 0.5 for the small segments
     and tracks), thin accent borders (6 px at most) and negative horizontal expand
     margins, so that the slant stays inside the rect of the control (`UiTheme.overhang`). `UiTheme`
     (scripts/ui) reads them by name; no HUD script or scene holds a colour literal (test). Athlete colours
     are data (`HudRoster`; Phase 01 uses `resources/ui/hud_roster_placeholder.tres`, the variant colours of
     the placeholder racer).
  3. **Texts through translation keys, registered at run time.** `resources/ui/ui_text_en.tres`
     (`UiTextCatalog`, keys and English texts) is turned into a `Translation` and added to the
     `TranslationServer` once by `UiText.ensure_registered()`; texts are read with
     `TranslationServer.translate`. No `internationalization/locale/translations` key is set in Phase 01;
     the localisation work of Phase 09 moves the catalogue into the project's translation list. Labels of
     the HUD do not translate again (`auto_translate_mode` disabled).
  4. **View models between state and nodes.** `HudViewModel` (RefCounted) takes copies of `RaceState`
     (rank, standings in `RaceState.ranking` order, race index, time from ticks, stage progress, forward
     speed × 3.6, countdown from ticks) and the confirmed `finished` and `race_ended` events of
     `RaceEventBus.event_confirmed` (finish time, end of race). It emits one signal per group only when a
     value of the group changed; the components assign a text or value only then, through
     `HudAssignmentLog`, which counts every assignment per key (the update test). `FlowViewModel` has no
     source until Phase 02 and exposes no value (`has_value()` false); the FLOW panel shows its empty state.
     The HUD reads and never writes state (R6).
  5. **Nodes are made once.** Every component builds its children in `_init`; the rank panel holds one row
     per slot and places the rows itself, so a rank swap moves rows (an ease of `HudConfig.swap_seconds`,
     0.18 s, at most 0.25 s; at once with reduced motion) and never rebuilds them.
  6. **Presentation tunables are data.** `resources/ui/hud_config.tres` (`HudConfig`): `go_seconds` 1.0
     (how long GO stays after the start tick), `swap_seconds` 0.18, `speed_digits` 3 (the pitch shows
     "087").
  7. **The race screen owns one HUD.** `RaceScreen` puts the HUD scene on its canvas layer `Overlay`,
     hands it a copy of the state of the last tick in every drawn frame (it is not interpolated) and the
     bus of the race, and keeps the restart button inside the end panel at the bottom centre.
     `RaceScreen.start_race` takes recorded scripts for rival slots (no AI) for capture fixtures.
- **Alternatives.** Setting `gui/theme/custom` now: rejected for Phase 01, it would restyle the boot,
  benchmark and debug texts that earlier tasks captured. Binding labels to state every frame: rejected by 09.
  A translation file in the project settings: deferred to Phase 09 with the other languages. A
  `VBoxContainer` that re-sorts rows: rejected, a re-sort moves rows without an animation and rebuilds the
  layout.
- **Consequences.** Measured: the default test run gains four suites (tests/ui three, tests/capture one).
  The engine font stands in for the licensed display type (KI-008). The smallest HUD text at 1280x720 is
  12.0 px (a 24-character name fitted to 18 px at 1080p) and 17.3 px otherwise (26 px at 1080p).
- **Status.** Decided; implemented by task `01-hud-shell`. Phase 02 gives FLOW its source, Phase 06 the
  module slot, Phase 07 portraits and athletes, Phase 09 the final HUD art and the project default theme.
- **Links.** 08 sections 3, 5 and 7; 09; MASTER 1B and 10; TD-009, TD-010, TD-024; TR-14; KI-008;
  `docs/ARCHITECTURE.md` section 5; `docs/VISUAL_REFERENCE_MAP.md` section 4; `tests/ui/test_ui_theme.gd`,
  `tests/ui/test_hud_view_model.gd`, `tests/ui/test_race_hud.gd`, `tests/capture/test_hud_capture.gd`;
  `development/autonomy/evidence/01-hud-shell/COMMANDS.md` and `CAPTURES.md`.

### TD-041 The tick rate: 60 ticks per second is confirmed by the latency measurement of plan section 4.2

_Appended by task `01-input-latency-tick-rate` on 2026-12-24. It takes the decision that TD-002 item 7 leaves
to Phase 01. It changes no setting of the project file and no data file:
`resources/movement/simulation_config.tres` keeps 60 ticks per second, at most 4 ticks per frame and a replay
window of 30 ticks. TD-002 gains a note (section 0)._

- **Context.** TD-002 item 7 (confirm 60 ticks per second or change to 120, by measurement).
  `docs/plans/PHASE_01.md` section 4.2 fixes the criterion before the measurement: L1 (no press lost or
  doubled), L2 (a press is in the `InputFrame` of the first tick stepped after the frame that received it,
  and the action starts in that tick) and L3 (on an exported release build on the reference PC at
  1920x1080, VSync off, frame cap 120, the p99 of the time from `Input.parse_input_event` to the end of the
  first drawn frame in which the racer has moved is at most 33.3 ms, over at least 300 seeded injections
  spread over tick and frame phase), and the tick-rate rule. A-024 (A-049) and A-025 left the cost and the
  delay unverified; TD-004 item 6 asks for the cost of a replay.
- **Method.** The latency instrument of `docs/BENCHMARKING.md` section 15 (layer T, boot target `latency`),
  started through the boot hand-over in the editor binary and in the exported release build
  `builds/fourward_latency/fourward_latency.exe` (TD-042). Each run plays the greybox race at the tick rate
  of its argument (a copy of the data; the data file is not changed) and injects 300 complete presses of
  lane left, lane right, jump and slide with seed 20261224 from a second thread at seeded times. A logged
  experiment showed that the pinned engine delivers such a press once, on the main thread, in the next
  main-loop iteration, and that the thread spreads the presses over the whole frame interval
  (`development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md` section 2), so **no allowance is
  added** (allowance 0 in every sample). Twelve conditions (60 and 120 ticks per second; frame cap 120, 60
  and none; editor binary and exported release build), each valid with 300 presses. A rule fixed before the
  first exported run (the same log, section 6): the binding condition is run twice per rate, and a rate
  meets L3 only if every run of it does; the p99 of both runs pooled is reported as well.
- **Results of the binding condition** (exported release build, frame cap 120; p99 of
  `total_with_allowance` in milliseconds; the files lie in `latency/` of that evidence folder):

  | Ticks per second | `export_<rate>tps_cap120.json` | `export_<rate>tps_cap120_r2.json` | Both runs pooled (600 presses) | L3 (at most 33.3 ms) |
  |---|---|---|---|---|
  | 60 | 25.573 | 17.821 | 25.342 | **met in both runs** |
  | 120 | 17.659 | 15.887 | 17.533 | met in both runs |

  L1: no press was lost or doubled in any of the runs. L2: in every press of every rendered run the edge was
  in the `InputFrame` of the first tick stepped after the frame that received the press, and the action
  started in that tick wherever 01 lets it start. The 17 exceptions in the 4 817 attempted presses of the 16
  latency files (9 of the editor binary, 8 of the exported build; none in the two binding runs at 60 ticks
  per second, one in each at 120) are all of one kind: `the action did not start`, because a minor hit
  landed during the seeded delay before the injection, so that the racer was in a minor recovery when the
  edge tick began, and 01 starts no action in a recovery. The instrument recorded the recovery in 15 of
  them; the 2 of its first version are inferred, and the exported run of the same condition and seed had
  its exceptions at the same samples and ticks, recorded there as minor recoveries. No exception of another
  kind occurred, so no defect of the input path was found. `latency/INDEX.md` lists every exception with its
  sample.
- **Decision.**
  1. **Confirmed rate: 60 ticks per second**. By the tick-rate rule of plan section 4.2: 60 ticks per second
     meets L3 on the binding condition in both runs, so it is confirmed and stays the default. It stays
     data (`SimulationConfig.ticks_per_second` in `resources/movement/simulation_config.tres`); nothing is
     added to `project.godot`. `tests/data/test_simulation_defaults.gd` cites this item.
  2. 120 ticks per second was measured as well, because the task definition asks for the verdict at both
     rates. It is not adopted: the rule confirms 60 when 60 meets L3, and 120 doubles the simulation work
     per second (item 3). The simulation stays tested at both rates (`docs/TESTING_GUIDE.md` section 9.2).
  3. **Cost inside rendered frames of the exported release build** (cost mode of the instrument, 3 000
     rendered frames per rate, a separate race of four racers on the recorded scripts `clean_01`,
     `clean_05`, `clean_07` and `clean_09`; files `export_60tps_cost.json` and `export_120tps_cost.json`).
     A share is of the 8.33 ms frame of 120 FPS; the step is counted as often as it runs in such a frame
     (0.5 times at 60 ticks per second, once at 120), the restore with its replay once:

     | Ticks per second | Step of four racers, median / p99 / max | Its share of the frame, median / p99 / max | Restore + replay of 30 ticks, median / p99 / max | Its share of the frame, median / p99 / max | Replays with a wrong hash |
     |---|---|---|---|---|---|
     | 60 | 74 / 142 / 219 µs | 0.44 % / 0.85 % / 1.31 % | 1 558 / 2 522 / 4 375 µs | 18.7 % / 30.3 % / 52.5 % | 0 of 2 971 |
     | 120 | 72 / 131 / 261 µs | 0.86 % / 1.57 % / 3.13 % | 1 529 / 2 059 / 3 738 µs | 18.4 % / 24.7 % / 44.9 % | 0 of 2 971 |

     3 000 timed steps and 2 971 timed restores per rate, in one race each, while the race screen was
     drawn. A step costs the same at both rates (one tick of work); at 120 ticks per second it runs twice as
     often. The headless editor numbers of A-049 are of the same order (66 to 71 µs per step; 2.3 ms in the
     median and 4.3 ms at most for the restore with its replay). The largest restore with its replay took
     4.375 ms, 52.5 % of a frame of 120 FPS; the replay of a client and its budget are Phase 05 work (TR-03
     stays open).

  4. **Rounding of the durations of 01 to whole ticks** (`SimulationConfig.seconds_to_ticks`: the nearest
     tick and at least one; TD-002 item 5), printed by `rounding_table.gd` of the evidence folder from the
     data files:

     | Duration (data) | Seconds | Ticks at 60 (exact) | Lasts at 60 | Error at 60 | Ticks at 120 (exact) | Lasts at 120 | Error at 120 |
     |---|---|---|---|---|---|---|---|
     | `lane_change_seconds` | 0.16 | 10 (9.6) | 0.16667 s | +6.667 ms (+4.17 %) | 19 (19.2) | 0.15833 s | -1.667 ms (-1.04 %) |
     | `slide_seconds` | 0.7 | 42 | 0.7 s | 0 | 84 | 0.7 s | 0 |
     | `jump_buffer_seconds` | 0.1 | 6 | 0.1 s | 0 | 12 | 0.1 s | 0 |
     | `slide_buffer_seconds` | 0.1 | 6 | 0.1 s | 0 | 12 | 0.1 s | 0 |
     | `coyote_seconds` | 0.08 | 5 (4.8) | 0.08333 s | +3.333 ms (+4.17 %) | 10 (9.6) | 0.08333 s | +3.333 ms (+4.17 %) |
     | `jump_air_seconds` | 0.6 | 36 | 0.6 s | 0 | 72 | 0.6 s | 0 |
     | `minor_recovery_seconds` | 0.35 | 21 | 0.35 s | 0 | 42 | 0.35 s | 0 |
     | `major_recovery_seconds` | 1.2 | 72 | 1.2 s | 0 | 144 | 1.2 s | 0 |
     | `fall_recovery_seconds` | 1.5 | 90 | 1.5 s | 0 | 180 | 1.5 s | 0 |
     | `recovery_protection_seconds` | 0.75 | 45 | 0.75 s | 0 | 90 | 0.75 s | 0 |
     | `InputSettings.lane_repeat_interval_seconds` (the repeat is off) | 0.2 | 12 | 0.2 s | 0 | 24 | 0.2 s | 0 |

     Two durations are not whole ticks: the lane change lasts 6.7 ms longer than 01 states at 60 ticks per
     second (1.7 ms shorter at 120), and the coyote time 3.3 ms longer at both rates. Every other duration
     is exact at both rates. `InputSettings.lane_repeat_delay_seconds` is 0 (no repeat) and is not converted.
     The output is in `COMMANDS.md` section 12 of the evidence folder.

  5. A lane change whose first tick is drawn in a frame that steps one tick and is drawn at interpolation
     fraction exactly 0 is seen one frame later than a jump or a slide (KI-056; in a frame that steps two
     ticks, at 120 ticks per second and frame cap 60, the frame at fraction 0 draws the start tick itself and
     the lane change is seen at once). It is part of every measured total above and is not
     changed here: it is presentation, inside the visual delay of up to one tick that TD-002 item 4
     accepts.
- **Alternatives.** 120 ticks per second as the default: lower p99 in the binding condition, not needed for
  L3, and twice the simulation work; the rule of the plan keeps 60. Injection from the main thread with the
  frame interval as an allowance: not needed, the thread spreads the presses over the frame phase (the
  main-thread mode stays in the instrument for comparison). One run of the binding condition per rate:
  rejected after two editor runs of one condition gave a p99 of 18.0 and 24.9 ms.
- **Consequences.** A-051 supersedes A-049 (and through it A-024) with the cost inside rendered frames of an
  exported build; A-052 supersedes A-025 with the measured delay. The default did not change, so the
  ten-finish commands of tasks `01-race-simulation` and `01-playable-race-loop` were not repeated (the task
  definition asks for them after a change only), and every pinned hash stays. Gate G2: L1, L2 and L3 hold at
  60 ticks per second on the reference PC. **Unverified:** device, operating system and display latency,
  and how the response feels to a person (KI-007).
- **Status.** Decided; measured by task `01-input-latency-tick-rate` on 2026-12-24.
- **Links.** TD-002 items 4, 5 and 7; TD-004 item 6; TD-014; TD-020; TD-042; A-024, A-025, A-049, A-051,
  A-052; `docs/plans/PHASE_01.md` section 4.2; KI-007, KI-056; `docs/BENCHMARKING.md` section 15;
  `development/autonomy/evidence/01-input-latency-tick-rate/` (`COMMANDS.md`, `latency/INDEX.md` and every
  result file listed there).

### TD-042 An exported build is started through the boot hand-over; this replaces the `override.cfg` step of TD-027

_Appended by task `01-input-latency-tick-rate` on 2026-12-24 (KI-026). It changes no setting of the project
file and no earlier entry; TD-027 gains a note (section 0)._

- **Context.** TD-027 item 2 made the benchmark scene the main scene of one build folder with a hand-written
  `override.cfg`, because a release template refuses a scene path on its command line (KI-026). TD-036 built
  the boot hand-over (`-- --run=<target>`), verified on the editor binary only. The task definition of
  `01-input-latency-tick-rate` asks for the check in an exported build, without any `override.cfg`.
- **Verification.** On 2026-12-24 the task exported the release build
  `builds/fourward_latency/fourward_latency.exe` with the engine command of A-042 (its one call of the
  wrapper `tools/dev/export` was denied, KI-030) and started it through `tools/dev/run_build`, with no
  `override.cfg` in the folder of the executable (`development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md`
  sections 7 to 9):
  - `-- --run=latency <arguments>`: every latency and cost run of the exported build ended with a
    `LATENCY_RESULT valid=true build=export_release ...` line and exit status 0;
  - `-- --run=race --script-runs=1 --out=results/handover_race.jsonl`: `SHELL_READY screen=race
    mode=scripted debug_tools=none tick_rate=60 course=greybox_01`, one clean race and `RACE_RUNS_SUMMARY
    races=1 clean=1 not_clean=0 ...`, exit status 0. The release build loaded no debug module, and the race
    had the finish tick (3794), the fraction and both hashes of the headless editor-binary log of task
    `01-race-simulation`;
  - `--disable-vsync -- --run=benchmark --warmup=1 --duration=3 --out=results/handover_benchmark.json`:
    `BENCH_RESULT valid=true ... viewport=1920x1080 ...`, exit status 0 (a check of the hand-over, not a
    measurement);
  - `--headless -- --run=bogus`: `BOOT_FAILED unknown target: bogus (--run=<target> knows: benchmark,
    latency, race)`, exit status 1.

  The result files were written into `builds/fourward_latency/results/` and copied byte for byte into the
  evidence folder of the task (`latency/`, `handover/`).
- **Decision.**
  1. An exported build is started with `tools/dev/run_build builds/<name>/<name>.exe [engine flags] --
     --run=<target> <arguments of the target>`; the target (`race`, `benchmark`, `latency`) is chosen by the
     boot argument. No `override.cfg` is written to choose a scene, and the main scene of the project stays
     the boot scene.
  2. Each build has a folder of its own, `builds/<name>/`, as `tools/dev/export` writes it. A folder that
     holds an `override.cfg` is not used for a measurement: the file of task `00-performance-baseline` in
     `builds/` itself would apply to an executable beside it (the engine reads the file from the folder of
     the executable), so this task exported into `builds/fourward_latency/`.
  3. Unchanged from TD-027: results are written with a relative `--out` into `builds/<name>/results/` and
     copied byte for byte into the evidence folder; numbers of the editor binary and of an exported build
     never share a table. TD-027 item 6 (a project setting for one build folder through `override.cfg`)
     stays, for diagnostics only.
- **Alternatives.** Keeping `override.cfg`: rejected, the file lies outside version control and each task
  had to write it again (KI-026). A scene path: refused by the release template.
- **Consequences.** `docs/BENCHMARKING.md` section 12 describes the way, and its procedure no longer writes
  an `override.cfg`. KI-026 is resolved (section E of `docs/KNOWN_ISSUES.md`). A scene that is not a target
  of `RUN_TARGETS` (`scripts/boot/boot.gd`) cannot be started in an exported build; a later tool scene that
  must run there registers a target, as the latency instrument did. The file `builds/override.cfg` of task
  `00-performance-baseline` is still in the git-ignored `builds/` folder (a worker cannot delete a file
  there), which is why item 2 keeps every build in a folder of its own.
- **Status.** Decided and verified by task `01-input-latency-tick-rate` on 2026-12-24 (the verification
  above).
- **Links.** TD-020, TD-027, TD-036; D-022; KI-026, KI-030; `docs/BENCHMARKING.md` sections 12 and 15;
  `development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md`.

### TD-043 Renderer repeat of Phase 01: Forward+ on D3D12 stays (confirms TD-026)

_Appended by task `01-renderer-repeat` on 2026-12-25. It confirms TD-026 and applies TD-017 unchanged. It
changes no setting of `project.godot`; TD-026 gains a note (section 0)._

- **Context.** TD-026 item 4 and TD-017 item 10 ask for the repeat of the comparison on the representative
  corridor of Phase 01, under the conditions of `docs/RENDERER_DECISION.md` section 12; 09 asks for the comparison
  in "Phase 00/01, using the actual approved visual requirements and a representative stress scene". Task
  `01-renderer-repeat` measured the four configurations of TD-017 item 1 on the stress corridor
  (`docs/BENCHMARKING.md` section 16), reference PC, on the exported release build
  `builds/renderer_repeat/renderer_repeat.exe` (TD-020, TD-042): (A) `--preset=stress_representative`, (B)
  `--preset=stress_heavy`, (C) `--preset=stress_heavy --render-scale=2.0`, a labelled GPU-load proxy, each with one
  cold and three warm runs; 48 runs, all valid by item 3. The full record, with the commands, the tables and the
  application of TD-017 item by item, is the addendum of [`docs/RENDERER_DECISION.md`](RENDERER_DECISION.md)
  (sections 15 to 22).
- **Decision.** **The project keeps Forward+ on D3D12.** No rendering setting of `project.godot` changes. By
  TD-017, with the warm-run medians of p99 frame time and the threshold of 0.83 ms:
  1. Item 4: every configuration started and completed every condition at its first attempt, so all four are
     eligible and no table of the editor binary exists.
  2. Forward+ on Vulkan has no material advantage: it is 0.694 ms (A) and 0.622 ms (B) ahead of the incumbent and
     0.077 ms behind it in C, with overlapping ranges in C.
  3. Mobile on D3D12 meets the four measured conditions of item 6: in C it has 2.241 ms against 3.969 ms
     (-1.728 ms; ranges 2.241 to 2.275 and 3.956 to 3.989 ms), the incumbent has no material advantage in A
     (-0.470 ms) or B (-0.377 ms), and its 1 % low FPS median in C is 414.44 against 242.99.
  4. Compatibility on OpenGL meets the four measured conditions too: in C it has 3.025 ms against 3.969 ms
     (-0.944 ms; ranges 3.017 to 3.032 and 3.956 to 3.989 ms), it is behind in A (+0.266 ms) and B (+0.242 ms)
     without the incumbent's advantage being material, and its 1 % low FPS median in C is 300.27 against 242.99.
  5. Neither meets the capability condition of item 6: the bake of lightmaps is unverified on every
     configuration, and no recorded decision says that the look bakes its static light into art and textures
     (section 12 of the decision document: "Without one of the two, item 6 blocks every candidate again"). The
     fade of visibility ranges, absent on Mobile and Compatibility, was not judged in motion, and for
     Compatibility it is unverified that its colours can be matched to the approved look. "A capability marked
     unverified blocks replacement"; otherwise the incumbent stays.
  6. Items 7 and 8 do not apply. For the record only: had both qualified, item 7 would have chosen Mobile on
     D3D12 (condition B median 2.214 ms against 2.833 ms; within 0.83 ms of each other, so the one on D3D12 is
     preferred, which is again Mobile). Item 9: the incumbent stays on D3D12, the driver of `tools/dev/capture`.
- **Alternatives.** Selecting Mobile on D3D12 or Compatibility on OpenGL on the measured conditions alone:
  rejected, the capability condition is part of the rule and was fixed before any number was seen. Treating the
  bake as settled because 09 also allows baking light into art: not for this task to decide, as in TD-026; the
  recorded decision that would settle it is named in section 12 of the decision document.
- **Consequences.** `tests/project/` and `export_presets.cfg` are unchanged, and `tools/dev/capture` keeps
  matching the project configuration (audit O-7 is not due). Task `01-performance-baseline` measures on Forward+
  on D3D12. With the same listed work on all four (supplementary condition D, `--quality=medium`, outside the
  protocol) no configuration differs from the incumbent by 0.83 ms; Mobile leads by 0.726 ms there. The evidence
  that a replacement needs is still the list of section 12 of the decision document, tracked as KI-060; its
  triggers still say when the comparison is due again, and the configurations that led the incumbent in some
  condition are Mobile (A, B, C), Forward+ on Vulkan (A, B) and Compatibility (C). A later task that makes the
  look or a graphics preset depend on TAA, FSR, SSAO or the engine's fade of visibility ranges thereby decides
  against Mobile and Compatibility and records it (as TD-026). No conclusion goes beyond the stress corridor of
  Phase 01, the reference PC and the exported release build, and nothing here says that the game meets a target.
- **Status.** Decided for Phase 01; confirms TD-026.
- **Links.** TD-016, TD-017, TD-020, TD-025, TD-026, TD-027, TD-042; 09 "Godot rendering approach";
  [`docs/RENDERER_DECISION.md`](RENDERER_DECISION.md) sections 12 and 15 to 22; KI-037, KI-060;
  `development/autonomy/evidence/01-renderer-repeat/` (`COMMANDS.md`, `bench/INDEX.md`, `decision_tables.md`,
  `supplementary_tables.md`, `captures/`).

### TD-044 The FLOW economy inside the step: its place in a tick, reward groups, the ledger, the skill log and one plan value

_Appended by task `02-flow-meter-boost` on 2026-12-25. It applies TD-002 to TD-005, TD-007, TD-029 and TD-033 and
the conventions of `docs/plans/PHASE_02.md` section 3, and changes none of them. The rules as built, each with its
clause of 01, its tunable and its test, are [`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md)._

- **Context.** 01 "FLOW economy" gives one race-local meter of 0 to 100, the combo with its tiers, its cap and its
  grace, and "Prevent double-dipping" the stable `(race, player, opportunity, action)` identity of a reward, the
  reward group of one hazard clear, the shared launch/landing cap of 25, the per-hazard cap of 40 after the
  multiplier and "No reward when meter full except combo progress". 01 "Implementation contracts" names
  `FlowConfig`, `SkillEvent`, `FlowComponent` and `BoostState` and asks "Each event logs reason for
  qualification/rejection". The plan of Phase 02 decides every reward inside `RaceSimulation.step` (section 3
  item 2), keeps a bounded per-race skill log of plain data that is part of no hash (item 3), and proves the
  economy by feeding grants directly before any source exists (section 5, task 2). The pack gives no place of
  FLOW inside a tick, no bound of the ledger and no size of the log.
- **Decision.**
  1. **Classes** (`scripts/flow`, layer S between `movement` and `race`, R12; `docs/ARCHITECTURE.md` section
     4.22): `FlowConfig` (the tunables; data `resources/flow/flow_config.tres`), `FlowComponent` (the FLOW state
     of one racer: meter, combo, grace, the ledger of paid keys with the reward group of each, the reward groups,
     a `BoostState`), `RewardGroup`, `BoostState`, `SkillEvent` (one grant: key, reward group and its kind, base
     FLOW, kind `SKILL` or `PASSIVE`), `FlowEconomy` (the rules; a race builds one at set-up with the durations
     converted once for its tick rate), `FlowChange` (one change, published as an event, TD-047), `SkillLog`
     and `SkillLogEntry` (the log, item 7). `RacerState.flow` holds the `FlowComponent` of the racer.
  2. **The FLOW part of a tick**, for each racer in slot order inside the loop of TD-033 item 3: (a) the grace of
     the combo runs down by one tick and the combo expires when it reaches 0; (b) the common cooldown runs down;
     (c) a BOOST press is judged (TD-045 item 4); (d) the movement runs with the strongest active multiplier
     (TD-045); (e) a hit or a fall that this movement reports applies the crash rules (TD-046); (f) the grants
     of the tick for this racer are decided in the order of submission; (g) a running boost or Overdrive counts
     down and may end, which starts the cooldown; (h) a finish of this racer resets its transient FLOW state
     (TD-046). A grant is decided after the movement because the sources of Phase 02 reward a clearance that the
     movement of the tick decides (01 "Perfect actions": "Rewards are granted only after successful
     clearance/landing, not at button press"). The combo of a qualifying event of tick T expires in tick
     T + G, G = `seconds_to_ticks(combo_grace_seconds)`: a grant in tick T + G − 1 renews it, a grant in tick
     T + G finds it expired and starts a new combo at x1.
  3. **Grants.** A skill grant pays its base times the multiplier of its reward group: the tier of the combo
     before the increment (01), taken when the first grant of the group came, at most `combo_multiplier_cap`.
     The first grant of a group steps the combo by one and restarts the grace, also when the meter is full. A
     hazard group pays its highest base once (Powerstep and a perfect dodge or slide of one hazard clear); a
     launch group pays the sum of its bases (trick and landing) up to `launch_group_base_cap_flow`; every group
     pays at most `group_cap_flow` after the multiplier. A later grant of a group pays only what the target of
     the group exceeds its credit by. A passive grant (a token, from Phase 04) is never multiplied and never
     changes the combo or its grace. Every payment is clipped at the top of the meter.
  4. **Ledger.** An accepted grant puts its key into the ledger of the racer with its reward group, also when it
     paid nothing because the meter was full: a key is consumed when it is first decided, so a replay, a
     respawn or a resent grant can never pay it later. The credit of a group counts what a full meter cut off,
     so a later grant of the group cannot recover it either. A grant whose key is in the ledger is refused with
     the reason `duplicate`. The ledger holds at most 4,096 keys (`FlowComponent.MAX_LEDGER_ENTRIES`), far above
     the opportunities of one race: a grant beyond it is refused with `ledger_full`, and bytes that hold more
     are refused.
  5. **Refusals.** A refused grant pays nothing and changes nothing but the log. Reasons: `invalid` (no grant, a
     key that is no `SkillActionId` key, a negative base, a skill grant without a group or with a kind of group
     that does not exist, a group already seen with the other kind), `wrong_racer` (a key of another race or
     racer), `duplicate`, `ledger_full`, and, decided by the race, `not_racing` (countdown or ended race),
     `finished` and `no_such_racer`.
  6. **Test entry point.** `RaceSimulation.submit_skill_event(slot, event)` queues a grant that the next step
     decides at (f). Until the sources of tasks `02-perfect-dodge-slide`, `02-powerstep-chain` and
     `02-trick-landing` exist it is the only way in for a grant; those sources decide their grants inside the
     step. No request of a client reaches it (04: the host is the authority).
  7. **Skill log.** One plain record (`SkillLogEntry`: tick, slot, key, group, outcome, reason, base,
     multiplier, FLOW change, meter and combo after) for every grant, every refusal, every BOOST press, every
     crash and every expiry of a combo. It is bounded: when it is full the newest record replaces the oldest
     and a counter of dropped records grows. It is part of no state, no snapshot and no hash; a restore
     discards its records of the restored tick and later, so a replay writes them once again.
  8. **Plan value.** The one tunable of `FlowConfig` that the pack does not give. It is data in the export group
     "Plan values (TD-044), not pack values"; a later task may tune it and then appends an entry here and
     changes the table of `tests/data/test_flow_defaults.gd` in the same task.

     | Tunable | Value | Reason for the starting value |
     |---|---|---|
     | `skill_log_capacity` | 512 | Records kept per race. A greybox race has a few dozen opportunities per racer; 512 holds them with the presses of four racers for the debug read-out of task `02-flow-hud-feedback`, and the bound keeps a long race from growing memory. Limit 1 to 65,536 (`FlowConfig.SKILL_LOG_CAPACITY_LIMIT`) |

- **Alternatives.** Deciding the grants before the movement: rejected, a clearance is known only after it. A
  ledger without bound: rejected, `read_from` needs a bound to check. Keeping a key out of the ledger when a full
  meter paid nothing: rejected, the opportunity could then pay after a boost had emptied the meter, which is
  double-dipping by timing. The log inside the state: rejected by plan section 3 item 3.
- **Consequences.** `RaceSetup.flow` carries the tunables (null means the defaults of `FlowConfig`, which
  `tests/data/test_flow_defaults.gd` shows to equal the data file); `RaceSimulation` gains `get_flow_config()`,
  `get_skill_log()`, `get_skill_log_dropped()` and `submit_skill_event()`. The sources of Phase 02 hand their
  `SkillEvent`s to `FlowEconomy.grant` at (f) and need no new rule of the economy. The race screen of the
  application sets no `RaceSetup.flow` and plays with the defaults (KI-064).
- **Status.** Decided; implemented by task `02-flow-meter-boost`. The plan value is a starting value.
- **Links.** 01 "FLOW economy", "Prevent double-dipping", "Implementation contracts"; 04; TD-002, TD-003, TD-005,
  TD-007, TD-029, TD-033, TD-045 to TD-047; [`docs/FLOW_SYSTEM.md`](FLOW_SYSTEM.md); `docs/ARCHITECTURE.md`
  section 4.22; `docs/plans/PHASE_02.md` sections 3 and 4.4; `tests/flow/`, `tests/data/test_flow_defaults.gd`;
  `development/autonomy/evidence/02-flow-meter-boost/COMMANDS.md`.

### TD-045 Speed sources: the strongest multiplier under the cap, the eased acceleration, `RaceSetup.speed_scales`, and BOOST in a recovery

_Appended by task `02-flow-meter-boost` on 2026-12-25. It supersedes the field `RaceSetup.speed_multipliers` of
TD-033 item 3 (that entry gains a note, section 0) and applies TD-028 item 8 unchanged._

- **Context.** 01 "Boost and Overdrive": "Shift activates a boost only when enough FLOW and no boost/cooldown is
  active"; "Speed bonuses from Powerstep, boost, pads and card effects resolve using strongest active speed
  multiplier, not unrestricted multiplication; cap effective forward speed at supported maximum"; "When one
  effect ends, any remaining legal effect applies; avoid stacking durations by repeated triggers"; "No passive
  invulnerability or automatic obstacle clearing". TD-028 item 8: the integrator takes the strongest multiplier as
  an argument, its target speed is `base_speed_mps` times it at most `speed_cap_mps` (18 m/s), and an eased
  approach closes the gap. `docs/ARCHITECTURE.md` section 4.6 announced that Phase 02 replaces
  `RaceSetup.speed_multipliers` by the FLOW state; the task asks for a decision on how a change of the
  multiplier meets that eased acceleration.
- **Decision.**
  1. **Strongest multiplier.** `FlowEconomy.active_multipliers(flow)` lists the multipliers of the FLOW speed
     sources that are active in the tick: x1.20 of a boost or x1.25 of an Overdrive (task `02-powerstep-chain`
     adds the mini-turbo). `FlowEconomy.strongest_multiplier` takes the largest, and 1.0 if none is above 1.0;
     a value that is not a finite number counts as none. Sources never multiply with each other. The list is
     made from the state in every tick, so when the strongest source ends the strongest remaining one applies
     from the next tick on.
  2. **The cap.** The race hands `scale × strongest` to `MovementIntegrator.step_on_course`, `scale` being the
     racer's value of `RaceSetup.speed_scales` (item 4). The integrator is unchanged: its target speed is
     `min(base_speed × multiplier, speed_cap)` and it clamps the result to the cap, so the effective forward
     speed never exceeds 18 m/s, whatever the sources and the scale.
  3. **The eased acceleration.** A change of the multiplier changes the **target** speed only. The eased approach
     of TD-028 item 8 runs unchanged towards it: up when a boost starts, down when it ends. The speed of a tick
     is never set directly. `tests/flow/test_flow_speed.gd` compares the speed of every tick of a boost and of
     an Overdrive and of the 1.5 s after it with that approach, at both rates and at the scales 1.0 and 1.4:
     the boosted target is reached inside the duration, and a scale of 1.4 meets the cap.
  4. **`RaceSetup.speed_scales` replaces `speed_multipliers`.** The former field stood in for the strongest
     multiplier until FLOW existed; FLOW is now that multiplier. What its users in `tests/race` need is "one to
     four racers with independent speed" (Phase 01 plan section 4.4) and a racer that stands still: a scale of
     the base speed of each racer that is no FLOW source. `speed_scales` holds one value per racer in the order
     of `racer_slots` (empty means 1.0 for everyone); `RaceSetup.problems()` refuses another count, a value
     below 0 and a value that is not a finite number. The users (`tests/race/test_race_simulation.gd`,
     `test_race_progress.gd`, `test_recorded_scripts.gd`) set it where they set the old field, with the same
     values and the same meaning, and pass unchanged otherwise. A finished racer still gets the multiplier 0
     (TD-033 item 3).
  5. **BOOST.** A press is judged before the movement of its tick: it starts a boost (40 to 99 FLOW: spend 40,
     x1.20 for `seconds_to_ticks(1.5)` ticks, the combo kept) or an Overdrive (100: spend 100, x1.25 for
     `seconds_to_ticks(1.8)` ticks, the combo reset), whose first tick is the tick of the press. It is refused,
     logged with its reason and changes neither speed nor FLOW: during a boost (`boost_active`), during an
     Overdrive (`overdrive_active`), in the `seconds_to_ticks(0.5)` ticks after either ends (`cooldown`), during a
     recovery (`recovering`, a plan rule: the pack names none; a racer that stumbles, waits or is placed cannot
     use the speed, and a crash would end the boost at once, TD-046) and below 40 FLOW (`not_enough_flow`). A
     press therefore never extends a duration. A boost gives no protection and clears no obstacle: the movement
     does not know it.
- **Alternatives.** Setting the speed to the boosted value at once: rejected, it would bypass the acceleration
  rule of Phase 01, and the end of an Overdrive would be a drop of 3 m/s in one tick. A rate of acceleration of
  its own for boosts: rejected for now, the pack gives no value; a later feel task may add one as a tunable with a
  new entry. Multiplying the current speed: rejected, it compounds from tick to tick. Keeping
  `speed_multipliers` beside FLOW: rejected, two fields with the name of the 01 rule would compete.
- **Consequences.** The 14 recorded scripts of Phase 01 press no Shift, so their finish ticks and fractions are
  unchanged at both rates (3794 at 60 ticks per second for the ten clean ones). Under 200 seeded random sequences
  of grants and BOOST presses per rate (1,000 longer ones behind `--long`) the speed never exceeds 18 m/s.
- **Status.** Decided; implemented by task `02-flow-meter-boost`.
- **Links.** 01 "Boost and Overdrive"; TD-028 item 8; TD-033 item 3; TD-044, TD-046; `docs/FLOW_SYSTEM.md`
  sections 5 and 6; `tests/flow/test_flow_speed.gd`, `tests/flow/test_flow_boost.gd`.

### TD-046 Crash, finish, race restart and rematch reset the FLOW state

_Appended by task `02-flow-meter-boost` on 2026-12-25. It applies TD-031 and TD-033 unchanged._

- **Context.** `docs/plans/PHASE_02.md` section 4.3: "**Crash** means every hit and every fall (minor, major,
  fall): each resets the combo, removes 50 % of the current FLOW once per recovery (a fall's respawn does not
  deduct again), discards the Powerstep chain and its charge, and ends a running boost or mini-turbo; there is
  no invulnerability from boosting". 01 "FLOW economy": "A crash resets combo and removes 50% current FLOW ...
  Finish, respawn, race restart and rematch reset transient state as specified; respawn from crash does not
  double deduct." FLOW is a whole number, so half of an odd meter needs a rounding.
- **Decision.**
  1. **When.** In the tick in which the movement of the racer reports `HIT_MINOR`, `HIT_MAJOR` or `FELL`
     (TD-031), after that movement and before the grants of the tick (TD-044 item 2). The integrator reports a
     hit or a fall only when a recovery starts, and no proxy affects a racer in a recovery or in the protection
     after it (TD-031), so the deduction happens once per recovery. The respawn of a fall, the placement at the
     recovery anchor in the tick of the fall (TD-031 item 6), belongs to that recovery and deducts nothing more;
     neither does the end of a recovery.
  2. **What.** The combo and its grace become 0; a running boost or Overdrive ends and the common cooldown starts
     as after any end; the meter keeps `floor(meter × (100 − crash_deduction_percent) / 100)` in whole numbers.
     With 50 % a meter of 81 keeps 40 and loses 41, 1 keeps 0, 0 loses nothing. The rounding never keeps more
     than half, so a crash never costs less than the 50 % of 01, and the arithmetic is exact at both rates.
     The record of the log gives the cause (`minor`, `major` or `fall`) and the FLOW taken. The Powerstep chain
     and its charge are added to this rule by task `02-powerstep-chain`.
  3. **Finish.** In the tick in which the racer crosses the finish gate (TD-033 item 4), after its FLOW tick: the
     combo and its grace become 0, a running boost or Overdrive ends with the cause `finished`, and the cooldown
     is cleared. The meter, the ledger and the groups are kept: they are facts of the race that results may
     show. After the finish the racer takes no input, so no press is judged, and a grant for it is refused with
     `finished`.
  4. **Race restart and rematch.** A new race is a new `RaceSimulation.setup`, as the restart of the race screen
     and every race of a match do: every racer starts with an empty FLOW state (meter 0, combo 0, empty ledger
     and groups, no boost, no cooldown) and the skill log is empty. Nothing of FLOW carries from one race into the
     next, as the meter is race-local (01); the keys hold the race id, and `restore` refuses a key of another race.
- **Alternatives.** Deducting at the end of the recovery: rejected, the boost would run on through the crash.
  Keeping the ceiling of half (losing the floor): rejected, a crash would cost less than half of an odd meter.
  Emptying the meter at the finish: rejected, the pack calls only transient state reset, and the meter is no
  longer used then.
- **Consequences.** `tests/flow/test_flow_crash.gd` checks each recovery kind of the three Phase 01 recovery
  scripts at both rates with FLOW, combo and a running boost active; the Phase 01 recovery suites pass unchanged
  (the movement is not changed). A press of BOOST in the tick of a hit is judged before the hit: the boost starts,
  spends its FLOW and ends in the same tick.
- **Status.** Decided; implemented by task `02-flow-meter-boost`.
- **Links.** 01 "FLOW economy"; `docs/plans/PHASE_02.md` section 4.3; TD-031, TD-033, TD-044, TD-045;
  `docs/FLOW_SYSTEM.md` section 7; `tests/flow/test_flow_crash.gd`.

### TD-047 FLOW in the canonical bytes, snapshot version 2, the eight FLOW events, and a skill log outside every hash

_Appended by task `02-flow-meter-boost` on 2026-12-25. It extends the layout of TD-029 and the catalogue and the
snapshot of TD-033 (that entry gains a note, section 0)._

- **Context.** `docs/plans/PHASE_02.md` section 3 item 2: "FLOW, combo, Powerstep, boost and the ledger of paid
  `SkillActionId` keys are part of `RacerState` and of the canonical bytes, so snapshot, restore and replay can
  never pay twice. The snapshot version rises with the layout." Item 3 keeps the skill log out of every hash.
  The task asks for a decision on a snapshot of version 1 and for events in a fixed order inside a tick.
- **Decision.**
  1. **Layout.** `RacerState.write_to` writes its `FlowComponent` after `did_not_finish`: the meter, the combo and
     the grace (s64 each); the number of ledger entries (s32) and for each its key and its group (s64 each);
     the number of groups (s32) and for each its id (s64), kind (u8), multiplier, base and credit (s64 each);
     then the boost: kind (u8), ticks left and cooldown ticks left (s64 each). An empty FLOW state is 49 bytes:
     a racer is 270 bytes (221 in Phase 01), a snapshot 331 bytes for one racer and 1,165 for four (282 and 969
     before); each paid key adds 16 bytes and each group 33 (`tests/flow/test_flow_state.gd`).
  2. **Reading.** `FlowComponent.read_from` refuses bytes that end early and every state that the economy cannot
     reach: a negative meter or combo, a combo without grace or grace without a combo, more than 4,096 entries,
     a key that is no `SkillActionId` key or stands twice, a group that stands twice or that no key names, an
     entry of a missing group, a kind that does not exist, a multiplier below 1, a negative amount, a running
     boost without ticks or ticks without a boost, a cooldown during a boost. `RaceSimulation.restore` also
     refuses a meter above `meter_max_flow` and a key of another race or racer.
  3. **Version.** `SNAPSHOT_VERSION` is 2. A snapshot of version 1 is refused with `ERR_INVALID_DATA` and changes
     nothing; no conversion exists. A snapshot lives inside one running build only: a client's replay window
     (TD-006), a restore of the tests; nothing stores one on disk or hands one to another build, and the
     recorded scripts hold inputs, not snapshots.
  4. **Hash and pins.** The state hash covers every FLOW field, so every race pin changed, also where no FLOW
     value is ever set; they were re-pinned by `docs/TESTING_GUIDE.md` section 9.3 with old and new values in
     the evidence (`COMMANDS.md` section 2.3). The pins of `MotionState` are unchanged.
  5. **Events.** Eight types are appended to `RaceEvents.ORDER` after the seven of Phase 01: `flow_granted`,
     `combo_changed`, `combo_expired`, `boost_started`, `boost_ended`, `overdrive_started`, `overdrive_ended`,
     `flow_lost`. The events of a tick follow that order type by type, inside one type the racer slot, and the
     events of one racer the order in which they happened; ids rise by one (TD-033 item 5). Each has the racer as
     actor, a `magnitude` and one tag (`docs/ARCHITECTURE.md` section 4.16). `FlowEconomy` lists the changes of
     a racer as `FlowChange`s; the race makes the events.
  6. **Skill log.** Part of no state, no snapshot and no hash (TD-044 item 7).
- **Alternatives.** FLOW in an array of `RaceState` beside the racers: rejected, the plan puts it in `RacerState`,
  where a racer's bytes stay together. Converting a snapshot of version 1 with an empty FLOW state: rejected, no
  such snapshot exists to convert. FLOW events between the types of Phase 01 (`flow_lost` beside `hit`):
  rejected, the catalogue is appended to and never reordered, so the order of Phase 01 holds.
- **Consequences.** A step and a restore move 49 more bytes per racer with an empty FLOW state; the step and
  replay costs of TD-034 were measured with the layout of version 1 and are measured again by task
  `02-phase02-performance`.
- **Status.** Decided; implemented by task `02-flow-meter-boost`.
- **Links.** TD-006, TD-029, TD-033, TD-034, TD-044; `docs/plans/PHASE_02.md` section 3; `docs/FLOW_SYSTEM.md`
  sections 8 to 10; `docs/TESTING_GUIDE.md` section 9.3; `tests/flow/test_flow_state.gd`.

### TD-048 Perfect dodge and perfect slide: authored opportunities, the last safe initiation by sweep, one attempt per opportunity, judged once at the start, snapshot version 3

_Appended by task `02-perfect-dodge-slide` on 2026-12-25. It extends the layout of TD-047 (snapshot version 3)._

- **Context.** 01 "Perfect actions": a perfect dodge is a valid lane change started "within a 0.20 s window before
  the last safe initiation", a perfect slide one started "in a 0.20 s window before latest safe onset", each 15
  FLOW, "granted only after successful clearance"; "Timing is evaluated relative to the last safe initiation based
  on current speed, lane transition duration, jump/slide envelope and obstacle motion"; authors mark opportunities
  with ids, action, approach trigger, clearance boundary, direction, route and surfaces. Plan section 4.1 (E1 to
  E3) asks for no FLOW from weaving or spam and no second reward per opportunity; the task asks for a decision on a
  speed change inside a window.
- **Decision.**
  1. **Opportunities are data.** `SkillOpportunity` / `SkillOpportunitySet` under `resources/maps/`, referenced by
     `RaceCourse.opportunity_set` and checked by `RaceCourse.problems()`. On the greybox course, by the rules of
     `tests/flow/opportunity_author.gd`: every overhead sign is a slide opportunity and every full blocker with a
     free lane beside it a dodge opportunity, live 12 m before the reach of its proxy and cleared at its end; the id
     and the reward group are the id of the proxy. Low barricades and the gap are none (their safe option is a
     jump; 01 has no perfect jump), nor are blockers without a free lane (`docs/FLOW_SYSTEM.md` section 14.2).
  2. **The last safe initiation is swept, not fixed.** From the state of the racer at the start of the action (its
     place before the first tick, its lateral path, its forward speed after the first tick, a running boost
     included) held at a steady speed, the validator sweeps the same action started 0, 1, 2 ... ticks later
     against the proxies of the opportunity with `HazardField.sweep_entry` at the race ticks of their schedules; the
     last start that meets nothing before the clearance boundary is the last safe initiation. The window is the
     `seconds_to_ticks(0.20)` ticks up to and including it (12 / 24 ticks at 60 / 120 ticks per second). The
     closed form of `docs/FLOW_SYSTEM.md` section 14.3 is the check of the tests.
  3. **Judged once at the start; a later speed change does not move the window.** The verdict (in the window,
     early, late) is decided in the tick in which the action starts and kept in `SkillState`. A change of the
     speed after that tick (a boost that starts or ends, a hit of another proxy, a slope) neither re-judges it
     nor moves the window: the movement decides the outcome, so an attempt judged in the window that still clears
     is paid, and one that then hits pays nothing (`tests/flow/test_perfect_rules.gd`).
  4. **One attempt per opportunity and racer for the race.** The first action that is matched to a live
     opportunity is the attempt; a later one on it is `duplicate`. Payment is on the clearance tick through
     `FlowEconomy.grant` with the key (race, racer, opportunity, action code 1 or 2), so the ledger of TD-047 also
     refuses a second payment after a restore. An action matched to no opportunity is no attempt; an action in the
     tick of a hit or a fall, or of a protected racer, is none either.
  5. **Reasons and events.** Every outcome is a record of the skill log with `granted`, `meter_full_combo_only`,
     `outside_window`, `hit`, `not_cleared` or `duplicate` (or the economy's `ledger_full` / `invalid`), the
     opportunity, the start tick and the last safe tick. Each accepted grant publishes one `perfect_action` event
     (`RaceEvents.ORDER` gains the type after `flow_lost`; `FlowChange.Kind.PERFECT_ACTION`).
  6. **Layout and version.** `RacerState.write_to` writes `SkillState` after its `FlowComponent`: the number of
     attempts (s32), and per attempt the opportunity, the start tick and the last safe tick (s64 each), the verdict
     and the resolved flag (u8 each). A racer without attempts is 274 bytes, a snapshot 335 for one racer and 1,181
     for four; `SNAPSHOT_VERSION` is 3 and snapshots of versions 1 and 2 are refused. A restore refuses an attempt
     of an opportunity that the course does not have or that starts after the tick. Every race pin changed and was
     re-pinned by `docs/TESTING_GUIDE.md` section 9.3; the pins of `MotionState` are unchanged; the 14 Phase 01
     scripts keep their finish ticks and fractions and earn 0 FLOW (every action of theirs is early).
- **Alternatives.** A fixed lead time per hazard type: rejected, 01 asks for the current speed, the lane
  transition, the envelope and the obstacle motion. Judging the verdict again every tick with the current speed:
  rejected, a boost pressed after a perfect start would take a reward back or give one, and the outcome would
  depend on later inputs instead of the action; the real sweep already punishes a start that no longer clears.
  A new attempt after `not_cleared`: rejected, it would pay a weave around one hazard (E1), and the pack pays an
  opportunity once.
- **Consequences.** A judgement sweeps at most `window + lane_change_ticks + slide_ticks + 1` ticks (65 at 60, 128
  at 120 ticks per second) for one proxy and runs only in a tick that starts a matched action; the step and replay
  costs are measured again by task `02-phase02-performance`. Tasks `02-powerstep-chain` and `02-trick-landing`
  reuse the opportunity data, the reasons and the last safe initiation.
- **Status.** Decided; implemented by task `02-perfect-dodge-slide`.
- **Links.** TD-031, TD-032, TD-033, TD-044, TD-047; `docs/plans/PHASE_02.md` sections 3, 4.1 and 4.4;
  `docs/FLOW_SYSTEM.md` section 14; `tests/flow/test_perfect_windows.gd`, `test_perfect_rules.gd`,
  `test_skill_opportunities.gd`.

### TD-049 Powerstep: the skid and its speed commitment, the qualified transition, the chain, the cashout and its lockout, both cashout variants, snapshot version 4

_Appended by task `02-powerstep-chain` on 2026-12-25. It extends the layout of TD-048 (snapshot version 4), the
speed sources of TD-045 and the crash rules of TD-046._

- **Context.** 01 "Powerstep — signature drift mechanic": "Hold E and switch lanes near a legitimate challenge to
  initiate a stylised lateral skid: lean, shoe sparks, motion trail, slight forward speed commitment. Chain
  qualified transitions within 1.8 s of each other, release E for a mini-turbo. Normal evasive movement remains
  available while holding E. A direction change can qualify only if the player actually clears a unique upcoming
  authored hazard or completes a tagged technical route transition, and completes a legitimate lane change in a
  reachable, configured challenge window. Merely weaving in clear track never gives charge." With the tier table
  (x1.08 for 0.8 s, x1.15 for 1.2 s, x1.25 for 1.8 s), +10 FLOW per unique qualifying transition, the expiry
  after a gap of more than 1.8 s, a crash, a respawn or a forced route reset ("discard charge in prototype"), the
  cashout limit "once per 1.5 s after prior mini-turbo ends", "no empty-chain boosts", "Max three qualified
  transitions", "On releasing E, consume charge immediately; never stack duplicate cashouts", and the variant
  "where cashout grants FLOW only if mini-turbo plus FLOW creates runaway effects. Do not enable both benefits
  without balance testing." 01 "Inputs": "E only modifies lane changes; Shift never starts a Powerstep. Release E
  to cash out a qualified chain. Normal lane switching never requires E." 01 gives no number for the challenge
  window or for the commitment; the task asks for both as plan values with a justification, and for a decision
  on the charge of a release inside the lockout.
- **Decision.**
  1. **Plan values.** `FlowConfig` holds them beside the pack values of 01; `tests/data/test_flow_defaults.gd`
     cites each row of this table word for word:

     | Tunable | Value |
     |---|---|
     | `powerstep_challenge_window_seconds` | 0.4 |
     | `powerstep_commitment_factor` | 0.97 |
     | `powerstep_commitment_seconds` | 0.3 |
     | `powerstep_cashout_variant` | 0 (`MINI_TURBO_AND_FLOW`) |
     | `powerstep_flow_only_cashout_flow` | 8, 24, 60 |

     **Challenge window 0.4 s** (24 / 48 ticks at 60 / 120 ticks per second), measured like the perfect window:
     the ticks up to and including the last safe initiation of the dodge (TD-048 item 2). It is twice the perfect
     window and holds it (`FlowConfig.problems()` refuses a shorter one), so a perfect dodge with E held is
     always also a qualified transition and the shared reward group of 01 can arise; it is wide and teachable
     (01 "Perfect actions": "Start with wide, teachable time windows"); and it is reachable inside the approach
     of every dodge opportunity: at the speed cap the approach trigger lies 12 m (40 / 80 ticks) before the reach
     of the blocker and the last safe initiation 33 / 66 ticks after the trigger, so the window starts 10 / 19
     ticks after it. A lane change that starts earlier is a safe skid without charge (`outside_window`).
     **Commitment: the strongest multiplier times 0.97 for 0.3 s after the lane change of the skid completes**
     (18 / 36 ticks). "Slight": a target 3 % lower, under half of the smallest mini-turbo bonus of 8 %. By an
     estimate from the eased acceleration (TD-028 item 8), not a measurement, it costs roughly 0.1 m per skid at
     12 m/s (3 % of 12 m/s for 0.3 s). It makes an empty weave with E held strictly slower than running
     straight (06: "no empty zigzag advantage"; `tests/flow/test_powerstep_rules.gd` compares the distance after
     10 s of the weave with the straight run from the same start, at 12 and 18 m/s and at both rates), while one
     qualified transition cashed out at tier 1 still comes out ahead: by the same kind of estimate (8 % of 12 m/s
     for 0.8 s, about 0.77 m, less the commitment) it gains about 0.7 m; task `02-skilled-vs-safe` measures such
     gains. It starts only after the lane change has completed, so the lane change itself has the ticks, the
     lateral path and the forward speed of a normal one ("Normal evasive movement remains available while
     holding E"). A new skid replaces a running one; commitments never stack.
     **`flow_only` amounts 8, 24 and 60 FLOW**: the FLOW that buys the same speed-time as the mini-turbo of the
     tier at the exchange rate of a normal boost (40 FLOW for +20 % during 1.5 s, 30 %·s): tier 1 is 8 % x 0.8 s
     = 6.4 %·s, 8.5 FLOW, rounded down to 8; tier 2 is 15 % x 1.2 s = 18 %·s, 24 FLOW; tier 3 is 25 % x 1.8 s =
     45 %·s, 60 FLOW. **The default is the tables of 01** (`MINI_TURBO_AND_FLOW`: the mini-turbo, and the +10 of
     each transition), provisional until task `02-skilled-vs-safe` runs the A/B of 06 experiment 2 and confirms
     or changes it by a TD entry with the numbers. _(Confirmed by TD-051.)_
  2. **The skid.** Every lane change on the ground (or in a slide) that starts while E is held is a skid
     (`FlowEconomy.start_skid`, event `skid_started`), matched to an opportunity or not, so that the
     commitment is the price of every E-held lane change. E counts as held in the tick in which the lane change
     starts (a queued shift: in the tick in which it starts, after the change before it completed); from then on
     it must stay down until the transition qualifies (item 3). A lane change in the air with E held is no skid
     (01 describes a ground skid; the opportunities of Phase 02 have the surface `ground`), recorded as
     `airborne`.
  3. **The qualified transition.** A skid matched to a live dodge opportunity by the rules of TD-048 item 4 is an
     attempt with the Powerstep flag (`SkillState`). It qualifies when the racer has fully cleared the hazard
     (the clearance boundary of the opportunity) **after** its lane change has completed, if it started inside
     the challenge window **and E has stayed down from the tick in which its skid was judged up to and including
     that tick**; it is decided in that tick, the clearance tick, after the perfect dodge of the same attempt.
     _Amended by task `02-powerstep-chain-fix1-1` (review REV-02-powerstep-chain, ISSUE-1)_: 01 "Perfect
     actions", the Powerstep row: "Complete qualified transition while modifier held". The completion point is
     the qualification tick, not the completion of the lane change: a qualified transition (01) is one that
     clears its hazard **and** completes its lane change, so it is complete only when both have happened. A
     release that the economy judges in any later tick of the attempt (E up, a release and a press inside one
     tick, or a tap; `FlowEconomy.released()`) ends its Powerstep in that tick: the record `released`, no grant
     and no charge, and a press of E afterwards does not bring it back. The flag of the attempt is cleared, so its
     dodge is resolved and paid as without E (the perfect dodge is unaffected). A release in the qualifying tick
     counts, because a release is judged before the movement; therefore a charge is only ever created while E is
     down, and the next release cashes it out. A release in the tick in which the skid is judged comes before
     the lane change of that tick and does not count. The canonical bytes keep their layout and their values
     (the flag stays 0 or 1), so the snapshot version stays 4 and no pin changes.
     Each opportunity qualifies once per racer and race: its key (race, racer, opportunity, action code
     3) enters the ledger, and the attempt is the racer's only one on it, so a repeated approach after a recovery
     or a respawn and a replay after a restore qualify nothing twice. A hit or a fall before the clearance is
     `hit`, a change back into a lane of the hazard `not_cleared`, a skid that matches no opportunity
     `no_opportunity`, one of a protected racer `protected`, a second one on an opportunity `duplicate`. Tagged
     technical route transitions are Phase 03.
  4. **The shared reward group.** The Powerstep grant (+10 base) goes to the reward group of the hazard, after
     the perfect dodge of the same attempt (+15). The group pays its highest base once (TD-044 item 4): 15 when
     the dodge was perfect (the Powerstep record is `shared`), 10 when it was not; the combo steps once; the
     chain gains one charge.
  5. **The chain.** A qualified transition adds one to the chain and its charge, at most
     `powerstep_max_transitions` (3); a fourth raises no tier. The gap is counted between qualification ticks:
     a chain whose last transition qualified in tick Q expires in tick Q + G + 1 (G = `seconds_to_ticks(1.8)`,
     108 / 216), before the movement, with the reason `gap`; a transition that qualifies in tick Q + G extends
     it. A crash (hit or fall; the respawn of a fall is part of it) discards the chain with the reason of its
     recovery (TD-046), the finish with `finished`. A forced route reset belongs to the route transitions of
     Phase 03. A discarded chain is never cashed out ("discard charge in prototype").
  6. **The release and the cashout.** A release of E is judged before the movement of its tick, after the chain
     gap: E down in the last tick and up now, or pressed again since (a release and a press inside one tick), or
     a press shorter than one tick. Without a chain it changes nothing (`empty_chain`: "no empty-chain boosts").
     With one, it consumes the chain and the charge in that tick and cashes out its tier: the mini-turbo of the
     tier, which drives the movement of that tick and the next `seconds_to_ticks(seconds of the tier)` − 1 ticks
     (`mini_turbo`), or with `FLOW_ONLY` a passive grant of the FLOW of the tier keyed (race, racer, last qualified
     opportunity, action code 4), which no replay pays twice, without a combo step (`flow_only`).
  7. **The lockout, and the charge of a refused release.** The lockout of 1.5 s (K = 90 / 180 ticks) starts when
     a mini-turbo ends (its last tick, or a crash or the finish), and with `FLOW_ONLY` at the cashout itself: as
     the boost cooldown of TD-045 item 5, a release in a tick that began in the lockout is refused (`lockout`),
     and the first tick free of it is K ticks after the first tick without the mini-turbo. A release while a
     mini-turbo runs is refused too (`mini_turbo_active`), so two mini-turbos never run at once. **A refused
     release with a chain consumes the chain** and its charge (`chain_expired` with the refusal as reason): 01
     "On releasing E, consume charge immediately; never stack duplicate cashouts". Keeping the charge would let
     a player hold a charged chain through the lockout and bank the mini-turbo for later, a stacked cashout by
     another route.
  8. **Speed.** The mini-turbo is one more source of the strongest-multiplier rule of TD-045: the movement gets
     the largest of boost, Overdrive and mini-turbo, capped at 18 m/s by the integrator; when one ends, the
     strongest remaining one applies from the next tick. The commitment multiplies the strongest one. A crash
     ends the mini-turbo (plan section 4.3); nothing about it protects from a hit.
  9. **Events and reasons.** Five types are appended to `RaceEvents.ORDER` after `perfect_action`:
     `skid_started`, `powerstep_qualified`, `powerstep_cashout`, `chain_expired`, `mini_turbo_ended`
     (`docs/ARCHITECTURE.md` section 4.16). Every Powerstep outcome is a record of the skill log: `powerstep`
     (`granted`, `shared`, `meter_full_combo_only`, `outside_window`, `hit`, `not_cleared`, `duplicate`,
     `no_opportunity`, `airborne`, `protected`, `released` (item 3), or the economy's `ledger_full` /
     `invalid`), `powerstep_cashout`
     (`mini_turbo`, `flow_only`, `empty_chain`, `mini_turbo_active`, `lockout`) and `chain_expired` (`gap`, a
     crash, `finished`), each with the tier.
  10. **Layout and version.** `FlowComponent.write_to` writes `PowerstepState` after the boost: `modifier_held`
      (bool), then the chain, the charge, the last qualified tick and opportunity, the tier and the ticks of the
      mini-turbo, the lockout and the skid (s64 each): 65 bytes. Each attempt gains its Powerstep flag (u8, 27
      bytes). A racer without attempts is 339 bytes, a snapshot 400 for one racer and 1,441 for four;
      `SNAPSHOT_VERSION` is 4 and snapshots of versions 1 to 3 are refused. `PowerstepState.read_from` and
      `RaceSimulation.restore` refuse a state that the economy cannot reach. Every race pin changed and was
      re-pinned by `docs/TESTING_GUIDE.md` section 9.3 (old and new values in `COMMANDS.md` section 4.6 of the
      evidence); the pins of `MotionState` are unchanged; the 14 Phase 01 scripts never hold E and keep their
      finish ticks and fractions.
- **Alternatives.** A fixed distance before the hazard as the challenge window: rejected, 01 and TD-048 measure
  timing from the last safe initiation at the actual speed. A challenge window equal to the perfect window:
  rejected, then every qualified transition would also be a perfect dodge and the Powerstep alone would never pay
  its own +10, so the shared group of 01 would be moot. A commitment during the lane change: rejected, the lane
  change would then differ from a normal one. No commitment: rejected, an empty weave with E held would then cost
  exactly nothing, and 01 names a commitment. Keeping the charge of a release refused in the lockout: rejected
  (item 7). Counting the gap from the start of the lane change: rejected, a transition is qualified only when its
  hazard is cleared, so its time is the clearance tick. Requiring E only in the tick in which the lane change
  starts (the first form of item 3): rejected by review REV-02-powerstep-chain, against 01 "Complete qualified
  transition while modifier held". Requiring E only up to the completion of the lane change: rejected, a
  release between that completion and the clearance would still qualify with E up and leave a charge that no
  release cashes out until E is pressed again.
- **Consequences.** A step judges one more release per racer and tick (a few comparisons; the step cost is in
  `COMMANDS.md` of the evidence and is measured again by task `02-phase02-performance`). Task
  `02-flow-hud-feedback` reads the five events and the state for the sparks, the pips and the GOLD STEP callout;
  task `02-skilled-vs-safe` runs the A/B of the two variants.
- **Status.** Decided; implemented by task `02-powerstep-chain`; item 3 (E held up to the qualification) amended
  and implemented by task `02-powerstep-chain-fix1-1` (evidence
  `development/autonomy/evidence/02-powerstep-chain-fix1-1/COMMANDS.md`).
- **Links.** TD-028, TD-035, TD-044 to TD-048; `docs/plans/PHASE_02.md` sections 3, 4.1, 4.3 and 4.4;
  `docs/FLOW_SYSTEM.md` section 15; `tests/flow/test_powerstep_rules.gd`, `test_powerstep_chain.gd`,
  `tests/data/test_flow_defaults.gd`.

### TD-050 The marked launch: a ramp of the ground profile, the trick and landing windows, the landing penalty, the airborne priority of `JUMP_CONTEXT`, snapshot version 5

_Appended by task `02-trick-landing` on 2026-12-25. It completes item 3 of TD-028 (the contextual priority of
`JUMP_CONTEXT`) and extends the layout of TD-049 (snapshot version 5)._

- **Context.** 01 "Perfect actions": "Aerial trick | One press during a marked ramp/drop trick window (initial
  0.30 s); credit after controlled landing. | 10" and "Perfect landing | Press Space in last 0.15 s before eligible
  surface contact; land safely. | 15"; "Perfect landings preserve momentum where marked drops would otherwise apply
  a small landing penalty; no penalty on ordinary small jumps. Trick animation must not lock steering or create an
  unavoidable hit. One trick per eligible launch, one landing reward per eligible drop; repeated jumps on flat
  ground are not opportunities." 01 "FLOW economy": "A ramp trick and landing may both qualify only if distinct
  authored action windows and IDs; cap shared launch/landing group base gain at 25." 01 "Inputs": "Space airborne
  priority: valid grind hop (if grinding), valid pre-landing technique, valid trick window, then card-based
  additional jump; only consume one action per press." 05 asks Phase 02 for "one trick/landing opportunity". 01
  gives no number for the landing penalty, the place of the trick window after the take-off, or the shape of the
  ramp.
- **Decision.**
  1. **The ramp is ground, in track-local coordinates.** `LaunchRamp` (`scripts/movement`): across its lanes the
     surface rises in a straight line from the route surface at `start_s` to `lip_height_m` at the lip `lip_s`,
     and drops back to the route surface beyond the lip. `GroundProfile.set_ramps` hands the ramps to the
     movement; `MovementIntegrator.step_on_course(..., ground)` asks the profile about ramps only. A racer on the
     ground follows the surface; one that runs over the lip on the ground takes off with `launch_speed_mps`
     upward (`LAUNCHED`), the part of the tick after the lip flown on the parabola of the jump gravity (TD-028
     item 6), so the arc is the same at every tick rate within the rounding of a tick. A jump on the ramp is an
     ordinary jump and no launch; leaving the ramp sideways is a drop without launch. Lane changes stay possible
     in the air (TD-028 item 4). A route without ramps moves as in Phase 01, to the bit: the pins of
     `MotionState` are unchanged.
  2. **The launch is data.** `LaunchOpportunity` (`scripts/flow`) in `SkillOpportunitySet.launches`: the ramp
     (its id is the opportunity id of the trick), the eligible landing surface with an id of its own, its lanes
     and its stretch, the offset of the trick window after the take-off (`trick_offset_seconds`, 0.05 s: 3 / 6
     ticks at 60 / 120 ticks per second) and the launch/landing reward group. The window lengths are tunables of
     `FlowConfig` (pack values of 01): the trick window `trick_window_seconds` (0.30 s, 18 / 36 ticks from the
     tick T + offset, T the take-off tick) and the landing window `landing_window_seconds` (0.15 s, the 9 / 18
     ticks up to and including the contact tick C).
  3. **Plan value.** `FlowConfig` holds it beside the pack values; `tests/data/test_flow_defaults.gd` cites this
     row word for word:

     | Tunable | Value |
     |---|---|
     | `landing_penalty_speed_factor` | 0.85 |

     A racer that lands on the eligible landing surface without a perfect landing keeps 85 % of its forward
     speed; the eased acceleration (TD-028 item 8, rate 4 per second) brings it back. By the closed form of that
     ease, not a measurement, the distance lost is about 0.15 · v / 4: 0.45 m at 12 m/s and 0.68 m at 18 m/s
     (about 0.04 s), a tenth of the minor hit (half the speed) and far less than the 15 FLOW of a perfect landing
     buys: "small". A perfect landing keeps all of the speed ("preserve momentum"); a landing elsewhere and every
     ordinary jump on flat track have no penalty and need no input.
  4. **The airborne priority of `JUMP_CONTEXT` (item 3 of TD-028).** While a launch of the racer is open (its
     `LaunchState`), a `JUMP_CONTEXT` press is judged before the movement of its tick
     (`SkillActionValidator.take_air_press`): first by the landing window (01: "valid pre-landing technique"),
     if it is open and has taken no press, then by the trick window under the same condition. The first window
     that takes the press uses it, and the race removes the press from the input of the movement, so it starts
     no jump and fills no jump buffer: one press is used by one action at most (01: "only consume one action per
     press"); a press that both windows would accept is the landing's. A press in a window that has taken one
     already is `duplicate`; a press outside both windows is `outside_window` with a `skill_missed` event;
     neither is taken, and it reaches the movement unchanged, where it is the buffered jump request of Phase 01.
     The grind hop (Phase 03) and the card-based additional jump (Phase 06) do not exist yet and take nothing;
     their phases insert them at the places that 01 gives them. On the ground, and in the air without an open
     launch, `JUMP_CONTEXT` is the jump of Phase 01. `JUMP` (W) never reaches a window: it never tricks and
     never lands. `docs/ARCHITECTURE.md` section 4.10 records the rule.
  5. **Placement on the greybox course.** One launch in `resources/maps/greybox_opportunities.tres`: ramp 1001
     in lane 0 from 642 m to the lip at 648 m (lip 0.8 m, take-off 10 m/s upward), eligible landing surface 1002
     across lanes 0 to 4 from 648 m to 672 m, trick offset 0.05 s, reward group 1000. Lane 0 between the full
     blocker of row 620 and the overhead sign of row 680 holds no proxy, and no racer volume of the 14 recorded
     Phase 01 scripts reaches lane 0 from 613 m to 691 m at either rate (`tests/flow/launch_place_tool.gd`;
     `COMMANDS.md` section 2.3 of the evidence). So no script passes over the ramp, none was re-recorded, and
     their finish ticks and fractions are unchanged. `RaceCourse.problems` refuses a launch before the start or
     beyond the finish, a proxy that reaches the ramp or the landing surface, and a recovery anchor on the ramp;
     every hazard keeps a safe option at 12 and at 18 m/s with the ramp in the ground, and a run over the ramp
     takes off and passes without a hit (`tests/race/test_course_safe_options.gd`).
  6. **Judging and payment.** A landing without a hit or a fall is the "controlled landing" of 01: it pays the
     trick if the trick window took a press (one per launch), then judges the landing. On the eligible landing
     surface a press that the landing window took pays the perfect landing (one per launch) and keeps the
     forward speed; without one the landing penalty of item 3 applies (reason `no_press`, or `outside_window`
     when a press came after the trick window and before the landing window). A landing elsewhere pays no
     landing and costs nothing (`not_eligible`). A hit or a fall during the launch closes it unpaid (`hit`), and
     so does the finish (`finished`). Both grants go through `FlowEconomy.grant` with keys of their own
     (`SkillActionId` action code 5 with the id of the ramp for the trick, 6 with the id of the landing surface
     for the landing) in the one reward group of the launch, kind `LAUNCH`: base cap 25 (01 "FLOW economy"), at
     most 40 after the multiplier (TD-044; `docs/FLOW_SYSTEM.md` section 3). The changes of the judge become the
     events `perfect_action` (tag `trick` or `perfect_landing`), `skill_missed` and `landing_penalty`, the last
     two appended to `RaceEvents.ORDER`; every outcome is a record of the skill log with its reason
     (`docs/FLOW_SYSTEM.md` section 16.5).
  7. **State, layout and the re-pin.** `LaunchState` in `RacerState.launch`, written after the skill state: the
     trick id of the open launch, the take-off tick, the predicted contact tick, and the ticks of the trick press,
     of the landing press and of the last missed press (s64 each, 48 bytes). A racer without attempts is 387
     bytes, a snapshot 448 for one racer and 1,633 for four; `SNAPSHOT_VERSION` is 5 and the layouts of versions
     1 to 4 are refused. `LaunchState.read_from` and `RaceSimulation.restore` refuse a state that the judge
     cannot reach; a restore inside a flight replays it and pays it once. Because every state now holds the
     launch, the race pins changed and were re-pinned by `docs/TESTING_GUIDE.md` section 9.3: `PINNED` of
     `tests/race/test_race_determinism.gd` (4 values), `PINNED` of `tests/race/test_recorded_scripts.gd` (28
     values) and `HEADLESS_FINAL_HASH` of `tests/app/test_scripted_race_runs.gd` (2 values), old and new values in
     `repin_first_run.txt` of the evidence and in the comment beside each pin. `FINISHES` (the finish ticks and
     fractions of the 14 scripts at both rates) and the free-run and hazard-run pins of `MotionState` are
     unchanged.
  8. **Camera and visuals.** The follow camera keeps V2 at the apex of the launch (smallest margin of the racer
     0.1895 of the viewport height, limit 0.1) and V3 for its landing (lift 0.309 of the apex, limit 0.5; no
     overshoot; settled within 0.0135 m) at 12 and at 18 m/s with the four frame sequences, its parameters
     unchanged (`tests/camera/test_launch_view.gd`; `COMMANDS.md` section 7.3 of the evidence). On the ramp near
     the lip the top of the racer's head projects above the ground band of V2, which holds on the flat surface
     (KI-067). `CourseVisuals` draws the ramp as a wedge per lane and the eligible landing surface as a marking per
     lane from the data, with no collider; `tests/environment/test_course_visuals.gd` compares them with the data
     (proxy against mesh). On a course of `RoutePieces` (a route that slopes or turns) they are pieces that follow
     their route instead (TD-063 decision 1; `tests/environment/test_route_visuals.gd`).
- **Alternatives.** A trick window from the take-off tick itself: rejected, the press of the tick of the take-off
  is read before the movement of that tick, while the racer is still on the ramp, so the window starts in the air
  (`trick_offset_seconds`, data). A landing window measured to the actual contact instead of the contact predicted
  at the take-off: rejected, a press must be judged in its own tick, before the contact is known; the prediction
  uses the air step of the integrator, so it is the contact of a flight that nothing disturbs, and a hit or a fall
  closes the launch. The trick before the landing in the priority: rejected, 01 puts the pre-landing technique
  first. Letting a press that a window took also start the jump buffer: rejected, one press would then be used by
  two actions (a landing and a jump after it). A landing penalty on every landing from the air: rejected, 01 "no
  penalty on ordinary small jumps". Re-recording the scripts with the ramp on their lanes: not needed, no script
  reaches the place (item 5).
- **Consequences.** A step judges one more press per airborne racer and tick and asks the ground profile for the
  ramp under the racer (the step cost is measured again by task `02-phase02-performance`). Task
  `02-flow-hud-feedback` reads the events for the trick and landing callouts, task `02-flow-audio-cues` for the
  cues; trick animation is Phase 07. Phase 03 inserts the grind hop and Phase 06 the card jump into the priority
  of item 4.
- **Status.** Decided; implemented by task `02-trick-landing` (evidence
  `development/autonomy/evidence/02-trick-landing/COMMANDS.md`).
- **Links.** TD-005, TD-007, TD-028, TD-031, TD-044 to TD-049; `docs/plans/PHASE_02.md` sections 3, 4.1 and 4.4;
  `docs/ARCHITECTURE.md` sections 4.10 and 4.25; `docs/FLOW_SYSTEM.md` section 16;
  `tests/movement/test_launch_ramp.gd`, `tests/flow/test_trick_landing.gd`, `tests/camera/test_launch_view.gd`,
  `tests/environment/test_course_visuals.gd`, `tests/race/test_course_safe_options.gd`,
  `tests/data/test_flow_defaults.gd`.

### TD-051 The default cashout variant `MINI_TURBO_AND_FLOW` is confirmed by the A/B of 06 experiment 2; no tunable changes

_Appended by task `02-skilled-vs-safe` on 2026-12-26. It decides what item 1 of TD-049 left provisional._

- **Context.** 01 "Powerstep — signature drift mechanic": "Compare simplified variant where cashout grants FLOW
  only if mini-turbo plus FLOW creates runaway effects. Do not enable both benefits without balance testing." 06
  experiment 2: "Compare mini-turbo+Flow vs Flow-only." MASTER section 6: "Avoid compounded speed runaway".
  `docs/plans/PHASE_02.md` section 5 ("Cashout variant") and item 1 of TD-049: this task runs the A/B and confirms
  or changes the default by a TD entry with the numbers; risk P4: tunables change only by a TD entry with them.
- **Measurement.** `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --experiment=2
  --out=<log>` (command, summary and exit code 0 in `COMMANDS.md` of the evidence; log `experiments/e2.jsonl`;
  generated tables in `docs/BALANCE_NOTES.md` section 2). The greybox course, race seed 20261216, slot 0, base
  speed 12 m/s, no cards. The pilot `tests/flow/skill_run_pilot.gd` presses the candidate with the tunables of
  each variant (no AI, no random number); the reference is the committed safe script (60.242 s at both rates,
  FLOW 0). Every run is clean by `CleanFinishChecker`, at 60 and at 120 ticks per second, twice with equal
  hashes. Values at 60 ticks per second; at 120 the improvement differs by at most 0.004 points and the longest
  interval by one tick:

  | Use of E by the pilot | Variant | Improvement % (60 / 120) | Multiplier share | Longest multiplier s | FLOW granted / spent | Boosts / Overdrives / mini-turbos | Largest speed m/s |
  |---|---|---|---|---|---|---|---|
  | chain (the committed skilled run) | `MINI_TURBO_AND_FLOW` | 9.732 / 9.728 | 0.602 | 2.267 | 775 / 760 | 19 / 0 / 10 | 14.400 |
  | chain | `FLOW_ONLY` | 8.253 / 8.253 | 0.445 | 1.800 | 760 / 760 | 14 / 2 / 0 | 15.000 |
  | single (a release after each dodge) | `MINI_TURBO_AND_FLOW` | 9.677 / 9.675 | 0.605 | 2.267 | 775 / 760 | 19 / 0 / 10 | 14.400 |
  | single | `FLOW_ONLY` | 9.579 / 9.578 | 0.547 | 1.500 | 855 / 800 | 20 / 0 / 0 | 14.400 |

- **Decision.** The default stays `MINI_TURBO_AND_FLOW` (0) and is no longer provisional. No tunable changes:
  `FlowConfig`, `resources/flow` and the table of `tests/data/test_flow_defaults.gd` stay as they are.
  1. **No runaway was measured with both benefits.** The largest effective speed is 14.4 m/s (a normal boost,
     x1.2 of 12 m/s), far below the cap of 18 m/s: the strongest-multiplier rule never multiplies a mini-turbo
     with a boost (TD-045). The longest continuous interval under a multiplier is 2.27 s, and the default grants
     no more FLOW than `FLOW_ONLY` (775 against 760 with the chain and 855 single).
  2. **The default gives the larger skill gap** at both rates and with both uses of E: 1.48 points more with the
     chain, 0.10 single; both inside the 5 to 12 % of 06 experiment 1.
  3. **`FLOW_ONLY` does not lower the peak.** Its cashout FLOW (8, 24, 60) fills the meter to 100, so the
     pilot's next BOOST is an Overdrive (x1.25, 15.0 m/s), which resets the combo (01), and the run earns less
     afterwards (14 boosts against 19 with the chain).
  4. **The cost is uptime.** With the default 60.2 % of the racing ticks run under a multiplier (44.5 % with
     `FLOW_ONLY` and the chain). It is not permanent (06 experiment 3: "Avoid permanent boost uptime"; no interval
     longer than 2.27 s), and `docs/BALANCE_NOTES.md` keeps it as a watch item for the first playtests.
- **Not decided here.** Whether Powerstep feels like a satisfying drift analogue (06 experiment 2) is human feel
  and stays unverified (KI-007). Its measured time value is small: the same pilot without E (`no_e`) is 0.06
  points faster than the chain (9.789 %), within one route difference (the slide under sign 191, which the run
  without E reaches and the chain does not, because the mini-turbos change the arrival at the scheduled blocker
  202). `docs/BALANCE_NOTES.md` sections 3 and 4 record this as a balance finding with proposals; none is applied
  before a playtest (06: "avoid simultaneous balance changes across all systems").
- **Alternatives.** `FLOW_ONLY` as the default: rejected by the numbers above. Raising the mini-turbo tiers or
  shortening the lockout to give Powerstep more time value: not without a playtest; listed as proposals.
- **Status.** Decided; task `02-skilled-vs-safe` (evidence
  `development/autonomy/evidence/02-skilled-vs-safe/COMMANDS.md`).
- **Links.** TD-045, TD-049 item 1; `docs/plans/PHASE_02.md` sections 4.2 and 5, risk P4; `docs/FLOW_SYSTEM.md`
  sections 15.6 and 18; `docs/BALANCE_NOTES.md`; `tests/flow/skill_comparison.gd`.

### TD-052 Camera feedback of Phase 02: the boost field of view as a third spring and a hit shake of drawn time

_Appended by task `02-flow-hud-feedback` on 2026-12-26. It extends TD-038 (items 7 and 9 named both changes for
Phase 02) and changes no other entry and no setting of the project file. The offscreen indicators of MASTER 6
are added to this entry by the same task when they are built._

- **Context.** MASTER 6: "slight boost FOV, collision avoidance and reduced-motion settings". 01 "Boost and
  Overdrive": Overdrive has "distinctive gold/character-accent FX, audio, FOV change". 01 "HUD and audiovisual
  feedback" and MASTER 14: "Reduced flashes, effects, speed lines, camera shake". `docs/plans/PHASE_01.md`
  section 4.3 V4: the camera path must not depend on the frame interval.
- **Decision.**
  1. **The field of view widens through a third critically damped spring** of `FollowCameraModel`, beside the
     lateral and the vertical one: its target is the widening that the FLOW state asks for
     (`fov_offset_of`: an Overdrive `overdrive_fov_degrees`, a boost `boost_fov_degrees`, else 0), taken
     between the two drawn states by the interpolation fraction like the racer, and advanced in the same two
     parts of a frame that crosses a tick boundary; a cut snaps it. So it does not depend on the frame
     interval (TD-038 item 3). With reduced motion the target is 0.
  2. **The shake of a hit is a function of drawn race time alone**: `note_hit(state_tick)` takes the tick of
     the first state that shows the hit (the race screen passes the tick of the confirmed `hit` event plus
     one), and the offset across and up is `shake_amplitude_m` × (1 − t / `shake_seconds`)² × a sine of
     `shake_frequency_hz` and of `shake_vertical_frequency_hz` of the drawn time t since then. It starts and
     ends at zero, never exceeds the amplitude, moves only the transform (not the springs, so the steps of V5
     are unchanged) and is off with reduced motion or reduced effects.
  3. **Values** (`FollowCameraConfig`, data file `resources/camera/follow_camera_config.tres`), all plan values:

     | Value | Start | Meaning and reason |
     |---|---|---|
     | `boost_fov_degrees` | 1.5 degrees | Widening in a boost: "slight"; 62 becomes 63.5 |
     | `overdrive_fov_degrees` | 3.0 degrees | Widening in an Overdrive: larger than a boost, and 62 + 3 = 65 stays at the top of the range of MASTER 6 |
     | `fov_rate` | 6 per second | Natural frequency of the spring: the widening is 98 % reached after about 1 s, inside a boost of 1.5 s |
     | `shake_amplitude_m` | 0.06 m | Largest offset of a shake, about 0.4 % of the picture width at the distance of the racer |
     | `shake_seconds` | 0.35 s | Length of a shake: brief, gone well before the recovery of a minor hit ends |
     | `shake_frequency_hz` | 17 Hz | Frequency across |
     | `shake_vertical_frequency_hz` | 23 Hz | Frequency up and down, not a multiple of the first |
  4. **Offscreen indicators** (MASTER 6: "unobtrusive offscreen indicators"; 08 section 3: "compact, visible and
     not obstructive"), added on 2026-12-26 by the same task. `OffscreenIndicators.locate(camera transform,
     field of view, aspect, point, inset)` (scripts/camera, a pure function of the drawn camera) gives a
     `Placement`: not shown for a point inside the view; otherwise the place on the edge of the picture, moved
     `inset` inside it (the race screen passes 0.025 of the width and 0.045 of the height: the 32 px margin plus
     half an indicator), the direction towards the point, and `behind` for a point behind the camera, which is
     placed on the bottom edge. The race screen asks for the chest of each rival (1 m above its feet) between its
     last two states, like the shown racer. `HudOffscreenMarkers` (scripts/ui) holds three fixed markers, an arrow
     in the athlete colour with the athlete name; a marker keeps out of the corner panels and of the callouts by
     moving along its edge towards the middle, is moved only when its place changed by a pixel, and gets its
     colour and name only when its rival changed.
- **Alternatives.** A shake from a random stream per frame: rejected, it depends on the frame interval (V4). A
  field of view that steps at the start of a boost: rejected, a step of the picture. A widening above 65 degrees
  in an Overdrive: not taken; it would leave the range of MASTER 6 during the most watched moment. Indicators for
  rivals in the view too (name tags): not taken, the pitch shows none and they would cover the track.
- **Status.** Implemented by task `02-flow-hud-feedback` (evidence
  `development/autonomy/evidence/02-flow-hud-feedback/COMMANDS.md` sections 4 and 5): `tests/camera/test_boost_view.gd`
  (V4 of the widening and the shake at 1/60, 1/165 s and the irregular sequence against 1/120 s; the bounds; V2,
  V5 and V7 during boost and Overdrive at 12 and 18 m/s; the reduced flags), `tests/ui/test_hud_feedback.gd` (an
  indicator is shown if and only if the rival is outside the view).
- **Links.** MASTER 6 and 14; 01 "Boost and Overdrive", "HUD and audiovisual feedback"; TD-038;
  `docs/plans/PHASE_01.md` section 4.3; `tests/data/test_camera_defaults.gd`.

### TD-053 FLOW effects of the racer and of the screen: fixed pools with caps, drawn time, and the reduced flags

_Appended by task `02-flow-hud-feedback` on 2026-12-26. Changes no other entry and no setting of the project file._

- **Context.** 01 "HUD and audiovisual feedback": "Powerstep sparks show charge, small optional three-pip feedback
  ... Local character colour remains identity; tier colour plus shape/label communicates state"; 01 "Powerstep":
  "lean, shoe sparks, motion trail"; 01 "Boost and Overdrive": "distinctive gold/character-accent FX"; MASTER 14:
  "Reduced flashes, effects, speed lines, camera shake"; 09: capped effects, no unbounded spawning.
- **Decision.**
  1. **The effects of the shown racer** are a pure model (`RacerEffectsModel`, scripts/racers) drawn by
     `RacerEffects` (one `MultiMeshInstance3D` per shape, as many instances as the cap, made once). Each effect is
     a ring pool of a fixed size, its cap: a new particle replaces the oldest. Caps and tunables are data
     (`RacerEffectsConfig`, `assets/effects/racer_effects.tres`): sparks 24 (6 with reduced effects), trail
     streaks 20, accent bands 20, pips 3.
  2. **Sparks** leave the shoes while a skid runs (`PowerstepState.skid_ticks_left`) and more slowly while the
     chain holds charge. Their tier is the charge (at least 1 in a skid), and each tier has a colour and a shape:
     tier 1 Powerstep a cube in cyan (the blue of the palette), tier 2 Hyperstep a purple prism, tier 3 Gold Step a
     diamond in the gold of the palette (`yellow`). **Pips:** three
     behind the heels while a skid runs or charge is held; as many lit as the charge, in the shape and colour of
     its tier, the others dim rings. **Trail:** two flat streaks behind the shoes, by priority an Overdrive (gold),
     a boost (cyan), a mini-turbo (the colour of its tier), a skid (the tier of its sparks); an Overdrive adds the
     accent band in the colour of the athlete.
  3. **Drawn time, seeded.** Particles are born on clocks of the drawn race time, and the direction of each spark
     comes from a generator seeded with the seed of the racer and the number of its clock tick, so the same race
     drawn in other frame intervals gives the same sparks. The model reads copies of state and writes none (R6).
  4. **The screen layer** (`HudBoostOverlay`, scripts/ui): speed lines in the outer band of the picture while a
     boost (cyan) or an Overdrive (gold) of the local racer runs, a fixed number (`HudConfig.speed_line_count` 16,
     at most 32) between the shares 0.85 and 1.45 of the inscribed ellipse (from 0.8 on every point lies outside
     the centre corridor), and a gold edge flash of `flash_seconds` 0.3 s at alpha 0.55 when the Overdrive of the
     local racer starts (a confirmed `overdrive_started`). Colours are names of the theme palette.
  5. **Reduced flags.** The race screen hands `reduced_effects or reduced_motion` to the effects, to the camera
     shake and to the screen layer: no trail, no accent, sparks at their reduced cap, no speed line, no flash, no
     shake. The pips stay (they show the charge). The field-of-view widening follows reduced motion only (TD-052).
     A pool without a live particle is skipped in a frame (09: no work for an effect that shows nothing).
- **Alternatives.** `GPUParticles3D` emitters: not taken in Phase 02; their particle count is a property of the
  emitter but their timing follows the engine clock, not the drawn race time, and Phase 09 makes the final effects.
  Spawning a node per spark: rejected (unbounded nodes, 09).
- **Status.** Implemented by task `02-flow-hud-feedback`: `tests/racers/test_racer_effects.gd` (over a scripted race
  of 60 s, 3600 frames: most alive sparks 19 of 24, pips 3 of 3, trail 20 of 20, accent 13 of 20; tiers 0, 1 and 2
  of the chain seen; the reduced flag) and `tests/ui/test_hud_feedback.gd` (speed lines at their cap and outside the
  centre at three sizes, the flash brief and local only, the reduced flags). TEMPORARY shapes: Phase 09 makes the
  final effects.
- **Links.** 01 "Powerstep", "Boost and Overdrive", "HUD and audiovisual feedback"; MASTER 14; 09; TD-052; TD-054.

### TD-054 The FLOW panel and the skill callouts of the live HUD

_Appended by task `02-flow-hud-feedback` on 2026-12-26. Extends TD-040 (the HUD shell); changes no setting of the
project file._

- **Context.** 08 section 5, bottom left: "segmented cyan-to-purple meter, combo xN, real value and readiness text,
  gold accent at full Overdrive. One meter only". MASTER 10: "Use actual host-confirmed race state, not the example
  numbers"; "Brief skill callouts ... use reserved safe regions". 01: "no giant notifications over hazards".
  `docs/VISUAL_REFERENCE_MAP.md` section 5 item 8: the segments of the FLOW bar.
- **Decision.**
  1. **Binding.** `FlowViewModel` takes the FLOW of the local racer from the state copies of the driver and from
     confirmed events; three signals (meter, status, combo) fire only when a value of their group changed, and
     the panel assigns a text only then (09).
  2. **Empty state** until the first grant of the race (a confirmed `flow_granted` of the local racer, or a state
     that holds FLOW, a combo or a running boost): the title and unlit segments, no number.
  3. **Value and segments.** The value as "64 / 100"; ten segments, so that both thresholds lie on a segment
     boundary (40 lights four, 100 all ten), with a marker after the fourth: READY appears exactly when the fourth
     segment lights, OVERDRIVE READY when the tenth does. A segment lights only for a whole tenth that the value
     holds (39 lights three). Lit segments run from cyan to purple; at a full meter or a running Overdrive
     the panel takes its gold style.
  4. **Status line:** READY from the boost threshold (40), OVERDRIVE READY from the Overdrive threshold (100), BOOST
     or OVERDRIVE while one runs. **Combo:** "COMBO N" and the tier "×N" beside the title, the multiplier of the
     next qualifying event (`FlowEconomy.tier_multiplier`).
  5. **Callouts** (`HudCalloutModel`, `HudCalloutStack`, `HudCalloutRow`): PERFECT DODGE, PERFECT SLIDE, TRICK and
     CLEAN LANDING from a confirmed `perfect_action` with the tags `perfect_dodge`, `perfect_slide`, `trick` and
     `perfect_landing`, GOLD STEP from a confirmed `powerstep_qualified` with the tag `gold_step`. A refused grant
     publishes no event and shows none. The FLOW of a callout is the sum of the `flow_granted` events of the local
     racer in its tick; the first callout of a tick takes it, a second shows its label alone. _(Narrowed by TD-064
     item 1, task `03-traversal-feedback-fix1-1`: each callout shows the FLOW of its own grant, found by its reward
     key in the ledger of the state; the label alone only when that grant paid 0.)_ A callout lasts
     `HudConfig.callout_seconds` (1.2 s, at most 2.0); at most three rows, the newest at the bottom, in the
     reserved region above the FLOW panel, outside the centre corridor x 0.25 to 0.75, y 0.20 to 0.80. Each kind
     has its own label and its own shape (a panel style of the theme), so no state is told by colour alone; the
     athlete colour is not used for a state.
- **Alternatives.** Seven segments as in the pitch art: rejected, 40 would fall inside a segment (VISUAL_REFERENCE_MAP
  section 5 item 8). Callouts in the centre of the picture: rejected (MASTER 10, 01). A callout for every grant:
  not taken, a grant without a skill event (a clean section, a cashout) has its value in the meter.
- **Status.** Implemented by task `02-flow-hud-feedback`: `tests/ui/test_flow_view_model.gd` (at 60 and 120 ticks
  per second), `tests/ui/test_flow_hud.gd` (600 frames with grants, a boost and an Overdrive: node ids unchanged,
  assignments only on a change; callouts only for confirmed events, their duration, the layout at three sizes,
  shapes and labels), `tests/ui/test_ui_theme.gd` (no colour literal in the new HUD files). Final HUD art: Phase 09;
  licensed type: KI-008.
- **Changes found by the captures (2026-12-26).** (a) The callout rows of 84 px reached 0.72 px beyond the margin
  through the slant of their style: its expand margins -6 -> -8. (b) At a full meter the footer `OVERDRIVE READY`
  and a combo of two digits widened the panel from 480 to 485 px: the theme measure `flow_panel_width` is 512, the
  width that the widest reachable state needs (500 px with a combo of three digits) with room to spare; the
  600-frame test checks the content width in every frame and in that state. (c) The indicators of rivals behind
  the camera (TD-052 item 4) all point to nearly one place of the bottom edge: `HudOffscreenMarkers.spread` puts the
  markers of one edge in order along it and pushes them apart by the extent of arrow and name, keeping the middle
  of the group (`tests/ui/test_hud_feedback.gd`). Evidence: `development/autonomy/evidence/02-flow-hud-feedback/
  COMMANDS.md` 8.5, 9.1 and 9.3; `CAPTURES.md`.
- **Links.** 08 sections 3, 5 and 7; MASTER 10; 01 "HUD and audiovisual feedback"; TD-040; TD-053;
  `docs/FLOW_SYSTEM.md` section on feedback.

### TD-055 KI-056: the first tick of a lane change stays drawn by the interpolation of TD-002

_Appended by task `02-flow-hud-feedback` on 2026-12-26 (docs/plans/PHASE_02.md section 8, item 8). Changes no other
entry and no setting of the project file._

- **Context.** KI-056: a frame that steps one tick and is drawn at interpolation fraction exactly 0 shows the
  state before that tick, so the first tick of a lane change is seen one frame later than a jump or a slide, whose
  clip changes from the state of the start tick at once.
- **Decision.** **The current drawing stays**: the racer is drawn between the states of the last two ticks at the
  fraction of the frame (TD-002 item 4), and no tick is drawn before the frame time has reached it. Drawing the
  first tick at fraction 0 would need either a step-and-hold of the lateral position (every lane change would start
  with an uneven step) or a prediction of the integrator in the presentation (a second copy of movement rules
  outside the simulation, against R6). The lag is at most one frame, only in a frame whose time ends on a tick
  boundary and whose last tick is the first tick of the lane change; it lies inside L3 and inside the visual delay
  of up to one tick that TD-002 accepts. Whether it is felt is judged with the playtests of KI-007.
- **Status.** Decided and tested: `tests/app/test_simulation_driver.gd`
  `test_ki_056_a_lane_change_is_drawn_in_the_frame_of_its_first_tick_or_the_next` drives the real driver with the
  frame sequences of the camera kit (1/60, 1/120, 1/165 s and the seeded irregular one) at 60 and 120 ticks per
  second and draws the racer with the drawing code of the race screen: every lane change is drawn in the frame of its
  first tick or in the next one, one frame later only at a tick boundary of the frame time, and every frame at
  fraction 0 draws the state before its last tick (evidence `development/autonomy/evidence/02-flow-hud-feedback/
  COMMANDS.md` section 6.3: 32 lane changes, 14 one frame later). KI-056 is resolved by this decision; the feel
  stays unverified (KI-007).
- **Links.** KI-056; KI-007; TD-002; TD-041; `docs/plans/PHASE_01.md` section 4.2 (L3).

### TD-056 The first feedback cues: run-time synthesis, a capped pool of voices, hazard priority, the default bus

_Appended by task `02-flow-audio-cues` on 2026-12-26 (docs/plans/PHASE_02.md sections 3, 8 and 10; risk P9).
Changes no other entry and no setting of the project file._

- **Context.** MASTER section 10 asks for "distinct audio for perfect actions, rising pitch for combo tiers",
  MASTER section 13 for event-driven sounds that never set the timing of an input and for hazard sounds that are
  prioritised, and docs/ARCHITECTURE.md section 2.2 for "pooled, capped playback of event-driven sounds; ducking that
  never suppresses hazard sounds". No sound may be downloaded or recorded (risk P9), and the buses of MASTER section
  14 and music are Phases 09 and 10.
- **Decision.**
  1. *Synthesis at run time, no file.* Every cue is a recipe of numbers (`AudioCue`: notes in hertz played one after
     another, a glide per note, harmonic amplitudes, a share of white noise from a seeded 31-bit linear congruential
     generator through a one-pole filter, attack, exponential decay, an end fade, the peak of the samples and the
     volume of the player), data in `resources/audio/feedback_cues.tres` (`AudioCueSet`). `AudioCueSynth` makes
     16-bit mono `AudioStreamWAV` data from it; it reads no clock, no global random function and no engine state, so
     every generation gives the same bytes. The peak of every cue is at most 0.9 of full scale (`AudioCue.PEAK_MAX`).
     `AudioCueBank` makes the 18 streams of the set (13 cues and the combo cue once per tier) once per process and
     content of the set (110 to 120 ms on the reference PC at 44 100 Hz, measured by `tests/audio/cue_report.gd`),
     when the first race screen is ready, never inside a race. No file is written to `assets/audio`, so
     `docs/ASSET_LICENSES.md` records the cues as synthesised at run time.
  2. *Which cue answers what.* `AudioCueRouter` plays a cue only for a confirmed event of the local racer of the
     race (`perfect_action` by tag, `powerstep_qualified` by tier, `powerstep_cashout`, `boost_started`,
     `overdrive_started`, `hit`, and `combo_changed` with the tag `step` when it raises the tier of the combo), and the
     readiness chimes READY and OVERDRIVE READY when the readiness of the state copy of a frame becomes one of them
     (`FlowViewModel.status_of`). A refused grant publishes no event; an id that is not above the last one taken plays
     nothing, at the bus and again at the router. The combo cue is one recipe raised per tier by the ratios
     `combo_tier_ratios` (0, 2, 4, 5 and 7 semitones above tier 1), which `AudioCueSet.problems` requires to rise
     strictly. The three Powerstep tiers have one, two and four notes.
  3. *Pool and priority.* `AudioManager` holds exactly `voice_cap` players (8), made once; `AudioVoicePool` assigns a
     voice to each cue for its playing time, counted in drawn frame time. A cue takes a free voice; with every voice
     busy it takes the oldest voice of the lowest priority that is not above its own (priorities SKILL < ALERT <
     HAZARD; a hit is HAZARD, the readiness chimes ALERT), else it is dropped. A hit is therefore never dropped in
     favour of a skill cue, and a skill cue never takes the voice of a hit. **Nothing is ducked**: no cue changes the
     volume of another, so no hazard sound is suppressed; ducking comes with the buses of Phase 09.
  4. *Bus.* Every player plays on `Master`, the default bus of the engine (`AudioCueSet.bus`); no bus is created at
     run time and `project.godot` is unchanged. The buses of MASTER section 14 and music are Phase 09 and 10 work.
  5. *Layers.* `scripts/audio` is presentation (layer P, docs/ARCHITECTURE.md section 1.2); it reads confirmed events
     and state copies and writes no simulation state (R6, scanned by `tests/architecture`). A cue begins after the
     tick that confirmed its fact, so no cue can set the timing of an input (MASTER section 13).
  6. *Plan values of `AudioCueSet`* (the pack names the effects, not numbers; `tests/data/test_audio_cue_defaults.gd`
     compares the data file with this table):

     | Value | Plan value | Why |
     |---|---|---|
     | `sample_rate` | 44100 | The common rate of the mixer; every harmonic of the cues stays below its Nyquist frequency |
     | `voice_cap` | 8 | More than the cues of one tick of a skilled race (a perfect action, its combo tier, a readiness chime, a cashout and a hit at once) and few players |
     | `bus` | `Master` | The default bus of the engine until the buses of MASTER section 14 (Phases 09 and 10) |
     | `combo_tier_ratios` | 1, 2^(2/12), 2^(4/12), 2^(5/12), 2^(7/12) | Tier 1 and a major second, a major third, a perfect fourth and a perfect fifth above it: strictly rising |

     The priorities: `hit` is HAZARD, `ready` and `overdrive_ready` ALERT, every other cue SKILL.
- **Status.** Decided and tested: `tests/audio/test_audio_cues.gd` (data, synthesis, binding of every event, refused
  and repeated grants, combo pitch, Powerstep tiers, the pool under 100 events in one tick with a hit, and a skilled
  race with audio that gives the pinned hashes of the same race without it); evidence
  `development/autonomy/evidence/02-flow-audio-cues/` (`COMMANDS.md`, `CUES.md`, `rendered_finish_runs.jsonl`). What a
  person hears, the balance of the levels and whether the cues are pleasant are unverified (KI-007).
- **Links.** MASTER sections 10, 13 and 14; 01 "HUD and audiovisual feedback"; docs/ARCHITECTURE.md sections 2.2 and
  5 (row "Audio"); docs/ASSET_LICENSES.md; TD-053; TD-054; KI-007.

### TD-057 The route graph: routes and connectors in the step, gates on every route, mapped progress across routes, recovery on branches, snapshot version 6

_Appended by task `03-route-graph` on 2026-12-30 (docs/plans/PHASE_03.md sections 3, 4.2 and 4.5). It builds the
branches that TD-005 decided and extends the layout of TD-050 (snapshot version 6). Changes no other entry and no
setting of the project file._

- **Context.** 03 "Progress and finish": "Map branch progress to shared start/end stage anchors using monotonic
  local distance along actual route. [...] Validate checkpoint crossing in order and finish gate; no arbitrary
  teleport, grind, portal or recovery bypass. Save last valid recovery anchor; respawn at or behind last valid
  progress, not beyond next checkpoint. Stage boundaries are placed across all legitimate branches. Avoid rank
  jumps on merge by testing branch length mappings." 01 "Baseline movement": "Track local coordinates along
  centreline; support segment curves, lane count changes and route transitions." The plan fixes the route model
  (section 4.5) and the rows C1, C2, C4, C5 and C7 of its section 4.2 for this task, and the greybox course and the
  stress corridor stay bit-identical (plan section 3 item 4). Neither the pack nor the plan says which lane of a
  racer in a lane change chooses the route at a fork, where in a tick a route change happens, how far other course
  data must keep from a connector, or on which scale the progress of a branch is mapped.
- **Decision.**
  1. **Data.** Route 0, the main route, is the course itself (the fields of `RaceCourse`). `RaceCourse.routes`
     holds the branches (`CourseRoute`: route i + 1 is entry i; its length, 2 to 5 lanes of the lane width of the
     course, the stages and positions of its gates, an elevation profile of knots, hazard rows with the shape keys
     of the course), `RaceCourse.connectors` the connectors (`RouteConnector`: `FORK`, `MERGE` or `DROP`, the route
     and position it leaves, the route and position it joins, the lane map) and `RaceCourse.elevation_s` /
     `elevation_m` the elevation profile of route 0. Every branch has exactly one fork into it, on to its start
     (0 m), and exactly one merge or drop out of it, at its end (`length_m`); a fork leaves, and a merge or drop
     joins, a route that is listed before the branch, so a branch may fork from a branch and the graph has no
     cycle. A lane map takes consecutive lanes to consecutive lanes (one lateral shift for all of them: a racer
     keeps its place in the world); a merge and a drop map every lane of their branch. A route has one lane
     count over its whole length: the lanes of a fork stay lanes of the route that the fork leaves, and a racer
     that moves into them beyond the fork point stays on that route. A course without branches
     builds no graph and no network and is the course of Phase 01 and 02 in every function.
  2. **Two readers.** `RouteNetwork` (`scripts/movement`) is what the movement needs, converted once at set-up:
     the lanes of every route, the connectors that leave each route with their lane range, lane offset, lateral
     shift and drop height, and the end of every branch. `RouteGraph` (`scripts/race`) is what the race needs: the
     checks, the gates of every route, the stage of a position, the mapped progress and the anchors that a stage
     may use; it builds the network (`build_network`). The movement reads no class of the race layer.
  3. **The route change inside the tick.** In `MovementIntegrator`, after the move of (D) and its sweep and before
     (E): a racer that is not waiting in a recovery, whose height at the start of the tick was not below the
     surface, and whose movement crosses the point of a connector of its route (`s0 < from_s <= s1`) in the lane
     that it is moving to (`lane_to`) takes that connector in the same tick. `s` becomes `to_s + (s - from_s)`,
     the lateral position moves by the shift of the lane map and both lanes by its offset, queued lane shifts are
     dropped from the first one that would leave the new route, and the step returns `ROUTE_CHANGED` with
     `StepReport.connector_index` and `mapped_start_s` (the start of the tick on the scale of the new route).
     - *The route is chosen by `lane_to`.* A racer that started a lane change into the lane range of a fork before
       the fork point goes on to the branch, and one that started to leave the range stays on its route, wherever
       its lateral position is at the point; the lane change goes on across the fork at the same place in the
       world. From the fork on the racer meets only the proxies of the route it is on, also while its volume still
       crosses lanes of the other one.
     - *A drop* re-bases the height by the drop height (the elevation of the end of the branch less the elevation
       of the joining point, both read from the profiles); a racer on the ground leaves it (`LEFT_GROUND`, with
       coyote time as at any edge), a racer in the air keeps its flight from the re-based height.
     - *The route change comes before the landing.* The height test is the one of a landing in (E)
       (`start_height >= 0`), so a racer whose jump comes down in the tick of a connector takes it and lands on
       the new route, or flies on below a drop. A racer that started the tick below the surface is falling where
       it lost the ground and takes no connector; beyond the end of a branch there is no ground, so it falls on
       its branch.
  4. **Lanes.** With a network every lane rule of the integrator uses the lane count of the route of the racer,
     with the arithmetic of `MovementParams`: a lane press at the edge of the route is dropped, a shift beyond it
     is not queued, the safe placement after a crash and the lane of a fall anchor are lanes of the route, and a
     stumble that a fork took on to a route without the lane it came from does not turn back. Without a network
     these are the lanes of the tunables, to the bit.
  5. **A clearance of 1 m, and the tick rule.** `RouteGraph.CONNECTOR_CLEARANCE_M` is 1.0 m, a plan value (the
     pack gives none). Connector ends on one route keep it from each other (nearer ones are "overlapping
     connectors"), and gates, proxies with the reach of their schedules, recovery anchors, skill opportunities and
     launches keep it from every connector end on their route. `RaceSetup.problems` refuses, for a course with
     branches, tick settings under which the movement of one tick at the speed cap plus half the racer length
     exceeds the clearance: with the data files that reach is 18 / 60 + 0.3 = 0.6 m, and the least rate is 26
     ticks per second. So in the tick of a route change the volume of the racer meets no proxy on either route
     and no gate before the connector: the sweep of that tick on the route it started on is exact, and the
     tracker measures the whole tick on the new route from `mapped_start_s`.
  6. **Gates, stages and mapped progress.** The gates of route 0 are the checkpoints and the finish gate; a
     branch names the stages of its gates and their positions on it. **Mapped progress is metres of route 0**: on
     route 0 the position itself, on a branch piecewise linear through its progress anchors, the knots (0 m, the
     progress of its fork point), (the position of each of its gates, the position of that gate on route 0) and
     (its length, the progress of the joining point), exact at every knot. A branch is *active* at a gate whose
     position on route 0 lies strictly between the progress of its two ends; it must have a position for exactly
     those gates, and its knots must rise in both coordinates. The stage of a position is the stage in which a
     racer enters its route (the stage of the fork point) plus the gates of the route at or before the position;
     a merge or a drop must join two positions of the same stage, and a fork does so by construction. So the
     progress rises along every route, has one value on both sides of every connector, and no connector changes
     a stage (C2, C7).
  7. **The tracker.** `RaceProgressTracker.advance` crosses the gates of the route that the racer is on, at their
     positions on that route, and only the gate that ends the stage of the racer, in order (C1, C5).
     `RacerState.mapped_progress` is the progress of item 6 and `stage_progress` its share between the two gates
     on route 0, so the ranking of TD-005 is unchanged and compares racers of different routes on one scale. On
     route 0 the arithmetic is that of Phase 01, to the bit.
  8. **Recovery.** Anchors belong to routes (`RecoveryAnchor.route_id`). A fall places the racer at the anchor of
     its own route with the greatest position at or behind the place where it lost the ground, among the anchors
     that its stage may use (`RouteGraph.anchor_usable`: at or behind the gate of the stage on the route of the
     anchor; on a branch without that gate, by its mapped progress against the gate on route 0). A minor hit and a
     crash leave the racer on its route. A respawn therefore never changes the route or the stage, never puts a
     racer beyond its next gate and never ahead of its progress (C4). The course checks ask every branch for an
     anchor and refuse **an anchor beyond a gate**: an anchor of a branch whose mapped progress lies at or beyond
     the finish gate, which no stage could use. That is the rule of route 0 ("between the start and the finish
     gate") for every route; for every other gate the filter by stage at run time is the rule.
  9. **Named reasons of the course checks** (`RaceCourse.problems` with `RouteGraph.problems`), one negative
     fixture each in `tests/race/test_route_validation.gd`: "connector N leads into another stage", "a gate
     missing on an active route", "overlapping connectors", "the lane map is out of range", "an anchor beyond a
     gate" and "an elevation step without a connector" (two knots of a profile at one position with different
     heights, or a fork or merge between surfaces of different height). Also refused: a missing route or
     connector (an empty entry of the lists; the checks of the graph end at the first group that finds a
     problem, and `RaceCourse.problems` reads nothing more of a graph with a problem), a broken topology, a drop
     that does not go down, a branch outside 2 to 5 lanes, progress anchors out of order, a branch without an
     anchor, and everything inside the clearance of item 5.
  10. **Skill sources stay on route 0 in this task.** On a course with branches `RaceCourse.problems` refuses a
      skill opportunity or a launch off route 0 (rails, transfers and technical connectors are task
      `03-rail-grinding`; KI-073). Two rules keep the validator right across a route change. In a tick with
      `ROUTE_CHANGED`, `RaceSimulation.step` re-bases the start of the tick on to the route that the racer is on
      (`s0 = mapped_start_s`, `lateral0` moved by the lateral shift of the connector) before the validator, the
      launch judge and the tracker measure the movement of the tick; without it a slide pressed in the tick of a
      merge was matched to an opportunity of route 0 by a position of the branch. And an open attempt of a racer
      that is on another route than its opportunity counts as cleared: it left that route through a connector,
      and every connector end lies beyond the clearance boundary of the opportunity or before its approach.
  11. **State, layout and the re-pin.** `MotionState` is unchanged (its `route_id` exists since Phase 01), so the
      free-run and hazard-run pins are unchanged. New is `RacerState.mapped_progress` (f64, written after
      `stage_progress`): a racer without attempts is 395 bytes, a snapshot 456 for one racer and 1,665 for four;
      `SNAPSHOT_VERSION` is 6, the layouts of versions 1 to 5 are refused, and `restore` also refuses a route
      that the course does not have. Because every state now holds the field, the race pins changed and were
      re-pinned by `docs/TESTING_GUIDE.md` section 9.3: 44 hash values in five suites and the documented sizes of
      `tests/flow/test_flow_state.gd`, old and new values in `repin_first_run.txt` of the evidence. The finish
      ticks and fractions of the 14 Phase 01 scripts and of the safe and skilled scripts (3794 and 3442 at 60,
      7589 and 6885 at 120 ticks per second) are unchanged.
  12. **Presentation.** `RaceCourse.centerline_transform(route_id, s)` stays the one world mapping, and the step
      never calls it. Route 0 is the straight line of Phase 01 at the height of its elevation profile. A branch
      is, until task `03-route-visuals-camera` gives routes their shapes, a straight line beside its parent from
      its fork point, placed so that every lane of the fork goes on where it was, at the height of its profile
      (KI-074). The proxies of a branch have the ids `route * 100000 + (row + 1) * 10 + lane`. Every caller of
      `RaceCourse` of Phase 01 and 02 compiles and behaves unchanged. **Amended by repair task
      `03-segment-templates-fix1-1` (2026-12-31; review finding REV-03-segment-templates-1):** routes have
      shapes since TD-060 item 13. A course may hold heading knots for route 0 and for every branch
      (`centerline_s`, `centerline_heading_deg`), `centerline_transform` follows them (`plan_at`), and a
      course without knots, like every course of this entry, is mapped exactly as described here: a branch of
      it still lies over the lanes that it left. What stays open is the drawing (KI-074).
- **Alternatives.** Choosing the route by the lateral position at the fork point: rejected, the choice would
  depend on the tick in which a lane change crosses the lane border, so on the tick rate. Choosing it by
  `lane_from`: rejected, a racer that has almost left the lane range would be sent on to the branch it is leaving.
  The connector before the sweep: rejected, the first part of the tick would be swept on a route that the racer was
  not on; with the clearance of item 5 the order changes no hit, and the sweep stays one call. The height test after
  the move, as first built: rejected, the last tick of a jump ends below the surface before its landing, and such a
  racer was refused the connector and fell at the end of its branch (found by reading in session 5 of the task and
  fixed; `test_a_racer_that_comes_down_in_the_tick_of_a_connector_takes_it_and_lands_beyond`). Mapped progress as a
  share of the stage per route: rejected, a branch that spans a gate needs the gate as an anchor anyway, and metres
  of the main route keep route 0 bit-identical. The lanes of the route as a field of `MotionState`: rejected, the
  lane count is course data, and the pins of `MotionState` stay.
- **Consequences.** A step on a course with branches asks the network once per racer for a crossed connector; a
  course of one route pays one null check, and the greybox pins and finishes are unchanged. Task
  `03-rail-grinding` adds rails, transfers and technical connectors on this graph and lifts the limit of item 10;
  task `03-slipstream` reads the route of a racer; task `03-segment-templates` writes routes and connectors as
  segment data; task `03-traversal-validation` owns C3 and C6 and repeats C1 to C7 on the templates; task
  `03-route-visuals-camera` draws the routes and replaces the placeholder of item 12.
- **Status.** Decided; implemented by task `03-route-graph` and tested on the fixture course of
  `tests/race/route_kit.gd` (a main route of 190 m with three branches: a fork and a merge, a fork and a drop of
  2.5 m, a fork and a merge beyond the finish gate) at 60 and 120 ticks per second and at 12 and 18 m/s. Measured
  there by `tests/race/route_progress_report.gd` (evidence `progress_continuity.txt`): a race of four racers over
  every route has 11 route changes, 2 falls and 1 hit at each rate and speed, the progress of a racer never falls
  except by a fall, the gain of a tick with a route change is at most the movement of that tick (at most 0.3231 m
  against a step of 0.3333 m at 60 ticks per second and 18 m/s), and two racers that reach the merge in one tick
  rank by the rules of TD-005 before and after it. Evidence: `development/autonomy/evidence/03-route-graph/`
  (`COMMANDS.md`, `progress_continuity.txt`, `repin_first_run.txt`, `skill_comparison.jsonl`).
- **Links.** TD-004, TD-005, TD-028, TD-031, TD-033, TD-047 to TD-050; `docs/plans/PHASE_03.md` sections 3, 4.2 and
  4.5; `docs/ARCHITECTURE.md` section 4.26; KI-073, KI-074; `tests/movement/test_route_network.gd`,
  `tests/race/test_route_connectors.gd`, `tests/race/test_route_progress.gd`, `tests/race/test_route_validation.gd`,
  `tests/race/test_route_snapshots.gd`, `tests/race/test_route_skills.gd`.

### TD-058 Rails: entry volumes, the grind hop, rail transfers, technical connectors, the rail grind and the perfect route transition, snapshot version 7

_Appended by task `03-rail-grinding` on 2026-12-30 (docs/plans/PHASE_03.md sections 3, 4.2 row C3, 4.3 and 4.4). It
builds rails and technical connectors on the route graph of TD-057, extends the layout of TD-057 (snapshot version
7) and the reward rules of TD-047 to TD-050, and lifts the limit of TD-057 item 10 for rails, transfers and
technical connectors. Changes no other entry and no setting of the project file._

- **Context.** 01 "Rail grinding and parkour": "Authored rail splines with entry volumes, target exit, speed cap and
  required clearance. Snap only inside valid entry tolerance and with suitable velocity [...]. Maintain forward
  travel, jump to next rail or exit via contextual input; lane change only at marked transfer connectors. [...] Use
  normal movement, safe recovery and checkpoint progression when exiting. No rail hopping to skip checkpoints or
  reset opportunity IDs. Begin with two rails and one transition in greybox before final art." 01 "Perfect actions"
  gives the rows "Rail grind [...] 10" and "Perfect route transition [...] 20", 01 "Inputs" the airborne priority
  of Space, and 01 "Implementation contracts" names `GrindState`. The plan fixes the rules (section 4.4), row C3 of
  its section 4.2 and the rows I3, I5 and I7 of its section 4.3. Neither the pack nor the plan gives a number for
  the entry tolerances, the entry speed, the rail cap, the required clearance or the two windows, says what "a
  clean exit" is in ticks, when a transfer or a technical connector "meets its timing and clearance condition", or
  where in a tick a racer snaps.
- **Decision.**
  1. **Data.** `GrindRail` (`scripts/movement`, a Resource in `RaceCourse.rails`): the opportunity id of its rail
     grind and its reward group, its route, its stretch `start_s` to `end_s` (the designated end is the target
     exit), its lane (the lateral line of a rail is the centre of a lane of its route, so a racer that leaves a
     rail is in a lane), a height profile of knots above the route surface (linear between, level beyond), the
     centre of its entry volume, and the plan values of item 12. `RailTransfer` (`RaceCourse.rail_transfers`): the
     opportunity id of its perfect route transition and its group, the rail it leaves, the rail it leads to, the
     position `at_s` where its window opens, and `window_seconds`. `RouteConnector` gains `technical`,
     `transition_id`, `transition_group_id` and `transition_window_seconds`. `RailField` is what the movement
     reads, converted once at set-up (`RaceCourse.build_rail_field`), like `HazardField`. A course without rails
     builds no field, and its movement and its judge are those of TD-057, to the bit.
  2. **`GrindState`** (01 "Implementation contracts"; `scripts/movement`, part of `RacerState` after `launch`): 7
     fields of 8 bytes. The movement writes `rail_id` (set exactly while the mode is `GRINDING`) and `transfer_id`
     (the transfer in progress). The judge writes `entry_tick`, `exit_rail_id` and `exit_kind` (a rail that the
     racer left in the air, at its end or by a hop, until the exit is decided), `jump_tick` (the race tick of the
     last jump or hop) and `transition_id` (a technical connector crossed in the air inside its window, until the
     landing). So an undecided exit and an open transition survive a snapshot, and a restore or a replay decides
     each exactly once. `MotionState` gains the mode `GRINDING` (the mode is one byte: its layout and the free-run
     and hazard-run pins are unchanged).
  3. **The snap.** After the move of (D), the sweep and a route change, and before (E): a racer on the ground or in
     the air that did not ride a rail in this tick, was not hit in it, is not in a recovery and crossed no
     connector snaps on to the first rail of its route, in the order of the course, for which all of these hold,
     each boundary value included: its position is at most `entry_s_tolerance_m` from `entry_s`; it is at most
     `entry_lateral_tolerance_m` beside the line of the rail and moving to the lane of the rail (`lane_to`); it is
     not rising (`vertical_speed <= 0`) and started the tick on or above the route surface; the height of the rail
     lies between the height at which it ended the tick less `entry_height_tolerance_m` and the height at which
     it started the tick plus that tolerance (a sweep in height: a fast fall cannot pass through the volume
     between two ticks at any rate); and its forward speed is at least `min_entry_speed_mps`. "A valid jump" is a
     racer in the air that comes down on the rail (tag `jump`); "a route entry" is a racer on the ground at a rail
     whose height is within the tolerance of the surface (tag `route`). No snap from a slide or a recovery. The
     snap puts the racer on the line and at the height of the rail, in its lane, without a lane change, a queued
     shift or a kept press, at most at the cap of the rail.
  4. **On a rail.** The racer moves forward with the acceleration of the ground, at most at the lesser of the speed
     cap and `speed_cap_mps` of the rail, on the line and at the height of the rail; (E) is not asked, so the rail
     carries it over a gap. No jump and no slide starts: W and S only fill their buffers, which run down as on
     the ground (the snap clears both). `StepReport.airborne` says whether the racer was in the air during the
     move of the tick (one field for "snapped from a jump" and "crossed a connector in the air"); `rail_id` and
     `transfer_id` name the rail entered or left and the transfer started, completed or cut short by a hop or a
     hit; `missed_transfer_id` names the transfer whose window a lane press missed. **Amended by repair task
     `03-rail-grinding-fix1-1` (2026-12-31; review finding REV-03-rail-grinding-1):** the missed transfer first
     shared `transfer_id`, which the racer overwrites when it leaves its rail later in the same tick (at the
     designated end, or by a hit), so the record of item 6 named no transfer in such a tick (id, key and group
     -1); it has a field of its own, which only the lane press writes and only that record reads. Rejected:
     leaving `transfer_id` as the press wrote it when the racer leaves the rail, because the judge would then
     take a missed transfer for one that a hit cut short and write it a record `hit`.
  5. **The grind hop and the priority of Space.** A `JUMP_CONTEXT` press of a racer that is on a rail at the start
     of the tick is the grind hop: the racer leaves the rail upwards with the speed of a jump, the press buffers
     no jump, and a running transfer goes on as a lane change in the air. `RaceSimulation.step` does not offer the
     press of a racer on a rail to the windows of a launch, so the order is grind hop, then the landing window,
     then the trick window (TD-050), then the jump of the movement: one action per press. A hop and a lane press
     in one tick: the hop first, then the lane press is the ordinary lane change in the air. A snap while a
     launch is open closes the launch as a controlled landing that is not on its eligible surface (the trick is
     paid if it was pressed; `perfect_landing` gets `not_eligible`; no landing penalty).
  6. **A lane input on a rail** acts only at a marked transfer and inside its window. The window is the stretch
     `at_s <= s < at_s + speed_cap_mps x window_seconds` of the rail that the racer leaves, tested on the position
     at the start of the tick of the press: stateless, equal at every tick rate, `window_seconds` long at the cap
     and longer for a slower racer. A press inside it starts the lane change of the movement to the lane of the
     other rail (`TRANSFER_STARTED`, never `LANE_CHANGE_STARTED`: a transfer is no lane change of the ground, so
     it makes no skid and no Powerstep record); the height runs linearly between the two rails; when the lane
     change completes the racer is on the other rail (`GRIND_TRANSFERRED`, with `LANE_CHANGE_COMPLETED` removed).
     Every other lane press on a rail is dropped and none is queued; one towards a transfer of the rail outside
     its window is `TRANSFER_MISSED` (a record `outside_window` of that transfer in every tick, also in the tick
     in which the racer leaves the rail: item 4; no event). A second press during a transfer is dropped. In one
     tick a racer either completes a transfer or reaches the end of its rail, never both.
  7. **Exits.** At the designated end (`s >= end_s` after the move, not in a transfer) the racer leaves the rail in
     its lane (`GRIND_ENDED`): on to the ground where the rail ends on the surface, else into the air with no
     vertical speed and the coyote time of an edge. A hop is item 5. A hit on a rail knocks the racer off before
     the stumble or the crash (`GRIND_LOST`); the course checks of item 11 make that impossible on a valid
     course. A fall is the fall of Phase 01: a racer that left a rail and comes down where the course has no
     ground is placed at the anchor of its route at or behind the place where it lost the ground, among the
     anchors of its stage (TD-057 item 8), so never beyond its next gate (C3, C4). Gates are crossed by the
     tracker from the movement of the tick, whatever the mode: a gate crossed on a rail or in a hop counts.
  8. **The rail grind** (`GrindJudge` in `scripts/flow`, owned by `SkillActionValidator`; key (race, slot, rail
     id, action 7), the group of the rail as a hazard group, base `FlowConfig.rail_grind_flow` 10): decided when
     the racer is safe after leaving the rail. The designated end on to the ground and a completed transfer pay
     in their tick. An end above the surface and a hop leave the exit undecided until the racer lands without a
     hit or snaps on to a rail (a clean exit: paid) or is hit or falls first (`hit` or `fell`: nothing). A rail
     that a hit knocked the racer off records `hit`; a racer that finishes with an undecided exit, or on a rail,
     records `finished`. A paid id is `duplicate` for ever (the ledger of TD-047). A grind that ended in a fall
     or a hit leaves the id unpaid, and a later clean grind of that rail is its first payment: the pack pays
     "once per rail id", not once per attempt, and no attempt list is kept.
  9. **The perfect route transition** (key (race, slot, id, action 8), base `route_transition_flow` 20). *A rail
     transfer* pays when it completes: its timing condition is the window of item 6, its clearance condition the
     arrival on the other rail unharmed. A hop during it records `not_cleared`, a hit `hit`. *A technical
     connector* pays when the racer crossed its point in the air (`StepReport.airborne`) from a jump or a hop
     whose take-off tick lies in the last `seconds_to_ticks(transition_window_seconds)` ticks up to and
     including the tick of the crossing (`tick - jump_tick < window`), and then lands, or snaps on to a rail,
     without a hit or a fall: the timing condition is the take-off inside the window, the clearance condition
     the unharmed landing beyond the connector. Crossed on the ground it records `not_airborne`, from an earlier
     take-off `outside_window`, with a hit or a fall before the landing `hit` or `fell`, with a second technical
     connector crossed before the landing `not_cleared`, at the finish `finished`. The connector moves the racer
     in every case (plan 4.4: "a traversal outside the condition still moves the racer"). Both rewards go
     through `FlowEconomy.grant`, so the group cap of 40, the tier of the combo before the grant, the highest
     base of a shared group and the full-meter rule (`meter_full_combo_only`) are those of TD-047.
  10. **Events and the log.** Three types are appended to `RaceEvents.ORDER` and `FLOW_TYPES` (and
      `FlowChange.Kind`), in this order: `transfer_started` (magnitude the transfer id; tag `left` or `right`),
      `grind_ended` (the rail id; tag `completed`, `hop`, `transfer`, `minor` or `major`) and `grind_started` (the
      rail id; tag `jump`, `route` or `transfer`), so the tick of a completed transfer reads "left A, came on to
      B". The catalogue has 26 types. An accepted grant publishes `perfect_action` with the tag `rail_grind` or
      `route_transition` and the id as its magnitude. Every outcome is a record of the skill log with the outcome
      `rail_grind` or `route_transition`, the id, the tick in which the grind, the transfer or the take-off
      began, and one of the reasons `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full`, `invalid`,
      `hit`, `fell` (new), `finished`, `outside_window`, `not_airborne` (new) and `not_cleared`. A racer that has
      finished keeps the entry tick of its grind in step and gets no record, no event and no grant.
  11. **Checks with named reasons.** `GrindRail.problems`, `RailTransfer.problems` and
      `RouteConnector.transition_problems` check the data alone. `RaceCourse.problems` refuses a rail on a route
      or in a lane that the course does not have, one that does not end before the finish gate, one nearer than
      the clearance of TD-057 item 5 to a connector end, two rails of one lane that overlap, a rail that crosses
      the ramp of a launch, a transfer that does not join two rails in adjacent lanes of one route or whose
      window does not lie on both, an opportunity id that stands twice in the one name space of the course
      (skill opportunities, tricks, landings, rails, transfers, transitions), a reward group that is the group
      of a launch, and **a solid proxy in the required clearance of a rail** (I5, "a rail never forces a hit"):
      one in the lane of the rail whose reach along the route comes nearer than `RaceCourse.RAIL_CLEARANCE_M` to
      the rail and whose height range, with the rise of its schedule, meets the space from the rail up to
      `required_clearance_m` above it. A gap is no solid proxy: a rail may cross one. `RaceSetup.problems`, which
      knows the tick and the lane change, refuses **a window of zero ticks** (an entry volume, or a transfer
      window, shorter than the movement of one tick at the cap; I3) and **a transfer that needs a faster lane
      change** (a lane change that starts at the end of the window ends beyond one of its rails; I7).
  12. **Plan values** (the pack gives none; data of `GrindRail`, `RailTransfer` and `RouteConnector` in the export
      group "Plan values (TD-058), not pack values", and one constant; `tests/data/test_rail_defaults.gd` holds
      this table and the relations of the reasons against the movement data and `FlowConfig`):

      | Value | Plan value | Reason |
      |---|---:|---|
      | `entry_s_tolerance_m` | 2.0 | A baseline jump (apex 1.5 m, 0.6 s in the air) comes down through the height band of a rail 0.8 m high from 0.455 s to 0.545 s after its take-off. With a volume of 4 m the take-offs that snap fill a stretch of 4 m + 0.09 s x speed: 5.62 m at 18 m/s, 0.31 s of presses, and 5.08 m at 12 m/s, 0.42 s. So the press window of a rail entry is at least the 0.30 s of the trick window of 01, the widest timed press of the pack. Measured in ticks, where the band is sampled (`RAIL_WINDOWS.md`): at 18 m/s at least 18 take-off ticks at 60 and 37 at 120 ticks per second (the trick window is 18 and 36), at 12 m/s 25 and 51. |
      | `entry_lateral_tolerance_m` | 0.55 | A quarter of the lane width of 2.2 m: with the rule that the racer moves to the lane of the rail, it is in that lane or in the last quarter of a lane change into it. |
      | `entry_height_tolerance_m` | 0.3 | More than the 0.167 m that the fastest fall of a baseline jump (10 m/s at the landing) covers in a tick at 60 ticks per second; the test is swept as well, so no rate lets a fall pass through. |
      | `min_entry_speed_mps` | 9.0 | Three quarters of the base speed of 12 m/s ("suitable velocity", 01): a racer in normal travel has it; one that starts again after a crash or a fall has not yet. |
      | `speed_cap_mps` | 18.0 | The speed cap of 01 "Baseline movement": a rail is never faster than the fastest travel on the ground, and not slower, so the technical line is no detour by speed. |
      | `required_clearance_m` | 1.8 | The standing height of the racer volume (`MovementConfig.standing_height_m`). |
      | `window_seconds` | 0.3 | `RailTransfer`: the trick window of 01 (0.30 s), the widest timed press of the pack; at the cap it is 5.4 m of rail, 18 ticks at 60 and 36 at 120 ticks per second. |
      | `transition_window_seconds` | 0.3 | `RouteConnector`: the same 0.30 s, counted in ticks back from the crossing. |
      | `RAIL_CLEARANCE_M` | 1.0 | `RaceCourse`: the distance along the route that a solid proxy at the height of a racer keeps from a rail; the clearance that anchors (`ANCHOR_CLEARANCE_M`) and connector ends (TD-057 item 5) keep, more than the 0.6 m of one tick at the cap plus half a racer. |

  13. **State, layout and the re-pin.** `RacerState.grind` is written after `launch`: a racer without attempts is
      451 bytes, a snapshot 512 for one racer and 1,889 for four. `SNAPSHOT_VERSION` is 7 and the layouts of
      versions 1 to 6 are refused. `GrindState.read_from` refuses a state that no step makes (a field below -1, a
      transfer without a rail, an exit kind that does not exist or without its rail or the reverse, a rail while
      the exit from another is undecided, an entry tick without a rail or the reverse), and `restore` a grind
      that does not fit the race: a racer that grinds on no rail or is on a rail without the mode, a rail of
      another route or that the course does not have, a transfer that does not leave the rail, an exit rail or a
      transition that the course does not have, an entry tick or a take-off at or after the restored tick, and
      any grind at all on a course without rails and technical connectors. Because every state now holds the
      field, the race pins changed and were re-pinned by `docs/TESTING_GUIDE.md` section 9.3: 44 hash values in
      five suites, the sizes and versions of `tests/flow/test_flow_state.gd` and
      `tests/race/test_route_snapshots.gd` and the catalogue of `tests/race/test_race_events.gd`, old and new
      values in `repin_first_run.txt` of the evidence. No finish tick, no finish fraction and no `MotionState`
      pin changed.
- **Alternatives.** A rail as a spline of its own in the world: rejected, the simulation is track-local (TD-005)
  and a line above a lane with a height profile is everything the step needs; the presentation may draw any shape
  over it. The transfer window in ticks since the racer passed `at_s`: rejected, it needs a field of state and
  differs between rates; a stretch of the rail is stateless and exact. A snap by the position alone, without the
  sweep in height: rejected, at 60 ticks per second a fall of 10 m/s moves 0.167 m per tick and a thinner band
  could be skipped. Paying the rail grind at the snap, or at the hop: rejected, 01 pays "only after successful
  clearance/landing, not at button press", and a hop into a gap would be paid. An attempt list per rail (one
  record, then nothing for ever): rejected, see item 8. The hop as a buffered jump: rejected, one press would be
  two actions (a hop now and a jump at the landing). A lane change of the ground for the transfer
  (`LANE_CHANGE_STARTED`): rejected, the Powerstep rules of TD-049 would read a transfer as a lane change near a
  hazard. Rails on `MotionState`: rejected, its bytes and the pins of Phase 01 stay; the mode alone is appended.
- **Consequences.** A step on a course with rails asks the field once per racer that is on the ground or in the air
  for an entry, and the judge runs for every racer of such a course; a course without rails and technical
  connectors pays one null check and one flag, and its bytes grow by the 56 bytes of an idle grind per racer. Task
  `03-segment-templates` writes rails, transfers and technical connectors as segment data (R02, R03, U06); task
  `03-traversal-validation` repeats C3 on the templates and proves I5 by reachability; task
  `03-route-visuals-camera` draws rails, the lean and the sparks; the audio cues of a grind are a later
  presentation task. Open: KI-075.
- **Status.** Decided; implemented by task `03-rail-grinding` and tested on the fixture course of
  `tests/race/rail_kit.gd` (01: "two rails and one transition in greybox": rails 701 and 702 with the transfer
  711, a surface rail 703, a technical fork 721, a gap under a rail with its anchor, a marked launch) at 60 and
  120 ticks per second and at 12 and 18 m/s. Measured there by `tests/race/rail_windows_tool.gd` (evidence
  `RAIL_WINDOWS.md`): the entry, transfer and transition windows in ticks, each boundary confirmed by the race.
  Evidence: `development/autonomy/evidence/03-rail-grinding/` (`COMMANDS.md`, `RAIL_WINDOWS.md`,
  `repin_first_run.txt`). Item 4 was amended by repair task `03-rail-grinding-fix1-1` (the missed transfer of a
  lane press has its own field of `StepReport`; two tests, one through the race at the rail end and one of the
  movement and the judge for a hit on a rail); evidence `development/autonomy/evidence/03-rail-grinding-fix1-1/`
  (`COMMANDS.md`, `repro_before.md`, `repro_after.md`).
- **Links.** TD-004, TD-005, TD-007, TD-047 to TD-050, TD-057; `docs/plans/PHASE_03.md` sections 3, 4.2 (C3), 4.3
  (I3, I5, I7) and 4.4; `docs/FLOW_SYSTEM.md` section 20; `docs/ARCHITECTURE.md` section 4.27; KI-072, KI-073,
  KI-075; `tests/movement/test_rail_field.gd`, `tests/race/test_rail_entry.gd`, `tests/race/test_rail_grinding.gd`,
  `tests/race/test_rail_rewards.gd`, `tests/race/test_rail_snapshots.gd`, `tests/race/test_rail_validation.gd`,
  `tests/data/test_rail_defaults.gd`.

### TD-059 Slipstream: the draft as passive FLOW, the encounter in the bytes of a race with rivals, snapshot version 8

_Appended by task `03-slipstream` on 2026-12-31 (docs/plans/PHASE_03.md sections 3 and 4.4, guards D1 to D6). It
adds the first passive source to the FLOW economy of TD-044, two event types to the catalogue of TD-033 and a
section to the layout of TD-058 for races with more than one racer (snapshot version 8). A race of one racer
keeps its bytes and its version 7. Changes no other entry and no setting of the project file._

- **Context.** 01 "Slipstream / overtaking": "Following a rival on the same compatible route within an initial
  2–8 m forward gap and lateral tolerance of roughly 0.8 m earns 3 FLOW/s after 0.5 s continuous draft. No reward
  through walls, around incompatible branch levels or behind non-racers. Cap draft accrual to 12 FLOW per continuous
  encounter, require meaningful separation before renewal (e.g. 2 s outside eligible range); no stationary looping.
  [...] Draft is a baseline mechanic; cards may enhance it within caps." 01 "FLOW economy" pays the draft through
  the passive gain ("passive gains do not increment or refresh combo"). The plan (section 4.4) fixes the numbers as
  starting data and asks for the decision "from the states of all racers after the movement of the tick,
  independent of slot order", with no speed change, and for the guards D1 to D6. The task asks at once for "the
  encounter state in the canonical bytes, with the snapshot version raised" and for "solo races keep their hashes",
  and `RaceSimulation.state_hash()` covers the version.
- **Decision.**
  1. **Who drafts.** In a racing tick, after every racer has moved, a racer A that still races drafts if one
     rival B that still races passes four tests in this order: (a) **the range**: `B.s - A.s` is from
     `draft_min_gap_m` to `draft_max_gap_m` and `abs(B.lateral - A.lateral)` is at most
     `draft_lateral_tolerance_m`, differences of the track-local coordinates of `MotionState`, every bound
     included; (b) **the route**: both have one `route_id`; (c) **the level**: `abs(B.height - A.height)` is at
     most `draft_level_tolerance_m`; (d) **no wall**: no solid proxy of that route (blocks, low or overhead; a gap
     is none) has a box, where it stands at the end of the tick, whose open interior meets the straight line from
     A to B in plan view (along and across the route). The height of the box is not looked at: a low barricade
     and an overhead sign between the two end the draft as a blocker does. Only a racer is a source: a hazard
     ahead is asked nothing. A racer that finished, in this tick or earlier, is neither a source nor a drafter.
     The verdict of a tick is `IN_RANGE`, or the test that the rival which came furthest failed (`OTHER_ROUTE`,
     `OTHER_LEVEL`, `WALL`), or `NONE` (`DraftState.Verdict`; `SlipstreamJudge.verdict_among`).
  2. **No condition on speed or recovery.** The plan names none, so a racer that stands in a recovery 2 to 8 m
     behind a rival drafts like any other (seen in `tests/race/test_route_connectors.gd`). "No stationary
     looping" (01) is met by the cap and the renewal, which bind whatever the speeds are. KI-076 lists it for
     the playtest.
  3. **Time, in ticks.** `D = seconds_to_ticks(draft_delay_seconds)` (30 at 60 ticks per second, 60 at 120),
     `R = seconds_to_ticks(draft_renewal_seconds)` (120 and 240). `draft_ticks` counts the ticks in range without
     a break. The draft **starts** in the tick in which `draft_ticks` reaches D and earns from the next tick on:
     `accrual` grows by `draft_flow_per_second` per tick and one point is due whenever it reaches the tick rate,
     so the accrual is an integer and exact at every rate: the first point comes a third of a second after the
     start (draft tick 50 at 60, 100 at 120), the twelfth after 4.5 s of draft (tick 270 and 540).
     `encounter_flow` counts the points of the open encounter; at `draft_encounter_cap_flow` the draft ends
     (`capped`) and earns nothing more. A tick outside the range ends the draft (`draft_ticks` and `accrual`
     return to 0) and, while the encounter holds a point, counts `outside_ticks`; a tick in range sets that
     count to 0. **The encounter closes when `outside_ticks` reaches R**: only then does a new draft open a new
     encounter with its own 12 FLOW. A draft that comes back earlier goes on in the old encounter, and if that is
     at its cap it earns nothing.
  4. **The passive path.** A point is one grant of 1 FLOW through `FlowEconomy.grant(SkillEvent.passive(key, 1))`
     with the key `(race, slot, n, 9)`: n is the number of the point in the race of the racer
     (`DraftState.points_total`), 9 the action code `SlipstreamJudge.ACTION_CODE`. So the combo and its grace
     never change, a full meter pays 0 (`meter_full`), and the ledger refuses a key a second time
     (`duplicate`). **A point that a full meter cut off counts in the encounter** and is lost, as the credit of a
     hazard group is (TD-044).
  5. **Where and in which order.** `RaceSimulation.step` runs the pass after the loop of the racers and before
     the ranking, in a race with more than one racer only. It reads the motions of all racers as they are after
     the tick, so the order of the slots changes nothing (D5). `RaceSimulation` asks the judge only for a racer
     with a source inside the forward gap (the first comparison of the judge, repeated on a packed list of
     positions): most racers in most ticks have none. The events of the pass go into the lists of their types
     behind the last event of a racer that is not later in the order of the racers, so the rule of TD-033 holds:
     inside one type the events follow the racer slot.
  6. **Events and records.** Two types are appended to `RaceEvents.ORDER` (28 types): `draft_started` (tag
     `started`) in the tick in which a draft has lasted the delay, and `draft_ended` with the tag of its cause
     (`capped`, `out_of_range`, `other_route`, `other_level`, `wall`, `finished`); the magnitude of both is the
     FLOW of the open encounter. A point is a `flow_granted` with the second tag `draft`. The skill log gets the
     outcome `draft` with those reasons: one record per start, per end and per change of the verdict to a reason
     that pays nothing, and `capped` also for a draft that comes back to an encounter at its cap, in the tick in
     which it would have started. A draft that never lasted the delay publishes no event. With the data values
     no race reaches `finished`: the rival is 2 m or more ahead and finishes first, a finished rival is no
     source, and the draft ends `out_of_range`; a smaller `draft_min_gap_m` or a restored state reaches it.
  7. **State and layout.** `DraftState` (41 bytes: `draft_ticks`, `accrual`, `encounter_flow`, `outside_ticks`,
     `points_total` as `s64`, `verdict` as `u8`) is the field `RacerState.draft`. `RaceState` writes the
     slipstream of each racer, in the order of the racers, **after the ranking and only for a race with more than
     one racer** (`RaceState.writes_drafts`). `RaceSimulation.SNAPSHOT_VERSION` is 8, the version of a race with
     rivals; a race of one racer, which has no rival and can hold no encounter, writes and takes
     `SOLO_SNAPSHOT_VERSION` 7 and exactly the bytes that it had (`snapshot_version_of`). Each kind refuses the
     version of the other and the versions 1 to 6. This is the one layout in which both sentences of the task
     hold. **The next change of the layout of every race raises one common version again.** A snapshot of two
     racers is 1,053 bytes (plus 16 per paid key), of four 2,053; of one still 512. `DraftState.read_from`
     refuses what no step makes (a negative value, a verdict that does not exist, more points in the encounter
     than in the race, a draft without the verdict `IN_RANGE` or the reverse, ticks outside without an encounter
     or during a draft, accrual without a draft); `restore` also refuses what the rule cannot reach in this race
     (`SlipstreamJudge.belongs`: an encounter above the cap, the renewal time outside or more, a whole point of
     accrual, accrual before the delay has passed or at the cap, more ticks of draft or outside than the race
     has raced, anything open for a finished racer). A restore inside an encounter continues it to the bit, and
     a replay meets the same bytes in every tick (D6).
  8. **Tunables** (`FlowConfig`, `resources/flow/flow_config.tres`, `tests/data/test_flow_defaults.gd`). Seven
     pack values of 01 in the group "Pack values (01 Slipstream / overtaking)": `draft_min_gap_m` 2.0,
     `draft_max_gap_m` 8.0, `draft_lateral_tolerance_m` 0.8, `draft_flow_per_second` 3, `draft_delay_seconds`
     0.5, `draft_encounter_cap_flow` 12, `draft_renewal_seconds` 2.0. One plan value, which the pack does not
     give:

     | Value | Plan value | Reason |
     |---|---:|---|
     | `draft_level_tolerance_m` | 1.8 | The standing height of the racer volume (`MovementConfig.standing_height_m`): two racers are on one level while their volumes overlap in height. A baseline jump (apex 1.5 m) keeps the draft; a racer that flies from a launch or drops from a branch above that does not. |

  9. **The re-pin.** The bytes of every race with rivals changed (version and section), so its pins changed and
     were re-pinned by `docs/TESTING_GUIDE.md` section 9.3, which lists each with its old and new value: the four
     hashes of the four-racer race of `tests/race/test_race_determinism.gd`, the size and the version in
     `tests/flow/test_flow_state.gd`, the version in `tests/race/test_route_snapshots.gd` and the catalogue of
     `tests/race/test_race_events.gd`. No pin of a race of one racer changed, and no finish tick or fraction.
- **Alternatives.** One version 8 for every race: rejected, it changes the hash of every solo race and the task
  keeps them. The slipstream inside the 451 bytes of `RacerState`: rejected for the same reason. No state at all,
  the encounter recomputed from positions: rejected, the delay, the cap and the renewal are a history, and a
  restore would start it again and pay twice. The draft decided inside the loop of the racers: rejected, a racer
  with a lower slot would see a rival before its movement of the tick and the gap would depend on the slot (D5).
  Accrual as a float of FLOW: rejected, 3/60 and 3/120 are not exact and the cap would be met in different ticks
  at the two rates; the integer in units of one point per tick rate is exact. One grant of 12 at the end: rejected,
  01 pays per second and the HUD needs the points as they come. The wall test with the height of the box: not
  taken, the plan says "a solid proxy between them"; KI-076 lists it as a tuning observation. A speed bonus in the
  draft: not built, 01 gives FLOW only.
- **Consequences.** A race of one racer pays one null check per tick and nothing else. A race with rivals pays
  one comparison per pair of racers and tick, and the judge for a racer with a rival inside the gap; its bytes grow
  by 41 per racer. Nothing shows a draft yet: the indicator belongs to task `03-traversal-feedback` and the cue to
  task `03-traversal-audio-cues`, which read `RacerState.draft` and the two events (KI-076). Cards that "enhance
  it within caps" (01) change tunables of this entry, not the rule.
- **Status.** Decided; implemented by task `03-slipstream` and tested in scripted races of rivals at 60 and 120
  ticks per second: D1, D4 and D5 in `tests/flow/test_slipstream_rules.gd`, D2 and D3 in
  `tests/flow/test_slipstream_guards.gd`, D6, the bytes and the finish in
  `tests/flow/test_slipstream_snapshots.gd`. Evidence: `development/autonomy/evidence/03-slipstream/COMMANDS.md`.
- **Links.** TD-005, TD-007, TD-033, TD-044, TD-057, TD-058; `docs/plans/PHASE_03.md` sections 3 and 4.4;
  `docs/FLOW_SYSTEM.md` section 21; `docs/ARCHITECTURE.md` section 4.28; `docs/TESTING_GUIDE.md` sections 9.1 and
  9.3; KI-066, KI-076; `tests/flow/draft_kit.gd`.

### TD-060 Segment templates: `scripts/track_generation` after `scripts/race`, tracks and ports, ids from position and local id, the branch preview and its reaction time

_Appended by task `03-segment-templates` on 2026-12-31 (docs/plans/PHASE_03.md sections 4.3 rule I4, 4.5 and 4.6,
and task 5 of its section 5). It refines rule R12 of `docs/ARCHITECTURE.md` (the place of `scripts/track_generation`
in the order of the simulation folders) and records the plan value `min_reaction_seconds`. It adds classes and data
only: no class of an earlier entry, no state byte, no snapshot version, no pinned hash and no setting of the
project file changed._

_Amended by repair task `03-segment-templates-fix1-1` on 2026-12-31 (review `REV-03-segment-templates`): items 1,
2, 3, 6, 7, 8, 9 and 12 carry an amendment each and item 13 is new. The repair did change two classes of an
earlier entry: `RaceCourse` and `CourseRoute` of TD-057 gained the heading knots of their centrelines and `plan_at`
(presentation data, item 13), and `resources/maps/greybox_course.tres` writes the two lists, empty. No state byte,
no snapshot version, no setting of the project file and no pinned hash of an earlier task changed; the fingerprint
of the Phase 03 course, a pin of this entry, did (item 8)._

- **Context.** 03 "Segment data and assembly": "Each TrackSegmentDefinition includes ID, district, scene,
  entrance/exit transforms and lane indices, length, logical stage range, branch IDs, branch exit/rejoin
  compatibility, checkpoint gates, collision bounds, allowed neighbours, difficulty, traversal time estimate,
  hazard slots, pickup slots, skill opportunity IDs and timings, recovery anchors, max supported speed and
  validation metadata", "Manifest includes ordered segment IDs, transforms, [...] stable IDs, [...] branch mapping
  and version/hash", "Every template independently playable", "Branch preview arrows [...] provide enough reaction
  time at maximum speed". The plan (section 4.6) picks eight of the 28 templates, keeps the scene field empty
  ("the greybox is drawn from data") and leaves the generator, the manifest and the seed sweep to Phase 04; its
  rule I4 asks task 5 to record the plan value of `min_reaction_seconds`, "at least 0.5 s", with its reason. The
  course model that a template must feed is the route graph of TD-057 with the rails of TD-058.
- **Decision.**
  1. **The folder and its place.** `scripts/track_generation` is layer S (no node, no clock, no random call, no
     file access). In the order of R12 it stands **after `scripts/race`**: `core`, `movement`, `flow`, `race`,
     `track_generation`. A template holds `RouteConnector`, `GrindRail`, `RailTransfer`, `RecoveryAnchor` and
     `CollisionProxy` of `scripts/movement` and `SkillOpportunity` and `LaunchOpportunity` of `scripts/flow`, and
     its assembler builds a `RaceCourse` with its `CourseRoute`s (`scripts/race`): a segment names the race, and
     the race never names a segment. `docs/ARCHITECTURE.md` said that the data types of `track_generation` "sit
     below `race`" and that phase plans may refine the order; this is that refinement. The architecture suite
     holds it: `SIMULATION_ORDER` of `tests/architecture/test_layer_rules.gd` ends with `track_generation`, the
     ten scripts are in its list of known simulation scripts, R1 and R2 scan them like every S folder, and the
     fixture tree `tests/architecture/fixtures/track_layer` proves that a script of `scripts/race` which names a
     class of `scripts/track_generation` is a finding and that the other direction is none. **Amended by repair
     task `03-segment-templates-fix1-1` (2026-12-31; review finding REV-03-segment-templates-1):** the folder
     held nine scripts; the tenth is `route_clearance.gd` of item 13.
  2. **A template is tracks, connectors and content, all local.** `TrackSegmentDefinition` holds one
     `SegmentTrack` per piece of a route: track 0 is the piece of the main route (five lanes, the lane grid),
     every other track the piece of a branch with its branch id, lane count, `lane_offset` in the lane grid of
     the main route, length, elevation knots, hazard rows and one gate position per gate of the segment. A branch
     piece either `enters` the segment or starts at a fork of it, and either `leaves` it or ends at a merge or
     a drop of it; the connectors of the template say where. Positions are metres along a track, heights metres
     above the entrance of the main track, `route_id` of an anchor, a rail, a connector or an opportunity is the
     index of its track. The fields of 03 map as `docs/TRACK_SEGMENT_GUIDE.md` section 2 lists them; three are
     worth a line here. **Scene:** `scene_path`, a `String` that stays empty in Phase 03, because layer S may not
     name `PackedScene` (R2) and only the presentation loads a scene. **Pickup slots:** none, pickups are Phase 06
     (the field is added by the task that builds them). **Transforms and bounds:** `entrance_transform`,
     `exit_transform`, the knots of the centreline (heading of the main track in degrees to the right, linear
     between knots) and `collision_bounds` are presentation data (R4); `problems()` checks that the exit transform
     is the end of the centreline and that the bounds enclose `derived_bounds`, and no step reads them. A curve
     (U05, the detour of F01) therefore changes nothing in a race, as plan section 4.5 says. **Amended by repair
     task `03-segment-templates-fix1-1` (2026-12-31; review finding REV-03-segment-templates-1):** a branch
     track had no shape of its own, so in the world it lay on the lanes that it forked from (item 13). A branch
     track now has `lane_shift` (the whole lanes by which its lanes move across the lane grid of the main track
     between its start and its end) and heading knots of its own (`centerline_s`, `centerline_heading_deg`,
     counted from the direction of its entrance), and `problems()` names a branch whose shape does not carry it
     from `lane_offset` to `lane_offset + lane_shift` beside the main track ("... ends 6.600 m from there"), one
     that starts or ends askew, and one whose knots are out of order. `derived_bounds` covers every track. All
     of it stays presentation data: no step reads a knot or a shift.
  3. **The registry is data.** `SegmentRegistry` is a `Resource` with the list of the templates
     (`resources/maps/segments/registry.tres`); the caller loads it, since no simulation script loads a file. It
     refuses a second template with an id that it holds ("duplicate id") and names a neighbour in `allowed_next`
     that it does not hold ("unknown neighbour"). **Amended by repair task `03-segment-templates-fix1-1`
     (2026-12-31; review finding REV-03-segment-templates-2):** the assembler asked the registry for templates
     and never for its problems, so a registry file with one id twice assembled without a word (`find` gives the
     first of the two). `SegmentRegistry.entry_problems()` gives the findings of the registry itself (an empty
     entry, a duplicate id, an unknown neighbour; `problems()` is those and the problems of every template, in
     the order that it had), and `TrackAssembler.assemble` and `assemble_alone` list them as "registry: ..."
     and hand out **no course** for such a registry: a registry with two templates of one id does not say
     which of them a list means. A problem of a template is still named once. Rejected: assembling with the
     first template of an id and a warning, because a course that depends on the order of a broken file is
     the silent result that the finding names.
  4. **Ids.** Inside a template, ids are local, 1 to 999, in one name space for skill opportunities, the trick and
     the landing of a launch, rails, rail transfers, route transitions and reward groups. In a course the id is
     `TrackAssembler.course_id_of(position, local_id) = (position + 1) * 1000 + local_id`, where `position` is
     the index of the segment in the ordered list: the id depends on the segment position and the local id
     alone, so editing one segment moves no id of another, and two copies of one template in a list (Phase 04) get
     different ids. Proxy ids stay those of `RaceCourse` (route, row of the route, lane); a skill opportunity
     names its proxies by local row and the assembler rewrites them. The authored data uses the local proxy id
     of the hazard for a hazard opportunity (below 800), 801 and 802 for rails, 851 for the transfer, 871 for a
     route transition and 900 to 902 for the drop; that is a convention of the authoring table, not a rule of the
     class.
  5. **Neighbours.** `SegmentPort` is one route at the entrance or the exit of a template: branch id, lane count,
     lane offset, and height relative to the main route on the same side. `B` may follow `A` only if `A` allows
     it (`allowed_next`) and every exit port of `A` has an entrance port of `B` with the same branch and no
     difference. Each refusal has a named reason: "neighbour not allowed", "route mismatch", "lane count
     mismatch", "lane index mismatch", "height mismatch"; a segment with start lanes can follow nothing and
     nothing can follow the finish gate. The main route may climb inside a segment (R04): heights are relative to
     the entrance, and the assembler carries the base height from segment to segment.
  6. **The marked drop is a launch from a level deck.** In R04 the surface of the main route falls by the deck
     height (3.2 m) over 16 m while a `LaunchRamp` over the three middle lanes rises by the same height, with a
     launch speed of 1.0 m/s: a level deck that ends 3.2 m above the surface, with the trick window in the air and
     the landing surface below, which is what 03 calls "Drop and roll" and what the plan asks ("marked drop back
     to the main route with its perfect landing"). The two outer lanes follow the slope: the baseline path. The
     `DROP` kind of `RouteConnector` is **not** used by a template, for two reasons that are facts of the code of
     earlier tasks: `LaunchJudge` opens a trick and a landing only for a take-off from the lip of a ramp, and
     skill opportunities and launches exist on route 0 only (KI-073), while a `DROP` connector ends a branch
     above the main route. So the elevated branch joins the main route level, by a `MERGE` on a terrace at the
     deck height, and the drop follows on route 0. The `DROP` connector stays tested by the fixture courses of
     task `03-route-graph`. **Amended by repair task `03-segment-templates-fix1-1` (2026-12-31; review finding
     REV-03-segment-templates-1):** the main route climbed to the terrace in the lanes under the branch (6 to
     26 m of R04, merge at 30 m). It now climbs over 4 to 16 m **beside** the branch, swings three lanes to
     the right on the level of the terrace (18 to 44 m) and meets the branch there: the merge is at 44 m, the
     major blocker of item 10 at 60 m (it was at 46 m), and the deck, the drop (68 to 84 m), its windows and
     the landing surface are unchanged, so the stepped drop test and the deck height of 3.2 m stay as they were. A
     branch that ends at a `DROP` connector would lie over ground of the route below and needs the whole room
     of item 13 there; no template has one.
  7. **Branch preview, rule I4.** `BranchPreview` holds the marker position of a fork and `min_reaction_seconds`.
     The commit point of a fork is `fork position - speed x lane change time` (the last start of a lane change
     that still selects a route; 2.88 m before the fork at 18 m/s). The rule, checked at the speed cap:
     `(commit - marker) / speed >= min_reaction_seconds + lane changes needed x lane_change_seconds`, where the
     lane changes needed are the most that a racer in any lane needs to reach the lane range of either route.

     | Value | Plan value | Reason |
     |---|---:|---|
     | `BranchPreview.min_reaction_seconds` | 1.0 s | The floor of the plan is 0.5 s (`REACTION_FLOOR_SECONDS`; `problems()` refuses less), about the time in which a person makes a prepared choice between two options. A racer meets the marker while it reads hazard rows, so the plan value is twice the floor: one floor to see the marker and one to decide. At 18 m/s it is 18 m, the spacing of the hazard rows of the Powerstep sequence of U05, so a marker always has at least one row spacing to itself. Both forks of the Phase 03 course hold it with room: U06 and F01 give 1.618 s each where 1.48 s are needed (1.0 s and three lane changes of 0.16 s). It is data per preview and a tuning value (TD-007); no person has judged it yet (KI-007, KI-077). **Amended by repair task `03-segment-templates-fix1-1` (2026-12-31; review finding REV-03-segment-templates-1):** U06 gave 2.062 s with its marker at 10 m and its fork at 50 m; the fork moved to 40 m to make room for the swing of item 13 behind it, and the marker to 8 m: (40 - 2.88 - 8) / 18 = 1.618 s. |

  8. **Assembly.** `TrackAssembler.assemble(layout, registry)` walks the ordered ids of a `SegmentCourseLayout`.
     The main tracks follow each other on route 0. A branch track that starts at a fork opens a new route of the
     course; the tracks of the same branch in the following segments go on on that route until a merge or a drop
     ends it. Gates: gate g of a segment ends the stage `first_stage + g`, on every track that gives a position
     for it; the last gate of the last segment is the finish gate. The result is a `CourseAssembly`: the
     `RaceCourse`, the reasons why no race can run on it (those of the layout, the templates, each pair of
     neighbours, and `RaceCourse.problems`), one `SegmentPlacement` per segment, and the previews and the
     centreline in the coordinates of the course. It is deterministic: `CourseAssembly.to_bytes()` writes every
     stored value in a fixed order and `fingerprint()` is its `SimHash`; a repeat gives equal bytes. **No
     generator, no manifest and no seed sweep are built:** Phase 04 replaces the fixed list of the layout by the
     list of a seeded manifest and puts the fingerprint into it. **Amended by repair task
     `03-segment-templates-fix1-1` (2026-12-31; review findings REV-03-segment-templates-1 and -2):** the
     reasons of an assembly are now those of the layout, of the registry itself ("registry: ...", item 3), of
     the templates, of each pair of neighbours, `RaceCourse.problems` and, for a course without those, the
     findings of `RouteClearance` ("course: route closure: ...", "course: surface clearance: ...", "course:
     proxy clearance: ...", item 13): a list whose routes lie in each other is no valid course. The assembly
     no longer holds a centreline of its own. The assembler writes the heading knots of every track into the
     course (route 0 from the direction of the start; a branch from the direction in which the route that it
     leaves runs at its fork), so the course has one world mapping and the fingerprint covers the shapes; a
     route that never turns keeps no knots. The fingerprint of the Phase 03 course went from
     `093c39b7f605f596` to `619fb0472b439a79` (the layout of item 13 and the knots in the course).
  9. **A template alone.** `TrackAssembler.assemble_alone(id, ...)` wraps a template with a generated lead-in
     (80 m, the start lanes, and for every branch that the template is entered by a plain fork at 50 m with its
     marker at 8 m on to a piece that climbs to the height of the entrance) and a generated finish (60 m, the
     finish gate at 45 m, and for every branch that leaves the template a piece that descends and merges at
     30 m). A template with the start lanes gets no lead-in, one with the finish gate no finish. The numbers are
     plan values of the assembler (`LEAD_*`, `FINISH_*`, `WRAP_*`). **Amended by repair task
     `03-segment-templates-fix1-1` (2026-12-31; review finding REV-03-segment-templates-1):** the generated
     pieces climbed and descended in the lanes that they forked from and merged into, the defect of item 13 in
     every template alone. Now the fork of a lead-in is at 40 m (marker 8 m: 1.618 s for rule I4) and its
     branch piece leaves the main lanes 2 to 4, swings on the level over its first 26 m (two arcs of 13 m,
     `WRAP_SWING_HALF_M`) to the lanes of the entrance of the template, and climbs over 28 to 40 m
     (`WRAP_RAMP_M` 12, `WRAP_LEVEL_M` 2 behind the swing), where it lies beside the main route; it is
     41.15 m long for a branch three lanes away. The piece of a finish is its mirror: it descends over 2 to
     14 m beside the main route, swings over its last 26 m on to the main lanes 2 to 4 and merges at 40 m.
     A port whose lanes lie in the lanes of the main route gets a straight piece without a swing (no authored
     template has such a port; a piece of that kind with a height of its own would be refused by the check of
     item 13). So the wrap uses a branch that swings, and the authored course a main route that swings: both
     paths of the model are assembled and checked.
  10. **The standing major hazard (KI-050).** The key "M" of the layout is a copy of the full blocker with the
      tags `blocks` and `major`, no schedule and an id of its own, in `resources/maps/shapes/major_blocker.tres`
      (the task may not write `resources/obstacles`). It stands in lane 2 of the terrace of R04: a racer that
      runs into it takes a major hit and stands up in the lane beside it.
  11. **The data is written from one table.** `tests/track_generation/segment_table.gd` states the eight
      templates and the layout; `tests/track_generation/write_segments.gd` writes the `.tres` files from it, and
      `tests/track_generation/test_segment_registry.gd` compares the files with the table in every run. The
      table derives the exit transform, the bounds, the traversal time and the skill opportunities (a slide under
      every overhead sign, a dodge of every blocker with a free lane beside it, by the rules of
      `tests/flow/opportunity_author.gd`). The validation metadata of a template (version 1, 12 and 18 m/s, 60
      and 120 ticks per second) names what its safe-option check ran with; the reachability checker of task
      `03-traversal-validation` replaces that check.
  12. **Test time: races stepped side by side.** The four suites of this task and the larger hygiene scan took
      the default run from 59474 to 61430 ms. `tests/race/race_kit.gd` gained `prepare`, `play_all` and
      `run_side_by_side`, which step independent races on the worker threads of the engine
      (`WorkerThreadPool.add_group_task`); every race is set up and judged on the calling thread and owns its
      objects, and the simulation folders hold no `static var`. `tests/race/test_recorded_scripts.gd` plays the
      ten clean scripts of a rate and the six races of its recovery scripts that way, with every check and every
      pinned hash kept, and the default run takes about 58.9 s (KI-066). `docs/TESTING_GUIDE.md` is outside the
      scope of this task and does not describe the helper yet (KI-077). **Amended by repair task
      `03-segment-templates-fix1-1` (2026-12-31):** the run times of the repair stand in KI-066 and in
      `development/autonomy/evidence/03-segment-templates-fix1-1/COMMANDS.md`. Two things kept the repair
      inside the rule of 60 s: the check of item 13 costs about 2.6 ms for the Phase 03 course (10.5 ms in its
      first form, which asked the mapping from the start of the route at every station), and the world mapping
      of a course without knots takes the short way that it took before the repair (item 13).
  13. **The world mapping and the room between routes.** _Added by repair task `03-segment-templates-fix1-1`
      (2026-12-31; review finding REV-03-segment-templates-1, `branch-deck-intersects-main-lanes`)._
      **Root cause.** A branch track had lanes, heights and a length, and no shape seen from above: TD-057
      item 12 maps a branch to a straight line from its fork, "placed so that every lane of the fork goes on
      where it was". The elevated branch therefore lay on the main lanes 2 to 4 from its fork to its merge,
      its ramp and its deck 0 to 3.2 m above lanes that stayed open, and both ends of the shortcut of F01 did
      the same on the main lanes 0 and 1. The simulation keeps routes apart by their ids, so no test saw it:
      the review measured a main-route racer with the ramp of U06 inside its body for 38 to 112 ticks without
      a hit, a 3.0 m blocker of the main route that reached 0.84 m into a lane of the branch, and a jump of
      the main route that needs 3.3 m under a deck at 3.2 m.
      **Decision, in three parts.**
      (a) *Routes have shapes, and the course holds them.* `RaceCourse.centerline_s` and
      `centerline_heading_deg` are the heading knots of route 0, `CourseRoute.centerline_s` and
      `centerline_heading_deg` those of a branch, counted from the direction in which the route that it leaves
      runs at its fork. `CourseRoute.plan_at(knots_s, knots_deg, s)` is the centreline seen from above
      (metres across, metres along, heading; the heading is linear between two knots, so each stretch is an
      arc), `RaceCourse.plan_at(route, s)` places a branch at its fork so that every lane of the fork goes on
      where it was, and `centerline_transform` and `to_world` go through it: one world mapping, as TD-057 item
      12 asks, now with shapes. It stays presentation data (R4): no step and no problem of `RaceCourse` reads
      a knot, a course without knots is mapped exactly as before (route 0 of such a course takes the direct
      way of the earlier code, which also keeps the cost per frame of the camera and the visuals), and below
      0 m a route runs on backwards in its first heading. The last point was a regression of the repair that
      its first whole run found: the mapping gave the origin for every position behind the start line, so
      the follow camera, which stands behind its racer, stood on the line (`tests/app/test_race_screen.gd`);
      `tests/race/test_race_course.gd` now holds the mapping behind the start, beyond the last knot and on
      the direct way.
      (b) *The rule.* Where two routes cover the same ground, their surfaces are **one surface** (equal
      heights within 1 mm) or lie **at least `headroom_m` apart**; no hazard of one route, solid or gap,
      stands on ground of another route inside its room (from its surface to `headroom_m` above it); and the
      lanes that a connector joins coincide in the world (1 cm) and run in one direction there (0.01 degree).
      `SegmentCourseLayout.headroom_m` is 3.6 m, a plan value: the apex of a jump (1.5 m), a standing racer
      (1.8 m) and a slab of 0.3 m; a data test compares it with the movement tunables.
      `RouteClearance.problems(course, headroom_m)` checks all three on the mapping of (a), with a station
      every metre along each route and the edges of each strip looked up on the other, and
      `TrackAssembler` asks it for every course that `RaceCourse.problems` accepts: a finding is a problem
      of the assembly, so `tests/track_generation/write_segments.gd` fails on data that breaks the rule.
      (c) *The layout that keeps it.* Routes **part and join on one level surface**, and a route changes its
      height only where it lies **beside** every other route. A swing moves a route three lanes (6.6 m)
      across over two arcs of 13 m (peak heading 29.75 degrees; it travels 24.85 m forward).
      U06: the fork is at 40 m, behind it the main route swings three lanes to the left on the level (40 to
      66 m) and the branch runs straight on (`lane_shift` 3); the two are one level surface for the first
      23.75 m of the branch, and the branch climbs from 26 to 38 m, beside the main route. R02 and R03: the
      deck lies in the grid lanes 5 to 7 (`lane_offset` 5), beside the main route and nowhere over it. R04:
      the main route climbs over 4 to 16 m beside the branch, swings three lanes to the right on the level of
      the terrace (18 to 44 m) and the branch merges into it at 44 m. F01: the shortcut is level, and the
      detour of the main route, which was there as presentation data, carries the main route off its ground
      11.5 m behind the fork and back 11.5 m before the merge. The main route swings and the branch is the
      straight one because 03 calls the main route "baseline-safe, longer" and the plan wants the technical
      clean finish strictly earlier than the safe one: route 1 is 261.69 m against 264 m of the main route
      between fork and merge (`RouteGraph` maps the progress of a branch through its gates, so the two need
      not be equally long). The course keeps its length, its gates and its counts (48 proxies in 26 rows, 20
      anchors, 33 opportunities); the fork moved from 200 to 190 m, the merge from 440 to 454 m, the row of
      the major blocker from 456 to 470 m, and the gate of the branch stands at 173.85 m of route 1.
      **Rejected.** *Walls* in the lanes under the ramp and the deck (one of the ways that the review
      names): the surfaces would still lie in each other, 03 asks that routes "diverge and rejoin visibly
      without invisible walls", a wall is a hazard that would close three of the five lanes of the
      "baseline-safe" route for the about 230 m under the deck, and a 3.0 m wall under a ramp reaches through
      its surface like the blocker that the review found. *A deck above 3.6 m*: it clears the lanes
      under the deck, and every ramp between the two heights still passes through the room on ground of the
      other route; it also changes the drop, its windows and the stepped drop test. *Moving the hazards
      alone*: the surfaces stay in each other. *A check in `RaceCourse.problems`*: `scripts/race` cannot name
      a class of this folder (R12), the headroom is a value of the layout, and the fixture courses of earlier
      tasks lay a branch over its parent (KI-074); they and their pinned hashes are left alone.
      **Evidence.** `after_probe.gd` in the evidence folder of the repair measures by brute force through
      `RaceCourse.to_world` and asks `RouteClearance` for nothing: no sample of the course or of a template
      alone lies inside a room, 44 stepped runs at 60 and 120 ticks per second and 12 and 18 m/s (the runs of
      the review among them) have no tick with a surface of another route inside the body or nearer than the
      room, and the layout of the review, made by hand, gives 17983 samples inside the room and 23 to 67
      ticks with the ramp inside the body. **Limits** are listed in KI-077: the check compares pairs of
      different routes, elevation profiles and hazard proxies only, and nothing has drawn the course.
- **Alternatives.** `track_generation` below `race`, with the race reading segments: rejected, the step would
  depend on authoring data, and the route graph of TD-057 already is the model that a race needs. One route per
  template instead of tracks: rejected, the elevated branch crosses four templates and a gate inside it must be a
  gate of one route. Global ids authored by hand: rejected, 03 asks for stable ids of generated courses and a
  template can stand twice in a list. Ids from a running counter of the assembly: rejected, a change in one
  segment would renumber every later one and break recorded scripts and ledgers. The scene as a `PackedScene`
  field: rejected by R2. The drop as a `DROP` connector with a landing on the branch: not possible without
  changing `LaunchJudge` and KI-073, which belong to no task of this phase before the gate. A reaction time of
  0.5 s: allowed by the plan, not taken, it leaves no time to read the marker between two rows at the cap. Worker
  threads for all suites: not taken, only the loops of whole races gain, and a kit that shares objects between
  races must not use it.
- **Consequences.** A race on an assembled course is a race on a `RaceCourse` like any other; nothing in the
  step knows segments. The course of Phase 03 exists as data and in tests only: the application still plays the
  greybox course until task `03-route-visuals-camera` draws routes, rails, curves and previews. Phase 04 adds the
  manifest and the generator on top of the assembler and the registry without changing a template. Skill
  opportunities and launches of a template lie on track 0 (KI-073), which `problems()` enforces.
- **Status.** Decided; implemented by task `03-segment-templates`. Tested by `tests/track_generation/`
  (`test_segment_registry.gd`, `test_course_assembly.gd`, `test_segment_safe_options.gd`,
  `test_phase03_course.gd`) and by the architecture suite. Evidence:
  `development/autonomy/evidence/03-segment-templates/COMMANDS.md` and `SEGMENTS.md`. **Amended by repair task
  `03-segment-templates-fix1-1` (2026-12-31; review `REV-03-segment-templates`, three findings):** items 1, 2,
  3, 6, 7, 8, 9 and 12 are amended and item 13 is new. Tested in addition by
  `tests/track_generation/test_route_clearance.gd` (item 13, with its negative fixtures), by new cases of
  `test_course_assembly.gd` (a registry with a problem of its own; a hazard on shared ground),
  `test_segment_registry.gd` (the shape of a branch track) and `test_phase03_course.gd` (both sides of every
  connector coincide in the world), and by `tests/race/test_race_course.gd` (the mapping with knots). `SEGMENTS.md`
  of the first evidence folder describes the layout before the repair; the present positions are section 8 of
  `docs/TRACK_SEGMENT_GUIDE.md`. Evidence of the repair:
  `development/autonomy/evidence/03-segment-templates-fix1-1/COMMANDS.md`, `after_probe.gd` and
  `after_probe_output.txt`.
- **Links.** TD-005, TD-007, TD-057, TD-058; `docs/plans/PHASE_03.md` sections 4.3, 4.5 and 4.6;
  `docs/TRACK_SEGMENT_GUIDE.md`; `docs/ARCHITECTURE.md` sections 3.1 (R12), 3.3 and 4.29; KI-050, KI-066, KI-073,
  KI-074, KI-077.

### TD-061 The first reachability checker and the guards of no checkpoint skip and no impossible input

_Appended by task `03-traversal-validation` on 2026-12-31 (docs/plans/PHASE_03.md sections 4.2 and 4.3, gate
criteria G2 and G3, and task 6 of its section 5). It adds three classes to `scripts/track_generation` and test
kits, suites and one tool to `tests/track_generation`. No class of an earlier entry, no state byte, no snapshot
version, no pinned hash of a race and no setting of the project file changed. The one change of data is the
F01 fix of item 8, which changed the fingerprint of the Phase 03 course (a pin of TD-060)._

- **Context.** 03 "Segment data and assembly": "graph connectivity with reachability simulation at baseline
  movement (ground/air/slide states and transition limits), conservative timing buffers at speed cap, branch
  exit/rejoin compatibility, ... safe spawn recovery validation". The plan defines C1 to C7 (no checkpoint skip)
  and I1 to I7 (no impossible input) for every template alone and the Phase 03 course, on every route, at 60
  and 120 ticks per second and at 12 and 18 m/s, and asks that every safe path the checker reports is replayed
  in `RaceSimulation` without a hit. The definitions there bind; this entry records how they are checked.
- **Decision.**
  1. **Three classes, layer S.** `TraversalProbe` steps racers with the code of the race:
     `MovementIntegrator.step_on_course` with the hazard field, the route network, the rail field, the ground
     of the launch ramps and a grind state when the course has a rail or a technical connector, as
     `RaceSimulation.setup` builds them. The one rule of another layer that changes how a baseline racer moves
     is modelled beside it: the landing penalty of a marked launch (`LaunchJudge`, x 0.85 of the forward speed
     on a landing without a press on the eligible surface). `TraversalChecker` proves I1, I2 and the anchors
     of I6. `TraversalRules` checks I3 widths, I5 and I6 on the probe and checker of one configuration. They
     name only `RefCounted`, `Resource` and engine-free classes (R1, R2): no threads, so the suites run the 36
     configurations side by side (`Kit.run_side_by_side`), never the checker itself.
  2. **The reachable set by bounds, not by enumeration.** For a baseline racer without a hit the forward speed
     does not depend on lane or mode, so every racer of a path has one pace; its state differs only by lane,
     mode and timers. What a racer started before a line ends within a bound: `lateral_bound_ticks` = (1 +
     queue cap) x lane-change ticks, `vertical_bound_ticks` = air ticks + jump buffer, the slide bound = slide
     ticks + slide buffer. So a free racer in every lane from the lateral bound beyond the line stands for every
     state there, and the states that the vertical and slide bounds leave open are added where the room is
     shorter than those bounds and the row has a cell that they decide. Events (rail ends, launch lips, drops)
     are stepped through in every lane by the real code; a row before the line of the start grid gets the
     racers of the grid; racers on a rail and racers put back at an anchor with their protection are starts of
     their own (I6). The argument is stated in the class and in `docs/TRACK_SEGMENT_GUIDE.md` section 10.1 and
     is tested: the bounds equal the movement, and on open ground a racer with any of eight baseline plans
     (lanes 0 and 4, a queued lane change, jumps and slides with lane changes, kept presses, a jump and a slide
     in one tick) has the position and the speed of a free racer of the middle lane in every tick
     (`test_traversal_reachability.gd`); the GRID and SLIDING start kinds, which no row of the data needs, are
     solved on fixtures.
  3. **Plans and the timing buffer.** A continuation is a target lane reached by lane presses as early as the
     queue allows and at most one JUMP or SLIDE, pressed from a trigger until it starts; never two
     contradictory presses in a tick, no E, Shift, card or JUMP_CONTEXT. A plan counts only if it clears the row
     from `PHASES` = 3 offsets of its start position, a third of a tick of travel apart: the "conservative
     timing buffer" of 03. Shortcuts that prove no less: late starts from free racers (the whole lead of
     `MAX_LEAD_SECONDS` = 1.0 s only if no late plan clears), one phase for a plan without a press in a lane
     that no proxy of the row reaches, identical vertical starts kept once.
  4. **Named reasons** (`problems`): `I1: ... is unsolvable with baseline movement`, `I1: ... has no safe
     continuation with baseline movement from <state>`, `I2: ... less than the ... m in which a lane change and
     the one queued behind it end`, `I2: ... too close to the start grid`, `I1: the states after <event> are not
     free before ...`, `I1: ... is reached from no line and not from the start grid`; and from the rules
     `I3: the window of transfer %d is zero ticks wide`, `I5: the entry of rail %d at %.2f m is out of the reach
     of a baseline jump`, `I5: transfer %d needs a lane change faster than ...`, `I6: the anchor at ... lies
     beyond the gate of stage ...`. With the reasons of earlier classes (`the preview is too short`, `lane count
     mismatch`, `connector %d leads into another stage`, `anchor %d must lie between the start and the finish
     gate`) they are the I7 and C2 fixtures of `test_traversal_fixtures.gd`.
  5. **Every safe path is replayed.** A path holds the start motion, the rail, the presses of each tick and the
     end motion. `tests/track_generation/traversal_kit.gd` writes four paths at a time into a race after its
     countdown and steps them: no `hit` and no `fell` during the presses, and the end motion equal to the
     checker's byte for byte. The course has 181, 183, 229 and 231 paths in its four configurations (824), all
     36 configurations 1676; the default run replays the course, the tool all.
  6. **The C guards need no knowledge of the simulation.** `tests/track_generation/gate_judge.gd` knows a course
     only as numbers of its data (the gates of every route, the connectors, the anchors, the lengths and its own
     knots of mapped progress) and judges C1 to C5 and C7 for every racer in every tick, and observes the stage
     for C6. The default run judges placed windows (`gate_windows.gd`: every gate, connector, merge pair, hit,
     fall, rail entry, hop, transfer and rail exit, and 4 random placements per configuration);
     `gate_fuzz.gd` runs whole races of four racers with seeded random presses (E, Shift and JUMP_CONTEXT
     included) for the tool. The FLOW bound of C6 is 40 for each distinct reward group that a run reached
     (Phase 02 E4) plus the draft encounter cap (12) for each draft that it started.
  7. **The tool** `tests/track_generation/traversal_guards.gd -- --out=<file> [--inject=gate_skip_connector,
     impossible_row] [--sequences=<n>] [--alone=<n>]` writes one JSON line per check and configuration and a
     summary with the verdict; exit 0 only if every line passes, 1 otherwise, 2 for a wrong argument. Fewer
     than 2,000 course sequences per rate fail by themselves. The gate run: 198 lines, all pass, 2,000 course
     sequences per rate (3,024 with 64 per configuration of each template alone), every route taken, 1676
     paths replayed, about 597 s (`development/autonomy/evidence/03-traversal-validation/COMMANDS.md` section
     7.2). The run with both injections exits 1 with the verdict fail: the same 198 lines pass, and the five
     added lines fail with their named reasons (the course with the merge of the shortcut before its last gate:
     `connector 3 leads into another stage`, and the judge `connector 3 joins stage 3 to stage 2`; S01 with row
     1 `BBBBB` at the four configurations: `I1: route 0 row 1 at 45.50 m is unsolvable with baseline
     movement`; section 9 of the same file).
  8. **Defect found and fixed.** The F01 shortcut held its rows `B.` and `.B` 9 m apart: at 18 m/s a racer
     that leaves the first in lane 1, still bound by a lane change and the queued one back, cannot be in lane 0
     before the second (I1, both rates). The second blocker moved from 29 to 31 m
     (`tests/track_generation/segment_table.gd`; course fingerprint `619fb0472b439a79` to `30639968b1b5ace7`).
     The rail-entry rule had a gap of its own (a snap needs a racer that is not rising, so the jump starts
     about a jump before the entry volume; the first version tried only later triggers): fixed in the rule.
     The validation metadata of the eight templates (TD-060 item 11) now reads version 2, the rules of this
     entry at the same speeds and tick rates; version 1 named the safe-option check that they replace. The
     fingerprints do not cover that field and are unchanged.
  9. **Route-transition windows.** A take-off in the tick of the crossing is inside the window:
     `MovementIntegrator` takes `was_airborne` after the inputs of the tick, and `GrindJudge` sets the jump tick
     before it judges the crossing, so the window is the `seconds_to_ticks` ticks up to and including the tick
     of the crossing (`docs/FLOW_SYSTEM.md` section 20.6). Tested on the course and on U06 alone.
  10. **Test time.** The default run had about 1 s of room when the task began. The pilot runs of
      `test_segment_safe_options.gd` were retired (guide rule 18; the checker proves more), and the rates or
      cases of `test_no_tunnelling.gd`, `test_recovery.gd`, `test_race_determinism.gd`, `test_race_progress.gd`,
      `test_race_simulation.gd`, `test_hazard_field.gd`, `test_hazard_run.gd` and `test_route_progress.gd` run
      side by side on worker threads, set up on the calling thread, with every check made after the jobs and
      every pin unchanged; the new suites share one checker run and one rules run per configuration
      (`traversal_kit.gd`). Run times in KI-066.
- **Alternatives.** Intervals of position and time per lane computed by formula: rejected, only the real
  integrator agrees with the race on sweeps, buffers, the queue and the sub-tick contacts, and the replay
  proves the agreement. Enumerating every reachable state tick by tick: rejected, millions of states for no
  more proof than the bounds give. The checker inside `RaceSimulation`: rejected, a template must be checkable
  without a race, and the replay closes the loop. The whole C6 fuzz in the default run: rejected, about ten
  minutes on this machine; a seeded sample stays in the default run.
- **Consequences.** A template or a course that breaks a rule fails `tools/dev/run_tests` with a named reason
  (`docs/TRACK_SEGMENT_GUIDE.md` section 10.6 says what an author does). Phase 04 can run the checker per
  manifest; one configuration of the course costs 150 to 450 ms on one thread. What the checker does not cover
  is KI-078.
- **Status.** Decided; implemented by task `03-traversal-validation`. Tested by
  `tests/track_generation/test_traversal_reachability.gd`, `test_traversal_rules.gd`,
  `test_traversal_windows.gd`, `test_traversal_fixtures.gd` and `test_checkpoint_guards.gd`, and by the tool.
  Evidence: `development/autonomy/evidence/03-traversal-validation/COMMANDS.md`, `traversal_guards.jsonl` and
  `traversal_guards_injected.jsonl`.
- **Links.** TD-005, TD-057, TD-058, TD-060; `docs/plans/PHASE_03.md` sections 4.2 and 4.3;
  `docs/TRACK_SEGMENT_GUIDE.md` section 10; `docs/ARCHITECTURE.md` section 4.30; KI-066, KI-077, KI-078.

### TD-062 Route runs: the route pilot, the committed route scripts, the comparison tool of G1 and the 06 route experiment

_Appended by task `03-route-runs` on 2027-01-01 (docs/plans/PHASE_03.md section 4.1, gate criterion G1, and task 7
of its section 5). Test tools, recorded scripts and documents only: no file under `scripts/` or `scenes/`, no state
byte, snapshot version, tunable or template, and no pinned hash of an earlier task changed._

- **Context.** Plan section 4.1 defines the safe baseline, safe cap, technical and recovery runs on the Phase 03
  course and the pass of G1; 06 "Are routes meaningful?" asks for the route times and the FLOW by source. Scripts
  are pressed by a pilot tool, never by an AI.
- **Decision.**
  1. **One route-aware pilot,** `tests/track_generation/route_run_pilot.gd`: the rules of the Phase 02 pilots
     (`tests/flow/skill_run_pilot.gd`) on the hazards, lane count and lane edges of the racer's own route, with
     lane zones at the forks and beside the marked drop taken from course data. Kinds (appended, never
     renumbered): SAFE, TECHNICAL and RECOVERY press the committed scripts; SHORTCUT, SHORTCUT_CRASH, PLAIN,
     PLAIN_SHORTCUT, SKILLED_MAIN, SKILLED_SHORTCUT and SKILLED_ELEVATED press the runs of the experiment and
     of the four-racer race. The technical kinds take off at the technical fork so that the crossing lies in
     the middle of the transition window, jump on to each rail so that the snap falls at most half a tick
     before the centre of its entry volume, press each transfer in the middle of its window, and press no BOOST
     in quiet spans before those take-offs (the way at the cap in the longer spend and one jump, plus 2 m). The
     first recording pressed no BOOST on the whole branch: the meter stood full and the branch rewards were not
     paid (54.058 s against 53.439 s now).
  2. **Recorded at 120 ticks per second, played at both rates.** `record_route_runs.gd` writes
     `route_safe`, `route_safe_cap`, `route_technical` and `route_recovery` as `RaceInputScript` data (presses in
     seconds, holds of E) under `resources/maps/phase03_scripts/`: seed 20270101, slot 0, 12 m/s; the cap run at
     18 m/s through the base speed.
  3. **Forward progress across routes.** `CleanFinishChecker` counts a racing tick whose position does not rise,
     and a fork puts the racer at the start of its branch, so it counts every fork tick (KI-079).
     `RouteRunKit.play` measures the way of every tick along the route graph (across a connector the way to its
     point on the route left plus the way from its point on the route entered) and accepts that one problem of
     the checker only if every tick it counted is a fork tick with a positive way; a tick with a way of 0 or
     less is a problem of its own. The effective forward speed of a tick is the larger of its forward speed and
     its way per tick time.
  4. **The verdict,** `RouteRunKit.judge`, applies section 4.1 to the four scripts at both rates, each run
     twice: a validated finish on the expected routes, clean (the recovery run: one hit, on route 1, recovered
     there), the safe scripts without E (Powerstep), BOOST, JUMP_CONTEXT, a card, a rail or a branch, every technical
     alternative credited once, no effective speed above 18 m/s, equal hashes on the repeat, and the technical
     finish (tick plus fraction) strictly before the safe one at both rates. `test_route_runs.gd` makes each
     breach alone and sees it refused.
  5. **The tool,** `tests/track_generation/route_comparison.gd -- --out=<file>`, writes one line per run and
     rate (route ids and changes, finish tick and fraction, clean flags, hash digest and repeat, FLOW by source
     with every grant, split times, effective speed, hits and recoveries), the lines `g1`, `experiment`,
     `routes_table` and `race`, and a summary; exit 0 only if section 4.1 holds, every experiment run finishes
     as its kind requires and the four-racer race holds at both rates; 1 otherwise; 2 for a wrong argument.
  6. **The four-racer race,** `tests/track_generation/route_race_kit.gd`: four pilots on different routes
     (technical, safe, shortcut, elevated plain), judged in every tick: a draft point or `IN_RANGE` only with a
     rival of the racer's own route inside the draft range; the ranking equals the order of the progress rules;
     the mapped progress of every racing racer rises by the progress of its movement along the route graph.
  7. **The default run** plays the four committed scripts once per rate, eight races side by side
     (`Kit.run_side_by_side`), in `test_route_runs.gd`: the pins (finish tick, fraction, hash at the finish,
     digest of every hash sample), the verdict and the refused breaches, about 1 s of the run; the second runs
     and the pilot pressing the committed scripts again are long tests.
  8. **The experiment** (`docs/BALANCE_NOTES.md` section 6): seven runs pressed in memory, so that the plain and
     the skilled pilot each run all four combinations of the two forks. No segment data was tuned (section 6.6
     there gives the reasons and the proposals).
- **Alternatives.** `CleanFinishChecker` reading mapped progress: outside the scope of the task (`scripts/race`),
  KI-079. Scripts recorded at 60 ticks per second: not needed, the recording at 120 plays at both rates within
  3 ms. AI rivals in the race: excluded by plan section 4.1. Tuning F01 or the elevated branch here: G1 holds
  without it, and each lever moves the pins of TD-060 and TD-061 (the balance notes, section 6.6).
- **Consequences.** A change of the movement, the race, the FLOW rules, a tunable, the course or the pilot moves
  the pins of `test_route_runs.gd`; the task that makes it records the scripts again and re-pins by the head of
  that suite and `docs/TESTING_GUIDE.md` section 9.3. The tool is the G1 evidence of the gate.
- **Status.** Decided; implemented by task `03-route-runs`. Tested by `tests/track_generation/test_route_runs.gd`
  (4 tests in the default run, 2 more in the long run) and by the tool. Evidence:
  `development/autonomy/evidence/03-route-runs/COMMANDS.md`, `route_comparison.jsonl` and `RACE_TABLE.md`.
- **Links.** TD-057, TD-058, TD-059, TD-060, TD-061; `docs/plans/PHASE_03.md` section 4.1;
  `docs/BALANCE_NOTES.md` section 6; KI-066, KI-073, KI-077, KI-079, KI-080.

### TD-063 Routes in the picture: greybox pieces from the course data, the route display, the course seam of the shell, and the follow camera across curves, heights and connectors

_Appended by task `03-route-visuals-camera` on 2027-01-01 (docs/plans/PHASE_03.md section 5, task 8, and risk P9;
MASTER 6 "smoothly follows curves and branches"; MASTER 15 route display; 03 "track visibility at max boost"; TD-011
tier A). No state byte, snapshot version, tunable, template, recorded script or pinned hash changed; the greybox
course and the stress corridor are drawn and followed as before._

- **Context.** Until this task nothing drew a branch (KI-074): `CourseVisuals` placed unit boxes along route 0,
  the follow camera cut at every connector (the baseline probe `view_probe_baseline.txt` of the evidence: one cut
  at each of the four connectors of the technical line), and the shell played the greybox course only. The Phase
  03 course has heading knots (the U05 S-curve of 75 to 135 m, the swings of U06 and R04, and the F01 swing
  between the fork at 544 m and the merge at 620 m), elevation (the deck of
  route 1 at 3.2 m, the rise of the main route at 414 to 426 m and the marked drop at 494 m), three rails, a
  transfer, a narrow shortcut of two lanes and the branch previews of its assembly.
- **Decision.**
  1. **Pieces from the data** (`scripts/environment/route_pieces.gd`, class `RoutePieces`). A piece is a solid
     between two cross-sections of one route (metres along, metres across, bottom and top above the surface at
     each end); its eight corners are `RaceCourse.to_world` of those values, so pieces that share an end share
     its corners and a curved or sloped surface has no gap. A piece is at most 2 m long where the heading of its
     route turns and 20 m where it is straight, and every knot of heading or elevation ends one, so a straight
     slope is exact. Per route: the surface with its standing gaps cut out, lane lines, an edge on each side (on a
     branch of at most two lanes a wall of 0.3 by 1.2 m: 03 "Risky: narrow lane"), supports every 8 m under a
     surface at least 1 m up, standing on the level of the ground, and a gate at each of its gates (route 0: the
     checkpoints, the finish with its squares and the start line; a branch: `CourseRoute.gate_s`). Per connector a
     divider of 15 m along the edge of the branch on the side where it lies on the lanes of its parent, and for a
     drop a lip stripe. Per rail the bar along the centre of its lane at the height of its profile, with posts
     every 4 m; per transfer a cue of two ties under the rails at the ends of its window and a marking between the
     two lanes. Per branch preview an arrow on every lane of the route that the fork leaves, at its marker: a
     straight arrow with one head on a lane that stays, an arrow with two heads turned 30 degrees towards the
     branch on a lane that the fork takes (shape, not colour alone: 03). `CourseVisuals` meshes each batch as one
     `MeshInstance3D` (twelve triangles per piece) for a course of `RoutePieces.applies_to` (branches, heading
     knots, elevation or rails). The marked launches are pieces too (`BATCH_RAMPS`, `BATCH_LANDINGS`): per lane of
     a ramp a wedge from the bottom of the surface up to `LaunchRamp.surface_height` above it, cut at every knot,
     so the ramp of R04 on its falling surface is the level deck that the movement runs on (the prism of TD-050,
     stood on the level frame of the middle of the ramp, drew that lip 1.6 m too high: repair
     `03-route-visuals-camera-fix1-1`), and per lane of a landing surface a flat marking; no collider. The proxies
     and the moving hazards are drawn as on every course, at `to_world` of their own route. A straight, level
     course of one route keeps the boxes, wedges and markings of Phases 01 and 02.
  2. **Camera colliders** (TD-038 item 6; layer rule R8). Every solid piece (the posts and beams of the gates of
     every route, the walls of the narrow branch, the supports, and a surface piece whose top lies 0.5 m or more
     up) gets a `ConvexPolygonShape3D` with the same eight corners in `TierAColliders` on layer 2; hazards still
     get none. The frames of the piece ends are taken once per build: `CourseVisuals.build` of the Phase 03 course
     took 57 and 50 ms in the probe `cost_probe.gd` (192 and 141 ms before).
  3. **The route display** (MASTER 15; `scripts/debug/route_lines.gd`, class `RouteLines`). From the data alone:
     the centreline and both edges of every route in steps of at most 2 m, per connector a line across the lanes
     that it joins on each side with a post at its middle (they lie on each other at a fork and a merge and one
     below the other at a drop), every rail at the height of its profile, and the frame of every gate of every
     route. `CollisionDisplay` draws them as one line mesh, one colour per kind, in its node `RouteLines`, so F3
     shows and hides them with the proxy boxes and a greybox piece that does not match its route shows beside the
     lines.
  4. **The course seam of the shell.** `GameManager` takes `--course=greybox|phase03` (default `greybox`; any
     other value ends the shell with SHELL_FAILED). `phase03` assembles `resources/maps/phase03_course.tres` with
     the segment registry (`TrackAssembler.assemble`) into `AppContext.course` and `AppContext.branch_previews`;
     an assembly with problems ends the shell with them. The race screen hands the previews to
     `CourseVisuals.build`. `ScriptedRaceRuns` plays `route_safe` and then `route_technical` for `phase03`
     (`--script-runs` 1 to 2, `run_limit`) and reads each run along the route graph (`RouteWays`: the count of
     racing ticks without progress of `CleanFinishChecker` is no problem only when every one of them is a fork
     tick with a positive way and no tick had a way of 0 or less, as `route_run_kit.gd` reads it; KI-079); the
     log line adds `fork_ticks`.
  5. **Offscreen indicators** (`RaceScreen.marker_place`): a rival's indicator points at `to_world` of its own
     route, place and height plus the marker height (a branch, the deck, a rail, the air), taken between its last
     two states while both lie on one route and at the later state across a connector.
  6. **The camera across connectors** (`scripts/camera/follow_camera_model.gd`). A route change through a connector
     of the course is no placement: the camera keeps its place in the world and remembers the crossing (a trail
     of at most four), standing `distance_behind_m` behind the racer along the way it came, on the route before
     until it has passed the point of the connector (`get_camera_place`). For V4 the frame sequence must not
     decide where it crosses: a pair of states through a connector carries `previous` into the coordinates of the
     new route (`_carried`: along and across by the lane map, the height by the drop of the surface, `_drop_of`),
     the camera follows `previous` on the route before up to the tick boundary and goes through there in every
     cut of the time into frames, the place of its lateral spring moves by the shift of the lane map and its
     target by that shift times `lateral_follow_share` (`_cross`), and a frame that passed over that pair follows
     it first (`_skipped_connector`). A change to a route that no connector leads to, a move back along the route
     and a sideways move faster than `placement_lateral_speed_mps` stay placements and cut (V5), so the cut of the
     safe placement after a major hit stays.
  7. **Heights.** The height of the camera refers to the route surface under the racer, not under the camera.
     What the racer stands on (a ramp, a rail) is followed rigidly, the support; in the air the support stays at
     the height that the racer left (the floor) while the racer is above it and follows the racer below it, and
     the spring adds `jump_follow_share` of the height above the floor. A landing on a support above the floor (a
     rail) moves the spring by the step (`_rebase`), so nothing steps, and a racer in the air up to `RAIL_LEAD_M`
     (6 m) before a rail in its lane, within the entry tolerance of the rail, lifts the height goal to the top of
     the rail before the snap (`_rail_below`). On the ramp of the greybox launch the racer now lies in the band of
     V2 (KI-067).
  8. **Curves.** On a course with heading knots the camera stands `distance_behind_m` behind the racer along its
     own heading, at its lateral place relative to the racer, not on the centreline arc behind it; the heading is
     the chord from the centreline at the racer to the centreline `LOOK_AHEAD_M` (25 m) ahead, continued over the
     merge at the end of a branch (`_route_point`), with `LOOK_SHARE` 1.0. After a connector both ends of the chord
     blend from the route before to the new route while the camera covers `distance_behind_m`, so the heading does
     not step where the two centrelines lie apart. The values were chosen by the probe `view_probe.gd` over 15, 20
     and 35 m and the shares 0.5 and 0.7 (`COMMANDS.md` rows 13 to 15 of the evidence). A level, straight course
     keeps the camera of TD-038 unchanged.
  9. **Tests.** `tests/environment/test_route_visuals.gd`: every piece against the data of its route, every mesh
     vertex against corners that the suite computes through `to_world` (0.1 mm), every convex collider against its
     solid piece, every proxy mesh against its box on every route, the arrows against their markers, the ramps and
     landing markings against the launch data (and the level deck of R04 in the world), and the two
     sides of every fork, merge and drop in the world within `COINCIDE_M` 0.001 m (32-bit positions some hundred
     metres from the origin). `tests/camera/test_route_camera.gd`: the cases of decisions 6 and 7 on small
     courses. `tests/camera/test_route_view.gd` with `route_view_kit.gd`: V1 to V7 in the windows of the U05
     S-curve (main route 55 to 160 m), the forks, the rails, the merges, the drop and the F01 swing (530 to 640 m)
     of the four lines (the safe, safe cap and technical scripts, a technical race
     at 18 m/s pressed by the route pilot in the process) at 12 and 18 m/s in the four frame sequences, V2, V5 and
     V7 during boost and Overdrive, with the hazard tables of V7 filled and frames with a hazard ahead asserted per
     line, sequence and schedule and in every window (they were empty before the repair, so V7 measured no
     hazard: REV-03-route-visuals-camera ISS-1), no cut at any route change, exactly one at the placement, and V6 with the
     avoidance on and Jolt (the default run records the technical line, V1, and measures the placement at 12 m/s;
     the rest are long tests, KI-066, and the fixture courses of `tests/camera/test_route_camera.gd` show the
     route changes in the default run). `tests/debug/test_collision_display.gd`: the route
     display against the data. `tests/app/test_game_manager.gd` and `tests/app/test_scripted_race_runs.gd`: the
     seam, and a long test that plays both scripts in the shell to their headless pins.
  10. **The capture fixture** (`scenes/capture/route_capture.tscn`, `scripts/capture/route_capture.gd`) builds the
     real shell with `--course=phase03` and plays `route_technical`, `route_safe` and a placement race (the racer
     10 m before the standing major blocker of R04, no press) tick by tick on the real screen. Each of its twelve
     shots (among them the U05 S-curve, the F01 swing and the first branch preview, whose check also counts the
     arrows of the preview wholly in the frame: `arrows=`, a projection, not a test of what hides them)
     is taken at the first tick of its rule window (at most 4 s) at which no drawn hazard box lies on a line
     of sight from the camera to the centre and the eight corners (inset 0.9) of the racer box (`hidden_by=-1`),
     because hazards have no camera collider and can hide the racer (KI-051). The label "TEMPORARY GREYBOX" sits at
     the top centre, over no HUD panel; ultrawide files carry the prefix `uw_` (VRM 4.3); two comparison sheets
     put p01 and p02 beside pitch page 8 and `01_player_perspective.png` as first greybox evidence only.
- **Alternatives.** Boxes of the Phase 01 kind along every route: a box per stretch cannot follow a curve or a
  slope without gaps or overlaps. A camera on the centreline arc at `distance_behind_m` behind the racer: on the
  25 m swing before the merge at 454 m the outer lane lay 8.3 m from it and the head of the racer at y 0.532,
  outside V2 (row 14 of the evidence). A pure chord from the camera's own place: the F01 swing put the racer at x
  0.243 to 0.831 (row 13). Drawing the later state of a pair through a connector (session 6 of the task): V4
  missed by 0.054 to 0.237 m against 1/120 s, and moving the target of the lateral spring by the whole shift of
  the lane map missed by 0.0826 m at the merge of 620 m (`logs/camera_long_session7.txt`); both were replaced by
  decision 6. A cut at every route change (the camera of TD-038): excluded by MASTER 6. A pull-in of the avoidance
  that starts before an obstacle (KI-048): not needed on this course, whose deck lies beside the main route (the
  smallest free share is 1.0 in every replayed frame).
- **Consequences.** The pieces are temporary greybox (TD-011 tier A); the kit of Phase 08 replaces them and keeps
  the corridor of the camera clear (KI-048). A change of the course data changes the pieces without a pin: the
  suites compare them with the data. On a bend a hazard of the lane beside the racer can hide it for a few ticks
  (KI-051). The route display shows lines of one pixel at 1280x720. The default run carries two tests of the view
  suite and the long run the others.
- **Status.** Decided; implemented by task `03-route-visuals-camera` and repaired by `03-route-visuals-camera-fix1-1`
  (review REV-03-route-visuals-camera: the V7 hazard tables, the U05 window, twelve shots, the ramp of the marked
  drop) and `03-route-visuals-camera-fix1-2` (ISS-6 and ISS-7: the thirteen superseded capture files marked in
  `captures/SUPERSEDED.md`; this entry and KI-050 checked against the tree and the course data). Evidence:
  `development/autonomy/evidence/03-route-visuals-camera/COMMANDS.md`, `CAPTURES.md`,
  `view_probe_baseline.txt`, `logs/`, `captures/`, `comparisons/`; the repair's `COMMANDS.md`, `logs/`,
  `comparisons/`, `contact/` and `crops/` in `development/autonomy/evidence/03-route-visuals-camera-fix1-1/`; the
  `COMMANDS.md` and `logs/` of `development/autonomy/evidence/03-route-visuals-camera-fix1-2/`.
- **Links.** TD-011, TD-014, TD-038, TD-050, TD-057, TD-058, TD-060, TD-062; `docs/plans/PHASE_01.md` section 4.3;
  `docs/VISUAL_REFERENCE_MAP.md` (C08, E02); KI-048, KI-050, KI-051, KI-066, KI-067, KI-074, KI-075, KI-077, KI-079.

### TD-064 Traversal feedback: rail callouts, the rail lean and grind sparks, the draft indicator, the mapped progress of the HUD, and the FLOW effects of a racer in three multimeshes

_Appended by task `03-traversal-feedback` on 2027-01-01. Extends TD-053 and TD-054; changes no setting of the project
file and no simulation file._

- **Context.** 01 "Rail grinding and parkour": "visual lean and sparks"; 01 "HUD and audiovisual feedback": the
  GRIND callout; 01 "Slipstream / overtaking": "Rival obscuring track increases risk, not hard UI obstruction";
  08 section 5: "Event callouts near edge or flow panel"; "UI state is real: placement, route progress ... use
  authoritative events"; MASTER 14 (reduced effects); 09 (capped effects). KI-071: the draw calls of the nine
  multimeshes of the FLOW effects of a racer at their peak (R19 item 3: 287 against 285).
- **Decision.**
  1. **Rail callouts.** `HudCalloutModel` has three more kinds: GRIND from a confirmed `perfect_action` with the
     tag `rail_grind`; from one with the tag `route_transition`, RAIL TRANSFER when its id (the magnitude) is the id
     of a rail transfer of the course (`set_transfer_ids`, from `RaceCourse.rail_transfers` in
     `RaceHud.configure`) and ROUTE TRANSITION otherwise (a perfect transition of a technical connector; the two
     id spaces lie apart). They follow the rules of TD-054 item 5 (confirmed events of the local racer only; at
     most three rows above the FLOW panel) but for its rule of the FLOW, which this item narrows for every kind
     (task `03-traversal-feedback-fix1-1`, ISSUE-1 of REV-03-traversal-feedback): **a callout shows the FLOW of its
     own grant.** At a rail transfer the grind of the rail left (10) and the transfer (20) are paid in one tick as
     two reward groups; the sum of the tick on its first callout showed GRIND +30 FLOW over a bare RAIL TRANSFER.
     Every accepted grant of a racer appends its reward key to `FlowComponent.ledger_keys` and publishes one
     `flow_granted`, in the order of payment (the economy lists one GRANTED change per key; the race publishes the
     changes of a racer in the order listed, its draft point after them), so the k-th `flow_granted` of the racer
     in a race pays the k-th key of its ledger, and the key holds the id and the action of the grant
     (`SkillActionId`). The model keeps the `flow_granted` events and the callout events of the local racer until
     `update` takes the state copy after their ticks (`RaceHud.show_state`, in the frame of the events and before
     `advance`, so a callout appears in the same frame as before): each callout takes the FLOW of the grant of its
     tick whose key has its id and the action of its kind (`HudCalloutModel.action_code_of`); GOLD STEP, whose event
     carries the charge and not the id, takes the Powerstep grant that is as many before it in its tick as its
     `powerstep_qualified` is among those of the tick. A callout whose own grant paid 0 (a Gold Step that shared the
     reward group of a perfect dodge, a full meter) shows its label alone. A grant of another action (a draft point,
     a cashout, a token, a Powerstep below GOLD STEP) is never added to a callout. If the new keys of the ledger are
     not exactly the grants taken (a grant never published, a restored state), the callouts of that state show
     their labels alone: no amount that the state cannot prove. Each has its own
     label and its own shape, a style of the theme: GRIND a rounded purple bar that climbs, RAIL TRANSFER two
     purple rails side by side, ROUTE TRANSITION a cyan corner that turns. Purple is the RAIL GRIND heading of pitch
     page 7; the athlete colour is not used.
  2. **Rail lean** (`RacerLean`, scripts/racers): a roll of the placeholder model about the forward axis at the
     feet, drawn over the clip that `RacerClipSelector` chooses (no new animation asset). Target while grinding:
     10 degrees to one side (left on a rail of an even id, right on an odd one) with a sway of 4 degrees per 9 m;
     16 degrees into the move while a rail transfer moves the racer across; 0 off a rail. The drawn roll eases to
     the target with a time constant of 0.12 s of drawn race time (it never passes the target) and is clamped to
     16 degrees, its cap. A drawn moment before the last one (a new race, a replay) starts it upright.
  3. **Grind sparks.** A pool of its own in `RacerEffectsModel`: while the racer grinds (confirmed motion mode
     `GRINDING`), 40 per second leave the shoes on the rail, at most 16 alive (4 with reduced effects), a pink star
     each (two thin crossed bars, a shape apart from the cube, prism and diamond of the tiers), living and falling
     as the sparks of the tiers. Drawn time and seeded births as TD-053 item 3. Their tunables are script defaults
     of `RacerEffectsConfig` (no data file sets them).
  4. **Draft indicator** (`HudDraftIndicator`, scripts/ui): a small plate with a slanted cyan mark and the label
     DRAFT at the bottom edge, `space_m` to the right of the FLOW panel, outside the centre corridor; shown from a
     confirmed `draft_started` of the local racer (the delay is over; the draft earns) to its `draft_ended` (the
     encounter at its cap, the rival out of range, another route or level, a wall, the finish), never with reduced
     effects; no animation and no flash. Its visibility is assigned only when it changes. A draft point shows no
     callout: the plate names the source of the FLOW that moves the meter.
  5. **Progress binding.** The progress bar of the HUD shows `HudFormat.mapped_share`: the shared mapped progress
     of the racer (`RacerState.mapped_progress`, TD-057) over `finish_s`. The route graph keeps it equal on both
     sides of every connector, so it runs on through a fork or a merge without a jump. On a course of one
     route it equals the stage share of TD-040 (`HudFormat.course_progress`). The branch-aware graphic of the bar
     is Phase 09.
  6. **F5 read-out.** `SkillReadout` prints the grind (mode, rail and entry tick, transfer, undecided exit and route
     transition, last take-off) and the draft (verdict, ticks in range against the delay, whether it accrues now,
     the part of the next point, the encounter against its cap, the ticks outside against the renewal time, the
     points of the race).
  7. **Three multimeshes per racer** (KI-071). `RacerEffects.layout`: `PER_SHAPE` (the nine multimeshes of TD-053,
     the default, which the benchmark harness of scripts/benchmark reads by node name) or `MERGED`, which the race
     screen uses: "Sparks" (the sparks of the three tiers, then the grind sparks), "Pips" (the lit and the unlit
     pips) and "Streaks" (the trail streaks, then the Overdrive bands over them, the order in which the renderer
     drew the two multimeshes of `PER_SHAPE`). One mesh holds every shape of a multimesh, each vertex carrying the
     index of its shape in UV2.x; a spark instance carries the index of its shape in the alpha of its colour (steps
     of 0.25), a pip instance in the red channel of its custom data, and the merged shaders
     (`assets/effects/racer_effect_spark_merged.gdshader`, `racer_effect_pip_merged.gdshader`) draw the vertices
     of the other shapes as one point. Instances made are the sums of the caps; `get_drawn_count` answers the nine
     part names in both layouts.
- **Alternatives.** A new lean clip: excluded by the task (existing clips only) and by the rig of Phase 07. One
  callout for a transfer and a transition: rejected, each needs its own label and shape. A draft callout per point:
  rejected (08: short, clear queue; a draft pays a point every third of a second). Keeping the stage share for the
  bar: not taken, the mapped progress is the one value that the route graph keeps equal across connectors, which
  the task asks for. A `MultiMesh` per colour instead of per shape: as many draw calls as today.
  Switching the benchmark harness to `MERGED` in this task: outside its scope (scripts/benchmark). For the FLOW of
  a callout (item 1): the grants of a tick in their order, one to each callout event in its order (first in, first
  out), rejected as not exact: the validator pays a perfect dodge, slide or Powerstep before the launch and the
  rails of the tick are judged, but its `perfect_action` is published after theirs (`RaceSimulation.step`), and a
  `flow_only` cashout is paid before the movement. The records of the skill log: not part of the state copy that
  the HUD takes; the ledger of the copy holds the same keys in the order of payment.
- **Consequences.** The benchmark harness still measures the nine multimeshes until it moves to `MERGED` (KI-071).
  `PER_SHAPE` draws no grind sparks. The Phase 02 effect states are drawn pixel-identically in both layouts.
- **Status.** Implemented by task `03-traversal-feedback`: `tests/ui/test_flow_hud.gd` (the three callouts: only for
  confirmed grants of the local racer, own labels and shapes, outside the centre corridor and inside the margin at
  1920x1080, 1280x720 and 2560x1080), `tests/ui/test_traversal_hud.gd` (the draft indicator exactly while a draft
  accrues and off with reduced effects, its layout at three sizes; the mapped progress equal on both sides of every
  connector of the Phase 03 course and never jumping through its merges), `tests/racers/test_traversal_effects.gd`
  (the lean and the grind sparks at or below their caps; with `--long` the technical race of the Phase 03 course,
  3387 frames: roll at most 14.2 degrees, grind sparks at most 13 of 16), `tests/racers/test_racer_effects.gd` (a
  `PER_SHAPE` twin and a `MERGED` node fed the same 320 frames draw the same count of every part in every frame, the
  buffers equal float for float), `tests/debug/test_state_readout.gd` (the read-out lines). Pictures of the four
  Phase 02 effect states: 0 of 921,600 pixels differ between the layouts and against the committed pictures of
  `02-phase02-performance-fix1-2`. Editor-binary smoke run of the stress corridor (not a gate): the effects drew
  18.16 draw calls on average before and 12.00 after. Evidence: `development/autonomy/evidence/03-traversal-feedback/`
  (`COMMANDS.md`, `CAPTURES.md`, `draw_calls_smoke.txt`, `captures/`, `comparisons/`). The FLOW of the own grant
  (item 1) by task `03-traversal-feedback-fix1-1`: `tests/ui/test_flow_hud.gd` (one tick of several grants: GRIND
  +10 and RAIL TRANSFER +20 at a rail transfer; a draft point never on PERFECT DODGE +15; a shared Gold Step alone;
  a dodge paid before a grind; a cashout; two qualified transitions; a key missing from the ledger; and in the
  scripted greybox race every callout against the granted record of its key), `tests/racers/test_traversal_effects.gd`
  (with `--long`, every rail callout of the technical race against the granted record of its key, GRIND +10 FLOW and
  RAIL TRANSFER +20 FLOW in the tick of the rail transfer). Evidence:
  `development/autonomy/evidence/03-traversal-feedback-fix1-1/COMMANDS.md`; the rail-transfer pictures retaken.
- **Links.** TD-040, TD-053, TD-054, TD-057, TD-058, TD-059, TD-063; 01; 08 section 5; MASTER 14; 09; KI-071, KI-075,
  KI-076.

### TD-065 Traversal cues: grind start, a bounded grind loop, rail transfer, route transition and a quiet draft start

_Appended by task `03-traversal-audio-cues` on 2027-01-01. Extends TD-056; changes no public interface, no simulation
file, no budget and no setting of the project file._

- **Context.** 01 "HUD and audiovisual feedback" and "Rail grinding and parkour"; MASTER section 10 ("distinct audio
  for perfect actions") and 13 (event-driven sounds that never set the timing of an input; hazard sounds first). The
  rail events of TD-058 (`grind_started`, `grind_ended`, `transfer_started`, `perfect_action` with the tags
  `rail_grind` and `route_transition`) and the draft events of TD-059 (`draft_started`, `draft_ended`) had no cue
  (KI-075 item 4, KI-076 item 1). No sound may be recorded or downloaded (risk P9).
- **Decision.**
  1. *Five more recipes, same synthesis.* `grind_start`, `grind_loop`, `rail_transfer`, `route_transition` and
     `draft_start` are `AudioCue` data in `resources/audio/feedback_cues.tres`, appended after the 14 cues of
     TD-056 (`AudioCueSet.REQUIRED_CUES`), made at run time by `AudioCueSynth` like them. The bank holds 23 streams;
     the 18 streams of TD-056 keep their bytes (the digest of their hashes stays
     `f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a`), because a one-shot cue with a tremolo depth
     of 0 takes the path of TD-056 unchanged. The bank of 23 streams took 114 to 159 ms in the two builds of
     `tests/audio/cue_report.gd` on the reference PC.
  2. *A loop cue.* `AudioCue.loop` marks the one cue that repeats (`AudioCueSet.problems` allows it for `grind_loop`
     only): one note of `note_seconds` without attack, decay or fade, in which every harmonic and the tremolo make a
     whole number of cycles (each frequency moved to the nearest such one) and the seeded noise is periodic (one
     segment of raw noise through the filter twice, the second pass kept), so the stream repeats
     (`AudioStreamWAV.LOOP_FORWARD`, the whole segment) without a seam. A loop has one note, no glide and a hold of
     more than 0 and at most `AudioCue.HOLD_SECONDS_MAX` (2 s); only a loop has a hold.
  3. *Which cue answers what* (`AudioCueRouter`; confirmed events of the local racer of the race only, as TD-056
     item 2): `grind_start` and the start of the loop at `grind_started` with the tag `jump` or `route`; at
     `grind_started` with the tag `transfer` no one-shot, and the loop goes on (it starts only if none plays);
     `rail_transfer` at `perfect_action` with the tag `route_transition` whose id (the magnitude) is a rail transfer
     that the local racer started in this race (`transfer_started`); `route_transition` at the same tag with any
     other id (a technical connector); `draft_start` at `draft_started`. A `perfect_action` with the tag
     `rail_grind` plays no cue (the task names none; the combo cue of TD-056 may still play for its step). A refused
     grant publishes no event and a repeated id is dropped, as in TD-056; a rival's `transfer_started` is not noted.
  4. *The loop is bounded.* At most one voice plays it. It stops at `grind_ended` with the tag `completed`, `hop`,
     `minor` or `major` (not `transfer`), at `fell`, `hit` and `finished` of the local racer, at `race_ended` of the
     race, at a state copy that shows the local racer out of the mode `GRINDING`, and at `begin_race`. A state copy
     that shows it grinding renews its hold; without a renewal the pool frees its voice when the hold runs out and
     `AudioManager.advance` stops the player. A stopped loop plays again only from the next `grind_started`; a state
     copy never starts one.
  5. *Pool, priority, no ducking.* The five cues are SKILL. A hit (HAZARD) takes the voice of any of them in a full
     pool, the loop's included (the loop is then over), and no traversal cue takes the voice of a hit or of a
     readiness chime. Nothing is ducked (TD-056 item 3).
  6. *Layers.* As TD-056 item 5: `scripts/audio` reads events and state copies and writes no simulation state (R6).
  7. *Plan values* (the pack names the effects, not numbers; `tests/data/test_traversal_cue_defaults.gd` compares
     the data file with this table). "Played peak" is the peak of the samples in dBFS plus `volume_db`:

     | Value | Plan value | Why |
     |---|---|---|
     | `grind_loop`: `loop` | true | The one cue that lasts as long as its fact |
     | `grind_loop`: `hold_seconds` | 0.5 | 30 frames at 60 FPS: each state copy renews it, so a lost end event leaves the loop at most 0.5 s; a frame longer than that ends it |
     | `grind_loop`: `tremolo_hz` | 25 | A rattle of the shoes on the rail, far below the pitch of the loop |
     | `grind_loop`: `tremolo_depth` | 0.35 | The rattle is heard without gaps in the bed |
     | `grind_loop`: played peak | at least 6 dB below the quietest played peak of the other one-shot cues | A bed under the cues, never over a perfect action |
     | `draft_start`: played peak | at least 6 dB below the quietest played peak of the other one-shot cues | The task asks for a quiet draft start |
     | priorities of the five cues | SKILL | Hazard sounds first (MASTER section 13) |

     The recipes of the five cues (notes, harmonics, envelopes, noise) are sound design of the task, checked for
     their limits by `AudioCue.problems`, not pinned.
- **Alternatives.** Recorded or downloaded samples: forbidden (risk P9). A grind loop made of repeated one-shot cues:
  a gap or a click at every repeat and a new voice each time. A loop that only events stop: a lost or reordered
  event would leave it playing; the hold bounds it. A cue for the rail grind grant: not named by the task; the grind
  start already marks the rail. Telling a rail transfer from a technical connector by the ids of the course (as the
  HUD does, TD-064 item 1): `AudioManager.begin_race` has no course and its interface is unchanged; the
  `transfer_started` of the same racer names the same id.
- **Consequences.** While the local racer grinds one of the 8 voices holds the loop. A frame longer than 0.5 s (a
  hitch) ends the loop until the next `grind_started`. What a person hears is unverified (KI-007); the open points
  are KI-081.
- **Status.** Implemented and tested: `tests/audio/test_traversal_cues.gd` (data and synthesis, the 18 streams of
  TD-056 unchanged to the byte; event fixtures for each cue and for rivals, other races, predictions and repeated
  ids; every end of the loop; the cap and a hit in a pool of traversal cues; a refused and a duplicate transfer grant
  of a real race; a scripted race of two racers with a grind, a transfer, a draft and a hop whose state hashes with
  audio equal those without it in every tick), `tests/audio/test_audio_cues.gd` (the loop mode of every stream),
  `tests/data/test_traversal_cue_defaults.gd` (item 7). Evidence:
  `development/autonomy/evidence/03-traversal-audio-cues/` (`COMMANDS.md`, `CUES.md`).
- **Links.** TD-056, TD-058, TD-059, TD-064; 01; MASTER sections 10 and 13; `docs/FLOW_SYSTEM.md` section 23;
  `docs/ASSET_LICENSES.md`; KI-007, KI-075, KI-076, KI-081.

## 3. Technical approach per phase, mapped to the gates of 05

The gate text is quoted from `05_IMPLEMENTATION_PHASES.md`. Every phase also carries the performance regression
gate of 09 and the independent review of 13. Approaches for phases 01 to 10 are outlines: each phase has its own
plan task, which details and may refine them inside these decisions.

| Phase | Gate (05) | Technical approach | Evidence the gate needs |
|---|---|---|---|
| 00 Repository audit | "Existing project preserved; executable baseline or new clean project; assumptions recorded; repeatable benchmark plan and profiling setup." | Audit and reference map (done). This plan. Then: test harness, boot scene and the two additions TD-010 and TD-012; the benchmark harness on a layered greybox corridor; the renderer comparison by TD-017; measured provisional budgets and the first report, with an exported build (TD-020) | Empty diff of the original files against `d8ccdcf` except recorded additions; import, test and boot logs; registers; benchmark result files; `docs/RENDERER_DECISION.md`, `docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md` |
| 01 Runner fundamentals | "10 consecutive clean finishes; responsive input; stable view and recoveries; baseline frame-time and stress-scene report." | Simulation core by TD-001 to TD-005 on one hand-authored greybox course: tick driver, `InputFrame`, lane change, jump, slide, buffers, swept collision, the three recoveries, finish gate. Input map added to `project.godot`, with race and menu input kept apart (KI-017). Placeholder racer on a temporary rig through TD-019; follow camera with the starting values of MASTER 6; interpolation. HUD shell on the theme skeleton with real rank, speed and time. The corridor grows into the representative stress scene with fake skyline and crowd tiers. Confirmation of the tick rate (TD-002) and of TD-004 | Ten finishes from recorded input scripts, repeated with identical state hashes; measured input-to-response delay; camera and recovery captures; benchmark report on editor runtime and exported build |
| 02 Skill and FLOW | "Empty weaving and repeated action spam award zero; skilled baseline run beats safe run; collision recovery works." | `SkillOpportunity` data on the course; a validator that derives the last safe initiation from speed, lane-change time, jump and slide envelope and hazard motion in track-local space and pays only after clearance; one FLOW meter with combo tiers, reward groups and caps; Powerstep chain; boost and Overdrive with the strongest-multiplier rule and the speed cap; first feedback (callouts, sparks, sounds) and the FLOW panel | Tests for every acceptance item of 01 (zero for empty weaving and spam, no duplicate after respawn or resend); scripted safe and skilled runs on one seed with the time difference in `docs/BALANCE_NOTES.md` |
| 03 Advanced traversal | "Safe baseline and technical route finish; no checkpoint skip or impossible input." | Route graph with branches as separate routes and connectors; rails with entry tolerance and transfers; slipstream from track-local positions with route compatibility; 5 to 8 authored greybox segments as `TrackSegmentDefinition` data with checkpoint gates across all branches; first reachability checker | Scripted runs on the safe and the technical route; tests for checkpoint order, rail rules and slipstream limits |
| 04 Procedural circuit | "Reproduce identical layouts and verify many seeds at base/max speed; failing seeds tracked." | Seeded generator (TD-003) that emits a versioned, hashed manifest; rejection sampling with bounded retries and a known safe fallback course; validation by running the real simulation with a baseline bot at base speed and at the speed cap, headless and faster than real time (TD-004); hazard schedules as functions of the race tick; per-racer pickup and opportunity ids; a seed-sweep tool with a failing-seed list | Equal manifest hashes for equal seeds across runs; sweep results with the tested seed count and the failing seeds |
| 05 Multiplayer racing | "2–4 local instances finish same race consistently; network tests; actual Steam verification separate." | Host-owned match state machine of 04 with ids, phase epoch and tick deadlines; versioned messages; input stream with redundancy; snapshots; prediction and bounded replay; remote interpolation; start on a shared future tick; roster and athlete reservation; disconnect handling in every phase. Tests on the loopback transport at 0, 50, 100 and 150 ms with loss and jitter; then `EnetTransport` and launch scripts for 2 to 4 instances (KI-024). Steam adapter stays a seam (TD-006) | Network test logs with correction counts; logs of local instances finishing the same race with the same result; Steam reported as BLOCKED, never as verified |
| 06 Grand Rush + modules | "Entire first-to-10 championship, deterministic scoring and offers, no winner upgrade, no final draft, rematch reset." | Championship rules as simulation-layer logic (points, target, tie rules, DNF ranking); offer generator on its own seeded stream with rarity weights and re-normalisation; cards as typed resources composed from effect resources, derived stats recomputed from baseline; one active slot; draft timer in ticks with idempotent confirmation; first 12 to 15 cards, then 25 or more, each with a test fixture | Headless whole-championship runs with bots; tests for scoring, offers, reset and every card alone and at its stack limit |
| 07 Athletes and AI | "Solo and 1–4 human combinations finish championships fairly. Use the approved C streetwear direction; compare front/rear/action views to pitch pages 1 and 4." | Scripted Blender pipeline of `docs/ART_ASSET_PLAN.md` (TD-019): shared rig and animation set, four athletes, boots; animation driven by simulation state and never the reverse; athlete selection. AI produces `InputFrame`s through the same interface, plans on the simulation itself, and differs by reaction delay, error and route choice only; draft evaluation; takeover of a disconnected racer | Championship runs for solo and for 1 to 4 humans (scripted); captures A01 to A06 with side-by-side comparisons; fresh visual review |
| 08 Metro Madness production | "Original cohesive circuit faithful to pitch pages 5–8, readable hazards, validated layouts, captured actual in-engine race; both visual and performance gates pass or blockers reported." | Environment kit in tiers (TD-011): track, facade, skyline, lighting, crowd, sponsor assets; 25 to 30 segments; residency strategy chosen by measurement; a benchmark after each content batch, with no next batch while a regression breaches a budget | Captures E01 to E05, C04 and C08 with comparisons; seed validation on the final segment set; benchmark reports on exported builds |
| 09 Broadcast presentation | "Entire launch-to-rematch flow; screenshot comparison against pitch pages 3–12 and actual data-bound UI; commentary reacts correctly without repeats, false calls or audio masking; mute works." | The screens of 08 section 4 on the theme (TD-009) inside the application shell (TD-008); `BroadcastDirector` and `CommentaryScheduler` consuming confirmed `RaceEvent`s with priorities, cooldowns and stale-event cancellation; captions first, with the missing-audio fallback; audio buses | Captures C01 to C18 with state variants, and the sampled sequences V01 and V02; scripted event fixtures (07 "Broadcast acceptance"); a whole launch-to-rematch run |
| 10 Polish and delivery | "Full regression, playable packaged local build, Steam status stated accurately; test reports and known issues delivered." | Audio and music by script; accessibility settings; tutorial course; settings saved with `ConfigFile`; exported builds through the wrappers; final performance regression; balance runs of 06; credits generated from the licence register; final report | Capture C19 (tutorial with a contextual prompt); full test and capture regression; exported build run log; final documents with unverified items listed |

## 4. Test strategy

**Entry point and check.** `tests/run_all.gd` runs every suite `tests/<area>/test_*.gd` headless. The supervisor's
check passes only on exit code 0 with no `SCRIPT ERROR:` or `Parse Error:` text (TD-013).

| Family | What it proves | How | From phase |
|---|---|---|---|
| Project preservation | The ten original settings, the decided additions (TD-010, TD-012, TD-021) and the hashes of the original files | Reads `ProjectSettings` and file hashes (`FileAccess.get_sha256`) | 00 |
| Script hygiene | Every game script compiles under the typed policy; no forbidden `@warning_ignore` | Loads every script under the game folders; text scan | 00 (first game scripts) |
| Architecture | The layer rules of `docs/ARCHITECTURE.md` section 3 | Text scan of the simulation folders for forbidden identifiers; tier checks of segment scenes | 01 |
| Simulation unit tests | Movement, collision sweeps, timers, FLOW arithmetic, scoring, offers | Direct calls and direct tick stepping on small hand-built courses | 01 |
| Determinism | Same seed and inputs give the same state hash; golden generator values | Runs each scenario twice in one process and compares; pinned hashes for recorded input scripts | 01 |
| Scenario tests | The acceptance lists of 01 to 04, 06 and 07 (safe, perfect and late action at base and maximum speed; exploit guards; checkpoint rules; championship flow; commentary fixtures) | Tick-indexed input scripts and event fixtures | 02 |
| Data validation | Every resource loads; tunables are in range; defaults equal the pack's starting values; segment connectors and ids are consistent | Loads `resources/` and compares with cited tables | 01 |
| Seed sweeps | Generated courses are valid at base and maximum speed | Bounded sample in the default run; large sweep behind an argument, stored as evidence | 04 |
| Network tests | Prediction, reconciliation, idempotent requests, stale and forged messages, disconnects | Host and clients in one process on the loopback transport with simulated delay, loss and jitter | 05 |
| Instance tests | Real sockets and separate processes | Launch scripts inside the wrapper rules (KI-024); logs compared | 05 |
| Scene smoke tests | Scenes instantiate and bind to view models without errors | Headless instantiation; no rendering is claimed | 01 |
| Rendered evidence | Layout, look and motion | Capture fixtures through `tools/dev/capture` (TD-014); judged by a reviewer who opens the images | 01 |
| Performance | Frame-time distributions against budgets | Benchmark harness, editor runtime and exported build (TD-020); never headless | 00 |

Rules that hold for all families: no dependence on wall-clock time or frame rate; every random source seeded
(TD-003); a per-test timeout; no real benchmark duration inside `tests/run_all.gd`; a test that cannot run on this
machine is reported as not run, never as passed.

**Not testable in the mission** (reported as unverified): how movement feels to a person, how audio sounds, play
with a physical controller, lower-spec and midrange hardware, real Steam sessions, human balance judgement
(KI-003 to KI-008).

## 5. Risk register

Risks of the autonomous set-up and of Phase 00 are in plan section 8 and audit section 10; they are not repeated.

| ID | Risk | Effect | Mitigation | Where handled |
|---|---|---|---|---|
| TR-01 | The project-owned movement and collision code (TD-004) has edge-case defects (tunnelling, wrong clearance, bad recovery) | Unfair hits or exploits | Swept tests by construction; hand-computed cases at base and maximum speed; proxy-against-mesh test; seed sweeps with a bot; debug collision display | Phases 01 to 04 |
| TR-02 | Simulation runs are not reproducible on one machine (A-022) | Client replay after a correction, golden tests and reconciliation tests become unreliable | Scalar arithmetic only; fixed iteration order; no time, node or unseeded random access in the simulation (architecture test); determinism suite from the first step function | Phase 01 |
| TR-03 | GDScript is too slow for four racers plus AI look-ahead plus client replay inside the frame budget (A-024) | Frame-time spikes on the frames that carry ticks | Measure in Phase 01; cap ticks per frame and the replay window; spread AI planning over ticks; simplify before content grows. No other language is available (A-002) | Phase 01, 05, 07 |
| TR-04 | 60 ticks per second feels late at 120 FPS, or the tick rounding distorts timing windows (A-025) | Input response below the "responsive input" gate | Phase 01 measurement with 120 as the prepared alternative; the rate is data (TD-002) | Phase 01 |
| TR-05 | The loopback transport hides problems of real sockets (A-007) | Late surprises in Phase 05 | One early real ENet loopback test in the Phase 05 plan; instance tests for the gate (KI-024) | Phase 05 |
| TR-06 | No Steam binding (A-008) | The Steam adapter and lobby cannot be built or verified | Seam only (TD-006); the slice is labelled local-playtest-ready; nothing is claimed | Phase 05, 10 |
| TR-07 | Scripted authoring does not reach the approved look (A-028) | Visual gates of phases 07 to 09 stay open | Small steps with captures and comparisons; placeholders stay and gates are not labelled passed (08 section 7); no criterion is lowered | Phases 07 to 09 |
| TR-08 | The editor import path fails for scripted `.glb` files (A-027) | The athlete pipeline is blocked | Exercise it with the temporary rig of Phase 01 (TD-019); the run-time glTF load is the proven fallback path to investigate | Phase 01. **Settled by A-050 and TD-039** (task `01-placeholder-racer-rig`, 2026-12-24): the editor import works and the run-time load was not needed; what it did not exercise is KI-055 |
| TR-09 | Performance numbers come from a GPU far above midrange (TD-015) | Budgets that are too generous for typical hardware | Density sweeps, stated reserve, render-scale proxy, conservative CPU; lower-spec stays unverified | Every performance gate |
| TR-10 | Exported builds behave differently from the editor runtime, or cannot write results where workers can read them | Missing exported-build evidence | TD-020; first export in Phase 00 | Task `00-performance-baseline` |
| TR-11 | Shader or pipeline compilation, or first-use loading, stalls a race | Hitches above 33 ms | Residency and warm-up (TD-011); cold runs measured separately; pipeline-compilation counts recorded | Phases 01, 08 |
| TR-12 | The stricter typing setting (TD-012) or a later engine behaviour breaks a script that tests never load | An error first seen late | The hygiene suite loads every game script on every run | Phase 00 onward |
| TR-13 | The mission ends (2027-01-03) before all phases are done | An incomplete slice | Phases in dependency order with a runnable state after each task; every gate honest about what is unverified; no scope or quality cut to finish sooner (D-016) | Whole mission |
| TR-14 | The base-resolution change (TD-010) makes text too small at 1280x720 | Unreadable HUD at 720p | Captures at 1280x720 for every screen (08 section 3); type scale in the theme | Phases 01, 09 |
| TR-15 | Jump and menu keys collide (Space is bound to built-in UI actions, KI-017) | Menus react to race input | Separate input contexts owned by the input module; tests with injected events | Phases 01, 09 |
| TR-16 | Captures and benchmarks need an unlocked desktop (A-011) | Visual and performance evidence stops | Tasks report a hardware blocker and never substitute headless output; independent work continues | Every phase |

## 6. External prerequisites

None of these can be resolved by a worker. Each is reported as it is and never counted as done. What continues
without each of them is in `docs/DEVELOPMENT_ROADMAP.md` section 4.

| Item | Status on 2026-12-22 | Needed for | Reference |
|---|---|---|---|
| Steam binding matching the pinned engine, application set-up and test accounts | BLOCKED: no binding installed | Steam adapter, friends and invite lobby, any "Steam-verified" label | KI-005; audit O-8 |
| Export templates and a way to start an exported build | Installed (D-022). Since 2026-12-23 one export with the engine export command and 36 starts of the exported build through `tools/dev/run_build` are on record (A-042, which supersedes A-012); the wrapper `tools/dev/export` has not yet been run by a worker (KI-030) | Exported-build benchmarks of every gate; packaged build of Phase 10 | D-022; A-042; TD-027; KI-001 and KI-002 (resolved); KI-026, KI-030 |
| Lower-spec machine and a representative midrange PC; the owner's agreement of both targets | BLOCKED: one machine; targets named by D-025 as a delegated assumption, agreement open | The 60 FPS lower-spec target; any claim beyond the reference PC | KI-003, KI-004; D-025; TD-015 |
| Licensed fonts | BLOCKED: no font file in the repository | The display typeface of the pitch pages | KI-008; art plan section 8.2 |
| Recorded voices (commentary, character reactions) and licensed music | BLOCKED | The final voice library; licensed tracks | KI-008; art plan section 10 |
| Human playtests, a listener, physical controllers | BLOCKED | Feel, fun, audio judgement, controller handling (06) | KI-007 |
| Platform GPU and CPU profilers, the interactive profiler | BLOCKED | Per-pass and per-thread profiles beyond the harness | KI-006 |
| An unlocked desktop session | Works when unlocked (A-011) | Every capture and benchmark | KI-022 |
| Owner decisions: large-file strategy, licence file, origin of the reference images, studio identity, trademark check of invented names | OPEN | Phases 07 to 10 | KI-009, KI-020, KI-021; audit O-1 to O-3, O-9, O-11, O-12; art plan section 11 |
