FINAL (session 3) — exact fields returned to the supervisor as `proposed_tasks` for PLAN-00.

# PLAN-00: proposed task definitions

Rationale, ordering, risks and fixed conventions: `docs/plans/PHASE_00.md`. All tasks: `visual: false`.
`P/` below abbreviates `Fourward_Development_Pack_V5_3/`; `EV/` abbreviates
`development/autonomy/evidence/00-<id_suffix>/`. The structured output uses the full paths.

Every description ends with the same paragraph, written out in the structured output and abbreviated below as
**[RULES]**:

> Working rules. Run commands from the repository root, one command per Bash call, with no pipes, redirection or
> chaining: the `tools/dev/*` wrappers (`godot`, `import`, `run_tests`, `capture`, `godot_docs`, `blender`,
> `ffmpeg`), read-only git (`status`, `diff`, `log`, `show`, `ls-files`, `ls-tree`, `rev-parse`, `cat-file`) and
> `ls`. The tool result is your evidence: write each exact command, its real output (or the relevant excerpt) and
> its exit status into `development/autonomy/evidence/<task id>/COMMANDS.md` with the Write tool; never invent or
> tidy output. Check every engine API against `.godot/engine_docs/doc/classes/<Class>.xml` (run
> `tools/dev/godot_docs` if that folder is missing). The remote repository is public: nothing you write may contain
> user names, user-profile paths, machine names, unique ids, e-mail addresses or environment variables, and no
> script may read or list anything outside the repository. Every evidence path listed for this task must exist when
> you finish. Add one row for this task to the `Phase 00 task log` table in `docs/DEVELOPMENT_STATUS.md` (task id,
> date, what now exists, exact verification commands, result, evidence path, unverified items).

---

## 1. `repo-audit` — class F0, major false, prereqs []

**Title:** Audit the repository, toolchain, licensing and version control

**Scope:** `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md`,
`docs/DEVELOPMENT_STATUS.md`, `development/.gdignore`, `docs/.gdignore`

**Spec refs:** `P/05_IMPLEMENTATION_PHASES.md`, `P/09_PERFORMANCE_AND_ENVIRONMENT.md`,
`P/11_AUTONOMOUS_DEVELOPMENT.md`, `P/12_GIT_BACKUP_AND_COMMITS.md`, `docs/plans/PHASE_00.md`

**Description:**

Phase 00 deliverable (05): inspect the installed engine, dependencies, existing work, input map, version control
and licensing before anything in the project changes. Produce `docs/REPOSITORY_AUDIT.md`,
`docs/ASSET_LICENSES.md` and `docs/KNOWN_ISSUES.md` from facts you verify by command in this session.

Starting state (verified by the planning sessions on 2026-12-18; re-verify what you cite). The game content is the
original Godot project of commit `d8ccdcf` ("first commit"): `project.godot`, `icon.svg`, `icon.svg.import`,
`new_script.gd` (an unreferenced editor template stub), `new_script.gd.uid`, `.editorconfig`, `.gitignore`,
`.gitattributes`. The setup session (Phase 00-A) added `README.md`, `CLAUDE.md`, `docs/DEVELOPMENT_STATUS.md`,
`tools/`, `development/autonomy/` and the design pack, and changed only `.gitignore` and `.gitattributes` among the
original files. `project.godot` has ten settings and no main scene, no `[input]` section, no autoloads and no
window size. There is no `tests/`, `scenes/`, `scripts/`, `resources/`, `assets/` or `addons/` folder. Godot is
`4.8.stable.steam.6b1d9928d` (an editor build); Blender and ffmpeg answer `tools/dev/blender --version` and
`tools/dev/ffmpeg -version`. Git, Python and Claude Code versions and all remote facts were recorded by the setup
session (`docs/DEVELOPMENT_STATUS.md`, `development/autonomy/DECISIONS.md`, `PREFLIGHT.md`, `config.json`); you
cannot re-run those commands (`git remote`, `git config` and `git branch` are denied), so cite them as "inherited
from Phase 00-A, not re-verified".

Steps.
1. First action: create two empty files, `development/.gdignore` and `docs/.gdignore`, with the Write tool. They
   keep Godot's importer away from evidence scripts, captures and documents (a folder with `.gdignore` gets no
   `.import`/`.uid` sidecars, while scripts and scenes inside it still run and can write files there). Then run
   `tools/dev/import` and confirm with `git status --short --untracked-files=all` that no `*.import` or `*.uid`
   file appeared under `development/` or `docs/`.
2. Write `development/autonomy/evidence/00-repo-audit/engine_audit.gd` (a script that extends SceneTree; evidence
   only, not game code) and run it with
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-repo-audit/engine_audit.gd`. It writes
   `engine_audit.json` into the same folder with: `Engine.get_version_info()`; `OS.is_debug_build()`; OS name and
   version; `ClassDB.class_exists` results for `ENetMultiplayerPeer`, `ENetConnection`, `SceneMultiplayer`,
   `MultiplayerSpawner`, `MultiplayerSynchronizer`, `WebSocketMultiplayerPeer`, `WebRTCMultiplayerPeer`,
   `CSharpScript`, `GDExtension`, `Steam` and `SteamMultiplayerPeer`, plus a check that shows whether the Jolt
   physics module is built in; `Engine.has_singleton("Steam")`; the list of InputMap actions; the value of each of
   the ten project settings and of `application/run/main_scene`; the autoload entries; the keys of
   `Engine.get_license_info()` and the component names with their licences from `Engine.get_copyright_info()`. It
   records no path outside the repository, no executable or user-data path, no unique id and no environment
   variable, and it quits with exit code 0.
3. Inventory with read-only git: `git ls-files -s` for every tracked file outside the design pack, `tools/` and
   `development/` (expected: eleven files); `git log --oneline`; `git show --stat d8ccdcf`;
   `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
   (expected: empty); `git diff --stat d8ccdcf HEAD -- .gitignore .gitattributes`. Read `.gitignore`,
   `.gitattributes`, `.editorconfig`, `project.godot`, `development/autonomy/DECISIONS.md`, `PREFLIGHT.md` and
   `config.json` for the version-control and tooling facts.
4. Write the three documents and update `docs/DEVELOPMENT_STATUS.md`.

Do not change any original project file, `.gitignore`, `.gitattributes`, the supervisor, `tools/dev` or the design
pack; write recommendations for those files into the audit for the owner instead. Do not probe for export
templates (listing the Godot data folder outside the repository is denied and must not be worked around): record
"reported not installed by the setup session, not re-verified; the real export command is run by task
00-performance-baseline". Describe no Steam API beyond what `engine_audit.json` shows.

**[RULES]** (task id `00-repo-audit`)

**Acceptance:**
1. `development/.gdignore` and `docs/.gdignore` exist and are empty; after `tools/dev/import` (exit 0, no
   `Parse Error:` or `SCRIPT ERROR:`), `git status --short --untracked-files=all` shows no `*.import` or `*.uid`
   path under `development/` or `docs/`; both outputs are logged in `COMMANDS.md`.
2. `engine_audit.json` was produced by running `engine_audit.gd` on the pinned binary with the logged command, and
   every engine fact stated in the documents (version, build type, multiplayer classes, physics engine, scripting
   languages, Steam binding present or absent, input actions, the ten project settings, licence components) matches
   that file.
3. `docs/REPOSITORY_AUDIT.md` contains, each with the command or file that evidences it: toolchain versions
   (re-verified, or marked "inherited from Phase 00-A, not re-verified"); the engine capabilities relevant to the
   project (renderers and drivers, physics, multiplayer transport classes, scripting languages, Steam binding
   status); an inventory of every tracked file outside the design pack, `tools/` and `development/` with purpose
   and blob id; the `project.godot` settings table; the input map status; the version-control review (branch and
   approved refs, ignore and attribute rules, whether Git LFS is configured for any path, the 25 MB per-file cap,
   the public remote and its consequence for evidence) with owner-only recommendations; and a risk list.
4. The audit names commit `d8ccdcf` as the preservation baseline and logs an empty
   `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`.
5. The audit maps the current repository state to each phase gate of 05 (phases 00 to 10): what exists toward that
   gate and what the existing project constrains (MASTER section 2).
