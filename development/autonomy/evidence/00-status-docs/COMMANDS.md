# Commands of task `00-status-docs`

Every command was run from the repository root on 2026-12-23, at repository HEAD
`de0d621d53fd4a4ba8b79689e0480fc1c15d7c43` on `dev/fourward-autonomy`, each as its own call. The output below is
the output the tool returned. Where it is shortened, the place is marked with `[...]` and the reason is given.
The terminal colour codes that the import prints around its progress lines are left out; nothing else is
changed. "Exit status 0" means: the tool reported no non-zero exit status.

The working tree was not changed between section 1 and section 9, except by the files that these commands
themselves wrote into `development/autonomy/evidence/00-status-docs/` and by this task's handover file.

## 1. State of the tree before the verification

### 1.1 `git status --short`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
```

Exit status 0. The three modified files are the supervisor's own ledgers. No file of the project differs from
HEAD.

### 1.2 `git log --oneline -15`

```
de0d621 feat(benchmark): add Phase 00 baseline, scene budgets and export preset
6642d28 docs(renderer): record the Phase 00 renderer decision and keep Forward+ on D3D12
dc2d171 feat(benchmark): add benchmark harness, greybox stress corridor and result tools
7438bb0 feat(tests): add test harness, engineering boot scene and project preservation tests
4738bc3 docs(plan): add technical plan, architecture and development roadmap
f5c0906 docs(autonomy): record owner-reported usage reset and wait release (D-026)
3ab7e8a docs(art): map approved references and add art asset plan
ca58dcb feat(autonomy): add exported-build runner, weekly reserve cap and keep-progress re-arm
6aa656f docs(audit): add repository audit, licence register and known issues
324716b docs(plan): plan phase 00 repository audit
6d8731e docs(autonomy): record owner approval of scope, billing and end date
d064221 docs(autonomy): record phase 00-A supervisor and backup evidence
2d47242 fix(autonomy): harden worker prompts and editor check after real smoke
4cb7009 chore(autonomy): add supervisor, task ledger and design pack
d8ccdcf first commit
```

Exit status 0. The repository has exactly these fifteen commits; `d8ccdcf` is the preservation baseline.

### 1.3 `git rev-parse HEAD`

```
de0d621d53fd4a4ba8b79689e0480fc1c15d7c43
```

Exit status 0.

## 2. Import

Command: `tools/dev/import`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

Exit status 0. The output holds no `ERROR:`, `WARNING:`, `Parse Error:` or `SCRIPT ERROR:` line.

## 3. Automated tests

Command: `tools/dev/run_tests`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2172 since_engine_start_msec=2347
TESTS_INFO passed=142 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=14 tests=142 failed=0
```

Exit status 0. 14 suites, 142 tests, 0 failed, 0 skipped, in 2.2 seconds. No `Parse Error:` or
`SCRIPT ERROR:` line. The two suites of `tests/project/` (8 tests) are the preservation tests of gate
criterion G1.

## 4. Headless boot run

Command: `tools/dev/godot --headless -- --smoke-frames=120`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

Exit status 0. The main scene is taken from the project setting `run/main_scene`. One `BOOT_OK` line; no
`ERROR:`, `WARNING:`, `Parse Error:` or `SCRIPT ERROR:` line. A headless run draws nothing (`drawn=0`), and
its root window is 64x64, as `docs/plans/PHASE_00.md` section 2.4 records.

## 5. Rendered boot run with capture

