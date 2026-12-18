# Phase 00 plan: Repository audit

_Planning task `PLAN-00`. Written 2026-12-18 by `claude-fable-5-2` (effort max) planning sessions at repository HEAD
`6d8731e` on `dev/fourward-autonomy`. Session 1 gathered the facts and wrote the plan; session 2 re-verified the
command forms used in the acceptance criteria and refined sections 4 and 7; session 3 re-read the supervisor's plan
validation and the cited specification sections and finalised the task definitions. Phase 00-A (supervisor and
backup) is complete and is not touched by this plan._

## 1. Deliverable and gate

**Deliverable** (`05_IMPLEMENTATION_PHASES.md`): inspect installed engine, dependencies, existing work, input map,
version control and licensing; create technical plan and docs, select reference hardware/renderer, record baseline and
performance budgets.

**Gate `GATE-00`** (criteria as stored in the task ledger; referred to below as G1–G8):

| ID | Criterion |
|---|---|
| G1 | Existing project preserved (original `project.godot` settings, icon and files intact unless a recorded decision changes them) |
| G2 | Executable baseline: the project imports and a minimal main scene runs headless and rendered without errors |
| G3 | Assumptions and decisions recorded in docs (technical plan, architecture overview, renderer choice with justification) |
| G4 | Repeatable benchmark plan and profiling setup exist: a benchmark/stress scene plus script producing the 09 metrics, with `docs/PERFORMANCE_BUDGETS.md` and a first `docs/PERFORMANCE_REPORT.md` entry from real measurements on the reference PC |
| G5 | All phase tasks PASSED with independent review; no open critical or major issue for this phase |
| G6 | Godot import and automated tests pass on the gate snapshot (exact commands and output recorded) |
| G7 | Performance measured for this phase and recorded in `docs/PERFORMANCE_REPORT.md` against `docs/PERFORMANCE_BUDGETS.md`; no unresolved regression and no relaxed budget |
| G8 | `docs/DEVELOPMENT_STATUS.md` is accurate; no unverified claims; no future-backlog scope, extra maps or modes |
| EXT1 | Lower-spec reference hardware measurement (external: no second machine is available unattended) |

Further Phase 00 duties taken from the pack and covered by this plan:

- `MASTER_PROMPT.md` §2: technical plan, architecture decisions, asset inventory, test strategy, status ledger; map
  the existing project to the phase gates before changing it; determine Steam integration and local transport from
  what is actually installed, without inventing APIs.
- `MASTER_PROMPT.md` §16: the required living documents (each is created here or assigned to an owning phase).
- `08_APPROVED_ART_AND_UI.md` §7: "Phase 00: review the complete PDF and scene crops; document a
  reference-to-scene mapping and art asset plan."
- `09_PERFORMANCE_AND_ENVIRONMENT.md`: record the exact reference PC and test method, compare compatible renderers on
  a representative stress scene, begin the benchmark and gate process, set measured (not arbitrary) budgets.
- `13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md` §3: establish comparison setups early.

## 2. Verified starting state

Everything in this section was checked by command in the planning sessions. Raw outputs and the probe scripts are in
`development/autonomy/evidence/PLAN-00/` (see `COMMANDS.md` there).

### 2.1 Repository

- Game content is the original project only, created in commit `d8ccdcf` ("first commit"): `project.godot`,
  `icon.svg`, `icon.svg.import`, `new_script.gd` (an unreferenced editor template stub), `new_script.gd.uid`,
  `.editorconfig`, `.gitignore`, `.gitattributes`. Of these, only `.gitignore` and `.gitattributes` have changed
  since (setup session, decision D-017): `git diff --stat d8ccdcf HEAD -- <those files>`.
- The setup session added `README.md`, `CLAUDE.md`, `docs/DEVELOPMENT_STATUS.md`, `tools/`, `development/autonomy/`
  and the design pack. Tracked files outside the pack, `tools/` and `development/` are exactly eleven: the eight
  above plus those three documents (`git ls-files -s -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"`).
- `project.godot` has ten settings: `application/config/name="Fourward"`,
  `application/config/features=PackedStringArray("4.8", "Forward Plus")`, `application/config/icon="res://icon.svg"`,
  `display/window/stretch/mode="canvas_items"`, `display/window/stretch/aspect="expand"`,
  `gui/common/auto_focus_strategy=1`, `input_devices/joypads/ignore_joypad_on_unfocused_application=true`,
  `physics/3d/physics_engine="Jolt Physics"`, `rendering/rendering_device/driver.windows="d3d12"`,
  `rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true`. There is **no main scene, no `[input]`
  section, no autoloads and no window size setting** (the 2D canvas base is the engine default: a 1920×1080 window
  reports a 1152×648 visible rectangle).
