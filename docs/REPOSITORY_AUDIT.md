# Repository audit (Phase 00)

_Task `00-repo-audit`, 2026-12-18, at repository HEAD `324716b` on `dev/fourward-autonomy`. Nothing in the project
was changed by this audit except two empty `.gdignore` files (section 9)._

Evidence for every statement is in `development/autonomy/evidence/00-repo-audit/`:

- `COMMANDS.md`: each command with its real output (referred to below as **CMD**).
- `engine_audit.json`: produced by `engine_audit.gd` on the pinned engine binary (referred to below as **EA**,
  with the JSON key in brackets).
- `render_probe_<label>.json`: four rendered start-up probes written by the same script.

Status words used here: **verified** (checked by command in this session), **inherited** (recorded by the Phase
00-A setup session, not re-verified: workers cannot run `git remote`, `git config`, `git branch` or version commands
of tools without a wrapper) and **unverified**.

## 1. Preservation baseline

The existing project is commit **`d8ccdcf`** ("first commit", `d8ccdcfaa642578f8cc2f638449565b7107e82b1`). It added
eight files: `project.godot`, `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid`, `.editorconfig`,
`.gitignore`, `.gitattributes` (CMD: `git show --stat ... d8ccdcf`, 105 insertions).

- `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
  prints **nothing** (CMD section 5): the six files are byte-identical to the baseline.
- `.gitignore` and `.gitattributes` were extended by the setup session with additions only: 12 and 25 inserted
  lines, no original line changed (CMD: `git diff --stat d8ccdcf HEAD -- .gitignore .gitattributes` and the full
  diff; decision D-017 in `development/autonomy/DECISIONS.md`).
- SHA-256 of the six working-tree files is recorded in EA [`repository.original_files`] for later preservation
  tests.

Rule for all later tasks (`docs/plans/PHASE_00.md` section 7.2): the five non-settings files stay byte-identical;
`project.godot` only gains lines; an original line changes only through a recorded decision.

## 2. Toolchain

| Item | Value | Status | Evidence |
|---|---|---|---|
| Godot | `4.8.stable.steam.6b1d9928d`; version info 4.8.0 `stable`, build label `steam`, source hash `6b1d9928daae3867beddb1110a99468b4b09cf34`, `x86_64` | verified | CMD `tools/dev/godot --version`; EA [`engine.version_info`] |
| Godot build type | Editor build: `OS.is_debug_build()` true; features `editor` and `debug` true, `template` and `release` false; single-precision (`single` true, `double` false); threads enabled | verified | EA [`engine`]; CMD `--help` ("this build = editor") |
| Export templates | Reported not installed by the setup session, not re-verified; the real export command is run by task `00-performance-baseline` | inherited | `docs/DEVELOPMENT_STATUS.md` as committed in `324716b` (the setup session's text, blob `a37563b4`; CMD section 7.3); `PREFLIGHT.md` step 4; `docs/KNOWN_ISSUES.md` KI-001 |
| Blender | `5.3.0` (hash `02f0899d78e3`, built 2026-11-10, branch `blender-v5.3-release`); the wrapper runs it with `--background --factory-startup` | verified | CMD `tools/dev/blender --version` |
| ffmpeg, ffprobe | `9.0-full_build-www.gyan.dev` (GPL build, see `docs/ASSET_LICENSES.md`) | verified | CMD `tools/dev/ffmpeg -version`, `-L`, `tools/dev/ffprobe -version` |
| Engine API reference | Present under `.godot/engine_docs/` (git-ignored). Signatures only; descriptions are empty | verified (reused) | CMD section 2 |
| Operating system | Windows, version `10.0.19045` ("10 (build 19045)") | verified | EA [`os`] |
| GPU and driver | NVIDIA GeForce RTX 3080 Ti, driver `32.0.16.2147` | verified | `render_probe_*.json` |
| CPU and RAM | Intel i7-8700K, 12 logical cores, 34,289,475,584 bytes | not re-verified here | `development/autonomy/evidence/PLAN-00/probe_headless.json` |
| Git | 2.49 with Git LFS installed | inherited from Phase 00-A, not re-verified | The same committed text (CMD section 7.3); KI-011 |
| Python | 3.11 (used by the supervisor only, never by the game) | inherited from Phase 00-A, not re-verified | `DECISIONS.md` D-001 |
| Claude Code | 2.1.352 (minimum 2.1.348 in `config.json`) | inherited from Phase 00-A, not re-verified | `DECISIONS.md` D-009, `config.json` |

Tool locations are recorded only in `development/autonomy/config.json` (`tools`) and `tools/dev/paths.sh`; they are
not repeated here.

**Command wrappers** (`tools/dev/`, read in this session; protected, workers cannot change them):

| Wrapper | What it runs |
|---|---|
| `godot` | the pinned editor binary with `--path .` plus the given arguments |
| `import` | the same binary with `--headless --path . --import` |
| `run_tests` | `--headless --path . -s res://tests/run_all.gd`; prints `tests/run_all.gd not present` and exits 0 while that file is missing |
| `capture` | a rendered run, always with `--rendering-driver d3d12`; a `res://*.gd` target is run with `-s`, any other `res://` target as a scene |
| `godot_docs` | `--headless --doctool .godot/engine_docs` |
| `blender` | Blender with `--background --factory-startup` |
| `ffmpeg`, `ffprobe` | ffmpeg with `-hide_banner`; ffprobe |

