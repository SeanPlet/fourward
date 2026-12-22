# Handover: 00-renderer-selection

## Goal
Measure the four renderer candidates on the benchmark corridor (three conditions, one cold and at least three
warm runs each), apply TD-017 of `docs/TECHNICAL_PLAN.md` unchanged, write `docs/RENDERER_DECISION.md`, append
the decision entry to `docs/TECHNICAL_PLAN.md`, add the row to `docs/DEVELOPMENT_STATUS.md`.
Evidence folder (EV): `development/autonomy/evidence/00-renderer-selection/` (`COMMANDS.md`, `bench/`,
`captures/`).

## Conventions fixed in session 1 (2026-12-23 local time; the runs carry UTC times of 2026-12-22 23:xx)
- Candidates (file prefix): `forward_plus_d3d12`, `mobile_d3d12`, `forward_plus_vulkan`, `compatibility_opengl`.
- Conditions (file part): `a_representative`, `b_heavy`, `c_heavy_scale2`.
- Run files: `bench/<candidate>_<condition>_<cold1|warm1|warm2|warm3>.json`; the label equals the base name.
- Every run: `--quality=high --seed=20261222 --warmup=5 --duration=20`; a cold run has the engine flag
  `--clear-shader-cache` before the `--` and `--run-kind=cold`.
- Order: per condition, per candidate one block of cold1, warm1, warm2, warm3 (the cold run first).
- Captures: `captures/<candidate>.png`, written by the `a_representative_warm3` run of each candidate.
- Command forms: exactly those of `COMMANDS.md` section 3.1 (D3D12 candidates through `tools/dev/capture`,
  Mobile with `--rendering-method mobile`; Vulkan and OpenGL through `tools/dev/godot --rendering-driver ...`).
- Several Bash calls issued in one tool block run one after the other (preflight, `COMMANDS.md` section 2), so a
  block of four or eight runs can be issued at once. Put nothing else beside benchmark runs in such a block.

## State at the supervisor's checkpoint after the last run (session 1)
**The measurement matrix is complete: 48 of 48 runs, all valid** (`bench/` holds 48 JSON files). No run
failed, none was invalid, none was repeated, no `ERROR`/`WARNING` line. **Next action items 2 to 8 below are
all still open; item 1 is done.**
- Baseline: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0 (`suites=13 tests=138 failed=0`).
- Conditions A, B and C: all four candidates (16 runs each); the four captures exist (not opened yet).
- `COMMANDS.md` holds sections 1, 2 and 3.1 to 3.3 (all 48 runs) with the exact commands and `BENCH_RESULT`
  lines. It ends with the line `LOG-CONTINUES-HERE`: later sections replace it; remove it at the end.
  Sections still to write: "Run integrity" (output of the check script; sections 2 and 3 refer to it by that
  name), index tool, captures, `--gpu-profile` diagnostic, capability probe, closing checks.
- Condition C, the two candidates that the table below lacks (warm p99 in ms; warm 1 % low FPS):
  Forward+ Vulkan 3.766, 3.815, 3.793 (239.24, 235.63, 236.93); Compatibility OpenGL 3.166, 3.255, 3.585
  (279.83, 270.86, 252.56). Against the incumbent's median of 3.833 ms: Vulkan 0.040 ms lower and
  Compatibility 0.578 ms lower, both below 0.83, so **not material**. Compatibility is also slower than the
  incumbent in A by 2.907 - 1.978 = 0.929 ms with ranges that do not overlap: the incumbent has a material
  advantage over it in A and in B. Only Mobile on D3D12 has a material advantage (in C).
- Nothing outside EV and this handover has been changed. `project.godot` is untouched. No document under
  `docs/` has been written yet.

Warm-run p99 frame times seen so far (ms; three warm runs each, in run order):

| Candidate | A | B | C |
|---|---|---|---|
| Forward+ D3D12 | 1.998, 1.978, 1.953 | 1.914, 2.315, 1.99 | 3.822, 3.833, 3.853 |
| Mobile D3D12 | 1.779, 1.84, 1.959 | 2.611, 2.179, 2.149 | 2.587, 2.306, 2.736 |
| Forward+ Vulkan | 1.56, 1.565, 1.613 | 1.53, 1.713, 1.605 | not run yet |
| Compatibility OpenGL | 2.907, 2.723, 2.947 | 3.474, 3.582, 3.529 | not run yet |