- There is no `tests/`, `scenes/`, `scripts/`, `resources/`, `assets/` or `addons/` folder. `docs/` holds only
  `DEVELOPMENT_STATUS.md` and this plan.
- `tools/dev/import` exits 0 with no errors and does not dirty the working tree. `tools/dev/run_tests` prints
  `tests/run_all.gd not present` and exits 0.

### 2.2 Engine and tools

| Item | Verified value | Command |
|---|---|---|
| Godot | `4.8.stable.steam.6b1d9928d`; editor build (`OS.is_debug_build()` is true, features `editor` and `debug`) | `tools/dev/godot --version`, probe |
| Blender | `5.3.0` (hash `02f0899d78e3`) | `tools/dev/blender --version` |
| ffmpeg | `9.0-full_build-www.gyan.dev` | `tools/dev/ffmpeg -version` |
| Engine API reference | Dumped to `.godot/engine_docs/doc/classes/<Class>.xml` (signatures only; descriptions are empty) | `tools/dev/godot_docs` |
| Command-line flags | `--resolution`, `--disable-vsync`, `--max-fps`, `--fixed-fps`, `--rendering-method`, `--rendering-driver`, `--clear-shader-cache`, `--quit-after`, `--scene`, `--log-file`, `--check-only`, `--gpu-profile`, `--export-release`, `--export-debug`, `--export-pack` all exist in this build | `tools/dev/godot --help` |

Git, Python and Claude Code versions were recorded by the Phase 00-A setup session (`docs/DEVELOPMENT_STATUS.md`).
Workers cannot re-run those version commands or query the remote (`git remote` is denied), so those facts stay
"inherited, not re-verified".

### 2.3 Reference PC as reported by the engine

| Item | Value |
|---|---|
| CPU | `Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`, 12 logical cores |
| RAM | 34,289,475,584 bytes physical (32 GB class) |
| GPU | `NVIDIA GeForce RTX 3080 Ti`, driver `32.0.16.2147` (NVIDIA 621.47) |
| OS | Windows 10, version `10.0.19045` |
| Displays | 2 screens; the one used is 2560×1440 at 165.08 Hz, scale 1.0 |

### 2.4 Rendered runs, renderers and metric APIs

- **Rendered runs work from a supervisor worker session** (checked in both planning sessions on 2026-12-18 with the
  desktop unlocked). A 1920×1080 window opens on the 2560×1440 display, the root viewport is exactly 1920×1080,
  VSync can be disabled, and viewport read-back produced correct 1920×1080 PNGs
  (`probe_rendered_d3d12_forward_plus_windowed.png`, `probe_scene_1080p.png`, both opened and inspected).
- **Scene targets work through both wrappers**, not only `-s` scripts:
  `tools/dev/godot --headless res://<scene>.tscn -- <user args>` and
  `tools/dev/capture res://<scene>.tscn --resolution 1920x1080 -- <user args>` both exit 0. Their output is the
  engine banner plus the scene's own prints, with no `ERROR:` or `WARNING:` lines, so "no error lines" is an
  achievable acceptance criterion. User arguments after `--` reach `OS.get_cmdline_user_args()`.
- All four renderer/driver combinations start with command-line overrides only, with no change to `project.godot`:

  | Candidate | Command form | Engine banner |
  |---|---|---|
  | Forward+ on D3D12 (project default) | `tools/dev/capture <target> ...` | `D3D12 12_0 - Forward+` |
  | Mobile on D3D12 | `tools/dev/capture <target> --rendering-method mobile ...` | `D3D12 12_0 - Forward Mobile` |
  | Forward+ on Vulkan | `tools/dev/godot --rendering-driver vulkan <target> ...` | `Vulkan 1.4.357 - Forward+` |
  | Compatibility on OpenGL | `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility <target> ...` | `OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility` |

  `tools/dev/capture` always passes `--rendering-driver d3d12`; a `.gd` target is run with `-s`, any other `res://`
  target is run as a scene. The Compatibility capture has visibly different colours from the three RenderingDevice
  captures for the same scene. All four returned non-zero render CPU and GPU times.
- The metric APIs the benchmark needs exist in 4.8 and return data in a rendered run: per-frame
  `Time.get_ticks_usec()` deltas, `RenderingServer.viewport_set_measure_render_time`,
  `viewport_get_measured_render_time_cpu` / `_gpu`, `get_frame_setup_time_cpu`, video adapter getters,
  `OS.get_video_adapter_driver_info`, `OS.get_memory_info`, and the `Performance` monitors for draw calls,
  primitives, objects in frame, video/texture/buffer memory, node count, 3D physics counts and pipeline compilations.
  `RenderingServer` frame-profile methods are not exposed to scripts in this build; a per-pass GPU breakdown is
  available only through the `--gpu-profile` console output.