6. `docs/ASSET_LICENSES.md` lists every asset and third-party component in or used by the repository (`icon.svg`,
   the design-pack reference images and PDF, the engine and its bundled third-party components taken from the
   engine's own licence data, Blender and ffmpeg as development tools) with origin, licence, whether it ships with
   the game, and verification status; anything that cannot be verified offline is marked unverified; the rule for
   future assets (original or licensed only, provenance recorded before use) is stated.
7. `docs/KNOWN_ISSUES.md` lists the external, blocked and unverified items known at audit time (at least: export
   templates, running an exported build, lower-spec hardware, agreement of a representative midrange PC, Steam
   binding and real Steam tests, platform profilers, human playtests), each with impact, status (BLOCKED,
   UNVERIFIED or OPEN), what unblocks it and the owning phase.
8. `docs/DEVELOPMENT_STATUS.md` no longer contains statements that are stale at audit time (for example "Not armed"
   and "Phases 00–10: Not started"), cites the evidence for each correction, and contains the "Phase 00 task log"
   table with this task's row.
9. No file outside this task's scope and evidence folder is modified (`git status --short` logged), and no file
   written by this task contains personal data (user names, user-profile paths, machine names, unique ids, e-mail
   addresses, environment variables).

**Evidence:** `EV/COMMANDS.md`, `EV/engine_audit.gd`, `EV/engine_audit.json`

---

## 2. `visual-reference-map` — class F2, major false, prereqs [`repo-audit`]

**Title:** Map the approved references to screens and write the art asset plan

**Scope:** `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`

**Spec refs:** `P/08_APPROVED_ART_AND_UI.md`, `P/09_PERFORMANCE_AND_ENVIRONMENT.md`,
`P/13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`, `P/REFERENCES.md`, `P/03_METRO_MADNESS.md`,
`P/07_SPORTS_WORLD_AND_BROADCAST.md`, `docs/plans/PHASE_00.md`

**Description:**

Phase 00 duty of 08 section 7 ("review the complete PDF and scene crops; document a reference-to-scene mapping and
art asset plan") and of 13 section 3 (establish the comparison setups early). You are the session that opens every
approved reference image; later workers use your documents as the index instead of re-opening all images (11
section D). This task produces documents only: no production art, no engine scenes, no change of art direction.

The references are read-only, in `Fourward_Development_Pack_V5_3/references/`: seven PNGs directly in that folder
(`01_player_perspective`, `02_approved_visual_style_legacy`, `03_daylight_railway`, `04_neon_environment_legacy`,
`05_athlete_style_comparison`, `06_athlete_style_comparison_alt`, `07_athlete_style_comparison_alt`); in
`references/approved_pitch/` the twelve pitch pages `page-01.png` to `page-12.png`, the five scene images
`13_streetwear_game_flow.png`, `14_paddock.png`, `15_athlete_selection.png`, `16_start_grid.png`,
`17_live_race.png`, and `Fourward_Visual_Sales_Pitch.pdf`. `REFERENCES.md` gives the status and priority of each.
Open all 24 PNGs with the Read tool, a few per call, and note what you actually see. Also open the PDF with the
Read tool (`pages` parameter, a few pages per call) to confirm that it has twelve pages corresponding to the page
PNGs; if the tool cannot render it, record that fact and rely on the page PNGs.

Write `docs/VISUAL_REFERENCE_MAP.md`:
(a) one entry per PNG: file, status per `REFERENCES.md`, what it shows (composition, palette, UI elements,
athletes, environment layers), the screens of the 08 section 4 table it governs, the owning implementation phase
(08 section 7: HUD anchors and theme skeleton in phases 01–02, athletes in 07, Metro Madness in 08, interface and
broadcast in 09, regression in 10) and the in-engine captures that phase must produce;
(b) a table with all 13 rows of the 08 section 4 screen table (Splash, Paddock, Play/lobby, Character select,
Loading/intro, Start grid, Live race, Results, Module draft, Championship, Broadcast, Podium, Settings/tutorial)
and a table with all 5 areas of the 13 section 3 matrix (UI and HUD, Athletes, Metro Madness, Motion and VFX,
Performance), each mapped to its reference pages and required captures, including the minimum screenshot lists of
08 section 7 and 13 section 3;
(c) capture-setup conventions for later phases: 1920x1080 and 1280x720 captures plus an ultrawide layout check;
fixed camera, FOV, seed, lighting and game state per capture; file naming; storage in the capturing task's evidence
folder; side-by-side comparison with the matched reference at the same aspect ratio; the record of scene, commit,
seed, settings and command;
(d) the illustrative elements of the art that must not be implemented literally, each with the overriding
specification clause (for example LAP labels become RACE labels and checkpoint progress; example numbers, speeds,
standings and race counts are replaced by real state; illustrative glow and speed are not lighting or numeric
specifications: MASTER sections 1B and 8, 08 section 5).

Write `docs/ART_ASSET_PLAN.md`: for each asset category (the four athletes and their power boots; rig and animation
set; environment tiers A/B/C of 09 for each Metro Madness district; hazards and trains; props, crowd and sponsor
assets; UI theme, fonts and icons; module card art; VFX; audio, music and commentary voices) give the 09 tier or
budget class, the production approach using only the installed tools (Godot 4.8, Blender through
`tools/dev/blender`, ffmpeg) and original work, the owning phase, and the provenance and licence rule (original or
licensed only; recorded in `docs/ASSET_LICENSES.md` before use). Mark what cannot be produced within the mission's
permissions (no downloads, purchases or external generation services: for example licensed fonts, recorded voices,
licensed music) as blocked/external, with the fallback the specification allows. End with a section "Stress-scene
composition estimate": from the pitch pages that show the race from the rear camera (08 section 4 lists pages 2, 6
and 7 for the live race and page 5 for the start grid; `17_live_race.png` is the extracted scene), estimate what is
visible at once: facade modules per side, crowd stands and approximate spectator count, banners and gantries,
trains, skyline layers, racers and effects. Give each number with the page it was read from and label the table as
an estimate from concept art, not a measurement. Task 00-benchmark-harness uses it for its density presets.

Do not propose any change of art direction, scope or acceptance criteria, do not plan anything from the future
backlog, and do not modify the design pack.

**[RULES]** (task id `00-visual-reference-map`)

**Acceptance:**
1. `docs/VISUAL_REFERENCE_MAP.md` has one entry for each of the 24 reference PNGs with: status per `REFERENCES.md`,
   a description of what the image shows, the 08 section 4 screens it governs, the owning phase, and the in-engine
   captures that phase must produce.
2. Each of the 13 rows of the 08 section 4 screen table and each of the 5 areas of the 13 section 3 matrix is mapped
   to at least one reference and to its required captures; the minimum screenshot lists of 08 section 7 and 13
   section 3 are reproduced without omission.
3. Capture-setup conventions are defined: resolutions 1920x1080 and 1280x720 plus the ultrawide check; fixed
   camera, FOV, seed and game state; naming; storage; side-by-side comparison at matched aspect ratio; the recorded
   scene, commit, seed, settings and command.
4. The illustrative elements that must not be implemented literally are listed, each with the overriding
   specification clause (at least: LAP labels, example numbers and standings, an implied fixed race count,
   illustrative glow and speed).
5. `docs/ART_ASSET_PLAN.md` covers every asset category named in the task description with 09 tier, production
   approach using installed tools only, owning phase and provenance rule; assets that cannot be produced within the
   mission's permissions are marked blocked/external with the permitted fallback.
6. `docs/ART_ASSET_PLAN.md` ends with a "Stress-scene composition estimate" in which every number cites the pitch
   page it was read from and which is labelled as an estimate from concept art.
7. `images_inspected.md` lists all 24 PNGs as opened in this task, each with at least one factual observation
   visible in that image, and records the result of the PDF check (twelve pages corresponding to the page PNGs, or
   the reason it could not be opened).
8. The design pack is unmodified (`git status --short -- Fourward_Development_Pack_V5_3` prints nothing; logged);
   the documents propose no change of art direction, scope or acceptance criteria and present no future-backlog
   item as planned work; `docs/DEVELOPMENT_STATUS.md` has this task's row in the "Phase 00 task log".

**Evidence:** `EV/COMMANDS.md`, `EV/images_inspected.md`

---

## 3. `technical-plan` — class F0, major true, prereqs [`visual-reference-map`]

**Title:** Write the technical plan, architecture overview and roadmap

**Scope:** `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`,
`docs/DEVELOPMENT_STATUS.md`

**Spec refs:** `P/MASTER_PROMPT.md`, `P/01_FLOW_AND_MOVEMENT.md`, `P/02_UPGRADE_CATALOG.md`,
`P/03_METRO_MADNESS.md`, `P/04_MULTIPLAYER_AND_MATCH_FLOW.md`, `P/05_IMPLEMENTATION_PHASES.md`,
`P/06_BALANCE_AND_PLAYTEST.md`, `P/07_SPORTS_WORLD_AND_BROADCAST.md`, `P/08_APPROVED_ART_AND_UI.md`,
`P/09_PERFORMANCE_AND_ENVIRONMENT.md`, `P/11_AUTONOMOUS_DEVELOPMENT.md`, `P/12_GIT_BACKUP_AND_COMMITS.md`,
`P/13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`, `docs/plans/PHASE_00.md`, `docs/REPOSITORY_AUDIT.md`,
`docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`

**Description:**

Phase 00 deliverable (05; MASTER section 2): create the technical plan, architecture decisions, test strategy and
roadmap, and record assumptions and decisions before any game code exists. You are the "first architectural
session" of 11 section D: read the complete textual pack (`MASTER_PROMPT.md` and documents 01 to 09 and 11 to 13;
`10_FUTURE_BACKLOG.md` is not a requirement source), then `docs/REPOSITORY_AUDIT.md`,
`docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md` and `docs/plans/PHASE_00.md`. Use the reference map
instead of re-opening all images. This task writes documents only: no code and no `project.godot` change.