Command:
`tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-status-docs/boot_final_1080p.png`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=res://development/autonomy/evidence/00-status-docs/boot_final_1080p.png capture_size=1920x1080
```

Exit status 0. One `BOOT_OK` line with `root=1920x1080` and `capture_size=1920x1080`; no error or warning
line. The window opened: the desktop was unlocked.

**The capture was opened** (`development/autonomy/evidence/00-status-docs/boot_final_1080p.png`, 1920x1080).
It shows, centred on a dark background, from top to bottom: the large white title "Fourward"; the amber line
"ENGINEERING PLACEHOLDER"; the line "Phase 00 boot scene. Not production UI, not the splash screen, no
gameplay."; and three grey lines of engine facts: "Engine: Godot 4.8-stable (steam)", "Renderer: forward_plus
on d3d12", "Display server: Windows   Window: 1920 x 1080   2D canvas: 1920 x 1080". Nothing else is on the
screen: no menu, no HUD, no game object.

## 6. Benchmark smoke run

The documented command of `docs/BENCHMARKING.md` section 5.2 for Forward+ on D3D12 (the project
configuration), with the standard run of section 5.1 (5 s warm-up, 20 s measured; both are the defaults).

Command:
`tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=final-smoke --out=res://development/autonomy/evidence/00-status-docs/bench_final_smoke.json --capture=res://development/autonomy/evidence/00-status-docs/bench_final_smoke.png`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=final-smoke preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14241 mean_ms=1.4045 median_ms=1.377 p95_ms=1.667 p99_ms=1.909 max_ms=3.632 low1_fps=454.33 hitch33=0 hitch50=0 cpu_ms=0.4833 gpu_ms=0.8095 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-status-docs/bench_final_smoke.json
```

Exit status 0. One `BENCH_RESULT valid=true` line.

**The result file was read** (`development/autonomy/evidence/00-status-docs/bench_final_smoke.json`). Values
copied from it:

| Path in the result | Value |
|---|---|
| `schema` | `fourward.benchmark.result/1` |
| `valid_render_measurement`, `invalid_reasons` | `true`, `[]` |
| `run.started_utc` | `2026-12-23T06:11:15` |
| `run.warmup_seconds`, `run.duration_seconds` | 5.0, 20.0 |
| `measured.seconds`, `.frames`, `.frames_drawn`, `.frames_without_draw` | 20.000792, 14241, 14241, 0 |
| `frame_time_ms.mean`, `.median`, `.p95`, `.p99`, `.max`, `.min` | 1.4045, 1.377, 1.667, 1.909, 3.632, 1.134 ms |
| `frame_time_ms.mean_fps`, `.one_percent_low_fps` (from `.one_percent_low_samples` = 143 frames) | 712.02, 454.33 |
| `frame_time_ms.hitches_over_33_ms`, `.hitches_over_50_ms` | 0, 0 |
| `render_cpu_ms.mean`, `render_gpu_ms.mean` (never added) | 0.4833 ms, 0.8095 ms |
| `render_counts.draw_calls.mean`, `.max` | 308.0, 324.0 |
| `render_counts.primitives.mean`, `.max` | 58873.0, 64856.0 |
| `nodes.count.max` | 1225.0 |
| `memory.video_bytes.max`, `memory.texture_bytes.max` | 377622528, 330371072 |
| `pipeline_compilations.during_measurement.total` | 0 |
| `composition.hash` | `d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad` |
| `composition.nodes`, `.mesh_instances`, `.multimeshes`, `.multimesh_instances` | 1223, 947, 48, 456 |
| `composition.mesh_surfaces`, `.distinct_meshes`, `.distinct_materials` | 1004, 7, 38 |
| `composition.lights`, `.shadow_casting_lights`, `.particle_emitters`, `.particle_count` | 1, 1, 9, 352 |
| `colliders.collision_shapes`, `.physics_bodies` | 159, 13 |
| `context.cpu_name`, `.cpu_logical_cores`, `.ram_bytes` | `Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`, 12, 34289475584 |
| `context.os_name`, `.os_version` | `Windows`, `10.0.19045` |
| `context.gpu_name`, `.gpu_driver_version` | `NVIDIA GeForce RTX 3080 Ti`, `32.0.16.2147` |
| `context.engine_version`, `.engine_build_type`, `.is_editor_build` | `4.8-stable (steam)`, `debug`, `true` |
| `context.rendering_method`, `.rendering_driver` | `forward_plus`, `d3d12` |
| `context.root_viewport_size`, `.window_mode`, `.screen_size`, `.screen_refresh_hz` | 1920x1080, `windowed`, 2560x1440, 165.08 |
| `context.vsync_mode`, `.max_fps` | `disabled`, 0 |
| `context.window_focus` | focused at the start and at the end, 0 unfocused snapshots |
| `context.quality.name`, `.provisional` | `high`, `true` |
| `network.status` | `not applicable in Phase 00` |

**The capture was opened** (`development/autonomy/evidence/00-status-docs/bench_final_smoke.png`, 1920x1080;
the picture of scenario time 6.0 s, taken after the measurement). It shows the greybox corridor from the
follow camera: a dark track with five lanes and white lane lines, light barriers on both sides, a yellow ramp
and a small red obstacle on the track; four capsule racers (red in the middle lane in front of the camera,
purple to the left, yellow and cyan further ahead) with square particle trails and sparks in their colours;
flat-coloured building shells with light window bands on both sides; trees with green and pink crowns; a
spectator stand with coloured capsule figures on the left; a white train with a cyan band on the right; an
overhead structure across the track in the distance; and grey skyline towers behind it in the haze. All seven
layers are visible. It is greybox: no texture, no production art, no UI.

**What this run is and is not.** It is one smoke run on the editor binary (build type `debug`) that shows that
the instrument still works on the final tree. One run is not a reported configuration (`docs/BENCHMARKING.md`
section 5.5 needs three warm runs) and it is not part of `docs/PERFORMANCE_REPORT.md`. It says nothing about a
game that does not exist yet.

For orientation only: the baseline configuration of `docs/PERFORMANCE_REPORT.md` entry 1 (same preset, profile
and resolution; nine warm runs) has a median p99 frame time of 2.006 ms with a range of 1.836 to 2.179 ms.
This run's 1.909 ms lies inside that range. The composition hash, the composition counts and the means of the
draw calls (308) and primitives (58,873) equal the smoke run of task `00-benchmark-harness`
(`docs/BENCHMARKING.md` sections 2 and 7).

## 7. The smoke result against the two budget files

The comparison tool of `docs/BENCHMARKING.md` section 9. Both commands are a check that the tool and the
budget files work on the final tree; the gate numbers are those of `docs/PERFORMANCE_REPORT.md`.

### 7.1 Against the provisional scene budgets of Phase 00

Command:
`tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-status-docs/bench_final_smoke.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/00-status-docs/bench_final_smoke.json budget=res://resources/benchmark/budget_phase00_greybox_scene.json
budget: Phase 00 greybox corridor scene budgets (provisional)
result: label=final-smoke renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14241 hash=d95c160cd165
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165      1.909    +2.256      ok
render_counts.draw_calls.mean            max 397        308       +89      ok
render_counts.draw_calls.max             max 414        324       +90      ok
render_counts.primitives.mean         max 209811      58873   +150938      ok
render_counts.primitives.max          max 236420      64856   +171564      ok
render_counts.objects.mean              max 1887        683     +1204      ok
composition.distinct_materials            max 38         38         0      ok
composition.mesh_surfaces               max 3020       1004     +2016      ok
memory.texture_bytes.max           max 330371072  330371072         0      ok
memory.video_bytes.max             max 377622528  377622528         0      ok
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters              max 9          9         0      ok
composition.particle_count               max 352        352         0      ok
nodes.count.max                         max 3241       1225     +2016      ok
colliders.collision_shapes               max 159        159         0      ok
colliders.physics_bodies                  max 13         13         0      ok
BENCH_BUDGET_OK limits=17 breaches=0
```

Exit status 0. 17 limits, no breach.

### 7.2 Against the frame-time targets of 09 for the reference PC

Command:
`tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-status-docs/bench_final_smoke.json --budget=res://resources/benchmark/budget_09_reference_targets.json`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/00-status-docs/bench_final_smoke.json budget=res://resources/benchmark/budget_09_reference_targets.json
budget: 09 reference-PC frame-time targets (provisional)
result: label=final-smoke renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14241 hash=d95c160cd165
metric                               limit   value  headroom  status
---------------------------------  -------  ------  --------  ------
frame_time_ms.mean_fps             min 120  712.02   +592.02      ok
frame_time_ms.one_percent_low_fps   min 90  454.33   +364.33      ok
BENCH_BUDGET_OK limits=2 breaches=0
```

Exit status 0. 2 limits, no breach. **This is a greybox corridor without a game: the line does not say that
the game meets the targets of 09.**

## 8. Preservation of the original project

### 8.1 `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`

```
diff --git a/project.godot b/project.godot
index e0ce206..708ea89 100644
--- a/project.godot
+++ b/project.godot
@@ -11,11 +11,18 @@ config_version=5
 [application]
 
 config/name="Fourward"