- `Performance.TIME_PROCESS` is a per-second maximum: a 0.3 s probe run still reported a 68.8 ms start-up value. Frame
  time distributions must therefore come from per-frame time deltas.
- **Headless runs are throttled** to about 6.9 ms per main-loop iteration (about 145 iterations per second) and
  report no adapter and zero render metrics. A headless run still reports rendering driver `d3d12`, method
  `forward_plus` and a 64×64 root window, so code must detect it with `DisplayServer.get_name() == "headless"`.
  Tests that wait on frames run near real time; logic should be stepped directly.
- A folder containing `.gdignore` is skipped by `tools/dev/import` (no `.uid` or `.import` sidecars appear), while
  `-s` scripts and scenes inside it still run and scripts can still write files there.

The probes' frame times describe a one-box scene. They prove the instrumentation path only and are **not** benchmark
results.

### 2.5 Not verified in the planning sessions

- **Export templates.** Listing the Godot data folder outside the repository was denied by the session's directory
  policy, so their presence is unknown. `docs/DEVELOPMENT_STATUS.md` (setup session) says they are not installed.
- **Running an exported build.** Workers may run only the `tools/dev/*` wrappers, which always start the pinned
  editor binary. An exported `.exe` cannot be started by a worker.
- **Steam.** No `addons/` folder exists, so no GodotSteam binding is in the repository. The audit task verifies the
  engine side by script.

## 3. Constraints that shape the decomposition

From `tools/fourward_autonomy/fwa/supervisor.py`, `checks.py`, `prompts.py`, `development/autonomy/config.json` and
`development/autonomy/DECISIONS.md`:

1. A task id is `00-<slug>`; its evidence folder is `development/autonomy/evidence/00-<slug>/`. Every evidence path
   listed for a task must exist when it finishes, or the task fails with `missing-evidence` (entries containing `*`
   are not checked).
2. A change outside the task's scope is quarantined and counted as a failure. Only `*.import` and `*.uid` files are
   accepted as engine-generated everywhere. Scopes may not start with `tools/` or `development/autonomy`.
3. After every session the supervisor runs `godot --headless --import` and then, once `tests/run_all.gd` exists,
   `godot --headless -s res://tests/run_all.gd` with no user arguments (30-minute limit). A non-zero exit, or
   `Parse Error:` or `SCRIPT ERROR:` anywhere in stdout or stderr, fails the task.
4. Tasks marked `major` (and all O/S-class tasks) get an independent Fable max review before acceptance
   (D-008, D-012; `11_AUTONOMOUS_DEVELOPMENT.md` §F applies 13 "to each major deliverable and every phase").
   Reviewers cannot mark a plan task's criterion as externally unverifiable, so **every task criterion below is
   achievable on this machine**; unreachable measurements are handled by criteria that require an honest BLOCKED
   record.
5. Tasks writing `project.godot` must be F-class. One writer runs at a time; a task in review reserves the tree.
6. Workers have no network access for downloads, cannot install anything, and run one command per Bash call: the
   `tools/dev/*` wrappers, read-only git (`status`, `diff`, `log`, `show`, `ls-files`, `ls-tree`, `rev-parse`,
   `cat-file`) and `ls`. Session limits: 3 hours wall-clock, 30 minutes without output, 10 sessions per task.
7. The GitHub remote is **public** by owner decision (D-003). Nothing a task writes may contain personal data: no
   user names, user-profile paths, machine names, unique ids, e-mail addresses or environment variables.
8. A worker's prompt contains only the task (description, acceptance, scope, spec references, evidence list),
   `CLAUDE.md` and the handover. Each task description therefore restates the facts and rules it needs.

Consequences: no third-party test framework or add-on can be fetched (a small in-repo test harness is required);
benchmarks use the editor binary's runtime; evidence folders must be kept out of Godot's import pipeline before
workers store scripts and PNG captures there.

## 4. Decomposition

Eight tasks. Each is one coherent deliverable with its own evidence, sized for one to three sessions.

| # | Task id | Class | Major (independent review) | Deliverable |
|---|---|---|---|---|
| 1 | `00-repo-audit` | F0 | no | `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md`, `.gdignore` hygiene |
| 2 | `00-visual-reference-map` | F2 | no | `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md` |
| 3 | `00-technical-plan` | F0 | yes | `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md` |
| 4 | `00-executable-baseline` | F0 | yes | `tests/run_all.gd` harness, minimal main scene, `project.godot` main scene, `docs/TESTING_GUIDE.md` |
| 5 | `00-benchmark-harness` | F2 | yes | Layered greybox stress corridor, metrics recorder and runner, comparison and index tools, `docs/BENCHMARKING.md` |
| 6 | `00-renderer-selection` | F2 | yes | Measured renderer comparison, `docs/RENDERER_DECISION.md` |
| 7 | `00-performance-baseline` | F2 | yes | `docs/PERFORMANCE_BUDGETS.md`, first `docs/PERFORMANCE_REPORT.md` entry, export attempt |
| 8 | `00-status-docs` | F0 | no | Gate-ready `docs/DEVELOPMENT_STATUS.md`, consolidated `docs/KNOWN_ISSUES.md`, `README.md` |