Facts to build on (confirm them in the audit before citing). Godot 4.8 stable (Steam editor build), GDScript.
Project settings: Forward+ renderer, D3D12 driver, Jolt Physics, stretch mode `canvas_items` with aspect `expand`,
no window size (the 2D canvas base is the engine default 1152x648), no input map, no autoloads, no add-ons (no
Steam binding). Reference PC: Intel i7-8700K (12 logical cores), 32 GB class RAM, NVIDIA RTX 3080 Ti, Windows 10
build 19045, 2560x1440 display at 165 Hz; it is the only machine. Headless runs are throttled to about 145
main-loop iterations per second, so tests step simulation logic directly instead of waiting on frames. The
supervisor's test check runs `godot --headless -s res://tests/run_all.gd` with no arguments and fails on a non-zero
exit or on any `SCRIPT ERROR:` or `Parse Error:` output.

Write `docs/TECHNICAL_PLAN.md` with: (1) an assumptions register `A-001`.. (each marked verified with its evidence,
or unverified); (2) a decision register `TD-001`.. (context, decision, alternatives considered, consequences,
status, evidence or specification link); (3) the technical approach for each phase 00 to 10 mapped to its 05 gate;
(4) the test strategy; (5) a risk register; (6) the external prerequisites. Later tasks append to the registers and
supersede entries with new ones; they never rewrite them.

Decisions that must be recorded (later Phase 00 tasks apply them, so be exact):
- simulation/presentation separation;
- fixed-tick deterministic simulation with tick-indexed inputs, action ids and seeded randomness, including the
  proposed simulation tick rate and how it relates to rendering at 120 FPS (labelled proposed where Phase 01 must
  confirm it by measurement);
- the authoritative movement and collision approach and the role of Jolt;
- track-local coordinates and progress along race stages;
- the host-authoritative networking seam with a transport interface (ENet as the development transport if the
  audit shows the classes exist; Steam adapter status: binding absent, external prerequisite);
- tunables as Resources; the autoload policy;
- the UI theme approach and the base UI resolution (08 section 3 requires a base 1920x1080 layout: state whether
  `display/window/size/viewport_width` and `viewport_height` are added to `project.godot`, to be applied by task
  00-executable-baseline);
- the performance architecture of 09 (three scenery tiers, instancing, residency, quality profiles);
- typed-GDScript enforcement: which project warning settings, if any, are raised, with exact setting names from the
  API reference. Constraint: `new_script.gd` must stay byte-identical and has an unused `delta` parameter, so no
  warning it triggers may become an error;
- the test architecture; debug and capture tooling;
- reference hardware: this PC is the reference PC; state its limits (the GPU is far above midrange, there is no
  lower-spec machine, and the agreement of a midrange and a lower-spec target with the owner stays open);
- the renderer entry "keep the existing Forward+ on D3D12 configuration pending the measured decision of task
  00-renderer-selection";
- the renderer selection protocol: adopt the default of `docs/plans/PHASE_00.md` section 7.5 or record a different
  rule with reasons. It is fixed here, before any measurement exists, and includes the incumbent, the materiality
  rule, the conditions to measure and the rule for a candidate that cannot start.

Write `docs/ARCHITECTURE.md`: the directory layout (starting from MASTER section 15 and the paths fixed in
`docs/plans/PHASE_00.md` section 7.1), module boundaries covering the systems listed in MASTER section 15, layer
dependency rules (what may depend on what; simulation never depends on presentation), the proposed typed interfaces
for tick-indexed input, state and events (GDScript signatures, labelled "proposed, implemented from Phase 01"), and
the phase that implements each module. Nothing unimplemented may be described as implemented.

Write `docs/DEVELOPMENT_ROADMAP.md`: phases 00 to 10 with deliverables and gates as in 05; the owning phase of each
of the 16 living documents required by MASTER section 16; the external prerequisites (Steam binding and accounts,
export templates, lower-spec hardware, licensed fonts, voices and music, human playtests) and what continues
without them. The future backlog appears only as "deferred, needs separate owner authorisation".

List every engine class, method, property, project setting and command-line flag you name in
`development/autonomy/evidence/00-technical-plan/api_checks.md` with the engine-docs file or the real command
output in which you found it. Stay within the approved scope: one map, no extra modes, no redesign; the numeric
values of the pack remain data-driven tunables.

**[RULES]** (task id `00-technical-plan`)

**Acceptance:**
1. `docs/TECHNICAL_PLAN.md` contains an assumptions register (`A-nnn`, each marked verified with evidence or
   unverified), a decision register (`TD-nnn` with context, decision, alternatives, consequences, status and
   evidence or specification link), the technical approach for phases 00 to 10 mapped to the 05 gates, the test
   strategy, a risk register and the external prerequisites.
2. The decision register covers every decision listed in the task description: simulation/presentation
   separation; fixed-tick deterministic simulation with the proposed tick rate and seeded randomness; movement and
   collision approach and the role of Jolt; track-local coordinates; networking seam and transport interface with
   Steam status; tunables as Resources; autoload policy; UI theme approach and base UI resolution; performance
   architecture per 09; typed-GDScript enforcement with exact setting names and the `new_script.gd` constraint;
   test architecture; debug and capture tooling; reference hardware and its limits; the renderer entry.
3. The renderer selection protocol is recorded as a decision containing the incumbent, a materiality rule
   expressed against the 8.33 ms frame budget, the conditions to measure, the rule for a candidate that cannot
   start, and the statement that task 00-renderer-selection applies it unchanged.
4. `docs/ARCHITECTURE.md` defines the directory layout, module boundaries covering the systems of MASTER section
   15, layer dependency rules, proposed typed interfaces for tick-indexed input, state and events (labelled
   proposed) and the implementing phase of each module; no unimplemented system is described as implemented.
5. `docs/DEVELOPMENT_ROADMAP.md` lists phases 00 to 10 with deliverables and gates consistent with 05, assigns each
   of the 16 living documents of MASTER section 16 to an owning phase, lists the external prerequisites, and
   presents no future-backlog item as planned work.
6. Every engine class, method, property, project setting and command-line flag named in the three documents
   appears in `api_checks.md` with the engine-docs file or command output in which it was found; no Steam API is
   described beyond the audit's finding.
7. The documents agree with `docs/REPOSITORY_AUDIT.md`, with the paths and definitions of `docs/plans/PHASE_00.md`
   section 7 and with the pack: no numeric value, rule or scope of the pack is changed, and any deliberate
   deviation is recorded as a decision with rationale.
8. Only files in this task's scope and evidence folder changed (`git status --short` logged); `tools/dev/import`
   exits 0; `docs/DEVELOPMENT_STATUS.md` has this task's row.

**Evidence:** `EV/COMMANDS.md`, `EV/api_checks.md`

---

## 4. `executable-baseline` — class F0, major true, prereqs [`technical-plan`]

**Title:** Create the test entry point and a minimal runnable main scene

**Scope:** `tests/**`, `scenes/boot/**`, `scripts/boot/**`, `project.godot`, `docs/TESTING_GUIDE.md`,
`docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`

**Spec refs:** `P/05_IMPLEMENTATION_PHASES.md`, `docs/plans/PHASE_00.md`, `docs/TECHNICAL_PLAN.md`,
`docs/ARCHITECTURE.md`

**Description:**