+run/main_scene="res://scenes/boot/boot.tscn"
 config/features=PackedStringArray("4.8", "Forward Plus")
 config/icon="res://icon.svg"
 
+[debug]
+
+gdscript/warnings/untyped_declaration=2
+
 [display]
 
+window/size/viewport_width=1920
+window/size/viewport_height=1080
 window/stretch/mode="canvas_items"
 window/stretch/aspect="expand"
```

Exit status 0. This is the complete output. Only `project.godot` differs: seven lines were added (three
settings lines with a section header and two blank lines around it, and one more settings line; see the
table) and no line was removed or changed. `icon.svg`, `icon.svg.import`, `new_script.gd`,
`new_script.gd.uid` and `.editorconfig` have no difference from `d8ccdcf`.

| Added line | Decision in `docs/TECHNICAL_PLAN.md` |
|---|---|
| `run/main_scene="res://scenes/boot/boot.tscn"` | TD-021 |
| `[debug]`, the blank line after it, `gdscript/warnings/untyped_declaration=2` and the blank line after that | TD-012 |
| `window/size/viewport_width=1920`, `window/size/viewport_height=1080` | TD-010 |

The three decision entries were read in `docs/TECHNICAL_PLAN.md` (section 10.2 of this log).

### 8.2 `git diff --stat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`

```
 project.godot | 7 +++++++
 1 file changed, 7 insertions(+)
