# Asset and third-party licence register

_Created by task `00-repo-audit` on 2026-12-18 at repository HEAD `324716b`. It records the state before any game
asset exists. Later tasks add rows under the rule in section 5._

Evidence is in `development/autonomy/evidence/00-repo-audit/`:

- **CMD** = `COMMANDS.md`: each command with its real output.
- **EA** = `engine_audit.json`, written by `engine_audit.gd` on the pinned engine binary (JSON key in brackets).

Verification status used in every table:

| Status | Meaning |
|---|---|
| verified | Checked in this task by the command or file named beside it |
| inherited | Recorded by the owner or by the Phase 00-A setup session; not re-verified |
| unverified | Cannot be checked offline with the permitted tools; nothing is assumed |

## 1. Summary

| Group | Count | Licence | Ships with the game | Status |
|---|---|---|---|---|
| Project icon `icon.svg` | 1 file | `CC-BY-4.0`, if it is the engine logo (section 2.1) | Yes, while it stays the configured icon | History verified; identity with the engine's icon unverified |
| Design-pack reference images and pitch PDF | 24 PNG, 1 PDF | Not documented | No | Origin inherited; licence unverified |
| Captures and probe scene of `PLAN-00` | 5 PNG, 1 scene | Project's own output | No | Verified |
| Project code and documents | all other tracked files | No licence file exists | Game code will ship; tools and documents will not | Verified |
| Godot Engine 4.8 | 1 entry | `Expat` (the MIT licence) | The runtime ships inside an exported build; the editor binary never ships | Licence verified; export-template content unverified |
| Further entries of the engine's copyright data (logo, bundled code, fonts, data) | 103 entries | 24 licence expressions across all 104 entries | Only as part of the engine runtime | Names and licences verified from the engine's own data; presence in an export template unverified |
| Blender | development tool | GNU GPL according to its publisher | No | Version verified; licence unverified |
| ffmpeg, ffprobe | development tools | GNU GPL, version 3 or later | No | Verified |
| Git, Git LFS, Python, Claude Code | supervisor and owner tools | Not recorded | No | Versions inherited; licences unverified |

**What does not exist yet:** no font, audio file, model, texture, shader, material, add-on, or game scene. The
folders `addons/`, `assets/`, `resources/`, `scenes/`, `scripts/` and `tests/` are absent (EA
[`repository.project_dirs_exist`]). The complete list of tracked asset-type files is in CMD section 7
(`git ls-files` with 33 file-name patterns): 32 files, which are exactly the files of sections 2.1 to 2.3.

## 2. Assets in the repository

### 2.1 Project icon

| Field | Value | Status |
|---|---|---|
| File | `icon.svg`, 995 bytes, blob `c6bbb7d820dd72528b71ac28bab9f45ec7613e6d`, SHA-256 `6c80384360a5b269d1054bfb27241258154e2cc8167c522016fdc1820e84e0f8`. Import metadata: `icon.svg.import` | verified: CMD `git ls-files -s`, `git ls-tree`; EA [`repository.original_files`] |
| History | Present since the baseline commit `d8ccdcf` ("first commit") and unchanged since | verified: CMD `git log --oneline --diff-filter=A -- icon.svg ...` and the empty `git diff d8ccdcf -- ...` |
| Origin | It looks like the icon that the Godot editor writes into a new project: a rounded dark square with a robot-head mark in the engine's logo colours | unverified: recognised by reading the SVG source only. It was not compared with the engine's own template |
| Licence | The engine's licence data lists the entry `Godot Engine logo` under `CC-BY-4.0` | The entry is verified (EA [`licenses.copyright_components`]). That it covers this file depends on the origin, so it is unverified |
| Use | `application/config/icon="res://icon.svg"` in `project.godot` | verified: EA [`project_settings.ten_original_settings`] |
| Ships | Yes, as the application icon of any build exported while the setting points to it. No build has been exported | by configuration |
| Open item | The engine logo must not ship as the game's identity. Either an original Fourward icon replaces it, or it stays with the attribution that `CC-BY-4.0` asks for. `icon.svg` itself stays byte-identical (preservation baseline), so a replacement is a new file plus a recorded decision that changes the setting | `docs/KNOWN_ISSUES.md` KI-018; Phase 09 or Phase 10 |

### 2.2 Design-pack reference images and pitch PDF

Facts that hold for all 25 files:

- **Location and history:** `Fourward_Development_Pack_V5_3/references/`, added in commit `4cb7009` (verified: CMD
  section 7, `git log --oneline --diff-filter=A -- Fourward_Development_Pack_V5_3/references`). Sizes and blob ids
  are from CMD section 5 (`git ls-tree -r -l HEAD`). Together they are 37,680,071 bytes (sum of the sizes below).