Gate criteria: "Executable baseline: the project imports and a minimal main scene runs headless and rendered
without errors" and "Existing project preserved". Create the two things every later task depends on: the automated
test entry point `tests/run_all.gd` and a runnable project with a main scene. Read `docs/TECHNICAL_PLAN.md` and
`docs/ARCHITECTURE.md` first and follow their decisions (test architecture, typed-GDScript policy, base resolution,
any project setting they assign to this task).

Facts (verified by the planning sessions). `tools/dev/run_tests` runs
`godot --headless --path . -s res://tests/run_all.gd` plus any arguments you pass. After every session the
supervisor runs the import check and then the same test command with no arguments (30-minute limit) and fails the
task on a non-zero exit code or on any `SCRIPT ERROR:` or `Parse Error:` text in the output. A script run with `-s`
must extend SceneTree (or MainLoop). User arguments after `--` are read with `OS.get_cmdline_user_args()`. A
headless run reports `DisplayServer.get_name() == "headless"` (it still reports the d3d12 driver and a 64x64 root
window) and is throttled to about 145 main-loop iterations per second. Scene targets work in both wrappers:
`tools/dev/godot --headless res://<scene>.tscn -- <args>` and
`tools/dev/capture res://<scene>.tscn --resolution 1920x1080 -- <args>` (capture always adds
`--rendering-driver d3d12` and opens a real window, so it needs an unlocked desktop). A viewport capture works
with `await RenderingServer.frame_post_draw`, then `get_viewport().get_texture().get_image().save_png(path)`. No
third-party test framework can be downloaded: write a small in-repo harness.

Build:
1. Test harness in `tests/harness/` with entry point `tests/run_all.gd`: it discovers suites named
   `tests/<area>/test_*.gd`, runs synchronous and awaitable tests, enforces a per-test timeout, supports
   `-- --filter=<text>`, prints one line per failure with suite and test name, prints a final line
   `TESTS_SUMMARY suites=<n> tests=<n> failed=<n>` and quits with exit code 0 only if nothing failed. A suite that
   fails to load counts as a failure. Failures are reported through the harness, never through `assert()` or
   `push_error()`. A deliberately failing fixture runs only with `-- --self-test-fail` and proves the non-zero
   exit.
2. Main scene `scenes/boot/boot.tscn` with script `scripts/boot/boot.gd`: an engineering boot placeholder (project
   name, engine version, renderer and a visible "engineering placeholder" label). It is not production UI and not
   the splash screen of the specification. With the user argument `--smoke-frames=<n>` it runs n frames, prints one
   line starting with `BOOT_OK` (frames, display server name, rendering method, root size) and quits with exit code
   0; with `--capture=<res path>.png` it also saves a viewport capture before quitting (skipped when headless).
   Without arguments it stays open, so the game remains launchable.
3. `project.godot`: add `application/run/main_scene="res://scenes/boot/boot.tscn"` and only settings that a
   `TD-nnn` decision in `docs/TECHNICAL_PLAN.md` assigns to this task. Additions only: the ten original lines stay
   unchanged. Insert each new key where the editor itself would write it (`run/main_scene` directly after
   `config/name`) so that an editor save does not reorder the file; after editing run `tools/dev/import` and check
   `git diff -- project.godot`. `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid` and
   `.editorconfig` stay byte-identical; `new_script.gd` has an unused `delta` parameter, so no warning it triggers
   may be made an error.
4. Tests: harness self-tests (pass, fail, async, timeout, filter and load-failure paths, exercised without failing
   the default run); `tests/project/` preservation tests asserting the ten original project settings
   (`application/config/name` "Fourward"; `application/config/features` containing "4.8" and "Forward Plus";
   `application/config/icon` "res://icon.svg"; `display/window/stretch/mode` "canvas_items";
   `display/window/stretch/aspect` "expand"; `gui/common/auto_focus_strategy` 1;
   `input_devices/joypads/ignore_joypad_on_unfocused_application` true; `physics/3d/physics_engine`
   "Jolt Physics"; `rendering/rendering_device/driver.windows` "d3d12";
   `rendering/lights_and_shadows/multi_bounce_occlusion/enabled` true) and the SHA-256 of `icon.svg` and
   `new_script.gd` (`FileAccess.get_sha256`; take the expected values from the unmodified files after confirming
   that `git diff d8ccdcf` is empty for them); a boot test that instantiates the boot scene inside the test run and
   checks that the main-scene setting points to an existing scene.
5. `docs/TESTING_GUIDE.md`: the commands actually run, how to add a suite, the rules (deterministic and seeded,
   step logic directly instead of waiting on frames, time budgets, no `assert()` for failures, output markers) and
   what you observed about autoload and `class_name` availability under `-s`.

If a decision of the technical plan cannot be applied as written, append a superseding `TD` entry with the reason
to `docs/TECHNICAL_PLAN.md` (append only). Rendered runs need an unlocked desktop: if a rendered run cannot open a
window, do not substitute a headless result; record the output and return status blocked with kind hardware.

**[RULES]** (task id `00-executable-baseline`)

**Acceptance:**
1. `tools/dev/run_tests` exits 0 and prints `TESTS_SUMMARY suites=<n> tests=<n> failed=0` covering at least the
   harness self-tests, the boot test and the project-preservation tests, with no `SCRIPT ERROR:` or `Parse Error:`
   text; the real output is stored in `run_tests.log`; the run takes under 60 seconds (time logged).
2. `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` exits non-zero and its output names
   the failing fixture (stored in `self_test_fail.log`); a harness self-test proves that a suite which fails to
   load is counted as a failure.
3. The runner supports awaitable tests, a per-test timeout and `-- --filter=<text>`; each is exercised by a
   self-test or a logged command.