After every worker session the supervisor itself runs `godot_import` and, once `tests/run_all.gd` exists,
`godot_tests`; either fails on a non-zero exit or on `Parse Error:` / `SCRIPT ERROR:` in the output
(`config.json` `checks`).

## 3. Engine capabilities relevant to the project

### 3.1 Renderers and drivers

| Fact | Evidence |
|---|---|
| Rendering methods offered by the setting: `forward_plus`, `mobile`, `gl_compatibility` | EA [`display_and_rendering.setting_hints`] |
| RenderingDevice drivers offered on Windows: `vulkan`, `d3d12`; OpenGL drivers: `opengl3`, `opengl3_angle` | same |
| Drivers compiled into this binary for the `windows` display driver: `vulkan`, `d3d12`, `opengl3`, `opengl3_angle`, `dummy`; `headless` uses `dummy` | CMD `tools/dev/godot --help` |
| The project selects Forward+ (engine default, not written in `project.godot`; `config/features` contains `Forward Plus`) on D3D12 (`rendering/rendering_device/driver.windows="d3d12"`, written) | EA [`project_settings`] |
| Forward+ on D3D12, Mobile on D3D12, Forward+ on Vulkan and Compatibility on OpenGL 3.3 each start on this PC with command-line overrides only | CMD section 3; `render_probe_*.json` |
| `opengl3_angle` | unverified (not started) |
| A headless run reports display server `headless` and still reports driver `d3d12`, method `forward_plus`: these are the configured values, not an adapter | EA [`display_and_rendering`] |

Which renderer the project keeps is decided by measurement in task `00-renderer-selection`, not here.

### 3.2 Physics

- `physics/3d/physics_engine` is `Jolt Physics` and this binary registers that engine: the setting's value list is
  `DEFAULT,Jolt Physics,GodotPhysics3D,Dummy`, 32 settings exist under `physics/jolt_physics_3d/`, and the class
  `JoltPhysicsServer3D` exists (EA [`physics`], `jolt_built_in` true).
- Jolt is the server actually created at run time: the direct space state of the root 3D world reports the class
  `JoltPhysicsDirectSpaceState3D` (EA [`physics.jolt_active_at_runtime`] true).
- 2D physics is the default engine (`DEFAULT`; options `GodotPhysics2D`, `Dummy`). Physics runs at the default 60
  ticks per second; nothing in `project.godot` changes it.
- Unverified: determinism of Jolt across runs and machines, and its cost. Nothing has been simulated yet.

### 3.3 Multiplayer transport

