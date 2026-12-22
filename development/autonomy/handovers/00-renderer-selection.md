# Handover: 00-renderer-selection

## Goal
Measure the four renderer candidates on the benchmark corridor (three conditions, one cold and at least three
warm runs each), apply TD-017 of `docs/TECHNICAL_PLAN.md` unchanged, write `docs/RENDERER_DECISION.md`, append
the decision entry to `docs/TECHNICAL_PLAN.md`, add the row to `docs/DEVELOPMENT_STATUS.md`.
Evidence folder (EV): `development/autonomy/evidence/00-renderer-selection/` (`COMMANDS.md`, `bench/`,
`captures/`).

## Conventions (fixed in session 1)
- Candidates (file prefix): `forward_plus_d3d12`, `mobile_d3d12`, `forward_plus_vulkan`, `compatibility_opengl`.
- Conditions (file part): `a_representative`, `b_heavy`, `c_heavy_scale2`.
- Run files: `bench/<candidate>_<condition>_<cold1|warm1|warm2|warm3>.json`; the label equals the base name.
- Every run: `--quality=high --seed=20261222 --warmup=5 --duration=20`; a cold run has the engine flag
  `--clear-shader-cache` before the `--` and `--run-kind=cold`.
- Command forms: exactly those of `COMMANDS.md` section 3.1 (D3D12 candidates through `tools/dev/capture`,
  Mobile with `--rendering-method mobile`; Vulkan and OpenGL through `tools/dev/godot --rendering-driver ...`).
- Several Bash calls issued in one tool block run one after the other (preflight, `COMMANDS.md` section 2).
- Never copy the usage line of `tools/dev/godot --help` or any other absolute path into a file: it holds a
  user-profile path. The remote is public.

## State at the end of session 2 (2026-12-23; returned as partial at the supervisor's 76 % context notice)

**`COMMANDS.md` now holds sections 1 to 8** (4 run integrity, 5 index, 6 captures, 7 `--gpu-profile`, 8
supplementary condition D with 8.1 its index) and still ends with the line `LOG-CONTINUES-HERE`.
`bench/RUN_NOTES.md` (labels: no failed, invalid or repeated run; the two slower warm runs) and
`supplementary/INDEX.md` exist. **Not started: the capability probe, every file under `docs/`, the closing
checks.** `tools/dev/import` and `tools/dev/run_tests` were not run in session 2 (only files under
`development/`, which carries `.gdignore`, were written); session 1 ran both with exit 0.

Done and on disk:
1. **48 of 48 measurement runs, all valid** (`bench/`, session 1), logged in `COMMANDS.md` sections 3.1 to
   3.3.
2. **Run integrity (`EV/check_runs.gd`, rewritten in session 2).** First run (session 1): exit 1,
   `RUN_INTEGRITY files=48 problems=48 log_result_lines=0/48 log_commands=48/48 min_gap_between_runs_s=-0.0
   unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0`, `CHECK_RUNS_FAILED`.
   Cause, diagnosed in session 2: a result read back from JSON prints `hitch33=0.0 hitch50=0.0` where the run
   printed `hitch33=0 hitch50=0`; the old check compared whole lines as text. The script now compares field by
   field (text, else as numbers). Second run:
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd`
   gave exit 0 with two `HEADLINE_DIAGNOSIS` lines (logged and regenerated line of
   `forward_plus_d3d12_a_representative_cold1`, differing only in `hitch33=0`/`0.0`, `hitch50=0`/`0.0`),
   `DOCUMENT_CHECK skipped: res://docs/RENDERER_DECISION.md does not exist yet`,
   `HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:48,hitch50:48`,
   `RUN_WINDOW first_scene_ready_utc=2026-12-22T22:58:46 last_scene_ready_utc=2026-12-22T23:24:51`,
   `RUN_INTEGRITY files=48 problems=0 log_result_lines=48/48 log_commands=48/48 min_gap_between_runs_s=-0.016
   unfocused_runs=0 runs_with_hitch_over_33ms=0 runs_compiling_in_measurement=0`, `CHECK_RUNS_OK`.
   It wrote `EV/decision_tables.md` (read and checked): per-condition tables, cold table, `not_available`
   table, the TD-017 item 5 table and the table "TD-017 items 3, 4, 6 and 10". Once
   `docs/RENDERER_DECISION.md` exists the script also checks that every table row stands in it unchanged
   (`DOCUMENT_CHECK table_rows=<n> found_unchanged=<n>`): paste the tables from `decision_tables.md` verbatim
   and run the script again at the end.