4. `git diff d8ccdcf -- project.godot` shows added lines only, including
   `run/main_scene="res://scenes/boot/boot.tscn"`; every other added setting is named by a `TD-nnn` entry in
   `docs/TECHNICAL_PLAN.md`; `git diff d8ccdcf -- icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
   is empty; both diffs are logged, and a `tools/dev/import` run afterwards leaves `project.godot` unchanged.
5. `tools/dev/godot --headless -- --smoke-frames=120` exits 0 and prints a `BOOT_OK` line with no `ERROR:`,
   `SCRIPT ERROR:` or `Parse Error:` line (output stored in `boot_headless.log`).
6. `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png`
   exits 0 with a `BOOT_OK` line and no error line; `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120`
   (main scene taken from the project setting, rendered) also exits 0 with `BOOT_OK`; both outputs are stored in
   `boot_rendered.log`; `boot_1080p.png` is 1920x1080 and shows the boot placeholder (opened and described by the
   worker).
7. `tests/project/` asserts the ten original settings and the SHA-256 of `icon.svg` and `new_script.gd`, and these
   tests pass.
8. `docs/TESTING_GUIDE.md` documents the commands actually run, how to add a suite, the determinism, headless,
   time-budget and output-marker rules, and the observed autoload and `class_name` behaviour under `-s`.
9. The boot scene contains no gameplay and no production UI and is labelled an engineering placeholder on screen
   and in the docs; all GDScript added is statically typed as the technical plan's policy requires;
   `docs/DEVELOPMENT_STATUS.md` has this task's row.

**Evidence:** `EV/COMMANDS.md`, `EV/run_tests.log`, `EV/self_test_fail.log`, `EV/boot_headless.log`,
`EV/boot_rendered.log`, `EV/boot_1080p.png`

---

## 5. `benchmark-harness` — class F2, major true, prereqs [`executable-baseline`]

**Title:** Build the benchmark harness and layered greybox stress corridor

**Scope:** `scripts/benchmark/**`, `scenes/benchmark/**`, `resources/benchmark/**`, `tests/benchmark/**`,
`docs/BENCHMARKING.md`, `docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`

**Spec refs:** `P/09_PERFORMANCE_AND_ENVIRONMENT.md`, `P/01_FLOW_AND_MOVEMENT.md`,
`P/05_IMPLEMENTATION_PHASES.md`, `docs/plans/PHASE_00.md`, `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`,
`docs/TESTING_GUIDE.md`, `docs/ART_ASSET_PLAN.md`

**Description:**

Gate criterion: "Repeatable benchmark plan and profiling setup exist: a benchmark/stress scene plus script
producing the 09 metrics". Build the measuring instrument. The measurements themselves are taken by tasks
00-renderer-selection and 00-performance-baseline, which rely on the interface below exactly as written. Read
`docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/TESTING_GUIDE.md`, `docs/ART_ASSET_PLAN.md` (section
"Stress-scene composition estimate") and `docs/plans/PHASE_00.md` section 7.4 first. `tests/run_all.gd` and
`tests/harness/` are not in your scope: add suites under `tests/benchmark/` only.

Scene: `res://scenes/benchmark/benchmark.tscn`, code in `scripts/benchmark/`, data in `resources/benchmark/`. It
builds, procedurally and deterministically from a seed, a greybox corridor from the layers that 09 names for a
stress corridor: `track` (five lanes 2.2 m wide with barriers and static collision; tier A), `facades` (shallow
building shells on both sides with shared materials; tier B), `crowd` (spectator stands with a spatially chunked
MultiMesh crowd; tier B), `skyline` (layered distant silhouette cards; tier C), `train` (one moving train with a
collision body, animated by time), `racers` (four placeholder capsule racers in the athlete colours #EF4444,
#A855F7, #FACC15, #38BDF8, moved by time, no gameplay) and `fx` (capped particle emitters such as trails and
sparks). One directional light with shadows and an environment belong to the base. A camera follows the lane
centre like the game camera of MASTER section 6 (7 to 9 m behind, 4 to 5 m above, vertical FOV 60 to 65 degrees,
pitched 15 to 22 degrees down). Camera, racers and train move as functions of elapsed time at the 18 m/s speed cap
(01), so every run covers the same path in the same time whatever its frame rate; the corridor is long enough, or
recycles, so that any duration is valid. Greybox only: no production art, no UI beyond an optional debug label, no
gameplay systems, no change to `project.godot`.

Interface (user arguments after `--`; the names are fixed):
- `--preset=<name>`: `representative` (densities from the estimate in `docs/ART_ASSET_PLAN.md`) and `heavy` (twice
  the representative scenery density) must exist as data in `resources/benchmark/`;
- `--layers=<csv>`: subset of `track,facades,crowd,skyline,train,racers,fx` (default all);
- `--density=<float>`: multiplier on the preset's scenery instance counts (default 1.0);
- `--quality=<high|medium|low>`: provisional quality profile applied at run time (default `high`); the profiles
  are data, labelled provisional, and list exactly which viewport and environment settings they change;
- `--render-scale=<float>`: sets `Viewport.scaling_3d_scale` (default 1.0; 2.0 is the four-times-pixel GPU-load
  proxy);
- `--seed=<int>` (fixed default); `--warmup=<seconds>` (default 5); `--duration=<seconds>` (default 20);
- `--run-kind=<cold|warm>` (a label); `--label=<text>`; `--out=<path>.json`; `--capture=<path>.png` (capture at a
  fixed scenario time); `--raw-samples` (also store per-frame samples).
The scene sets VSync off and `Engine.max_fps = 0` itself, measures, writes the JSON, prints exactly one line
starting with `BENCH_RESULT` with the headline numbers and quits with exit code 0. On an invalid argument it
prints `BENCH_ERROR <reason>` and quits non-zero.

Metrics (definitions in `docs/plans/PHASE_00.md` section 7.4): per-frame time from `Time.get_ticks_usec()`
differences in the measured interval (`Performance.TIME_PROCESS` is a per-second maximum and is not a frame time);
mean, median, p95, p99 (nearest rank: `sorted[ceil(p*N)-1]`) and max; 1% low FPS = 1000 / mean of the slowest
`ceil(0.01*N)` frame times in ms; hitch counts above 33 ms and above 50 ms; a coarse frame-time histogram; render
CPU ms = `RenderingServer.viewport_get_measured_render_time_cpu` + `get_frame_setup_time_cpu`, render GPU ms =
`viewport_get_measured_render_time_gpu` (enable `viewport_set_measure_render_time`; CPU and GPU times are never
added); physics time; draw calls, primitives and objects in frame; node count; collider and physics-object counts;
static memory; video, texture and buffer memory; pipeline compilations; a start-up record (time to scene ready,
composition build time, first frame, worst warm-up frame, pipeline compilations during warm-up); a composition
record (instance counts per layer, mesh surfaces, distinct materials, lights and shadow-casting lights, particle
emitters and particle count, collision shapes, composition hash); and the context: CPU name and core count, RAM,
OS version, GPU name and driver version, engine version and build type (`OS.is_debug_build`), rendering method and
driver, window and root viewport size, screen refresh rate, VSync mode, max_fps, window focus, quality settings,
render scale, preset, layers, density, seed, run kind, label and user arguments. Network rates are present as
"not applicable in Phase 00". Every record carries `valid_render_measurement`: a run under `--headless`
(`DisplayServer.get_name() == "headless"`), or one whose window drew nothing, is marked false with the reason and
is never presented as a rendering measurement. Results stay small and contain no personal data: no path outside
`res://`, no user or machine name, no unique id.

Tools (SceneTree scripts in `scripts/benchmark/tools/`, run with
`tools/dev/godot --headless -s <script> -- <args>`): a comparison tool that reads two result files, or one result
and a machine-readable budget file, prints a table of deltas and exits non-zero on a budget breach; an index tool
that reads a folder of result files and writes `INDEX.md` listing every run (file, label, renderer, preset,
layers, density, quality, render scale, run kind, validity, headline numbers) and, per configuration, the median
and min–max of the warm runs.

Tests under `tests/benchmark/` run headless inside `tests/run_all.gd`, so they step logic directly and never wait
for real benchmark durations: statistics against hand-computed fixtures; argument parsing; determinism (same seed
and preset give the same composition hash and counts, another seed changes the hash); layer toggles; the JSON
schema of a result; the headless validity flag; the comparison and index tools.

`docs/BENCHMARKING.md` is the repeatable procedure: the metric-to-API table; the formulas; the canonical command
for each renderer candidate (Forward+ on D3D12:
`tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>`; Mobile
on D3D12: the same with `--rendering-method mobile` before the `--`; Forward+ on Vulkan:
`tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>`;
Compatibility on OpenGL:
`tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>`);
cold runs (engine flag `--clear-shader-cache` before the `--`; the GPU driver's own cache cannot be cleared by a
worker, which is a stated limit); warm repeats; the aggregation rule; the result storage convention; the profiling
setup (what the harness instruments; the engine flag `--gpu-profile` for a per-pass GPU breakdown; the interactive
Godot profiler and platform GPU/CPU profilers are not usable unattended); the exported-build procedure and its
status (results are then written to `user://` or an absolute path; workers cannot launch an exported binary); the
limits of the greybox corridor; and how the five steps of the 09 benchmark and gate process map to phases.

List each engine API you use in `development/autonomy/evidence/00-benchmark-harness/api_checks.md` with the
engine-docs file where you found it. If a decision of the technical plan cannot be applied as written, append a
superseding `TD` entry to `docs/TECHNICAL_PLAN.md` (append only). Rendered runs need an unlocked desktop: if a
window cannot open, return status blocked with kind hardware instead of reporting headless numbers.

**[RULES]** (task id `00-benchmark-harness`)

**Acceptance:**
1. `res://scenes/benchmark/benchmark.tscn` builds the seeded greybox corridor with the seven layers
   `track,facades,crowd,skyline,train,racers,fx` and the follow camera of MASTER section 6 moving at 18 m/s by
   elapsed time, and accepts every argument of the interface in the task description; `project.godot` is not
   changed by this task (`git diff HEAD -- project.godot` empty, logged).
2. `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --run-kind=warm --label=smoke --out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.png`
   exits 0 and prints one `BENCH_RESULT` line; the JSON records root viewport 1920x1080, VSync off, max_fps 0,
   `valid_render_measurement` true and non-null values for frame-time mean, median, p95, p99 and max, 1% low FPS,
   hitches over 33 ms and over 50 ms, render CPU ms, render GPU ms, physics time, draw calls, primitives, node
   count, collider counts, static memory, video/texture/buffer memory, pipeline compilations, the start-up record,
   the composition record and the full context record; network rates are present as not applicable.
3. `bench/smoke_representative.png` is 1920x1080 and shows every layer (opened and described by the worker); a
   `--layers=track` run stored as `bench/smoke_track_only.json` reports fewer draw calls and fewer primitives than
   the full run.
4. A repeat with the same seed and preset (`bench/smoke_representative_repeat.json`) has the same composition hash
   and identical composition counts as `bench/smoke_representative.json`; a unit test shows that a different seed
   changes the hash.
5. The statistics are unit-tested against hand-computed fixtures using the definitions of
   `docs/plans/PHASE_00.md` section 7.4; argument-parsing, determinism, layer-toggle, JSON-schema, validity-flag
   and tool tests run headless under `tests/run_all.gd`; `tools/dev/run_tests` exits 0 in under 120 seconds without
   `SCRIPT ERROR:` or `Parse Error:` (output in `run_tests.log`).
6. A headless run of the benchmark scene (logged) produces a result marked `valid_render_measurement` false with a
   reason, and the index tool labels it invalid.
7. The comparison tool prints a delta table for two result files and exits non-zero when a result breaches a
   budget file (both shown by logged commands and covered by unit tests); the index tool, run on this task's
   `bench/` folder, wrote `bench/INDEX.md` listing every run file.
8. One short run with the engine flag `--gpu-profile` was executed, and an excerpt of its real output (or the
   recorded fact that it printed no profile) is stored in `gpu_profile_excerpt.log`.
9. `docs/BENCHMARKING.md` contains every item listed for it in the task description, and each engine API it names
   is listed in `api_checks.md` with the engine-docs file where it was found.
10. Result files and documents contain no personal data and no path outside `res://`; the corridor is greybox only
    (no production art, UI or gameplay systems); all GDScript is statically typed as the technical plan's policy
    requires; `docs/DEVELOPMENT_STATUS.md` has this task's row.

**Evidence:** `EV/COMMANDS.md`, `EV/api_checks.md`, `EV/run_tests.log`, `EV/gpu_profile_excerpt.log`,
`EV/bench/smoke_representative.json`, `EV/bench/smoke_representative.png`,
`EV/bench/smoke_representative_repeat.json`, `EV/bench/smoke_track_only.json`, `EV/bench/INDEX.md`

---

## 6. `renderer-selection` — class F2, major true, prereqs [`benchmark-harness`]

**Title:** Compare renderers on the stress corridor and record the renderer decision

**Scope:** `docs/RENDERER_DECISION.md`, `docs/TECHNICAL_PLAN.md`, `docs/BENCHMARKING.md`,
`docs/DEVELOPMENT_STATUS.md`, `project.godot`, `tests/project/**`, `scripts/benchmark/**`, `scenes/benchmark/**`,
`resources/benchmark/**`, `tests/benchmark/**`

**Spec refs:** `P/09_PERFORMANCE_AND_ENVIRONMENT.md`, `P/08_APPROVED_ART_AND_UI.md`,
`P/05_IMPLEMENTATION_PHASES.md`, `docs/plans/PHASE_00.md`, `docs/BENCHMARKING.md`, `docs/TECHNICAL_PLAN.md`,
`docs/VISUAL_REFERENCE_MAP.md`

**Description:**

Phase 00 deliverable (05): select the renderer. 09: "Compare compatible renderers and target hardware in Phase
00/01, using the actual approved visual requirements and a representative stress scene. Do not assume a renderer
switch alone improves performance. Avoid rewriting working systems without measured justification." Measure the
four candidates on the benchmark corridor, apply the selection protocol recorded in `docs/TECHNICAL_PLAN.md`
unchanged, and write `docs/RENDERER_DECISION.md`. Read `docs/BENCHMARKING.md`, the protocol decision in
`docs/TECHNICAL_PLAN.md`, `docs/VISUAL_REFERENCE_MAP.md` and `docs/plans/PHASE_00.md` sections 7.4 and 7.5 first.

Candidates and command forms (all four started on this PC in the planning sessions without any change to
`project.godot`):
1. Forward+ on D3D12, the existing project configuration and the incumbent:
   `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>`
2. Mobile on D3D12:
   `tools/dev/capture res://scenes/benchmark/benchmark.tscn --rendering-method mobile --resolution 1920x1080 --disable-vsync -- <args>`
3. Forward+ on Vulkan:
   `tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>`
4. Compatibility on OpenGL:
   `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>`

`tools/dev/capture` always passes `--rendering-driver d3d12`. This is a tooling constraint to weigh: a project
default on another driver would differ from what the capture wrapper uses for visual evidence, and workers cannot
change `tools/dev`.

Measurements. Three conditions: (A) `--preset=representative`; (B) `--preset=heavy`; (C) `--preset=heavy
--render-scale=2.0`, a labelled GPU-load proxy and not a lower-spec measurement. For each candidate and condition:
one cold run (engine flag `--clear-shader-cache` before the `--`, and `--run-kind=cold`) and at least three warm
runs (`--run-kind=warm`), all with `--quality=high --warmup=5 --duration=20` and the same seed, written with
`--out=res://development/autonomy/evidence/00-renderer-selection/bench/<candidate>_<condition>_<kind><n>.json`.
Check in each result that the recorded rendering method and driver are the intended candidate and that the root
viewport is 1920x1080 with VSync off. Keep every result file, including failed, invalid and outlier runs, and label
them; never report a headless or invalid run as a measurement. If a candidate cannot start or cannot complete a
condition (for example if render scale 2.0 is unsupported), record the exact output and treat it as the protocol
says; do not drop it silently. Avoid other load on the machine during runs and note anything that disturbed a run.
Generate `bench/INDEX.md` with the index tool. Capture each candidate at the same scenario moment
(`--capture=res://development/autonomy/evidence/00-renderer-selection/captures/<candidate>.png` on a condition A
warm run), open the PNGs and describe the visible differences.

Write `docs/RENDERER_DECISION.md`: the candidates and exact commands; the reference PC and engine build; per
condition a table of warm-run medians with min–max spread (frame-time mean, p95, p99, 1% low FPS, render CPU ms,
render GPU ms, draw calls, video memory) and the cold-run observations (start-up, first frames, pipeline
compilations); a capability comparison against what the approved look and 09 need (anti-aliasing options,
directional shadows, glow kept under control, MultiMesh instancing, visibility ranges and mesh LOD, occlusion
culling, baked lightmaps, stylised shading with custom shaders, emissive signage, particles, 3D resolution
scaling), each claim marked "verified" with its evidence (a run, a capture or the engine API reference) or
"unverified"; the capture-wrapper constraint; the application of the protocol step by step with the numbers; the
decision, its justification and consequences; and the conditions under which Phase 01 must repeat the comparison
on its representative corridor (09 says Phase 00/01). The frame times of a greybox corridor on a GPU far above
midrange are small: judge differences against the 8.33 ms budget as the protocol says, not as percentages, and do
not claim that the game meets any target.

Apply the result. If the incumbent stays, `project.godot` is not touched. If the protocol selects another
candidate, record a `TD-nnn` decision, change `project.godot` minimally, update `tests/project/` so that the
preservation tests assert the decided values, and re-run import, tests and the boot scene. In both cases append the
decision (or its confirmation), with a link to `docs/RENDERER_DECISION.md`, to the register in
`docs/TECHNICAL_PLAN.md` (append only). The benchmark code is in scope only to fix a defect that blocks
measurement: log each fix, cover it with a test, repeat every run it affects, and document any procedure change in
`docs/BENCHMARKING.md`. Rendered runs need an unlocked desktop: if windows cannot open, return status blocked with
kind hardware.

**[RULES]** (task id `00-renderer-selection`)

**Acceptance:**
1. For each of the four candidates and each of the three conditions (representative; heavy; heavy at render scale
   2.0) there are one cold run and at least three warm runs at root viewport 1920x1080, VSync off and uncapped,
   whose recorded renderer and driver match the candidate, or else the exact logged output showing that the
   candidate could not run that condition; `bench/INDEX.md` lists every run file with candidate, condition,
   cold/warm, validity and headline numbers; failed, invalid and outlier runs are kept and labelled.
2. Each candidate that starts has a capture of the same scenario moment under `captures/`, and the decision
   document describes the visible differences found by opening them.
3. `docs/RENDERER_DECISION.md` contains: candidates and exact commands; reference PC and engine build;
   per-condition tables of warm-run medians with min–max spread (frame-time mean, p95, p99, 1% low FPS, render CPU
   ms, render GPU ms, draw calls, video memory); cold-run observations; the capability comparison with every claim
   marked verified (evidence cited) or unverified; the capture-wrapper D3D12 constraint; the decision, its
   justification and consequences; and the conditions for repeating the comparison in Phase 01.
4. The decision applies the protocol recorded in `docs/TECHNICAL_PLAN.md` step by step with the measured numbers
   and without changing it; the incumbent Forward+ on D3D12 is replaced only if the protocol's conditions are met.
5. Every number in the decision tables can be re-derived from the JSON files listed in `bench/INDEX.md`.
6. If `project.godot` changed: a `TD-nnn` records the change with its measurements, `tests/project/` asserts the
   decided values, and import, tests and the boot runs pass (logged). If it did not change:
   `git diff HEAD -- project.godot` is empty (logged).
7. `docs/TECHNICAL_PLAN.md` has an appended renderer decision entry that links `docs/RENDERER_DECISION.md`;
   earlier register entries are not rewritten (`git diff HEAD -- docs/TECHNICAL_PLAN.md` shows additions only).
8. No statement claims that the game meets its performance targets; conclusions are limited to the greybox
   corridor on the reference PC with the editor binary; `tools/dev/import` and `tools/dev/run_tests` exit 0
   (logged); `docs/DEVELOPMENT_STATUS.md` has this task's row.

**Evidence:** `EV/COMMANDS.md`, `EV/bench/INDEX.md`, `EV/captures/*.png`

---

## 7. `performance-baseline` — class F2, major true, prereqs [`renderer-selection`]

**Title:** Measure the Phase 00 baseline and write performance budgets and the first report

**Scope:** `docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md`, `docs/BENCHMARKING.md`,
`docs/KNOWN_ISSUES.md`, `docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`, `export_presets.cfg`,
`builds/**`, `project.godot`, `scripts/benchmark/**`, `scenes/benchmark/**`, `resources/benchmark/**`,
`tests/benchmark/**`

**Spec refs:** `P/09_PERFORMANCE_AND_ENVIRONMENT.md`, `P/05_IMPLEMENTATION_PHASES.md`,
`P/13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`, `docs/plans/PHASE_00.md`, `docs/BENCHMARKING.md`,
`docs/RENDERER_DECISION.md`, `docs/TECHNICAL_PLAN.md`

**Description:**

Phase 00 deliverable (05): record the baseline and the performance budgets. Gate: "`docs/PERFORMANCE_BUDGETS.md`
and a first `docs/PERFORMANCE_REPORT.md` entry from real measurements on the reference PC". 09: "Set measured
scene-specific budgets for draw calls, triangles, materials, texture memory, lights/shadows, particles and active
nodes from the stress prototype, not arbitrary universal limits. Reserve headroom for all four athletes, UI, audio
and card effects." Measure the benchmark corridor on the renderer configuration selected in
`docs/RENDERER_DECISION.md`, then write the budgets and the first report entry. Read `docs/BENCHMARKING.md`,
`docs/RENDERER_DECISION.md`, `docs/TECHNICAL_PLAN.md` and `docs/plans/PHASE_00.md` sections 7.4 and 7.6 first.

Run plan. Use the command form of the selected configuration from `docs/BENCHMARKING.md`; root viewport 1920x1080
unless stated, VSync off, `--warmup=5 --duration=20`, fixed seed, results under
`development/autonomy/evidence/00-performance-baseline/bench/`, at least three warm runs for every configuration:
1. layers, cumulative on the representative preset: `track`; then adding `facades`, `crowd`, `skyline`, `train`,
   `racers`, `fx` one at a time;
2. quality profiles high, medium and low on the representative preset, each with one additional cold run (engine
   flag `--clear-shader-cache`);
3. resolutions 1280x720 and 1920x1080 on the representative preset;
4. the four-times-pixel proxy `--render-scale=2.0` on the representative and heavy presets, labelled as a GPU-load
   proxy and never as lower-spec hardware;
5. a density sweep on the recommended quality profile: `--density` doubling from 0.5, run at render scale 1.0 and
   again at 2.0, each until the warm-run median p99 frame time exceeds the unreserved share of the 8.33 ms budget
   or until a safety stop that you state before starting (for example a memory limit or a run that takes too
   long). If the limit is not reached, say "capacity not reached".
Keep every result file including failed, invalid and outlier runs; generate `bench/INDEX.md` with the index tool;
never report headless or invalid runs as measurements.

`docs/PERFORMANCE_BUDGETS.md`:
(a) the 09 targets copied unmodified: 120 FPS (8.33 ms) at 1080p on the reference PC with 1% low of at least 90
FPS on a visually faithful recommended preset; at least stable 60 FPS (16.67 ms) with 1% low of at least 50 FPS on
a documented lower-spec configuration, marked unverified/external because no second machine exists;
(b) the exact reference PC record copied from the result files: CPU, GPU, RAM, OS build, GPU driver, Godot version
and build type, renderer and driver, resolution, quality profile, display refresh and frame cap, test method;
plus the statements that the GPU is far above midrange and that the agreement of a representative midrange PC and
a lower-spec target with the owner is open;
(c) the metric definitions (or a link to `docs/BENCHMARKING.md`);
(d) the share of the frame budget reserved for what the corridor does not contain (four animated athletes,
gameplay simulation, UI, audio, card effects, networking), recorded as an assumption `A-nnn` appended to
`docs/TECHNICAL_PLAN.md`;
(e) the scene budgets, derived as `docs/plans/PHASE_00.md` section 7.6 prescribes: for draw calls, primitives
(triangles), materials, texture and video memory, lights and shadow-casting lights, particles, active nodes and
colliders, the counted value at the highest density that stays inside the unreserved share both at 1920x1080 and
at render scale 2.0, each citing its result files, with the representative composition beside it and nothing
extrapolated;
(f) every budget labelled provisional, with the condition under which Phase 01's representative corridor confirms
or refines it by the same method;
(g) change control: budgets are never relaxed to pass a gate; a regression is fixed or the gate is recorded as
blocked (09).
Also write the machine-readable budget file in `resources/benchmark/` and run the comparison tool with a
representative result against it.

`docs/PERFORMANCE_REPORT.md`: the first dated entry, tied to the commit hash from `git rev-parse HEAD` with the
note that the working tree also held this task's uncommitted files: hardware and configuration; method (link);
cold and warm results separately; the layer-by-layer table; the quality-profile table; 720p and 1080p; the proxy;
the density sweep; whether the CPU or the GPU limits the frame in each regime, argued from render CPU ms, render
GPU ms and the response of frame time to resolution and render scale; the comparison of the representative
composition against each budget; open issues; and an explicit list of what is unverified, blocked or not
applicable yet: exported build, lower-spec hardware, platform GPU/CPU profilers and the interactive Godot profiler,
network rates, full race and championship scenarios, load stalls and race-to-race memory growth (not measurable
before those systems exist). Conclusions are limited to the greybox corridor on the reference PC with the editor
binary; do not state that the game meets its targets.

Exported build (09: "Benchmark actual exported builds, not solely the editor"): make the status a fact. Write an
empty `builds/.gdignore` (`builds/` is git-ignored), write `export_presets.cfg` with one Windows Desktop preset
named exactly `Windows Desktop` (no credentials, no absolute paths), then run
`tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_bench.exe` and store the real
output in `export_attempt.log`. If export templates are missing the command fails: record BLOCKED with the exact
message. If it succeeds, record what was produced; you still may not start the exported binary (only `tools/dev`
wrappers may be run; never launch it through `OS.execute`, a script or any other route), so exported-build
benchmarks stay BLOCKED until the owner provides an approved way to run them. Do not download or install anything.
`project.godot` is in scope only so that you can undo a rewrite made by the editor during the export attempt: at
the end `git diff HEAD -- project.godot` must be empty. Update `docs/KNOWN_ISSUES.md` with the outcome, and
`docs/BENCHMARKING.md` if the procedure changed. The benchmark code is in scope only to fix a defect that blocks
measurement (log the fix, add a test, repeat the affected runs). Rendered runs need an unlocked desktop: if windows
cannot open, return status blocked with kind hardware.

**[RULES]** (task id `00-performance-baseline`)

**Acceptance:**
1. `docs/PERFORMANCE_BUDGETS.md` states the 09 targets unmodified (reference: 120 FPS / 8.33 ms at 1080p with 1%
   low of at least 90 FPS; lower-spec: 60 FPS / 16.67 ms with 1% low of at least 50 FPS, marked
   unverified/external), the exact reference-PC record matching the JSON context records (CPU, GPU, RAM, OS build,
   GPU driver, Godot version and build type, renderer and driver, resolution, quality profile, display refresh and
   cap, test method), the metric definitions, the open midrange and lower-spec agreement, and the rule that budgets
   are never relaxed to pass a gate.
2. Every scene budget (draw calls, primitives, materials, texture and video memory, lights and shadow-casting
   lights, particles, active nodes, colliders) is derived as the task description prescribes, cites the result
   files it comes from, shows the representative composition beside it, states the reserved headroom as an `A-nnn`
   assumption recorded in `docs/TECHNICAL_PLAN.md`, and is labelled provisional with the Phase 01 confirmation
   condition; no budget is extrapolated beyond measured runs.
3. A machine-readable budget file exists in `resources/benchmark/`, and the comparison tool was run with a
   representative result against it (command and output logged).
4. `docs/PERFORMANCE_REPORT.md` has a first dated entry tied to a commit hash, containing: hardware and
   configuration, method reference, cold and warm results separately, the layer-by-layer table, the three quality
   profiles, 720p and 1080p, the labelled four-times-pixel proxy, the density sweep, the CPU-versus-GPU bottleneck
   analysis, the comparison against each budget, open issues, and the explicit unverified/blocked/not-applicable
   list (exported build, lower-spec hardware, profilers, network rates, full race and championship, load stalls
   and memory growth).
5. All reported numbers trace to JSON files listed in `bench/INDEX.md`: at least three warm runs per reported
   configuration, medians with min–max spread, cold runs reported separately, all raw runs kept.
6. The exported-build status is a fact: `export_presets.cfg` has a `Windows Desktop` preset without credentials or
   absolute paths, the export command was run and its real output is in `export_attempt.log`, and the report states
   the exported-build benchmark as BLOCKED with the exact missing prerequisites (or gives results measured through
   an approved wrapper, if one exists); no exported binary was started by any other route.
7. No statement claims that the game meets its targets; conclusions are limited to the greybox corridor on the
   reference PC with the editor binary (build type recorded); the lower-spec target is reported as unverified.
8. `git diff HEAD -- project.godot` is empty (logged); `docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md`
   (task-log row) are updated; `tools/dev/import` and `tools/dev/run_tests` exit 0 (logged).

**Evidence:** `EV/COMMANDS.md`, `EV/bench/INDEX.md`, `EV/export_attempt.log`

---

## 8. `status-docs` — class F0, major false, prereqs [`performance-baseline`]

**Title:** Finalise Phase 00 status, known issues and README for the gate

**Scope:** `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md`

**Spec refs:** `P/05_IMPLEMENTATION_PHASES.md`, `P/09_PERFORMANCE_AND_ENVIRONMENT.md`,
`P/11_AUTONOMOUS_DEVELOPMENT.md`, `P/13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`, `docs/plans/PHASE_00.md`,
`docs/BENCHMARKING.md`

**Description:**

Close Phase 00 for its acceptance gate. The gate reviewer, a fresh independent session, checks eight criteria:
(G1) existing project preserved (original `project.godot` settings, icon and files intact unless a recorded
decision changes them); (G2) executable baseline: the project imports and a minimal main scene runs headless and
rendered without errors; (G3) assumptions and decisions recorded in docs (technical plan, architecture overview,
renderer choice with justification); (G4) repeatable benchmark plan and profiling setup: a benchmark/stress scene
plus script producing the 09 metrics, with `docs/PERFORMANCE_BUDGETS.md` and a first `docs/PERFORMANCE_REPORT.md`
entry from real measurements on the reference PC; (G5) all phase tasks PASSED with independent review and no open
critical or major issue; (G6) Godot import and automated tests pass on the gate snapshot, with exact commands and
output recorded; (G7) performance measured and recorded against the budgets, with no unresolved regression and no
relaxed budget; (G8) `docs/DEVELOPMENT_STATUS.md` is accurate, with no unverified claims and no future-backlog
scope, extra maps or modes. One criterion is external and stays unverified: the lower-spec hardware measurement.

Work on the final tree and re-run every check yourself.
1. Run and log: `tools/dev/import`; `tools/dev/run_tests`; `tools/dev/godot --headless -- --smoke-frames=120`;
   `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-status-docs/boot_final_1080p.png`
   (open the PNG); one benchmark smoke run with the documented command of `docs/BENCHMARKING.md`, writing
   `development/autonomy/evidence/00-status-docs/bench_final_smoke.json`;
   `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`;
   `git status --short`; `git log --oneline -15`.
2. Rewrite `docs/DEVELOPMENT_STATUS.md` into its gate-ready form: summary; what exists (documents, tests, scenes,
   harness); the verified environment; the exact commands with the real results of this session for import, tests,
   boot runs and the benchmark; links to the captures, `docs/PERFORMANCE_REPORT.md`,
   `docs/PERFORMANCE_BUDGETS.md` and `docs/RENDERER_DECISION.md`; the "Phase 00 task log" table, kept and
   completed; known issues and external dependencies (link `docs/KNOWN_ISSUES.md`); next steps (Phase 01 per 05);
   and a gate-readiness matrix with one row per criterion G1 to G8 and one for the external criterion, each naming
   the evidence paths and the commands a reviewer can repeat. For G5 list every Phase 00 task (`PLAN-00` and the
   eight `00-*` tasks) with its status and, where a review exists, the verdict record under
   `development/autonomy/reviews/` (find the files with `ls development/autonomy/reviews`; never read
   `development/autonomy/runtime`). For the plan task and the non-major tasks (00-repo-audit,
   00-visual-reference-map, 00-status-docs) state the rule under which the supervisor schedules no separate review
   (`development/autonomy/DECISIONS.md` D-008 and D-012; 13 section 2; 11 section F), so that the gate reviewer
   examines them directly. Every claim is backed by a command re-run in this task or by a named evidence file;
   label everything else unverified. Do not predict the gate result.
3. Consolidate `docs/KNOWN_ISSUES.md`: one entry per issue with description, impact, status (BLOCKED, UNVERIFIED or
   OPEN), what unblocks it and the owning phase; remove nothing that is still true.
4. Extend `README.md`, keeping its existing content: how to import, run, test and benchmark with the exact
   `tools/dev` wrapper commands, and links to the living documents that exist.
5. Cross-document consistency check, logged in `consistency_check.md`: engine version, hardware, renderer
   decision, budgets, paths, task ids, command forms and document links agree across `README.md` and `docs/*.md`;
   search all Phase 00 documents for future-backlog items, extra maps or modes presented as planned work (log the
   search patterns and results). Fix contradictions only in the three files of your scope; list contradictions in
   other documents as issues in `docs/KNOWN_ISSUES.md` and in your summary without editing them. Never edit
   decisions, budgets or measured values.

Rendered runs need an unlocked desktop: if a window cannot open, return status blocked with kind hardware rather
than omitting the run.

**[RULES]** (task id `00-status-docs`; this task writes its own row while rewriting the status document)

**Acceptance:**
1. `docs/DEVELOPMENT_STATUS.md` is in gate-ready form: what exists; the exact commands with the real results
   obtained in this task for import, tests, boot runs and the benchmark smoke run; links to captures, report,
   budgets and renderer decision; known issues; external dependencies; next steps; and the completed "Phase 00
   task log".
2. It contains a gate-readiness matrix with one row for each of the eight GATE-00 criteria and one for the
   external lower-spec criterion, each naming existing evidence paths and repeatable commands; the G5 row lists
   `PLAN-00` and all eight `00-*` tasks with status and either the review verdict record path or the rule under
   which no separate review is scheduled.
3. Every claim in `docs/DEVELOPMENT_STATUS.md` is backed by a command logged in this task's `COMMANDS.md` or by a
   named evidence file that exists; items not verified on this machine are labelled unverified, blocked or
   external; the lower-spec measurement is not claimed.
4. The final verification is logged with real output: `tools/dev/import` (exit 0); `tools/dev/run_tests` (exit 0,
   `failed=0`); the headless boot run (`BOOT_OK`); the rendered boot run with `boot_final_1080p.png` (1920x1080,
   opened); one benchmark smoke run (`bench_final_smoke.json`, `valid_render_measurement` true);
   `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
   (showing only changes covered by recorded `TD-nnn` decisions); and `git status --short`.
5. `docs/KNOWN_ISSUES.md` is consolidated: each issue has description, impact, status (BLOCKED, UNVERIFIED or
   OPEN), what unblocks it and the owning phase; it includes the exported-build, lower-spec hardware, midrange
   agreement, Steam, profiler and human-playtest items.
6. `README.md` keeps its existing content, documents import, run, test and benchmark with the exact wrapper
   commands, and links every living document that exists.
7. `consistency_check.md` logs the cross-document check (engine version, hardware, renderer decision, budgets,
   paths, task ids, command forms, links) and the search for future-backlog scope, extra maps or modes in all
   Phase 00 documents; contradictions in documents outside this task's scope are listed as issues, not edited.
8. Only `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md` and this task's evidence changed
   (`git status --short` logged); no decision, budget or measured value was altered.

**Evidence:** `EV/COMMANDS.md`, `EV/consistency_check.md`, `EV/boot_final_1080p.png`,
`EV/bench_final_smoke.json`