| Class | Present | Evidence |
|---|---|---|
| `ENetMultiplayerPeer`, `ENetConnection` (`ENetPacketPeer` also present) | yes | EA [`classes`], [`class_details`] |
| `SceneMultiplayer` (the default multiplayer interface), `MultiplayerSpawner`, `MultiplayerSynchronizer` | yes | EA [`classes`], [`multiplayer`] |
| `WebSocketMultiplayerPeer`, `WebRTCMultiplayerPeer` | yes | EA [`classes`] |
| `OfflineMultiplayerPeer`, `MultiplayerPeerExtension` (a peer implemented by an extension or script) | yes | EA [`multiplayer.multiplayer_peer_classes`] |
| `SteamMultiplayerPeer` | **no** | EA [`classes`] |

Consequence: a local development transport (ENet) is available without any add-on, which matches MASTER section 3
("development local networking independent of Steam"). Only class presence was checked: no socket was opened and
no connection was made, so working local networking is **unverified** until Phase 05. Whether WebRTC works on
desktop without an extension was not tested and is not needed by the specification.

### 3.4 Scripting languages

- GDScript only: one script language is registered; the `Script` subclasses are `GDScript` and `ScriptExtension`;
  recognised script file types are `gd`, `gdc`, `res`, `tres` (EA [`scripting`]).
- C# is not available: `CSharpScript` does not exist (EA [`classes`]) and the reference dump has no `mono` module
  (CMD section 2).
- `GDExtension` exists as a class, and no extension is loaded (EA [`scripting.loaded_gdextensions`] is empty).

### 3.5 Steam binding

**Absent.** `ClassDB.class_exists("Steam")` and `("SteamMultiplayerPeer")` are false, `Engine.has_singleton("Steam")`
is false, no class or singleton name contains "steam", there is no `addons/` folder and no extension is loaded
(EA [`steam`], `binding_present` false). The word `steam` in the engine version string is the build label of this
editor binary; it is not an API (EA [`steam.engine_build_label`]). No Steam API is described anywhere in this audit
because none is installed. A binding cannot be obtained during the mission (no downloads), so Steam integration is
an external prerequisite: see `docs/KNOWN_ISSUES.md` KI-005.

## 4. Inventory of existing work

Tracked files outside the design pack, `tools/` and `development/` (CMD: `git ls-files -s -- . ":(exclude)..."`).
There are **twelve**: the eleven named in the plan and the plan document itself, committed in `324716b`.