Warm 1 % low FPS in C: Forward+ D3D12 253.32, 253.5, 253.03; Mobile D3D12 343.36, 357.12, 332.12.

**Preliminary reading of TD-017 (to be confirmed by the evidence script, not by hand):**
- Mobile on D3D12 has a **material advantage in condition C** (medians 2.587 against 3.833 ms, difference
  1.246 ms, at least 0.83; ranges 2.306 to 2.736 and 3.822 to 3.853 do not overlap) and its 1 % low is not
  lower there. In A and B no difference to the incumbent reaches 0.83 ms.
- Compatibility on OpenGL is slower than the incumbent in B by 3.529 - 1.99 = 1.539 ms with ranges that do not
  overlap: the incumbent has a material advantage over it, so it cannot replace the incumbent.
- Forward+ on Vulkan leads the incumbent in A and B by about 0.4 ms (not material); C is not measured yet.
- So whether Mobile replaces the incumbent rests on the last condition of TD-017 item 6: every capability the
  approved look needs must be shown by evidence to work on Mobile; an unverified capability blocks replacement.
  Facts to state beside it (TD-025 item 3): `high` on Mobile runs **without SSAO**
  (`context.quality.not_available`), so in C the two candidates do different work; Forward+ pays SSAO at four
  times the pixels. Do not bend the rule either way: gather the capability evidence honestly, then apply
  item 6 as written. If any required capability stays unverified on Mobile (baked lightmaps cannot be baked
  unattended: check `LightmapGI.xml` for a script-exposed bake method), the incumbent stays and Mobile is named
  for the Phase 01 repeat (item 10). If every capability is shown to work, the protocol selects Mobile and
  `project.godot`, a `TD-nnn` and `tests/project/` must change as the task describes.

## State at the end of session 1 (returned as partial at the supervisor's 75 % context notice)
- Item 1 below is **done** (all 48 runs exist and are logged). Items 3 to 8 are **not started**.
- Item 2: `EV/check_runs.gd` is written and was run **once**:
  `tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd`
  gave **exit status 1** with
  `RUN_INTEGRITY files=48 problems=48 log_result_lines=0/48 log_commands=48/48 min_gap_between_runs_s=-0.0 unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0`
  and `CHECK_RUNS_FAILED`. Reading of that output:
  - It printed **no** problem about renderer, driver, viewport, VSync, frame cap, seed, quality, preset, render
    scale, run kind, label, warm-up, duration, validity or overlap for any of the 48 files, and all 48 logged
    commands equal `<engine part> -- <context.user_args>`. No run was unfocused, had a hitch over 33 ms or
    compiled a pipeline inside the measurement.
  - **All 48 problems are one and the same**: "its BENCH_RESULT line is not exactly once in COMMANDS.md". The
    comparison of `BenchResult.headline(<loaded JSON>)` with the logged line fails for every run, so it is a
    systematic difference in the check, not 48 typing errors. **The cause is not diagnosed.** A guess to test,
    not a finding: after loading from JSON every number is a float, so the regenerated line may print for
    example `frames=14063.0` where the run printed `frames=14063`. Diagnose first: print one regenerated
    headline beside the logged line of the same run (read `BenchResult.headline` in
    `scripts/benchmark/bench_result.gd`, line 208). Then compare in a way that is exact for what was printed
    (for example field by field as numbers), and say in the log what is compared. Do not edit the logged
    lines to fit: they are copied from the tool output. `scripts/benchmark/` is in scope only for a defect that
    blocks measurement; this is not one, so fix the evidence script.
  - `min_gap_between_runs_s=-0.0`: the smallest gap between the end of one run and the engine start of the
    next is about zero, and start times have a resolution of one second. No overlap above that resolution was
    found (the script reports one only below -1 s). Say it with that limit; the preflight is the other proof.
  - `EV/decision_tables.md` was written by that run, **but nobody has read it yet**: open it and check a few
    cells against the table above before using it. The run with exit status 1 and its output are not in
    `COMMANDS.md` yet: log it (as the first, failing run of the script) together with the fixed run.
- `bench/INDEX.md` does not exist yet (item 3). No capture has been opened yet (item 4).