```

Exit status 0.

## 9. State of the tree after the verification

Command: `git status --short`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
?? development/autonomy/evidence/00-status-docs/
?? development/autonomy/handovers/00-status-docs.md
```

Exit status 0. The import, the tests, the three runs and the two tool runs changed no tracked file and
created no `*.import` or `*.uid` file outside this task's evidence folder (the evidence folder lies under
`development/.gdignore`, so the import skips it). `project.godot` is not listed.

## 10. Consistency probe and decision entries (session 1)

### 10.1 The probe

Command:
`tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/consistency_probe.gd`

Exit status 0. The last printed line:

```
CONSISTENCY_PROBE_DONE documents=16 output_lines=496
```

The script writes every line it prints, and the detail lines it does not print, into
`development/autonomy/evidence/00-status-docs/consistency_probe_output.txt`; that file is the complete record
of this run. Lines of the printed summary that the documents of this task rely on, copied unchanged:

```
DOCUMENTS count=16
RENDERER project.godot d3d12=true forward_plus_feature=true method_override=false
RENDERER switch_wording_hits=3 (each is listed in the output file)
BUDGET_FILE budget_09_reference_targets.json provisional=true limits=2
BUDGET_FILE budget_phase00_greybox_scene.json provisional=true limits=17
PATHS README checked=5 existing=5 not_present_planned_or_ignored=0 patterns_skipped=0
PATHS DEVELOPMENT_STATUS checked=63 existing=63 not_present_planned_or_ignored=0 patterns_skipped=53
PATHS KNOWN_ISSUES checked=25 existing=25 not_present_planned_or_ignored=0 patterns_skipped=5
PATHS_TOTAL checked=565 missing_where_it_must_exist=9 not_present_in_planned_areas=55
TASK_IDS distinct_used=12 not_in_ledger=0
DOCUMENT_LINKS checked=119 missing=9
SCOPE_RESULT backlog hits=9 without_deferral_word=2 per_document={"ARCHITECTURE":1,"ART_ASSET_PLAN":3,"DEVELOPMENT_ROADMAP":2,"PHASE_00":2,"VISUAL_REFERENCE_MAP":1}
SCOPE_RESULT campaign hits=4 without_deferral_word=3 per_document={"PERFORMANCE_REPORT":2,"VISUAL_REFERENCE_MAP":2}
SCOPE_RESULT economy_and_services hits=2 without_deferral_word=0 per_document={"ART_ASSET_PLAN":1,"TECHNICAL_PLAN":1}
SCOPE_RESULT parked_features hits=22 without_deferral_word=12 per_document={"ARCHITECTURE":7,"ART_ASSET_PLAN":3,"TECHNICAL_PLAN":11,"VISUAL_REFERENCE_MAP":1}
SCOPE_RESULT extra_maps hits=2 without_deferral_word=0 per_document={"ART_ASSET_PLAN":1,"PHASE_00":1}
SCOPE_RESULT extra_modes hits=1 without_deferral_word=0 per_document={"VISUAL_REFERENCE_MAP":1}
CAPTURE boot_final_1080p.png size=1920x1080
CAPTURE bench_final_smoke.png size=1920x1080
```

This run saw the three documents of the task's scope **before** they were rewritten. The reading of the
results is `consistency_check.md` in this folder. The run after the rewrite is still owed (section 11).

### 10.2 The decisions behind the seven added lines of `project.godot`

Read in `docs/TECHNICAL_PLAN.md` in session 1 (Read tool, no command):

| Entry | Line of the heading | What it decides |
|---|---|---|
| TD-010 | 307 | "Two keys are **added** to `project.godot` by task `00-executable-baseline`: `display/window/size/viewport_width=1920` and `display/window/size/viewport_height=1080`" |
| TD-012 | 364 | "One key is **added** to `project.godot` by task `00-executable-baseline`: `debug/gdscript/warnings/untyped_declaration=2`. In the file it is a new section `[debug]`" |
| TD-021 | 620 | "One key is **added** to `project.godot` by task `00-executable-baseline`: `application/run/main_scene` with the value `"res://scenes/boot/boot.tscn"`" |

The suite `tests/project/test_project_settings.gd` (5 tests, passed in section 3) checks that every key beyond
the ten original ones is named by a `TD` entry (TD-024).

## 11. Still owed when session 1 ended