| File | Blob id | Origin | Purpose |
|---|---|---|---|
| `project.godot` | `e0ce20684c8b4aa30f7c1f015b502bf752079396` | `d8ccdcf`, unchanged | Project configuration: ten settings (section 5) |
| `icon.svg` | `c6bbb7d820dd72528b71ac28bab9f45ec7613e6d` | `d8ccdcf`, unchanged | Project icon (`application/config/icon`). It appears to be the editor's default icon (not verified against the engine's template); see `docs/ASSET_LICENSES.md` section 2.1 |
| `icon.svg.import` | `fea0d53ee200877cd865d1e6346f9e21bd924be0` | `d8ccdcf`, unchanged | Import metadata of the icon (texture importer) |
| `new_script.gd` | `fae2c760346b296c01abea02515f40fa0bcb4b82` | `d8ccdcf`, unchanged | Editor template stub (`extends Node`, empty `_ready` and `_process`). Nothing references it: there is no scene, no autoload and no main scene |
| `new_script.gd.uid` | `bfc59b5237a7efe5657b70ad253001e0895d9a30` | `d8ccdcf`, unchanged | Resource id file of the stub |
| `.editorconfig` | `f28239ba52858394ae47b28ba1602bbd54baa833` | `d8ccdcf`, unchanged | `root = true`, `charset = utf-8` for all files; no indentation rule |
| `.gitignore` | `2ea8599624b90aaf9caec9f26153e854a636b7c5` | `d8ccdcf`, extended by Phase 00-A | Ignore rules (section 7.2) |
| `.gitattributes` | `779a5a1f9b3680138e5f27076aed765e390cafa4` | `d8ccdcf`, extended by Phase 00-A | Line-ending and binary rules (section 7.3) |
| `CLAUDE.md` | `ccc2dc23adcb06629c25c391c4755c4e3332bb41` | Phase 00-A | Project rules loaded by every worker session (protected) |
| `README.md` | `3608e3e65bcd3021659f0d1b318b16871d5ea897` | Phase 00-A | Short project overview with links |
| `docs/DEVELOPMENT_STATUS.md` | `a37563b4cb9390d3305e89502793e4303e5aaee0` (at HEAD, before this task's update) | Phase 00-A | Status for humans |
| `docs/plans/PHASE_00.md` | `fb4d1175481f8181eec244dda2a13c6d3f5581d6` | `PLAN-00` (`324716b`) | Phase 00 plan |

Other tracked areas (CMD: `git ls-tree -r -l HEAD`; the counts 128 = 12 + 44 + 37 + 35 are confirmed by
`git diff --shortstat` against the empty tree in CMD section 7.2): the design pack (44 files: 18
documents, an empty `.gdignore`, 24 PNG references and the pitch PDF; immutable), `tools/` (37 files: the wrappers
and the supervisor with its tests; protected) and `development/autonomy/` (35 files: ledgers, decisions and
evidence).

**What does not exist** (EA [`repository.project_dirs_exist`], all false): `addons/`, `assets/`, `resources/`,
`scenes/`, `scripts/`, `tests/`. There is no scene, no gameplay code, no test, no export preset and no player
data. `tools/dev/run_tests` therefore has nothing to run yet.

## 5. `project.godot` settings

The file has six sections (`application`, `display`, `gui`, `input_devices`, `physics`, `rendering`), the top-level
key `config_version=5` and exactly ten settings (EA [`project_file`], [`project_settings.ten_original_settings`]).
Engine defaults are taken from `.godot/engine_docs/doc/classes/ProjectSettings.xml`.

| # | Setting | Value | Engine default | What it constrains |
|---|---|---|---|---|
| 1 | `application/config/name` | `"Fourward"` | `""` | Project and window name |
| 2 | `application/config/features` | `PackedStringArray("4.8", "Forward Plus")` | not in the API reference (written by the editor) | Records the engine version and renderer the project was made with |
| 3 | `application/config/icon` | `"res://icon.svg"` | `""` | The icon file must stay at this path |
| 4 | `display/window/stretch/mode` | `"canvas_items"` | `"disabled"` | 2D and UI scale with the window: the HUD must be laid out with anchors and containers |
| 5 | `display/window/stretch/aspect` | `"expand"` | `"keep"` | The visible area grows on aspect ratios other than the base: layouts need safe regions and an ultrawide check (08 section 3) |
| 6 | `gui/common/auto_focus_strategy` | `1` | `0` | Non-default GUI focus behaviour. Its meaning is not documented in the offline reference; menu navigation must be tested with it (Phase 09) |
| 7 | `input_devices/joypads/ignore_joypad_on_unfocused_application` | `true` | `false` | An unfocused window ignores controllers: local multi-instance tests cannot drive several instances with controllers at once (Phase 05) |
| 8 | `physics/3d/physics_engine` | `"Jolt Physics"` | `"DEFAULT"` | Jolt is the 3D physics engine (section 3.2) |
| 9 | `rendering/rendering_device/driver.windows` | `"d3d12"` | `"vulkan"` | Direct3D 12 is the default driver on Windows; `tools/dev/capture` uses the same driver |
| 10 | `rendering/lights_and_shadows/multi_bounce_occlusion/enabled` | `true` | `false` | Non-default rendering option. Its cost and visual effect are unknown until measured by the benchmark tasks; it changes only by a recorded decision |

**Not set in the file** (effective engine defaults; EA [`project_settings.main_scene`], [`context_settings`]):

| Setting | Effective value | Consequence |
|---|---|---|
| `application/run/main_scene` | `""` | No main scene: the project imports but has nothing to run. Task `00-executable-baseline` adds one |
| `display/window/size/viewport_width` / `viewport_height` | `1152` / `648` | The UI base size is the engine default, while 08 section 3 asks for a 1920x1080 base layout. The technical plan must decide this |
| `rendering/renderer/rendering_method` | `"forward_plus"` | Forward+ by default |
| `display/window/vsync/vsync_mode` | `1` | VSync on by default; benchmarks must disable it explicitly |
| `application/run/max_fps` | `0` | No frame cap |
| `physics/common/physics_ticks_per_second` | `60` | Default physics rate; the simulation tick rate is a decision of the technical plan |
| `rendering/anti_aliasing/quality/msaa_3d` | `0` | No MSAA configured |
| `application/config/version` | `""` | No version string yet |
| Autoloads | none (EA [`autoloads`], count 0) | No global singletons exist |

## 6. Input map

- The project defines **no input action**: `project.godot` has no `[input]` section (EA
  [`input_map.project_file_has_input_section`] false, `project_defined_action_count` 0).
- `InputMap.get_actions()` returns 94 actions, all of them the engine's built-in `ui_*` actions (EA
  [`input_map.action_names`]; `actions_without_ui_prefix` is empty). Their default events are listed in EA
  [`input_map.actions`]; for example `ui_accept` is Enter, keypad Enter and Space, and `ui_select` is Space and a
  controller button.