## Session 2 progress (2026-12-23; newest state, overrides the list below where they differ)
- **Item 2 done.** Cause of the 48 "problems" diagnosed: a result read back from JSON prints `hitch33=0.0
  hitch50=0.0` where the run printed `hitch33=0 hitch50=0`. `check_runs.gd` now compares the logged and the
  regenerated line field by field (text, else number). Second run: exit 0,
  `HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48`,
  `RUN_WINDOW first_scene_ready_utc=2026-12-22T22:58:46 last_scene_ready_utc=2026-12-22T23:24:51`,
  `RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=-0.016
  unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0`, `CHECK_RUNS_OK`.
  `decision_tables.md` was read and now also holds the table "TD-017 items 3, 4, 6 and 10" (Mobile: the four
  measured conditions of item 6 hold; Vulkan and Compatibility: no).
- **Item 3 done.** Index tool: `BENCH_INDEX_OK files=48 valid=48 invalid=0 unreadable=0 warm_configurations=12`.
- Both outputs still have to be written into `COMMANDS.md` (sections "Run integrity" and "Index").
- `LightmapGI.xml` has no method at all: a bake cannot be started from a script. `LightmapGIData` has
  `add_user`, `lightmap_textures`, `set_uses_spherical_harmonics`: the probe can show the *display* of a
  hand-made lightmap, never a bake. The bake stays unverified for all four candidates.

## Next action (in this order)
1. Run the 8 missing runs (two blocks of cold1, warm1, warm2, warm3), then append them to `COMMANDS.md` as
   sections 3.3.3 and 3.3.4 with their exact output lines:
   `tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=<cold|warm> --label=forward_plus_vulkan_c_heavy_scale2_<kind><n> --out=res://development/autonomy/evidence/00-renderer-selection/bench/forward_plus_vulkan_c_heavy_scale2_<kind><n>.json`
   and the same with `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility ...` and the
   name `compatibility_opengl_c_heavy_scale2_<kind><n>`.
2. Evidence script `EV/check_runs.gd` (`extends SceneTree`, typed, run with
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd`).
   Use `BenchResult.load_file`, `.lookup`, `.number`, `.text`, `.is_valid_measurement`, `.headline`,
   `.number_text` and `BenchStats.median_of(PackedFloat64Array)` (nearest rank). It must:
   - check each of the 48 files: `context.rendering_method`/`rendering_driver` equal the candidate of the file
     name (`forward_plus`/`d3d12`, `mobile`/`d3d12`, `forward_plus`/`vulkan`, `gl_compatibility`/`opengl3`),
     `context.root_viewport_size` [1920,1080], `context.vsync_mode` "disabled", `context.max_fps` 0,
     `valid_render_measurement` true, `context.seed` 20261222, `context.quality.name` "high", preset and
     `context.render_scale.applied` of the condition, `context.run_kind`, `run.warmup_seconds` 5,
     `run.duration_seconds` 20, `context.window_focus.*`, hitches, `pipeline_compilations.during_measurement.total`;
   - check that no two runs overlap in time (`run.started_utc` is taken at scene ready; a run lasts about
     26 s after it; `startup.time_to_scene_ready_ms` gives the engine start before it);
   - check that every `BENCH_RESULT` line in `COMMANDS.md` equals `BenchResult.headline(result)` of the JSON
     named in its `out=` field, and that the user arguments of each logged command equal `context.user_args`;
   - write the decision tables as Markdown into `EV/decision_tables.md`: per condition and candidate the
     `median (min–max)` of the three warm runs for `frame_time_ms.mean`, `.p95`, `.p99`,
     `.one_percent_low_fps`, `render_cpu_ms.mean`, `render_gpu_ms.mean`, `render_counts.draw_calls.mean`,
     `memory.video_bytes.mean` (as MiB = bytes / 1048576); the cold-run table (`startup.time_to_scene_ready_ms`,
     `startup.first_frame_ms`, `startup.worst_warmup_frame_ms`, `pipeline_compilations.during_warmup.total`,
     `.during_measurement.total`, cold p99, hitches); `context.quality.not_available` per candidate; and the
     TD-017 item 5 test per candidate and condition against the incumbent (difference of the p99 medians,
     threshold 0.83, overlap of the min–max ranges, who leads, 1 % low medians);
   - the tables of `docs/RENDERER_DECISION.md` are pasted from that file, and a last check compares the pasted
     rows with the generated ones.
3. Index: `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-renderer-selection/bench`
   (writes `bench/INDEX.md`; expect `files=48 valid=48 invalid=0 warm_configurations=12`).
4. Open the four PNGs in `captures/` with the Read tool and describe the visible differences
   (`docs/BENCHMARKING.md` section 11 already notes that Compatibility looks lighter and less saturated).
5. Diagnostic, no measurement (no `--out`): one `--gpu-profile` run of Forward+ on D3D12 in condition C
   (`tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --gpu-profile -- --preset=heavy --render-scale=2.0 --quality=high --warmup=1 --duration=3 --label=gpu-profile-c`)
   to show how much of its GPU time is SSAO, which Mobile does not run.
6. Capability probe `EV/capability_probe.gd` (`extends SceneTree`), run rendered under each candidate
   (`tools/dev/capture res://development/.../capability_probe.gd --resolution 1280x720 -- --out=...` for D3D12,
   with `--rendering-method mobile` for Mobile; `tools/dev/godot --rendering-driver vulkan -s res://...` and
   `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s res://...` for the other
   two). Check every API in `.godot/engine_docs/doc/classes/<Class>.xml` first. One small test per capability,
   each judged from the saved viewport image or from `RenderingServer.get_rendering_info`:
   MSAA 2x/4x/8x, FXAA, SMAA (if the enum exists), TAA (count blended pixels on a slanted edge against "off");
   directional shadow (ground pixel in shadow darker than lit; control with shadow off); glow on/off with an
   emissive object (halo near it, far pixels unchanged = under control); SSAO on/off (is `high` really the same
   work on Compatibility?); MultiMesh (instances drawn, draw calls); `visibility_range_end` (object inside and
   outside the range); mesh LOD (`ArrayMesh.add_surface_from_arrays` with a `lods` dictionary; primitives in
   frame near against far); occlusion culling (`OccluderInstance3D` with `BoxOccluder3D`,
   `Viewport.use_occlusion_culling`; objects in frame with and without); custom spatial shader with a banded
   `light()` function (few distinct shades against many); emissive unlit sign in a dark scene; `GPUParticles3D`
   and `CPUParticles3D` (pixels drawn); `scaling_3d_scale` 0.5/1.0/2.0 and the scaling modes. Baked lightmaps:
   state honestly whether a bake can be started from a script; if not, mark it unverified for all four.
   Mark each claim verified (run, capture or API reference) or unverified. Nothing proves more than it shows.