Session 1 ended at the supervisor's context limit before the three documents were rewritten. Not yet run:
the probe on the final documents; `tools/dev/import`, `tools/dev/run_tests` and `git status --short` after the
last edit. The next session appends them here as sections 12 onward.

## 12. Session 2 (2026-12-23): tracked files of the nested probe projects

Session 2 started at the same HEAD `de0d621d53fd`; `git status --short` at its start printed the five lines
of section 9, so nothing outside this task's evidence folder had changed since section 9.

Command:
`git ls-files -- development/autonomy/evidence/00-executable-baseline/probe_project development/autonomy/evidence/00-executable-baseline/probe_project_broken`

```
development/autonomy/evidence/00-executable-baseline/probe_project/entry_uses_autoload.gd
development/autonomy/evidence/00-executable-baseline/probe_project/entry_uses_autoload.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project/entry_uses_class_name.gd
development/autonomy/evidence/00-executable-baseline/probe_project/entry_uses_class_name.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project/late_named_thing.gd
development/autonomy/evidence/00-executable-baseline/probe_project/named_thing.gd
development/autonomy/evidence/00-executable-baseline/probe_project/named_thing.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project/probe_autoload.gd
development/autonomy/evidence/00-executable-baseline/probe_project/probe_autoload.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project/probe_dynamic.gd
development/autonomy/evidence/00-executable-baseline/probe_project/probe_dynamic.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project/project.godot
development/autonomy/evidence/00-executable-baseline/probe_project/uses_autoload.gd
development/autonomy/evidence/00-executable-baseline/probe_project/uses_autoload.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project/uses_class_name.gd
development/autonomy/evidence/00-executable-baseline/probe_project/uses_class_name.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project/uses_late_by_path.gd
development/autonomy/evidence/00-executable-baseline/probe_project/uses_late_class_name.gd
development/autonomy/evidence/00-executable-baseline/probe_project_broken/broken_named.gd
development/autonomy/evidence/00-executable-baseline/probe_project_broken/broken_named.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project_broken/broken_plain.gd
development/autonomy/evidence/00-executable-baseline/probe_project_broken/broken_plain.gd.uid
development/autonomy/evidence/00-executable-baseline/probe_project_broken/project.godot
```

Exit status 0. 23 tracked files, none under a `.godot/` folder (`docs/KNOWN_ISSUES.md` KI-039). Whether such
folders exist on disk, and what they hold, was not examined by this task; that part comes from the review
record `development/autonomy/reviews/REV-00-executable-baseline-1.json`.

Other session-2 reading (Read and Grep tools, no command): the six review records, `DECISIONS.md` D-008,
D-012, D-022, D-024 and D-025, 11 section F, 13 section 2, 05, and the lines of the findings C-1 to C-7.

## 13. After `docs/KNOWN_ISSUES.md` was consolidated (session 2)

At this point `docs/KNOWN_ISSUES.md` was rewritten; `docs/DEVELOPMENT_STATUS.md` and `README.md` were not yet.

### 13.1 `tools/dev/import`

The same 19 lines as in section 2: the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, the seven progress
lines and `[ DONE ] first_scan_filesystem`, the seven progress lines and `[ DONE ] loading_editor_layout`.
Exit status 0. No `ERROR:`, `WARNING:`, `Parse Error:` or `SCRIPT ERROR:` line.

### 13.2 `tools/dev/run_tests`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2159 since_engine_start_msec=2360
TESTS_INFO passed=142 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=14 tests=142 failed=0
```

Exit status 0.

### 13.3 `git status --short --untracked-files=all`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/00-status-docs/COMMANDS.md
?? development/autonomy/evidence/00-status-docs/bench_final_smoke.json
?? development/autonomy/evidence/00-status-docs/bench_final_smoke.png
?? development/autonomy/evidence/00-status-docs/boot_final_1080p.png
?? development/autonomy/evidence/00-status-docs/consistency_check.md
?? development/autonomy/evidence/00-status-docs/consistency_probe.gd
?? development/autonomy/evidence/00-status-docs/consistency_probe_output.txt
?? development/autonomy/handovers/00-status-docs.md
```

Exit status 0. Beside the supervisor's three ledgers: `docs/KNOWN_ISSUES.md`, this task's evidence folder
and its handover. No `*.import` or `*.uid` file appeared; `project.godot` is not listed.

## 14. Still owed when session 2 ended

Session 2 ended at the supervisor's 76 % context message. Not yet done: the rewrite of
`docs/DEVELOPMENT_STATUS.md`, the extension of `README.md`, the update of `consistency_check.md` (findings C-5
to C-7 and the final state), the probe on the final documents, and the closing import, tests and
`git status --short`. The next session appends them as sections 15 onward.