- Consequences for Phase 01, which owns the gameplay input map (MASTER section 6): every gameplay action is new and
  is added to `project.godot` as an addition. Space is planned as the jump key and is already bound to `ui_accept`
  and `ui_select`, so menu and race input contexts must be kept apart. Setting 7 above affects controller tests.

## 7. Version control

### 7.1 Branch, refs and remote

| Fact | Status | Evidence |
|---|---|---|
| Current branch `dev/fourward-autonomy`, HEAD `324716b` | verified | CMD `git rev-parse` |
| Local refs: `main` and the local copy of the remote `main` are at `d8ccdcf` (the baseline); the local copy of the remote development branch is at HEAD | verified locally; the remote was not queried | CMD `git log --oneline --decorate -6` |
| Approved refs: green `dev/fourward-autonomy`, work in progress `backup/fourward-autonomy-wip`. Forbidden: `main`, `master`, `release/*`, `gh-pages`, tags | inherited | `config.json` `git`, `DECISIONS.md` D-004 |
| Pushes are fast-forward only with explicit refspecs, verified with `ls-remote`; `push.default=nothing` | inherited | D-004 |
| A `pre-push` hook is installed in the local repository (content not read) | verified (presence) | CMD `ls .git/hooks` |
| Only the supervisor commits and pushes; commits follow Conventional Commits; workers run read-only git | verified in rules | `CLAUDE.md`, `config.json` `permissions` |
| History: six commits, all with Conventional Commit headers except the baseline "first commit" | verified | CMD `git log --oneline` |
| Remote: a GitHub repository that is **public** by owner decision, overriding the "private remote" requirement of 12 | inherited | D-003; URL in `config.json` `git.remote_url` |
| Real push and restore test passed on 2026-12-18 | inherited | `development/autonomy/evidence/00A-supervisor/README.md` section 3 |

### 7.2 Ignore rules (`.gitignore`)

Ignored: `.godot/` (engine cache, shader cache, imported files, the API reference dump), `/android/`, the
supervisor's `runtime/`, `state.json` and `*.bak`, `__pycache__/`, `*.pyc`, `/exports/`, `/builds/`, `*.tmp`.

Observations:

- `*.import` and `*.uid` files are tracked, as 12 requires ("import metadata"). Two exist: `icon.svg.import` and
  `new_script.gd.uid` (CMD `git ls-files -- ... "*.import" "*.uid" ...`).
- `export_presets.cfg` is not ignored, so the preset that task `00-performance-baseline` writes will be tracked. It
  must contain no credentials and no absolute paths.
- There is no rule for Blender backup files (`*.blend1`), editor folders or operating-system files.

### 7.3 Attribute rules (`.gitattributes`)

`* text=auto eol=lf` normalises text files to LF; `*.cmd` and `*.bat` are CRLF; 20 extensions are declared
`binary` (pdf, png, jpg, jpeg, webp, exr, hdr, ktx2, glb, blend, wav, ogg, mp3, ttf, otf, zip, res, scn, mp4, ogv).
Decision D-017 records why the explicit rules exist: Git's own detection treated the pitch PDF as text.

Observation: asset types that later phases may add have no explicit rule, for example `*.bin` (glTF buffers),
`*.fbx`, `*.blend1`, `*.tga`, `*.bmp`, `*.dds`, `*.ico`, `*.flac`, `*.opus`, `*.woff`, `*.woff2`, `*.exe`, `*.dll`,
`*.pck`. They then depend on the same automatic detection that failed for the PDF.