3. **Index.** `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-renderer-selection/bench`
   printed `BENCH_INDEX_OK files=48 valid=48 invalid=0 unreadable=0 warm_configurations=12 out=res://development/autonomy/evidence/00-renderer-selection/bench/INDEX.md`
   (exit 0). `bench/INDEX.md` exists.
4. **Captures opened** (all four PNGs, 1920x1080, same scenario moment). Seen by eye: Forward+ on D3D12 and
   Forward+ on Vulkan cannot be told apart; Mobile on D3D12 has the same composition, colours and shadows as
   Forward+ (differences too small to name by eye at full view; Mobile ran without SSAO); Compatibility on
   OpenGL is clearly lighter and less saturated: the facades on the right are nearly white, the track is a
   lighter blue-grey, the racers and the yellow obstacle are paler (red reads as salmon, purple as light
   pink), the particles are nearly white with a wider bright halo, the far end of the corridor washes out to
   white; shadows have the same shapes. Written into `COMMANDS.md` section 6; not yet in the document. Optional: a small
   script `EV/capture_compare.gd` (mean colour per image, mean absolute difference to the incumbent) to put
   numbers beside the description; `Image.load_from_file` works on the PNGs (`development/.gdignore` exists).
5. **`--gpu-profile` diagnostic (no measurement, no `--out`), condition C**, both run once in session 2 and
   logged word for word in `COMMANDS.md` section 7 (with a table of the passes):
   `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --gpu-profile -- --preset=heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=1 --duration=3 --label=gpu-profile-c-forward-plus-d3d12`
   and the same with `--rendering-method mobile` after the scene path and the label
   `gpu-profile-c-mobile-d3d12`. Seen: Forward+ three blocks with totals 2.688, 2.731, 2.92 ms: Render Depth
   Pre-Pass 0.41 to 0.42, Resolve Depth Pre-Pass (MSAA) 0.16, Prepare Depth for SSAO/SSIL 0.03, Process SSAO
   0.31 to 0.35, Render Opaque Pass 0.99 to 1.00, Resolve Color 0.10, Tonemap 0.07, Glow 0.40, shadows 0.05,
   particles 0.04. Mobile three blocks with totals 1.184, 1.211, 1.173 ms: Render Opaque + Transparent 0.97 to
   1.00, Tonemap 0.03, Glow 0.04, shadows 0.04, particles 0.04. So SSAO (process and prepare) is about 0.34 to
   0.38 ms of the incumbent's GPU profile; the rest of the gap is the depth pre-pass with its MSAA resolve
   (0.57 to 0.58 ms), glow (0.40 against 0.04 ms), the colour resolve and tone mapping.
6. **Supplementary condition D (outside TD-017, labelled as such): heavy, render scale 2.0,
   `--quality=medium`**, a profile that both D3D12 candidates run completely (SSAO off for both). 8 runs in
   `EV/supplementary/` (`supp_<candidate>_d_heavy_scale2_medium_<cold1|warm1|warm2|warm3>.json`), all valid,
   exit 0, logged in `COMMANDS.md` section 8 and indexed (section 8.1: `BENCH_INDEX_OK files=8 valid=8 invalid=0
   unreadable=0 warm_configurations=2`, `supplementary/INDEX.md`). Warm p99 ms: Forward+ on D3D12 2.746, 2.73, 2.758
   (median 2.746); Mobile on D3D12 2.166, 2.511, 2.196 (median 2.196). Difference 0.550 ms: **below 0.83, not
   material**; ranges do not overlap. It does not enter the test of item 5 (the conditions of TD-017 are fixed
   at `--quality=high`); it shows that part of the 1.246 ms of condition C is work that Mobile does not do at
   `high`.
7. `tools/dev/godot --help` lists no option that bakes lightmaps. `LightmapGI.xml` has no method at all: a
   bake cannot be started from a script. `LightmapGIData` has `add_user(path, uv_scale, slice_index,
   sub_instance)`, `lightmap_textures`, `set_uses_spherical_harmonics`.

Nothing outside EV and this handover has been changed. `project.godot` is untouched. No file under `docs/`
has been written yet.

## Reading of TD-017 so far (from `decision_tables.md`, not by hand)
- All four candidates are eligible (1 cold + 3 warm valid runs in A, B and C).
- Mobile on D3D12: material advantage in C (2.587 against 3.833 ms, -1.246 ms, ranges do not overlap), none
  for the incumbent in A (-0.138) or B (+0.189), 1 % low in C 343.36 against 253.32: **the four measured
  conditions of item 6 hold.** It leads in A and C.