7. `docs/RENDERER_DECISION.md` (all parts listed in the task; conclusions limited to the greybox corridor on
   the reference PC with the editor binary; no claim that the game meets a target); append `TD-026` (or the
   next free number) to `docs/TECHNICAL_PLAN.md` after `TD-025` (append only; it confirms or supersedes TD-016
   and links `docs/RENDERER_DECISION.md`); if `project.godot` changes, name the exact key in backticks in that
   entry (TD-024) and update `tests/project/`; add the row to the `Phase 00 task log` of
   `docs/DEVELOPMENT_STATUS.md`.
8. Closing: `git diff HEAD -- project.godot` (logged), `git diff HEAD --stat -- docs/TECHNICAL_PLAN.md`
   (additions only), `tools/dev/import`, `tools/dev/run_tests`, finish `COMMANDS.md` (remove the end marker),
   check that no file holds a user name, profile path, machine name, e-mail address or environment variable.

## Notes for whoever continues
- Read only what is needed: this handover, the task prompt, TD-017 and TD-025 in `docs/TECHNICAL_PLAN.md`
  (search for `### TD-017`), `docs/BENCHMARKING.md` sections 3.3, 5.5 and 6.2. A result file is about 9 KB;
  `preflight/serial_1.json` shows every path.
- Observations to report: in every candidate the corridor is CPU-bound at render scale 1.0 (render GPU ms is
  0.36 to 0.86 beside frame times of 1.1 to 2.3 ms); draw calls differ by method for the same composition
  (Forward+ 308/361, Mobile 593/957, Compatibility 683/1084 in A/B); warm runs still count pipeline
  compilations during the warm-up (37 in the preflight run); two warm runs were slower than their neighbours
  (`forward_plus_d3d12_b_heavy_warm2`, `mobile_d3d12_b_heavy_warm1`) with nothing printed: kept, noted in the
  log.
- Window focus was `true` at start and end in the preflight run; the script should report it for all runs.