### 7.4 Git LFS

Git LFS is **not configured for any path**: the only attributes file is the one in the repository root, it has no
`filter=lfs` line (Grep of `.gitattributes` for `lfs`: no match), and there is no `.lfsconfig` (CMD
`git ls-files -- .gitattributes ...`). Every binary file, including the 8.07 MB pitch PDF and the 24 reference
PNGs, is an ordinary Git blob. That Git LFS is installed is inherited from Phase 00-A.

### 7.5 The 25 MB per-file cap

`config.json` `git.max_file_mb` is 25. The supervisor's content scan (`tools/fourward_autonomy/fwa/checks.py`,
`content_scan`) reports any larger file as `too_large` before a commit. The largest tracked file today is the pitch
PDF with 8,070,139 bytes; the largest PNG has 2,897,777 bytes (CMD `git ls-tree -r -l HEAD`). Consequence: any
single asset above 25 MB cannot be committed, and without LFS every binary revision stays in history.

### 7.6 The public remote and its consequence for evidence

- Everything committed is publicly readable: documents, evidence, captures, the design pack and the pitch.
- Nothing a task writes may contain personal data: no user names, user-profile paths, machine names, unique ids,
  e-mail addresses or environment variables. This audit applies the rule to its own evidence: three command
  outputs are excerpted for that reason (CMD, top of the file), and `engine_audit.gd` records no path outside
  `res://`.
- Evidence scripts must never read or list anything outside the repository, and captures must come from the game
  viewport, not from the desktop.
- The supervisor scans every commit for secret patterns, credential files and oversize files (`checks.py`), and
  redacts home paths in its own logs. The scan does not detect names or e-mail addresses, so workers remain
  responsible for those.
- Licensing consequence: committing a third-party asset to a public repository redistributes it. Only assets whose
  licence allows public redistribution may be committed (see the rule in `docs/ASSET_LICENSES.md`).

### 7.7 Recommendations for the owner

Workers may not change `.gitignore`, `.gitattributes`, `tools/dev`, the supervisor or the design pack. These
points are therefore recommendations only; none of them blocks Phase 00.

| # | Recommendation | Why | Needed by |
|---|---|---|---|
| O-1 | Add explicit `binary` rules to `.gitattributes` for the asset types listed in 7.3 | Avoids the line-ending corruption that D-017 found for the PDF | Phase 07 (first binary assets) |
| O-2 | Add `*.blend1` and operating-system and editor noise to `.gitignore` | Keeps Blender backups and stray files out of commits | Phase 07 |
| O-3 | Decide whether large source assets use Git LFS or stay ordinary blobs under the 25 MB cap | 12 asks for an approved large-file strategy; today the strategy is "plain Git with a cap" | Phases 07 and 08 |
| O-4 | Install the Godot 4.8 export templates (`PREFLIGHT.md` step 4) | Export and packaged-build gates are blocked without them | Task `00-performance-baseline`, Phase 10 |
| O-5 | Provide an approved wrapper that starts an exported build (for example under `tools/dev/`) | 09 asks for benchmarks of exported builds; workers may run only the wrappers, which start the editor binary | Phases 00 to 10 (each performance gate) |
| O-6 | Keep the engine pinned: set its Steam update mode to "only when launched" (`PREFLIGHT.md` step 3) | The supervisor blocks the mission if the engine version changes (D-013) | Whole mission |
| O-7 | If the renderer decision ever selects a driver other than D3D12, update `tools/dev/capture` | The wrapper always passes `--rendering-driver d3d12` | Task `00-renderer-selection` |
| O-8 | Provide a Steam binding and test accounts if Steam verification is wanted | None is installed and none can be downloaded by a worker | Phase 05 |
| O-9 | Re-confirm the public remote before any licensed third-party asset is committed, or make the repository private | A public repository redistributes whatever is committed | Phases 07 to 10 |
| O-10 | Agree a representative midrange PC and a lower-spec target (09) | Only one machine exists and its GPU is far above midrange | Phase 00 budgets, every performance gate |
| O-11 | Decide whether the public repository gets a licence file | No licence or notice file is tracked (CMD section 7), so no terms are stated for the project's own code, documents and art | Phase 10 at the latest |
| O-12 | Document the origin and the licence terms of the reference images and the pitch PDF | The pack calls them generated concepts and names neither the tool nor its terms; they are published with the repository | Before Phase 10 (asset attribution) |