- Forward+ on Vulkan: leads in A, B, C by 0.413, 0.385, 0.040 ms: never material.
- Compatibility on OpenGL: the incumbent has a material advantage over it in A (+0.929) and B (+1.539); it
  leads in C by 0.578 ms (not material). It cannot replace the incumbent.
- So the outcome rests on the last condition of item 6 for Mobile: every capability the approved look needs
  must be shown by evidence to work on it; **a capability marked unverified blocks replacement**. The bake of a
  lightmap cannot be exercised by a worker (no script method, no command-line option, the editor window cannot
  be operated), so "baked lightmaps" stays unverified in its bake part for all four candidates. As written,
  that blocks replacement: **the incumbent stays**, and Mobile, Vulkan and Compatibility are named for the
  Phase 01 repeat (item 10: each led in at least one condition). Do not bend this either way: say plainly that
  Mobile met the four measured conditions and that the capability condition alone decides; report the
  supplementary condition D and the profile beside it. `project.godot` then stays untouched
  (`git diff HEAD -- project.godot` empty, logged) and `tests/project/` is not changed.
- If the probe shows another capability missing on Mobile, name it too. If, against expectation, a later
  session finds a real way to verify a bake, the protocol would select Mobile: then a `TD-nnn` with the
  measurements, the minimal change of `project.godot`, the change of `tests/project/`, import, tests and boot
  runs are due, and the first line of `CLAUDE.md` (it names Forward+ and D3D12, read-only for workers) has to
  be reported as an owner item.

## Next action (in this order)
1. **Done in session 2:** `COMMANDS.md` sections 4 to 8.1. Still to add there, in place of the end marker
   `LOG-CONTINUES-HERE`: section 9 capability probe (the four commands with their output, what the contact
   sheets show, and the note that `tools/dev/godot --help` lists no option that bakes lightmaps: quote no line
   of that output that holds a path), section 10 closing checks. Start with item 2.
2. **Capability probe `EV/capability_probe.gd`** (`extends SceneTree`, typed, explicit types, no `:=`): not
   written yet. Design, all APIs already checked against `.godot/engine_docs/doc/classes/*.xml`:
   - run rendered once per candidate, 1280x720 window, with a user argument `--name=<candidate>`; it writes
     `EV/probe/<candidate>.json` and one contact sheet `EV/probe/<candidate>.png` (tiles of 320x180) and prints
     one line `CAP <test> verdict=<works|no_effect|inconclusive> <numbers>` per test. Commands:
     `tools/dev/capture res://development/autonomy/evidence/00-renderer-selection/capability_probe.gd --resolution 1280x720 -- --name=forward_plus_d3d12`,
     the same with `--rendering-method mobile` and `--name=mobile_d3d12`,
     `tools/dev/godot --rendering-driver vulkan -s res://.../capability_probe.gd --resolution 1280x720 -- --name=forward_plus_vulkan`,
     `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s res://.../capability_probe.gd --resolution 1280x720 -- --name=compatibility_opengl`;
   - a `Logger` subclass registered with `OS.add_logger` collects the engine warnings and errors of each test
     (signature as in `tests/harness/engine_error_capture.gd`);
   - every test uses the root viewport, builds its nodes under one holder node, waits some frames, awaits
     `RenderingServer.frame_post_draw`, reads `root.get_texture().get_image()` (convert to RGBA8), judges
     pixels, frees the holder. World points are mapped to pixels with
     `camera.unproject_position(p) / root.get_visible_rect().size * image size`. Each test has a control so
     that a broken set-up reads as `inconclusive`, not as a missing capability;
   - tests: slanted white quad on black for anti-aliasing (off, `msaa_3d` 2x/4x/8x, FXAA, SMAA = value 2,
     `use_taa`; count blended pixels and distinct grey levels); directional shadow off / orthogonal / four
     splits (ground point under a box against a lit point); glow off/on with an emitter of energy 4 and a dim
     one of 0.5 (halo beside the bright one, far corner unchanged, `glow_intensity` 0.3 against 1.0,
     `glow_hdr_threshold` 6.0 switches it off); MultiMesh 10x10 with `use_colors` (100 centre pixels, draw
     calls); `visibility_range_begin/end` (two hidden, two visible) and `VISIBILITY_RANGE_FADE_SELF` with a
     margin (any box partly opaque?); mesh LOD (`ArrayMesh.add_surface_from_arrays(..., [], {0.25: indices})`,
     `root.mesh_lod_threshold = 8`, primitives near against far, control without LOD); occlusion culling
     (`OccluderInstance3D` + `BoxOccluder3D`, `root.use_occlusion_culling`, objects in frame 61 against 1);
     lightmap **display** (quad with UV2, `LightmapGI` + `LightmapGIData` with a hand-made one-layer
     `Texture2DArray`, ambient black, no light: half red, half green; control without it is black); spatial
     shader with a banded `light()` function against a standard sphere (distinct levels); emissive sign with
     `emission_texture` and `EMISSION_OP_MULTIPLY` in a dark scene beside an unlit box that must stay black;
     `GPUParticles3D` and `CPUParticles3D` with `preprocess` (white pixels left and right); `scaling_3d_scale`
     0.5 / 2.0 bilinear, FSR 1 (mode 1), FSR 2 (mode 2), nearest (mode 5) against the 1.0 image; informational:
     SSAO on/off (floor point beside a box against an open one, ambient light only) and depth fog on/off;
   - the bake of a lightmap: state `ClassDB.class_has_method("LightmapGI", "bake")` and mark it unverified.
   Log the four commands with their output in `COMMANDS.md`, open the four contact sheets.