All eight use Claude Fable 5.2 at max effort. Phase 00 is architecture, contracts, rendering and performance work
(classes F0 and F2 in `11_AUTONOMOUS_DEVELOPMENT.md` §C), and the two documentation-only tasks that could be routed
lower (1 and 8) decide what the gate reviewer reads as fact, where an inaccurate claim costs a repair cycle. The
three non-major tasks produce documents only and are examined by the gate review. No task is `visual`: Phase 00
produces no production-facing visuals (the boot screen and the stress corridor are engineering placeholders).

The exact fields of every task (description, scope, acceptance, evidence) are recorded in
`development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md` and returned to the supervisor as `proposed_tasks`.

### 4.1 `00-repo-audit`

Records what is installed and what exists before anything changes. It runs an engine audit script on the pinned
binary (multiplayer classes, physics, scripting languages, Steam binding presence, default input actions, the
engine's own licence and third-party data) and writes the inventory, the preservation baseline (`d8ccdcf`), the
version-control review, the licence and provenance table and the first known-issues list. It also adds
`development/.gdignore` and `docs/.gdignore` first, so that later evidence scripts and captures never receive
import sidecars. It changes no original project file.

### 4.2 `00-visual-reference-map`

Fulfils the Phase 00 duty of 08 §7. The worker opens all 24 reference images, maps each to the screens of 08 §4
(13 rows), the matrix of 13 §3 (5 areas), the owning phase and the captures that phase must produce, and lists
illustrative elements that must not be implemented literally. The art asset plan classifies every asset category by
09 tier, production approach with installed tools only, owning phase and provenance rule, and marks what cannot be
produced within the mission's permissions. It ends with a stress-scene composition estimate taken from named pitch
pages, which grounds the benchmark density presets of task 5. It becomes the indexed evidence of the references
that later workers use instead of re-opening every image (`11_AUTONOMOUS_DEVELOPMENT.md` §D).

### 4.3 `00-technical-plan`

The architecture session. It reads the complete textual pack, the audit and the reference map, then records
numbered assumptions (`A-nnn`) and decisions (`TD-nnn`), the module boundaries and directory layout, the proposed
tick-indexed interfaces (labelled as proposals for Phase 01), the test strategy, the per-phase technical approach,
and the roadmap that assigns every required living document to a phase. Decisions that later Phase 00 tasks apply
are made here, before the code exists and before anything is measured: reference-hardware selection and its limits,
the base UI resolution (08 §3 asks for a 1920×1080 base layout; the project has no window size setting), the
simulation tick rate, the typed-GDScript policy, and the renderer selection protocol (section 7.5). The renderer
entry itself is recorded as "keep the existing Forward+/D3D12 configuration pending the measured decision of
task 6". Every engine API it names is checked against the dumped API reference.

### 4.4 `00-executable-baseline`

Creates the two things every later task depends on: the test entry point and a runnable project. The harness is a
small in-repo runner with suite discovery, async tests, timeouts and a proven non-zero exit on failure. The main
scene is an engineering boot placeholder, not production UI. `project.godot` receives additive changes only.
Automated tests assert the ten original settings and the hashes of `icon.svg` and `new_script.gd`, which turns G1
into a regression test. Evidence includes a headless run and a rendered 1920×1080 run with a capture.

### 4.5 `00-benchmark-harness`

Builds the instrument, not the measurements: a deterministic, seeded, layered greybox corridor (track with collision,
facade shells, instanced crowd stand, skyline cards, a moving train, four placeholder racers, capped particles), a
recorder that produces every 09 metric into JSON, a runner with the fixed command-line interface of section 7.4
(layers, density, quality profile, render scale, seed, run kind), a tool that compares two result files or a result
against a budget file, an index tool that turns a folder of results into a table of warm-run medians with spread,
unit tests for the statistics and determinism, and `docs/BENCHMARKING.md` with the repeatable procedure and the
profiling setup (including one logged run with the engine's `--gpu-profile` flag). Phase 01
extends this corridor into the representative stress scene required by its own gate; Phase 00 does not build
gameplay.

### 4.6 `00-renderer-selection`

Runs the same scenarios on the four candidates of §2.4 (one cold and at least three warm runs each) under three
conditions: the representative preset, the heavy preset, and the heavy preset at render scale 2.0 as a labelled
GPU-load proxy. It captures each candidate and writes the decision with measured tables, a capability comparison
against the approved look, and the tooling constraint that `tools/dev/capture` always uses D3D12. The decision
follows the protocol recorded by task 3 before measuring (section 7.5): no switch without a reproducible, material,
measured advantage. It is reviewed before the baseline is measured, so a disputed decision cannot invalidate the
budgets.

### 4.7 `00-performance-baseline`

On the selected configuration: layer-by-layer comparison, a density sweep to find measured capacity, three
provisional quality profiles, 720p/1080p and the labelled four-times-pixel proxy, cold and warm runs. It writes the
budgets by the derivation of section 7.6 (09 targets unmodified, reference PC record, derived scene budgets with
their measurement sources, headroom reserve, change control) and the first report entry. It creates a Windows export
preset and runs the real export command so that the exported-build status is a fact with a log, either measured or
BLOCKED.

### 4.8 `00-status-docs`

Closes the phase: re-runs import, tests and boot runs on the final tree, rewrites `docs/DEVELOPMENT_STATUS.md` with a
gate-readiness matrix (criterion → evidence path), consolidates known issues, extends the existing `README.md`, and
logs a cross-document consistency check. For G5 the matrix lists every Phase 00 task, including `PLAN-00`, with its
review task and verdict file, or, for the plan task and the non-major tasks, the rule under which no separate
review is scheduled (D-008, D-012; 13 §2; 11 §F). It may not edit decisions, budgets or measured values.

## 5. Ordering and dependencies

```
PLAN-00
  └─ 00-repo-audit
       └─ 00-visual-reference-map
            └─ 00-technical-plan            (reviewed)
                 └─ 00-executable-baseline  (reviewed)
                      └─ 00-benchmark-harness      (reviewed)
                           └─ 00-renderer-selection      (reviewed)
                                └─ 00-performance-baseline   (reviewed)
                                     └─ 00-status-docs
                                          └─ GATE-00
```

The chain is linear because the supervisor runs one writer at a time and each step consumes the previous one:

1. **Facts before decisions.** The audit and the reference map come first; the technical plan cites them.
2. **Decisions before code.** Conventions, paths, the typing policy and the renderer selection protocol are recorded
   and independently reviewed before the harness and the main scene apply them and before anything is measured.
3. **Test entry point before any other code.** From task 4 onward the supervisor's test check is active for every
   task.
4. **Instrument before measurement, renderer before budgets.** Budgets are set for the reviewed configuration.
5. **Rendering-independent work first.** Tasks 1–3 need no rendered run. If the desktop becomes unavailable,
   they still complete; tasks 4–8 then report a hardware blocker instead of inventing results.

## 6. How each gate criterion will be evidenced

| Gate | Produced by | Evidence the gate reviewer can check |
|---|---|---|
| G1 | 1 (baseline record), 4 (additive `project.godot`, preservation tests), 6 (recorded decision if a setting changes), 8 (final diff) | Logged `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`; `tests/project/` passing; decision register in `docs/TECHNICAL_PLAN.md` |
| G2 | 4, re-run by 8 | `tools/dev/import` log; headless boot log with `BOOT_OK`; rendered boot log and `boot_1080p.png`; `tools/dev/run_tests` log |
| G3 | 1, 2, 3, 6 | `docs/REPOSITORY_AUDIT.md`, `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/RENDERER_DECISION.md` with run data |
| G4 | 5, 7 | `scenes/benchmark/benchmark.tscn`, `scripts/benchmark/`, `docs/BENCHMARKING.md`, result JSON files, `docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md`; the reviewer can repeat a run with the documented command |
| G5 | Supervisor; summarised by 8 | Review verdicts in `development/autonomy/reviews/` for tasks 3–7; `PLAN-00` and tasks 1, 2 and 8 are a plan and non-major documentation tasks, which the supervisor accepts on its checks and which are examined at the gate; the status document lists each task with its verdict file or the rule that applies |
| G6 | 4 onward, final log by 8 | `COMMANDS.md` of task 8 with import and test output; the supervisor's own checks |
| G7 | 7 | Report entry compared against each budget, traceable to `bench/INDEX.md`; no budget altered after it is set |
| G8 | Every task (task-log row), 8 (final rewrite) | `docs/DEVELOPMENT_STATUS.md` with commands and evidence paths; unverified items labelled |
| EXT1 | 7 | Recorded as unverified with a labelled proxy run; never claimed |

## 7. Conventions fixed by this plan

Later tasks rely on these, so they are fixed here rather than left to each worker.

### 7.1 Paths

| Purpose | Path |
|---|---|
| Test entry point | `tests/run_all.gd`; suites `tests/<area>/test_*.gd`; harness code `tests/harness/` |
| Main scene (engineering boot placeholder) | `scenes/boot/boot.tscn`, script `scripts/boot/boot.gd` |
| Benchmark entry scene | `scenes/benchmark/benchmark.tscn` |
| Benchmark code and data | `scripts/benchmark/`, `resources/benchmark/` (presets, quality profiles, budget file), tests in `tests/benchmark/` |
| Export preset and output | `export_presets.cfg`; `builds/` (git-ignored; create it by writing `builds/.gdignore`) |
| Import exclusions | `development/.gdignore`, `docs/.gdignore` (the design pack already has one) |
| Engine API reference | `.godot/engine_docs/doc/classes/<Class>.xml` (git-ignored; regenerate with `tools/dev/godot_docs`) |

`boot` and `benchmark` extend the layout recommended in `MASTER_PROMPT.md` §15; both are engineering-only.

### 7.2 Preservation baseline

The "existing project" is commit `d8ccdcf`. `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid` and
`.editorconfig` stay byte-identical. `project.godot` may only gain lines; an original line changes only through a
recorded decision `TD-nnn` that names the measurement or reason.

Two consequences for the tasks that touch project settings:

- `new_script.gd` has typed functions but an unused `delta` parameter. No GDScript warning that this file triggers
  may be raised to error level for the whole project, because the file cannot be edited.
- A hand edit of `project.godot` inserts each new key where the editor itself would write it (for example
  `run/main_scene` directly after `config/name`), so that an editor save does not reorder the file. After each
  edit the worker runs `tools/dev/import` and checks `git diff -- project.godot`.

### 7.3 Decision and assumption records

`docs/TECHNICAL_PLAN.md` holds the registers: decisions `TD-nnn`, assumptions `A-nnn`. Later tasks append; they do
not rewrite earlier entries, they supersede them with a new entry.

### 7.4 Benchmark conditions, interface and metric definitions

Conditions:

- Root viewport exactly 1920×1080 (checked from the recorded size), windowed, VSync disabled, `Engine.max_fps = 0`.
  Uncapped, VSync-off runs are for comparison only (09); they are not shipping settings.
- Camera and scenery motion are time-based at the 18 m/s speed cap, so every run covers the same path in the same
  wall-clock time whatever its frame rate.
- Every reported configuration has at least three warm runs. Headline configurations also have one cold run
  (engine flag `--clear-shader-cache`), reported separately: in task 6 each candidate under each condition, in
  task 7 each quality profile on the representative preset. Sweep points (layers, density, resolution) need warm
  runs only. The standard run is `--warmup=5 --duration=20`. Tables show the median of the warm runs with the
  min–max spread. Every raw result file is kept, including outliers and failures. The GPU driver's own shader
  cache cannot be cleared by a worker; this limit is stated.
- A run under `--headless`, or with a window that cannot draw, is never reported as a valid rendering measurement.

Interface of `res://scenes/benchmark/benchmark.tscn` (user arguments after `--`; names are fixed so that tasks 6 and 7
and later phases can rely on them):

| Argument | Meaning |
|---|---|
| `--preset=<name>` | Composition preset. `representative` (densities from the estimate in `docs/ART_ASSET_PLAN.md`) and `heavy` (twice the representative scenery density) must exist |
| `--layers=<csv>` | Subset of `track,facades,crowd,skyline,train,racers,fx`; default all |
| `--density=<float>` | Multiplier on the preset's scenery instance counts; default 1.0 |
| `--quality=<high\|medium\|low>` | Provisional quality profile, applied at run time; default `high` |
| `--render-scale=<float>` | 3D resolution scale (`Viewport.scaling_3d_scale`); default 1.0; 2.0 is the four-times-pixel proxy |
| `--seed=<int>` | Composition seed; a fixed default |
| `--warmup=<seconds>`, `--duration=<seconds>` | Warm-up interval (reported separately) and measured interval |
| `--run-kind=<cold\|warm>` | Recorded label of the run |
| `--label=<text>` | Free label stored in the result |
| `--out=<res path>.json`, `--capture=<res path>.png` | Result file; optional capture of a fixed scenario moment |

The scene prints one `BENCH_RESULT` line with the headline numbers; the full record goes to the JSON file.

Metric definitions:

- Frame time: difference of `Time.get_ticks_usec()` between consecutive process frames in the measured interval.
- Percentiles by nearest rank on the sorted samples: `sorted[ceil(p × N) − 1]`. Report mean, median, p95, p99, max.
- **1% low FPS** = 1000 ÷ the mean of the slowest `ceil(0.01 × N)` frame times in milliseconds. Report it beside p99.
- Hitches: number of frames above 33 ms and above 50 ms.
- Render CPU ms = `viewport_get_measured_render_time_cpu` + `get_frame_setup_time_cpu`; render GPU ms =
  `viewport_get_measured_render_time_gpu`. CPU and GPU time overlap and are never added together (09).
- `Performance.TIME_PROCESS` and `TIME_PHYSICS_PROCESS` are recorded as per-second maxima, not per-frame values.
- Each result records hardware, OS, GPU driver, engine version and build type, renderer and driver, resolution,
  quality settings, render scale, display refresh, VSync mode, frame cap, window focus, scenario, preset, seed,
  composition counts and the user arguments.

### 7.5 Renderer selection protocol

The technical plan (task 3) records this protocol as a decision before any measurement exists; it adopts the
default below or records a different rule with its reasons. Task 6 applies the recorded rule unchanged.

- Incumbent: Forward+ on D3D12, the existing project configuration.
- Differences are judged against the 8.33 ms reference frame budget of 09, not as percentages of sub-millisecond
  frame times. A difference is **material** when the warm-run medians of p99 frame time differ by at least 0.83 ms
  (10 % of the budget) and the min–max ranges of the warm runs do not overlap.
- A candidate replaces the incumbent only if it has a material advantage in at least one measured condition, the
  incumbent has no material advantage in any condition, its 1 % low FPS is not lower where it leads, and every
  capability the approved look needs is shown by evidence to work on it. Otherwise the incumbent stays.
- Whatever the outcome, the decision lists the conditions under which Phase 01 must repeat the comparison on its
  representative corridor.

### 7.6 Budget derivation

- The frame-time targets of 09 are copied unmodified and are the invariants: 120 FPS (8.33 ms) with 1 % low of at
  least 90 FPS at 1080p on the reference PC; 60 FPS (16.67 ms) with 1 % low of at least 50 FPS on a lower-spec
  configuration, which stays unverified (EXT1).
- A stated share of the reference frame budget is reserved for what the stress scene does not contain (four
  animated athletes, gameplay simulation, UI, audio, card effects, networking). The share is an assumption with an
  `A-nnn` entry.
- Scene budgets are measured, not chosen: for the recommended quality profile, the density sweep gives the highest
  density whose warm-run median p99 frame time stays inside the unreserved share at 1920×1080 and at render
  scale 2.0. The counted quantities at that density become the provisional budgets, each citing its result files.
  If the sweep does not reach the limit, the budget is the highest density measured to pass, stated as "capacity
  not reached"; nothing is extrapolated. The representative composition is shown beside each budget.
- Budgets are provisional until Phase 01's representative corridor confirms or refines them from new measurements
  by the same method. No budget is relaxed to pass a gate; a regression is fixed or the gate is recorded as blocked.

### 7.7 Evidence

Each task writes `development/autonomy/evidence/<task-id>/COMMANDS.md`: every command exactly as run, its real
output (or the relevant excerpt) and the exit status shown by the tool. Scripts used only to gather evidence live in
the evidence folder and are run with `tools/dev/godot --headless -s res://development/autonomy/evidence/<task-id>/<name>.gd`.
Because the remote is public, no file contains user names, user-profile paths, machine names, unique ids, e-mail
addresses or environment variables. Evidence scripts never read or list anything outside the repository. Result
files stay small: statistics and coarse histograms by default, raw per-frame samples only behind an explicit
option. An evidence list names a literal path only for a file the worker can always produce; sets whose size
depends on the outcome (captures, run files) are listed through an index file or a `*` pattern.

### 7.8 Status ledger

`docs/DEVELOPMENT_STATUS.md` gets a "Phase 00 task log" table. Each task adds one row: task id, date, what now
exists, exact verification commands, result, evidence path, unverified items.

## 8. Risks and mitigations

| # | Risk | Mitigation |
|---|---|---|
| R1 | Subscription usage sets the pace (weekly window was at 72 % at kickoff). Phase 00 needs about 14–18 Fable max sessions. | Eight bounded tasks; independent review only where it protects architecture, code or measurements (five reviews); documents-only tasks are examined once, at the gate. |
| R2 | Rendered runs need an unlocked desktop. It worked in both planning sessions and can stop working. | Rendering-independent tasks come first. Tasks 4–8 return a `hardware` blocker rather than headless or invented numbers; the harness flags runs whose window cannot draw. |
| R3 | The reference GPU (RTX 3080 Ti) is far above midrange, so 120 FPS on it says little about typical hardware. | Budgets are derived from a density sweep with a stated reserve and checked under a labelled four-times-pixel proxy; the CPU (2017 six-core) keeps CPU-side numbers conservative; the lower-spec target stays unverified (EXT1) and the midrange agreement stays an open item for the owner. |
| R4 | Only the editor binary can be measured. 09 asks for exported-build benchmarks. | Build type is recorded in every result. Task 7 runs the real export command and records measured results or BLOCKED with the log. Launching an exported binary through any non-approved route (for example `OS.execute`) is forbidden. |
| R5 | Benchmark noise from background processes, focus or thermals. | One cold plus at least three warm runs, medians with spread, all raw files kept, focus and window state recorded. |
| R6 | Budgets set from a greybox prototype could be wrong in either direction and may never be relaxed to pass a gate. | The derivation is fixed (§7.6): invariant frame-time targets, stated reserve, measured counts with their sources, provisional until Phase 01 confirms or refines them from new measurements. |
| R7 | The supervisor fails a task on `SCRIPT ERROR:` or `Parse Error:` output, or on any out-of-scope file. | The harness never uses `assert()` for test failures; the deliberate failing fixture runs only behind an explicit flag; `.gdignore` hygiene is the first action of task 1; scopes list every path a task writes, including `project.godot` for the export attempt so an engine rewrite can be undone. |
| R8 | An original setting is changed by accident. | Additive-only rule (§7.2), preservation tests in `tests/project/`, logged `git diff d8ccdcf`. |
| R9 | Godot 4.8 API details differ from what a worker remembers. | Every API is checked against `.godot/engine_docs` (`tools/dev/godot_docs`) before use; tasks 3 and 5 log their checks. |
| R10 | Headless throttling makes frame-waiting tests slow; the supervisor's test limit is 30 minutes. | Logic is stepped directly; the harness has per-test timeouts; time budgets are acceptance criteria (60 s in task 4, 120 s in task 5). |
| R11 | No downloads: no test framework, no GodotSteam, no fonts, music or voices. | In-repo harness; the transport seam is planned with ENet and Steam recorded as an external prerequisite; the asset plan marks what cannot be produced. |
| R12 | The renderer decision conflicts with the D3D12-only capture wrapper. | Recorded as a tooling constraint in the decision; other drivers are reachable through `tools/dev/godot --rendering-driver ...`. |
| R13 | The stress corridor is not representative of the final game. | Its densities come from the reference-derived estimate of task 2; its limits are stated in the report; Phase 01 and Phase 08 replace it with representative and polished corridors. |
| R14 | Engine or driver updates during the mission. | The supervisor blocks on a Godot version change; every result records the driver version. |
| R15 | A renderer is switched on the strength of differences that are large in percent and irrelevant in milliseconds, or the rule is bent after seeing the numbers. | The protocol (§7.5) is recorded and independently reviewed in task 3 before any measurement; task 6 applies it unchanged. |
| R16 | The gate reviewer reads G5 as requiring a separate review of every task. | Only major deliverables get their own review by the supervisor's rules (D-008, D-012; 13 §2; 11 §F); the plan task itself is never reviewed separately, so no plan could satisfy the literal reading. Task 8 lists each phase task, including `PLAN-00`, with its verdict file or the rule that applies, so the gate reviewer can examine the plan and the three documentation tasks directly. |
| R17 | Evidence committed to the public remote exposes personal data. | Privacy rule in §3 and §7.7, restated in every task; the supervisor's content scan runs before every commit. |

## 9. External, blocked and unverified items

These are reported as they are and never counted as done:

- Lower-spec hardware measurement (EXT1) and the agreement of a representative midrange PC with the owner.
- Exported-build benchmarks: need export templates (presence unverified) and an owner-approved way to run the
  exported binary.
- Platform GPU/CPU profilers and the interactive Godot profiler: not usable unattended. Instrumentation is in the
  harness; `--gpu-profile` console output is the only per-pass GPU breakdown.
- Steam integration: no binding in the repository and no way to obtain one during the mission.
- Network rates, full race and championship scenarios, load stalls and race-to-race memory growth: not measurable
  until the corresponding systems exist (Phase 01 onward). The report lists them as not applicable yet.
- Human playtests.

## 10. Out of scope for Phase 00

- Gameplay, movement, the tick-based interfaces themselves, the input map and the HUD shell (Phase 01).
- The representative corridor with fake skyline and crowd tiers on the real runner (Phase 01) and all production
  art, UI and audio (Phases 07–10).
- Networking and Steam work (Phase 05).
- Everything in `10_FUTURE_BACKLOG.md`.
- Any change to the supervisor, `tools/dev`, the design pack, `CLAUDE.md`, `.gitignore` or `.gitattributes`.
  Recommendations for those files are written into `docs/REPOSITORY_AUDIT.md` for the owner.

## 11. Effort estimate

| Step | Sessions (estimate) |
|---|---|
| Eight build tasks | 8–12 |
| Five independent reviews | 5 |
| Gate review | 1 |
| Total | 14–18 Fable max sessions, plus any repair cycles |

The estimate is a planning figure, not a measurement.