## 8. Mapping of the current state to the phase gates of 05

MASTER section 2: "If a project already exists, map its current state to the phased gates before changing it."
A project exists and imports cleanly, so it is kept; no new project is initialised. "Exists" below means verified
in this audit. Nothing listed as missing is claimed as started.

| Phase | Gate in 05 (abbreviated) | What exists toward the gate | What the existing project constrains |
|---|---|---|---|
| 00 Repository audit | Existing project preserved; executable baseline; assumptions recorded; repeatable benchmark plan and profiling setup | Baseline intact (section 1); import passes; the Phase 00 plan; this audit; four renderer configurations start. Missing: main scene, tests, technical plan, benchmark scene, budgets (tasks 3 to 7 of the plan) | `project.godot` gains lines only; original files stay byte-identical; the renderer stays Forward+ on D3D12 unless measurements justify a change |
| 01 Runner fundamentals | 10 consecutive clean finishes; responsive input; stable view and recoveries; baseline frame-time and stress-scene report | Nothing: no scene, script, input action or HUD. The engine provides `CharacterBody3D` and Jolt | Empty input map (section 6); Jolt as 3D physics at 60 ticks by default; stretch settings 4 and 5 and the 1152x648 base size for the HUD shell; GDScript only |
| 02 Skill and FLOW | Empty weaving and spam award zero; skilled run beats safe run; collision recovery works | Nothing | Same input map; tick-based deterministic interfaces (`CLAUDE.md`) on a single-precision build |
| 03 Advanced traversal | Safe baseline and technical route finish; no checkpoint skip or impossible input | Nothing | Collision for rails and transfers runs on Jolt; its behaviour for these cases is untested |
| 04 Procedural circuit | Identical layouts reproduced; many seeds verified at base and maximum speed; failing seeds tracked | Nothing; no segment, no generator | All randomness must be seeded; there is no existing content to migrate |
| 05 Multiplayer racing | 2 to 4 local instances finish the same race consistently; network tests; Steam verification separate | Nothing implemented. ENet, scene multiplayer, spawner and synchroniser classes exist (section 3.3) | No Steam binding: the Steam adapter is an external prerequisite; setting 7 limits controller input in multi-instance tests; how workers start several instances within the wrapper rules is still to be planned |
| 06 Grand Rush and modules | Whole first-to-10 championship; deterministic scoring and offers; no winner upgrade; no final draft; rematch reset | Nothing; no `resources/` | None beyond the data-driven rule (tunables as Resources) |
| 07 Athletes and AI | Solo and 1 to 4 human combinations finish championships fairly; views compared to pitch pages 1 and 4 | Nothing; no model, rig or animation. Blender 5.3.0 answers through its wrapper; the engine has glTF and FBX import modules (CMD section 2) | No downloads: every asset is made with the installed tools; no import from Blender has been exercised yet; binary rules exist for `glb` and `blend` only (O-1) |
| 08 Metro Madness production | Original cohesive circuit faithful to pitch pages 5 to 8; readable hazards; validated layouts; captured in-engine race; visual and performance gates pass or blockers reported | Nothing built. The approved references are in the pack (read-only, excluded from import) | Budgets from Phase 00 come first; setting 10 is on by default; captures use D3D12; the 25 MB cap and missing LFS limit asset sizes |
| 09 Broadcast presentation | Whole launch-to-rematch flow; screenshot comparison with pitch pages 3 to 12 and data-bound UI; commentary reacts correctly without repeats, false calls or audio masking; mute works | Nothing; no theme, font, menu or audio | Settings 4, 5 and 6; the base UI size; fonts, music and voices must be original or licensed and redistributable in a public repository |
| 10 Polish and delivery | Full regression; playable packaged local build; Steam status stated accurately; reports delivered | `docs/ASSET_LICENSES.md` and `docs/KNOWN_ISSUES.md` started by this task | Export templates unverified; workers cannot start an exported build; the default icon must be replaced or attributed; the engine's third-party notices must ship with the build |