3. **`docs/RENDERER_DECISION.md`**: candidates and exact commands; reference PC and engine build (from a
   result file: i7-8700K, 12 logical cores, 34,289,475,584 bytes RAM, Windows 10.0.19045, RTX 3080 Ti, driver
   32.0.16.2147, Godot 4.8-stable (steam), debug editor build, display 2560x1440 at 165.08 Hz); the tables of
   `decision_tables.md` pasted verbatim; cold-run observations; the two slower warm runs
   (`forward_plus_d3d12_b_heavy_warm2`, `mobile_d3d12_b_heavy_warm1`) named as kept; the capability comparison
   (each claim verified with its evidence or unverified); the capture-wrapper constraint (TD-017 item 9); the
   protocol step by step with the numbers (items 1 to 11); decision, justification, consequences; conditions
   for the Phase 01 repeat; the supplementary condition D and the profile as labelled diagnostics; limits (no
   claim that the game meets a target; greybox corridor, reference PC, editor binary).
4. Append `### TD-026` (check that 026 is the next free number) to `docs/TECHNICAL_PLAN.md` directly after
   TD-025 and before `## 3.`: it confirms TD-016 (or supersedes it) and links `docs/RENDERER_DECISION.md`;
   TD-016 only gains the note the register rules allow if needed. Add the row to the `Phase 00 task log` of
   `docs/DEVELOPMENT_STATUS.md`. If the procedure changed, note it in `docs/BENCHMARKING.md` (so far nothing
   changed; a remark that `BenchResult.headline` of a result read from JSON prints `0.0` for the two hitch
   counts may be added to section 11 as a limit, without touching the code).
5. Closing: `check_runs.gd` again (document check), `git diff HEAD -- project.godot` (logged, expected empty),
   `git diff HEAD --stat -- docs/TECHNICAL_PLAN.md` (additions only), `tools/dev/import`, `tools/dev/run_tests`,
   finish `COMMANDS.md`, check that no written file holds a user name, a profile path, a machine name, an
   e-mail address or an environment variable, `git status`.

## Notes for whoever continues
- Read only what is needed: this handover, the task prompt, TD-017 and TD-025 in `docs/TECHNICAL_PLAN.md`
  (search for `### TD-017`), `EV/decision_tables.md`. Do not read the result files one by one.
- Observations to report: in every candidate the corridor is CPU-bound at render scale 1.0 (render GPU ms is
  0.36 to 0.86 beside frame times of 1.1 to 2.3 ms); draw calls differ by method for the same composition
  (Forward+ 308/361, Mobile 593/957, Compatibility 683/1084 in A/B); warm runs still count pipeline
  compilations during the warm-up (37 on Forward+, 29 on Mobile, 0 reported on Compatibility); no run had a
  hitch over 33 ms, an unfocused window or a compilation inside the measurement; `context.render_3d_size` is
  3840x2160 in condition C; video memory in C: 1112 MiB Forward+ D3D12, 626 MiB Mobile, 1096 MiB Vulkan,
  351 MiB Compatibility.
- The engine reference of `.godot/engine_docs` holds signatures only (descriptions are empty): it can show that
  an API exists, never that a renderer supports it.