- **Origin:** supplied by the owner as part of the approved design pack (inherited; decision D-018 records that the
  repository copy of the pack is byte-identical to the owner's original apart from the `.gdignore` marker).
  `REFERENCES.md` in the pack says "Concepts are not in-engine screenshots" and that the crops "preserve the
  original generated scene pixels".
- **Licence:** not documented. The pack names neither the tool that generated the images nor its terms of use, so
  the licence is **unverified** (`docs/KNOWN_ISSUES.md` KI-009).
- **Ships:** no. They are a visual target, "not a texture to paste over gameplay" (`MASTER_PROMPT.md` section 1B).
  The pack folder contains a `.gdignore`, so the engine does not import them and no scene can reference them.
- **Published:** yes. The remote is public by owner decision D-003, which notes that the pack "including the pitch
  PDF and references, is publicly visible".
- This task did not open the images. Their content is reviewed by task `00-visual-reference-map`.

Paths in the table are relative to `Fourward_Development_Pack_V5_3/references/`. The role is taken from
`REFERENCES.md`.

| File | Bytes | Blob id (first 12) | Role | Origin | Licence | Ships | Status |
|---|---:|---|---|---|---|---|---|
| `approved_pitch/Fourward_Visual_Sales_Pitch.pdf` | 8,070,139 | `b3c06cc57063` | Approved primary reference, 12 pages | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-01.png` | 968,697 | `bdf94e9d654a` | Pitch pages 1 and 2 (one entry in `REFERENCES.md`): logo, athlete silhouettes, sporting premise, gameplay composition | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-02.png` | 625,087 | `fe01ed0d1f05` | Pitch pages 1 and 2 (same entry) | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-03.png` | 676,006 | `1109c2c159fe` | Pitch page 3: paddock menu | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-04.png` | 567,820 | `8428b0ca353a` | Pitch page 4: athlete selection | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-05.png` | 730,841 | `acd10ca797fc` | Pitch page 5: start grid | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-06.png` | 706,392 | `783fc789abbd` | Pitch page 6: rear-camera view and live HUD | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-07.png` | 314,248 | `363a0f0dc912` | Pitch page 7: skill effects, FLOW, Overdrive | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-08.png` | 363,454 | `3a87307cc007` | Pitch page 8: Metro branches and signage | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-09.png` | 269,834 | `8630bb6d4b5e` | Pitch page 9: module draft | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-10.png` | 95,770 | `51d5a1f58327` | Pitch page 10: championship progress | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-11.png` | 272,682 | `112c8eb84922` | Pitch page 11: commentary duo | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/page-12.png` | 276,648 | `9d066832997b` | Pitch page 12: podium and results | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/13_streetwear_game_flow.png` | 2,802,513 | `eeb8ff3ac5d8` | Additional primary scene reference | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/14_paddock.png` | 679,173 | `23293b94f4c4` | Crop: paddock | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/15_athlete_selection.png` | 572,263 | `c75e1534d250` | Crop: athlete selection | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/16_start_grid.png` | 729,788 | `85c25539c289` | Crop: start grid | Owner, design pack | Not documented | No | unverified |
| `approved_pitch/17_live_race.png` | 708,363 | `3c31988e59d9` | Crop: live race | Owner, design pack | Not documented | No | unverified |
| `01_player_perspective.png` | 2,897,777 | `5f614c2295ce` | Historical: city and branching track | Owner, design pack | Not documented | No | unverified |
| `02_approved_visual_style_legacy.png` | 2,811,255 | `7fed38e16be2` | Historical: world only | Owner, design pack | Not documented | No | unverified |
| `03_daylight_railway.png` | 2,260,990 | `99cb23356aba` | Historical: lighting | Owner, design pack | Not documented | No | unverified |
| `04_neon_environment_legacy.png` | 2,358,304 | `b15a70942017` | Historical: tunnel only | Owner, design pack | Not documented | No | unverified |
| `05_athlete_style_comparison.png` | 2,771,432 | `892f0342c8c5` | Historical: style comparison (C only) | Owner, design pack | Not documented | No | unverified |
| `06_athlete_style_comparison_alt.png` | 2,563,171 | `7635d7baee02` | Historical: style comparison (C only) | Owner, design pack | Not documented | No | unverified |
| `07_athlete_style_comparison_alt.png` | 2,587,424 | `2a4e3e9993e0` | Historical: style comparison (C only) | Owner, design pack | Not documented | No | unverified |

### 2.3 Captures and probe scene of the planning task

Six files in `development/autonomy/evidence/PLAN-00/`, added in commit `324716b` (verified: CMD section 7). The
planning task's own log (`COMMANDS.md` in that folder) records the commands that wrote them. All five images were
opened in this task: four show the same one-box scene (a red box on a plane under a flat blue sky), one shows a
single line of text drawn with the engine's default font. None contains third-party artwork or anything from the
desktop.

| File | Bytes | Blob id (first 12) | Origin | Licence | Ships | Status |
|---|---:|---|---|---|---|---|
| `probe_rendered_d3d12_forward_plus_windowed.png` | 43,209 | `ad41aa409550` | In-engine capture, `PLAN-00` | Project's own output | No | verified (opened) |
| `probe_rendered_d3d12_mobile_windowed.png` | 67,032 | `e47f6acfc07e` | In-engine capture, `PLAN-00` | Project's own output | No | verified (opened) |
| `probe_rendered_vulkan_forward_plus_windowed.png` | 43,201 | `d23c7dbca953` | In-engine capture, `PLAN-00` | Project's own output | No | verified (opened) |
| `probe_rendered_opengl3_compatibility_windowed.png` | 23,316 | `fbc8645f0c48` | In-engine capture, `PLAN-00` | Project's own output | No | verified (opened) |
| `probe_scene_1080p.png` | 41,385 | `5f9618828db0` | In-engine capture, `PLAN-00` | Project's own output | No | verified (opened) |
| `probe_scene.tscn` | 941 | `26868ec4b5ac` | Probe scene written by `PLAN-00` | Project's own work | No | verified (listed; not opened) |

The folder has its own `.gdignore`, and `development/.gdignore` now covers every evidence folder, so nothing under
`development/` can become a game resource.

### 2.4 Project code and documents

Every other tracked file is text written for this project: the design-pack documents (the owner's specification),
the supervisor and the command wrappers under `tools/`, the ledgers and evidence under `development/`, the
documents under `docs/`, `README.md`, `CLAUDE.md`, `project.godot`, `new_script.gd` and the configuration files.

| Fact | Status |
|---|---|
| No third-party code is stored in the repository: there is no `addons/` folder, no `.gitmodules` and no loaded extension | verified: EA [`steam.addons_dir_exists`], [`scripting.loaded_gdextensions`]; CMD section 5 |
| The supervisor uses the Python standard library only | inherited: decision D-001 |
| No licence or notice file exists anywhere in the tree | verified: CMD section 7, `git ls-files -- "*LICENSE*" ...` printed nothing |

Consequence: the repository is public (D-003), and no licence has been stated for the project's own code,
documents and art. Whether to add one is the owner's decision (`docs/KNOWN_ISSUES.md` KI-021).

### 2.5 Generated assets (rows added under the rule of section 5)

_Added by task `01-placeholder-racer-rig` on 2026-12-24, before any scene, script or resource referred to the
files. Evidence: `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` (**RIG**), sections 3.1 and
3.2: the generator runs with their whole output and the two equal SHA-256 values; sections 3.3 to 3.5: the editor
import. (Session 4 of the task corrected the section numbers of this paragraph and of the Status row: the rows were
first written by session 2, whose record was lost, and every run was made again in session 3.)_

The first game asset of the repository is the **temporary** placeholder racer of Phase 01 (08 section 7:
"use temporary models"; MASTER 1A: "Temporary rigs are allowed for early gameplay validation only"). It is made
from nothing but numbers in a script: no file, texture, preset or library content of Blender or of any third
party goes into it, and nothing was downloaded. It is not the art of Phase 07.

| Field | `assets/characters/placeholder_racer.glb` | `asset_sources/characters/placeholder_racer/generate_placeholder_racer.py` | `asset_sources/characters/placeholder_racer/placeholder_racer_report.json` |
|---|---|---|---|
| Path | `assets/characters/placeholder_racer.glb`: SHA-256 and size in the report file of the third column, which the generator rewrites on every run; the blob id exists once the supervisor has committed it | the script named in the heading | the report named in the heading |
| What it is | One self-contained binary glTF 2.0 file: a figure of boxes and capsules with large boots (704 triangles, 4 surfaces, 4 materials), one skeleton of 15 bones, rigid skin weights, and the nine clips `idle`, `run`, `jump`, `fall`, `land`, `slide`, `stumble`, `crash`, `recover`. The racer visual of the greybox race draws it (`scenes/characters/placeholder_racer.tscn`) | The deterministic Blender Python script that builds the figure, the armature, the weights and the clips and exports the `.glb`. It is the source of the asset: no `.blend` file is stored (TD-019) | The counts and bounds that the generator measured on the file it wrote (triangles, surfaces, materials, bones, clips, lengths, size, SHA-256) |
| Origin | Original work: written by the generator of the second column, run by the worker of task `01-placeholder-racer-rig` with Blender 5.3.0 (hash `02f0899d78e3`) through `tools/dev/blender` and its bundled glTF exporter (`Khronos glTF Blender I/O v5.3.43`, the generator string inside the file) | Original work: written by the worker of task `01-placeholder-racer-rig` | Original work: written by the generator on each run |
| Source files | The generator script of the second column, and nothing else | None | The `.glb` of the first column |
| Licence | Project's own work; no licence file exists for the project (section 2.4, KI-021). The file contains no part of Blender: an exporter's output is not covered by the licence of the tool | Project's own work (as the first column) | Project's own work (as the first column) |
| Attribution | None needed | None needed | None needed |
| Ships | Yes while it is in use: as an imported scene in a build exported during Phases 01 to 06. It must not ship in a release: the four athletes replace it | No: `asset_sources/` holds an empty `.gdignore`, so the engine never imports or exports it | No (same folder) |
| Placeholder | **Yes, temporary.** Replaced in Phase 07 by the four athletes (`docs/ART_ASSET_PLAN.md` section 3). Every capture that shows it carries the label `TEMPORARY ASSET` | Stays as the worked example of the scripted pipeline until the athletes' generators exist; removed with the asset | Removed with the asset |
| Status | verified: RIG sections 3.1 and 3.2 (the generator run twice with its output; both gave SHA-256 `6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9`, 159 480 bytes) and 3.4 (the editor import); the content is checked by `tests/racers/test_placeholder_racer_asset.gd` in every test run | verified: the file is in the tree and RIG holds its runs | verified: written by the run of RIG section 3.2 |
| Added | 2026-12-24, task `01-placeholder-racer-rig`, the commit of that task | the same | the same |

The engine writes `assets/characters/placeholder_racer.glb.import` beside the asset (its import settings; rule 8
of section 5: no row). The scene `scenes/characters/placeholder_racer.tscn` and the four colour variants are
text and code written for the project (section 2.4): the variants are one material parameter, not files.

### 2.6 Generated evidence and the engine font of the HUD (task `01-hud-shell`)

_Added by task `01-hud-shell` on 2026-12-24 (rules 2, 6 and 7 of section 5). Evidence:
`development/autonomy/evidence/01-hud-shell/COMMANDS.md` (**HUD**) sections 3.3, 5.1 to 5.3, and `CAPTURES.md`._

The task adds no asset file to the game. The theme `resources/ui/fourward_theme.tres`, the text catalogue
`resources/ui/ui_text_en.tres`, the HUD configuration, the placeholder roster (names and athlete colours as data)
and the HUD scene are text written for the project (section 2.4). It generated evidence files, and its HUD draws
text with a font built into the engine, which rule 6 lists like any third-party asset.

| Field | Captures and comparison sheets | Logs, records and probes | Engine font of the HUD |
|---|---|---|---|
| Path | `development/autonomy/evidence/01-hud-shell/captures/` (27 PNG files: nine shots at 1920x1080, 1280x720 and 2560x1080) and `.../comparisons/` (6 PNG files: three sheets at 1920x1080 and at 1280x720) | In the same folder: `hud_capture_1920x1080.log`, `hud_capture_1280x720.log`, `hud_capture_2560x1080.log`, `rendered_finish_runs.jsonl`, `rendered_finish_runs_console.log`, `compare_finish_logs_output.txt`, `COMMANDS.md`, `CAPTURES.md`, and the scripts `compare_finish_logs.gd` and `font_probe.gd` | No file in the repository: the FontVariations `display` and `plain` of `resources/ui/fourward_theme.tres` have no base font, so the engine draws them with its built-in default font, **Open Sans SemiBold** (entry 39 of section 3.2, "Open Sans font") |
| What it is | In-engine captures of the HUD shell (C04 countdown states, C05 shell) and side-by-side comparison sheets | The record of the runs of the task and two evidence tools | The type of every HUD text in Phase 01, emboldened and slanted for the display style (TD-040) |
| Origin | Written by the capture fixture `scripts/capture/hud_capture.gd`, run by the worker of task `01-hud-shell` with the editor binary 4.8.stable through `tools/dev/capture`. Each sheet holds a uniformly scaled copy of `17_live_race.png`, or of the live-race picture of `page-02.png` or `page-06.png` (section 2.2) | Written by the engine runs of HUD 3.3 and 5.1 to 5.3, and by the worker; `compare_finish_logs.gd` is a copy of the tool of task `01-follow-camera` with the paths of this task | Godot Engine 4.8.stable, which carries the font (sections 3.1 and 3.2) |
| Source files | The fixture, the HUD and the race of the greybox course; for the sheets, the three reference images | None | None in the repository |
| Licence | Project's own output (as section 2.3). The scaled reference copies inside the sheets keep the status of their originals in section 2.2: evidence, never a game asset (`docs/VISUAL_REFERENCE_MAP.md` section 4.4) | Project's own work | OFL-1.1 (section 3.2 entry 39); the engine carries the licence text (section 3.3), which was not copied into the repository |
| Attribution | None needed | None needed | The credits and notices of Phase 10 (rule 9) if a shipped build still draws it |
| Ships | No: evidence under `development/` (`.gdignore`) | No | Yes while the HUD uses it: every build that shows the HUD draws it from the engine |
| Placeholder | Not an asset; labelled `IN-ENGINE \| TEMPORARY ASSETS` | Not an asset | **Yes, temporary**: replaced by the licensed display font (`docs/KNOWN_ISSUES.md` KI-008) or by the UI font chosen in Phase 09 |
| Status | verified: every file opened and described by the worker (`CAPTURES.md`) | verified: the files are in the folder | verified: HUD 5.3 (`HUD_FONT_PROBE_OK fonts=2 resolve_to_fallback=true`, family `Open Sans SemiBold`); how it is drawn in an exported build is unverified |
| Added | 2026-12-24, task `01-hud-shell`, the commit of that task | the same | the same |

### 2.7 The stress corridor: generated shader, textures, scenes, data and evidence (task `01-stress-corridor`)

_Added by task `01-stress-corridor` on 2026-12-25 (rules 2, 7 and 8 of section 5). Evidence:
`development/autonomy/evidence/01-stress-corridor/COMMANDS.md` (**STRESS**), `CAPTURES.md`;
`docs/BENCHMARKING.md` section 16._

The representative stress corridor of Phase 01 is a **performance prototype** (05, 09 gate step 1), not the art
of Phase 08. Everything it draws is made from numbers in scripts and scenes written for this project: boxes,
quads, cards, one shader and four textures generated at run time. No file, texture, preset or library content of
the engine, of Blender or of any third party went into it, nothing was downloaded, and no pitch page or reference
image is used as a texture (rule 5). It draws the placeholder racer of section 2.5 and the HUD of section 2.6
(engine font), whose rows stay as they are.

| Field | Crowd shader | Generated detail textures | Scenes and data | Evidence |
|---|---|---|---|---|
| Path | `assets/environments/stress_corridor/crowd_figure.gdshader` (the engine writes the `.uid` beside it; rule 8: no row) | No file: four images (`banner`, `facade_albedo`, `facade_emission`, `crowd_card`; 57,344 bytes without mipmaps) made in memory by `scripts/environment/scenery_textures.gd` each time the corridor is built | `scenes/track_segments/corridor_gantry.tscn`; `resources/maps/stress_corridor_course.tres`; `resources/maps/stress_scripts/stress_0.tres`, `stress_1.tres`, `stress_2.tres`, `stress_3.tres`; `resources/benchmark/preset_stress_representative.tres`, `preset_stress_heavy.tres`, `stress_movement_config.tres`, `stress_race.tres`; `scenes/capture/stress_corridor_sheet.tscn`; `tests/environment/fixtures/tier_violation.tscn` with `tier_marker_script.gd` | In `development/autonomy/evidence/01-stress-corridor/`: `captures/` (18 PNG and 18 JSON: nine shots at 1920x1080 and 1280x720), `comparisons/` (2 PNG sheets), the result files of `bench_editor/` (8), `bench_export/` (2) and `bench_export_debug/` (1) with one `INDEX.md` each, `dev/` (8 PNG and 7 JSON of development runs, two of them the budget breach and its fix), `COMMANDS.md`, `CAPTURES.md` and the script `copy_exported_results.gd` |
| What it is | The spatial shader of the near crowd: shirt colour from the instance colour, a cheer animated in the vertex shader from `INSTANCE_CUSTOM`, trouser shade, skin and legs by height (09: "simple instanced low-poly figures with shader-driven variation") | Window albedo and emission of the facade shells, the banner pattern and the far crowd card | The checkpoint and finish gantry (boxes, a banner quad, the camera collider); the course and the four recorded input scripts of the stress race; the two presets, the movement tunables and the race bundle of the benchmark; the scene of the composition-sheet tool; the negative fixture of the tier test (a scene that breaks rule R11 on purpose, with a marker script that does nothing) | In-engine captures of the stress corridor, composition sheets beside `17_live_race.png`, benchmark result files, indexes and the record of the runs |
| Origin | Original work: written by the worker of task `01-stress-corridor` | Original work: the generator code was written by the worker of task `01-stress-corridor`; the engine draws the images from it | Original work: written by the worker of task `01-stress-corridor`; the four scripts were written by the tool `tests/benchmark/record_stress_scripts.gd` (STRESS section 4.3) | Written by the benchmark scene (`--out`, `--capture`), the sheet tool, the index tool and the copy script, run by the worker of task `01-stress-corridor` with the editor binary 4.8.stable and exported builds of the official 4.8.stable templates; each sheet holds a uniformly scaled copy of `17_live_race.png` (section 2.2) |
| Source files | None | `scripts/environment/scenery_textures.gd` | The course for the scripts; none for the others | The project at HEAD `61f2372` with the uncommitted changes of the task; for the sheets, the reference image |
| Licence | Project's own work; no licence file exists for the project (section 2.4, KI-021) | Project's own work (as the first column) | Project's own work (as the first column) | Project's own output (as section 2.3). The scaled reference copies keep the status of their original in section 2.2: evidence, never a game asset (`docs/VISUAL_REFERENCE_MAP.md` section 4.4) |
| Attribution | None needed | None needed | None needed | None needed |
| Ships | Yes while a build contains the benchmark scene: the exported builds of the task packed it (STRESS section 6.2) | Only as code; the images exist in memory while the corridor is built | Yes while a build contains the benchmark scene (presets, race bundle, course, scripts, gantry); the sheet scene and the fixture are tools and tests, never used by the game | No: evidence under `development/` (`.gdignore`). The exported builds themselves stay in the git-ignored `builds/` folder and are not in the repository |
| Placeholder | **Yes, temporary** performance-prototype content: replaced by the crowd of Phase 08 (`docs/ART_ASSET_PLAN.md`) | **Yes, temporary**: replaced by the facade, banner and crowd art of Phase 08 | The gantry, course and scripts are **temporary** prototype content of the benchmark (Phase 08 builds the real kit); the presets and tunables are benchmark data, not art | Not an asset; every capture and sheet is labelled `PROTOTYPE \| TEMPORARY ASSETS` |
| Status | verified: in the tree; compiled in every rendered run of STRESS sections 5 and 6, and drawn in the crowd captures (`CAPTURES.md`, s05) | verified: `composition.generated_textures` and `generated_texture_bytes` in every result file of the task | verified: in the tree; loaded by the suites `tests/benchmark/test_bench_stress_corridor.gd` and `tests/environment/test_corridor_tiers.gd` in every test run | verified: every capture and sheet opened and described by the worker (`CAPTURES.md`); the result files are indexed (`INDEX.md`) |
| Added | 2026-12-25, task `01-stress-corridor`, the commit of that task | the same | the same | the same |

### 2.8 FLOW effects data and the evidence of the FLOW feedback (task `02-flow-hud-feedback`)

_Added by task `02-flow-hud-feedback` on 2026-12-26 (rules 2, 7 and 8 of section 5). Evidence:
`development/autonomy/evidence/02-flow-hud-feedback/COMMANDS.md` (**FHF**) and `CAPTURES.md`._

The task adds one data file to the game; everything the effects draw is made from numbers in scripts (engine
primitive meshes: boxes, prisms, spheres, tori and planes, coloured by names of the theme palette). No file,
texture, preset or library content of the engine, of Blender or of any third party went into it, nothing was
downloaded, and no pitch page or reference image is used as a texture or as UI art (rule 5). The edits of the
theme, the text catalogue, the HUD configuration and the camera data are text written for the project (section
2.4), and the HUD still draws the engine font of section 2.6, whose row stays as it is.

| Field | Effects data | Captures and comparison sheets | Logs, records and tools |
|---|---|---|---|
| Path | `assets/effects/racer_effects.tres` (the engine writes no `.import` for it) | `development/autonomy/evidence/02-flow-hud-feedback/captures/` (30 PNG files: 15 states at 1920x1080 and at 1280x720) and `.../comparisons/` (12 PNG sheets: 6 at each size); the files are listed in `CAPTURES.md` | In the same folder: `COMMANDS.md`, `CAPTURES.md`, `rendered_finish_runs.jsonl`, `rendered_finish_runs_console.log`, `headless_finish_runs.jsonl`, `compare_finish_logs_output.txt`, `flow_capture_1920x1080.log`, `flow_capture_1280x720.log`, `flow_capture_markers_1920x1080.log`, `flow_capture_markers_1280x720.log` (the superseded run of FHF 9.2), `flow_capture_headless.log`, and the two tools `make_chain_capture.gd` (writes the chain capture data) and `compare_finish_logs.gd` (compares the rendered and headless finish logs) |
| What it is | The caps, rates, lifetimes, sizes and palette colour names of the FLOW effects of the shown racer (`RacerEffectsConfig`, TD-053): sparks, pips, trail and accent band | In-engine captures of the FLOW panel, the callouts, the Powerstep, boost and Overdrive effects and the reduced-effects flag (C05, C06, C07 of `docs/VISUAL_REFERENCE_MAP.md` section 3.3), and side-by-side comparison sheets | The record of the runs of the task |
| Origin | Original work: written by the worker of task `02-flow-hud-feedback` | Written by the capture fixture of the task (`scripts/capture/flow_capture.gd`), run by the worker with the editor binary 4.8.stable through `tools/dev/capture`. Each sheet holds a uniformly scaled copy of `17_live_race.png` or of the live-race picture of `page-02.png`, `page-06.png` or `page-07.png` (section 2.2) | Written by the engine runs of FHF and by the worker |
| Source files | None | The fixture, the HUD, the effects and the race of the greybox course; for the sheets, the reference images | None |
| Licence | Project's own work; no licence file exists for the project (section 2.4, KI-021) | Project's own output (as section 2.3). The scaled reference copies keep the status of their originals in section 2.2: evidence, never a game asset (`docs/VISUAL_REFERENCE_MAP.md` section 4.4) | Project's own work |
| Attribution | None needed | None needed | None needed |
| Ships | Yes: the race screen loads it in every build | No: evidence under `development/` (`.gdignore`) | No |
| Placeholder | **Yes, temporary**: the values and shapes of Phase 02; the final effects are Phase 09 | Not an asset; labelled `IN-ENGINE \| TEMPORARY ASSETS` | Not an asset |
| Status | verified: in the tree; loaded and checked (`problems()`) by `tests/racers/test_racer_effects.gd` in every test run (FHF section 4.3) | verified: every file opened and described by the worker (`CAPTURES.md`) | verified: the files are in the folder |
| Added | 2026-12-26, task `02-flow-hud-feedback`, the commit of that task | the same | the same |

The capture fixture of the task and its data are text written for the project (section 2.4): the fixture
`scenes/capture/flow_capture.tscn` with `scripts/capture/flow_capture.gd`, and the chain capture data
`scenes/capture/flow_capture_chain_course.tres` (a copy of the greybox course with the four dodge rows of the
chain course of `tests/flow/powerstep_kit.gd` and its derived opportunity set) and
`scenes/capture/flow_capture_chain_script.tres` (the recorded input of slot 0, seed 20261226), both written by the
worker's tool `development/autonomy/evidence/02-flow-hud-feedback/make_chain_capture.gd` (FHF 7.2). Origin: original
work of the worker of the task; no source files; licence: the project's own work (KI-021); attribution: none
needed; the game never loads them (only the fixture does); placeholder: capture data, not an asset; status:
verified, loaded by the fixture in the runs of FHF 9.4 and by `tests/app/test_game_manager.gd` and
`tests/capture/test_flow_capture.gd`; added 2026-12-26 by task `02-flow-hud-feedback`. The theme edits of the task
(the styles, measures and types of the FLOW panel, the callouts, the indicators and the flash, among them the
expand margins -8 of the `callout` style and the measure `flow_panel_width` 512 of session 8) are text of the
project as well.

### 2.9 The feedback cues: synthesised at run time, no audio file (task `02-flow-audio-cues`)

_Added by task `02-flow-audio-cues` on 2026-12-26, before the first use of the cues (rules 2, 7 and 8 of section
5). Evidence: `development/autonomy/evidence/02-flow-audio-cues/COMMANDS.md` (**FAC**) and `CUES.md`._

**The cues are synthesised at run time.** No audio file exists: nothing is written to `assets/audio`, no generator
under `asset_sources/audio` writes one, and nothing was recorded, downloaded or taken from the engine, Blender or a
third party (risk P9 of `docs/plans/PHASE_02.md`). `AudioCueSynth` (`scripts/audio/audio_cue_synth.gd`) computes the
16-bit samples of every cue in memory from the numbers of one data file, when the first race screen of a process is
ready (TD-056). Sample rate, length, peak and the SHA-256 of the samples of every stream from two generations are in
`CUES.md`.

| Field | Cue data | The made streams (in memory only) | Logs and tools |
|---|---|---|---|
| Path | `resources/audio/feedback_cues.tres` (the engine writes no `.import` for it) | None: 18 `AudioStreamWAV` objects of `AudioCueBank`, never saved | `development/autonomy/evidence/02-flow-audio-cues/`: `COMMANDS.md`, `CUES.md`, `rendered_finish_runs.jsonl`, `finish_runs.jsonl`, the copy of the compare tool `compare_finish_logs.gd`; the report tool `tests/audio/cue_report.gd` (prints, writes no file) |
| What it is | The recipe of the 14 feedback cues (`AudioCueSet`, `AudioCue`): notes in hertz, glide, harmonic amplitudes, noise share and seed, envelope, peak and player volume; sample rate, voice cap, bus and the combo-tier pitch ratios | Short tones and noise bursts for the perfect dodge, perfect slide, trick, clean landing, Powerstep tiers 1, 2 and Gold Step, cashout, five combo tiers, boost, Overdrive, READY, OVERDRIVE READY and a hit | The record of the runs of the task |
| Origin | Original work: written by the worker of task `02-flow-audio-cues` | Computed by project code (additive sine harmonics, a seeded linear congruential noise generator, envelopes) from the cue data; no sample of any other origin | Written by the engine runs of FAC and by the worker |
| Source files | None | The cue data and `scripts/audio/audio_cue_synth.gd` | None |
| Licence | Project's own work; no licence file exists for the project (section 2.4, KI-021) | Project's own output | Project's own work |
| Attribution | None needed | None needed | None needed |
| Ships | Yes: the race screen loads it in every build | Made in every build at run time; nothing extra ships | No: evidence under `development/` (`.gdignore`) and a test tool |
| Placeholder | **Yes, temporary**: the first feedback cues of Phase 02; the final audio and music are Phase 10 | The same | Not an asset |
| Status | verified: loaded and checked (`problems()`) by `tests/audio/test_audio_cues.gd` in every test run | verified: two generations give the same bytes (`CUES.md`); peaks below full scale; what a person hears is unverified (KI-007) | verified: the files are in the folder |
| Added | 2026-12-26, task `02-flow-audio-cues`, the commit of that task | the same | the same |

### 2.10 The traversal cues: synthesised at run time, no audio file (task `03-traversal-audio-cues`)

_Added by task `03-traversal-audio-cues` on 2027-01-01, before the first use of the cues (rules 2, 7 and 8 of section
5; TD-065). Evidence: `development/autonomy/evidence/03-traversal-audio-cues/COMMANDS.md` and `CUES.md`._

**The five cues are synthesised at run time, as those of section 2.9.** No audio file exists and none was
recorded, downloaded or taken from the engine, Blender or a third party: five more recipes in the same data file,
computed in memory by the same `AudioCueSynth`. One of them, the grind loop, is a stream that the player repeats
(`AudioStreamWAV.LOOP_FORWARD`): one segment made so that every harmonic and its tremolo make whole cycles and its
seeded noise repeats. The 18 streams of section 2.9 keep their bytes (the digest of their hashes in `CUES.md` is the
one of the evidence of task `02-flow-audio-cues`).

| Field | Cue data | The made streams (in memory only) | Logs and tools |
|---|---|---|---|
| Path | `resources/audio/feedback_cues.tres` (the same file as section 2.9; five sub-resources appended) | None: 5 more `AudioStreamWAV` objects of `AudioCueBank` (23 in all), never saved | `development/autonomy/evidence/03-traversal-audio-cues/`: `COMMANDS.md`, `CUES.md`; the report tool `tests/audio/cue_report.gd` (prints, writes no file) |
| What it is | The recipes of `grind_start`, `grind_loop`, `rail_transfer`, `route_transition` and `draft_start` (`AudioCue`, with the loop fields `loop`, `hold_seconds`, `tremolo_hz` and `tremolo_depth`) | A short bright two-note clack (odd harmonics and noise) for the start of a grind, a repeating metallic bed with a rattle while the racer grinds, a two-note glide for a rail transfer, a three-note figure for a perfect route transition, and a quiet, dull swell for the start of a draft | The record of the runs of the task |
| Origin | Original work: written by the worker of task `03-traversal-audio-cues` | Computed by project code (additive sine harmonics, a seeded linear congruential noise generator, envelopes, a tremolo) from the cue data; no sample of any other origin | Written by the engine runs of the task and by the worker |
| Source files | None | The cue data and `scripts/audio/audio_cue_synth.gd` | None |
| Licence | Project's own work; no licence file exists for the project (section 2.4, KI-021) | Project's own output | Project's own work |
| Attribution | None needed | None needed | None needed |
| Ships | Yes: the race screen loads it in every build | Made in every build at run time; nothing extra ships | No: evidence under `development/` (`.gdignore`) and a test tool |
| Placeholder | **Yes, temporary**: the first traversal cues of Phase 03; the final audio and music are Phase 10 | The same | Not an asset |
| Status | verified: loaded and checked (`problems()`) by `tests/audio/test_traversal_cues.gd` and `tests/data/test_traversal_cue_defaults.gd` in every test run | verified: two generations give the same bytes (`CUES.md`; the test run regenerates each); peaks below full scale; what a person hears is unverified (KI-007) | verified: the files are in the folder |
| Added | 2027-01-01, task `03-traversal-audio-cues`, the commit of that task | the same | the same |

## 3. The engine and what it bundles

### 3.1 Godot Engine

| Field | Value | Status |
|---|---|---|
| Component | Godot Engine `4.8-stable (steam)`, source hash `6b1d9928daae3867beddb1110a99468b4b09cf34`, an editor build | verified: EA [`engine.version_info`], [`engine.features`] |
| Origin | Installed on the reference PC before the mission. The build label is `steam`. The version is pinned by decision D-013 | version verified; how it was installed is inherited |
| Licence | `Expat`, the name the engine's licence data uses for the MIT licence. `Engine.get_license_text()` returns a text of 1,149 characters that contains the MIT permission sentence | verified: EA [`licenses.copyright_components`] (first entry), [`licenses.engine_license_text_has_mit_grant`], [`licenses.engine_license_text_length`] |
| Ships | The editor binary never ships. An exported game contains the engine runtime taken from an export template | Export templates: reported not installed by the setup session, not re-verified; the real export command is run by task `00-performance-baseline` (KI-001) |
| Duty | Every distributed build carries the engine's licence text and the notices of the bundled components ("asset attribution", Phase 10 in `05_IMPLEMENTATION_PHASES.md`). The texts are available at run time from `Engine.get_license_text()`, `Engine.get_copyright_info()` and `Engine.get_license_info()` | The three methods exist in this build: `.godot/engine_docs/doc/classes/Engine.xml` (CMD section 2) |

### 3.2 Entries of the engine's copyright data

All 104 entries below come from `Engine.get_copyright_info()` of the pinned binary, in the order the engine returns
them, with the licence expression of each entry (EA [`licenses.copyright_components`]). Entry 1 is the engine
itself.

- **Origin:** bundled with the engine by its developers. This register adds no source or version details, because
  the engine data does not contain them.
- **Ships:** an entry ships only as part of the engine runtime inside an exported build, and only if the export
  template was built with it. Which entries a Windows template contains is **unverified** (no template is
  installed, KI-001). The list covers the whole engine, including code for the editor and for other platforms.
- **Status:** names and licence expressions are verified against the engine's own data. Nothing else is claimed.
- Three entries have more than one part with the same licence: 2 (three parts), 8 (two parts) and 52 (two parts).

| # | Entry | Licence expression |
|---:|---|---|
| 1 | Godot Engine | Expat |
| 2 | Bullet Continuous Collision Detection and Physics Library | Expat and Zlib |
| 3 | Linux AppStream Metadata File | CC0-1.0 |
| 4 | Godot Engine logo | CC-BY-4.0 |
| 5 | Betsy | Expat |
| 6 | Chipmunk2D Joint Constraints | Expat |
| 7 | Open Dynamics Engine | BSD-3-clause |
| 8 | Jolt Physics | Expat |
| 9 | Joint Non-Local Means (JNLM) denoiser | Expat |
| 10 | The Android Open Source Project | Apache-2.0 |
| 11 | ProcessPhoenix | Apache-2.0 |
| 12 | Robert Penner's Easing Functions | Expat |
| 13 | CozyCubeGames' trail and lines plugin | Expat |
| 14 | NVidia's FXAA 3.11, simplified by Simon Rodriguez | BSD-3-clause and Expat |
| 15 | Intel ASSAO and related files | Expat |
| 16 | Temporal Anti-Aliasing resolve implementation | Expat |
| 17 | Subpixel Morphological Antialiasing | Expat |
| 18 | AccessKit | Expat |
| 19 | AMD FidelityFX Super Resolution | Expat |
| 20 | AMD FidelityFX Super Resolution 2 | Expat |
| 21 | ANGLE | BSD-3-clause |
| 22 | Arm ASTC Encoder | Apache-2.0 |
| 23 | Basis Universal | Apache-2.0 |
| 24 | Brotli | Expat |
| 25 | CA certificates | MPL-2.0 |
| 26 | Clipper2 | BSL-1.0 |
| 27 | Convection Texture Tools Stand-Alone Kernels | Expat |
| 28 | D3D12 Memory Allocator | Expat |
| 29 | DirectX Headers | Expat |
| 30 | doctest | Expat |
| 31 | dr_libs | Unlicense or MIT-0 |
| 32 | Embree | Apache-2.0 |
| 33 | ENet | Expat |
| 34 | etcpak | BSD-3-clause |
| 35 | DroidSans font | Apache-2.0 |
| 36 | Inter font | OFL-1.1 |
| 37 | JetBrains Mono font | OFL-1.1 |
| 38 | Noto Sans font | OFL-1.1 |
| 39 | Open Sans font | OFL-1.1 |
| 40 | Vazirmatn font | OFL-1.1 |
| 41 | The FreeType Project | FTL |
| 42 | GamepadMotionHelpers | Expat |
| 43 | glad | CC0-1.0 and Apache-2.0 |
| 44 | glslang | glslang |
| 45 | Graphite engine | Expat |
| 46 | Grisu2 float serialization algorithm | Expat and Apache-2.0 |
| 47 | HarfBuzz text shaping library | HarfBuzz |
| 48 | International Components for Unicode | Unicode |
| 49 | libbacktrace | BSD-3-clause |
| 50 | libjpeg-turbo | BSD-3-clause and IJG |
| 51 | KTX | Apache-2.0 |
| 52 | OggVorbis | BSD-3-clause |
| 53 | libpng | Zlib |
| 54 | OggTheora | BSD-3-clause |
| 55 | WebP codec | BSD-3-clause |
| 56 | Manifold | Apache-2.0 |
| 57 | Mbed TLS | Apache-2.0 |
| 58 | meshoptimizer | Expat |
| 59 | metal-cpp | Apache-2.0 |
| 60 | mingw-std-threads | BSD-2-clause |
| 61 | MiniUPnP Project | BSD-3-clause |
| 62 | MiniZip | Zlib |
| 63 | bcdec | Unlicense or Expat |
| 64 | Fast Filtering of Reflection Probes | Expat |
| 65 | FastLZ | Expat |
| 66 | FastNoise Lite | Expat |
| 67 | libjingle | BSD-3-clause |
| 68 | NVIDIA NVAPI (minimal excerpt) | Expat |
| 69 | OK Lab color space | Expat |
| 70 | Minimal PCG32 implementation | Apache-2.0 |
| 71 | PolyPartition / Triangulator | Expat |
| 72 | Quite OK Audio Format | Expat |
| 73 | r128 library | Unlicense |
| 74 | SMAZ | BSD-3-clause |
| 75 | SMOL-V | Unlicense or Expat |
| 76 | stb libraries | Unlicense or Expat |
| 77 | YUV2RGB | BSD-2-clause |
| 78 | Multi-channel signed distance field generator | Expat |
| 79 | OffsetAllocator | Expat |
| 80 | OpenXR Loader | Apache-2.0 |
| 81 | PCRE2 | BSD-3-clause |
| 82 | re-spirv | Expat |
| 83 | Recast | Zlib |
| 84 | RVO2 | Apache-2.0 |
| 85 | SDL | Zlib |
| 86 | hidapi | BSD-3-clause |
| 87 | SPIRV-Cross | Apache-2.0 or Expat |
| 88 | SPIRV-Headers | Expat |
| 89 | SPIRV-Reflect | Apache-2.0 |
| 90 | Swappy | Apache-2.0 |
| 91 | ThorVG | Expat |
| 92 | TinyEXR | BSD-3-clause |
| 93 | ufbx | Expat |
| 94 | V-HACD | BSD-3-clause |
| 95 | volk | Expat |
| 96 | Vulkan Headers | Apache-2.0 |
| 97 | Vulkan Memory Allocator | Expat |
| 98 | Wayland core protocol | Expat |
| 99 | Wayland protocols | Expat |
| 100 | Mesa Wayland protocols | X11 |
| 101 | Wslay | Expat |
| 102 | xatlas | Expat |
| 103 | zlib | Zlib |
| 104 | Zstandard | BSD-3-clause |

### 3.3 Licence texts the engine carries

`Engine.get_license_info()` has 19 keys (EA [`licenses.license_info_keys`]): `Apache-2.0`, `BSD-2-clause`,
`BSD-3-clause`, `BSL-1.0`, `CC-BY-4.0`, `CC0-1.0`, `Expat`, `FTL`, `HarfBuzz`, `IJG`, `MIT-0`, `MPL-2.0`, `OFL-1.1`,
`Unicode`, `Unlicense`, `WOL`, `X11`, `Zlib`, `glslang`.

The 104 entries use 24 different licence expressions (EA [`licenses.license_expression_part_counts`], which counts
parts, not entries). Every identifier in those expressions has a text among the 19 keys. `WOL` has a text, and no
expression recorded in EA names it. The licence texts themselves were not copied into the repository.

### 3.4 Entries that matter for planned work

| Entry | Licence | Why it matters | Status |
|---|---|---|---|
| Jolt Physics | Expat | It is the selected and active 3D physics engine | verified: EA [`physics`] |
| ENet | Expat | `ENetMultiplayerPeer` is the available local transport class | class presence verified: EA [`classes`]; no connection was made |
| DroidSans, Inter, JetBrains Mono, Noto Sans, Open Sans and Vazirmatn fonts | Apache-2.0 (DroidSans), OFL-1.1 (the others) | Text drawn without a project font uses a font built into the engine. Which of these the default theme uses was not determined | entries verified; the default font is unverified |
| Godot Engine logo | CC-BY-4.0 | See section 2.1 | verified entry |

A UI font is chosen in Phase 09. If an engine font is used in the shipped UI, it is recorded here like any other
third-party asset.

## 4. Development tools (never shipped)

None of these is linked into the game or distributed with it. Their locations are recorded only in
`development/autonomy/config.json` (`tools`) and `tools/dev/paths.sh`.

| Tool | Version | Use | Licence | Ships | Status |
|---|---|---|---|---|---|
| Godot editor binary | `4.8.stable.steam.6b1d9928d` | Import, tests, rendered runs, export | Expat (section 3.1) | No | verified: CMD `tools/dev/godot --version`; EA |
| Blender | `5.3.0`, hash `02f0899d78e3`, branch `blender-v5.3-release` | Authoring of models, rigs and animation through `tools/dev/blender` (headless, factory settings) | GNU GPL according to its publisher | No | Version verified: CMD `tools/dev/blender --version`. Licence **unverified**: that output prints no licence, and reading the installation folder is outside the repository |
| ffmpeg, ffprobe | `9.0-full_build-www.gyan.dev` | Evidence clips and contact sheets through `tools/dev/ffmpeg` and `tools/dev/ffprobe` | GNU GPL, version 3 or later | No | verified: CMD `tools/dev/ffmpeg -L`; the configuration line contains `--enable-gpl --enable-version3` |
| Git, Git LFS | 2.49 | Version control, run by the supervisor | Not recorded | No | inherited from Phase 00-A, not re-verified; licence unverified |
| Python | 3.11 | Runs the supervisor only | Not recorded | No | inherited (D-001), not re-verified; licence unverified |
| Claude Code | 2.1.352 | Runs the worker sessions | Not recorded | No | inherited (D-009), not re-verified; licence unverified |

Notes:

- The ffmpeg build enables many external libraries (its `configuration:` line, shortened in CMD). They were not
  audited one by one because the tool never ships. Because the build is under the GPL, ffmpeg stays a development
  tool: it is never bundled with the game and no part of it is linked into the game.
- Files that a worker creates with Blender or ffmpeg are project assets and get their own rows under section 5.
  Content that is installed with a tool (for example bundled textures, fonts or presets) is not a project asset and
  is not copied into the repository.
- The operating system and the GPU driver are not redistributed by the project and are not listed.

## 5. Rule for future assets

Sources: `MASTER_PROMPT.md` sections 1, 1A, 1B, 5, 13 and 15, `07_SPORTS_WORLD_AND_BROADCAST.md`,
`05_IMPLEMENTATION_PHASES.md` (Phase 10), `CLAUDE.md` and decision D-003.

1. **Original or licensed only.** A file enters the repository only if it is original (made for this project by a
   worker with the installed tools, or supplied by the owner as the owner's own work) or licensed (third-party,
   with a licence that allows use in the game).
2. **Provenance is recorded before use.** The row in this register is written in the same task that adds the file,
   before any scene, script or resource refers to it. A file without a row is a defect, and a reviewer treats it
   as one.
3. **The public remote counts as redistribution.** Committing a file publishes it (D-003). A third-party file is
   committed only if its licence allows public redistribution of the file itself. The licence text, or the exact
   licence identifier and source, is stored with the row.
4. **Workers download and buy nothing.** During the mission every new asset is authored in the repository with
   Godot, Blender, ffmpeg, GDScript or shaders. Third-party assets can come only from the owner, together with
   their licence. Until then the dependent work is recorded as blocked in `docs/KNOWN_ISSUES.md`; it is never
   replaced by an unlicensed file.
5. **Never:**
   - copy models, maps, UI, trademarks, music or code from the games named as inspiration, or extract assets from
     any commercial game;
   - use the pitch pages or reference images as textures, sprites or UI art;
   - imitate a recognisable copyrighted character, or reproduce licensed branding, athletes or announcers;
   - use live external voice generation.
6. **Engine and tool content is third-party content.** An engine-bundled font or other engine data that the
   shipped game relies on gets a row with its entry name and licence from section 3.2.
7. **Placeholders get rows too.** Placeholder assets are allowed in early gates; final art must be original or
   licensed. A placeholder row says so and names the phase that replaces it.
8. **Derived files follow their sources.** A baked texture, atlas, converted audio file or exported model is listed
   with the source it was made from. Engine-generated `*.import` and `*.uid` files and the `.godot/` cache need no
   row.
9. **Attribution is delivered in Phase 10.** The credits screen and the third-party notices of the packaged build
   are produced from this register and from the engine's own licence data.

## 6. Row template for a new asset

| Field | Content |
|---|---|
| Path | File or folder, with the blob id once committed |
| What it is | Type and purpose in the game |
| Origin | Who or what made it: task id and tool with version for original work; name, version and source for third-party work |
| Source files | The files it was derived from, if any |
| Licence | Identifier, and where its text is stored in the repository |
| Attribution | The exact credit text, if the licence asks for one |
| Ships | Yes or no, and in which form |
| Placeholder | No, or the phase that replaces it |
| Status | verified (with the command or file), inherited or unverified |
| Added | Date, task id and commit |

## 7. Open licensing items

| Item | Where it is tracked |
|---|---|
| Export templates and therefore the exact content of a shipped runtime | `docs/KNOWN_ISSUES.md` KI-001 |
| Licensed fonts, music and voices cannot be obtained by workers | KI-008 |
| Origin and licence terms of the reference images | KI-009 |
| The project icon is the engine logo | KI-018 |
| No licence file in the public repository | KI-021 |
| Licences of Blender, Git, Python and Claude Code are unverified offline | Section 4; they never ship |