## 9. Import hygiene added by this task

Two empty files were added first: `development/.gdignore` and `docs/.gdignore`. A folder with `.gdignore` is
skipped by Godot's importer, so evidence scripts, captures and documents receive no `.import` or `.uid` files,
while scripts inside still run with `-s` (this audit's script did). After `tools/dev/import`,
`git status --short --untracked-files=all` showed no `*.import` or `*.uid` path (CMD section 1). The design pack
and `development/autonomy/evidence/PLAN-00/` already had their own `.gdignore`.

Consequence to remember: nothing under `docs/` or `development/` can be used as a game resource.

## 10. Risks found by the audit

| # | Risk | Effect | Where it is handled |
|---|---|---|---|
| A-1 | Only an editor build is installed; export templates are unverified and workers cannot start an exported build | Exported-build benchmarks (09) and the packaged build (Phase 10) cannot be evidenced | KI-001, KI-002; O-4, O-5 |
| A-2 | No Steam binding; none can be downloaded | The Steam adapter and real Steam tests are blocked; local ENet play is unaffected | KI-005; O-8 |
| A-3 | The only machine has a GPU far above midrange | Meeting 120 FPS here says little about typical hardware | KI-003, KI-004; O-10 |
| A-4 | The remote is public | A leak of personal data or a non-redistributable asset would be published | Section 7.6; rule in `docs/ASSET_LICENSES.md` section 5; KI-009, KI-021; O-9, O-11, O-12 |
| A-5 | The engine is distributed through a store client that can update it | A version change blocks the mission (D-013) | KI-010; O-6 |
| A-6 | Two non-default settings (6 and 10) have no description in the offline reference | Unknown UI focus behaviour and unknown rendering cost | KI-019; tested in Phase 09; measured in tasks `00-renderer-selection` and `00-performance-baseline` |
| A-7 | Controllers are ignored by unfocused windows (setting 7) | Multi-instance controller tests need another input path | KI-017; Phase 05 planning |
| A-8 | The UI base size is 1152x648, the art contract asks for a 1920x1080 base layout | HUD proportions would be designed against the wrong base | KI-015; decision in task `00-technical-plan`, applied additively by `00-executable-baseline` |
| A-9 | Jolt's determinism and the effect of single precision are unverified | The tick-based simulation design cannot assume physics determinism | KI-013; decision in task `00-technical-plan`; tests from Phase 01 |
| A-10 | No Git LFS and a 25 MB cap | Large assets cannot be committed; history grows with every binary revision | KI-020; O-1, O-2, O-3 |
| A-11 | `icon.svg` appears to be the editor's default icon (the engine logo) | It must not ship as the game's identity without a decision and attribution | KI-018; `docs/ASSET_LICENSES.md` section 2.1; Phase 09 or 10 by recorded decision |
| A-12 | The offline API reference has signatures but no descriptions | Semantics of an API must be confirmed by experiment, not from memory | KI-025; each task logs its API checks (plan R9) |
| A-13 | Network classes were checked by presence only | Local networking is unproven until a real connection test | KI-012; Phase 05 |
| A-14 | Space is bound to built-in UI actions and is the planned jump key | Menu input could react to gameplay keys | KI-017; Phase 01 input contexts, Phase 09 menus |
| A-15 | The installed ffmpeg is a GPL build | It must stay a development tool and never be bundled with the game | `docs/ASSET_LICENSES.md` section 4 |
| A-16 | `.editorconfig` sets only the character set | Indentation and line length are not enforced by tooling | Convention to be stated in the technical plan |

## 11. Not verified by this audit

- Export templates, running an exported build, lower-spec hardware, Steam, platform profilers and human
  playtests: see `docs/KNOWN_ISSUES.md`.
- Git, Git LFS, Python and Claude Code versions, the remote URL and visibility, push configuration and the content
  of the `pre-push` hook: inherited from Phase 00-A.
- CPU and RAM: taken from the planning probe, not re-measured.
- `opengl3_angle`, working network connections, Blender-to-Godot asset import and Jolt determinism: not exercised.
